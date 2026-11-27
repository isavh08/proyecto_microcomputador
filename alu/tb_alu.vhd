-- ============================================================================
-- tb_alu.vhd  -  Testbench autoverificable de la ALU
-- Incluye las pruebas del enunciado:
--    Resta: 5 - 5   = 0    -> Result = 00h, Z = 1
--    Suma : 250 + 6 = 256  -> Result = 00h, C = 1, Z = 1
-- ============================================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_alu is
end entity tb_alu;

architecture sim of tb_alu is

  component alu is
    port (
      A       : in  std_logic_vector(7 downto 0);
      B       : in  std_logic_vector(7 downto 0);
      ALU_Sel : in  std_logic_vector(2 downto 0);
      NZVC    : out std_logic_vector(3 downto 0);
      Result  : out std_logic_vector(7 downto 0)
    );
  end component;

  signal A, B, Result : std_logic_vector(7 downto 0) := (others => '0');
  signal ALU_Sel      : std_logic_vector(2 downto 0) := "000";
  signal NZVC         : std_logic_vector(3 downto 0);

  function to_hstr(v : std_logic_vector) return string is
    constant h : string(1 to 16) := "0123456789ABCDEF";
    variable r : string(1 to v'length/4);
    variable n : integer;
  begin
    for i in 0 to v'length/4 - 1 loop
      n := to_integer(unsigned(v(v'low + 4*i + 3 downto v'low + 4*i)));
      r(v'length/4 - i) := h(n + 1);
    end loop;
    return r;
  end function;

begin

  DUT : alu port map (A => A, B => B, ALU_Sel => ALU_Sel,
                      NZVC => NZVC, Result => Result);

  ESTIMULOS : process
    variable errores : integer := 0;

    procedure probar (a_i, b_i : integer; sel : std_logic_vector(2 downto 0);
                      res_esp : integer; nzvc_esp : std_logic_vector(3 downto 0);
                      nombre : string) is
    begin
      A <= std_logic_vector(to_unsigned(a_i, 8));
      B <= std_logic_vector(to_unsigned(b_i, 8));
      ALU_Sel <= sel;
      wait for 10 ns;
      if Result /= std_logic_vector(to_unsigned(res_esp, 8)) or NZVC /= nzvc_esp then
        report "FALLA  " & nombre & " : Result=" & to_hstr(Result) &
               "h NZVC=" & to_hstr(NZVC) & " (esperado " &
               to_hstr(std_logic_vector(to_unsigned(res_esp, 8))) & "h, NZVC=" &
               to_hstr(nzvc_esp) & ")" severity error;
        errores := errores + 1;
      else
        report "OK     " & nombre & " : Result=" & to_hstr(Result) & "h  NZVC=" &
               std_logic'image(NZVC(3)) & std_logic'image(NZVC(2)) &
               std_logic'image(NZVC(1)) & std_logic'image(NZVC(0));
      end if;
    end procedure;

  begin
    --        A    B    Sel    Res   NZVC
    probar(  5,   5, "001",    0, "0100", "Resta 5 - 5 = 0      (Z=1)");
    probar(250,   6, "000",    0, "0101", "Suma 250 + 6 = 256   (C=1, Z=1)");
    probar( 10,  20, "000",   30, "0000", "Suma 10 + 20 = 30");
    probar(100, 100, "000",  200, "1010", "Suma 100+100 (N=1,V=1)");
    probar(  3,   5, "001",  254, "1001", "Resta 3 - 5 = FE     (N=1,C=borrow)");
    probar(128,   1, "001",  127, "0010", "Resta 80h - 01h      (V=1)");
    probar(16#F0#, 16#3C#, "010", 16#30#, "0000", "AND F0 & 3C = 30");
    probar(16#F0#, 16#0F#, "011", 16#FF#, "1000", "OR  F0 | 0F = FF");
    probar(255,   0, "100",    0, "0101", "INC A FF+1 = 00     (Z=1,C=1)");
    probar(  0,   0, "111",  255, "1001", "DEC B 00-1 = FF");

    if errores = 0 then
      report "===== TODAS LAS PRUEBAS DE LA ALU PASARON =====";
    else
      report "===== HUBO " & integer'image(errores) & " FALLAS =====" severity error;
    end if;
    wait;
  end process;

end architecture sim;
