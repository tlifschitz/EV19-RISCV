library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;

use work.EV19_ISA.all;
use work.EV19_Constants.all;
use work.EV19_Types.all;

entity InstructionROM_Sim is
    port (
        nextPC : in  std_logic_vector(10 downto 0);
		  clk  : in  std_logic;
        instruction : out Word_t
    );
end InstructionROM_Sim;
 
architecture behavioral of InstructionROM_Sim is
    type ROM_t is array (0 to SIMULATED_ROM_SIZE-1) of Word_t;
	 
    -- Aca va el codigo para probar (el others=> NOP tiene que quedar!)
    -- La simulación corta cuando detecta 7 NOPS seguidos asi que no pongas mas de 7 seguidos.
    signal ROM : ROM_t:= (
     EV19_ADDI(1,0,5),
     others=> EV19_NOP);
    
begin
    process (clk) begin
        if rising_edge(clk) then
                instruction <= ROM(conv_integer(nextPC(7 downto 2)));
        end if;
    end process;
end behavioral;