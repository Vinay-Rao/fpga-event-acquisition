
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.env.all;

entity tb_host_register_interface is
end entity tb_host_register_interface;

architecture sim of tb_host_register_interface is

    signal clk             : std_logic := '0';
    signal reset_n         : std_logic := '0';

    -- Host interface signals
    signal reg_addr        : std_logic_vector(3 downto 0) := (others => '0');
    signal reg_rd_en       : std_logic := '0';
    signal reg_wr_en       : std_logic := '0';
    signal reg_wr_data     : std_logic_vector(31 downto 0) := (others => '0');
    signal reg_rd_data     : std_logic_vector(31 downto 0);
    signal reg_ready       : std_logic;

    -- FIFO interface signals
    signal fifo_empty      : std_logic;
    signal fifo_rd_en      : std_logic;
    signal fifo_data_out   : std_logic_vector(47 downto 0);
    signal fifo_data_valid : std_logic;

    -- FIFO producer signals (testbench acts as event producer)
    signal fifo_wr_en      : std_logic := '0';
    signal fifo_data_in    : std_logic_vector(47 downto 0) := (others => '0');
    signal fifo_full       : std_logic;

begin

    -- 50 MHz clock: 20 ns period
    clk <= not clk after 10 ns;

    -- Device under test
    DUT: entity work.host_register_interface
        port map (
            clk             => clk,
            reset_n         => reset_n,
            reg_addr        => reg_addr,
            reg_rd_en       => reg_rd_en,
            reg_wr_en       => reg_wr_en,
            reg_wr_data     => reg_wr_data,
            reg_rd_data     => reg_rd_data,
            reg_ready       => reg_ready,
            fifo_empty      => fifo_empty,
            fifo_rd_en      => fifo_rd_en,
            fifo_data_out   => fifo_data_out,
            fifo_data_valid => fifo_data_valid
        );

    -- Actual FIFO
    FIFO: entity work.sync_fifo
        port map (
            clk        => clk,
            reset_n    => reset_n,
            wr_en      => fifo_wr_en,
            data_in    => fifo_data_in,
            full       => fifo_full,
            rd_en      => fifo_rd_en,
            data_out   => fifo_data_out,
            empty      => fifo_empty,
            data_valid => fifo_data_valid
        );

    stimulus: process
        variable received_low  : std_logic_vector(31 downto 0);
        variable received_high : std_logic_vector(31 downto 0);
    begin

        -- TEST 1: Reset
        reset_n <= '0';
        wait for 25 ns;
        assert reg_rd_data = x"00000000"
            report "TEST 1 FAILED: Reset output incorrect"
            severity failure;

        report "TEST 1 PASSED: Reset";

        wait until rising_edge(clk);
        reset_n <= '1';

        -- TEST 2: Write one record into FIFO
        wait until falling_edge(clk);
        fifo_data_in <= x"12345678ABCD";
        fifo_wr_en <= '1';

        wait until rising_edge(clk);
        wait until falling_edge(clk);
        fifo_wr_en <= '0';

        report "TEST 2: Event record written into FIFO";

        -- TEST 3: Poll STATUS until a record is available
	reg_addr <= x"0";
	reg_rd_en <= '1';

	loop
            wait until rising_edge(clk);
            wait for 1 ns;

            exit when reg_rd_data(0) = '1';
	end loop;

	wait until falling_edge(clk);
	reg_rd_en <= '0';

	report "TEST 3 PASSED: Automatic prefetch";

        -- TEST 4: Read DATA_LOW
        reg_addr <= x"4";
        reg_rd_en <= '1';

        wait until rising_edge(clk);
        assert reg_ready = '1'
            report "TEST 4 FAILED: Read not acknowledged"
            severity failure;

        received_low := reg_rd_data;

        wait until falling_edge(clk);
        reg_rd_en <= '0';

        assert received_low = x"5678ABCD"
            report "TEST 4 FAILED: DATA_LOW incorrect"
            severity failure;

        report "TEST 4 PASSED: DATA_LOW";

        -- TEST 5: Read DATA_HIGH
        reg_addr <= x"8";
        reg_rd_en <= '1';

        wait until rising_edge(clk);
        received_high := reg_rd_data;

        wait until falling_edge(clk);
        reg_rd_en <= '0';

        assert received_high = x"00001234"
            report "TEST 5 FAILED: DATA_HIGH incorrect"
            severity failure;

        report "TEST 5 PASSED: DATA_HIGH";

        
	-- TEST 6: Simultaneous read and write must be rejected

        reg_addr <= x"C";
        reg_rd_en <= '1';
        reg_wr_en <= '1';
        reg_wr_data <= x"00000001";

        wait until rising_edge(clk);
        wait for 1 ns;

        -- Select STATUS to check RECORD_VALID
        reg_addr <= x"0";
        wait for 1 ns;

        assert reg_rd_data(0) = '1'
            report "TEST 6 FAILED: Record was incorrectly released"
            severity failure;

        wait until falling_edge(clk);
        reg_rd_en <= '0';
        reg_wr_en <= '0';

        report "TEST 6 PASSED: Simultaneous read/write rejected";

        -- TEST 7: Write second record while first is held
        wait until falling_edge(clk);
        fifo_data_in <= x"AABBCCDDEEFF";
        fifo_wr_en <= '1';

        wait until rising_edge(clk);
        wait until falling_edge(clk);
        fifo_wr_en <= '0';

        report "TEST 7 PASSED: Second record written";

        -- TEST 8: Issue POP to release first record
        reg_addr <= x"C";
        reg_wr_data <= x"00000001";
        reg_wr_en <= '1';

        wait until rising_edge(clk);
        wait until falling_edge(clk);
        reg_wr_en <= '0';

        report "TEST 8 PASSED: POP command issued";

        -- TEST 9: Poll STATUS for the second record
        reg_addr <= x"0";
        reg_rd_en <= '1';

        loop
            wait until rising_edge(clk);
            wait for 1 ns;

            exit when reg_rd_data(0) = '1';
        end loop;

        wait until falling_edge(clk);
        reg_rd_en <= '0';

        report "TEST 9 PASSED: Second record automatically fetched";

        -- TEST 10: Read second record DATA_LOW
        reg_addr <= x"4";
        reg_rd_en <= '1';

        wait until rising_edge(clk);
        received_low := reg_rd_data;

        wait until falling_edge(clk);
        reg_rd_en <= '0';

        assert received_low = x"CCDDEEFF"
            report "TEST 10 FAILED: Second DATA_LOW incorrect"
            severity failure;

        report "TEST 10 PASSED: Second DATA_LOW";

        -- TEST 11: Read second record DATA_HIGH
        reg_addr <= x"8";
        reg_rd_en <= '1';

        wait until rising_edge(clk);
        received_high := reg_rd_data;

        wait until falling_edge(clk);
        reg_rd_en <= '0';

        assert received_high = x"0000AABB"
            report "TEST 11 FAILED: Second DATA_HIGH incorrect"
            severity failure;

        report "TEST 11 PASSED: Second DATA_HIGH";

        -- TEST 12: Release second record
        reg_addr <= x"C";
        reg_wr_data <= x"00000001";
        reg_wr_en <= '1';

        wait until rising_edge(clk);
        wait until falling_edge(clk);
        reg_wr_en <= '0';

        report "TEST 12 PASSED: Second POP";

        -- TEST 13: Verify empty FIFO after second POP

        reg_addr <= x"0";
        reg_rd_en <= '1';

        wait until rising_edge(clk);
        wait for 1 ns;

        assert reg_rd_data(0) = '0'
            report "TEST 13 FAILED: RECORD_VALID should be LOW"
            severity failure;

        assert fifo_rd_en = '0'
            report "TEST 13 FAILED: Unexpected FIFO read request"
            severity failure;

        wait until falling_edge(clk);
        reg_rd_en <= '0';

        report "TEST 13 PASSED: Empty FIFO handled correctly";
        
        
	
        -- TEST 14: FIFO remains empty for several clock cycles

        wait until rising_edge(clk);
        wait until rising_edge(clk);
        wait until rising_edge(clk);

        assert fifo_rd_en = '0'
            report "TEST 14 FAILED: FIFO read requested while empty"
            severity failure;

        assert reg_rd_data(0) = '0'
            report "TEST 14 FAILED: RECORD_VALID unexpectedly HIGH"
            severity failure;

        report "TEST 14 PASSED: Interface remains idle";

	        -- TEST 15: POP when no record is valid

        reg_addr <= x"C";
        reg_wr_data <= x"00000001";
        reg_wr_en <= '1';

        wait until rising_edge(clk);
        wait for 1 ns;

        assert reg_ready = '1'
            report "TEST 15 FAILED: POP write not acknowledged"
            severity failure;

        assert fifo_rd_en = '0'
            report "TEST 15 FAILED: Unexpected FIFO read request"
            severity failure;

        -- Check that RECORD_VALID remains LOW
        reg_addr <= x"0";
        reg_wr_en <= '0';
        reg_rd_en <= '1';

        wait for 1 ns;

        assert reg_rd_data(0) = '0'
            report "TEST 15 FAILED: Invalid POP changed RECORD_VALID"
            severity failure;

        wait until falling_edge(clk);
        reg_rd_en <= '0';

        report "TEST 15 PASSED: POP ignored when no record is valid";


        -- TEST 16: New event arrives after idle period

        wait until falling_edge(clk);
        fifo_data_in <= x"CAFEBABE1234";
        fifo_wr_en <= '1';

        wait until rising_edge(clk);
        wait until falling_edge(clk);
        fifo_wr_en <= '0';

        report "TEST 16: New event written after idle";

        -- Poll STATUS for the new event

        reg_addr <= x"0";
        reg_rd_en <= '1';

        loop
            wait until rising_edge(clk);
            wait for 1 ns;

            exit when reg_rd_data(0) = '1';
        end loop;

        wait until falling_edge(clk);
        reg_rd_en <= '0';

        report "TEST 16 PASSED: New event automatically fetched";

        -- TEST 17: Read and verify the new event

        reg_addr <= x"4";
        reg_rd_en <= '1';

        wait until rising_edge(clk);
        received_low := reg_rd_data;

        wait until falling_edge(clk);
        reg_rd_en <= '0';

        assert received_low = x"BABE1234"
            report "TEST 17 FAILED: DATA_LOW incorrect"
            severity failure;

        report "TEST 17 PASSED: DATA_LOW";

        reg_addr <= x"8";
        reg_rd_en <= '1';

        wait until rising_edge(clk);
        received_high := reg_rd_data;

        wait until falling_edge(clk);
        reg_rd_en <= '0';

        assert received_high = x"0000CAFE"
            report "TEST 17 FAILED: DATA_HIGH incorrect"
            severity failure;

        report "TEST 17 PASSED: DATA_HIGH";

        -- TEST 18: Reset while a record is held

        -- Confirm that the current record is still valid
        reg_addr <= x"0";
        reg_rd_en <= '1';

        wait until rising_edge(clk);
        wait for 1 ns;

        assert reg_rd_data(0) = '1'
            report "TEST 18 FAILED: Record was not valid before reset"
            severity failure;

        -- Assert synchronous active-low reset
        reset_n <= '0';

        wait until rising_edge(clk);
        wait for 1 ns;

        -- Check that RECORD_VALID is cleared
        assert reg_rd_data(0) = '0'
            report "TEST 18 FAILED: RECORD_VALID not cleared by reset"
            severity failure;

        -- Check that FIFO is reset and no read is requested
        assert fifo_empty = '1'
            report "TEST 18 FAILED: FIFO not empty after reset"
            severity failure;

        assert fifo_rd_en = '0'
            report "TEST 18 FAILED: FIFO read active during reset"
            severity failure;

        -- Check DATA_LOW after reset
        reg_addr <= x"4";
        wait for 1 ns;

        assert reg_rd_data = x"00000000"
            report "TEST 18 FAILED: DATA_LOW not zero after reset"
            severity failure;

        -- Check DATA_HIGH after reset
        reg_addr <= x"8";
        wait for 1 ns;

        assert reg_rd_data = x"00000000"
            report "TEST 18 FAILED: DATA_HIGH not zero after reset"
            severity failure;

        report "TEST 18 PASSED: Reset while record was held";

     -- Release reset before continuing
        reset_n <= '1';
        reg_rd_en <= '0';

        -- Prepare a valid record for invalid-address tests

        wait until falling_edge(clk);
        fifo_data_in <= x"112233445566";
        fifo_wr_en <= '1';

        wait until rising_edge(clk);
        wait until falling_edge(clk);
        fifo_wr_en <= '0';

        -- Wait for automatic prefetch
        reg_addr <= x"0";
        reg_rd_en <= '1';

        loop
            wait until rising_edge(clk);
            wait for 1 ns;
            exit when reg_rd_data(0) = '1';
        end loop;

        wait until falling_edge(clk);
        reg_rd_en <= '0';

        -- TEST 19: Invalid address read while record is valid

        reg_addr <= x"1";
        reg_rd_en <= '1';

        wait until rising_edge(clk);
        wait for 1 ns;

        assert reg_rd_data = x"00000000"
            report "TEST 19 FAILED: Invalid address read returned non-zero data"
            severity failure;

        reg_rd_en <= '0';

        report "TEST 19 PASSED: Invalid address read returns zero";

        -- TEST 20: Invalid address write must preserve valid record

        reg_addr <= x"1";
        reg_wr_data <= x"FFFFFFFF";
        reg_wr_en <= '1';

        wait until rising_edge(clk);
        wait for 1 ns;

        assert reg_ready = '1'
            report "TEST 20 FAILED: Invalid write not acknowledged"
            severity failure;

        reg_addr <= x"0";
        reg_wr_en <= '0';
        reg_rd_en <= '1';

        wait for 1 ns;

        assert reg_rd_data(0) = '1'
            report "TEST 20 FAILED: Invalid write disturbed RECORD_VALID"
            severity failure;

        reg_addr <= x"4";
        wait for 1 ns;

        assert reg_rd_data = x"33445566"
            report "TEST 20 FAILED: Invalid write corrupted holding register"
            severity failure;

        wait until falling_edge(clk);
        reg_rd_en <= '0';

        report "TEST 20 PASSED: Invalid address write ignored";




        report "INITIAL HOST INTERFACE TESTS PASSED";

        stop;
        wait;

    end process;

end architecture sim;
