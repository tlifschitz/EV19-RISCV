library ieee;
library work;

use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use IEEE.math_real.all;
use work.EV19_Constants.all;
use work.EV19_Types.all;
use work.EV19_ISA.all;

use work.all;

entity CoreTestBench is
end entity CoreTestBench;

architecture testbench of CoreTestBench is

	constant clk_period : time := 10 ns;
	signal simulationEnded : boolEAN := false;

	signal clk				: STD_LOGIC;
	signal reset			: STD_LOGIC;
	signal dMemReadData	    : STD_LOGIC_VECTOR(31 DOWNTO 0) := (others =>'0');
	signal dMemAck			: STD_LOGIC := '0';
	signal dMemAddress		: STD_LOGIC_VECTOR(11 DOWNTO 0);
	signal dMemByteEnable	: STD_LOGIC_VECTOR(3 DOWNTO 0);
	signal dMemReadReq		: STD_LOGIC;
	signal dMemWriteReq	    : STD_LOGIC;
	signal dMemWriteData	: STD_LOGIC_VECTOR(31 DOWNTO 0);
	signal Instruction_F	: STD_LOGIC_VECTOR(31 DOWNTO 0);
	
	COMPONENT Core
	PORT
	(
		clk				:	 IN STD_LOGIC;
		reset			:	 IN STD_LOGIC;
		dMemReadData	:	 IN STD_LOGIC_VECTOR(31 DOWNTO 0);
		dMemAck			:	 IN STD_LOGIC;
		dMemAddress		:	 OUT STD_LOGIC_VECTOR(11 DOWNTO 0);
		dMemByteEnable	:	 OUT STD_LOGIC_VECTOR(3 DOWNTO 0);
		dMemReadReq		:	 OUT STD_LOGIC;
		dMemWriteReq	:	 OUT STD_LOGIC;
		dMemWriteData	:	 OUT STD_LOGIC_VECTOR(31 DOWNTO 0);
		Instruction_F		:	 OUT STD_LOGIC_VECTOR(31 DOWNTO 0)
	);
	END COMPONENT;


begin
	uut: Core
		port map(
				clk				=> clk		,
				reset			=> reset ,
				dMemReadData	=> dMemReadData	,
				dMemAck			=> dMemAck	,
				dMemAddress		=> dMemAddress	,
				dMemByteEnable	=> dMemByteEnable,
				dMemReadReq		=> dMemReadReq	,
				dMemWriteReq	=> dMemWriteReq	,
				dMemWriteData	=> dMemWriteData,
				Instruction_F   => Instruction_F						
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

	-- Cuando cuenta 7 nops seguidos para la simulación
	stopSimulation: process
	variable nopCount : integer :=0;
	begin
		wait until reset='0';

		while simulationEnded=false loop
			wait until rising_edge(Clk);
			if Instruction_F=EV19_NOP then
				nopCount := nopCount + 1;
				if nopCount = 7 then
					simulationEnded <= true;
				end if;
			else 
				nopCount := 0;
			end if;
			
		end loop;
		wait;
	end process stopSimulation;

	-- Contesta el request a la memoria
	memInterface: process
	type RAM_t is array (0 to 1024) of Word_t;
    variable RAM : RAM_t := (others=>(others=>'0'));
	begin
		wait until reset='0';
		
		while simulationEnded=false loop
			wait until rising_edge(Clk);
			dMemAck <= '0';
			if dMemReadReq='0' then
				dMemReadData <= RAM(to_integer(unsigned(dMemAddress(11 downto 2))));
				dMemAck <= '1';
			elsif dMemWriteReq='1' then
				RAM(to_integer(unsigned(dMemAddress(11 downto 2)))) := dMemWriteData;
				dMemAck <= '1';
			end if;
		end loop;
		wait;
	end process memInterface;

end architecture testbench;
