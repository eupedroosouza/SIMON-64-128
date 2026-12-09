library ieee;
use ieee.std_logic_1164.all;

architecture PartUnrolled of Simon is
  signal final_round, sel_input, en_out : std_logic;
begin

  oprt : entity work.PartUnrolledOprt
    generic map(
      DATA_WIDTH => DATA_WIDTH
    )
    port map
    (
      x           => x,
      y           => y,
      sel_input   => sel_input,
      en_out      => en_out,
      clk         => clk,
      reset       => reset,
      k3          => k3,
      k2          => k2,
      k1          => k1,
      k0          => k0,
      final_round => final_round,
      chiper_x    => chiper_x,
      chiper_y    => chiper_y
    );

  ctrl : entity work.PartUnrolledCtrl
    port map
    (
      final_round => final_round,
      clk         => clk,
      reset       => reset,
      sel_input   => sel_input,
      en_out      => en_out
    );
end architecture;