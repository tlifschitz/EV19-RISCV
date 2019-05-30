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
-- CREATED		"Thu May 30 04:25:08 2019"

LIBRARY ieee;
USE ieee.std_logic_1164.all; 

LIBRARY work;

ENTITY Fetch IS 
	PORT
	(
		DoBranch :  IN  STD_LOGIC;
		iMemAck :  IN  STD_LOGIC;
		clock :  IN  STD_LOGIC;
		reset :  IN  STD_LOGIC;
		flush :  IN  STD_LOGIC;
		stall :  IN  STD_LOGIC;
		BranchTarget :  IN  STD_LOGIC_VECTOR(31 DOWNTO 0);
		iMemReadData :  IN  STD_LOGIC_VECTOR(31 DOWNTO 0);
		iMemReadReq :  OUT  STD_LOGIC;
		iMemAddress :  OUT  STD_LOGIC_VECTOR(31 DOWNTO 0);
		iMemByteEnable :  OUT  STD_LOGIC_VECTOR(3 DOWNTO 0);
		Instruction :  OUT  STD_LOGIC_VECTOR(31 DOWNTO 0);
		PC_DE :  OUT  STD_LOGIC_VECTOR(31 DOWNTO 0)
	);
END Fetch;

ARCHITECTURE bdf_type OF Fetch IS 

COMPONENT mux2x32bit
	PORT(sel : IN STD_LOGIC;
		 data0x : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
		 data1x : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
		 result : OUT STD_LOGIC_VECTOR(31 DOWNTO 0)
	);
END COMPONENT;

COMPONENT register32
	PORT(en : IN STD_LOGIC;
		 clr : IN STD_LOGIC;
		 clk : IN STD_LOGIC;
		 d : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
		 q : OUT STD_LOGIC_VECTOR(31 DOWNTO 0)
	);
END COMPONENT;

COMPONENT nop
	PORT(		 result : OUT STD_LOGIC_VECTOR(31 DOWNTO 0)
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

COMPONENT plus4
	PORT(dataa : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
		 result : OUT STD_LOGIC_VECTOR(31 DOWNTO 0)
	);
END COMPONENT;

COMPONENT resetpc
	PORT(		 result : OUT STD_LOGIC_VECTOR(31 DOWNTO 0)
	);
END COMPONENT;

SIGNAL	clk :  STD_LOGIC;
SIGNAL	do_branch :  STD_LOGIC;
SIGNAL	instructionReady :  STD_LOGIC;
SIGNAL	nextPC :  STD_LOGIC_VECTOR(31 DOWNTO 0);
SIGNAL	PC :  STD_LOGIC_VECTOR(31 DOWNTO 0);
SIGNAL	readData :  STD_LOGIC_VECTOR(31 DOWNTO 0);
SIGNAL	sel :  STD_LOGIC_VECTOR(1 DOWNTO 0);
SIGNAL	SYNTHESIZED_WIRE_0 :  STD_LOGIC;
SIGNAL	SYNTHESIZED_WIRE_1 :  STD_LOGIC;
SIGNAL	SYNTHESIZED_WIRE_2 :  STD_LOGIC;
SIGNAL	SYNTHESIZED_WIRE_3 :  STD_LOGIC_VECTOR(31 DOWNTO 0);
SIGNAL	SYNTHESIZED_WIRE_4 :  STD_LOGIC;
SIGNAL	SYNTHESIZED_WIRE_14 :  STD_LOGIC;
SIGNAL	SYNTHESIZED_WIRE_6 :  STD_LOGIC;
SIGNAL	SYNTHESIZED_WIRE_7 :  STD_LOGIC_VECTOR(31 DOWNTO 0);
SIGNAL	SYNTHESIZED_WIRE_8 :  STD_LOGIC_VECTOR(31 DOWNTO 0);
SIGNAL	SYNTHESIZED_WIRE_9 :  STD_LOGIC_VECTOR(31 DOWNTO 0);
SIGNAL	SYNTHESIZED_WIRE_12 :  STD_LOGIC;
SIGNAL	SYNTHESIZED_WIRE_13 :  STD_LOGIC_VECTOR(31 DOWNTO 0);


BEGIN 
iMemByteEnable <= "1111";
SYNTHESIZED_WIRE_6 <= '0';
SYNTHESIZED_WIRE_12 <= '0';



instructionReady <= SYNTHESIZED_WIRE_0 AND iMemAck;


sel(1) <= SYNTHESIZED_WIRE_1 AND instructionReady;


b2v_BubbleMux : mux2x32bit
PORT MAP(sel => SYNTHESIZED_WIRE_2,
		 data0x => readData,
		 data1x => SYNTHESIZED_WIRE_3,
		 result => SYNTHESIZED_WIRE_7);




SYNTHESIZED_WIRE_2 <= reset OR SYNTHESIZED_WIRE_4 OR flush;


b2v_InstReg : register32
PORT MAP(en => SYNTHESIZED_WIRE_14,
		 clr => SYNTHESIZED_WIRE_6,
		 clk => clk,
		 d => SYNTHESIZED_WIRE_7,
		 q => Instruction);


b2v_Mux1 : mux2x32bit
PORT MAP(sel => reset,
		 data0x => SYNTHESIZED_WIRE_8,
		 data1x => SYNTHESIZED_WIRE_9,
		 result => nextPC);


b2v_NOP : nop
PORT MAP(		 result => SYNTHESIZED_WIRE_3);


SYNTHESIZED_WIRE_4 <= NOT(iMemAck);



iMemReadReq <= NOT(reset);



SYNTHESIZED_WIRE_0 <= NOT(stall);



SYNTHESIZED_WIRE_1 <= NOT(do_branch);



SYNTHESIZED_WIRE_14 <= reset OR instructionReady;


b2v_PCD : register32
PORT MAP(en => SYNTHESIZED_WIRE_14,
		 clr => reset,
		 clk => clk,
		 d => PC,
		 q => PC_DE);


b2v_PCF : register32
PORT MAP(en => SYNTHESIZED_WIRE_14,
		 clr => SYNTHESIZED_WIRE_12,
		 clk => clk,
		 d => nextPC,
		 q => PC);


b2v_pcNextMux : mux3x32bit
PORT MAP(data0x => PC,
		 data1x => BranchTarget,
		 data2x => SYNTHESIZED_WIRE_13,
		 sel => sel,
		 result => SYNTHESIZED_WIRE_8);


b2v_Plus4 : plus4
PORT MAP(dataa => PC,
		 result => SYNTHESIZED_WIRE_13);


b2v_ResetPC : resetpc
PORT MAP(		 result => SYNTHESIZED_WIRE_9);


sel(0) <= do_branch;


iMemAddress <= nextPC;
clk <= clock;
do_branch <= DoBranch;
readData <= iMemReadData;

END bdf_type;