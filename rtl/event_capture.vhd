
library ieee;
use ieee.std_logic_1164.all;

entity event_capture is
    port (
        event_pulse : in  std_logic;
        timestamp   : in  std_logic_vector(31 downto 0);

        fifo_full   : in  std_logic;
        fifo_wr_en  : out std_logic;
        fifo_data   : out std_logic_vector(47 downto 0);

        lost_event  : out std_logic
    );
end entity event_capture;

architecture rtl of event_capture is

    constant EVENT_ID : std_logic_vector(7 downto 0)
                        := x"01";

    constant EVENT_FLAGS : std_logic_vector(7 downto 0)
                           := x"00";

begin

    -- Construct the 48-bit event record
    fifo_data <= timestamp & EVENT_ID & EVENT_FLAGS;

    -- Request FIFO write when an event arrives
    -- and the FIFO has available space
    fifo_wr_en <= event_pulse and not fifo_full;

    -- Indicate an event was dropped because FIFO is full
    lost_event <= event_pulse and fifo_full;

end architecture rtl;

