library ieee;
use ieee.std_logic_1164.all;

entity perm_layer is
    port(
        data_in  : in  std_logic_vector(63 downto 0);
        data_out : out std_logic_vector(63 downto 0)
    );
end perm_layer;

architecture rtl of perm_layer is
begin
    process(data_in)
        variable tmp : std_logic_vector(63 downto 0);
        variable p   : integer;
    begin
        -- Kh?i t?o tránh latch / bit rác
        tmp := (others => '0');

        -- Bit 0..62
        for i in 0 to 62 loop
            p := (16 * i) mod 63;
            tmp(p) := data_in(i);
        end loop;

        -- Bit 63 gi? nguyên
        tmp(63) := data_in(63);

        data_out <= tmp;
    end process;
end rtl;
