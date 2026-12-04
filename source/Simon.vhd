library ieee;
use ieee.std_logic_1164.all;

entity Simon is
  generic (
    DATA_WIDTH : natural := 32
  );
  port (
    x        : in std_logic_vector((DATA_WIDTH - 1) downto 0);
    y        : in std_logic_vector((DATA_WIDTH - 1) downto 0);
    clk      : in std_logic;
    reset    : in std_logic;
    k3       : in std_logic_vector((DATA_WIDTH - 1) downto 0);
    k2       : in std_logic_vector((DATA_WIDTH - 1) downto 0);
    k1       : in std_logic_vector((DATA_WIDTH - 1) downto 0);
    k0       : in std_logic_vector((DATA_WIDTH - 1) downto 0);
    chiper_x : out std_logic_vector((DATA_WIDTH - 1) downto 0);
    chiper_y : out std_logic_vector((DATA_WIDTH - 1) downto 0)
  );
end entity;
