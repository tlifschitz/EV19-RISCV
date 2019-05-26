-- Copyright (C) 2018  Intel Corporation. All rights reserved.
-- Your use of Intel Corporation's design tools, logic functions 
-- and other software and tools, and its AMPP partner logic 
-- functions, and any output files from any of the foregoing 
-- (including device programming or simulation files), and any 
-- associated documentation or information are expressly subject 
-- to the terms and conditions of the Intel Program License 
-- Subscription Agreement, the Intel Quartus Prime License Agreement,
-- the Intel FPGA IP License Agreement, or other applicable license
-- agreement, including, without limitation, that your use is for
-- the sole purpose of programming logic devices manufactured by
-- Intel and sold by Intel or its authorized distributors.  Please
-- refer to the applicable agreement for further details.

-- PROGRAM		"Quartus Prime"
-- VERSION		"Version 18.1.0 Build 625 09/12/2018 SJ Lite Edition"
-- CREATED		"Sun May 26 02:23:13 2019"

LIBRARY ieee;
USE ieee.std_logic_1164.all; 

LIBRARY work;

ENTITY Core IS 
	PORT
	(
		CLK :  IN  STD_LOGIC;
		dMemAck :  IN  STD_LOGIC;
		reset :  IN  STD_LOGIC;
		dMemReadData :  IN  STD_LOGIC_VECTOR(31 DOWNTO 0);
		dMemReadReq :  OUT  STD_LOGIC;
		dMemWriteReq :  OUT  STD_LOGIC;
		dMemAddress :  OUT  STD_LOGIC_VECTOR(11 DOWNTO 0);
		dMemByteEnable :  OUT  STD_LOGIC_VECTOR(3 DOWNTO 0);
		dMemWriteData :  OUT  STD_LOGIC_VECTOR(31 DOWNTO 0);
		Instruction_F :  OUT  STD_LOGIC_VECTOR(31 DOWNTO 0)
	);
END Core;

ARCHITECTURE bdf_type OF Core IS 

COMPONENT decode
	PORT(RegWrite_WB : IN STD_LOGIC;
		 clk : IN STD_LOGIC;
		 reset : IN STD_LOGIC;
		 flush : IN STD_LOGIC;
		 stall : IN STD_LOGIC;
		 InstD : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
		 PC_DE : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
		 Rd_WB : IN STD_LOGIC_VECTOR(4 DOWNTO 0);
		 Result_WB : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
		 RegWrite_EX : OUT STD_LOGIC;
		 WbSource_EX : OUT STD_LOGIC;
		 AluSrcA_EX : OUT STD_LOGIC;
		 AluSrcB_EX : OUT STD_LOGIC;
		 AluOp_EX : OUT STD_LOGIC_VECTOR(3 DOWNTO 0);
		 BranchType_EX : OUT STD_LOGIC_VECTOR(1 DOWNTO 0);
		 CompareType_EX : OUT STD_LOGIC_VECTOR(2 DOWNTO 0);
		 Immediate_EX : OUT STD_LOGIC_VECTOR(31 DOWNTO 0);
		 MemOp_EX : OUT STD_LOGIC_VECTOR(1 DOWNTO 0);
		 MemSize_EX : OUT STD_LOGIC_VECTOR(1 DOWNTO 0);
		 PC_EX : OUT STD_LOGIC_VECTOR(31 DOWNTO 0);
		 Rd_EX : OUT STD_LOGIC_VECTOR(4 DOWNTO 0);
		 Rs1_EX : OUT STD_LOGIC_VECTOR(4 DOWNTO 0);
		 Rs1Data_EX : OUT STD_LOGIC_VECTOR(31 DOWNTO 0);
		 Rs2_EX : OUT STD_LOGIC_VECTOR(4 DOWNTO 0);
		 Rs2Data_EX : OUT STD_LOGIC_VECTOR(31 DOWNTO 0)
	);
END COMPONENT;

