library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity seven_segment is
    port (
        clk         : in std_logic;
        reset       : in std_logic;
        red_value   : in std_logic_vector(3 downto 0);
        green_value : in std_logic_vector(3 downto 0);
        blue_value  : in std_logic_vector(3 downto 0);
        an          : out std_logic_vector(7 downto 0);
        seg         : out std_logic_vector(6 downto 0);
        dp          : out std_logic
    );
end entity;

architecture rtl of seven_segment is
    signal refresh_count : integer range 0 to 99999 := 0;
    signal digit_index : integer range 0 to 2 := 0;
    signal hex_value : std_logic_vector(3 downto 0);
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                refresh_count <= 0;
                digit_index <= 0;
            elsif refresh_count = 99999 then
                refresh_count <= 0;
                if digit_index = 2 then
                    digit_index <= 0;
                else
                    digit_index <= digit_index + 1;
                end if;
            else
                refresh_count <= refresh_count + 1;
            end if;
        end if;
    end process;

    process(digit_index, red_value, green_value, blue_value)
    begin
        an <= (others => '1');
        case digit_index is
            when 0 => an(0) <= '0'; hex_value <= red_value;
            when 1 => an(1) <= '0'; hex_value <= green_value;
            when others => an(2) <= '0'; hex_value <= blue_value;
        end case;
    end process;

    -- Active low cathodes, seg = a b c d e f g
    with hex_value select seg <=
        "0000001" when x"0",
        "1001111" when x"1",
        "0010010" when x"2",
        "0000110" when x"3",
        "1001100" when x"4",
        "0100100" when x"5",
        "0100000" when x"6",
        "0001111" when x"7",
        "0000000" when x"8",
        "0000100" when x"9",
        "0001000" when x"A",
        "1100000" when x"B",
        "0110001" when x"C",
        "1000010" when x"D",
        "0110000" when x"E",
        "0111000" when others;
    dp <= '1';
end architecture;
