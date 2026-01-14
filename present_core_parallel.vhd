library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity present_core_parallel is
    port(
        plaintext  : in  std_logic_vector(63 downto 0);
        key_in     : in  std_logic_vector(79 downto 0);
        ciphertext : out std_logic_vector(63 downto 0)
    );
end present_core_parallel;

architecture rtl of present_core_parallel is

    component sub_layer
        port(
            data_in  : in  std_logic_vector(63 downto 0);
            data_out : out std_logic_vector(63 downto 0)
        );
    end component;

    component perm_layer
        port(
            data_in  : in  std_logic_vector(63 downto 0);
            data_out : out std_logic_vector(63 downto 0)
        );
    end component;

    component key_schedule_80
        port(
            key_in        : in  std_logic_vector(79 downto 0);
            round_counter : in  std_logic_vector(4 downto 0);
            key_out       : out std_logic_vector(79 downto 0)
        );
    end component;

    -- 31 rounds + final state
    type state_array is array (0 to 31) of std_logic_vector(63 downto 0);
    type key_array   is array (1 to 32) of std_logic_vector(79 downto 0);

    signal s : state_array;
    signal k : key_array;

    signal ark_out  : state_array;
    signal sbox_out : state_array;
    signal perm_out : state_array;

begin

    ----------------------------------------------------------
    -- Initial state
    ----------------------------------------------------------
    s(0) <= plaintext;
    k(1) <= key_in;

    ----------------------------------------------------------
    -- Rounds 1 to 31
    ----------------------------------------------------------
    GEN_ROUNDS : for i in 1 to 31 generate

        -- AddRoundKey
        ark_out(i) <= s(i-1) xor k(i)(79 downto 16);

        -- S-box layer
        SL : sub_layer
            port map(
                data_in  => ark_out(i),
                data_out => sbox_out(i)
            );

        -- Permutation layer
        PL : perm_layer
            port map(
                data_in  => sbox_out(i),
                data_out => perm_out(i)
            );

        -- Next state
        s(i) <= perm_out(i);

        -- Key schedule
        KS : key_schedule_80
            port map(
                key_in        => k(i),
                round_counter => std_logic_vector(to_unsigned(i, 5)),
                key_out       => k(i+1)
            );

    end generate;

    ----------------------------------------------------------
    -- Final AddRoundKey (Round 32)
    ----------------------------------------------------------
    ciphertext <= s(31) xor k(32)(79 downto 16);

end rtl;
