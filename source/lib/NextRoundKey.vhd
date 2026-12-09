library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;


entity NextRoundKey is
  generic (
    ROUND_WIDTH : natural                       := 6;
    DATA_WIDTH  : natural                       := 32;
    SIMON_C     : std_logic_vector(31 downto 0) := x"FFFFFFFC";
    SIMON_Z3    : std_logic_vector(63 downto 0) := x"FC2CE51207A635DB"
  );
  port (
    round       : in std_logic_vector((ROUND_WIDTH - 1) downto 0);
    k3          : in std_logic_vector((DATA_WIDTH - 1) downto 0);
    k2          : in std_logic_vector((DATA_WIDTH - 1) downto 0);
    k1          : in std_logic_vector((DATA_WIDTH - 1) downto 0);
    k0          : in std_logic_vector((DATA_WIDTH - 1) downto 0);
    round_key_3 : out std_logic_vector((DATA_WIDTH - 1) downto 0);
    round_key_2 : out std_logic_vector((DATA_WIDTH - 1) downto 0);
    round_key_1 : out std_logic_vector((DATA_WIDTH - 1) downto 0);
    round_key_0 : out std_logic_vector((DATA_WIDTH - 1) downto 0)
  );
end entity;

architecture rtl of NextRoundKey is
  signal k3_rotr_3, k3_xor_in_1, k3_z3_xor_in : std_logic_vector((DATA_WIDTH - 1) downto 0);
begin

  k3_rotr_3    <= std_logic_vector(rotate_right(unsigned(k3), 3));
  k3_xor_in_1  <= std_logic_vector(rotate_right(unsigned(k3_rotr_3 xor k1), 1));
  k3_z3_xor_in <= (0 => SIMON_Z3(to_integer(unsigned(round))), others => '0');
  round_key_3  <= k3_xor_in_1 xor k3_rotr_3 xor k1 xor k0 xor SIMON_C xor k3_z3_xor_in;
  round_key_2  <= k3;
  round_key_1  <= k2;
  round_key_0  <= k1;
end architecture;