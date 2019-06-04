library ieee;
library work;

use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.math_real.all;
use ieee.std_logic_textio.all;
use std.textio.all;


use work.EV19_Constants.all;
use work.EV19_Types.all;
use work.EV19_ISA.all;

use work.all;

entity CoreTestBench is
end entity CoreTestBench;

architecture testbench of CoreTestBench is

    -- Simulation variables
    constant clk_period : time := 10 ns;
    constant DMEM_SIZE : integer := 1024;
    constant IMEM_SIZE : integer := 256;
    signal simulationEnded : boolean := false;


    function IMM32(value: integer) return std_logic_vector is
    begin
        return std_logic_vector(to_signed(value,32));
    end function;

    -- 
	constant N 		: integer := 12;
    constant DELAY_VAL : std_logic_vector(31 downto 0) := x"00555000";--x"004F4000";

    -- Regs
    constant COUNTER_SHIFTS : integer := 4;
    constant DELAY 			: integer := 5;
    constant COUNTER_DELAY 	: integer := 6;
    constant LEDS 			: integer := 7;
    constant LEDS_NUM 		: integer := 8;
    constant LEDS_ADDR 		: std_logic_vector(31 downto 0) := x"00001000";
	constant RAM_ADDR 		: std_logic_vector(31 downto 0) := x"00000000";
  	constant SDRAM_ADDR 	: std_logic_vector(31 downto 0) := x"02000000";

    -- Simulated memories
    type dmem_t is array (0 to DMEM_SIZE-1) of Word_t;
    type imem_t is array (0 to IMEM_SIZE-1) of Word_t;
    shared variable dataRAM : dmem_t := (others=>(x"00000000")); 
    constant instructionROM : imem_t:= (
                                --x"ff010113",
                                --x"00112623",
                                --x"00812423",
                                --x"01010413",
                                --x"00002023",
                                --x"00000793",
                                --x"00100713",
                                --x"00e7a223",
                                --x"00a00513",
                                --x"01c000ef",
                                --x"00000793",
                                --x"00078513",
                                --x"00c12083",
                                --x"00812403",
                                --x"01010113",
                                --x"00008067",
                                --x"fe010113",
                                --x"00112e23",
                                --x"00812c23",
                                --x"00912a23",
                                --x"02010413",
                                --x"fea42623",
                                --x"fec42703",
                                --x"00271713",
                                --x"00000793",
                                --x"00f707b3",
                                --x"0007a783",
                                --x"06079463",
                                --x"fec42703",
                                --x"00100793",
                                --x"04e7de63",
                                --x"fec42783",
                                --x"fff78793",
                                --x"00078513",
                                --x"fb9ff0ef",
                                --x"00050493",
                                --x"fec42783",
                                --x"ffe78793",
                                --x"00078513",
                                --x"fa5ff0ef",
                                --x"00050793",
                                --x"00f48733",
                                --x"fec42683",
                                --x"00269693",
                                --x"00000793",
                                --x"00f687b3",
                                --x"00e7a023",
                                --x"fec42703",
                                --x"00271713",
                                --x"00000793",
                                --x"00f707b3",
                                --x"0007a783",
                                --x"0440006f",
                                --x"fec42703",
                                --x"00271713",
                                --x"00000793",
                                --x"00f707b3",
                                --x"0007a783",
                                --x"02f05463",
                                --x"fec42703",
                                --x"00100793",
                                --x"00e7de63",
                                --x"fec42703",
                                --x"00271713",
                                --x"00000793",
                                --x"00f707b3",
                                --x"0007a783",
                                --x"0080006f",
                                --x"fec42783",
                                --x"00078513",
                                --x"01c12083",
                                --x"01812403",
                                --x"01412483",
                                --x"02010113",
                                --x"00008067",
    							-- Fibo Maxi
    							--EV19_LUI(1,x"00000000"),    -- 0  countMax
    							--EV19_ADDI(2,0,IMM32(0)),	-- 4  count = 0
    							--EV19_ADDI(2,2,IMM32(1)),	-- 8  count = count + 1
								--EV19_BLTU(2,1,IMM32(-1*4)), -- 12  while(count < countMax)
  								--
    							--EV19_LUI(1,DELAY_VAL),		-- 16  countMax
    							--EV19_ADDI(2,0,IMM32(0)),	-- 20  count = 0
    							--EV19_ADDI(3,0,IMM32(0)),	-- 24  i1 = 0
    							----EV19_LUI(7,SDRAM_ADDR),		-- 28  i2 = SDRAM_ADDR
    							--EV19_ADDI(7,0,IMM32()),		
    							--EV19_ADDI(4,0,IMM32(36)),	-- 32  N = 36
    							--EV19_ADDI(5,0,IMM32(36)),	-- 36  n = 0
----
    							--EV19_LW(6,7,IMM32(0)),		-- 40  x = SDRAM[i]
								--EV19_SW(6,3,IMM32(0)),	    -- 44  RAM[i] = x
								--EV19_ADDI(2,2,IMM32(1)),	-- 48  count = count + 1
								--EV19_BLTU(2,1,IMM32(-1*4)), -- 52  while(count < countMax)
								--EV19_NOP,
								--EV19_NOP,
								--EV19_NOP,
								--EV19_ADDI(5,0,IMM32(1)),    -- 56  n = n + 1
								--EV19_NOP,
								--EV19_NOP,
								--EV19_NOP,
								--EV19_ADDI(3,3,IMM32(4)),	-- 60  i1 = i1 + 4
								--EV19_NOP,
								--EV19_NOP,
								--EV19_NOP,
								--EV19_ADDI(7,7,IMM32(4)),	-- 64  i2 = i2 + 4
								--EV19_NOP,
								--EV19_NOP,
								--EV19_NOP,
								--EV19_BLTU(5,4,IMM32(-19*4)), -- 68  while(n < N)
								--EV19_NOP,
								--EV19_NOP,
								--EV19_NOP,
								--EV19_BEQ(0,0,IMM32(0)),		-- 72  while(1)
----------------------------------------------------------------------------------------------
								EV19_ADDI(25,0,IMM32(N)),      -- 0   n = 12                    
								EV19_ADDI(24,0,IMM32(0)),      -- 4   i = 0     
								EV19_ADDI(1,0,IMM32(0)),       -- 8   a = 0         
								EV19_ADDI(2,0,IMM32(1)),       -- 12  b = 1           
								EV19_ADDI(3,0,IMM32(0)),       -- 16  c = 0
								EV19_LUI(4,SDRAM_ADDR),	   -- 20  address_i
                                EV19_LUI(23,LEDS_ADDR),    -- 20  address_i
								--EV19_ADDI(4,0, IMM32(4*(N+1))),-- 20	  
								EV19_ADDI(5,0,IMM32(0)),	   -- 24
								------------------------------------------------
								EV19_ADD(3,1,2),               -- 28  c = a + b   
								EV19_ADD(1,0,2),               -- 32  a = b  
								EV19_ADD(2,0,3),               -- 36  b = c 
								EV19_SW(3,4,IMM32(0)),		   -- 40  MEM[address_i] = c SDRAM
								EV19_SW(3,5,IMM32(0)),		   -- 44  MEM[]
								EV19_ADDI(24,24,IMM32(1)),     -- 48  i = i + 1         
								EV19_ADDI(4,4,IMM32(4)),	   -- 52  address_i += 4 
								EV19_ADDI(5,5,IMM32(4)),	   -- 56  address_i += 4     
								EV19_BLT(24,25,IMM32(-8*4)),   -- 60  while(i<n)
								------------------------------------------------
								EV19_ADDI(24,0,IMM32(0)),	   -- 64  i = 0
								EV19_ADDI(5,0,IMM32(0)),	   -- 68  counterDelay = 0
								EV19_LUI(4,SDRAM_ADDR),	   -- 72  address_i
								--EV19_ADDI(4,0, IMM32(4*(N+1))),-- 72		
								EV19_LUI(10,DELAY_VAL),    -- 76  delay
								--EV19_ADDI(10,0,IMM32(20)),     -- 76
								EV19_LW(6,4,IMM32(0)),		   -- 80  x = MEM[address_i]
								--EV19_NOP,
								--EV19_NOP,
								--EV19_NOP,
								--EV19_NOP,
								--EV19_NOP,
								EV19_SB(6,23,IMM32(0)),    -- 80  MEM[N+1] = x --- aca decia reg=0
								EV19_ADDI(4,4,IMM32(4)),	   -- 84  address_i += 4   
								EV19_ADDI(24,24,IMM32(1)),     -- 88  i = i + 1 
------
								EV19_ADDI(5,5,IMM32(1)),	   -- 92  counterDelay ++
								EV19_BLTU(5,10,IMM32(-1*4)),   -- 96  while(counterDelay<delay)
------
								EV19_ADDI(5,0,IMM32(0)),	   -- 100  counterDelay = 0
								EV19_BLT(24,25,IMM32(-7*4)),  -- 104  while(i<n)
								EV19_BEQ(0,0,IMM32(0)),		   -- 110  while(1)
--

    							-- Stores en memoria
    							--EV19_ADDI(30,0,IMM32(30)),		--cantidad a guardar
								--EV19_ADDI(1,0,IMM32(5))	,		--valor a guardar, guarda i+5 en i
								--EV19_ADDI(2,0,IMM32(0))	,		--contador
								--EV19_SW(1,2,IMM32(0))	,		--guardo en memoria
								--EV19_SW(1,2,IMM32(40))	,		--guardo en memoria
								--EV19_ADDI(1,1,IMM32(1))	,		--++
								--EV19_ADDI(2,2,IMM32(4))	,		--++
								--EV19_BLT(2,30,IMM32(-4*4)),		--for contador < cantidad

    							-- LEDS
    							--EV19_ADDI(COUNTER_SHIFTS,0,IMM32(0)),				-- 	0							
    							--EV19_LUI(DELAY,x"017D7000"),				-- 	4		
    							--EV19_ORI(DELAY,DELAY,x"00000740"),					
    							--EV19_ADDI(COUNTER_DELAY,0,IMM32(0)),				-- 	8							
    							--EV19_ADDI(LEDS,0,IMM32(1)),							-- 12					
    							--EV19_ADDI(LEDS_NUM,0,IMM32(32)),						-- 16						
    							----EV19_LUI(10,x"00001000"),							-- 20					
    							--EV19_SW(LEDS,0,IMM32(0)),							-- 24					
    							----EV19_SB(LEDS,0,IMM32(0)),							-- 28					
    							--EV19_SLLI(LEDS,LEDS,1),								-- 32				
    							--EV19_ADDI(COUNTER_SHIFTS,COUNTER_SHIFTS,IMM32(1)),	-- 36									
    							--EV19_ANDI(9,COUNTER_SHIFTS,IMM32(31)),				-- 40				
    							--EV19_BNE(9,0,IMM32(2*4)),							-- 44	
    							--EV19_ADDI(LEDS,0,IMM32(1)),							-- 48	
    							--EV19_ADDI(COUNTER_DELAY,COUNTER_DELAY,IMM32(1)),	-- 52							
    							--EV19_BLTU(COUNTER_DELAY,DELAY,IMM32(-1*4)),			-- 56					
    							--EV19_ADDI(COUNTER_DELAY,0,IMM32(0)),				-- 60				
    							--EV19_JAL(0,IMM32(-9*4)),							-- 64	

                                -- Fibo Maxi
                                -- EV19_ADDI(25,0,IMM32(25)),     -- 0   n = 25                    
                                -- EV19_ADDI(24,0,IMM32(0)),      -- 4   i = 0     
                                -- EV19_ADDI(1,0,IMM32(1)),       -- 8   a = 1         
                                -- EV19_ADDI(2,0,IMM32(1)),       -- 12  b = 1           
                                -- EV19_ADDI(3,0,IMM32(0)),       -- 16  c = 0
                                ---------------------------------------------------
                                -- EV19_ADD(3,1,2),               -- 20  c = a + b   
                                -- EV19_ADD(1,0,2),               -- 24  a = b  
                                -- EV19_ADD(2,0,3),               -- 28  c = b 
                                -- EV19_ADDI(24,24,x"00000001"),  -- 32  i = i + 1               
                                -- EV19_BLT(24,25,IMM32(-4*4)),   -- 36  while(i<n)
                                -- EV19_ADDI(4,0,IMM32(1)),       -- 40
                                -- EV19_SW(5,0,IMM32(76)),        -- 44

                                --   LOAD HAZARD (load a registro) (habia que flushear ~execute~ MEMORY!!!!!! me di cuenta a las 6am :) )
                                --EV19_ADDI(1,0,IMM32(14)),                                              
                                --EV19_SW(1,0,IMM32(0)),       
                                --EV19_ADDI(1,0,IMM32(0)),
                                --EV19_NOP,
                                --EV19_NOP,
                                --EV19_NOP,
                                --EV19_NOP,
                                --EV19_NOP,
                                --EV19_NOP,
                                --EV19_NOP,
                                --EV19_NOP,
                                --EV19_NOP,
                                --EV19_LW(2,0,IMM32(0)),
                                --EV19_ADDI(3,2,IMM32(1)),

                                --   LOAD HAZARD (RAW in memory) 
                                --EV19_ADDI(1,0,IMM32(14)),                                              
                                --EV19_SW(1,0,IMM32(0)),
                                --EV19_LW(2,0,IMM32(0)),     
                                --EV19_NOP,
                                --EV19_NOP,
                                --EV19_NOP,
                                --EV19_NOP,
                                --EV19_NOP,
                                --EV19_NOP,
                                --EV19_NOP,
                                --EV19_NOP,
                                --EV19_NOP,
                                --EV19_LW(2,0,IMM32(0)),
                                --EV19_ADDI(3,2,IMM32(1)),

                                --   LOAD HAZARD (y despues un branch) 
                                --EV19_ADDI(1,0,IMM32(-14)),      -- 0                                                                      
                                --EV19_SW(1,0,IMM32(0)),         -- 4                
                                --EV19_ADDI(1,0,IMM32(0)),       -- 8                    
                                --EV19_NOP,                      -- 12      
                                --EV19_NOP,                      -- 16      
                                --EV19_NOP,                      -- 20      
                                --EV19_NOP,                      -- 24      
                                --EV19_NOP,                      -- 28      
                                --EV19_NOP,                      -- 32      
                                --EV19_NOP,                      -- 36      
                                --EV19_NOP,                      -- 40      
                                --EV19_NOP,                      -- 44      
                                --EV19_LW(2,0,IMM32(0)),         -- 48
                                --EV19_BGE(0,2,IMM32(4*4)),      -- 52
                                --EV19_ADDI(3,0,IMM32(3)),       -- 56
                                --EV19_ADDI(4,0,IMM32(4)),       -- 60
                                --EV19_ADDI(5,0,IMM32(5)),       --



                                -- Fibo Santi
                               --EV19_ADDI(25,0,IMM32(25)),   -- n = 25           0                       
                               --EV19_ADDI(1,0,IMM32(1)),     --                  4       
                               --                                                
                               --EV19_SW(0,0,IMM32(0)),       -- a = 0            8                   
                               --EV19_SW(1,0,IMM32(4)),       -- b = 1            12                   
                               --EV19_SW(0,0,IMM32(8)),       -- i = 0            16                   
                               ---------------------------------------------------                             
                               --EV19_LW(2,0,IMM32(8)),       -- if i % 2 = 0     20                           
                               --EV19_ANDI(2,2,IMM32(1)),     --                  24       
                               --EV19_BNE(2,0,IMM32(6*4)),    --                  28       
                               -------- PARES  -----------------------------------                              
                               --EV19_LW(1,0,IMM32(0)),       --                  32       
                               --EV19_LW(2,0,IMM32(4)),       --                  36       
                               --EV19_ADD(1,1,2),             --                  40       
                               --EV19_SW(1,0,IMM32(0)),       -- a = a + b        44                           
                               --EV19_JAL(0,IMM32(5*4)),      --                  48   
                               ------- IMPARES -----------------------------------
                               --EV19_LW(1,0,IMM32(0)),       --                  52       
                               --EV19_LW(2,0,IMM32(4)),       --                  56       
                               --EV19_ADD(1,1,2),             --                  60       
                               --EV19_SW(1,0,IMM32(4)),       -- b = a + b        64                       
                               ------- COMUN  ------------------------------------
                               --EV19_LW(2,0,IMM32(8)),       --                  68       
                               --EV19_ADDI(1,2,IMM32(1)),     --                  72               
                               --EV19_SW(1,0,IMM32(8)),       -- i = i + 1        76                       
                               --                      
                               --EV19_BLT(1,25,IMM32(-15*4)), ---- while(i<n)                                    
                               --EV19_ADDI(25,24,x"DEADBEEF"),----                                               
                               --  
                                others=> EV19_NOP);


    function log2(arg : positive) return natural is
    variable tmp : positive     := 1;
    variable log : natural      := 0;
    begin
        if arg = 1 then return 0; end if;
        while arg > tmp loop
            tmp := tmp * 2;
         log := log + 1;
        end loop;
        return log;
    end function;

    -------------------------------------------------------------------------------------
    -- Signal to interface core
    signal clk              : STD_LOGIC := '0';
    signal reset            : STD_LOGIC := '0';
    signal dMemReadData     : STD_LOGIC_VECTOR(31 DOWNTO 0) := (others =>'0');
    signal dMemAck          : STD_LOGIC := '0';
    signal dMemWaitReq      : STD_LOGIC := '0';
    signal dMemAddress      : STD_LOGIC_VECTOR(31 DOWNTO 0);
    signal dMemByteEnable   : STD_LOGIC_VECTOR(3 DOWNTO 0);
    signal dMemReadReq      : STD_LOGIC;
    signal dMemWriteReq     : STD_LOGIC;
    signal dMemWriteData    : STD_LOGIC_VECTOR(31 DOWNTO 0);
    signal iMemReadData     : STD_LOGIC_VECTOR(31 DOWNTO 0) := (others =>'0');
    signal iMemAck          : STD_LOGIC;
    signal iMemWaitReq      : STD_LOGIC := '0';
    signal iMemAddress      : STD_LOGIC_VECTOR(31 DOWNTO 0);
    signal iMemByteEnable   : STD_LOGIC_VECTOR(3 DOWNTO 0);
    signal iMemReadReq      : STD_LOGIC;
    -- Probar si se pueden leer los registros desde afuera
    -- signal regAddress    : STD_LOGIC_VECTOR(4 DOWNTO 0);
    -- signal regData       : STD_LOGIC_VECTOR(31 DOWNTO 0);
    -------------------------------------------------------------------------------------
    
    COMPONENT Core
    PORT
    (
        clock               :    IN STD_LOGIC;
        reset               :    IN STD_LOGIC;
        dataMemReadData     :    IN STD_LOGIC_VECTOR(31 DOWNTO 0);
        dataMemAck          :    IN STD_LOGIC;
        dataMemAddress      :    OUT STD_LOGIC_VECTOR(31 DOWNTO 0);
        dataMemByteEnable   :    OUT STD_LOGIC_VECTOR(3 DOWNTO 0);
        dataMemReadReq      :    OUT STD_LOGIC;
        dataMemWriteReq     :    OUT STD_LOGIC;
        dataMemWriteData    :    OUT STD_LOGIC_VECTOR(31 DOWNTO 0);
        instMemReadData     :    IN STD_LOGIC_VECTOR(31 DOWNTO 0);
        instMemAck          :    IN STD_LOGIC;
        instMemAddress      :    OUT STD_LOGIC_VECTOR(31 DOWNTO 0);
        instMemByteEnable   :    OUT STD_LOGIC_VECTOR(3 DOWNTO 0);
        instMemReadReq      :    OUT STD_LOGIC
    );
    END COMPONENT;


