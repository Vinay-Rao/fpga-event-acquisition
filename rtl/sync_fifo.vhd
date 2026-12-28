
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity sync_fifo is
    port (
        clk       : in  std_logic;
        reset_n   : in  std_logic;

        wr_en     : in  std_logic;
        data_in   : in  std_logic_vector(47 downto 0);
        full      : out std_logic;

        rd_en     : in  std_logic;
        data_out  : out std_logic_vector(47 downto 0);
        empty     : out std_logic;
        data_valid: out std_logic
    );
end entity sync_fifo;

architecture rtl of sync_fifo is

    constant FIFO_DEPTH : integer := 16;

    type fifo_memory is array (0 to FIFO_DEPTH - 1)
        of std_logic_vector(47 downto 0);

    signal mem : fifo_memory;

    signal wr_ptr : unsigned(3 downto 0) := (others => '0');
    signal rd_ptr : unsigned(3 downto 0) := (others => '0');

    signal count : unsigned(4 downto 0) := (others => '0');

    signal data_out_reg : std_logic_vector(47 downto 0)
        := (others => '0');

    signal data_valid_reg : std_logic := '0';

begin

    full       <= '1' when count = FIFO_DEPTH else '0';
    empty      <= '1' when count = 0 else '0';

    data_out   <= data_out_reg;
    data_valid <= data_valid_reg;

    process(clk)
        variable write_accepted : boolean;
        variable read_accepted  : boolean;
    begin
        if rising_edge(clk) then

            if reset_n = '0' then
                wr_ptr         <= (others => '0');
                rd_ptr         <= (others => '0');
                count          <= (others => '0');
                data_out_reg   <= (others => '0');
                data_valid_reg <= '0';

            else
                write_accepted := false;
                read_accepted  := false;

                data_valid_reg <= '0';

                -- Accept a write only when FIFO is not full.
                if wr_en = '1' and count < FIFO_DEPTH then
                    mem(to_integer(wr_ptr)) <= data_in;
                    wr_ptr <= wr_ptr + 1;
                    write_accepted := true;
                end if;

                -- Accept a read only when FIFO is not empty.
                if rd_en = '1' and count > 0 then
                    data_out_reg <= mem(to_integer(rd_ptr));
                    rd_ptr <= rd_ptr + 1;
                    data_valid_reg <= '1';
                    read_accepted := true;
                end if;

                -- Update occupancy according to accepted operations.
                if write_accepted and not read_accepted then
                    count <= count + 1;

                elsif read_accepted and not write_accepted then
                    count <= count - 1;
                end if;

            end if;
        end if;
    end process;

end architecture rtl;

