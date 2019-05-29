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
	constant IMEM_SIZE : integer := 128;
	signal simulationEnded : boolean := false;


	function IMM32(value: integer) return std_logic_vector is
	begin
		return std_logic_vector(to_signed(value,32));
	end function;

	-- Simulated memories
	type dmem_t is array (0 to DMEM_SIZE-1) of Word_t;
    type imem_t is array (0 to IMEM_SIZE-1) of Word_t;
    shared variable dataRAM : dmem_t := (others=>(x"DEADBEEF")); 
	constant instructionROM : imem_t:= (
    							EV19_ADDI(1,0,x"00000211"), --
    							EV19_LUI(2,x"00002000"),
    							EV19_OR(3,1,2),
    							EV19_SH(3,0,x"00000000"),   -- 
    							EV19_ADDI(1,0,x"00000433"), --
    							EV19_LUI(2,x"00004000"),
    							EV19_OR(3,1,2),
    							EV19_SH(3,0,x"00000002"),   -- 
    							
    							EV19_LB(2,0,x"00000000"),   -- 
    							EV19_LB(3,0,x"00000001"),   -- 
    							EV19_LB(4,0,x"00000002"),   -- 
    							EV19_LB(5,0,IMM32(3)),   -- 
    							EV19_SW(0,0,x"00000000"),   -- 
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
	signal clk		: STD_LOGIC := '0';
	signal reset			: STD_LOGIC := '0';
	signal dMemReadData	    : STD_LOGIC_VECTOR(31 DOWNTO 0) := (others =>'0');
	signal dMemAck			: STD_LOGIC := '0';
	signal dMemAddress		: STD_LOGIC_VECTOR(31 DOWNTO 0);
	signal dMemByteEnable	: STD_LOGIC_VECTOR(3 DOWNTO 0);
	signal dMemReadReq		: STD_LOGIC;
	signal dMemWriteReq	    : STD_LOGIC;
	signal dMemWriteData	: STD_LOGIC_VECTOR(31 DOWNTO 0);
	signal iMemReadData	    : STD_LOGIC_VECTOR(31 DOWNTO 0) := (others =>'0');
	signal iMemAck			: STD_LOGIC := '0';
	signal iMemAddress		: STD_LOGIC_VECTOR(31 DOWNTO 0);
	signal iMemByteEnable	: STD_LOGIC_VECTOR(3 DOWNTO 0);
	signal iMemReadReq		: STD_LOGIC;
	-- Probar si se pueden leer los registros desde afuera
	-- signal regAddress	: STD_LOGIC_VECTOR(4 DOWNTO 0);
	-- signal regData		: STD_LOGIC_VECTOR(31 DOWNTO 0);
	-------------------------------------------------------------------------------------
	--function IMM32(value : integer := 0) return std_logic_vector is
    --begin
    --    return std_logic_vector(to_signed(value,32));
    --end function;

	-------------------------------------------------------------------------------------
	
	COMPONENT Core
	PORT
	(
		clock				:	 IN STD_LOGIC;
		reset				:	 IN STD_LOGIC;
		dataMemReadData		:	 IN STD_LOGIC_VECTOR(31 DOWNTO 0);
		dataMemAck			:	 IN STD_LOGIC;
		dataMemAddress		:	 OUT STD_LOGIC_VECTOR(31 DOWNTO 0);
		dataMemByteEnable	:	 OUT STD_LOGIC_VECTOR(3 DOWNTO 0);
		dataMemReadReq		:	 OUT STD_LOGIC;
		dataMemWriteReq		:	 OUT STD_LOGIC;
		dataMemWriteData	:	 OUT STD_LOGIC_VECTOR(31 DOWNTO 0);
		instMemReadData		:	 IN STD_LOGIC_VECTOR(31 DOWNTO 0);
		instMemAck			:	 IN STD_LOGIC;
		instMemAddress		:	 OUT STD_LOGIC_VECTOR(31 DOWNTO 0);
		instMemByteEnable	:	 OUT STD_LOGIC_VECTOR(3 DOWNTO 0);
		instMemReadReq		:	 OUT STD_LOGIC
	);
	END COMPONENT;


begin
	


	uut: Core
		port map(
				clock				=> clk		,
				reset				=> reset ,
				dataMemReadData		=> dMemReadData	,
				dataMemAck			=> dMemAck	,
				dataMemAddress		=> dMemAddress	,
				dataMemByteEnable	=> dMemByteEnable,
				dataMemReadReq		=> dMemReadReq	,
				dataMemWriteReq		=> dMemWriteReq	,
				dataMemWriteData	=> dMemWriteData,
				instMemReadData		=> iMemReadData,	
				instMemAck			=> iMemAck,			
				instMemAddress		=> iMemAddress,		
				instMemByteEnable  	=> iMemByteEnable,
				instMemReadReq		=> iMemReadReq							
			);

	memoryDump: process
	file InstructionMemory : text;
	variable outputLine : line;
	begin
		file_open(InstructionMemory, "iMem.txt", write_mode);
		dump : for i in 0 to IMEM_SIZE-1 loop
			write(outputLine, instructionROM(i), right, 32);
			writeline(InstructionMemory, outputLine);
		end loop dump;
		file_close(InstructionMemory);
		wait until simulationEnded=true;
		--wait;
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
	begin
		wait until reset='0';

		while simulationEnded=false loop
			wait until rising_edge(Clk);
			-- Count NOP
			if iMemReadData=EV19_NOP then
				nopCount := nopCount + 1;
			else 
				nopCount := 0;
			end if;

			-- Count instruction
			if iMemAck='1' then
				instCount := instCount + 1;
			end if;

			if nopCount = 7 or instCount = 50 then
				simulationEnded <= true;
			end if;	
		end loop;
		wait;
	end process stopSimulation;




	-- Contesta el request a la memoria de instrucciones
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
			iMemAck <= '0';
			if iMemReadReq='1' then
				word  := instructionROM(to_integer(unsigned(iMemAddress(11 downto 2))));
				if iMemByteEnable(0)='1' then byte0 := word(7 downto 0);   else byte0 := x"00"; end if;
				if iMemByteEnable(1)='1' then byte1 := word(15 downto 8);  else byte1 := x"00"; end if;
				if iMemByteEnable(2)='1' then byte2 := word(23 downto 16); else byte2 := x"00"; end if;
				if iMemByteEnable(3)='1' then byte3 := word(31 downto 24); else byte3 := x"00"; end if;
				iMemReadData <= byte3 & byte2 & byte1 & byte0;
				-- Instruction ROM latency is only 1 cycle
				--wait for clk_period * 3;
				--wait until rising_edge(Clk);
				iMemAck <= '1';
			end if;
		end loop;
		wait;
	end process iMemPrc;

	-- Contesta el request a la memoria de datos
	dMemPrc: process
    variable word : Word_t;
    variable byte0 : Byte_t;
    variable byte1 : Byte_t;
    variable byte2 : Byte_t;
    variable byte3 : Byte_t;
	begin
		wait until reset='0';
		
		while simulationEnded=false loop
			wait until rising_edge(Clk);
			dMemAck <= '0';
			if dMemReadReq='1' then
				word  := dataRAM(to_integer(unsigned(dMemAddress(log2(DMEM_SIZE)+2 downto 2))));
				if dMemByteEnable(0)='1' then byte0 := word(7 downto 0);   else byte0 := x"00"; end if;
				if dMemByteEnable(1)='1' then byte1 := word(15 downto 8);  else byte1 := x"00"; end if;
				if dMemByteEnable(2)='1' then byte2 := word(23 downto 16); else byte2 := x"00"; end if;
				if dMemByteEnable(3)='1' then byte3 := word(31 downto 24); else byte3 := x"00"; end if;
				dMemReadData <= byte3 & byte2 & byte1 & byte0;
				--wait for clk_period * 3;
				--wait until rising_edge(Clk);
				dMemAck <= '1';
			elsif dMemWriteReq='1' then
				word  := dataRAM(to_integer(unsigned(dMemAddress(log2(DMEM_SIZE)+2 downto 2))));
				if dMemByteEnable(0)='1' then byte0 := dMemWriteData(7 downto 0);   else byte0 := word(7 downto 0)  ; end if;
				if dMemByteEnable(1)='1' then byte1 := dMemWriteData(15 downto 8);  else byte1 := word(15 downto 8) ; end if;
				if dMemByteEnable(2)='1' then byte2 := dMemWriteData(23 downto 16); else byte2 := word(23 downto 16); end if;
				if dMemByteEnable(3)='1' then byte3 := dMemWriteData(31 downto 24); else byte3 := word(31 downto 24); end if;
				word  := byte3 & byte2 & byte1 & byte0;
				dataRAM(to_integer(unsigned(dMemAddress(11 downto 2)))) := word;
				--wait for clk_period * 3;
				--wait until rising_edge(Clk);
				dMemAck <= '1';
			end if;
		end loop;
		wait;
	end process dMemPrc;

end architecture testbench;
