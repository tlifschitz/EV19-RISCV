library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity SDRAM_Test2 is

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

architecture rtl of SDRAM_Test2 is

	constant N : integer := 5;
	
	type state_t is (START,W,ACK_W,R,ACK_R);--PAUSE);
	type array_t is array (0 to N-1) of std_logic_vector(31 downto 0);



	constant startAddress : integer := 33554432;
	constant dataArr    : array_t := (x"AABBCCDD",x"00112233",x"FFEEDDCC",x"12345678",x"EEEEEEEE");

	signal state      : state_t;
	signal intAddress : std_logic_vector(31 downto 0);
	shared variable count : integer range 0 to N-1:= 0;
	
	
begin

	statePrc: process (clk, reset)
	begin
		if reset = '1' then
			state <= START;
			count := 0;
		elsif (rising_edge(clk)) then
			case state is
				when START =>
					state <= W;

				when W =>
					state <= ACK_W;

				when ACK_W =>
					if acknowledge = '1' then
						state <= R;
					else
						state <= ACK_W;
					end if;

				when R =>
					state <= ACK_R;

				when ACK_R =>
					if acknowledge = '1' then
						if readData/=dataArr(count) then
							error <= '1';
						else
							error <= '0';
						end if;
						
						if count=4 then
							count := 0;
							state <= W;
						else
							count := count + 1;
							state <= R;
						end if;
					else
						state <= ACK_R;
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
			when W =>
				address <= std_logic_vector(to_unsigned(startAddress+ 12,27));
				byteEnable  <= "1111"; 
				read <= '0';
				write <= '1';
				writeData <= dataArr(0);
			when ACK_W =>
				address <= std_logic_vector(to_unsigned(startAddress + 12,27));
				byteEnable  <= "1111";
				read <= '0';
				write <= '1';
				writeData <= dataArr(0);
			when R =>
				address <= std_logic_vector(to_unsigned(startAddress + 12,27));
				case count is
					when 0 => byteEnable <= "0001";
				   when 1 => byteEnable <= "0010";
				   when 2 => byteEnable <= "0100";
				   when 3 => byteEnable <= "1000";
				   when others => byteEnable <= "0000";
				end case;
				read <= '1';
				write <= '0';
				writeData <= (others => '0');
			when ACK_R =>
				address <= std_logic_vector(to_unsigned(startAddress + 12,27));
				case count is
					when 0 => byteEnable <= "0001";
				   when 1 => byteEnable <= "0010";
				   when 2 => byteEnable <= "0100";
				   when 3 => byteEnable <= "1000";
				   when others => byteEnable <= "0000";
				end case;
				read <= '1';
				write <= '0';
				writeData <= (others => '0');

		end case;
	end process outputPrc;
	
end rtl;
