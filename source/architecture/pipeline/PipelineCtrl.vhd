library ieee;
use ieee.std_logic_1164.all;

entity PipelineCtrl is
  port (
    clk       : in  std_logic;
    reset     : in  std_logic;
    en_pipe   : out std_logic;
    valid_out : out std_logic
  );
end entity PipelineCtrl;

architecture rtl of PipelineCtrl is
  signal valid_shift : std_logic_vector(0 to 44) := (others => '0');
begin

  -- Habilita o avanco continuo dos estagios fora do reset
  en_pipe        <= not reset;
  valid_shift(0) <= not reset;

  -- Registrador de deslocamento de 44 ciclos que indica quando o primeiro bloco chegou na saida
  process (clk)
  begin
    if rising_edge(clk) then
      if reset = '1' then
        valid_shift(1 to 44) <= (others => '0');
      else
        valid_shift(1 to 44) <= valid_shift(0 to 43);
      end if;
    end if;
  end process;

  valid_out <= valid_shift(44);

end architecture rtl;