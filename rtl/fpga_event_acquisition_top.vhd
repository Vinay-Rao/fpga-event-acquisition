
library ieee;
use ieee.std_logic_1164.all;

entity fpga_event_acquisition_top is
    port (
        -- Clock and reset
        clk         : in  std_logic;
        reset_n     : in  std_logic;

        -- External event input
        event_in    : in  std_logic;
        lost_event  : out std_logic;

        -- Host register interface
        reg_addr    : in  std_logic_vector(3 downto 0);
        reg_rd_en   : in  std_logic;
        reg_wr_en   : in  std_logic;
        reg_wr_data : in  std_logic_vector(31 downto 0);
        reg_rd_data : out std_logic_vector(31 downto 0);
        reg_ready   : out std_logic
    );
end entity fpga_event_acquisition_top;


architecture structural of fpga_event_acquisition_top is

    -- Internal event signals
    signal event_pulse : std_logic;
    signal timestamp   : std_logic_vector(31 downto 0);

    -- FIFO write interface
    signal fifo_full   : std_logic;
    signal fifo_wr_en  : std_logic;
    signal fifo_data   : std_logic_vector(47 downto 0);

    -- FIFO read interface
    signal fifo_empty      : std_logic;
    signal fifo_rd_en      : std_logic;
    signal fifo_data_out   : std_logic_vector(47 downto 0);
    signal fifo_data_valid : std_logic;

begin

    ------------------------------------------------
    -- 1. Event synchronizer and edge detector
    ------------------------------------------------
    u_event_synchronizer : entity work.event_synchronizer
        port map (
            clk         => clk,
            reset_n     => reset_n,
            event_in    => event_in,
            event_pulse => event_pulse
        );


    ------------------------------------------------
    -- 2. Timestamp counter
    ------------------------------------------------
    u_timestamp_counter : entity work.timestamp_counter
        port map (
            clk       => clk,
            reset_n   => reset_n,
            timestamp => timestamp
        );


    ------------------------------------------------
    -- 3. Event capture and record construction
    ------------------------------------------------
    u_event_capture : entity work.event_capture
        port map (
            event_pulse => event_pulse,
            timestamp   => timestamp,
            fifo_full   => fifo_full,
            fifo_wr_en  => fifo_wr_en,
            fifo_data   => fifo_data,
            lost_event  => lost_event
        );


    ------------------------------------------------
    -- 4. Synchronous FIFO
    ------------------------------------------------
    u_sync_fifo : entity work.sync_fifo
        port map (
            clk        => clk,
            reset_n    => reset_n,

            wr_en      => fifo_wr_en,
            data_in    => fifo_data,
            full       => fifo_full,

            rd_en      => fifo_rd_en,
            data_out   => fifo_data_out,
            empty      => fifo_empty,
            data_valid => fifo_data_valid
        );


    ------------------------------------------------
    -- 5. Host register interface
    ------------------------------------------------
    u_host_register_interface :
        entity work.host_register_interface
        port map (
            clk              => clk,
            reset_n          => reset_n,

            reg_addr         => reg_addr,
            reg_rd_en        => reg_rd_en,
            reg_wr_en        => reg_wr_en,
            reg_wr_data      => reg_wr_data,
            reg_rd_data      => reg_rd_data,
            reg_ready        => reg_ready,

            fifo_empty       => fifo_empty,
            fifo_rd_en       => fifo_rd_en,
            fifo_data_out    => fifo_data_out,
            fifo_data_valid  => fifo_data_valid
        );

end architecture structural;

