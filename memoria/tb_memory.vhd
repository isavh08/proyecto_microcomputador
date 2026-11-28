-- ============================================================================
-- tb_memory.vhd  -  Testbench autoverificable del sistema de memoria
--  Pruebas del enunciado:
--    ROM : leer direcciones 0 - 5   -> 86 AA 96 E0 20 00
--    RAM : 1) Write  200 (C8h) <- 7A   205 (CDh) <- C6
--          2) Read   200 -> 7A         205 -> C6
--  Pruebas extra de puertos:
--    port_out_00 (E0h) <- 5A  y reset lo borra
--    port_in_00  (F0h) -> lee lo que haya en la entrada
-- ============================================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_memory is
end entity tb_memory;

architecture sim of tb_memory is

  component memory is
    port (
      address     : in  std_logic_vector(7 downto 0);
      data_in     : in  std_logic_vector(7 downto 0);
      writen       : in  std_logic;
      clock       : in  std_logic;
      reset       : in  std_logic;
      data_out    : out std_logic_vector(7 downto 0);
      port_in_00  : in  std_logic_vector(7 downto 0);
      port_in_01  : in  std_logic_vector(7 downto 0);
      port_in_02  : in  std_logic_vector(7 downto 0);
      port_in_03  : in  std_logic_vector(7 downto 0);
      port_in_04  : in  std_logic_vector(7 downto 0);
      port_in_05  : in  std_logic_vector(7 downto 0);
      port_in_06  : in  std_logic_vector(7 downto 0);
      port_in_07  : in  std_logic_vector(7 downto 0);
      port_in_08  : in  std_logic_vector(7 downto 0);
      port_in_09  : in  std_logic_vector(7 downto 0);
      port_in_10  : in  std_logic_vector(7 downto 0);
      port_in_11  : in  std_logic_vector(7 downto 0);
      port_in_12  : in  std_logic_vector(7 downto 0);
      port_in_13  : in  std_logic_vector(7 downto 0);
      port_in_14  : in  std_logic_vector(7 downto 0);
      port_in_15  : in  std_logic_vector(7 downto 0);
      port_out_00 : out std_logic_vector(7 downto 0);
      port_out_01 : out std_logic_vector(7 downto 0);
      port_out_02 : out std_logic_vector(7 downto 0);
      port_out_03 : out std_logic_vector(7 downto 0);
      port_out_04 : out std_logic_vector(7 downto 0);
      port_out_05 : out std_logic_vector(7 downto 0);
      port_out_06 : out std_logic_vector(7 downto 0);
      port_out_07 : out std_logic_vector(7 downto 0);
      port_out_08 : out std_logic_vector(7 downto 0);
      port_out_09 : out std_logic_vector(7 downto 0);
      port_out_10 : out std_logic_vector(7 downto 0);
      port_out_11 : out std_logic_vector(7 downto 0);
      port_out_12 : out std_logic_vector(7 downto 0);
      port_out_13 : out std_logic_vector(7 downto 0);
      port_out_14 : out std_logic_vector(7 downto 0);
      port_out_15 : out std_logic_vector(7 downto 0)
    );
  end component;

  constant T : time := 20 ns;   -- 50 MHz

  signal clock    : std_logic := '0';
  signal reset    : std_logic := '0';
  signal writen    : std_logic := '0';
  signal address  : std_logic_vector(7 downto 0) := x"00";
  signal data_in  : std_logic_vector(7 downto 0) := x"00";
  signal data_out : std_logic_vector(7 downto 0);
  signal pin00    : std_logic_vector(7 downto 0) := x"3C";
  signal pout00   : std_logic_vector(7 downto 0);
  signal fin      : boolean := false;

  function hx(v : std_logic_vector(7 downto 0)) return string is
    constant h : string(1 to 16) := "0123456789ABCDEF";
  begin
    return h(to_integer(unsigned(v(7 downto 4))) + 1) &
           h(to_integer(unsigned(v(3 downto 0))) + 1);
  end function;