COMPONENT execute
	PORT(RegWrite_EX : IN STD_LOGIC;
		 WbSource_EX : IN STD_LOGIC;
		 AluSrcA_EX : IN STD_LOGIC;
		 AluSrcB_EX : IN STD_LOGIC;
		 clk : IN STD_LOGIC;
		 reset : IN STD_LOGIC;
		 flush : IN STD_LOGIC;
		 stall : IN STD_LOGIC;
		 AluOp_EX : IN STD_LOGIC_VECTOR(3 DOWNTO 0);
		 BranchType_EX : IN STD_LOGIC_VECTOR(1 DOWNTO 0);
		 CmpType_EX : IN STD_LOGIC_VECTOR(2 DOWNTO 0);
		 ForwardA : IN STD_LOGIC_VECTOR(1 DOWNTO 0);
		 ForwardB : IN STD_LOGIC_VECTOR(1 DOWNTO 0);
		 Imm_EX : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
		 MemOp_EX : IN STD_LOGIC_VECTOR(1 DOWNTO 0);
		 MemSize_EX : IN STD_LOGIC_VECTOR(1 DOWNTO 0);
		 PC_EX : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
		 Rd_EX : IN STD_LOGIC_VECTOR(4 DOWNTO 0);
		 Result_WB : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
		 Rs1_EX : IN STD_LOGIC_VECTOR(4 DOWNTO 0);
		 Rs1Data_EX : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
		 Rs2_EX : IN STD_LOGIC_VECTOR(4 DOWNTO 0);
		 Rs2Data_EX : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
		 doBranch : OUT STD_LOGIC;
		 RegWrite_ME : OUT STD_LOGIC;
		 WbSource_ME : OUT STD_LOGIC;
		 dMemReadReq : OUT STD_LOGIC;
		 dMemWriteReq : OUT STD_LOGIC;
		 missalignFlag : OUT STD_LOGIC;
		 AluRes_ME : OUT STD_LOGIC_VECTOR(31 DOWNTO 0);
		 BranchTarget : OUT STD_LOGIC_VECTOR(31 DOWNTO 0);
		 dMemAddress : OUT STD_LOGIC_VECTOR(31 DOWNTO 0);
		 dMemByteEnable : OUT STD_LOGIC_VECTOR(3 DOWNTO 0);
		 dMemWriteData : OUT STD_LOGIC_VECTOR(31 DOWNTO 0);
		 MemOp_ME : OUT STD_LOGIC_VECTOR(1 DOWNTO 0);
		 MemSize_ME : OUT STD_LOGIC_VECTOR(1 DOWNTO 0);
		 Rd_ME : OUT STD_LOGIC_VECTOR(4 DOWNTO 0);
		 Rs1_ME : OUT STD_LOGIC_VECTOR(4 DOWNTO 0);
		 Rs2_ME : OUT STD_LOGIC_VECTOR(4 DOWNTO 0)
	);
END COMPONENT;

COMPONENT fetch
	PORT(DoBranch : IN STD_LOGIC;
		 Reset : IN STD_LOGIC;
		 Stall : IN STD_LOGIC;
		 Flush : IN STD_LOGIC;
		 Clk : IN STD_LOGIC;
		 BranchTarget : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
		 Instruction : OUT STD_LOGIC_VECTOR(31 DOWNTO 0);
		 PC : OUT STD_LOGIC_VECTOR(31 DOWNTO 0)
	);
END COMPONENT;

COMPONENT forwardinghazardunit
	PORT(RegWrite_ME : IN STD_LOGIC;
		 RegWrite_WB : IN STD_LOGIC;
		 dMemAck : IN STD_LOGIC;
		 EX_Rd : IN STD_LOGIC_VECTOR(4 DOWNTO 0);
		 MemOp_EX : IN STD_LOGIC_VECTOR(1 DOWNTO 0);
		 MemOp_ME : IN STD_LOGIC_VECTOR(1 DOWNTO 0);
		 Rd_ME : IN STD_LOGIC_VECTOR(4 DOWNTO 0);
		 Rd_WB : IN STD_LOGIC_VECTOR(4 DOWNTO 0);
		 Rs1_DE : IN STD_LOGIC_VECTOR(4 DOWNTO 0);
		 Rs1_EX : IN STD_LOGIC_VECTOR(4 DOWNTO 0);
		 Rs2_DE : IN STD_LOGIC_VECTOR(4 DOWNTO 0);
		 Rs2_EX : IN STD_LOGIC_VECTOR(4 DOWNTO 0);
		 StallFE : OUT STD_LOGIC;
		 StallDE : OUT STD_LOGIC;
		 StallEX : OUT STD_LOGIC;
		 StallME : OUT STD_LOGIC;
		 FlushF : OUT STD_LOGIC;
		 FlushD : OUT STD_LOGIC;
		 FlushE : OUT STD_LOGIC;
		 ForwardA : OUT STD_LOGIC_VECTOR(1 DOWNTO 0);
		 ForwardB : OUT STD_LOGIC_VECTOR(1 DOWNTO 0)
	);
