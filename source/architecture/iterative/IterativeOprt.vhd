library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity IterativeOprt is
  generic (
    ROUNDS_PER_CLOCK : natural := 1;
    DATA_WIDTH       : natural := 32;
    ROUND_WIDTH      : natural := 6
  );
  port (
    x           : in std_logic_vector((DATA_WIDTH - 1) downto 0);
    y           : in std_logic_vector((DATA_WIDTH - 1) downto 0);
    sel_input   : in std_logic;
    en_out      : in std_logic;
    clk         : in std_logic;
    reset       : in std_logic;
    k3          : in std_logic_vector((DATA_WIDTH - 1) downto 0);
    k2          : in std_logic_vector((DATA_WIDTH - 1) downto 0);
    k1          : in std_logic_vector((DATA_WIDTH - 1) downto 0);
    k0          : in std_logic_vector((DATA_WIDTH - 1) downto 0);
    final_round : out std_logic;
    chiper_x    : out std_logic_vector((DATA_WIDTH - 1) downto 0);
    chiper_y    : out std_logic_vector((DATA_WIDTH - 1) downto 0)
  );
end entity;

architecture rtl of IterativeOprt is
  signal current_round                                                  : std_logic_vector((ROUND_WIDTH - 1) downto 0);
  signal k3_reg, k2_reg, k1_reg, k0_reg                         : std_logic_vector((DATA_WIDTH - 1) downto 0);
  signal round_key_3, round_key_2, round_key_1, round_key_0     : std_logic_vector((DATA_WIDTH - 1) downto 0);
  signal x_reg, y_reg, new_x, new_y, chiper_x_reg, chiper_y_reg : std_logic_vector((DATA_WIDTH - 1) downto 0);
  signal aux_final_round                                        : std_logic;
begin

  -- def input register (x_reg, y_reg)
  process (clk)
  begin
    if (rising_edge(clk)) then
      if (reset = '1') then
        x_reg <= (others => '0');
        y_reg <= (others => '0');
      else
        if (sel_input = '0') then
          x_reg <= new_x;
          y_reg <= new_y;
        else
          x_reg <= x;
          y_reg <= y;
        end if;
      end if;
    end if;
  end process;

  -- def k3, k2, k1, k0
  process (clk)
  begin
    if (rising_edge(clk)) then
      if (reset = '1') then
        k3_reg <= (others => '0');
        k2_reg <= (others => '0');
        k1_reg <= (others => '0');
        k0_reg <= (others => '0');
      else
        if (sel_input = '0') then
          k3_reg <= round_key_3;
          k2_reg <= round_key_2;
          k1_reg <= round_key_1;
          k0_reg <= round_key_0;
        else
          k3_reg <= k3;
          k2_reg <= k2;
          k1_reg <= k1;
          k0_reg <= k0;
        end if;
      end if;
    end if;
  end process;

  rounder : entity work.Rounder
    generic map(
      ROUND_WIDTH => ROUND_WIDTH
    )
    port map
    (
      sel_source  => sel_input,
      clk         => clk,
      reset       => reset,
      round       => current_round,
      final_round => aux_final_round
    );

  round : entity work.Round
    generic map(
      DATA_WIDTH  => DATA_WIDTH,
      ROUND_WIDTH => ROUND_WIDTH
    )
    port map
    (
      round       => current_round,
      x           => x_reg,
      y           => y_reg,
      k3          => k3_reg,
      k2          => k2_reg,
      k1          => k1_reg,
      k0          => k0_reg,
      round_key_3 => round_key_3,
      round_key_2 => round_key_2,
      round_key_1 => round_key_1,
      round_key_0 => round_key_0,
      chiper_x    => new_x,
      chiper_y    => new_y
    );

  final_round <= aux_final_round;
  process (clk)
  begin
    if (rising_edge(clk)) then
      if (reset = '1') then
        chiper_x_reg <= (others => '0');
        chiper_y_reg <= (others => '0');
      elsif (en_out = '1') then
        chiper_x_reg <= new_x;
        chiper_y_reg <= new_y;
      end if;
    end if;
  end process;
  chiper_x <= chiper_x_reg;
  chiper_y <= chiper_y_reg;

end architecture;