-- Testbench for running programs on the EV19 core in simulation (2026).
--
-- Instantiates the same Core.vhd that is synthesised and models the two
-- Avalon-MM masters' memories: a ROM at 0x0000_0000 (instruction and data
-- master) and a RAM at 0x0200_0000 (data master), both with WAIT_STATES
-- cycles of waitrequest per transfer, so the core sees the same handshake as
-- in the SoC. Memory sizes are generics, so programs larger than the FPGA's
-- on-chip memory (e.g. the riscv-arch-test branch tests) can run.
--
-- The program signals completion by writing 0xD0D0D0D0 to 0x0200_0FFC (the
-- riscv-arch-test target in software/arch-test does this); the testbench then
-- writes SIG_WORDS words of RAM starting at word SIG_FIRST to SIG_FILE, one
-- hex word per line, and stops. On MAX_CYCLES it writes "TIMEOUT" instead.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity tb_ev19_core is
    generic (
        ROM_HEX     : string;               -- one 32-bit hex word per line, from 0x0000_0000
        RAM_HEX     : string;               -- same, from 0x0200_0000
        SIG_FILE    : string;
        SIG_FIRST   : natural;              -- RAM word index
        SIG_WORDS   : natural;
        ROM_WORDS   : natural := 2**19;     -- 2 MiB
        RAM_WORDS   : natural := 1024;      -- 4 KiB, as on the board
        WAIT_STATES : natural := 2;         -- waitrequest cycles per transfer (>= 1)
        PREDICTOR   : std_logic := '1';
        MAX_CYCLES  : natural := 2000000
    );
end entity;

architecture sim of tb_ev19_core is
    constant RAM_BASE  : unsigned(31 downto 0) := x"02000000";
    constant DONE_ADDR : unsigned(31 downto 0) := x"02000FFC";
    constant DONE_WORD : std_logic_vector(31 downto 0) := x"D0D0D0D0";

    signal clock, reset : std_logic := '1';

    signal iReq, iWait                  : std_logic;
    signal iAddr, iRData                : std_logic_vector(31 downto 0);
    signal iBE                          : std_logic_vector(3 downto 0);
    signal dRead, dWrite, dWait         : std_logic;
    signal dAddr, dRData, dWData        : std_logic_vector(31 downto 0);
    signal dBE                          : std_logic_vector(3 downto 0);

    signal iCount, dCount : natural := 0;
begin
    clock <= not clock after 10 ns;   -- 50 MHz

    dut : entity work.Core
        port map (
            reset => reset, clock => clock, enablePredictor => PREDICTOR,
            instMemWaitReq => iWait, instMemReadData => iRData, instMemReadReq => iReq,
            instMemAddress => iAddr, instMemByteEnable => iBE,
            dataMemWaitReq => dWait, dataMemReadData => dRData,
            dataMemReadReq => dRead, dataMemWriteReq => dWrite,
            dataMemAddress => dAddr, dataMemByteEnable => dBE, dataMemWriteData => dWData);

    -- waitrequest: asserted for the first WAIT_STATES cycles of each transfer
    iWait <= '1' when iReq = '1' and iCount < WAIT_STATES else '0';
    dWait <= '1' when (dRead = '1' or dWrite = '1') and dCount < WAIT_STATES else '0';

    memory : process
        type mem_t is array (natural range <>) of std_logic_vector(31 downto 0);
        variable rom : mem_t(0 to ROM_WORDS - 1) := (others => (others => '0'));
        variable ram : mem_t(0 to RAM_WORDS - 1) := (others => (others => '0'));
        variable cycles : natural := 0;

        procedure load(name : string; variable m : inout mem_t) is
            file f : text;
            variable l : line;
            variable w : std_logic_vector(31 downto 0);
            variable i : natural := 0;
        begin
            file_open(f, name, read_mode);
            while not endfile(f) loop
                readline(f, l);
                if l'length > 0 then
                    hread(l, w);
                    m(i) := w;
                    i := i + 1;
                end if;
            end loop;
            file_close(f);
        end procedure;

        impure function rd(a : std_logic_vector(31 downto 0)) return std_logic_vector is
            variable u : unsigned(31 downto 0) := unsigned(a);
        begin
            if u < ROM_WORDS * 4 then
                return rom(to_integer(u(31 downto 2)));
            elsif u >= RAM_BASE and u < RAM_BASE + RAM_WORDS * 4 then
                return ram(to_integer(u(31 downto 2) - RAM_BASE(31 downto 2)));
            end if;
            return x"00000000";   -- peripherals: not modelled
        end function;

        procedure finish(msg : string) is
            file f : text;
            variable l : line;
        begin
            file_open(f, SIG_FILE, write_mode);
            if msg = "" then
                for k in SIG_FIRST to SIG_FIRST + SIG_WORDS - 1 loop
                    hwrite(l, ram(k));
                    writeline(f, l);
                end loop;
            else
                write(l, msg);
                writeline(f, l);
            end if;
            file_close(f);
            report "tb_ev19_core: " & msg & " after " & integer'image(cycles) & " cycles" severity note;
            std.env.finish;
        end procedure;

        variable u : unsigned(31 downto 0);
        variable w : std_logic_vector(31 downto 0);
    begin
        load(ROM_HEX, rom);
        load(RAM_HEX, ram);
        for k in 1 to 4 loop wait until rising_edge(clock); end loop;
        reset <= '0';

        loop
            wait until rising_edge(clock);
            cycles := cycles + 1;
            if cycles > MAX_CYCLES then
                finish("TIMEOUT");
            end if;

            -- instruction master
            if iReq = '1' then
                if iCount < WAIT_STATES then
                    iCount <= iCount + 1;
                    if iCount + 1 = WAIT_STATES then
                        iRData <= rd(iAddr);
                    end if;
                else
                    iCount <= 0;
                end if;
            else
                iCount <= 0;
            end if;

            -- data master
            if dRead = '1' or dWrite = '1' then
                if dCount < WAIT_STATES then
                    dCount <= dCount + 1;
                    if dCount + 1 = WAIT_STATES then
                        dRData <= rd(dAddr);
                    end if;
                else
                    dCount <= 0;
                    if dWrite = '1' then
                        u := unsigned(dAddr);
                        if u >= RAM_BASE and u < RAM_BASE + RAM_WORDS * 4 then
                            w := ram(to_integer(u(31 downto 2) - RAM_BASE(31 downto 2)));
                            for b in 0 to 3 loop
                                if dBE(b) = '1' then
                                    w(8 * b + 7 downto 8 * b) := dWData(8 * b + 7 downto 8 * b);
                                end if;
                            end loop;
                            ram(to_integer(u(31 downto 2) - RAM_BASE(31 downto 2))) := w;
                        end if;
                        if u = DONE_ADDR and dWData = DONE_WORD then
                            finish("");
                        end if;
                    end if;
                end if;
            else
                dCount <= 0;
            end if;
        end loop;
    end process;
end architecture;
