LIBRARY ieee;
USE ieee.std_logic_1164.all; 
LIBRARY work;
USE work.FractalPackage.all;




ENTITY FractalGenerator IS 
	generic (	TEST_GENERIC : INTEGER := 10;
				FractalType : STRING(1 to 10) := "MANDELBROT");
	PORT
	(
		clock 		:  IN  STD_LOGIC;
		reset 		:  IN  STD_LOGIC;

		slaveAddress 		:  IN  STD_LOGIC_VECTOR(5 DOWNTO 0);
		slaveByteenable 	:  IN  STD_LOGIC_VECTOR(3 DOWNTO 0);
		slaveRead  			:  IN  STD_LOGIC;
		slaveReaddata 		:  OUT STD_LOGIC_VECTOR(31 DOWNTO 0);
		slaveWrite   		:  IN  STD_LOGIC;
		slaveWritedata 		:  IN  STD_LOGIC_VECTOR(31 DOWNTO 0);
		slaveWaitrequest	:  OUT STD_LOGIC;

		masterAddress 		:  OUT  STD_LOGIC_VECTOR(31 DOWNTO 0);
		masterByteenable 	:  OUT  STD_LOGIC_VECTOR(3 DOWNTO 0);
		masterWrite   		:  OUT  STD_LOGIC;
		masterWritedata 	:  OUT  STD_LOGIC_VECTOR(31 DOWNTO 0);
		masterWaitrequest	:  IN   STD_LOGIC
	);
END FractalGenerator;

ARCHITECTURE RTL OF FractalGenerator IS 


signal x0				 : STD_LOGIC_VECTOR(31 DOWNTO 0);
signal y0				 : STD_LOGIC_VECTOR(31 DOWNTO 0);
signal x1				 : STD_LOGIC_VECTOR(31 DOWNTO 0);
signal y1				 : STD_LOGIC_VECTOR(31 DOWNTO 0);
signal maxIter			 : STD_LOGIC_VECTOR(31 DOWNTO 0);
signal width			 : STD_LOGIC_VECTOR(31 DOWNTO 0);
signal height			 : STD_LOGIC_VECTOR(31 DOWNTO 0);
signal control			 : STD_LOGIC_VECTOR(31 DOWNTO 0);
signal status			 : STD_LOGIC_VECTOR(31 DOWNTO 0);


signal addressedRegister : STD_LOGIC_VECTOR(31 DOWNTO 0);

signal writeData         : STD_LOGIC_VECTOR(31 DOWNTO 0);

BEGIN 


-- readdata mux
-- busy_flag <= '0' when state = idle else '1';
-- overflow_flag <= '0';
-- status <= "0000000000000000000000000000000" & busy_flag;

	slaveWaitrequest <= '0';

	readPrc: process(slaveAddress,x0,y0,x1,y1,maxIter,width,height,control,status)
	begin
		case slaveAddress(5 downto 2) is
			when "0000" => slaveReaddata <= x0;
			when "0001" => slaveReaddata <= y0;
			when "0010" => slaveReaddata <= x1;
			when "0011" => slaveReaddata <= y1;
			when "0100" => slaveReaddata <= maxIter;
			when "0101" => slaveReaddata <= width;
			when "0110" => slaveReaddata <= height;
			when "0111" => slaveReaddata <= control;
			when "1000" => slaveReaddata <= status;
			when others => slaveReaddata <= (others => '0');
		end case;
	end process readPrc;


	writePrc: process(clock, reset)
	begin
		if reset = '1' then
			x0		<= (others => '0');
			y0		<= (others => '0');
			x1		<= (others => '0');
			y1		<= (others => '0');
			maxIter	<= (others => '0');
			width	<= (others => '0');
			height	<= (others => '0');
			control	<= (others => '0');
			status	<= (others => '0');
		elsif rising_edge(clock) then
			if slaveWrite = '1' then
				case slaveAddress(5 downto 2) is
					when "0000" => x0		<= slaveWritedata;
					when "0001" => y0		<= slaveWritedata;
					when "0010" => x1		<= slaveWritedata;
					when "0011" => y1		<= slaveWritedata;
					when "0100" => maxIter 	<= slaveWritedata;
					when "0101" => width	<= slaveWritedata;
					when "0110" => height	<= slaveWritedata;
					when "0111" => control 	<= slaveWritedata;
					when "1000" => status	<= slaveWritedata;
					when others => 
				end case;
			end if;
		end if;
	end process writePrc;

