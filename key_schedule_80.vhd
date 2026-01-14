library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity key_schedule_80 is
    port(
        key_in        : in  std_logic_vector(79 downto 0);
        round_counter : in  std_logic_vector(4 downto 0);
        key_out       : out std_logic_vector(79 downto 0)
    );
end entity;

architecture behavioral of key_schedule_80 is

    -- S-box dùng cho key schedule (cùng S-box v?i round function)
    component sbox
        port(
            data_in  : in  std_logic_vector(3 downto 0);
            data_out : out std_logic_vector(3 downto 0)
        );
    end component;

    signal rotated_key   : std_logic_vector(79 downto 0);
    signal after_sbox    : std_logic_vector(79 downto 0);
    signal after_counter : std_logic_vector(79 downto 0);

begin

    --------------------------------------------------------------
    -- 1) Rotate left 61 bit
    --------------------------------------------------------------
    -- PRESENT rotation:
    -- new_key = key_in(18 downto 0) & key_in(79 downto 19)

    rotated_key <= key_in(18 downto 0) & key_in(79 downto 19);


    --------------------------------------------------------------
    -- 2) S-box for MSB 4 bits (bits 79..76)
    --------------------------------------------------------------
    SBX: sbox
        port map(
            data_in  => rotated_key(79 downto 76),
            data_out => after_sbox(79 downto 76)
        );

    -- Các bit còn l?i gi? nguyên
    after_sbox(75 downto 0) <= rotated_key(75 downto 0);


    --------------------------------------------------------------
    -- 3) XOR round counter vào bit K[19..15]
    --------------------------------------------------------------
    after_counter(79 downto 20) <= after_sbox(79 downto 20);

    -- XOR 5 bit counter
    after_counter(19 downto 15) <=
         after_sbox(19 downto 15) xor round_counter;

    -- các bit còn l?i
    after_counter(14 downto 0) <= after_sbox(14 downto 0);


    --------------------------------------------------------------
    -- Output final subkey
    --------------------------------------------------------------
    key_out <= after_counter;

end architecture;
