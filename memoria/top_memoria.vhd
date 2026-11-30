library ieee;
use ieee.std_logic_1164.all;

entity top_memoria is
  generic (
    -- Con pull-up, un interruptor CERRADO (ON) lee '0'.
    -- true -> se invierte para que ON = '1'
    INVERTIR_DIP : boolean := true
  );
  port (
    CLOCK_50 : in  std_logic;
    SW       : in  std_logic_vector(9 downto 0);
    DIP      : in  std_logic_vector(7 downto 0);   -- dip-switch por GPIO
    LEDG     : out std_logic_vector(9 downto 0);
    PORT_E0  : out std_logic_vector(7 downto 0);   -- port_out_00 a GPIO
    HEX0_D   : out std_logic_vector(6 downto 0);
    HEX1_D   : out std_logic_vector(6 downto 0);
    HEX2_D   : out std_logic_vector(6 downto 0);
    HEX3_D   : out std_logic_vector(6 downto 0);
    HEX0_DP  : out std_logic;
    HEX1_DP  : out std_logic;
    HEX2_DP  : out std_logic;
    HEX3_DP  : out std_logic
  );
end entity top_memoria;

architecture estructural of top_memoria is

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

  component hex_7seg is
    port (
      hex : in  std_logic_vector(3 downto 0);
      seg : out std_logic_vector(6 downto 0)
    );
  end component;

  signal address, data_in, data_out : std_logic_vector(7 downto 0);
  signal port_out_00                : std_logic_vector(7 downto 0);
  signal writen, reset               : std_logic;

begin

  address <= SW(7 downto 0);
  data_in <= not DIP when INVERTIR_DIP else DIP;
  writen   <= SW(8);
  reset   <= SW(9);

  U_MEM : memory
    port map (
      address => address, data_in => data_in, writen => writen,
      clock => CLOCK_50, reset => reset, data_out => data_out,
      port_in_00 => data_in,  -- leer x"F0" devuelve el dip-switch
      port_in_01 => x"00", port_in_02 => x"00", port_in_03 => x"00",
      port_in_04 => x"00", port_in_05 => x"00", port_in_06 => x"00",
      port_in_07 => x"00", port_in_08 => x"00", port_in_09 => x"00",
      port_in_10 => x"00", port_in_11 => x"00", port_in_12 => x"00",
      port_in_13 => x"00", port_in_14 => x"00", port_in_15 => x"00",
      port_out_00 => port_out_00,
      port_out_01 => open, port_out_02 => open, port_out_03 => open,
      port_out_04 => open, port_out_05 => open, port_out_06 => open,
      port_out_07 => open, port_out_08 => open, port_out_09 => open,
      port_out_10 => open, port_out_11 => open, port_out_12 => open,
      port_out_13 => open, port_out_14 => open, port_out_15 => open
    );

  -- LEDs: Data_in en LEDG0..7, LEDG8 = modo escritura, LEDG9 = port_out_00 /= 0
  LEDG(7 downto 0) <= data_in;
  LEDG(8)          <= writen;
  LEDG(9)          <= '0' when port_out_00 = x"00" else '1';
  PORT_E0          <= port_out_00;

  -- Displays: 3-2 = Data_out, 1-0 = Address
  U_HEX3 : hex_7seg port map (hex => data_out(7 downto 4), seg => HEX3_D);
  U_HEX2 : hex_7seg port map (hex => data_out(3 downto 0), seg => HEX2_D);
  U_HEX1 : hex_7seg port map (hex => address(7 downto 4),  seg => HEX1_D);
  U_HEX0 : hex_7seg port map (hex => address(3 downto 0),  seg => HEX0_D);

  HEX0_DP <= '1'; HEX1_DP <= '1'; HEX2_DP <= '1'; HEX3_DP <= '1';

end architecture estructural;
