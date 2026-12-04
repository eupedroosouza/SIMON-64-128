library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- x = x block
-- result = simon function

entity Func is
  generic (
    DATA_WIDTH : natural := 32
  );
  port (
    x      : in std_logic_vector((DATA_WIDTH - 1) downto 0);
    result : out std_logic_vector((DATA_WIDTH - 1) downto 0)
  );
end entity;
architecture rtl of Func is

begin
    
    result <= std_logic_vector((rotate_left(unsigned(x), 1) and rotate_left(unsigned(x), 8)) xor rotate_left(unsigned(x), 2));

end architecture;