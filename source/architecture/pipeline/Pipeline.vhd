library ieee;
use ieee.std_logic_1164.all;

architecture Pipeline of Simon is
  signal en_pipe   : std_logic;
  signal valid_out : std_logic;
begin

  oprt : entity work.PipelineOprt
    generic map (
      DATA_WIDTH => DATA_WIDTH
    )
    port map (
      x        => x,
      y        => y,
      en       => en_pipe,
      clk      => clk,
      reset    => reset,
      k3       => k3,
      k2       => k2,
      k1       => k1,
      k0       => k0,
      chiper_x => chiper_x,
      chiper_y => chiper_y
    );

  ctrl : entity work.PipelineCtrl
    port map (
      clk       => clk,
      reset     => reset,
      en_pipe   => en_pipe,
      valid_out => valid_out
    );

end architecture Pipeline;