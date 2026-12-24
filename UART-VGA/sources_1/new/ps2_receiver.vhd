library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ps2_receiver is
    port (
        clk       : in  std_logic;
        reset     : in  std_logic;
        ps2_clk   : in  std_logic;
        ps2_data  : in  std_logic;
        scan_code : out std_logic_vector(7 downto 0);
        code_ready: out std_logic
    );
end entity;

architecture rtl of ps2_receiver is
    signal clk_sync  : std_logic_vector(2 downto 0) := (others => '1');
    signal data_sync : std_logic_vector(1 downto 0) := (others => '1');
    attribute ASYNC_REG : string;
    attribute ASYNC_REG of clk_sync : signal is "TRUE";
    attribute ASYNC_REG of data_sync : signal is "TRUE";
    signal clk_filter : std_logic_vector(7 downto 0) := (others => '1');
    signal clk_clean : std_logic := '1';
    signal clk_old   : std_logic := '1';
    signal bit_count : integer range 0 to 10 := 0;
    signal frame_data : std_logic_vector(10 downto 0) := (others => '1');
    signal timeout_count : integer range 0 to 199999 := 0;
begin
    process(clk)
        variable bits_next : std_logic_vector(10 downto 0);
        variable parity_bit : std_logic;
    begin
        if rising_edge(clk) then
            if reset = '1' then
                clk_sync <= (others => '1');
                data_sync <= (others => '1');
                clk_filter <= (others => '1');
                clk_clean <= '1';
                clk_old <= '1';
                bit_count <= 0;
                frame_data <= (others => '1');
                timeout_count <= 0;
                scan_code <= (others => '0');
                code_ready <= '0';
            else
                clk_sync <= clk_sync(1 downto 0) & ps2_clk;
                data_sync <= data_sync(0) & ps2_data;
                clk_filter <= clk_filter(6 downto 0) & clk_sync(2);

                if clk_filter = x"FF" then
                    clk_clean <= '1';
                elsif clk_filter = x"00" then
                    clk_clean <= '0';
                end if;
                clk_old <= clk_clean;
                code_ready <= '0';

                if timeout_count = 199999 then
                    bit_count <= 0;
                    timeout_count <= 0;
                else
                    timeout_count <= timeout_count + 1;
                end if;

                if clk_old = '1' and clk_clean = '0' then
                    timeout_count <= 0;
                    bits_next := frame_data;
                    bits_next(bit_count) := data_sync(1);
                    frame_data <= bits_next;
                    if bit_count = 10 then
                        bit_count <= 0;
                        parity_bit := '0';
                        for i in 1 to 9 loop
                            parity_bit := parity_bit xor bits_next(i);
                        end loop;
                        if bits_next(0) = '0' and bits_next(10) = '1'
                           and parity_bit = '1' then
                            scan_code <= bits_next(8 downto 1);
                            code_ready <= '1';
                        end if;
                    else
                        bit_count <= bit_count + 1;
                    end if;
                end if;
            end if;
        end if;
    end process;
end architecture;
