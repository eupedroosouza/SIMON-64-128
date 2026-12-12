library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity PipelineOprt is
  generic (
    DATA_WIDTH  : natural := 32;
    ROUND_WIDTH : natural := 6
  );
  port (
    x        : in  std_logic_vector((DATA_WIDTH - 1) downto 0);
    y        : in  std_logic_vector((DATA_WIDTH - 1) downto 0);
    en       : in  std_logic;
    clk      : in  std_logic;
    reset    : in  std_logic;
    k3       : in  std_logic_vector((DATA_WIDTH - 1) downto 0);
    k2       : in  std_logic_vector((DATA_WIDTH - 1) downto 0);
    k1       : in  std_logic_vector((DATA_WIDTH - 1) downto 0);
    k0       : in  std_logic_vector((DATA_WIDTH - 1) downto 0);
    chiper_x : out std_logic_vector((DATA_WIDTH - 1) downto 0);
    chiper_y : out std_logic_vector((DATA_WIDTH - 1) downto 0)
  );
end entity PipelineOprt;

architecture rtl of PipelineOprt is
  constant NUM_ROUNDS : natural := 44;

  type word_array is array (0 to NUM_ROUNDS) of std_logic_vector((DATA_WIDTH - 1) downto 0);

  signal x_pipe, y_pipe   : word_array;
  signal k3_pipe, k2_pipe : word_array;
  signal k1_pipe, k0_pipe : word_array;

  signal x_next, y_next   : word_array;
  signal k3_next, k2_next : word_array;
  signal k1_next, k0_next : word_array;
begin

  -- Estagio 0 recebe diretamente as entradas da entidade
  x_pipe(0)  <= x;
  y_pipe(0)  <= y;
  k3_pipe(0) <= k3;
  k2_pipe(0) <= k2;
  k1_pipe(0) <= k1;
  k0_pipe(0) <= k0;

  -- Instancia as 44 rodadas com registradores de pipeline entre cada estagio
  gen_stages : for r in 0 to (NUM_ROUNDS - 1) generate
    constant ROUND_CONST : std_logic_vector((ROUND_WIDTH - 1) downto 0) :=
      std_logic_vector(to_unsigned(r, ROUND_WIDTH));
  begin

    round_inst : entity work.Round
      generic map (
        DATA_WIDTH  => DATA_WIDTH,
        ROUND_WIDTH => ROUND_WIDTH
      )
      port map (
        round       => ROUND_CONST,
        x           => x_pipe(r),
        y           => y_pipe(r),
        k3          => k3_pipe(r),
        k2          => k2_pipe(r),
        k1          => k1_pipe(r),
        k0          => k0_pipe(r),
        round_key_3 => k3_next(r),
        round_key_2 => k2_next(r),
        round_key_1 => k1_next(r),
        round_key_0 => k0_next(r),
        chiper_x    => x_next(r),
        chiper_y    => y_next(r)
      );

    reg_stage : process (clk)
    begin
      if rising_edge(clk) then
        if reset = '1' then
          x_pipe(r + 1)  <= (others => '0');
          y_pipe(r + 1)  <= (others => '0');
          k3_pipe(r + 1) <= (others => '0');
          k2_pipe(r + 1) <= (others => '0');
          k1_pipe(r + 1) <= (others => '0');
          k0_pipe(r + 1) <= (others => '0');
        elsif en = '1' then
          x_pipe(r + 1)  <= x_next(r);
          y_pipe(r + 1)  <= y_next(r);
          k3_pipe(r + 1) <= k3_next(r);
          k2_pipe(r + 1) <= k2_next(r);
          k1_pipe(r + 1) <= k1_next(r);
          k0_pipe(r + 1) <= k0_next(r);
        end if;
      end if;
    end process reg_stage;

  end generate gen_stages;

  chiper_x <= x_pipe(NUM_ROUNDS);
  chiper_y <= y_pipe(NUM_ROUNDS);

end architecture rtl;