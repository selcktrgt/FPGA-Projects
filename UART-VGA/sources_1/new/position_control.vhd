library ieee;
use ieee.std_logic_1164.all;

entity position_control is
    port (
        clk, reset : in std_logic;
        scan_code : in std_logic_vector(7 downto 0);
        code_ready : in std_logic;
        rect_x : out integer range 0 to 320;
        rect_y : out integer range 0 to 240
    );
end entity;

architecture rtl of position_control is
    constant STEP_SIZE : integer := 20;
    signal x_reg : integer range 0 to 320 := 160;
    signal y_reg : integer range 0 to 240 := 120;
    signal extended, released : std_logic := '0';
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                x_reg <= 160;
                y_reg <= 120;
                extended <= '0';
                released <= '0';
            elsif code_ready = '1' then
                if scan_code = x"E0" then
                    extended <= '1';
                elsif scan_code = x"F0" then
                    released <= '1';
                else
                    if extended = '1' and released = '0' then
                        case scan_code is
                            when x"74" =>
                                if x_reg <= 320-STEP_SIZE then x_reg <= x_reg+STEP_SIZE;
                                else x_reg <= 320; end if;
                            when x"6B" =>
                                if x_reg >= STEP_SIZE then x_reg <= x_reg-STEP_SIZE;
                                else x_reg <= 0; end if;
                            when x"75" =>
                                if y_reg >= STEP_SIZE then y_reg <= y_reg-STEP_SIZE;
                                else y_reg <= 0; end if;
                            when x"72" =>
                                if y_reg <= 240-STEP_SIZE then y_reg <= y_reg+STEP_SIZE;
                                else y_reg <= 240; end if;
                            when others => null;
                        end case;
                    end if;
                    extended <= '0';
                    released <= '0';
                end if;
            end if;
        end if;
    end process;
    rect_x <= x_reg;
    rect_y <= y_reg;
end architecture;
