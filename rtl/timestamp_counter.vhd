library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity timestamp_counter is
    port (
        clk       : in  std_logic;
        reset_n   : in  std_logic;
        timestamp : out std_logic_vector(31 downto 0)
    );
end entity timestamp_counter;

architecture rtl of timestamp_counter is

    signal count : unsigned(31 downto 0);

begin

    process(clk)
    begin
        if rising_edge(clk) then
            if reset_n = '0' then
                count <= (others => '0');
            else
                count <= count + 1;
            end if;
        end if;
    end process;

    timestamp <= std_logic_vector(count);

end architecture rtl;