END COMPONENT;

COMPONENT memory
	PORT(RegWrite_ME : IN STD_LOGIC;
		 WbSource_ME : IN STD_LOGIC;
		 clk : IN STD_LOGIC;
		 reset : IN STD_LOGIC;
		 flush : IN STD_LOGIC;
		 stall : IN STD_LOGIC;
		 AluRes_ME : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
		 dMemReadData : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
		 MemOp_ME : IN STD_LOGIC_VECTOR(1 DOWNTO 0);
		 MemSize_ME : IN STD_LOGIC_VECTOR(1 DOWNTO 0);
		 Rd_ME : IN STD_LOGIC_VECTOR(4 DOWNTO 0);
		 RegWrite_WB : OUT STD_LOGIC;
		 WbSource_WB : OUT STD_LOGIC;
		 AluRes_WB : OUT STD_LOGIC_VECTOR(31 DOWNTO 0);
		 MemData_WB : OUT STD_LOGIC_VECTOR(31 DOWNTO 0);
		 Rd_WB : OUT STD_LOGIC_VECTOR(4 DOWNTO 0)
	);
END COMPONENT;

COMPONENT writeback
	PORT(RegWrite_WB : IN STD_LOGIC;
		 WbSrc_WB : IN STD_LOGIC;
		 AluRes_WB : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
		 MemData_WB : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
		 Rd_WB : IN STD_LOGIC_VECTOR(4 DOWNTO 0);
		 RegWrite : OUT STD_LOGIC;
		 Rd : OUT STD_LOGIC_VECTOR(4 DOWNTO 0);
		 Result : OUT STD_LOGIC_VECTOR(31 DOWNTO 0)
	);
END COMPONENT;

SIGNAL	dMemAddress_ALTERA_SYNTHESIZED :  STD_LOGIC_VECTOR(31 DOWNTO 0);
SIGNAL	FlushD :  STD_LOGIC;
SIGNAL	FlushE :  STD_LOGIC;
SIGNAL	FlushF :  STD_LOGIC;
SIGNAL	inst :  STD_LOGIC_VECTOR(31 DOWNTO 0);
SIGNAL	MemOp_EX :  STD_LOGIC_VECTOR(1 DOWNTO 0);
SIGNAL	MemOp_ME :  STD_LOGIC_VECTOR(1 DOWNTO 0);
SIGNAL	Rd_EX :  STD_LOGIC_VECTOR(4 DOWNTO 0);
SIGNAL	Rd_ME :  STD_LOGIC_VECTOR(4 DOWNTO 0);
SIGNAL	Rd_WB :  STD_LOGIC_VECTOR(4 DOWNTO 0);
SIGNAL	RegWrite_ME :  STD_LOGIC;
SIGNAL	RegWrite_WB :  STD_LOGIC;
SIGNAL	Rs1_EX :  STD_LOGIC_VECTOR(4 DOWNTO 0);
SIGNAL	Rs2_EX :  STD_LOGIC_VECTOR(4 DOWNTO 0);
SIGNAL	StallDE :  STD_LOGIC;
SIGNAL	StallEX :  STD_LOGIC;
SIGNAL	StallFE :  STD_LOGIC;
SIGNAL	StallME :  STD_LOGIC;
SIGNAL	SYNTHESIZED_WIRE_0 :  STD_LOGIC;
SIGNAL	SYNTHESIZED_WIRE_1 :  STD_LOGIC_VECTOR(31 DOWNTO 0);
SIGNAL	SYNTHESIZED_WIRE_2 :  STD_LOGIC_VECTOR(4 DOWNTO 0);
SIGNAL	SYNTHESIZED_WIRE_28 :  STD_LOGIC_VECTOR(31 DOWNTO 0);
SIGNAL	SYNTHESIZED_WIRE_4 :  STD_LOGIC;
SIGNAL	SYNTHESIZED_WIRE_5 :  STD_LOGIC;
SIGNAL	SYNTHESIZED_WIRE_6 :  STD_LOGIC;
SIGNAL	SYNTHESIZED_WIRE_7 :  STD_LOGIC;
SIGNAL	SYNTHESIZED_WIRE_8 :  STD_LOGIC_VECTOR(3 DOWNTO 0);
SIGNAL	SYNTHESIZED_WIRE_9 :  STD_LOGIC_VECTOR(1 DOWNTO 0);
SIGNAL	SYNTHESIZED_WIRE_10 :  STD_LOGIC_VECTOR(2 DOWNTO 0);
SIGNAL	SYNTHESIZED_WIRE_11 :  STD_LOGIC_VECTOR(1 DOWNTO 0);
SIGNAL	SYNTHESIZED_WIRE_12 :  STD_LOGIC_VECTOR(1 DOWNTO 0);
SIGNAL	SYNTHESIZED_WIRE_13 :  STD_LOGIC_VECTOR(31 DOWNTO 0);
SIGNAL	SYNTHESIZED_WIRE_14 :  STD_LOGIC_VECTOR(1 DOWNTO 0);
SIGNAL	SYNTHESIZED_WIRE_15 :  STD_LOGIC_VECTOR(31 DOWNTO 0);
SIGNAL	SYNTHESIZED_WIRE_17 :  STD_LOGIC_VECTOR(31 DOWNTO 0);
SIGNAL	SYNTHESIZED_WIRE_18 :  STD_LOGIC_VECTOR(31 DOWNTO 0);
SIGNAL	SYNTHESIZED_WIRE_19 :  STD_LOGIC;
SIGNAL	SYNTHESIZED_WIRE_20 :  STD_LOGIC_VECTOR(31 DOWNTO 0);
SIGNAL	SYNTHESIZED_WIRE_21 :  STD_LOGIC;
SIGNAL	SYNTHESIZED_WIRE_22 :  STD_LOGIC;
SIGNAL	SYNTHESIZED_WIRE_23 :  STD_LOGIC_VECTOR(31 DOWNTO 0);
SIGNAL	SYNTHESIZED_WIRE_24 :  STD_LOGIC_VECTOR(1 DOWNTO 0);
SIGNAL	SYNTHESIZED_WIRE_25 :  STD_LOGIC;
SIGNAL	SYNTHESIZED_WIRE_26 :  STD_LOGIC_VECTOR(31 DOWNTO 0);
SIGNAL	SYNTHESIZED_WIRE_27 :  STD_LOGIC_VECTOR(31 DOWNTO 0);


