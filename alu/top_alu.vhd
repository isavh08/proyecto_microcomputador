library ieee;
use ieee.std_logic_1164.all;

entity top_alu is
  generic (
    -- Con pull-up, un interruptor CERRADO (ON) lee '0'.
    -- true  -> se invierte para que ON = '1' (más intuitivo)
    -- false -> se usa el nivel eléctrico tal cual
    INVERTIR_DIP : boolean := true
  );
  port (
    SW      : in  std_logic_vector(9 downto 0);
    DIP     : in  std_logic_vector(7 downto 0);   -- dip-switch por GPIO
    LEDG    : out std_logic_vector(9 downto 0);
    HEX0_D  : out std_logic_vector(6 downto 0);
    HEX1_D  : out std_logic_vector(6 downto 0);
    HEX2_D  : out std_logic_vector(6 downto 0);
    HEX3_D  : out std_logic_vector(6 downto 0);
    HEX0_DP : out std_logic;
    HEX1_DP : out std_logic;
    HEX2_DP : out std_logic;
    HEX3_DP : out std_logic
  );
end entity top_alu;

architecture estructural of top_alu is

  component alu is
    port (
      A       : in  std_logic_vector(7 downto 0);
      B       : in  std_logic_vector(7 downto 0);
      ALU_Sel : in  std_logic_vector(2 downto 0);
      NZVC    : out std_logic_vector(3 downto 0);
      Result  : out std_logic_vector(7 downto 0)
    );
  end component;

  component hex_7seg is
    port (
      hex : in  std_logic_vector(3 downto 0);
      seg : out std_logic_vector(6 downto 0)
    );
  end component;

  signal reg_A, reg_B, alu_result : std_logic_vector(7 downto 0);
  signal alu_sel                  : std_logic_vector(2 downto 0);
  signal nzvc                     : std_logic_vector(3 downto 0);

begin

  reg_A   <= SW(7 downto 0);
  reg_B   <= not DIP when INVERTIR_DIP else DIP;
  alu_sel <= '0' & SW(9) & SW(8);          -- bit2 a GND (la DE0 no tiene SW10)

  U_ALU : alu
    port map (A => reg_A, B => reg_B, ALU_Sel => alu_sel,
              NZVC => nzvc, Result => alu_result);

  -- Banderas en LEDs
  LEDG(3 downto 0) <= nzvc;
  LEDG(9 downto 4) <= (others => '0');

  -- Displays: 3-2 = ALU_Result, 1-0 = Registro B
  U_HEX3 : hex_7seg port map (hex => alu_result(7 downto 4), seg => HEX3_D);
  U_HEX2 : hex_7seg port map (hex => alu_result(3 downto 0), seg => HEX2_D);
  U_HEX1 : hex_7seg port map (hex => reg_B(7 downto 4),      seg => HEX1_D);
  U_HEX0 : hex_7seg port map (hex => reg_B(3 downto 0),      seg => HEX0_D);

  -- Puntos decimales apagados (activos en bajo)
  HEX0_DP <= '1'; HEX1_DP <= '1'; HEX2_DP <= '1'; HEX3_DP <= '1';

end architecture estructural;
