
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.env.all;

entity tb_fpga_event_acquisition_top is
end entity tb_fpga_event_acquisition_top;

architecture sim of tb_fpga_event_acquisition_top is

    signal clk         : std_logic := '0';
    signal reset_n     : std_logic := '0';
    signal event_in    : std_logic := '0';
    signal lost_event  : std_logic;

    signal reg_addr    : std_logic_vector(3 downto 0) := (others => '0');
    signal reg_rd_en   : std_logic := '0';
    signal reg_wr_en   : std_logic := '0';
    signal reg_wr_data : std_logic_vector(31 downto 0) := (others => '0');
    signal reg_rd_data : std_logic_vector(31 downto 0);
    signal reg_ready   : std_logic;

    constant ADDR_STATUS    : std_logic_vector(3 downto 0) := x"0";
    constant ADDR_DATA_LOW  : std_logic_vector(3 downto 0) := x"4";
    constant ADDR_DATA_HIGH : std_logic_vector(3 downto 0) := x"8";

begin

    -- 50 MHz clock: 20 ns period
    clk <= not clk after 10 ns;

    -- Device under test
    dut : entity work.fpga_event_acquisition_top
        port map (
            clk         => clk,
            reset_n     => reset_n,
            event_in    => event_in,
            lost_event  => lost_event,

            reg_addr    => reg_addr,
            reg_rd_en   => reg_rd_en,
            reg_wr_en   => reg_wr_en,
            reg_wr_data => reg_wr_data,
            reg_rd_data => reg_rd_data,
            reg_ready   => reg_ready
        );

    stimulus : process

        variable read_value : std_logic_vector(31 downto 0);
        variable status     : std_logic_vector(31 downto 0);
        variable data_low   : std_logic_vector(31 downto 0);
        variable data_high  : std_logic_vector(31 downto 0);
        variable record_found : boolean := false;

	variable first_timestamp  : unsigned(31 downto 0);
        variable second_timestamp : unsigned(31 downto 0);

        -- Perform one host register read transaction
        procedure read_register (
            constant address : in std_logic_vector(3 downto 0);
            variable result  : out std_logic_vector(31 downto 0)
        ) is
        begin
            reg_addr  <= address;
            reg_rd_en <= '1';

            wait until rising_edge(clk);
            wait for 1 ns;

            assert reg_ready = '1'
                report "Host read was not acknowledged"
                severity failure;

            result := reg_rd_data;

            reg_rd_en <= '0';

            wait until rising_edge(clk);
            wait for 1 ns;
        end procedure;

	-- Send POP command to release current record
        procedure pop_record is
        begin
            reg_addr    <= x"C";
            reg_wr_data <= x"00000001";
            reg_wr_en   <= '1';

            wait until rising_edge(clk);
            wait for 1 ns;

            assert reg_ready = '1'
                report "POP command was not acknowledged"
                severity failure;

            reg_wr_en <= '0';

            wait until rising_edge(clk);
            wait for 1 ns;
        end procedure;

    begin

        ------------------------------------------------
        -- TEST 1: Reset
        ------------------------------------------------
        report "TEST 1: Applying reset";

        reset_n <= '0';
        event_in <= '0';

        wait for 50 ns;

        reset_n <= '1';

        wait for 50 ns;

        ------------------------------------------------
        -- TEST 2: Generate one external event
        ------------------------------------------------
        report "TEST 2: Generating one external event";

        wait until falling_edge(clk);
        event_in <= '1';

        wait until falling_edge(clk);
        event_in <= '0';

        ------------------------------------------------
        -- TEST 3: Wait for host record availability
        ------------------------------------------------
        report "TEST 3: Waiting for RECORD_VALID";

        for i in 0 to 30 loop

            read_register(ADDR_STATUS, status);

            if status(0) = '1' then
                record_found := true;
                exit;
            end if;

        end loop;

        assert record_found
            report "FAIL: Event record did not reach host interface"
            severity failure;

        report "PASS: Host reports RECORD_VALID = 1";

        ------------------------------------------------
        -- TEST 4: Read DATA_LOW
        ------------------------------------------------
        report "TEST 4: Reading DATA_LOW";

        read_register(ADDR_DATA_LOW, data_low);

        assert data_low(15 downto 8) = x"01"
            report "FAIL: Incorrect event ID"
            severity failure;

        assert data_low(7 downto 0) = x"00"
            report "FAIL: Incorrect event flags"
            severity failure;

        report "PASS: Event ID and flags are correct";

        ------------------------------------------------
        -- TEST 5: Read DATA_HIGH
        ------------------------------------------------
        report "TEST 5: Reading DATA_HIGH";

        read_register(ADDR_DATA_HIGH, data_high);

        -- Timestamp occupies the upper 32 bits of
        -- the 48-bit event record.
        assert (data_high(15 downto 0) /= x"0000") or
               (data_low(31 downto 16) /= x"0000")
            report "FAIL: Timestamp is zero"
            severity failure;

        report "PASS: Timestamp is nonzero";

        ------------------------------------------------
        -- TEST 6: Check lost-event indicator
        ------------------------------------------------
        assert lost_event = '0'
            report "FAIL: Unexpected lost event"
            severity failure;

        report "PASS: No event was lost";

        ------------------------------------------------
        -- TEST 7: Save first event timestamp
        ------------------------------------------------
        first_timestamp :=
            unsigned(data_high(15 downto 0) & data_low(31 downto 16));

        ------------------------------------------------
        -- TEST 8: Generate second event
        ------------------------------------------------
        report "TEST 8: Generating second external event";

        wait until falling_edge(clk);
        event_in <= '1';

        wait until falling_edge(clk);
        event_in <= '0';

        wait for 100 ns;

        ------------------------------------------------
        -- TEST 8B: Generate third external event
        ------------------------------------------------
        report "TEST 8B: Generating third external event";

        wait until falling_edge(clk);
        event_in <= '1';

        wait until falling_edge(clk);
        event_in <= '0';

        wait for 100 ns;

        assert lost_event = '0'
            report "FAIL: Event lost while FIFO buffering"
            severity failure;

        report "PASS: Three events generated without loss";

        ------------------------------------------------
        -- TEST 9: First record must remain unchanged
        ------------------------------------------------
        report "TEST 9: Checking first record is held";

        read_register(ADDR_DATA_LOW, read_value);

        assert read_value = data_low
            report "FAIL: First record was overwritten"
            severity failure;

        report "PASS: First record remains unchanged";

        ------------------------------------------------
        -- TEST 10: Release first record
        ------------------------------------------------
        report "TEST 10: Sending POP command";

        pop_record;

        ------------------------------------------------
        -- TEST 11: Wait for second record
        ------------------------------------------------
        report "TEST 11: Waiting for second record";

        record_found := false;

        for i in 0 to 30 loop

            read_register(ADDR_STATUS, status);

            if status(0) = '1' then
                record_found := true;
                exit;
            end if;

        end loop;

        assert record_found
            report "FAIL: Second record not received"
            severity failure;

        ------------------------------------------------
        -- TEST 12: Read second record
        ------------------------------------------------
        read_register(ADDR_DATA_LOW, data_low);
        read_register(ADDR_DATA_HIGH, data_high);

        second_timestamp :=
            unsigned(data_high(15 downto 0) & data_low(31 downto 16));

        assert second_timestamp > first_timestamp
            report "FAIL: Second timestamp is not later"
            severity failure;

        assert data_low(15 downto 8) = x"01"
            report "FAIL: Incorrect second event ID"
            severity failure;

        assert data_low(7 downto 0) = x"00"
            report "FAIL: Incorrect second event flags"
            severity failure;

        report "PASS: Second event received correctly";

        ------------------------------------------------
        -- TEST 13: Release second record
        ------------------------------------------------
        report "TEST 13: Popping second record";

        pop_record;

        ------------------------------------------------
        -- TEST 14: Wait for third record
        ------------------------------------------------
        report "TEST 14: Waiting for third record";

        record_found := false;

        for i in 0 to 30 loop
            read_register(ADDR_STATUS, status);

            if status(0) = '1' then
                record_found := true;
                exit;
            end if;
        end loop;

        assert record_found
            report "FAIL: Third record not received"
            severity failure;

        ------------------------------------------------
        -- TEST 15: Verify third record
        ------------------------------------------------
        report "TEST 15: Checking third record";

        read_register(ADDR_DATA_LOW, data_low);
        read_register(ADDR_DATA_HIGH, data_high);

        assert unsigned(data_high(15 downto 0) & data_low(31 downto 16))
               > second_timestamp
            report "FAIL: Third timestamp is not later"
            severity failure;

        assert data_low(15 downto 8) = x"01"
            report "FAIL: Incorrect third event ID"
            severity failure;

        assert data_low(7 downto 0) = x"00"
            report "FAIL: Incorrect third event flags"
            severity failure;

        report "PASS: Third event received correctly";

        ------------------------------------------------
        -- TEST 16: Release third record
        ------------------------------------------------
        pop_record;

        wait for 50 ns;

        read_register(ADDR_STATUS, status);

        assert status(0) = '0'
            report "FAIL: Unexpected additional record"
            severity failure;

        report "PASS: FIFO and host interface are empty";

        ------------------------------------------------
        -- TEST 17: Reset before FIFO-full scenario
        ------------------------------------------------
        report "TEST 17: Resetting before FIFO-full test";

        reset_n <= '0';
        event_in <= '0';
        wait for 40 ns;
        reset_n <= '1';
        wait for 40 ns;

        ------------------------------------------------
        -- TEST 18: Generate the host-held first record
        ------------------------------------------------
        report "TEST 18: Generating host-held first record";

        wait until falling_edge(clk);
        event_in <= '1';
        wait until falling_edge(clk);
        event_in <= '0';
        wait for 100 ns;

        record_found := false;
        for i in 0 to 30 loop
            read_register(ADDR_STATUS, status);
            if status(0) = '1' then
                record_found := true;
                exit;
            end if;
        end loop;

        assert record_found
            report "FAIL: Initial host-held record did not arrive"
            severity failure;

        read_register(ADDR_DATA_LOW, data_low);
        read_register(ADDR_DATA_HIGH, data_high);
        first_timestamp :=
            unsigned(data_high(15 downto 0) & data_low(31 downto 16));

        report "PASS: First record is held by host interface";

        ------------------------------------------------
        -- TEST 19: Fill all 16 FIFO entries behind held record
        ------------------------------------------------
        report "TEST 19: Filling the 16-entry FIFO";

        for event_number in 1 to 16 loop
            wait until falling_edge(clk);
            event_in <= '1';
            wait until falling_edge(clk);
            event_in <= '0';

            -- Allow the two-flop synchronizer and edge detector
            -- to produce one complete event_pulse per input event.
            wait until rising_edge(clk);
            wait for 1 ns;
            wait until rising_edge(clk);
            wait for 1 ns;

            assert lost_event = '0'
                report "FAIL: Event lost before all 16 FIFO entries were filled"
                severity failure;

            wait until rising_edge(clk);
            wait for 1 ns;
            wait until rising_edge(clk);
            wait for 1 ns;
        end loop;

        report "PASS: 16 events accepted without loss";

        ------------------------------------------------
        -- TEST 20: Attempt one additional event when FIFO is full
        ------------------------------------------------
        report "TEST 20: Generating overflow event";

        wait until falling_edge(clk);
        event_in <= '1';
        wait until falling_edge(clk);
        event_in <= '0';

        wait until rising_edge(clk);
        wait for 1 ns;

        assert lost_event = '1'
            report "FAIL: lost_event was not asserted for FIFO overflow"
            severity failure;

        report "PASS: Overflow event was rejected and lost_event asserted";

        wait until rising_edge(clk);
        wait for 1 ns;
        assert lost_event = '0'
            report "FAIL: lost_event did not deassert after overflow pulse"
            severity failure;

        ------------------------------------------------
        -- TEST 21: Verify first host-held record was not overwritten
        ------------------------------------------------
        report "TEST 21: Verifying host-held record";

        read_register(ADDR_DATA_LOW, read_value);
        assert read_value = data_low
            report "FAIL: Host-held record changed during FIFO filling"
            severity failure;

        report "PASS: Host-held record remained unchanged";

        ------------------------------------------------
        -- TEST 22: Drain all 16 queued records in FIFO order
        ------------------------------------------------
        report "TEST 22: Draining the 16 queued FIFO records";

        -- Release the original host-held record. The first FIFO
        -- entry should then be prefetched into the holding register.
        pop_record;

        for record_number in 1 to 16 loop
            record_found := false;

            for poll_number in 0 to 30 loop
                read_register(ADDR_STATUS, status);
                if status(0) = '1' then
                    record_found := true;
                    exit;
                end if;
            end loop;

            assert record_found
                report "FAIL: A queued FIFO record was missing"
                severity failure;

            read_register(ADDR_DATA_LOW, data_low);
            read_register(ADDR_DATA_HIGH, data_high);

            second_timestamp :=
                unsigned(data_high(15 downto 0) & data_low(31 downto 16));

            assert second_timestamp > first_timestamp
                report "FAIL: FIFO records were not delivered in timestamp order"
                severity failure;

            assert data_low(15 downto 8) = x"01" and
                   data_low(7 downto 0) = x"00"
                report "FAIL: Incorrect event ID or flags in queued record"
                severity failure;

            first_timestamp := second_timestamp;
            pop_record;
        end loop;

        ------------------------------------------------
        -- TEST 23: Confirm dropped event was not stored
        ------------------------------------------------
        report "TEST 23: Confirming FIFO is empty after draining";

        wait for 50 ns;
        read_register(ADDR_STATUS, status);

        assert status(0) = '0'
            report "FAIL: Unexpected record remained after draining 16 entries"
            severity failure;

        report "PASS: Exactly 16 queued records drained; overflow event absent";

        ------------------------------------------------
        -- TEST 24: Reset before empty-FIFO host-read scenario
        ------------------------------------------------
        report "TEST 24: Resetting before empty-FIFO test";

        reset_n <= '0';
        event_in <= '0';
        wait for 40 ns;
        reset_n <= '1';
        wait for 40 ns;

        ------------------------------------------------
        -- TEST 25: Read STATUS repeatedly while FIFO is empty
        ------------------------------------------------
        report "TEST 25: Host reads STATUS while FIFO is empty";

        for poll_number in 1 to 5 loop
            read_register(ADDR_STATUS, status);
            assert status = x"00000000"
                report "FAIL: RECORD_VALID became set while FIFO was empty"
                severity failure;
        end loop;

        report "PASS: Empty STATUS reads acknowledged; RECORD_VALID stayed zero";

        ------------------------------------------------
        -- TEST 26: Read both data registers while no record is valid
        ------------------------------------------------
        report "TEST 26: Reading DATA_LOW and DATA_HIGH while empty";

        read_register(ADDR_DATA_LOW, data_low);
        read_register(ADDR_DATA_HIGH, data_high);

        assert data_low = x"00000000"
            report "FAIL: DATA_LOW was nonzero while no record was valid"
            severity failure;

        assert data_high = x"00000000"
            report "FAIL: DATA_HIGH was nonzero while no record was valid"
            severity failure;

        report "PASS: Both data registers returned zero while empty";

        ------------------------------------------------
        -- TEST 27: POP while no record is valid must be ignored
        ------------------------------------------------
        report "TEST 27: Issuing POP while no record is valid";

        pop_record;
        read_register(ADDR_STATUS, status);

        assert status = x"00000000"
            report "FAIL: Invalid POP changed empty interface state"
            severity failure;

        report "PASS: POP was acknowledged but ignored while empty";

        ------------------------------------------------
        -- TEST 28: Confirm interface remains empty and stable
        ------------------------------------------------
        report "TEST 28: Confirming interface remains empty";

        wait for 100 ns;
        read_register(ADDR_STATUS, status);

        assert status = x"00000000"
            report "FAIL: Unexpected record appeared while event input was idle"
            severity failure;

        assert lost_event = '0'
            report "FAIL: Unexpected lost-event indication while idle"
            severity failure;

        report "PASS: Interface remained empty and stable";

        ------------------------------------------------
        -- TEST COMPLETE
        ------------------------------------------------
        report "======================================";
        report "ALL BASIC, FIFO-OVERFLOW AND EMPTY-FIFO TESTS PASSED";
        report "======================================";

        std.env.stop;
        wait;

    end process;

end architecture sim;

