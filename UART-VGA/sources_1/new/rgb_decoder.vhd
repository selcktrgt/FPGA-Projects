library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity rgb_decoder is
    port (
        clk, reset : in std_logic;
        rx_data : in std_logic_vector(7 downto 0);
        rx_ready, rx_error : in std_logic;
        red_value, green_value, blue_value : out std_logic_vector(3 downto 0)
    );
end entity;

architecture rtl of rgb_decoder is
    signal digit_count : integer range 0 to 2 := 0;
    signal pending_red, pending_green : std_logic_vector(3 downto 0) := (others => '0');
   
    function hex_digit(c : std_logic_vector(7 downto 0)) return integer is
        variable n : integer;
    begin
        n := to_integer(unsigned(c));
        if n >= 48 and n <= 57 then return n-48;
        elsif n >= 65 and n <= 70 then return n-55;
        elsif n >= 97 and n <= 102 then return n-87;
        else return -1;
        end if;
    end function;
begin
    process(clk)
        variable digit : integer range -1 to 15;
        variable nibble : std_logic_vector(3 downto 0);
    begin
        if rising_edge(clk) then
            if reset = '1' then
                digit_count <= 0;
                pending_red <= (others => '0');
                pending_green <= (others => '0');
                red_value <= x"F";
                green_value <= x"0";
                blue_value <= x"0";
            elsif rx_error = '1' then
                digit_count <= 0;
            elsif rx_ready = '1' then
                digit := hex_digit(rx_data);
                if digit < 0 then
                    -- CR/LF ya da gecersiz input tamamlanmamıs grubu iptal eder
                    digit_count <= 0;
                else
                    nibble := std_logic_vector(to_unsigned(digit, 4));
                    case digit_count is
                        when 0 =>
                            pending_red <= nibble;
                            digit_count <= 1;
                        when 1 =>
                            pending_green <= nibble;
                            digit_count <= 2;
                        when 2 =>
                            red_value <= pending_red;
                            green_value <= pending_green;
                            blue_value <= nibble;
                            digit_count <= 0;
                    end case;
                end if;
            end if;
        end if;
    end process;
end architecture;
