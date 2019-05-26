library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use IEEE.math_real.all;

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
	
	COMPONENT Fetch
	PORT
	(
		BranchTarget	:	 IN STD_LOGIC_VECTOR(31 DOWNTO 0);
		DoBranch		:	 IN STD_LOGIC;
		Stall			:	 IN STD_LOGIC;
		Clear			:	 IN STD_LOGIC;
		RESET			:	 IN STD_LOGIC;
		Clk				:	 IN STD_LOGIC;
		Instruction		:	 OUT STD_LOGIC_VECTOR(31 DOWNTO 0);
		PC				:	 OUT STD_LOGIC_VECTOR(31 DOWNTO 0)
	);
END COMPONENT;


begin
	uut: Fetch
		port map(
				BranchTarget=> BranchTarget	,		
				DoBranch	=> DoBranch		,
				Stall		=> Stall		,
				Clear		=> Clear		,
				RESET		=> RESET		,
				Clk			=> Clk			,
				Instruction	=> Instruction	,
				PC			=> PC						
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

	stimulus: process
	begin
		wait until rising_edge(Clk);
		reset <= '1';
		wait for clk_period * 4;
		wait until rising_edge(Clk);
		reset <= '0';


		wait until PC = x"00000010" and rising_edge(Clk);
		DoBranch <= '1';
		BranchTarget <= x"000000FF";
		wait until rising_edge(Clk);
		DoBranch <= '0';

		wait until PC = x"0000010F" and rising_edge(Clk);
		simulationEnded <= true;
		wait;
	end process stimulus;

end architecture testbench;
