
library ieee;
use ieee.std_logic_1164.all;
use std.env.all;

entity tb_event_capture is
end entity tb_event_capture;

architecture sim of tb_event_capture is

    signal event_pulse : std_logic := '0';
    signal timestamp   : std_logic_vector(31 downto 0) := (others => '0');

    signal fifo_full   : std_logic := '0';
    signal fifo_wr_en  : std_logic;
    signal fifo_data   : std_logic_vector(47 downto 0);
    signal lost_event  : std_logic;

begin

    DUT: entity work.event_capture
        port map (
            event_pulse => event_pulse,
            timestamp   => timestamp,
            fifo_full   => fifo_full,
            fifo_wr_en  => fifo_wr_en,
            fifo_data   => fifo_data,
            lost_event  => lost_event
        );

    stimulus: process
    begin

        -- TEST 1: Event arrives, FIFO has space
        timestamp   <= x"00000007";
        event_pulse <= '1';
        fifo_full   <= '0';

        wait for 1 ns;

        assert fifo_wr_en = '1'
            report "TEST 1 FAILED: FIFO write not enabled"
            severity failure;

        assert fifo_data = x"000000070100"
            report "TEST 1 FAILED: Incorrect event record"
            severity failure;

        assert lost_event = '0'
            report "TEST 1 FAILED: Unexpected lost event"
            severity failure;

        report "TEST 1 PASSED";

        -- TEST 2: No event
        event_pulse <= '0';

        wait for 1 ns;

        assert fifo_wr_en = '0'
            report "TEST 2 FAILED: FIFO write enabled without event"
            severity failure;

        report "TEST 2 PASSED";

        -- TEST 3: Event arrives, FIFO is full
        event_pulse <= '1';
        fifo_full   <= '1';

        wait for 1 ns;

        assert fifo_wr_en = '0'
            report "TEST 3 FAILED: Write enabled when FIFO full"
            severity failure;

        assert lost_event = '1'
            report "TEST 3 FAILED: Lost event not indicated"
            severity failure;

        report "TEST 3 PASSED";

        -- TEST 4: FIFO becomes available
        fifo_full <= '0';

        wait for 1 ns;

        assert fifo_wr_en = '1'
            report "TEST 4 FAILED: Write not enabled when space available"
            severity failure;

        assert lost_event = '0'
            report "TEST 4 FAILED: Lost event incorrectly indicated"
            severity failure;

        report "TEST 4 PASSED";

        report "ALL EVENT CAPTURE TESTS PASSED!";

        stop;
        wait;

    end process;

end architecture sim;