begin

  clock <= not clock after T/2 when not fin else '0';

  DUT : memory
    port map (
      address => address, data_in => data_in, writen => writen,
      clock => clock, reset => reset, data_out => data_out,
      port_in_00 => pin00,
      port_in_01 => x"00", port_in_02 => x"00", port_in_03 => x"00",
      port_in_04 => x"00", port_in_05 => x"00", port_in_06 => x"00",
      port_in_07 => x"00", port_in_08 => x"00", port_in_09 => x"00",
      port_in_10 => x"00", port_in_11 => x"00", port_in_12 => x"00",
      port_in_13 => x"00", port_in_14 => x"00", port_in_15 => x"00",
      port_out_00 => pout00,
      port_out_01 => open, port_out_02 => open, port_out_03 => open,
      port_out_04 => open, port_out_05 => open, port_out_06 => open,
      port_out_07 => open, port_out_08 => open, port_out_09 => open,
      port_out_10 => open, port_out_11 => open, port_out_12 => open,
      port_out_13 => open, port_out_14 => open, port_out_15 => open);

  ESTIMULOS : process
    variable errores : integer := 0;

    procedure check (nombre : string; obtenido, esperado : std_logic_vector(7 downto 0)) is
    begin
      if obtenido /= esperado then
        report "FALLA  " & nombre & " -> " & hx(obtenido) & "h (esperado " &
               hx(esperado) & "h)" severity error;
        errores := errores + 1;
      else
        report "OK     " & nombre & " -> " & hx(obtenido) & "h";
      end if;
    end procedure;

    -- Lectura: pone la dirección, espera 2 flancos (memoria síncrona) y verifica
    procedure leer (dir : integer; esperado : std_logic_vector(7 downto 0)) is
    begin
      writen   <= '0';
      address <= std_logic_vector(to_unsigned(dir, 8));
      wait until rising_edge(clock);
      wait until rising_edge(clock);
      wait for 1 ns;
      check("Leer dir " & integer'image(dir) & " (" &
            hx(std_logic_vector(to_unsigned(dir, 8))) & "h)", data_out, esperado);
    end procedure;

    procedure escribir (dir : integer; dato : std_logic_vector(7 downto 0)) is
    begin
      address <= std_logic_vector(to_unsigned(dir, 8));
      data_in <= dato;
      writen   <= '1';
      wait until rising_edge(clock);
      wait for 1 ns;
      writen   <= '0';
      report "       Escribir " & hx(dato) & "h en dir " & integer'image(dir) &
             " (" & hx(std_logic_vector(to_unsigned(dir, 8))) & "h)";
    end procedure;

  begin
    reset <= '0';
    wait for 3 * T;
    reset <= '1';

    report "----- ROM: direcciones 0 a 5 -----";
    leer(0, x"86");
    leer(1, x"AA");
    leer(2, x"96");
    leer(3, x"E0");
    leer(4, x"20");
    leer(5, x"00");

    report "----- RAM: 1) Write -----";
    escribir(200, x"7A");
    escribir(205, x"C6");

    report "----- RAM: 2) Read -----";
    leer(200, x"7A");
    leer(205, x"C6");

    report "----- Escribir en ROM no debe cambiarla -----";
    escribir(1, x"FF");
    leer(1, x"AA");

    report "----- Puertos -----";
    escribir(16#E0#, x"5A");
    check("port_out_00 (E0h)", pout00, x"5A");
    leer(16#F0#, x"3C");               -- port_in_00
    leer(16#F5#, x"00");               -- port_in_05 sin conectar
    reset <= '0';
    wait for T;
    check("port_out_00 tras reset", pout00, x"00");
    reset <= '1';

    if errores = 0 then
      report "===== TODAS LAS PRUEBAS DE MEMORIA PASARON =====";
    else
      report "===== HUBO " & integer'image(errores) & " FALLAS =====" severity error;
    end if;
    fin <= true;
    wait;
  end process;

end architecture sim;
