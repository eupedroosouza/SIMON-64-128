library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- full unrolled

entity FullUnrolledOprt is
  generic (
    ROUNDS_SIZE : natural := 44;
    DATA_WIDTH  : natural := 32;
    ROUND_WIDTH : natural := 6
  );
  port (
    x           : in std_logic_vector((DATA_WIDTH - 1) downto 0);
    y           : in std_logic_vector((DATA_WIDTH - 1) downto 0);
    en_out      : in std_logic;
    clk         : in std_logic;
    reset       : in std_logic;
    k3          : in std_logic_vector((DATA_WIDTH - 1) downto 0);
    k2          : in std_logic_vector((DATA_WIDTH - 1) downto 0);
    k1          : in std_logic_vector((DATA_WIDTH - 1) downto 0);
    k0          : in std_logic_vector((DATA_WIDTH - 1) downto 0);
    chiper_x    : out std_logic_vector((DATA_WIDTH - 1) downto 0);
    chiper_y    : out std_logic_vector((DATA_WIDTH - 1) downto 0)

  );
end entity;

architecture rtl of FullUnrolledOprt is

  type word_array_t is array (0 to ROUNDS_SIZE) of std_logic_vector((DATA_WIDTH - 1) downto 0);

  signal x_chain, y_chain, k3_chain, k2_chain, k1_chain, k0_chain : word_array_t;
  signal k3_reg, k2_reg, k1_reg, k0_reg                           : std_logic_vector((DATA_WIDTH - 1) downto 0);
  signal x_reg, y_reg, chiper_x_reg, chiper_y_reg   : std_logic_vector((DATA_WIDTH - 1) downto 0);
begin

  -- def input register (x_reg, y_reg)
  process (clk)
  begin
    if (rising_edge(clk)) then
      if (reset = '1') then
        x_reg <= (others => '0');
        y_reg <= (others => '0');
      else
        x_reg <= x;
        y_reg <= y;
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
        k3_reg <= k3;
        k2_reg <= k2;
        k1_reg <= k1;
        k0_reg <= k0;
      end if;
    end if;
  end process;

  x_chain(0)  <= x_reg;
  y_chain(0)  <= y_reg;
  k3_chain(0) <= k3_reg;
  k2_chain(0) <= k2_reg;
  k1_chain(0) <= k1_reg;
  k0_chain(0) <= k0_reg;

  full_unrolled_gen : for i in 0 to (ROUNDS_SIZE - 1) generate
    round : entity work.Round
      generic map(
        DATA_WIDTH  => DATA_WIDTH,
        ROUND_WIDTH => ROUND_WIDTH
      )
      port map
      (
        round       => std_logic_vector(to_unsigned(i, ROUND_WIDTH)),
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

  end generate;
  process (clk)
  begin
    if (rising_edge(clk)) then
      if (reset = '1') then
        chiper_x_reg <= (others => '0');
        chiper_y_reg <= (others => '0');
      elsif (en_out = '1') then
        chiper_x_reg <= x_chain(ROUNDS_SIZE);
        chiper_y_reg <= y_chain(ROUNDS_SIZE);
      end if;
    end if;
  end process;
  chiper_x <= chiper_x_reg;
  chiper_y <= chiper_y_reg;

end architecture;