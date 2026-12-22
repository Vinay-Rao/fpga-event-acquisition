
library ieee;
use ieee.std_logic_1164.all;
use std.env.all;

entity tb_event_synchronizer is
end entity tb_event_synchronizer;

architecture sim of tb_event_synchronizer is

    signal clk         : std_logic := '0';
    signal reset_n     : std_logic := '0';
    signal event_in    : std_logic := '0';
    signal event_pulse : std_logic;

begin

    -- 50 MHz clock: 20 ns period
    clk <= not clk after 10 ns;

    -- Device Under Test
    DUT: entity work.event_synchronizer
        port map (
            clk         => clk,
            reset_n     => reset_n,
            event_in    => event_in,
            event_pulse => event_pulse
        );

    -- Main test sequence
    stimulus: process

        variable pulse_count : integer := 0;
        variable pulse_start : time;

    begin

        -- TEST 1: Hold reset
        reset_n <= '0';
        wait for 25 ns;

        assert event_pulse = '0'
            report "TEST 1 FAILED: Output active during reset"
            severity failure;

        report "TEST 1 PASSED: Reset keeps output LOW";

        -- TEST 2: Release reset
        reset_n <= '1';
        wait for 20 ns;

        -- TEST 3: Apply first rising event
        event_in <= '1';

        wait until event_pulse = '1';
        pulse_start := now;

        report "TEST 3 PASSED: First event detected";

        wait until event_pulse = '0';

        assert (now - pulse_start) = 20 ns
            report "TEST 3 FAILED: First pulse width incorrect"
            severity failure;

        pulse_count := pulse_count + 1;

        report "TEST 3 PASSED: First pulse width is 20 ns";

        -- TEST 4: Keep input HIGH
        -- No additional pulse should occur
        wait for 60 ns;

        assert event_pulse = '0'
            report "TEST 4 FAILED: Repeated pulse while input HIGH"
            severity failure;

        report "TEST 4 PASSED: No repeated pulse while input HIGH";

        -- Return input LOW
        event_in <= '0';
        wait for 80 ns;

        -- TEST 5: Apply second rising event
        event_in <= '1';

        wait until event_pulse = '1';
        pulse_start := now;

        report "TEST 5 PASSED: Second event detected";

        wait until event_pulse = '0';

        assert (now - pulse_start) = 20 ns
            report "TEST 5 FAILED: Second pulse width incorrect"
            severity failure;

        pulse_count := pulse_count + 1;

        report "TEST 5 PASSED: Second pulse width is 20 ns";

        -- TEST 6: Verify total pulse count
        wait for 40 ns;

        assert pulse_count = 2
            report "TEST 6 FAILED: Expected exactly 2 pulses"
            severity failure;

        assert event_pulse = '0'
            report "TEST 6 FAILED: Unexpected extra pulse"
            severity failure;

        report "TEST 6 PASSED: Exactly 2 pulses generated";

        report "ALL EVENT SYNCHRONIZER TESTS PASSED!";

        stop;
        wait;

    end process;

end architecture sim;

