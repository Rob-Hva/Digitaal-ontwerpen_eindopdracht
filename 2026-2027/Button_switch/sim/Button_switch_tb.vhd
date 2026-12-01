-------------------------------------------------------------------------------
-- Title      : Button_switch testbench
-------------------------------------------------------------------------------
-- File       : Button_switch_tb.vhd
-- Author     : Aabee Ceedee  <a.b.ceedee@hva.nl>
-- Created    : 2026-12-01
-- Last update: 2026-12-01
-- Standard   : VHDL'93/02
-------------------------------------------------------------------------------
-- Description: Larger description here.
-------------------------------------------------------------------------------
-- Revisions  :
-- Date        Version  Author      Description
-- 2026-03-13  1.0      abeeceedee  Created
-------------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.math_real.ceil;
use ieee.math_real.log2;
use ieee.math_real.uniform;

entity Button_switch_tb is
end entity Button_switch_tb;

architecture testbench of Button_switch_tb is
	component Button_switch is
		port(clk 			  : in std_logic;
		     rst_n 			  : in std_logic;
		     btn	 		  : in std_logic;
      	 	 btn_switch   : out std_logic);
	end component;

	-- constants
	constant CLK_FREQ           : integer := 12000000;
	constant CLOCK_PERIOD 		: time := 1 sec / CLK_FREQ;

	constant BTN_PRESS_DURATION : time := 20 ms; --Asumed duration of a button press in ms.
	constant CLKS_PER_DEBOUNCE	: real := real(BTN_PRESS_DURATION / CLOCK_PERIOD);
	
	-- signals
	signal clk 					    : std_logic := '0';
	signal rst_n				    : std_logic := '0';
	signal btn				    : std_logic := '0';
	signal btn_switch 		  : std_logic := '0';

	-- procedures
	procedure button_press(
		signal clock		: in 	std_logic;
		signal button		: inout std_logic
	) is 
		variable seed1, seed2 : positive := 1; --Seeds for generating random numbers.
		variable rand_real : real;
	begin
		--Debounce is being simulated.
		for i in 0 to integer(ceil(0.05 * CLKS_PER_DEBOUNCE)) loop
			uniform(seed1, seed2, rand_real); --Put random number in rand_real.
			button <= not button;	

			for j in 0 to integer(rand_real * 10.0) loop
				wait until rising_edge(clock);
			end loop;
		end loop;
		
		--Debounce is gone, the button is being pressed.
		button <= '1';
		wait for BTN_PRESS_DURATION;

		--Debounce is being simulated.
		for i in 0 to integer(ceil(0.05 * CLKS_PER_DEBOUNCE)) loop
			uniform(seed1, seed2, rand_real); --Put random number in rand_real.
			button <= not button;	

			for j in 0 to integer(rand_real * 10.0) loop
				wait until rising_edge(clock);
			end loop;
		end loop;
		
		--Debounce is gone, the button is released.
		button <= '0'; 

	end procedure button_press;

begin
 
	DUT : Button_switch

		port map(clk => clk,
	 		 rst_n => rst_n,
			 btn => btn,
			 btn_switch => btn_switch);

	clk <= not clk after 0.5 * CLOCK_PERIOD;

	stimuli: process

		variable seed1, seed2 : positive := 1; --Seeds for generating random numbers.
		variable rand_real : real;

	begin

		rst_n <= '0';
		wait for 0.25 * CLOCK_PERIOD;
		rst_n <= '1';

		button_press(clk, btn);
		wait for 2*BTN_PRESS_DURATION;

		button_press(clk, btn);
		wait for 2*BTN_PRESS_DURATION;

		button_press(clk, btn);
		wait for 2*BTN_PRESS_DURATION;

		wait;
	end process stimuli;
end architecture testbench;