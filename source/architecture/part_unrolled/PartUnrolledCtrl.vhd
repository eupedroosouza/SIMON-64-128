library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity PartUnrolledCtrl is
  port (
    final_round : in std_logic;
    clk         : in std_logic;
    reset       : in std_logic;
    sel_input   : out std_logic;
    en_out      : out std_logic

  );
end entity;

architecture rtl of PartUnrolledCtrl is
  type state_type is (LOAD, ROUNDING, SAVING);
  signal state : state_type;
begin

  process (state)
  begin
    case state is
        when LOAD =>
            sel_input <= '1';
            en_out <= '0';
        when ROUNDING =>
            sel_input <= '0';
            en_out <= '0';
        when SAVING =>
            sel_input <= '0';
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
            state <= ROUNDING;
          when ROUNDING =>
            if (final_round = '0') then
              state <= ROUNDING;
            elsif (final_round = '1') then
              state <= SAVING;
            end if;
          when SAVING =>
            state <= LOAD;
        end case;

      end if;
    end if;
  end process;
end architecture;