begin
    uut: Core
        port map(
                clock               => clk      ,
                reset               => reset ,
                dataMemReadData     => dMemReadData ,
                dataMemAck          => dMemAck  ,
                dataMemAddress      => dMemAddress  ,
                dataMemByteEnable   => dMemByteEnable,
                dataMemReadReq      => dMemReadReq  ,
                dataMemWriteReq     => dMemWriteReq ,
                dataMemWriteData    => dMemWriteData,
                instMemReadData     => iMemReadData,    
                instMemAck          => iMemAck,         
                instMemAddress      => iMemAddress,     
                instMemByteEnable   => iMemByteEnable,
                instMemReadReq      => iMemReadReq                          
            );

    memoryDump: process
    file InstructionMemory : text;
    variable outputLine : line;
    begin
        file_open(InstructionMemory, "../../Bloques/imem/imem.mif", write_mode);

        write(outputLine, string'("WIDTH=32;"));
        writeline(InstructionMemory, outputLine);
        write(outputLine, string'("DEPTH=256;"));
        writeline(InstructionMemory, outputLine);
        write(outputLine, string'("ADDRESS_RADIX=UNS;"));
        writeline(InstructionMemory, outputLine);
        write(outputLine, string'("DATA_RADIX=HEX;"));
        writeline(InstructionMemory, outputLine);
        write(outputLine, string'("CONTENT BEGIN"));
        writeline(InstructionMemory, outputLine);

        dump : for i in 0 to IMEM_SIZE-1 loop
        	write(outputLine,i);
        	write(outputLine,string'(" : "));
            write(outputLine, to_hstring(instructionROM(i)));
            write(outputLine,string'(";"));
            writeline(InstructionMemory, outputLine);
        end loop dump;

        write(outputLine, string'("END;"));
        writeline(InstructionMemory, outputLine);

        file_close(InstructionMemory);
        wait until simulationEnded=true;
        wait;
    end process memoryDump;

    clock: process
    begin
        clk <= '0';
        wait for clk_period / 2;
        clk <= '1';
        wait for clk_period / 2;

        if simulationEnded then
            wait;
        end if;

    end process clock;

    resetPrc: process
    begin
        reset <= '1';
        wait for clk_period * 5;
        wait until rising_edge(Clk);
        reset <= '0';
        wait;
    end process resetPrc;

    -- Cuando cuenta 10 nops seguidos o 50 instrucciones
    -- para la simulación (para evitar loops infinitos)
    stopSimulation: process
    variable nopCount : integer :=0;
    variable instCount : integer :=0;
    variable instAddress : std_logic_vector(31 downto 0) :=(others=>'0');
    begin
        wait until reset='0';

        while simulationEnded=false loop
            wait until rising_edge(Clk);

            -- Count instructions and NOPS
            if iMemAck='1' and iMemAddress/=instAddress then
                -- Count NOP
                if iMemReadData=EV19_NOP then
                    nopCount := nopCount + 1;
                else 
                    nopCount := 0;
                end if;

                instAddress := iMemAddress;
                instCount := instCount + 1;
            end if;

            if (nopCount = 7 or instCount = 1000) then
                --wait until dMemAck='1';
                wait for clk_period*20;
                simulationEnded <= true;
            end if; 
        end loop;
        wait;
    end process stopSimulation;



    -- Contesta el request a la memoria de instrucciones
    iMemAck <= not iMemWaitReq and iMemReadReq;

    iMemPrc: process
    variable word : Word_t;
    variable byte0 : Byte_t;
    variable byte1 : Byte_t;
    variable byte2 : Byte_t;
    variable byte3 : Byte_t;
    begin
        wait until reset='0';
        
        while simulationEnded=false loop
            wait until rising_edge(Clk);

            if iMemReadReq='1' then
            	word  := instructionROM(to_integer(unsigned(iMemAddress(11 downto 2))));
            	if iMemByteEnable(0)='1' then byte0 := word(7 downto 0);   else byte0 := x"00"; end if;
            	if iMemByteEnable(1)='1' then byte1 := word(15 downto 8);  else byte1 := x"00"; end if;
            	if iMemByteEnable(2)='1' then byte2 := word(23 downto 16); else byte2 := x"00"; end if;
            	if iMemByteEnable(3)='1' then byte3 := word(31 downto 24); else byte3 := x"00"; end if;
            	iMemReadData <= byte3 & byte2 & byte1 & byte0; 
            end if;

        end loop;
        wait;
    end process iMemPrc;

    -- Contesta el request a la memoria de datos

  --  dMemAck <= not dMemWaitReq and (dMemWriteReq or dMemReadReq);

    dMemPrc: process
    variable word : Word_t;
    variable byte0 : Byte_t;
    variable byte1 : Byte_t;
    variable byte2 : Byte_t;
    variable byte3 : Byte_t;
    variable tempAddress : Word_t;
    file memoryOperations : text;
    variable operation : line;
    begin
        file_open(memoryOperations, "memoryOperations.txt", write_mode);
        wait until reset='0';
        
        while simulationEnded=false loop


            wait until rising_edge(Clk);
            if dMemAck='1' then
            	dMemAck <= '0';
            	dMemReadData <=(others	=>'0');
            elsif dMemReadReq='1' then
	            word  := dataRAM(to_integer(unsigned(dMemAddress(log2(DMEM_SIZE)+1 downto 2))));
	            if dMemByteEnable(0)='1' then byte0 := word(7 downto 0);   else byte0 := x"00"; end if;
	            if dMemByteEnable(1)='1' then byte1 := word(15 downto 8);  else byte1 := x"00"; end if;
	            if dMemByteEnable(2)='1' then byte2 := word(23 downto 16); else byte2 := x"00"; end if;
	            if dMemByteEnable(3)='1' then byte3 := word(31 downto 24); else byte3 := x"00"; end if;
	            
	            wait for clk_period*5;
	            wait until	rising_edge(clk);
	            dMemAck<='1';
	            dMemReadData <= byte3 & byte2 & byte1 & byte0; 
	            
	            write(operation, string'("READ  "));
	            write(operation, to_hstring(dMemAddress(3 downto 0)));
	            writeline(memoryOperations, operation);
	        elsif dMemWriteReq='1' then
	            word  := dataRAM(to_integer(unsigned(dMemAddress(log2(DMEM_SIZE)+1 downto 2))));
	            tempAddress := dMemAddress;
	            if dMemByteEnable(0)='1' then byte0 := dMemWriteData(7 downto 0);   else byte0 := word(7 downto 0)  ; end if;
	            if dMemByteEnable(1)='1' then byte1 := dMemWriteData(15 downto 8);  else byte1 := word(15 downto 8) ; end if;
	            if dMemByteEnable(2)='1' then byte2 := dMemWriteData(23 downto 16); else byte2 := word(23 downto 16); end if;
	            if dMemByteEnable(3)='1' then byte3 := dMemWriteData(31 downto 24); else byte3 := word(31 downto 24); end if;
	            word  := byte3 & byte2 & byte1 & byte0;

	            wait for clk_period*5;
	            wait until	rising_edge(clk);
	            dMemAck<='1';

	            dataRAM(to_integer(unsigned(tempAddress(log2(DMEM_SIZE)+1 downto 2)))) := word;
	            
	            write(operation, string'("WRITE "));
	            write(operation, to_hstring(dMemAddress(3 downto 0)));
	            writeline(memoryOperations, operation);
            end if;
        end loop;
        file_close(memoryOperations);
        wait;
    end process dMemPrc;

end architecture testbench;
