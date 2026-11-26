-- ============================================================================
-- alu.vhd
-- ALU de 8 bits del microcomputador (LaMeres, cap. 13.3.4.2)
--
--  ALU_Sel | Operación          | Banderas NZVC
--  --------+--------------------+------------------------------------------
--   000    | Result = A + B     | N, Z, V (overflow con signo), C (carry)
--   001    | Result = A - B     | N, Z, V (overflow con signo), C (borrow)
--   010    | Result = A AND B   | N, Z   (V=0, C=0)
--   011    | Result = A OR  B   | N, Z   (V=0, C=0)
--   100    | Result = A + 1     | N, Z, V, C
--   101    | Result = B + 1     | N, Z, V, C
--   110    | Result = A - 1     | N, Z, V, C
--   111    | Result = B - 1     | N, Z, V, C
--
--  NZVC(3)=N  negativo  (bit 7 del resultado)
--  NZVC(2)=Z  cero      (resultado = x"00")
--  NZVC(1)=V  desbordamiento con signo
--  NZVC(0)=C  acarreo (suma) / préstamo (resta)
-- ============================================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity alu is
  port (
    A       : in  std_logic_vector(7 downto 0);
    B       : in  std_logic_vector(7 downto 0);
    ALU_Sel : in  std_logic_vector(2 downto 0);
    NZVC    : out std_logic_vector(3 downto 0);
    Result  : out std_logic_vector(7 downto 0)
  );
end entity alu;

architecture alu_arch of alu is
begin

  ALU_PROCESS : process (A, B, ALU_Sel)
    variable Sum_uns : unsigned(8 downto 0);   -- 9 bits: el bit 8 es el carry
    variable X, Y    : std_logic_vector(7 downto 0);
    variable es_suma : boolean;
    variable es_arit : boolean;
  begin
    -- Selección de operandos para las operaciones aritméticas
    es_arit := true;
    es_suma := true;
    X := A;
    Y := B;
    case ALU_Sel is
      when "000" => X := A; Y := B;     es_suma := true;   -- A + B
      when "001" => X := A; Y := B;     es_suma := false;  -- A - B
      when "100" => X := A; Y := x"01"; es_suma := true;   -- A + 1
      when "101" => X := B; Y := x"01"; es_suma := true;   -- B + 1
      when "110" => X := A; Y := x"01"; es_suma := false;  -- A - 1
      when "111" => X := B; Y := x"01"; es_suma := false;  -- B - 1
      when others => es_arit := false;                     -- AND / OR
    end case;

    if es_arit then
      --- Cálculo -----------------------------------------------------------
      if es_suma then
        Sum_uns := unsigned('0' & X) + unsigned('0' & Y);
      else
        Sum_uns := unsigned('0' & X) - unsigned('0' & Y);
      end if;

      --- Overflow (V) ------------------------------------------------------
      if es_suma then
        -- POS + POS = NEG  ó  NEG + NEG = POS
        if ((X(7) = '0' and Y(7) = '0' and Sum_uns(7) = '1') or
            (X(7) = '1' and Y(7) = '1' and Sum_uns(7) = '0')) then
          NZVC(1) <= '1';
        else
          NZVC(1) <= '0';
        end if;
      else
        -- POS - NEG = NEG  ó  NEG - POS = POS
        if ((X(7) = '0' and Y(7) = '1' and Sum_uns(7) = '1') or
            (X(7) = '1' and Y(7) = '0' and Sum_uns(7) = '0')) then
          NZVC(1) <= '1';
        else
          NZVC(1) <= '0';
        end if;
      end if;

      --- Carry / Borrow (C) -------------------------------------------------
      NZVC(0) <= Sum_uns(8);

    else
      --- Operaciones lógicas ----------------------------------------------
      if ALU_Sel = "010" then
        Sum_uns := '0' & unsigned(A and B);
      else
        Sum_uns := '0' & unsigned(A or B);
      end if;
      NZVC(1) <= '0';
      NZVC(0) <= '0';
    end if;

    --- Resultado ------------------------------------------------------------
    Result <= std_logic_vector(Sum_uns(7 downto 0));

    --- Negativo (N) ---------------------------------------------------------
    NZVC(3) <= Sum_uns(7);

    --- Cero (Z) -------------------------------------------------------------
    if Sum_uns(7 downto 0) = x"00" then
      NZVC(2) <= '1';
    else
      NZVC(2) <= '0';
    end if;
  end process ALU_PROCESS;

end architecture alu_arch;
