library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity FullUnrolledTestbench is
  generic (
    DATA_WIDTH : natural := 32
  );
end entity;

architecture rtl of FullUnrolledTestbench is
  signal x, y, k3, k2, k1, k0, chiper_x, chiper_y : std_logic_vector((DATA_WIDTH - 1) downto 0);
  signal clk                                      : std_logic;
  signal reset                                    : std_logic;

begin

  dut : entity work.Simon(FullUnrolled)
    generic map(
      DATA_WIDTH => DATA_WIDTH
    )
    port map
    (
      x        => x,
      y        => y,
      k3       => k3,
      k2       => k2,
      k1       => k1,
      k0       => k0,
      clk      => clk,
      reset    => reset,
      chiper_x => chiper_x,
      chiper_y => chiper_y
    );

  process
  begin
    clk <= '0';
    wait for 10 ns;
    clk <= '1';
    wait for 10 ns;
  end process;

  process
  begin
    -- values from Simon/Spech Initial Paper, B. Simon Test Vectors
    x  <= x"656b696c";
    y  <= x"20646e75";
    k3 <= x"1b1a1918";
    k2 <= x"13121110";
    k1 <= x"0b0a0908";
    k0 <= x"03020100";

    -- reset
    reset <= '1';
    wait until rising_edge(clk);
    reset <= '0';

    -- load
    wait until rising_edge(clk);

    -- save values to output
    wait until rising_edge(clk);

    wait for 5 ns;
    assert (chiper_x = x"44C8FC20" or not chiper_y = x"B9DFA07A")
    report "ERRO: Incorret chiper, expected: x = 44C8FC20 and y = B9DFA07A!"
      severity failure;

    wait;
  end process;
end architecture;