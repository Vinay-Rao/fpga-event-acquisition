library ieee;
use ieee.std_logic_1164.all;

entity event_synchronizer is
    port (
        clk         : in  std_logic;
        reset_n     : in  std_logic;
        event_in    : in  std_logic;
        event_pulse : out std_logic
    );
end entity event_synchronizer;

architecture rtl of event_synchronizer is

    signal sync_ff1   : std_logic := '0';
    signal sync_ff2   : std_logic := '0';
    signal sync_ff2_d : std_logic := '0';

begin

    process(clk)
    begin
        if rising_edge(clk) then
            if reset_n = '0' then
                sync_ff1   <= '0';
                sync_ff2   <= '0';
                sync_ff2_d <= '0';
            else
                sync_ff1   <= event_in;
                sync_ff2   <= sync_ff1;
                sync_ff2_d <= sync_ff2;
            end if;
        end if;
    end process;

    event_pulse <= sync_ff2 and not sync_ff2_d;

end architecture rtl;
