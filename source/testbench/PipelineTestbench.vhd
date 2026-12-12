library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_textio.all;
use std.textio.all;

entity PipelineTestbench is
end entity PipelineTestbench;

architecture rtl of PipelineTestbench is
  constant CLK_PERIOD : time    := 10 ns;
  constant LATENCY : integer := 43; -- Saida do 44o estagio estabiliza na borda de subida do ciclo 43
  
  signal x        : std_logic_vector(31 downto 0) := (others => '0');
  signal y        : std_logic_vector(31 downto 0) := (others => '0');
  signal clk      : std_logic := '0';
  signal reset    : std_logic := '0';
  signal k3       : std_logic_vector(31 downto 0) := (others => '0');
  signal k2       : std_logic_vector(31 downto 0) := (others => '0');
  signal k1       : std_logic_vector(31 downto 0) := (others => '0');
  signal k0       : std_logic_vector(31 downto 0) := (others => '0');
  signal chiper_x : std_logic_vector(31 downto 0);
  signal chiper_y : std_logic_vector(31 downto 0);
  signal sim_done : boolean := false;

  type key_arr is array (0 to 1023) of std_logic_vector(127 downto 0);
  type blk_arr is array (0 to 1023) of std_logic_vector(63 downto 0);
begin

  clk_gen : process
  begin
    while not sim_done loop
      clk <= '0';
      wait for CLK_PERIOD / 2;
      clk <= '1';
      wait for CLK_PERIOD / 2;
    end loop;
    wait;
  end process clk_gen;

  DUT : entity work.Simon(Pipeline)
    generic map (
      DATA_WIDTH => 32
    )
    port map (
      x        => x,
      y        => y,
      clk      => clk,
      reset    => reset,
      k3       => k3,
      k2       => k2,
      k1       => k1,
      k0       => k0,
      chiper_x => chiper_x,
      chiper_y => chiper_y
    );

  stim_proc : process
    file vec_file      : text;
    variable f_stat    : file_open_status;
    variable l, msg    : line;
    variable kk        : key_arr;
    variable pp, cc    : blk_arr;
    variable n         : integer := 0;
    variable errs      : integer := 0;
    variable total_cic : integer := 0;
    variable t_start   : time;
    variable t_end     : time;
  begin
    file_open(f_stat, vec_file, "simon_vectors.txt", read_mode);
    if f_stat = open_ok then
      while not endfile(vec_file) and n < 1024 loop
        readline(vec_file, l);
        if l'length > 0 then
          hread(l, kk(n));
          hread(l, pp(n));
          hread(l, cc(n));
          n := n + 1;
        end if;
      end loop;
      file_close(vec_file);
    else
      kk(0) := x"1b1a1918131211100b0a090803020100";
      pp(0) := x"656b696c20646e75";
      cc(0) := x"44c8fc20b9dfa07a";
      n := 1;
    end if;

    reset <= '1';
    wait for 2 * CLK_PERIOD;
    wait until falling_edge(clk);
    reset <= '0';

    t_start := now;

    for cycle in 0 to (n + LATENCY - 1) loop
      if cycle < n then
        k3 <= kk(cycle)(127 downto 96);
        k2 <= kk(cycle)(95 downto 64);
        k1 <= kk(cycle)(63 downto 32);
        k0 <= kk(cycle)(31 downto 0);
        x  <= pp(cycle)(63 downto 32);
        y  <= pp(cycle)(31 downto 0);
      else
        x <= (others => '0');
        y <= (others => '0');
      end if;

      wait until falling_edge(clk);
      total_cic := total_cic + 1;

      if cycle >= LATENCY then
        if (chiper_x & chiper_y) = cc(cycle - LATENCY) then
          report "Vetor " & integer'image(cycle - LATENCY + 1) & ": PASS";
        else
          errs := errs + 1;
          write(msg, string'("Vetor "));
          write(msg, cycle - LATENCY + 1);
          write(msg, string'(": FAIL (obtido = "));
          hwrite(msg, chiper_x & chiper_y);
          write(msg, string'(", esperado = "));
          hwrite(msg, cc(cycle - LATENCY));
          write(msg, string'(")"));
          report msg.all severity error;
          deallocate(msg);
        end if;
      end if;
    end loop;

    t_end := now;

    report "==========================================";
    report "ARQUITETURA: Pipeline (44 estagios)";
    report "LATENCIA INICIAL: " & integer'image(LATENCY) & " ciclos";
    report "VAZAO (THROUGHPUT): 1 bloco/ciclo";
    report "TOTAL DE CICLOS (" & integer'image(n) & " vetores): " & integer'image(total_cic);
    report "TEMPO TOTAL DE SIMULACAO: " & time'image(t_end - t_start);
    report "RESUMO: " & integer'image(n - errs) & "/" & integer'image(n) & " aprovados";
    report "==========================================";

    assert (errs = 0)
      report "FALHA NA VALIDACAO DA ARQUITETURA PIPELINE!"
      severity failure;

    sim_done <= true;
    wait;
  end process stim_proc;

end architecture rtl;