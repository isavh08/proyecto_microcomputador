-- ============================================================================
-- rw_96x8_sync.vhd  -  Memoria de datos (RAM) 96 x 8, lectura/escritura síncrona
-- Rango del mapa de memoria: x"80" - x"DF"  (128 - 223)
-- (LaMeres, cap. 13.3.3.2)
--   writen = '1' -> en el flanco de subida guarda data_in en RW(address)
--   writen = '0' -> en el flanco de subida entrega RW(address) por data_out
-- ============================================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity rw_96x8_sync is
  port (
    address  : in  std_logic_vector(7 downto 0);
    data_in  : in  std_logic_vector(7 downto 0);
    writen    : in  std_logic;
    clock    : in  std_logic;
    data_out : out std_logic_vector(7 downto 0)
  );
end entity rw_96x8_sync;

architecture rw_96x8_sync_arch of rw_96x8_sync is

  type rw_type is array (128 to 223) of std_logic_vector(7 downto 0);
  signal RW : rw_type;

  signal EN : std_logic;

begin

  -- Habilitación interna: solo direcciones 128 - 223
  enable : process (address)
  begin
    if ((to_integer(unsigned(address)) >= 128) and
        (to_integer(unsigned(address)) <= 223)) then
      EN <= '1';
    else
      EN <= '0';
    end if;
  end process;

  memory : process (clock)
  begin
    if (clock'event and clock = '1') then
      if (EN = '1' and writen = '1') then
        RW(to_integer(unsigned(address))) <= data_in;
      elsif (EN = '1' and writen = '0') then
        data_out <= RW(to_integer(unsigned(address)));
      end if;
    end if;
  end process;

end architecture rw_96x8_sync_arch;
