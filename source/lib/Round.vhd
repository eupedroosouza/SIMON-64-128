library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity Round is
  generic (
    DATA_WIDTH  : natural := 32;
    ROUND_WIDTH : natural := 6
  );
  port (
    round       : in std_logic_vector((ROUND_WIDTH - 1) downto 0);
    x           : in std_logic_vector((DATA_WIDTH - 1) downto 0);
    y           : in std_logic_vector((DATA_WIDTH - 1) downto 0);
    k3          : in std_logic_vector((DATA_WIDTH - 1) downto 0);
    k2          : in std_logic_vector((DATA_WIDTH - 1) downto 0);
    k1          : in std_logic_vector((DATA_WIDTH - 1) downto 0);
    k0          : in std_logic_vector((DATA_WIDTH - 1) downto 0);
    round_key_3 : out std_logic_vector((DATA_WIDTH - 1) downto 0);
    round_key_2 : out std_logic_vector((DATA_WIDTH - 1) downto 0);
    round_key_1 : out std_logic_vector((DATA_WIDTH - 1) downto 0);
    round_key_0 : out std_logic_vector((DATA_WIDTH - 1) downto 0);
    chiper_x    : out std_logic_vector((DATA_WIDTH - 1) downto 0);
    chiper_y    : out std_logic_vector((DATA_WIDTH - 1) downto 0)
  );
end entity;

architecture rtl of Round is
  signal func_result : std_logic_vector((DATA_WIDTH - 1) downto 0);
begin

  next_round_key : entity work.NextRoundKey
    generic map(
      ROUND_WIDTH => ROUND_WIDTH,
      DATA_WIDTH  => DATA_WIDTH
    )
    port map
    (
      round       => round,
      k3          => k3,
      k2          => k2,
      k1          => k1,
      k0          => k0,
      round_key_3 => round_key_3,
      round_key_2 => round_key_2,
      round_key_1 => round_key_1,
      round_key_0 => round_key_0
    );

  func : entity work.Func
    generic map(
      DATA_WIDTH => DATA_WIDTH
    )
    port map
    (
      x      => x,
      result => func_result
    );

  chiper_x <= y xor func_result xor k0;
  chiper_y <= x;

end architecture;