BEGIN 
SYNTHESIZED_WIRE_22 <= '0';



b2v_Decode : decode
PORT MAP(RegWrite_WB => SYNTHESIZED_WIRE_0,
		 clk => CLK,
		 reset => reset,
		 flush => FlushD,
		 stall => StallDE,
		 InstD => inst,
		 PC_DE => SYNTHESIZED_WIRE_1,
		 Rd_WB => SYNTHESIZED_WIRE_2,
		 Result_WB => SYNTHESIZED_WIRE_28,
		 RegWrite_EX => SYNTHESIZED_WIRE_4,
		 WbSource_EX => SYNTHESIZED_WIRE_5,
		 AluSrcA_EX => SYNTHESIZED_WIRE_6,
		 AluSrcB_EX => SYNTHESIZED_WIRE_7,
		 AluOp_EX => SYNTHESIZED_WIRE_8,
		 BranchType_EX => SYNTHESIZED_WIRE_9,
		 CompareType_EX => SYNTHESIZED_WIRE_10,
		 Immediate_EX => SYNTHESIZED_WIRE_13,
		 MemOp_EX => MemOp_EX,
		 MemSize_EX => SYNTHESIZED_WIRE_14,
		 PC_EX => SYNTHESIZED_WIRE_15,
		 Rd_EX => Rd_EX,
		 Rs1_EX => Rs1_EX,
		 Rs1Data_EX => SYNTHESIZED_WIRE_17,
		 Rs2_EX => Rs2_EX,
		 Rs2Data_EX => SYNTHESIZED_WIRE_18);


