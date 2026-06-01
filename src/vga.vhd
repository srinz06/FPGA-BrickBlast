library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.vga_lib.all;

entity vga is
port(
    clk      : in  std_logic;
    rst      : in  std_logic;
    lu, ld, ru, rd, en, start, restart : in std_logic;
    accel_x  : in  signed(15 downto 0);
    red, green, blue : out std_logic_vector(3 downto 0);
    h_sync, v_sync : out std_logic;
    video_on : out std_logic
);
end vga;

architecture breakout of vga is

    signal h_count, v_count : std_logic_vector(COUNT_RANGE);
    signal h_int, v_int     : integer;
    signal v_sync_t         : std_logic;

    signal game_state : std_logic_vector(1 downto 0) := STATE_START;

    signal paddle_x : integer := PADDLE_START_X;

    signal ball_x   : integer := BALL_START_X;
    signal ball_y   : integer := BALL_START_Y;
    signal ball_dx  : integer := 2;
    signal ball_dy  : integer := -2;

    type brick_row_t is array (0 to BRICK_COLS-1) of std_logic;
    type brick_array_t is array (0 to BRICK_ROWS-1) of brick_row_t;
    signal bricks : brick_array_t := (others => (others => '1'));

    signal r_t, g_t, b_t : std_logic_vector(3 downto 0) := "0000";

