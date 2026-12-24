library ieee;
use ieee.std_logic_1164.all;

entity vga_uart_top is
    port (
        clk100, reset, uart_rx, ps2_clk, ps2_data : in std_logic;
        hsync, vsync : out std_logic;
        vga_r, vga_g, vga_b : out std_logic_vector(3 downto 0)
    );
end entity;

architecture structural of vga_uart_top is
    signal rx_data, scan_code : std_logic_vector(7 downto 0);
    signal rx_ready, rx_error, code_ready : std_logic;
    signal red_value, green_value, blue_value : std_logic_vector(3 downto 0);
    signal rect_x : integer range 0 to 320;
    signal rect_y : integer range 0 to 240;
    signal pixel_x : integer range 0 to 799;
    signal pixel_y : integer range 0 to 524;
    signal active_video : std_logic;
    signal reset_sync : std_logic_vector(1 downto 0) := "11";
    signal rst : std_logic;
    attribute ASYNC_REG : string;
    attribute ASYNC_REG of reset_sync : signal is "TRUE";
begin
    -- Synchronize the external push-button to the system clock.
    process(clk100)
    begin
        if rising_edge(clk100) then
            reset_sync <= reset_sync(0) & reset;
        end if;
    end process;
    rst <= reset_sync(1);

    uart_unit: entity work.uart_receiver
        port map (
            clk      => clk100,
            reset    => rst,
            uart_rx  => uart_rx,
            rx_data  => rx_data,
            rx_ready => rx_ready,
            rx_error => rx_error
        );
    rgb_unit: entity work.rgb_decoder
        port map (
            clk         => clk100,
            reset       => rst,
            rx_data     => rx_data,
            rx_ready    => rx_ready,
            rx_error    => rx_error,
            red_value   => red_value,
            green_value => green_value,
            blue_value  => blue_value
        );
    keyboard_unit: entity work.ps2_receiver
        port map (
            clk        => clk100,
            reset      => rst,
            ps2_clk    => ps2_clk,
            ps2_data   => ps2_data,
            scan_code  => scan_code,
            code_ready => code_ready
        );
    position_unit: entity work.position_control
        port map (
            clk        => clk100,
            reset      => rst,
            scan_code  => scan_code,
            code_ready => code_ready,
            rect_x     => rect_x,
            rect_y     => rect_y
        );
    timing_unit: entity work.vga_timing
        port map (
            clk          => clk100,
            reset        => rst,
            hsync        => hsync,
            vsync        => vsync,
            active_video => active_video,
            pixel_x      => pixel_x,
            pixel_y      => pixel_y
        );
    draw_unit: entity work.vga_draw
        port map (
            active_video => active_video,
            pixel_x      => pixel_x,
            pixel_y      => pixel_y,
            rect_x       => rect_x,
            rect_y       => rect_y,
            red_value    => red_value,
            green_value  => green_value,
            blue_value   => blue_value,
            vga_r        => vga_r,
            vga_g        => vga_g,
            vga_b        => vga_b
        );
end architecture;