b2v_Execute : execute
PORT MAP(RegWrite_EX => SYNTHESIZED_WIRE_4,
		 WbSource_EX => SYNTHESIZED_WIRE_5,
		 AluSrcA_EX => SYNTHESIZED_WIRE_6,
		 AluSrcB_EX => SYNTHESIZED_WIRE_7,
		 clk => CLK,
		 reset => reset,
		 flush => FlushE,
		 stall => StallEX,
		 AluOp_EX => SYNTHESIZED_WIRE_8,
		 BranchType_EX => SYNTHESIZED_WIRE_9,
		 CmpType_EX => SYNTHESIZED_WIRE_10,
		 ForwardA => SYNTHESIZED_WIRE_11,
		 ForwardB => SYNTHESIZED_WIRE_12,
		 Imm_EX => SYNTHESIZED_WIRE_13,
		 MemOp_EX => MemOp_EX,
		 MemSize_EX => SYNTHESIZED_WIRE_14,
		 PC_EX => SYNTHESIZED_WIRE_15,
		 Rd_EX => Rd_EX,
		 Result_WB => SYNTHESIZED_WIRE_28,
		 Rs1_EX => Rs1_EX,
		 Rs1Data_EX => SYNTHESIZED_WIRE_17,
		 Rs2_EX => Rs2_EX,
		 Rs2Data_EX => SYNTHESIZED_WIRE_18,
		 doBranch => SYNTHESIZED_WIRE_19,
		 RegWrite_ME => RegWrite_ME,
		 WbSource_ME => SYNTHESIZED_WIRE_21,
		 dMemReadReq => dMemReadReq,
		 dMemWriteReq => dMemWriteReq,
		 AluRes_ME => SYNTHESIZED_WIRE_23,
		 BranchTarget => SYNTHESIZED_WIRE_20,
		 dMemAddress => dMemAddress_ALTERA_SYNTHESIZED,
		 dMemByteEnable => dMemByteEnable,
		 dMemWriteData => dMemWriteData,
		 MemOp_ME => MemOp_ME,
		 MemSize_ME => SYNTHESIZED_WIRE_24,
		 Rd_ME => Rd_ME);


b2v_Fetch : fetch
PORT MAP(DoBranch => SYNTHESIZED_WIRE_19,
		 Reset => reset,
		 Stall => StallFE,
		 Flush => FlushF,
		 Clk => CLK,
		 BranchTarget => SYNTHESIZED_WIRE_20,
		 Instruction => inst,
		 PC => SYNTHESIZED_WIRE_1);


b2v_ForwardingHazardUnit : forwardinghazardunit
PORT MAP(RegWrite_ME => RegWrite_ME,
		 RegWrite_WB => RegWrite_WB,
		 dMemAck => dMemAck,
		 EX_Rd => Rd_EX,
		 MemOp_EX => MemOp_EX,
		 MemOp_ME => MemOp_ME,
		 Rd_ME => Rd_ME,
		 Rd_WB => Rd_WB,
		 Rs1_DE => inst(19 DOWNTO 15),
		 Rs1_EX => Rs1_EX,
		 Rs2_DE => inst(24 DOWNTO 20),
		 Rs2_EX => Rs2_EX,
		 StallFE => StallFE,
		 StallDE => StallDE,
		 StallEX => StallEX,
		 StallME => StallME,
		 FlushF => FlushF,
		 FlushD => FlushD,
		 FlushE => FlushE,
		 ForwardA => SYNTHESIZED_WIRE_11,
		 ForwardB => SYNTHESIZED_WIRE_12);



b2v_Memory : memory
PORT MAP(RegWrite_ME => RegWrite_ME,
		 WbSource_ME => SYNTHESIZED_WIRE_21,
		 clk => CLK,
		 reset => reset,
		 flush => SYNTHESIZED_WIRE_22,
		 stall => StallME,
		 AluRes_ME => SYNTHESIZED_WIRE_23,
		 dMemReadData => dMemReadData,
		 MemOp_ME => MemOp_ME,
		 MemSize_ME => SYNTHESIZED_WIRE_24,
		 Rd_ME => Rd_ME,
		 RegWrite_WB => RegWrite_WB,
		 WbSource_WB => SYNTHESIZED_WIRE_25,
		 AluRes_WB => SYNTHESIZED_WIRE_26,
		 MemData_WB => SYNTHESIZED_WIRE_27,
		 Rd_WB => Rd_WB);


b2v_Writeback : writeback
PORT MAP(RegWrite_WB => RegWrite_WB,
		 WbSrc_WB => SYNTHESIZED_WIRE_25,
		 AluRes_WB => SYNTHESIZED_WIRE_26,
		 MemData_WB => SYNTHESIZED_WIRE_27,
		 Rd_WB => Rd_WB,
		 RegWrite => SYNTHESIZED_WIRE_0,
		 Rd => SYNTHESIZED_WIRE_2,
		 Result => SYNTHESIZED_WIRE_28);

dMemAddress(11 DOWNTO 0) <= dMemAddress_ALTERA_SYNTHESIZED(11 DOWNTO 0);
Instruction_F <= inst;

END bdf_type;