begin

    sync_gen: entity work.vga_sync_gen
    port map(
        clk => clk,
        rst => rst,
        h_count => h_count,
        v_count => v_count,
        h_sync => h_sync,
        v_sync => v_sync_t,
        video_on => video_on
    );

    h_int <= to_integer(unsigned(h_count));
    v_int <= to_integer(unsigned(v_count));
    v_sync <= v_sync_t;

    process(v_sync_t)
        variable next_ball_x : integer;
        variable next_ball_y : integer;
        variable next_dx     : integer;
        variable next_dy     : integer;
        variable hit_brick   : boolean;
        variable bricks_left : integer;
        variable brick_x0    : integer;
        variable brick_y0    : integer;
        variable brick_x1    : integer;
        variable brick_y1    : integer;
    begin
        if rising_edge(v_sync_t) then

            if (game_state = STATE_START and start = '0') then
                game_state <= STATE_PLAY;
                paddle_x   <= PADDLE_START_X;
                ball_x     <= BALL_START_X;
                ball_y     <= BALL_START_Y;
                ball_dx    <= 2;
                ball_dy    <= -2;
                bricks     <= (others => (others => '1'));

            elsif ((game_state = STATE_GAMEOVER or game_state = STATE_WIN) and restart = '0') then
                game_state <= STATE_START;
                paddle_x   <= PADDLE_START_X;
                ball_x     <= BALL_START_X;
                ball_y     <= BALL_START_Y;
                ball_dx    <= 2;
                ball_dy    <= -2;
                bricks     <= (others => (others => '1'));

            elsif (game_state = STATE_PLAY and en = '0') then

                -- switches are active HIGH
                if (ru = '1' and rd = '0') then
                    if (paddle_x + PADDLE_WIDTH + PADDLE_SPEED <= H_DISPLAY_END) then
                        paddle_x <= paddle_x + PADDLE_SPEED;
                    else
                        paddle_x <= H_DISPLAY_END - PADDLE_WIDTH;
                    end if;
                elsif (rd = '1' and ru = '0') then
                    if (paddle_x - PADDLE_SPEED >= 0) then
                        paddle_x <= paddle_x - PADDLE_SPEED;
                    else
                        paddle_x <= 0;
                    end if;
                end if;

                next_ball_x := ball_x + ball_dx;
                next_ball_y := ball_y + ball_dy;
                next_dx := ball_dx;
                next_dy := ball_dy;

                -- left/right walls
                if (next_ball_x <= 0) then
                    next_ball_x := 0;
                    next_dx := 2;
                elsif (next_ball_x + BALL_SIZE >= H_DISPLAY_END) then
                    next_ball_x := H_DISPLAY_END - BALL_SIZE;
                    next_dx := -2;
                end if;

                -- top wall
                if (next_ball_y <= 0) then
                    next_ball_y := 0;
                    next_dy := 2;
                end if;

                -- paddle collision
                if ((next_ball_y + BALL_SIZE) >= PADDLE_Y and
                    next_ball_y <= (PADDLE_Y + PADDLE_HEIGHT) and
                    (next_ball_x + BALL_SIZE) >= paddle_x and
                    next_ball_x <= (paddle_x + PADDLE_WIDTH)) then

                    next_ball_y := PADDLE_Y - BALL_SIZE;
                    next_dy := -2;

                    if (next_ball_x + BALL_SIZE/2 < paddle_x + PADDLE_WIDTH/2) then
                        next_dx := -2;
                    else
                        next_dx := 2;
                    end if;
                end if;

                -- brick collision
                hit_brick := false;
                for r in 0 to BRICK_ROWS-1 loop
                    for c in 0 to BRICK_COLS-1 loop
                        brick_x0 := BRICK_START_X + c * (BRICK_WIDTH + BRICK_GAP);
                        brick_y0 := BRICK_START_Y + r * (BRICK_HEIGHT + BRICK_GAP);
                        brick_x1 := brick_x0 + BRICK_WIDTH;
                        brick_y1 := brick_y0 + BRICK_HEIGHT;

                        if (bricks(r)(c) = '1' and not hit_brick) then
                            if ((next_ball_x + BALL_SIZE) >= brick_x0 and
                                next_ball_x <= brick_x1 and
                                (next_ball_y + BALL_SIZE) >= brick_y0 and
                                next_ball_y <= brick_y1) then

                                bricks(r)(c) <= '0';
                                next_dy := -next_dy;
                                hit_brick := true;
                            end if;
                        end if;
                    end loop;
                end loop;

                ball_x  <= next_ball_x;
                ball_y  <= next_ball_y;
                ball_dx <= next_dx;
                ball_dy <= next_dy;

                if (next_ball_y + BALL_SIZE >= V_DISPLAY_END) then
                    game_state <= STATE_GAMEOVER;
                end if;

                bricks_left := 0;
                for r in 0 to BRICK_ROWS-1 loop
                    for c in 0 to BRICK_COLS-1 loop
                        if (bricks(r)(c) = '1') then
                            bricks_left := bricks_left + 1;
                        end if;
                    end loop;
                end loop;

                if (bricks_left = 0) then
                    game_state <= STATE_WIN;
                end if;

            end if;
        end if;
    end process;

    process(h_int, v_int, paddle_x, ball_x, ball_y, bricks, game_state)
        variable draw_brick : boolean;
        variable brick_x0   : integer;
        variable brick_y0   : integer;
        variable brick_x1   : integer;
        variable brick_y1   : integer;
    begin
        r_t <= "0000";
        g_t <= "0000";
        b_t <= "0000";

        if (game_state = STATE_START) then
            r_t <= "0000";
            g_t <= "0000";
            b_t <= "0011";

        elsif (game_state = STATE_GAMEOVER) then
            r_t <= "1111";
            g_t <= "0000";
            b_t <= "0000";

        elsif (game_state = STATE_WIN) then
            r_t <= "0000";
            g_t <= "1111";
            b_t <= "0000";

        else
            -- paddle
            if (h_int >= paddle_x and h_int < paddle_x + PADDLE_WIDTH and
                v_int >= PADDLE_Y and v_int < PADDLE_Y + PADDLE_HEIGHT) then
                r_t <= "1111";
                g_t <= "1111";
                b_t <= "1111";
            end if;

            -- ball
            if (h_int >= ball_x and h_int < ball_x + BALL_SIZE and
                v_int >= ball_y and v_int < ball_y + BALL_SIZE) then
                r_t <= "1111";
                g_t <= "1111";
                b_t <= "0000";
            end if;

            -- bricks
            draw_brick := false;
            for r in 0 to BRICK_ROWS-1 loop
                for c in 0 to BRICK_COLS-1 loop
                    brick_x0 := BRICK_START_X + c * (BRICK_WIDTH + BRICK_GAP);
                    brick_y0 := BRICK_START_Y + r * (BRICK_HEIGHT + BRICK_GAP);
                    brick_x1 := brick_x0 + BRICK_WIDTH;
                    brick_y1 := brick_y0 + BRICK_HEIGHT;

                    if (bricks(r)(c) = '1') then
                        if (h_int >= brick_x0 and h_int < brick_x1 and
                            v_int >= brick_y0 and v_int < brick_y1) then
                            draw_brick := true;
                        end if;
                    end if;
                end loop;
            end loop;

            if draw_brick then
                r_t <= "0000";
                g_t <= "1111";
                b_t <= "1111";
            end if;
        end if;
    end process;

    red   <= r_t;
    green <= g_t;
    blue  <= b_t;

end breakout;