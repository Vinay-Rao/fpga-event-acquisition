library ieee;
use ieee.std_logic_1164.all;
use std.env.all;

entity tb_and_gate is
end entity tb_and_gate;

architecture simulation of tb_and_gate is

    signal A : std_logic := '0';
    signal B : std_logic := '0';
    signal Y : std_logic;

begin

    DUT: entity work.and_gate
        port map (
            A => A,
            B => B,
            Y => Y
        );

    stimulus: process
    begin
        A <= '0'; B <= '0';
        wait for 10 ns;
        assert Y = '0' report "Test 00 failed" severity error;

        A <= '0'; B <= '1';
        wait for 10 ns;
        assert Y = '0' report "Test 01 failed" severity error;

        A <= '1'; B <= '0';
        wait for 10 ns;
        assert Y = '0' report "Test 10 failed" severity error;

        A <= '1'; B <= '1';
        wait for 10 ns;
        assert Y = '1' report "Test 11 failed" severity error;

        report "All AND gate tests passed!";
        stop;
        wait;
    end process;

end architecture simulation;
