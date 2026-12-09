library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- sel_source = define source of counter, reset or +1, defined by ctrl ! can be replaced by reset? it's a best pratice?
-- clk = clock pulse
-- reset = reset register
-- round = current round (used in next steps) 
-- final_round = indicates if is the 44 round (43 because start with zeros)

entity Rounder is
  generic (
    ROUND_WIDTH : natural := 6;
    LAST_ROUND: natural := 43
  );
  port (
    sel_source  : in std_logic;
    clk         : in std_logic;
    reset       : in std_logic;
    round       : out std_logic_vector((ROUND_WIDTH - 1) downto 0);
    final_round : out std_logic
  );
end entity;

architecture rtl of Rounder is
  signal round_reg : std_logic_vector((ROUND_WIDTH - 1) downto 0);
begin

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
        if (sel_source = '0') then
          round_reg <= std_logic_vector(unsigned(round_reg) + 1);
        elsif (sel_source = '1') then
          round_reg <= (others => '0');
        end if;
      end if;
    end if;
  end process;
  round <= round_reg;
  
end architecture;