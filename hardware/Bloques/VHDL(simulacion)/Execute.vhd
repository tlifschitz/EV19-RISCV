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
-- CREATED		"Thu May 30 04:46:54 2019"

LIBRARY ieee;
USE ieee.std_logic_1164.all; 

LIBRARY work;

ENTITY Execute IS 
	PORT
	(
		RegWrite_EX :  IN  STD_LOGIC;
		WbSource_EX :  IN  STD_LOGIC;
		AluSrcA_EX :  IN  STD_LOGIC;
		AluSrcB_EX :  IN  STD_LOGIC;
		clk :  IN  STD_LOGIC;
		reset :  IN  STD_LOGIC;
		flush :  IN  STD_LOGIC;
		stall :  IN  STD_LOGIC;
		AluOp_EX :  IN  STD_LOGIC_VECTOR(3 DOWNTO 0);
		BranchType_EX :  IN  STD_LOGIC_VECTOR(1 DOWNTO 0);
		CmpType_EX :  IN  STD_LOGIC_VECTOR(2 DOWNTO 0);
		ForwardA :  IN  STD_LOGIC_VECTOR(1 DOWNTO 0);
		ForwardB :  IN  STD_LOGIC_VECTOR(1 DOWNTO 0);
		Imm_EX :  IN  STD_LOGIC_VECTOR(31 DOWNTO 0);
		MemOp_EX :  IN  STD_LOGIC_VECTOR(1 DOWNTO 0);
		MemSize_EX :  IN  STD_LOGIC_VECTOR(1 DOWNTO 0);
		PC_EX :  IN  STD_LOGIC_VECTOR(31 DOWNTO 0);
		Rd_EX :  IN  STD_LOGIC_VECTOR(4 DOWNTO 0);
		Result_WB :  IN  STD_LOGIC_VECTOR(31 DOWNTO 0);
		Rs1_EX :  IN  STD_LOGIC_VECTOR(4 DOWNTO 0);
		Rs1Data_EX :  IN  STD_LOGIC_VECTOR(31 DOWNTO 0);
		Rs2_EX :  IN  STD_LOGIC_VECTOR(4 DOWNTO 0);
		Rs2Data_EX :  IN  STD_LOGIC_VECTOR(31 DOWNTO 0);
		doBranch :  OUT  STD_LOGIC;
		RegWrite_ME :  OUT  STD_LOGIC;
		WbSource_ME :  OUT  STD_LOGIC;
		dMemReadReq :  OUT  STD_LOGIC;
		dMemWriteReq :  OUT  STD_LOGIC;
		AluRes_ME :  OUT  STD_LOGIC_VECTOR(31 DOWNTO 0);
		BranchTarget :  OUT  STD_LOGIC_VECTOR(31 DOWNTO 0);
		dMemAddress :  OUT  STD_LOGIC_VECTOR(31 DOWNTO 0);
		dMemByteEnable :  OUT  STD_LOGIC_VECTOR(3 DOWNTO 0);
		dMemWriteData :  OUT  STD_LOGIC_VECTOR(31 DOWNTO 0);
		MemOp_ME :  OUT  STD_LOGIC_VECTOR(1 DOWNTO 0);
		MemSize_ME :  OUT  STD_LOGIC_VECTOR(1 DOWNTO 0);
		Rd_ME :  OUT  STD_LOGIC_VECTOR(4 DOWNTO 0);
		Rs1_ME :  OUT  STD_LOGIC_VECTOR(4 DOWNTO 0);
		Rs2_ME :  OUT  STD_LOGIC_VECTOR(4 DOWNTO 0)
	);
END Execute;

ARCHITECTURE bdf_type OF Execute IS 

COMPONENT executealu
	PORT(A : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
		 ALU_Ctrl : IN STD_LOGIC_VECTOR(3 DOWNTO 0);
		 B : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
		 RES : OUT STD_LOGIC_VECTOR(31 DOWNTO 0)
	);
END COMPONENT;

COMPONENT mux2x32bit
	PORT(sel : IN STD_LOGIC;
		 data0x : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
		 data1x : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
		 result : OUT STD_LOGIC_VECTOR(31 DOWNTO 0)
	);
END COMPONENT;

COMPONENT byteenableblock
	PORT(dMemAddress : IN STD_LOGIC_VECTOR(1 DOWNTO 0);
		 memOp : IN STD_LOGIC_VECTOR(1 DOWNTO 0);
		 memSize : IN STD_LOGIC_VECTOR(1 DOWNTO 0);
		 byteEnable : OUT STD_LOGIC_VECTOR(3 DOWNTO 0)
	);
