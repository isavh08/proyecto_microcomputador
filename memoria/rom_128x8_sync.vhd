-- ============================================================================
-- rom_128x8_sync.vhd  -  Memoria de programa (ROM) 128 x 8, lectura síncrona
-- Rango del mapa de memoria: x"00" - x"7F"  (0 - 127)
-- (LaMeres, cap. 13.3.3.1)
-- ============================================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity rom_128x8_sync is
  port (
    address  : in  std_logic_vector(7 downto 0);
    clock    : in  std_logic;
    data_out : out std_logic_vector(7 downto 0)
  );
end entity rom_128x8_sync;

architecture rom_128x8_sync_arch of rom_128x8_sync is

  -- Mnemónicos del set de instrucciones (Example 13.9)
  constant LDA_IMM : std_logic_vector(7 downto 0) := x"86";
  constant LDA_DIR : std_logic_vector(7 downto 0) := x"87";
  constant LDB_IMM : std_logic_vector(7 downto 0) := x"88";
  constant LDB_DIR : std_logic_vector(7 downto 0) := x"89";
  constant STA_DIR : std_logic_vector(7 downto 0) := x"96";
  constant STB_DIR : std_logic_vector(7 downto 0) := x"97";
  constant ADD_AB  : std_logic_vector(7 downto 0) := x"42";
  constant SUB_AB  : std_logic_vector(7 downto 0) := x"43";
  constant AND_AB  : std_logic_vector(7 downto 0) := x"44";
  constant OR_AB   : std_logic_vector(7 downto 0) := x"45";
  constant INCA    : std_logic_vector(7 downto 0) := x"46";
  constant INCB    : std_logic_vector(7 downto 0) := x"47";
  constant DECA    : std_logic_vector(7 downto 0) := x"48";
  constant DECB    : std_logic_vector(7 downto 0) := x"49";
  constant BRA     : std_logic_vector(7 downto 0) := x"20";
  constant BMI     : std_logic_vector(7 downto 0) := x"21";
  constant BPL     : std_logic_vector(7 downto 0) := x"22";
  constant BEQ     : std_logic_vector(7 downto 0) := x"23";
  constant BNE     : std_logic_vector(7 downto 0) := x"24";
  constant BVS     : std_logic_vector(7 downto 0) := x"25";
  constant BVC     : std_logic_vector(7 downto 0) := x"26";
  constant BCS     : std_logic_vector(7 downto 0) := x"27";
  constant BCC     : std_logic_vector(7 downto 0) := x"28";

  type rom_type is array (0 to 127) of std_logic_vector(7 downto 0);

  -- Programa de ejemplo: escribe continuamente x"AA" en port_out_00 (x"E0")
  --   dir 0: LDA_IMM  -> 86
  --   dir 1: x"AA"    -> AA
  --   dir 2: STA_DIR  -> 96
  --   dir 3: x"E0"    -> E0
  --   dir 4: BRA      -> 20
  --   dir 5: x"00"    -> 00
  constant ROM : rom_type := (0      => LDA_IMM,
                              1      => x"AA",
                              2      => STA_DIR,
                              3      => x"E0",
                              4      => BRA,
                              5      => x"00",
                              others => x"00");

  signal EN : std_logic;

begin

  -- Habilitación interna: solo direcciones 0 - 127
  enable : process (address)
  begin
    if ((to_integer(unsigned(address)) >= 0) and
        (to_integer(unsigned(address)) <= 127)) then
      EN <= '1';
    else
      EN <= '0';
    end if;
  end process;

  memory : process (clock)
  begin
    if (clock'event and clock = '1') then
      if (EN = '1') then
        data_out <= ROM(to_integer(unsigned(address)));
      end if;
    end if;
  end process;

end architecture rom_128x8_sync_arch;