END RTL;
--LIBRARY ieee;
--USE ieee.std_logic_1164.all; 
--LIBRARY work;
--USE work.FractalPackage.all;
--
--
--
--
--ENTITY FractalGenerator IS 
--	generic (	TEST_GENERIC : INTEGER := 10;
--				FractalType : STRING(1 to 10) := "MANDELBROT");
--	PORT
--	(
--		clock 		:  IN  STD_LOGIC;
--		reset 		:  IN  STD_LOGIC;
--
--		slaveAddress 		:  IN  STD_LOGIC_VECTOR(5 DOWNTO 0);
--		slaveByteenable 	:  IN  STD_LOGIC_VECTOR(3 DOWNTO 0);
--		slaveRead  			:  IN  STD_LOGIC;
--		slaveReaddata 		:  OUT STD_LOGIC_VECTOR(31 DOWNTO 0);
--		slaveWrite   		:  IN  STD_LOGIC;
--		slaveWritedata 		:  IN  STD_LOGIC_VECTOR(31 DOWNTO 0);
--		slaveWaitrequest	:  OUT STD_LOGIC;
--
--		masterAddress 		:  OUT  STD_LOGIC_VECTOR(31 DOWNTO 0);
--		masterByteenable 	:  OUT  STD_LOGIC_VECTOR(3 DOWNTO 0);
--		masterWrite   		:  OUT  STD_LOGIC;
--		masterWritedata 	:  OUT  STD_LOGIC_VECTOR(31 DOWNTO 0);
--		masterWaitrequest	:  IN   STD_LOGIC
--	);
--END FractalGenerator;
--
--ARCHITECTURE RTL OF FractalGenerator IS 
--
--
--signal x0				 : STD_LOGIC_VECTOR(31 DOWNTO 0);
--signal y0				 : STD_LOGIC_VECTOR(31 DOWNTO 0);
--signal x1				 : STD_LOGIC_VECTOR(31 DOWNTO 0);
--signal y1				 : STD_LOGIC_VECTOR(31 DOWNTO 0);
--signal maxIter			 : STD_LOGIC_VECTOR(31 DOWNTO 0);
--signal width			 : STD_LOGIC_VECTOR(31 DOWNTO 0);
--signal height			 : STD_LOGIC_VECTOR(31 DOWNTO 0);
--signal control			 : STD_LOGIC_VECTOR(31 DOWNTO 0);
--signal status			 : STD_LOGIC_VECTOR(31 DOWNTO 0);
--
--
--signal addressedRegister : STD_LOGIC_VECTOR(31 DOWNTO 0);
--
--signal writeData         : STD_LOGIC_VECTOR(31 DOWNTO 0);
--
--BEGIN 
--
--
---- readdata mux
---- busy_flag <= '0' when state = idle else '1';
---- overflow_flag <= '0';
---- status <= "0000000000000000000000000000000" & busy_flag;
--
--	regSelect: process(slaveAddress,x0,y0,x1,y1,maxIter,width,height,control,status)
--	begin
--		case slaveAddress(5 downto 2) is
--			when "0001" => addressedRegister <= x0;
--			when "0010" => addressedRegister <= y0;
--			when "0011" => addressedRegister <= x1;
--			when "0100" => addressedRegister <= y1;
--			when "0101" => addressedRegister <= maxIter;
--			when "0110" => addressedRegister <= width;
--			when "0111" => addressedRegister <= height;
--			when "1000" => addressedRegister <= control;
--			when "1001" => addressedRegister <= status;
--			when others => addressedRegister <= (others => '0');
--		end case;
--	end process regSelect;
--
--	slaveReaddata <= addressedRegister;
--
--	writeData(7 downto 0)   <= slaveWritedata(7 downto 0)   when slaveByteenable(0) = '1' else addressedRegister(7 downto 0);
--	writeData(15 downto 8)  <= slaveWritedata(15 downto 8)  when slaveByteenable(1) = '1' else addressedRegister(15 downto 8);
--	writeData(23 downto 16) <= slaveWritedata(23 downto 16) when slaveByteenable(2) = '1' else addressedRegister(23 downto 16);
--	writeData(31 downto 24) <= slaveWritedata(31 downto 24) when slaveByteenable(3) = '1' else addressedRegister(31 downto 24);
--
--	slavePrc: process(clock, reset)
--	begin
--		if reset = '1' then
--			x0		<= (others => '0');
--			y0		<= (others => '0');
--			x1		<= (others => '0');
--			y1		<= (others => '0');
--			maxIter	<= (others => '0');
--			width	<= (others => '0');
--			height	<= (others => '0');
--			control	<= (others => '0');
--			status	<= (others => '0');
--		elsif rising_edge(clock) then
--			if slaveWrite = '1' then
--				case slaveAddress(5 downto 2) is
--					when "0001" => x0		<= slaveWritedata;
--					when "0010" => y0		<= slaveWritedata;
--					when "0011" => x1		<= slaveWritedata;
--					when "0100" => y1		<= slaveWritedata;
--					when "0101" => maxIter 	<= slaveWritedata;
--					when "0110" => width	<= slaveWritedata;
--					when "0111" => height	<= slaveWritedata;
--					when "1000" => control 	<= slaveWritedata;
--					when "1001" => status	<= slaveWritedata;
--					when others => 
--				end case;
--			end if;
--		end if;
--	end process slavePrc;
--
--END RTL;