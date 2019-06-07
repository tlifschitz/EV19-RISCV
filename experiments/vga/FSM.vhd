library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity FSM is

	port(
		reset	 	: in   std_logic;
		clk		 	: in   std_logic;
		address     : out  std_logic_vector(31 downto 0);
		byteEnable  : out  std_logic_vector(3 downto 0);
		read        : out  std_logic;                    
		write       : out  std_logic;                    
		writeData   : out  std_logic_vector(31 downto 0);
		readData    : in   std_logic_vector(31 downto 0);
		acknowledge : in   std_logic       
	);
	
end entity;

architecture rtl of FSM is

	constant N : integer := 6;
	
	constant SDRAM				: std_logic_vector(31 downto 0) := x"00000000";
	constant CHAR_CONTROL	: std_logic_vector(31 downto 0) := x"04000000";
	constant CHAR_SOURCE		: std_logic_vector(31 downto 0) := x"04100000";
	constant PIXEL_BUFFER	: std_logic_vector(31 downto 0) := x"04200000";
	constant RGB_RESAMPLER	: std_logic_vector(31 downto 0) := x"04300000";
	
	type state_t is (START,W_PIXEL,ACK_PIXEL,W,ACK,STP);
	type array32_t is array (0 to N-1) of std_logic_vector(31 downto 0);
	type array4_t is array (0 to N-1) of std_logic_vector(3 downto 0);

	
	constant addressArr : array32_t :=(x"0004B000",x"0004B004",x"0004B008",x"04100000",x"04100004",x"04100008");
	constant writeDataArr : array32_t :=(x"00000000",x"00000000",x"00000000",x"6c6c6548",x"4952206f",x"21564353");
	constant byteEnableArr : array4_t :=(others=>"1111");

	signal state  : state_t;
	shared variable count : integer range 0 to N := 0;
	shared variable pixelCount : integer := 0;

	
begin

	statePrc: process (clk, reset)
	begin
		if reset = '1' then
			state <= START;
			count := 0;
			pixelCount := 0;
		elsif (rising_edge(clk)) then
			case state is
				when START =>
					state <= W_PIXEL;
				when W_PIXEL =>
					state <= ACK_PIXEL;
					
				when ACK_PIXEL =>
					if acknowledge = '1' then	
						pixelCount := pixelCount + 1;

						if pixelCount=153600 then
							state <= W;
						else
							state <= W_PIXEL;
						end if;
					else
						state <= ACK_PIXEL;
					end if;	

				when W =>
					state <= ACK;

				when ACK =>
					if acknowledge = '1' then	
						count := count + 1;

						if count=N then
							state <= STP;
						else
							state <= W;
						end if;
					else
						state <= ACK;
					end if;	

				when STP =>
					state <= STP;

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
			when W_PIXEL=>
				address <= std_logic_vector(to_unsigned(pixelCount*4,32));
				byteEnable  <= "1111";
				read <= '0';
				write <= '1';
				writeData <= x"F000F000";
			when ACK_PIXEL=>
				address <= std_logic_vector(to_unsigned(pixelCount*4,32));
				byteEnable  <= "1111";
				read <= '0';
				write <= '1';
				writeData <= x"F000F000";
			when W =>
				address <= addressArr(count);
				byteEnable  <= byteEnableArr(count);
				read <= '0';
				write <= '1';
				writeData <= writeDataArr(count);
			when ACK =>
				address <= addressArr(count);
				byteEnable  <= byteEnableArr(count);
				read <= '0';
				write <= '1';
				writeData <= writeDataArr(count);
			when STP =>
				address <= (others => '0');
				byteEnable  <= "0000";
				read <= '0';
				write <= '0';
				writeData <= (others => '0');

		end case;
	end process outputPrc;
	
end rtl;
