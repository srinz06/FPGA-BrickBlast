LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;
USE work.vga_lib.ALL;

ENTITY vga_sync_gen IS
PORT( clk: IN std_logic;
rst: IN std_logic;
h_count, v_count: OUT std_logic_vector(COUNT_RANGE);
h_sync, v_sync, video_on: OUT std_logic);
END vga_sync_gen;

ARCHITECTURE bhv OF vga_sync_gen IS

-- signals for counters
SIGNAL h_count_r: unsigned(h_count'range);
SIGNAL v_count_r: unsigned(v_count'range);

BEGIN

PROCESS(clk, rst)
BEGIN

IF (rst = '1') THEN
	h_count_r <= (others => '0');
	v_count_r <= (others => '0');
	video_on <= '0';
	h_sync <= '0';
	v_sync <= '0';
ELSIF (rising_edge(clk)) THEN

	-- h_count_r count conditions
	IF (h_count_r >= H_MAX) THEN
		h_count_r <= (others => '0');
	ELSE
		h_count_r <= h_count_r + 1;
	END IF;
	
	
	-- v_count_r count conditions
	IF (h_count_r = H_VERT_INC) then
		IF (v_count_r >= V_MAX) THEN
			v_count_r <= (others => '0');
		ELSE
			v_count_r <= v_count_r + 1;
		END IF;
	END IF;
	
	-- output conditionals --
	
	-- h_sync
	IF (h_count_r >= HSYNC_BEGIN) and (h_count_r <= HSYNC_END) then
		h_sync <= '0';
	ELSE
		h_sync <= '1';
	END IF;
	
	-- v_sync
	IF (v_count_r >= VSYNC_BEGIN) and (v_count_r <= VSYNC_END) then
		v_sync <= '0';
	ELSE
		v_sync <= '1';
	END IF;
	
	-- video_on
	IF (h_count_r > H_DISPLAY_END) or (v_count_r > V_DISPLAY_END) then
		video_on <= '0';
	ELSE
		video_on <= '1';
	END IF;

END IF;

-- default
--h_count_r <= h_count_r;
--v_count_r <= v_count_r;

END PROCESS;

-- update h and v count values
h_count <= std_logic_vector(h_count_r);
v_count <= std_logic_vector(v_count_r);

END bhv;