
library ieee;
use ieee.std_logic_1164.all;

entity host_register_interface is
    port (
        -- Clock and reset
        clk            : in  std_logic;
        reset_n        : in  std_logic;

        -- Host register interface
        reg_addr       : in  std_logic_vector(3 downto 0);
        reg_rd_en      : in  std_logic;
        reg_wr_en      : in  std_logic;
        reg_wr_data    : in  std_logic_vector(31 downto 0);
        reg_rd_data    : out std_logic_vector(31 downto 0);
        reg_ready      : out std_logic;

        -- FIFO read interface
        fifo_empty     : in  std_logic;
        fifo_rd_en     : out std_logic;
        fifo_data_out  : in  std_logic_vector(47 downto 0);
        fifo_data_valid: in  std_logic
    );
end entity host_register_interface;

architecture rtl of host_register_interface is

    -- Host register addresses
    constant ADDR_STATUS     : std_logic_vector(3 downto 0) := x"0";
    constant ADDR_DATA_LOW   : std_logic_vector(3 downto 0) := x"4";
    constant ADDR_DATA_HIGH  : std_logic_vector(3 downto 0) := x"8";
    constant ADDR_CONTROL    : std_logic_vector(3 downto 0) := x"C";

    -- Holding register for the 48-bit event record
    signal holding_reg : std_logic_vector(47 downto 0);

    -- Indicates whether holding_reg contains a valid record
    signal record_valid : std_logic;

    -- Indicates that a FIFO read has been requested
    -- and we are waiting for its response
    signal fetch_pending : std_logic;

begin

    ------------------------------------------------
    -- FIFO read request generation
    ------------------------------------------------
    fifo_rd_en <= '1' when
        (record_valid = '0' and
         fetch_pending = '0' and
         fifo_empty = '0')
        else '0';


    ------------------------------------------------
    -- FIFO prefetch and holding register control
    ------------------------------------------------
    process(clk)
    begin
        if rising_edge(clk) then

            if reset_n = '0' then
                holding_reg  <= (others => '0');
                record_valid <= '0';
                fetch_pending <= '0';

            else

                -- Wait for the FIFO read response
                if fetch_pending = '1' then

                    if fifo_data_valid = '1' then
                        holding_reg  <= fifo_data_out;
                        record_valid <= '1';
                        fetch_pending <= '0';
                    end if;

                -- Request the next FIFO record
                elsif record_valid = '0' and fifo_empty = '0' then
                    fetch_pending <= '1';

                end if;

                -- Host POP command
                if reg_rd_en = '0' and
		   reg_wr_en = '1' and
                   reg_addr = ADDR_CONTROL and
                   reg_wr_data(0) = '1' and
                   record_valid = '1' then

                    record_valid <= '0';

                end if;

            end if;
        end if;
    end process;


    ------------------------------------------------
    -- Host read-data multiplexer
    ------------------------------------------------
    process(all)
    begin

        reg_rd_data <= (others => '0');

        if record_valid = '1' then

            case reg_addr is

                when ADDR_STATUS =>
                    reg_rd_data(0) <= record_valid;

                when ADDR_DATA_LOW =>
                    reg_rd_data <= holding_reg(31 downto 0);

                when ADDR_DATA_HIGH =>
                    reg_rd_data(15 downto 0) <= holding_reg(47 downto 32);

                when others =>
                    reg_rd_data <= (others => '0');

            end case;

        else

            -- STATUS still reports RECORD_VALID = 0
            reg_rd_data <= (others => '0');

        end if;

    end process;


    -- Simple host transaction acknowledgement.
    -- The host must assert only one enable and deassert it
    -- after the transaction is accepted at a rising clock edge.
    -- Constraint: The host must not assert read and write enables simultaneously.
    
    reg_ready <= '1' when
    ((reg_rd_en = '1' and reg_wr_en = '0') or
     (reg_rd_en = '0' and reg_wr_en = '1'))
    else '0';

end architecture rtl;
