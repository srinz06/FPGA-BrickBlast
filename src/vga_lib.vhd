library ieee;
use ieee.std_logic_1164.all;

package vga_lib is

    -----------------------------------------------------------------------------
    -- VGA timing constants

    constant H_DISPLAY_END : integer := 639;
    constant HSYNC_BEGIN   : integer := 659;
    constant H_VERT_INC    : integer := 699;
    constant HSYNC_END     : integer := 755;
    constant H_MAX         : integer := 801;

    constant V_DISPLAY_END : integer := 479;
    constant VSYNC_BEGIN   : integer := 493;
    constant VSYNC_END     : integer := 494;
    constant V_MAX         : integer := 526;

    -----------------------------------------------------------------------------
    -- Counter widths

    constant COUNT_WIDTH : integer := 10;
    subtype COUNT_RANGE is natural range COUNT_WIDTH-1 downto 0;

    -----------------------------------------------------------------------------
    -- Game state encodings

    constant STATE_START    : std_logic_vector(1 downto 0) := "00";
    constant STATE_PLAY     : std_logic_vector(1 downto 0) := "01";
    constant STATE_GAMEOVER : std_logic_vector(1 downto 0) := "10";
    constant STATE_WIN      : std_logic_vector(1 downto 0) := "11";

    -----------------------------------------------------------------------------
    -- Paddle constants

    constant PADDLE_WIDTH   : integer := 80;
    constant PADDLE_HEIGHT  : integer := 12;
    constant PADDLE_Y       : integer := 440;
    constant PADDLE_SPEED   : integer := 8;
    constant PADDLE_START_X : integer := 280;

    -----------------------------------------------------------------------------
    -- Ball constants

    constant BALL_SIZE      : integer := 10;
    constant BALL_START_X   : integer := 315;
    constant BALL_START_Y   : integer := 300;
    constant BALL_SPEED_X   : integer := 2;
    constant BALL_SPEED_Y   : integer := 2;

    -----------------------------------------------------------------------------
    -- Brick constants

    constant BRICK_ROWS     : integer := 4;
    constant BRICK_COLS     : integer := 8;
    constant BRICK_WIDTH    : integer := 70;
    constant BRICK_HEIGHT   : integer := 20;
    constant BRICK_GAP      : integer := 6;
    constant BRICK_START_X  : integer := 25;
    constant BRICK_START_Y  : integer := 40;

end package vga_lib;