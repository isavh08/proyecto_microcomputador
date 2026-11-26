-- ============================================================================
-- hex_7seg.vhd
-- Decodificador de 4 bits a display de 7 segmentos en HEXADECIMAL (0-F).
-- Salida ACTIVA EN BAJO (los displays de la DE0 encienden con '0').
-- Orden de bits: seg(0)=a, seg(1)=b, ... seg(6)=g
--
--        a
--       ---
--    f |   | b
--       -g-
--    e |   | c
--       ---
--        d
-- ============================================================================
library ieee;
use ieee.std_logic_1164.all;

entity hex_7seg is
  port (
    hex : in  std_logic_vector(3 downto 0);
    seg : out std_logic_vector(6 downto 0)   -- gfedcba, activo en bajo
  );
end entity hex_7seg;

architecture rtl of hex_7seg is
begin
  process (hex)
  begin
    case hex is
      --                      gfedcba
      when x"0" => seg <= "1000000";
      when x"1" => seg <= "1111001";
      when x"2" => seg <= "0100100";
      when x"3" => seg <= "0110000";
      when x"4" => seg <= "0011001";
      when x"5" => seg <= "0010010";
      when x"6" => seg <= "0000010";
      when x"7" => seg <= "1111000";
      when x"8" => seg <= "0000000";
      when x"9" => seg <= "0010000";
      when x"A" => seg <= "0001000";
      when x"B" => seg <= "0000011";  -- b
      when x"C" => seg <= "1000110";
      when x"D" => seg <= "0100001";  -- d
      when x"E" => seg <= "0000110";
      when x"F" => seg <= "0001110";
      when others => seg <= "1111111";
    end case;
  end process;
end architecture rtl;
