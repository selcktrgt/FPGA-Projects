library ieee;
use ieee.std_logic_1164.all;

entity uart_receiver is
    port (
        clk, reset, uart_rx : in std_logic;
        rx_data : out std_logic_vector(7 downto 0);
        rx_ready, rx_error : out std_logic
    );
end entity;

architecture rtl of uart_receiver is
    constant CLKS_PER_BIT : integer := 868;
    type state_type is (idle, start_bit, data_bits, stop_bit);
    signal state : state_type := idle;
    signal rx_sync : std_logic_vector(1 downto 0) := "11";
    attribute ASYNC_REG : string;
    attribute ASYNC_REG of rx_sync : signal is "TRUE";
    signal count : integer range 0 to CLKS_PER_BIT-1 := 0;
    signal bit_index : integer range 0 to 7 := 0;
    signal data_reg : std_logic_vector(7 downto 0) := (others => '0');
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                rx_sync <= "11";
                state <= idle;
                count <= 0;
                bit_index <= 0;
                data_reg <= (others => '0');
                rx_data <= (others => '0');
                rx_ready <= '0';
                rx_error <= '0';
            else
                rx_sync <= rx_sync(0) & uart_rx;
                rx_ready <= '0';
                rx_error <= '0';
                case state is
                    when idle =>
                        count <= 0;
                        if rx_sync(1) = '0' then
                            state <= start_bit;
                        end if;
                    when start_bit =>
                        if count = CLKS_PER_BIT/2-1 then
                            count <= 0;
                            bit_index <= 0;
                            if rx_sync(1) = '0' then
                                state <= data_bits;
                            else
                                state <= idle;
                            end if;
                        else
                            count <= count + 1;
                        end if;
                    when data_bits =>
                        if count = CLKS_PER_BIT-1 then
                            count <= 0;
                            data_reg(bit_index) <= rx_sync(1);
                            if bit_index = 7 then
                                state <= stop_bit;
                            else
                                bit_index <= bit_index + 1;
                            end if;
                        else
                            count <= count + 1;
                        end if;
                    when stop_bit =>
                        if count = CLKS_PER_BIT-1 then
                            count <= 0;
                            if rx_sync(1) = '1' then
                                rx_data <= data_reg;
                                rx_ready <= '1';
                            else
                                rx_error <= '1';
                            end if;
                            state <= idle;
                        else
                            count <= count + 1;
                        end if;
                end case;
            end if;
        end if;
    end process;
end architecture;
