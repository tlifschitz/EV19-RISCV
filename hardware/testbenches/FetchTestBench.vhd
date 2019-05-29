library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use IEEE.math_real.all;
use work.EV19_Constants.all;
use work.EV19_Types.all;
use work.EV19_ISA.all;

entity FetchTestBench is
end entity FetchTestBench;

architecture testbench of FetchTestBench is

	constant clk_period : time := 10 ns;

	signal BranchTarget	: STD_LOGIC_VECTOR(31 DOWNTO 0);
	signal DoBranch		: STD_LOGIC := '0';
	signal Stall		: STD_LOGIC := '0';
	signal Clear		: STD_LOGIC := '0';
	signal RESET		: STD_LOGIC := '0';
	signal Clk			: STD_LOGIC := '0';
	signal Instruction	: STD_LOGIC_VECTOR(31 DOWNTO 0);
	signal PC			: STD_LOGIC_VECTOR(31 DOWNTO 0);
	signal simulationEnded : boolEAN := false;
	signal iMemReadData	    : STD_LOGIC_VECTOR(31 DOWNTO 0) := (others =>'0');
	signal iMemAck			: STD_LOGIC := '0';
	signal iMemAddress		: STD_LOGIC_VECTOR(11 DOWNTO 0);
	signal iMemByteEnable	: STD_LOGIC_VECTOR(3 DOWNTO 0);
	signal iMemReadReq		: STD_LOGIC;

	type imem_t is array (0 to IMEM_SIZE-1) of Word_t;
    signal instructionROM : imem_t:= (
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

	COMPONENT Fetch
	PORT
	(
		BranchTarget	:	 IN STD_LOGIC_VECTOR(31 DOWNTO 0);
		DoBranch		:	 IN STD_LOGIC;
		iMemReadData	: 	 IN STD_LOGIC_VECTOR(31 DOWNTO 0);
	    iMemAck			:    IN STD_LOGIC;
		clock			:	 IN STD_LOGIC;
		reset			:	 IN STD_LOGIC;
		flush			:	 IN STD_LOGIC;
		stall			:	 IN STD_LOGIC;
		Instruction		:	 OUT STD_LOGIC_VECTOR(31 DOWNTO 0);
		PC				:	 OUT STD_LOGIC_VECTOR(31 DOWNTO 0);
		iMemAddress		: STD_LOGIC_VECTOR(11 DOWNTO 0);
		iMemByteEnable	: STD_LOGIC_VECTOR(3 DOWNTO 0);
		iMemReadReq		: STD_LOGIC
	);
END COMPONENT;


begin
	uut: Fetch
		port map(
			BranchTarget	=> BranchTarget,
			DoBranch		=> DoBranch,	
			iMemReadData	=> iMemReadData,
			iMemAck			=> iMemAck,		
			clock			=> clock,		
			reset			=> reset,		
			flush			=> flush,		
			stall			=> stall,			
			Instruction		=> Instruction,
			PC				=> PC,			
			iMemAddress		=> iMemAddress,	
			iMemByteEnable	=> iMemByteEnable,
			iMemReadReq		=> iMemReadReq			
			);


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
				word  := RAM(to_integer(unsigned(iMemAddress(11 downto 2))));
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

end architecture testbench;
