library ieee;
use ieee.std_logic_1164.all;

architecture FullUnrolled of Simon is
  signal en_out : std_logic;
begin

  oprt : entity work.FullUnrolledOprt
    generic map(
      DATA_WIDTH => DATA_WIDTH
    )
    port map
    (
      x           => x,
      y           => y,
      en_out      => en_out,
      clk         => clk,
      reset       => reset,
      k3          => k3,
      k2          => k2,
      k1          => k1,
      k0          => k0,
      chiper_x    => chiper_x,
      chiper_y    => chiper_y
    );

  ctrl : entity work.FullUnrolledCtrl
    port map
    (
      clk         => clk,
      reset       => reset,
      en_out      => en_out
    );
end architecture;