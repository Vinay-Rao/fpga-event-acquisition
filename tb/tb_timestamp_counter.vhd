
library ieee;
use ieee.std_logic_1164.all;
use std.env.all;

entity tb_timestamp_counter is
end entity tb_timestamp_counter;

architecture simulation of tb_timestamp_counter is

    signal clk       : std_logic := '0';
    signal reset_n   : std_logic := '0';
    signal timestamp : std_logic_vector(31 downto 0);

begin

    -- Generate 50 MHz clock (20 ns period)
    clk <= not clk after 10 ns;

    -- Instantiate the counter
    DUT: entity work.timestamp_counter
        port map (
            clk       => clk,
            reset_n   => reset_n,
            timestamp => timestamp
        );

    -- Test stimulus
    stimulus: process
    begin

        -- Test 1: Apply reset
        reset_n <= '0';

        wait until rising_edge(clk);
        wait for 1 ns;

        assert timestamp = x"00000000"
            report "Test 1 failed: Reset did not clear counter"
            severity error;

        -- Keep reset active for another clock
        wait until rising_edge(clk);
        wait for 1 ns;

        assert timestamp = x"00000000"
            report "Test 2 failed: Counter changed during reset"
            severity error;

        -- Test 3: Release reset
        reset_n <= '1';

        wait until rising_edge(clk);
        wait for 1 ns;

        assert timestamp = x"00000001"
            report "Test 3 failed: First increment incorrect"
            severity error;

        -- Test 4: Check consecutive increments
        wait until rising_edge(clk);
        wait for 1 ns;

        assert timestamp = x"00000002"
            report "Test 4 failed: Second increment incorrect"
            severity error;

        wait until rising_edge(clk);
        wait for 1 ns;

        assert timestamp = x"00000003"
            report "Test 5 failed: Third increment incorrect"
            severity error;

        -- Test 6: Assert reset between clock edges
        reset_n <= '0';
        wait for 1 ns;

        assert timestamp = x"00000003"
            report "Test 6 failed: Synchronous reset acted immediately"
            severity error;

        -- Wait for the next rising edge
        wait until rising_edge(clk);
        wait for 1 ns;

        assert timestamp = x"00000000"
            report "Test 7 failed: Counter did not reset"
            severity error;

        -- Test 8: Release reset and check counting resumes
        reset_n <= '1';

        wait until rising_edge(clk);
        wait for 1 ns;

        assert timestamp = x"00000001"
            report "Test 8 failed: Counter did not resume"
            severity error;

        report "All timestamp counter tests passed!";
        stop;
        wait;

    end process;

end architecture simulation;

