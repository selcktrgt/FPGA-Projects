library ieee;
use ieee.std_logic_1164.all;

entity vga_keyboard_top is
    port (
        clk100   : in  std_logic;
        reset   : in  std_logic;
        ps2_clk : in  std_logic;
        ps2_data: in  std_logic;
        hsync   : out std_logic;
        vsync   : out std_logic;
        vga_r   : out std_logic_vector(3 downto 0);
        vga_g   : out std_logic_vector(3 downto 0);
        vga_b   : out std_logic_vector(3 downto 0);
        an      : out std_logic_vector(7 downto 0);
        seg     : out std_logic_vector(6 downto 0);
        dp      : out std_logic
    );
end entity;

architecture structural of vga_keyboard_top is
    signal scan_code : std_logic_vector(7 downto 0);
    signal code_ready : std_logic;
    signal red_value, green_value, blue_value : std_logic_vector(3 downto 0);
    signal active_video : std_logic;
    signal pixel_x : integer range 0 to 799;
    signal pixel_y : integer range 0 to 524;
begin
    keyboard_unit: entity work.ps2_receiver
        port map (
            clk => clk100, reset => reset,
            ps2_clk => ps2_clk, ps2_data => ps2_data,
            scan_code => scan_code, code_ready => code_ready
        );

    color_unit: entity work.color_control
        port map (
            clk => clk100, reset => reset,
            scan_code => scan_code, code_ready => code_ready,
            red_value => red_value,
            green_value => green_value,
            blue_value => blue_value
        );

    timing_unit: entity work.vga_timing
        port map (
            clk => clk100, reset => reset,
            hsync => hsync, vsync => vsync,
            active_video => active_video,
            pixel_x => pixel_x, pixel_y => pixel_y
        );

    draw_unit: entity work.vga_draw
        port map (
            active_video => active_video,
            pixel_x => pixel_x, pixel_y => pixel_y,
            red_value => red_value,
            green_value => green_value,
            blue_value => blue_value,
            vga_r => vga_r, vga_g => vga_g, vga_b => vga_b
        );

    display_unit: entity work.seven_segment
        port map (
            clk => clk100, reset => reset,
            red_value => red_value,
            green_value => green_value,
            blue_value => blue_value,
            an => an, seg => seg, dp => dp
        );
end architecture;
