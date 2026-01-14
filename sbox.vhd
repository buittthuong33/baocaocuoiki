
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity sbox is
   port(
       data_in:   in std_logic_vector ( 3 downto 0);
       data_out: out std_logic_vector ( 3 downto 0)
   );

end sbox;

architecture Behavioral of sbox is

begin
     process(data_in)
     begin
          case data_in is
               when "0000" => data_out <= "1100";  -- 0-> C
               when "0001" => data_out <= "0101";  -- 1-> 5
               when "0010" => data_out <= "0110";  -- 2-> 6
               when "0011" => data_out <= "1011";  -- 3-> B
               when "0100" => data_out <= "1001";  -- 4-> 9
               when "0101" => data_out <= "0000";  -- 5-> 0
               when "0110" => data_out <= "1010";  -- 6-> A
               when "0111" => data_out <= "1101";  -- 7-> D
               when "1000" => data_out <= "0011";  -- 8-> 3
               when "1001" => data_out <= "1110";  -- 9-> E
               when "1010" => data_out <= "1111";  -- A-> F
               when "1011" => data_out <= "1000";  -- B-> 8
               when "1100" => data_out <= "0100";  -- C-> 4
               when "1101" => data_out <= "0111";  -- D-> 7
               when "1110" => data_out <= "0001";  -- E-> 1
               when "1111" => data_out <= "0010";  -- F-> 2
               when others => data_out <= "0000";
          end case;
     end process;
end Behavioral;
