library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity color_control is
    port (
        clk        : in  std_logic;
        reset      : in  std_logic;
        scan_code  : in  std_logic_vector(7 downto 0);
        code_ready : in  std_logic;
        red_value  : out std_logic_vector(3 downto 0);
        green_value: out std_logic_vector(3 downto 0);
        blue_value : out std_logic_vector(3 downto 0)
    );
end entity;

architecture rtl of color_control is
    signal red_reg   : unsigned(3 downto 0) := (others => '0');
    signal green_reg : unsigned(3 downto 0) := (others => '0');
    signal blue_reg  : unsigned(3 downto 0) := (others => '0');
    signal released  : std_logic := '0';
    signal extended  : std_logic := '0';
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                red_reg <= (others => '0');
                green_reg <= (others => '0');
                blue_reg <= (others => '0');
                released <= '0';
                extended <= '0';
            elsif code_ready = '1' then
                if scan_code = x"F0" then
                    released <= '1';
                elsif scan_code = x"E0" then
                    extended <= '1';
                else
                    if released = '0' and extended = '0' then
                        case scan_code is
                            when x"2D" => -- R
                                if red_reg < 15 then red_reg <= red_reg + 1; end if;
                            when x"2B" => -- F
                                if red_reg > 0 then red_reg <= red_reg - 1; end if;
                            when x"34" => -- G
                                if green_reg < 15 then green_reg <= green_reg + 1; end if;
                            when x"2C" => -- T
                                if green_reg > 0 then green_reg <= green_reg - 1; end if;
                            when x"32" => -- B
                                if blue_reg < 15 then blue_reg <= blue_reg + 1; end if;
                            when x"2A" => -- V
                                if blue_reg > 0 then blue_reg <= blue_reg - 1; end if;
                            when x"29" => -- Space
                                red_reg <= (others => '0');
                                green_reg <= (others => '0');
                                blue_reg <= (others => '0');
                            when x"5A" => -- Enter
                                red_reg <= (others => '1');
                                green_reg <= (others => '1');
                                blue_reg <= (others => '1');
                            when others => null;
                        end case;
                    end if;
                    released <= '0';
                    extended <= '0';
                end if;
            end if;
        end if;
    end process;

    red_value <= std_logic_vector(red_reg);
    green_value <= std_logic_vector(green_reg);
    blue_value <= std_logic_vector(blue_reg);
end architecture;
