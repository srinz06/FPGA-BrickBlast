LIBRARY ieee;
USE ieee.std_logic_1164.all;
USE ieee.numeric_std.all;
USE ieee.math_real.all;

ENTITY CLK_DIV IS
GENERIC( clk_in_freq: positive := 2;
clk_out_freq: positive := 1);
PORT( clk_in: IN std_logic;
clk_out: OUT std_logic;
rst: IN std_logic);
END CLK_DIV;


ARCHITECTURE behavioral OF CLK_DIV IS

signal count : integer := 0;
signal temp : std_logic := '0';

BEGIN

process(clk_in, rst)
Begin

if (rst = '1') then
	-- is this what the reset is supposed to do?
	count <= 0; 
elsif (rising_edge(clk_in)) then
	if (count >= (clk_in_freq/2/clk_out_freq)-1) then
		temp <= not temp;
		count <= 0;
	else
		count <= count + 1;
	end if;
end if;

end process;
clk_out <= temp;

END;