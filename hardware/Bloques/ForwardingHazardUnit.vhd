library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use IEEE.math_real.all;
use WORK.EV19_Types.all;
use WORK.EV19_Constants.all;

entity ForwardingHazardUnit is
    port (
            -- Salidas
            ForwardA              : out   std_logic_vector(1 downto 0); -- 
            ForwardB              : out   std_logic_vector(1 downto 0); --
			StallFE               : out   std_logic;                    --
            StallDE               : out   std_logic;                    --
            StallEX               : out   std_logic;                    --
            StallME               : out   std_logic;                    --
            FlushF                : out   std_logic;                    --
            FlushD                : out   std_logic;                    --
			FlushE                : out   std_logic;                    --
            FlushM                : out   std_logic;                    --

         -- Entradas
         Rs1_EX                : in    std_logic_vector(4 downto 0); -- 
         Rs2_EX                : in    std_logic_vector(4 downto 0); -- 
         Rs1_DE                : in    std_logic_vector(4 downto 0); -- 
         Rs2_DE                : in    std_logic_vector(4 downto 0); -- 
         EX_Rd                 : in    std_logic_vector(4 downto 0); -- 
         Rd_ME                 : in    std_logic_vector(4 downto 0); -- 
         Rd_WB                 : in    std_logic_vector(4 downto 0); -- 
         RegWrite_ME           : in    std_logic;                    --
         RegWrite_WB           : in    std_logic;                    --
         MemOp_EX              : in    MemOp_t;                      --
			MemOp_ME              : in    MemOp_t;                      --
			dMemAck				  : in    std_logic;                     --
			doBranch			  : in    std_logic                     --
        );
end entity ForwardingHazardUnit;

architecture behaviour of ForwardingHazardUnit is

	signal StallFE_int     : std_logic;                    --
    signal StallDE_int     : std_logic;                    --
    signal StallEX_int     : std_logic;                    --
    signal StallME_int     : std_logic;                    --

begin

    
    StallFE_int <= '1' when StallDE_int='1' else '0';--'1' when (MemOp_EX=MEMOP_LOAD and EX_Rd=Rs1_DE and Rs1_DE/="00000") or (EX_Rd=Rs2_DE and Rs2_DE/="00000") or (StallME_int='1')  else '0';
    StallDE_int <= '1' when ((MemOp_ME=MEMOP_LOAD or MemOp_ME=MEMOP_LOAD_U) and (Rd_ME=Rs1_EX or Rd_ME=Rs2_EX)) or StallEX_int='1' else '0';--StallME_int;
    StallEX_int <= '1' when (MemOp_ME/=MEMOP_NONE and dMemAck='0') or (StallMe_int='1') else '0';
    StallME_int <= '0';--StallDE_int;
 
    FlushF  <= doBranch;

    FlushD  <= doBranch;

    FlushE  <= '1' when (MemOp_ME=MEMOP_LOAD or MemOp_ME=MEMOP_LOAD_U) and (Rd_ME=Rs1_EX or Rd_ME=Rs2_EX) and StallEX_int='0' else '0';

    FlushM  <= '0';

	ForwardPrcA : process(Rs1_EX,Rd_ME,Rd_WB,RegWrite_ME,RegWrite_WB)
    begin
        if Rs1_EX=Rd_ME and Rd_ME/="00000" and RegWrite_ME='1' then
            ForwardA <= "01";
        elsif Rs1_EX=Rd_WB and Rd_WB/="00000" and RegWrite_WB='1' then
            ForwardA <= "00";
        else
            ForwardA <= "10";
        end if;
    end process ForwardPrcA;

    ForwardPrcB : process(Rs2_EX,Rd_ME,Rd_WB,RegWrite_ME,RegWrite_WB)
    begin
        if Rs2_EX=Rd_ME and Rd_ME/="00000" and RegWrite_ME='1' then
            ForwardB <= "01";
        elsif Rs2_EX=Rd_WB and Rd_WB/="00000" and RegWrite_WB='1' then
            ForwardB <= "00";
        else
            ForwardB <= "10";
        end if;
    end process ForwardPrcB;

    process(StallFE_int,StallDE_int,StallEX_int,StallME_int)
    begin
        StallFE <= StallFE_int;
        StallDE <= StallDE_int;
        StallEX <= StallEX_int;
        StallME <= StallME_int;
    end process;

end architecture behaviour;