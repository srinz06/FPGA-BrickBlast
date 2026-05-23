library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity adxl345_spi is
port(
    clk      : in  std_logic;
    rst      : in  std_logic;

    sclk     : out std_logic;
    mosi     : out std_logic;
    miso     : in  std_logic;
    cs_n     : out std_logic;

    accel_x  : out signed(15 downto 0)
);
end;

architecture rtl of adxl345_spi is

type state_type is (
    INIT_ADDR,
    INIT_DATA,
    INIT_DONE,
    READ_CMD,
    READ_L,
    READ_H
);

signal state : state_type := INIT_ADDR;

signal clk_div : integer := 0;
signal spi_clk : std_logic := '0';

signal bit_cnt : integer range 0 to 7 := 0;

signal tx_byte : std_logic_vector(7 downto 0) := (others => '0');
signal rx_byte : std_logic_vector(7 downto 0) := (others => '0');

signal x_low  : std_logic_vector(7 downto 0);
signal x_high : std_logic_vector(7 downto 0);

begin

-- clock divider
process(clk)
begin
    if rising_edge(clk) then
        clk_div <= clk_div + 1;
        if clk_div = 50 then
            spi_clk <= not spi_clk;
            clk_div <= 0;
        end if;
    end if;
end process;

sclk <= spi_clk;

process(spi_clk, rst)
begin
if rst = '1' then
    state <= INIT_ADDR;
    cs_n <= '1';
    accel_x <= (others => '0');

elsif rising_edge(spi_clk) then

    case state is

    ------------------------------------------------------------------
    -- INIT: WRITE 0x2D = 0x08
    ------------------------------------------------------------------
    when INIT_ADDR =>
        cs_n <= '0';
        tx_byte <= x"2D";
        bit_cnt <= 7;
        state <= INIT_DATA;

    when INIT_DATA =>
        mosi <= tx_byte(bit_cnt);

        if bit_cnt = 0 then
            tx_byte <= x"08"; -- measurement mode
            bit_cnt <= 7;
            state <= INIT_DONE;
        else
            bit_cnt <= bit_cnt - 1;
        end if;

    when INIT_DONE =>
        mosi <= tx_byte(bit_cnt);

        if bit_cnt = 0 then
            cs_n <= '1';
            state <= READ_CMD;
        else
            bit_cnt <= bit_cnt - 1;
        end if;

    ------------------------------------------------------------------
    -- READ X (0x32 multi-byte)
    ------------------------------------------------------------------
    when READ_CMD =>
        cs_n <= '0';
        tx_byte <= x"F2"; -- read + multibyte
        bit_cnt <= 7;
        state <= READ_L;

    when READ_L =>
        mosi <= tx_byte(bit_cnt);

        if bit_cnt = 0 then
            bit_cnt <= 7;
            state <= READ_H;
        else
            bit_cnt <= bit_cnt - 1;
        end if;

    when READ_H =>
        rx_byte(bit_cnt) <= miso;

        if bit_cnt = 0 then
            x_low <= rx_byte;
            bit_cnt <= 7;
            state <= READ_CMD;
        else
            bit_cnt <= bit_cnt - 1;
        end if;

    end case;

end if;
end process;

-- combine (temporary, not perfect yet)
accel_x <= signed(x_high & x_low);

end rtl;