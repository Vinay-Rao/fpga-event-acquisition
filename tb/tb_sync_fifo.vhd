
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.env.all;

entity tb_sync_fifo is
end entity tb_sync_fifo;

architecture sim of tb_sync_fifo is

    signal clk        : std_logic := '0';
    signal reset_n    : std_logic := '0';

    signal wr_en      : std_logic := '0';
    signal data_in    : std_logic_vector(47 downto 0) := (others => '0');
    signal full       : std_logic;

    signal rd_en      : std_logic := '0';
    signal data_out   : std_logic_vector(47 downto 0);
    signal empty      : std_logic;
    signal data_valid : std_logic;

begin

    clk <= not clk after 10 ns;

    DUT: entity work.sync_fifo
        port map (
            clk        => clk,
            reset_n    => reset_n,
            wr_en      => wr_en,
            data_in    => data_in,
            full       => full,
            rd_en      => rd_en,
            data_out   => data_out,
            empty      => empty,
            data_valid => data_valid
        );

    stimulus: process
	variable i : integer;
    	variable expected_data : std_logic_vector(47 downto 0);
    begin

        -- TEST 1: Reset
        reset_n <= '0';
        wait until rising_edge(clk);
        wait for 1 ns;

        assert empty = '1' and full = '0'
            report "TEST 1 FAILED: Incorrect reset flags"
            severity failure;

        report "TEST 1 PASSED: FIFO starts empty";

        reset_n <= '1';
        wait until rising_edge(clk);
        wait for 1 ns;

        -- TEST 2: Write one record
        data_in <= x"000000070100";
        wr_en <= '1';

        wait until rising_edge(clk);
        wait for 1 ns;

        wr_en <= '0';

        assert empty = '0' and full = '0'
            report "TEST 2 FAILED: FIFO did not accept write"
            severity failure;

        report "TEST 2 PASSED: Record written";

        -- Read the record
        rd_en <= '1';
        wait until rising_edge(clk);
        wait for 1 ns;

        rd_en <= '0';

        assert data_valid = '1'
            report "TEST 2 FAILED: data_valid not asserted"
            severity failure;

        assert data_out = x"000000070100"
            report "TEST 2 FAILED: Incorrect data read"
            severity failure;

        assert empty = '1'
            report "TEST 2 FAILED: FIFO should be empty"
            severity failure;

        report "TEST 2 PASSED: Read data matches written data";

        -- TEST 3: Write three records
        data_in <= x"000000010100";
        wr_en <= '1';
        wait until rising_edge(clk);

        data_in <= x"000000020100";
        wait until rising_edge(clk);

        data_in <= x"000000030100";
        wait until rising_edge(clk);
        wait for 1 ns;

        wr_en <= '0';

        assert empty = '0'
            report "TEST 3 FAILED: FIFO unexpectedly empty"
            severity failure;

        report "TEST 3 PASSED: Three records written";

        -- Read and verify FIFO ordering
        rd_en <= '1';

        wait until rising_edge(clk);
        wait for 1 ns;

        assert data_valid = '1' and data_out = x"000000010100"
            report "TEST 3 FAILED: First record incorrect"
            severity failure;

        wait until rising_edge(clk);
        wait for 1 ns;

        assert data_valid = '1' and data_out = x"000000020100"
            report "TEST 3 FAILED: Second record incorrect"
            severity failure;

        wait until rising_edge(clk);
        wait for 1 ns;

        assert data_valid = '1' and data_out = x"000000030100"
            report "TEST 3 FAILED: Third record incorrect"
            severity failure;

        rd_en <= '0';

        assert empty = '1'
            report "TEST 3 FAILED: FIFO should be empty"
            severity failure;

        report "TEST 3 PASSED: FIFO ordering verified";

	
        -- TEST 4: Fill FIFO to capacity
        wr_en <= '1';

        for write_idx in 0 to 15 loop
            data_in <= std_logic_vector(to_unsigned(write_idx, 32))
                       & x"01" & x"00";
            wait until rising_edge(clk);
        end loop;

        wait for 1 ns;
        wr_en <= '0';

        assert full = '1' and empty = '0'
            report "TEST 4 FAILED: FIFO did not become full"
            severity failure;

        report "TEST 4 PASSED: FIFO reached full capacity";

        -- TEST 5: Attempt write while full
        data_in <= x"FFFFFFFF0100";
        wr_en <= '1';

        wait until rising_edge(clk);
        wait for 1 ns;

        wr_en <= '0';

        assert full = '1'
            report "TEST 5 FAILED: Overflow changed FIFO status"
            severity failure;

        report "TEST 5 PASSED: Extra write rejected while full";

        -- TEST 6: Drain FIFO and verify all 16 records
        rd_en <= '1';

        for read_idx in 0 to 15 loop
            wait until rising_edge(clk);
            wait for 1 ns;

            expected_data :=
                std_logic_vector(to_unsigned(read_idx, 32))
                & x"01" & x"00";

            assert data_valid = '1' and data_out = expected_data
                report "TEST 6 FAILED: Incorrect data during drain"
                severity failure;
        end loop;

        rd_en <= '0';

        assert empty = '1' and full = '0'
            report "TEST 6 FAILED: FIFO did not become empty"
            severity failure;

        report "TEST 6 PASSED: All 16 records read in order";

        -- TEST 7: Attempt read while empty
        rd_en <= '1';

        wait until rising_edge(clk);
        wait for 1 ns;

        rd_en <= '0';

        assert data_valid = '0' and empty = '1'
            report "TEST 7 FAILED: Empty read was accepted"
            severity failure;

        report "TEST 7 PASSED: Empty read rejected";

        -- TEST 8: Simultaneous read and write
        -- First, write two records.
        data_in <= x"0000000A0100";
        wr_en <= '1';

        wait until rising_edge(clk);

        data_in <= x"0000000B0100";
        wait until rising_edge(clk);
        wait for 1 ns;

        -- Now read one record and write another on the same edge.
        data_in <= x"0000000C0100";
        wr_en <= '1';
        rd_en <= '1';

        wait until rising_edge(clk);
        wait for 1 ns;

        assert data_valid = '1' and data_out = x"0000000A0100"
            report "TEST 8 FAILED: Simultaneous read returned wrong data"
            severity failure;

        assert empty = '0'
            report "TEST 8 FAILED: FIFO occupancy unexpectedly changed"
            severity failure;

        report "TEST 8 PASSED: Simultaneous read/write accepted";

        -- Read the two remaining records.
        wr_en <= '0';

        wait until rising_edge(clk);
        wait for 1 ns;

        assert data_valid = '1' and data_out = x"0000000B0100"
            report "TEST 8 FAILED: Second record incorrect"
            severity failure;

        wait until rising_edge(clk);
        wait for 1 ns;

        assert data_valid = '1' and data_out = x"0000000C0100"
            report "TEST 8 FAILED: Third record incorrect"
            severity failure;

        rd_en <= '0';

        assert empty = '1'
            report "TEST 8 FAILED: FIFO should be empty"
            severity failure;

        report "TEST 8 PASSED: FIFO ordering preserved after simultaneous operations";

        report "ALL FIFO TESTS PASSED";

        stop;
        wait;

    end process;

end architecture sim;

