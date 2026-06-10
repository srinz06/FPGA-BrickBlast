library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity top_level is
    port (
        clk            : in  std_logic;
        sw             : in  std_logic_vector(9 downto 0);
        key0           : in  std_logic;
        key1           : in  std_logic;

        vga_red        : out std_logic_vector(3 downto 0);
        vga_green      : out std_logic_vector(3 downto 0);
        vga_blue       : out std_logic_vector(3 downto 0);
        vga_hs         : out std_logic;
        vga_vs         : out std_logic;

        hex0           : out std_logic_vector(6 downto 0);
        hex1           : out std_logic_vector(6 downto 0);
        hex2           : out std_logic_vector(6 downto 0);
        hex3           : out std_logic_vector(6 downto 0);
        hex4           : out std_logic_vector(6 downto 0);
        hex5           : out std_logic_vector(6 downto 0);

        GSENSOR_SCLK   : out std_logic;
        GSENSOR_SDI    : inout std_logic;
        GSENSOR_SDO    : in std_logic;
        GSENSOR_CS_n   : out std_logic
    );
end top_level;

architecture STR of top_level is

    constant C0 : std_logic_vector(3 downto 0) := (others => '0');

    signal rst        : std_logic;
    signal vga_clk    : std_logic;
    signal accel_x    : signed(15 downto 0);

begin

    rst <= '0';

    U_VGA : entity work.vga
    port map (
        clk      => vga_clk,
        rst      => rst,
        lu       => sw(8),
        ld       => sw(9),
        ru       => sw(0),
        rd       => sw(1),
        en       => sw(5),
        start    => key0,
        restart  => key1,
        accel_x  => accel_x,
        red      => vga_red,
        green    => vga_green,
        blue     => vga_blue,
        h_sync   => vga_hs,
        v_sync   => vga_vs,
        video_on => open
    );

    U_CLK_DIV : entity work.clk_div
    generic map (
        clk_in_freq  => 2,
        clk_out_freq => 1
    )
    port map (
        clk_in  => clk,
        clk_out => vga_clk,
        rst     => rst
    );

   U_ACCEL : entity work.adxl345_spi
port map (
    clk   => clk,
    rst   => rst,
    sclk  => GSENSOR_SCLK,
    mosi  => GSENSOR_SDI,
    miso  => GSENSOR_SDO,
    cs_n  => GSENSOR_CS_n,
    accel_x => accel_x
);

    U_LED0 : entity work.decoder7seg port map (input => std_logic_vector(accel_x(3 downto 0)),   output => hex0);
    U_LED1 : entity work.decoder7seg port map (input => std_logic_vector(accel_x(7 downto 4)),   output => hex1);
    U_LED2 : entity work.decoder7seg port map (input => std_logic_vector(accel_x(11 downto 8)),  output => hex2);
    U_LED3 : entity work.decoder7seg port map (input => std_logic_vector(accel_x(15 downto 12)), output => hex3);
    U_LED4 : entity work.decoder7seg port map (input => C0, output => hex4);
    U_LED5 : entity work.decoder7seg port map (input => C0, output => hex5);

end STR;