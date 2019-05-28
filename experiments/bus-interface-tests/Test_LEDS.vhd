library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity Test_LEDS is

	port(
		reset	 	: in   std_logic;
		clk		 	: in   std_logic;
		address     : out  std_logic_vector(26 downto 0);
		byteEnable  : out  std_logic_vector(3 downto 0); 
		read        : out  std_logic;                    
		write       : out  std_logic;                    
		writeData   : out  std_logic_vector(31 downto 0);
		error       : out  std_logic;   
		readData    : in   std_logic_vector(31 downto 0);
		acknowledge : in   std_logic       
	);
	
end entity;

architecture rtl of Test_LEDS is

	constant N : integer := 5;
	
	type state_t is (START,UPDATE,WAIT_ACK,DELAY);--PAUSE);
	type array_t is array (0 to N-1) of std_logic_vector(31 downto 0);



	constant ledsAddress : std_logic_vector(26 downto 0) := "001000000000000001000000000";
	constant SECOND : integer := 50000000;
	constant ONE : unsigned(31 downto 0) := x"00000001";
	shared variable delayCount : integer range 0 to SECOND-1:= 0;
	shared variable ledNumber   : integer range 0 to 7:= 0;
	
	
	
	signal state      : state_t;

	
	
begin

	statePrc: process (clk, reset)
	begin
		if reset = '1' then
			state <= START;
			
		elsif (rising_edge(clk)) then
			case state is
				when START =>
					state <= UPDATE;
					delayCount := 0;
					ledNumber := 0;
				when UPDATE =>
					state <= DELAY;

				when WAIT_ACK =>
					if acknowledge = '1' then
						state <= DELAY;
					else
						state <= WAIT_ACK;
					end if;

				when DELAY =>
					delayCount := delayCount + 1;
					if delayCount=SECOND then
						delayCount := 0;
						
						ledNumber := ledNumber + 1;
						if ledNumber=8 then
							ledNumber := 0;
						end if;
						
						state <= UPDATE;
					else
						state <= DELAY;
					end if;
			end case;
		end if;
	end process statePrc;


	outputPrc: process (state)
	begin
	
		case state is
			when START =>
				address <= (others => '0');
				byteEnable  <= "0000";
				read <= '0';
				write <= '0';
				writeData <= (others => '0');
			when UPDATE =>
				address <= ledsAddress;
				byteEnable  <= "0001";
				read <= '0';
				write <= '1';
				writeData <=  std_logic_vector(shift_left(ONE, ledNumber));
			when WAIT_ACK =>
				address <= ledsAddress;
				byteEnable  <= "0001";
				read <= '0';
				write <= '1';
				writeData <=  std_logic_vector(shift_left(ONE, ledNumber));
			when DELAY =>
				address <= (others => '0');
				byteEnable  <= "0000";
				read <= '0';
				write <= '0';
				writeData <= (others => '0');
		end case;
	end process outputPrc;
	
end rtl;
