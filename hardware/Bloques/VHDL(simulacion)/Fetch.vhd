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
-- CREATED		"Sun May 26 02:23:16 2019"

LIBRARY ieee;
USE ieee.std_logic_1164.all; 

LIBRARY work;

ENTITY Fetch IS 
	PORT
	(
		DoBranch :  IN  STD_LOGIC;
		Stall :  IN  STD_LOGIC;
		Clk :  IN  STD_LOGIC;
		Reset :  IN  STD_LOGIC;
		Flush :  IN  STD_LOGIC;
		BranchTarget :  IN  STD_LOGIC_VECTOR(31 DOWNTO 0);
		Instruction :  OUT  STD_LOGIC_VECTOR(31 DOWNTO 0);
		PC :  OUT  STD_LOGIC_VECTOR(31 DOWNTO 0)
	);
END Fetch;

ARCHITECTURE bdf_type OF Fetch IS 

COMPONENT plus4
	PORT(dataa : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
		 result : OUT STD_LOGIC_VECTOR(31 DOWNTO 0)
	);
END COMPONENT;

COMPONENT instructionrom_sim
	PORT(clk : IN STD_LOGIC;
		 nextPC : IN STD_LOGIC_VECTOR(10 DOWNTO 0);
		 instruction : OUT STD_LOGIC_VECTOR(31 DOWNTO 0)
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

COMPONENT mux2x32bit
	PORT(sel : IN STD_LOGIC;
		 data0x : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
		 data1x : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
		 result : OUT STD_LOGIC_VECTOR(31 DOWNTO 0)
	);
END COMPONENT;

COMPONENT resetpc
	PORT(		 result : OUT STD_LOGIC_VECTOR(31 DOWNTO 0)
	);
END COMPONENT;

SIGNAL	nextPC :  STD_LOGIC_VECTOR(31 DOWNTO 0);
SIGNAL	SYNTHESIZED_WIRE_8 :  STD_LOGIC_VECTOR(31 DOWNTO 0);
SIGNAL	SYNTHESIZED_WIRE_1 :  STD_LOGIC_VECTOR(31 DOWNTO 0);
SIGNAL	SYNTHESIZED_WIRE_2 :  STD_LOGIC;
SIGNAL	SYNTHESIZED_WIRE_3 :  STD_LOGIC_VECTOR(31 DOWNTO 0);
SIGNAL	SYNTHESIZED_WIRE_4 :  STD_LOGIC;
SIGNAL	SYNTHESIZED_WIRE_5 :  STD_LOGIC_VECTOR(31 DOWNTO 0);
SIGNAL	SYNTHESIZED_WIRE_6 :  STD_LOGIC_VECTOR(31 DOWNTO 0);


BEGIN 



SYNTHESIZED_WIRE_2 <= NOT(DoBranch);



b2v_inst : plus4
PORT MAP(dataa => SYNTHESIZED_WIRE_8,
		 result => SYNTHESIZED_WIRE_3);


b2v_inst1 : instructionrom_sim
PORT MAP(clk => Clk,
		 nextPC => nextPC(10 DOWNTO 0),
		 instruction => SYNTHESIZED_WIRE_1);


b2v_InstructionD : register32
PORT MAP(en => Stall,
		 clr => Reset,
		 clk => Clk,
		 d => SYNTHESIZED_WIRE_1,
		 q => Instruction);


b2v_Mux1 : mux2x32bit
PORT MAP(sel => SYNTHESIZED_WIRE_2,
		 data0x => BranchTarget,
		 data1x => SYNTHESIZED_WIRE_3,
		 result => SYNTHESIZED_WIRE_6);


b2v_Mux2 : mux2x32bit
PORT MAP(sel => SYNTHESIZED_WIRE_4,
		 data0x => SYNTHESIZED_WIRE_5,
		 data1x => SYNTHESIZED_WIRE_6,
		 result => nextPC);


b2v_PCD : register32
PORT MAP(en => Stall,
		 clr => Reset,
		 clk => Clk,
		 d => SYNTHESIZED_WIRE_8,
		 q => PC);


b2v_PCF : register32
PORT MAP(en => Stall,
		 clr => Reset,
		 clk => Clk,
		 d => nextPC,
		 q => SYNTHESIZED_WIRE_8);


SYNTHESIZED_WIRE_4 <= NOT(Reset);



b2v_ResetPC : resetpc
PORT MAP(		 result => SYNTHESIZED_WIRE_5);


END bdf_type;