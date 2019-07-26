LIBRARY ieee;
USE ieee.std_logic_1164.all; 

LIBRARY work;

ENTITY MyGPIO IS 
	PORT
	(
		clock 		:  IN  STD_LOGIC;
		reset 		:  IN  STD_LOGIC;
		address 	:  IN  STD_LOGIC_VECTOR(1 DOWNTO 0);
		byteenable 	:  IN  STD_LOGIC_VECTOR(3 DOWNTO 0);
		read  		:  IN  STD_LOGIC;
		readdata 	:  OUT STD_LOGIC_VECTOR(31 DOWNTO 0);
		write   	:  IN  STD_LOGIC;
		writedata 	:  IN  STD_LOGIC_VECTOR(31 DOWNTO 0);
		waitrequest	:  OUT STD_LOGIC;
		conduit		:  OUT STD_LOGIC_VECTOR(31 DOWNTO 0)
	);
END MyGPIO;

ARCHITECTURE RTL OF MyGPIO IS 

signal regValue	: STD_LOGIC_VECTOR(31 DOWNTO 0);
BEGIN 

	waitrequest <= '0';
	
	conduit <= regValue;

	readdata <= regValue;

	writePrc: process(clock,reset)
	begin
		if reset = '1' then
			regValue <= (others => '0');
		elsif rising_edge(clock) then
			if write = '1' then
				regValue <= writedata;
			end if;
		end if;
	end process writePrc;


END RTL;