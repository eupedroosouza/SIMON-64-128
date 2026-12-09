library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- partionally unrolled
-- supports anyone rounds_size and rounds_per_clock, provided that rounds_size is a multiple of rounds_per_clock
-- for round_size == 44 (simon defaults), rounds_per_clocks can be [1 (iterative), 2, 4, 11, 22, 44 (unrolled)]
-- the circuit will be generated based on that configurations using arrays as a chain and avoiding duplications
-- that configurations can be configured by generics

entity PartUnrolledOprt is
  generic (
    ROUNDS_SIZE      : natural := 44;
    ROUNDS_PER_CLOCK : natural := 4;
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
end entity PartUnrolledOprt;

architecture rtl of PartUnrolledOprt is
 constant LAST_ROUND : natural := ROUNDS_SIZE - ROUNDS_PER_CLOCK;

  type word_array_t is array (0 to ROUNDS_PER_CLOCK) of std_logic_vector((DATA_WIDTH - 1) downto 0);
  type round_array_t is array (0 to ROUNDS_PER_CLOCK) of std_logic_vector((ROUND_WIDTH - 1) downto 0);

  signal x_chain, y_chain, k3_chain, k2_chain, k1_chain, k0_chain : word_array_t;
  signal round_chain                                              : round_array_t;
  signal round_reg                                                : std_logic_vector((ROUND_WIDTH - 1) downto 0);
  signal k3_reg, k2_reg, k1_reg, k0_reg                           : std_logic_vector((DATA_WIDTH - 1) downto 0);
  signal x_reg, y_reg, new_x, new_y, chiper_x_reg, chiper_y_reg   : std_logic_vector((DATA_WIDTH - 1) downto 0);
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
          k3_reg <= k3_chain(ROUNDS_PER_CLOCK);
          k2_reg <= k2_chain(ROUNDS_PER_CLOCK);
          k1_reg <= k1_chain(ROUNDS_PER_CLOCK);
          k0_reg <= k0_chain(ROUNDS_PER_CLOCK);
        else
          k3_reg <= k3;
          k2_reg <= k2;
          k1_reg <= k1;
          k0_reg <= k0;
        end if;
      end if;
    end if;
  end process;

  process (round_reg)
  begin
    -- final_round is a signal which store if next round is the 43 (= 44 because 0 was included) round
    if (unsigned(round_reg) = LAST_ROUND) then
      final_round <= '1';
    else
      final_round <= '0';
    end if;

  end process;

  -- def count register
  process (clk)
  begin
    if (rising_edge(clk)) then
      if (reset = '1') then
        round_reg <= (others => '0');
      else
        if (sel_input = '0') then
          round_reg <= round_chain(ROUNDS_PER_CLOCK);
        elsif (sel_input = '1') then
          round_reg <= (others => '0');
        end if;
      end if;
    end if;
  end process;

  x_chain(0)     <= x_reg;
  y_chain(0)     <= y_reg;
  k3_chain(0)    <= k3_reg;
  k2_chain(0)    <= k2_reg;
  k1_chain(0)    <= k1_reg;
  k0_chain(0)    <= k0_reg;
  round_chain(0) <= round_reg;

  part_unrolled_gen : for i in 0 to (ROUNDS_PER_CLOCK - 1) generate
    round : entity work.Round
      generic map(
        DATA_WIDTH  => DATA_WIDTH,
        ROUND_WIDTH => ROUND_WIDTH
      )
      port map
      (
        round       => round_chain(i),
        x           => x_chain(i),
        y           => y_chain(i),
        k3          => k3_chain(i),
        k2          => k2_chain(i),
        k1          => k1_chain(i),
        k0          => k0_chain(i),
        round_key_3 => k3_chain(i + 1),
        round_key_2 => k2_chain(i + 1),
        round_key_1 => k1_chain(i + 1),
        round_key_0 => k0_chain(i + 1),
        chiper_x    => x_chain(i + 1),
        chiper_y    => y_chain(i + 1)
      );
    round_chain(i + 1) <= std_logic_vector(unsigned(round_chain(i)) + 1);
  end generate;

  new_x <= x_chain(ROUNDS_PER_CLOCK);
  new_y <= y_chain(ROUNDS_PER_CLOCK);

  process (clk)
  begin
    if (rising_edge(clk)) then
      if (reset = '1') then
        chiper_x_reg <= (others => '0');
        chiper_y_reg <= (others => '0');
      elsif (en_out = '1') then
        chiper_x_reg <= x_reg;
        chiper_y_reg <= y_reg;
      end if;
    end if;
  end process;
  chiper_x <= chiper_x_reg;
  chiper_y <= chiper_y_reg;

end architecture;