END COMPONENT;

COMPONENT executebranch
	PORT(BranchType : IN STD_LOGIC_VECTOR(1 DOWNTO 0);
		 CmpType : IN STD_LOGIC_VECTOR(2 DOWNTO 0);
		 Imm : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
		 PC : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
		 Rs1 : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
		 Rs2 : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
		 doBranch : OUT STD_LOGIC;
		 BranchTarget : OUT STD_LOGIC_VECTOR(31 DOWNTO 0)
	);
END COMPONENT;

COMPONENT expipelinereg
	PORT(clk : IN STD_LOGIC;
		 reset : IN STD_LOGIC;
		 flush : IN STD_LOGIC;
		 stall : IN STD_LOGIC;
		 RegWrite_EX : IN STD_LOGIC;
		 WbSource_EX : IN STD_LOGIC;
		 AluRes_EX : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
		 MemOp_EX : IN STD_LOGIC_VECTOR(1 DOWNTO 0);
		 MemSize_EX : IN STD_LOGIC_VECTOR(1 DOWNTO 0);
		 Rd_EX : IN STD_LOGIC_VECTOR(4 DOWNTO 0);
		 Rs1_EX : IN STD_LOGIC_VECTOR(4 DOWNTO 0);
		 Rs2_EX : IN STD_LOGIC_VECTOR(4 DOWNTO 0);
		 RegWrite_ME : OUT STD_LOGIC;
		 WbSource_ME : OUT STD_LOGIC;
		 AluRes_ME : OUT STD_LOGIC_VECTOR(31 DOWNTO 0);
		 MemOp_ME : OUT STD_LOGIC_VECTOR(1 DOWNTO 0);
		 MemSize_ME : OUT STD_LOGIC_VECTOR(1 DOWNTO 0);
		 Rd_ME : OUT STD_LOGIC_VECTOR(4 DOWNTO 0);
		 Rs1_ME : OUT STD_LOGIC_VECTOR(4 DOWNTO 0);
		 Rs2_ME : OUT STD_LOGIC_VECTOR(4 DOWNTO 0)
	);
END COMPONENT;

COMPONENT mux3x32bit
	PORT(data0x : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
		 data1x : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
		 data2x : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
		 sel : IN STD_LOGIC_VECTOR(1 DOWNTO 0);
		 result : OUT STD_LOGIC_VECTOR(31 DOWNTO 0)
	);
END COMPONENT;

COMPONENT shiftblock
	PORT(dMemAddress : IN STD_LOGIC_VECTOR(1 DOWNTO 0);
		 memOp : IN STD_LOGIC_VECTOR(1 DOWNTO 0);
		 memSize : IN STD_LOGIC_VECTOR(1 DOWNTO 0);
		 storeDataIn : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
		 missalignFlag : OUT STD_LOGIC;
		 storeDataOut : OUT STD_LOGIC_VECTOR(31 DOWNTO 0)
	);
END COMPONENT;

SIGNAL	AluRes :  STD_LOGIC_VECTOR(31 DOWNTO 0);
SIGNAL	AluSrcA :  STD_LOGIC;
SIGNAL	AluSrcB :  STD_LOGIC;
SIGNAL	MemOp :  STD_LOGIC_VECTOR(1 DOWNTO 0);
SIGNAL	SYNTHESIZED_WIRE_0 :  STD_LOGIC_VECTOR(31 DOWNTO 0);
SIGNAL	SYNTHESIZED_WIRE_1 :  STD_LOGIC_VECTOR(31 DOWNTO 0);
SIGNAL	SYNTHESIZED_WIRE_17 :  STD_LOGIC_VECTOR(31 DOWNTO 0);
SIGNAL	SYNTHESIZED_WIRE_18 :  STD_LOGIC_VECTOR(31 DOWNTO 0);
SIGNAL	SYNTHESIZED_WIRE_4 :  STD_LOGIC;
SIGNAL	SYNTHESIZED_WIRE_19 :  STD_LOGIC;
SIGNAL	SYNTHESIZED_WIRE_7 :  STD_LOGIC;
SIGNAL	SYNTHESIZED_WIRE_20 :  STD_LOGIC_VECTOR(31 DOWNTO 0);
SIGNAL	SYNTHESIZED_WIRE_12 :  STD_LOGIC;
SIGNAL	SYNTHESIZED_WIRE_13 :  STD_LOGIC;
SIGNAL	SYNTHESIZED_WIRE_14 :  STD_LOGIC;
SIGNAL	SYNTHESIZED_WIRE_15 :  STD_LOGIC;


