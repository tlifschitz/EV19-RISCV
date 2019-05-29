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
-- CREATED		"Wed May 29 20:11:03 2019"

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
		PC :  OUT  STD_LOGIC_VECTOR(31 DOWNTO 0)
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

COMPONENT nop
	PORT(		 result : OUT STD_LOGIC_VECTOR(31 DOWNTO 0)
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
SIGNAL	nextPC :  STD_LOGIC_VECTOR(31 DOWNTO 0);
SIGNAL	readData :  STD_LOGIC_VECTOR(31 DOWNTO 0);
SIGNAL	SYNTHESIZED_WIRE_0 :  STD_LOGIC;
SIGNAL	SYNTHESIZED_WIRE_1 :  STD_LOGIC_VECTOR(31 DOWNTO 0);
SIGNAL	DFF_FF1 :  STD_LOGIC;
SIGNAL	SYNTHESIZED_WIRE_2 :  STD_LOGIC;
SIGNAL	SYNTHESIZED_WIRE_3 :  STD_LOGIC_VECTOR(31 DOWNTO 0);
SIGNAL	DFF_FF2 :  STD_LOGIC;
SIGNAL	SYNTHESIZED_WIRE_4 :  STD_LOGIC_VECTOR(31 DOWNTO 0);
SIGNAL	SYNTHESIZED_WIRE_5 :  STD_LOGIC_VECTOR(31 DOWNTO 0);
SIGNAL	SYNTHESIZED_WIRE_8 :  STD_LOGIC_VECTOR(31 DOWNTO 0);


BEGIN 
iMemByteEnable <= "1111";



b2v_BubbleMux : mux2x32bit
PORT MAP(sel => SYNTHESIZED_WIRE_0,
		 data0x => SYNTHESIZED_WIRE_1,
		 data1x => readData,
		 result => Instruction);


PROCESS(clk)
BEGIN
IF (RISING_EDGE(clk)) THEN
	DFF_FF1 <= reset;
END IF;
END PROCESS;


PROCESS(clk)
BEGIN
IF (RISING_EDGE(clk)) THEN
	DFF_FF2 <= DFF_FF1;
END IF;
END PROCESS;


SYNTHESIZED_WIRE_0 <= NOT(flush OR reset OR SYNTHESIZED_WIRE_2);


b2v_Mux1 : mux2x32bit
PORT MAP(sel => DoBranch,
		 data0x => SYNTHESIZED_WIRE_3,
		 data1x => BranchTarget,
		 result => SYNTHESIZED_WIRE_4);


b2v_Mux2 : mux2x32bit
PORT MAP(sel => DFF_FF2,
		 data0x => SYNTHESIZED_WIRE_4,
		 data1x => SYNTHESIZED_WIRE_5,
		 result => nextPC);


b2v_NOP : nop
PORT MAP(		 result => SYNTHESIZED_WIRE_1);


SYNTHESIZED_WIRE_2 <= NOT(iMemAck);



iMemReadReq <= NOT(reset);



b2v_PCD : register32
PORT MAP(en => stall,
		 clr => reset,
		 clk => clk,
		 d => SYNTHESIZED_WIRE_8,
		 q => PC);


b2v_PCF : register32
PORT MAP(en => stall,
		 clr => reset,
		 clk => clk,
		 d => nextPC,
		 q => SYNTHESIZED_WIRE_8);


b2v_Plus4 : plus4
PORT MAP(dataa => SYNTHESIZED_WIRE_8,
		 result => SYNTHESIZED_WIRE_3);


b2v_ResetPC : resetpc
PORT MAP(		 result => SYNTHESIZED_WIRE_5);


iMemAddress <= nextPC;
clk <= clock;
readData <= iMemReadData;

END bdf_type;