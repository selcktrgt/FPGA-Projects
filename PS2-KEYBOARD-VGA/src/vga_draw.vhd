library ieee;
use ieee.std_logic_1164.all;

entity vga_draw is
    port (
        active_video : in std_logic;
        pixel_x      : in integer range 0 to 799;
        pixel_y      : in integer range 0 to 524;
        red_value    : in std_logic_vector(3 downto 0);
        green_value  : in std_logic_vector(3 downto 0);
        blue_value   : in std_logic_vector(3 downto 0);
        vga_r        : out std_logic_vector(3 downto 0);
        vga_g        : out std_logic_vector(3 downto 0);
        vga_b        : out std_logic_vector(3 downto 0)
    );
end entity;

architecture rtl of vga_draw is
begin
    process(active_video, pixel_x, pixel_y, red_value, green_value, blue_value)
    begin
        vga_r <= (others => '0');
        vga_g <= (others => '0');
        vga_b <= (others => '0');

        -- merkezde 320 x 240 dikdortgen
        if active_video = '1' and
           pixel_x >= 160 and pixel_x < 480 and
           pixel_y >= 120 and pixel_y < 360 then
            vga_r <= red_value;
            vga_g <= green_value;
            vga_b <= blue_value;
        end if;
    end process;
end architecture;
