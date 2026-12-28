library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.env.all;

entity tb_fpga_event_acquisition_concurrent is
end entity tb_fpga_event_acquisition_concurrent;

architecture sim of tb_fpga_event_acquisition_concurrent is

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
    constant ADDR_CONTROL   : std_logic_vector(3 downto 0) := x"C";

begin

    -- 50 MHz clock: 20 ns period.
    clk <= not clk after 10 ns;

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

        variable status          : std_logic_vector(31 downto 0);
        variable data_low        : std_logic_vector(31 downto 0);
        variable data_high       : std_logic_vector(31 downto 0);
        variable first_timestamp  : unsigned(31 downto 0);
        variable second_timestamp : unsigned(31 downto 0);
        variable third_timestamp  : unsigned(31 downto 0);
        variable record_found     : boolean;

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
                report "FAIL: Host read was not acknowledged"
                severity failure;

            result := reg_rd_data;
            reg_rd_en <= '0';

            wait until rising_edge(clk);
            wait for 1 ns;
        end procedure;

        procedure pop_record is
        begin
            reg_addr    <= ADDR_CONTROL;
            reg_wr_data <= x"00000001";
            reg_wr_en   <= '1';

            wait until rising_edge(clk);
            wait for 1 ns;

            assert reg_ready = '1'
                report "FAIL: POP command was not acknowledged"
                severity failure;

            reg_wr_en <= '0';

            wait until rising_edge(clk);
            wait for 1 ns;
        end procedure;

        procedure generate_event is
        begin
            wait until falling_edge(clk);
            event_in <= '1';

            wait until falling_edge(clk);
            event_in <= '0';
        end procedure;

        procedure wait_for_record is
            variable local_status : std_logic_vector(31 downto 0);
            variable found        : boolean := false;
        begin
            for poll in 0 to 20 loop
                read_register(ADDR_STATUS, local_status);
                if local_status(0) = '1' then
                    found := true;
                    exit;
                end if;
            end loop;

            assert found
                report "FAIL: Timed out waiting for RECORD_VALID"
                severity failure;
        end procedure;

        procedure read_current_record (
            variable timestamp_value : out unsigned(31 downto 0)
        ) is
            variable local_low  : std_logic_vector(31 downto 0);
            variable local_high : std_logic_vector(31 downto 0);
        begin
            read_register(ADDR_DATA_LOW, local_low);
            read_register(ADDR_DATA_HIGH, local_high);

            assert local_low(15 downto 8) = x"01"
                report "FAIL: Incorrect event ID"
                severity failure;

            assert local_low(7 downto 0) = x"00"
                report "FAIL: Incorrect event flags"
                severity failure;

            timestamp_value :=
                unsigned(local_high(15 downto 0) & local_low(31 downto 16));
        end procedure;

    begin

        ------------------------------------------------------------
        -- TEST 1: Reset and capture the first event into host holding
        ------------------------------------------------------------
        report "TEST 1: Applying reset";
        reset_n <= '0';
        event_in <= '0';
        wait for 50 ns;
        reset_n <= '1';
        wait for 40 ns;

        report "TEST 2: Generate first event for host holding register";
        generate_event;
        wait_for_record;
        read_current_record(first_timestamp);

        assert first_timestamp /= 0
            report "FAIL: First event timestamp was zero"
            severity failure;

        ------------------------------------------------------------
        -- TEST 3: Put a second event into the FIFO behind held record
        ------------------------------------------------------------
        report "TEST 3: Queue second event in FIFO";
        generate_event;
        wait for 100 ns;

        ------------------------------------------------------------
        -- TEST 4: Align a third event with the host's FIFO prefetch
        --
        -- Synchronizer timing:
        --   E0: sync_ff1 samples event_in = 1
        --   E1: sync_ff2 becomes 1; event_pulse rises after E1
        --       The host POP is accepted on E1, clearing record_valid.
        --   E2: fifo_rd_en is high and event_pulse is high before the
        --       edge. The FIFO must accept read and write together.
        ------------------------------------------------------------
        report "TEST 4: Align third event with host POP and FIFO prefetch";

        wait until falling_edge(clk);
        event_in <= '1';

        wait until rising_edge(clk); -- E0: first synchronizer stage samples event
        wait for 1 ns;

        wait until falling_edge(clk);
        event_in <= '0';

        -- Present POP before E1. At E1, POP clears the current host record.
        -- The synchronized event_pulse also rises immediately after E1.
        reg_addr    <= ADDR_CONTROL;
        reg_wr_data <= x"00000001";
        reg_wr_en   <= '1';

        wait until rising_edge(clk); -- E1: POP accepted; event_pulse rises after edge
        wait for 1 ns;

        assert reg_ready = '1'
            report "FAIL: POP for first record was not acknowledged"
            severity failure;

        reg_wr_en <= '0';

        -- E2 is the intended simultaneous FIFO operation:
        -- fifo_rd_en is asserted by host prefetch and fifo_wr_en is
        -- asserted by event_capture for the third event.
        wait until rising_edge(clk); -- E2: FIFO read and write should coincide
        wait for 1 ns;

        assert lost_event = '0'
            report "FAIL: Third event was unexpectedly lost"
            severity failure;

        report "PASS: Concurrent-operation cycle completed without event loss";

        ------------------------------------------------------------
        -- TEST 5: Verify the second event was fetched first
        ------------------------------------------------------------
        report "TEST 5: Verify FIFO read returned the older queued event";
        wait_for_record;
        read_current_record(second_timestamp);

        assert second_timestamp > first_timestamp
            report "FAIL: Second event timestamp/order is incorrect"
            severity failure;

        report "PASS: Older queued event delivered first";

        ------------------------------------------------------------
        -- TEST 6: POP second record; third event must still be queued
        ------------------------------------------------------------
        report "TEST 6: Release second record";
        pop_record;

        report "TEST 7: Verify concurrently written third event is retained";
        wait_for_record;
        read_current_record(third_timestamp);

        assert third_timestamp > second_timestamp
            report "FAIL: Concurrently written event missing or out of order"
            severity failure;

        report "PASS: Concurrently written event delivered after older record";

        ------------------------------------------------------------
        -- TEST 8: Drain and confirm empty
        ------------------------------------------------------------
        report "TEST 8: Release third record and confirm FIFO is empty";
        pop_record;
        wait for 40 ns;
        read_register(ADDR_STATUS, status);

        assert status(0) = '0'
            report "FAIL: Unexpected extra record after concurrent read/write"
            severity failure;

        assert lost_event = '0'
            report "FAIL: Unexpected lost_event indication"
            severity failure;

        report "==============================================";
        report "ALL SIMULTANEOUS FIFO READ/WRITE TESTS PASSED";
        report "==============================================";

        std.env.stop;
        wait;

    end process;

end architecture sim;
