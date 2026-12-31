
library ieee;

use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.env.all;

entity tb_fpga_event_acquisition_two_events is
end entity;

architecture sim of tb_fpga_event_acquisition_two_events is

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

        variable status       : std_logic_vector(31 downto 0);
        variable data_low     : std_logic_vector(31 downto 0);
        variable data_high    : std_logic_vector(31 downto 0);
        variable first_timestamp  : unsigned(31 downto 0);
        variable second_timestamp : unsigned(31 downto 0);
        variable record_found : boolean;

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

        procedure generate_event is
        begin
            wait until falling_edge(clk);
            event_in <= '1';

            wait until falling_edge(clk);
            event_in <= '0';
        end procedure;

        procedure wait_for_record is
        begin
            record_found := false;

            for i in 0 to 30 loop
                read_register(ADDR_STATUS, status);

                if status(0) = '1' then
                    record_found := true;
                    exit;
                end if;
            end loop;

            assert record_found
                report "Record did not become available"
                severity failure;
        end procedure;

    begin

        report "TEST 1: Applying reset";

        reset_n  <= '0';
        event_in <= '0';

        wait for 50 ns;
        reset_n <= '1';
        wait for 50 ns;

        report "TEST 2: Generating first event";
        generate_event;

        wait_for_record;

        report "TEST 3: Reading first event";
        read_register(ADDR_DATA_LOW, data_low);
        read_register(ADDR_DATA_HIGH, data_high);

        assert data_low(15 downto 8) = x"01"
            report "First event ID incorrect"
            severity failure;

        first_timestamp :=
            unsigned(data_high(15 downto 0) & data_low(31 downto 16));

        report "TEST 4: Generating second event while first is held";
        generate_event;

        wait for 100 ns;

        assert lost_event = '0'
            report "Unexpected event loss"
            severity failure;

        report "TEST 5: Releasing first record with POP";
        pop_record;

        wait_for_record;

        report "TEST 6: Reading automatically prefetched second event";
        read_register(ADDR_DATA_LOW, data_low);
        read_register(ADDR_DATA_HIGH, data_high);

        assert data_low(15 downto 8) = x"01"
            report "Second event ID incorrect"
            severity failure;

        second_timestamp :=
            unsigned(data_high(15 downto 0) & data_low(31 downto 16));

        assert second_timestamp > first_timestamp
            report "Second timestamp is not greater than first timestamp"
            severity failure;

        assert lost_event = '0'
            report "Unexpected event loss"
            severity failure;

        report "ALL TWO-EVENT SYSTEM TESTS PASSED";

        wait for 40 ns;
        stop;
        wait;

    end process;

end architecture;

