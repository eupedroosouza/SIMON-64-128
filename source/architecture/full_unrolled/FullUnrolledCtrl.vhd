library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity FullUnrolledCtrl is
  port (
    clk    : in std_logic;
    reset  : in std_logic;
    en_out : out std_logic
  );
end entity;

architecture rtl of FullUnrolledCtrl is
  type state_type is (LOAD, SAVING);
  signal state : state_type;
begin

  process (state)
  begin
    case state is
      when LOAD =>
        en_out <= '0';
      when SAVING =>
        en_out <= '1';
    end case;
  end process;

  process (clk)
  begin
    if (rising_edge(clk)) then
      if (reset = '1') then
        state <= LOAD;
      else
        case state is
          when LOAD =>
            state <= SAVING;
          when SAVING =>
            state <= LOAD;
        end case;

      end if;
    end if;
  end process;
end architecture;