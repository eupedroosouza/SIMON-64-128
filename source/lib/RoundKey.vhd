library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- round = current round
-- k3, k2, k1, k0 = static key
-- sel_input = load static key (k3, k2, k1, k0) or use internal 
-- round_key_0 = current k0 

entity RoundKey is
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
    sel_input   : in std_logic;
    clk         : in std_logic;
    reset       : in std_logic;
    round_key_0 : out std_logic_vector((DATA_WIDTH - 1) downto 0)
  );
end entity RoundKey;

architecture rtl of RoundKey is
  signal k3_reg, k2_reg, k1_reg, k0_reg       : std_logic_vector((DATA_WIDTH - 1) downto 0);
  signal k3_rotr_3, k3_xor_in_1, k3_z3_xor_in : std_logic_vector((DATA_WIDTH - 1) downto 0);
begin

  -- def k3
  k3_rotr_3    <= std_logic_vector(rotate_right(unsigned(k3_reg), 3));
  k3_xor_in_1  <= std_logic_vector(rotate_right(unsigned(k3_rotr_3 xor k1_reg), 1));
  k3_z3_xor_in <= (0 => SIMON_Z3(to_integer(unsigned(round))), others => '0');
  process (clk)
  begin
    if rising_edge(clk) then
      if (reset = '1') then
        k3_reg <= (others => '0');
      else
        if (sel_input = '0') then
          k3_reg <= k3_xor_in_1 xor k3_rotr_3 xor k1_reg xor k0_reg xor SIMON_C xor k3_z3_xor_in;
        else
          k3_reg <= k3;
        end if;
      end if;
    end if;
  end process;

  -- def k2, k1, k0
  process (clk)
  begin
    if (rising_edge(clk)) then
      if (reset = '1') then
        k2_reg <= (others => '0');
        k1_reg <= (others => '0');
        k0_reg <= (others => '0');
      else
        if (sel_input = '0') then
          k2_reg <= k3_reg;
          k1_reg <= k2_reg;
          k0_reg <= k1_reg;
        else
          k2_reg <= k2;
          k1_reg <= k1;
          k0_reg <= k0;
        end if;
      end if;
    end if;
  end process;
  

  round_key_0 <= k0_reg;

end architecture;