BEGIN 
AluRes_ME <= SYNTHESIZED_WIRE_20;



b2v_Alu : executealu
PORT MAP(A => SYNTHESIZED_WIRE_0,
		 ALU_Ctrl => AluOp_EX,
		 B => SYNTHESIZED_WIRE_1,
		 RES => AluRes);


b2v_AluSrcMuxA : mux2x32bit
PORT MAP(sel => AluSrcA,
		 data0x => PC_EX,
		 data1x => SYNTHESIZED_WIRE_17,
		 result => SYNTHESIZED_WIRE_0);


b2v_AluSrcMuxB : mux2x32bit
PORT MAP(sel => AluSrcB,
		 data0x => Imm_EX,
		 data1x => SYNTHESIZED_WIRE_18,
		 result => SYNTHESIZED_WIRE_1);


dMemReadReq <= SYNTHESIZED_WIRE_4 AND SYNTHESIZED_WIRE_19;


dMemWriteReq <= SYNTHESIZED_WIRE_19 AND SYNTHESIZED_WIRE_7;


SYNTHESIZED_WIRE_7 <= MemOp(0) AND MemOp(1);


b2v_ByteEnableBlock : byteenableblock
PORT MAP(dMemAddress => AluRes(1 DOWNTO 0),
		 memOp => MemOp,
		 memSize => MemSize_EX,
		 byteEnable => dMemByteEnable);


b2v_ExecuteBranch : executebranch
PORT MAP(BranchType => BranchType_EX,
		 CmpType => CmpType_EX,
		 Imm => Imm_EX,
		 PC => PC_EX,
		 Rs1 => SYNTHESIZED_WIRE_17,
		 Rs2 => SYNTHESIZED_WIRE_18,
		 doBranch => SYNTHESIZED_WIRE_12,
		 BranchTarget => BranchTarget);


b2v_ExPipelineReg : expipelinereg
PORT MAP(clk => clk,
		 reset => reset,
		 flush => flush,
		 stall => stall,
		 RegWrite_EX => RegWrite_EX,
		 WbSource_EX => WbSource_EX,
		 AluRes_EX => AluRes,
		 MemOp_EX => MemOp,
		 MemSize_EX => MemSize_EX,
		 Rd_EX => Rd_EX,
		 Rs1_EX => Rs1_EX,
		 Rs2_EX => Rs2_EX,
		 RegWrite_ME => RegWrite_ME,
		 WbSource_ME => WbSource_ME,
		 AluRes_ME => SYNTHESIZED_WIRE_20,
		 MemOp_ME => MemOp_ME,
		 MemSize_ME => MemSize_ME,
		 Rd_ME => Rd_ME,
		 Rs1_ME => Rs1_ME,
		 Rs2_ME => Rs2_ME);


b2v_ForwardingMuxA : mux3x32bit
PORT MAP(data0x => Result_WB,
		 data1x => SYNTHESIZED_WIRE_20,
		 data2x => Rs1Data_EX,
		 sel => ForwardA,
		 result => SYNTHESIZED_WIRE_17);


b2v_ForwardingMuxB : mux3x32bit
PORT MAP(data0x => Result_WB,
		 data1x => SYNTHESIZED_WIRE_20,
		 data2x => Rs2Data_EX,
		 sel => ForwardB,
		 result => SYNTHESIZED_WIRE_18);


doBranch <= SYNTHESIZED_WIRE_12 AND SYNTHESIZED_WIRE_13;


SYNTHESIZED_WIRE_13 <= NOT(stall);



SYNTHESIZED_WIRE_19 <= NOT(SYNTHESIZED_WIRE_14);



SYNTHESIZED_WIRE_14 <= SYNTHESIZED_WIRE_15 OR stall;


b2v_ShiftStoreData : shiftblock
PORT MAP(dMemAddress => AluRes(1 DOWNTO 0),
		 memOp => MemOp,
		 memSize => MemSize_EX,
		 storeDataIn => SYNTHESIZED_WIRE_18,
		 missalignFlag => SYNTHESIZED_WIRE_15,
		 storeDataOut => dMemWriteData);


SYNTHESIZED_WIRE_4 <= MemOp(0) XOR MemOp(1);

AluSrcA <= AluSrcA_EX;
AluSrcB <= AluSrcB_EX;
MemOp <= MemOp_EX;
dMemAddress <= AluRes;

END bdf_type;