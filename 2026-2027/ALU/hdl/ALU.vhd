-------------------------------------------------------------------------------
-- Title      : ALU
-- Project    : Short description here
-------------------------------------------------------------------------------
-- File       : ALU.vhd
-- Author     : Aabee Ceedee  <a.b.ceedee@hva.nl>
-- Created    : 2026-11-01
-- Last update: 2026-11-01
-- Standard   : VHDL'93/02
-------------------------------------------------------------------------------
-- Description: Larger description here.
-------------------------------------------------------------------------------
-------------------------------------------------------------------------------
-- Revisions  :
-- Date        Version  Author      Description
-- 2026-03-13  1.0      abeeceedee  Created
-------------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- This component will be able to perform additions and subtractions in binairy.
-- It will work with BIT_AMT number of bits.

entity ALU is
	generic (BIT_AMT : integer := 4);
	
	port(op			: in unsigned(4-1 downto 0);  -- This input controls the opperation type.
		  a 		: in std_logic_vector(BIT_AMT-1 downto 0);
		  b 		: in std_logic_vector(BIT_AMT-1 downto 0);
		  z 		: out std_logic_vector(BIT_AMT-1 downto 0);
		  carry_in	: in std_logic;
		  carry_out	: out std_logic);
		  
end entity ALU;

architecture behaviour of ALU is

	constant AMNT_OP_BITS :integer := 4; -- Amount of bits that the opcode contains.

	constant INC_A 		: unsigned(AMNT_OP_BITS-1 downto 0) := "0000"; -- Z = A + 1
	constant DEC_A 		: unsigned(AMNT_OP_BITS-1 downto 0) := "0001"; -- Z = A - 1
	constant ADD_A_B 	: unsigned(AMNT_OP_BITS-1 downto 0) := "0010"; -- Z = A + B
	constant ADC_A_B 	: unsigned(AMNT_OP_BITS-1 downto 0) := "0011"; -- Z = A + B + C_in
	constant SUB_A_B 	: unsigned(AMNT_OP_BITS-1 downto 0) := "0100"; -- Z = A - B
	constant SBC_A_B 	: unsigned(AMNT_OP_BITS-1 downto 0) := "0101"; -- Z = A - B - C_in
	constant PASS_A 	: unsigned(AMNT_OP_BITS-1 downto 0) := "0110"; -- Z = A
	constant PASS_B 	: unsigned(AMNT_OP_BITS-1 downto 0) := "0111"; -- Z = B
	
	constant AND_A_B 	: unsigned(AMNT_OP_BITS-1 downto 0) := "1000"; -- Z = A AND B
	constant OR_A_B 	: unsigned(AMNT_OP_BITS-1 downto 0) := "1001"; -- Z = A OR B
	constant XOR_A_B 	: unsigned(AMNT_OP_BITS-1 downto 0) := "1010"; -- Z = A XOR B
	constant NOT_A		: unsigned(AMNT_OP_BITS-1 downto 0) := "1011"; -- Z = NOT A
	constant SHL_A		: unsigned(AMNT_OP_BITS-1 downto 0) := "1100"; -- Z = SHL A
	constant ROL_A		: unsigned(AMNT_OP_BITS-1 downto 0) := "1101"; -- Z = ROL A
	constant SHR_A		: unsigned(AMNT_OP_BITS-1 downto 0) := "1110"; -- Z = SHR A
	constant ROR_A		: unsigned(AMNT_OP_BITS-1 downto 0) := "1111"; -- Z = ROR A

	signal z_buffer : std_logic_vector(BIT_AMT downto 0);
	
begin
	
	process(op, a, b, carry_in)
	
		variable carry_in_val : signed(BIT_AMT downto 0);
	
	begin	
	
		if carry_in = '1' then
			carry_in_val := to_signed(1, BIT_AMT+1);
		elsif carry_in = '0' then
			carry_in_val := to_signed(0, BIT_AMT+1);
		end if;
		
		case(op) is
		when INC_A =>
			z_buffer <= std_logic_vector(resize(signed(a), BIT_AMT+1) + 1);
		when DEC_A =>
			z_buffer <= std_logic_vector(resize(signed(a), BIT_AMT+1) - 1);
		when ADD_A_B =>
			z_buffer <= std_logic_vector(
								resize(signed(a), BIT_AMT+1) + 
								resize(signed(b), BIT_AMT+1)
							);
		when ADC_A_B =>
			z_buffer <= std_logic_vector(
								resize(signed(a), BIT_AMT+1) + 
								resize(signed(b), BIT_AMT+1) + 
								carry_in_val
							);
		when SUB_A_B =>
			z_buffer <= std_logic_vector(
								resize(signed(a), BIT_AMT+1) -
								resize(signed(b), BIT_AMT+1)
							);
		when SBC_A_B =>
			z_buffer <= std_logic_vector(
								resize(signed(a), BIT_AMT+1) - 
								resize(signed(b), BIT_AMT+1) - 
								carry_in_val
							);
		when PASS_A =>
			z_buffer <= std_logic_vector(resize(signed(a), BIT_AMT+1));
		when PASS_B =>
			z_buffer <= std_logic_vector(resize(signed(b), BIT_AMT+1));
		when AND_A_B =>
			z_buffer <= std_logic_vector(
								resize(signed(a), BIT_AMT+1) AND
								resize(signed(b), BIT_AMT+1)
							);
		when OR_A_B =>
			z_buffer <= std_logic_vector(
								resize(signed(a), BIT_AMT+1) OR
								resize(signed(b), BIT_AMT+1)
							);
		when XOR_A_B =>
			z_buffer <= std_logic_vector(
								resize(signed(a), BIT_AMT+1) XOR
								resize(signed(b), BIT_AMT+1)
							);
		when NOT_A =>
			z_buffer <= std_logic_vector(resize(signed(NOT a), BIT_AMT+1));
		when SHL_A =>
			z_buffer <= std_logic_vector(resize(shift_left(signed(a), 1), BIT_AMT+1));
		when ROL_A =>
			z_buffer <= '0' & (a(BIT_AMT-2 downto 0) & a(BIT_AMT-1));
		when SHR_A =>
			z_buffer <= std_logic_vector(resize(shift_right(unsigned(a), 1), BIT_AMT+1));
		when ROR_A =>
			z_buffer <= '0' & (a(0) & a(BIT_AMT-1 downto 1));
		when others =>
			z_buffer <= (others => 'U');
		end case;
	end process;
	
	z <= z_buffer(BIT_AMT - 1 downto 0);
	
	carry_out <= z_buffer(BIT_AMT);
	
end architecture behaviour;