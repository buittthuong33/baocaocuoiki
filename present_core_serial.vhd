library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity present_core_serial is
    port(
        clk        : in  std_logic;
        rst        : in  std_logic; -- active LOW
        start      : in  std_logic;
        plaintext  : in  std_logic_vector(63 downto 0);
        key_in     : in  std_logic_vector(79 downto 0);
        ciphertext : out std_logic_vector(63 downto 0);
        done       : out std_logic
    );
end present_core_serial;

architecture rtl of present_core_serial is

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

    type state_type is (IDLE, ROUND, FINAL, DONE_STATE);
    signal state : state_type;

    signal data_reg  : std_logic_vector(63 downto 0);
    signal key_reg   : std_logic_vector(79 downto 0);
    signal round_cnt : unsigned(4 downto 0);

    signal ark_out   : std_logic_vector(63 downto 0);
    signal sbox_out  : std_logic_vector(63 downto 0);
    signal perm_out  : std_logic_vector(63 downto 0);
    signal next_key  : std_logic_vector(79 downto 0);

    signal ct_reg    : std_logic_vector(63 downto 0);
    signal done_reg  : std_logic;

begin

    ------------------------------------------------------------------
    -- COMBINATIONAL ROUND LOGIC
    ------------------------------------------------------------------
    ark_out <= data_reg xor key_reg(79 downto 16);

    SL : sub_layer
        port map(
            data_in  => ark_out,
            data_out => sbox_out
        );

    PL : perm_layer
        port map(
            data_in  => sbox_out,
            data_out => perm_out
        );

    KS : key_schedule_80
        port map(
            key_in        => key_reg,
            round_counter => std_logic_vector(round_cnt),
            key_out       => next_key
        );

    ------------------------------------------------------------------
    -- FSM (FIX: GI? DONE='1' CHO ??N KHI START='0')
    ------------------------------------------------------------------
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '0' then
                state     <= IDLE;
                round_cnt <= (others => '0');
                data_reg  <= (others => '0');
                key_reg   <= (others => '0');
                ct_reg    <= (others => '0');
                done_reg  <= '0';

            else
                case state is
--------------------------------------------------
                    when IDLE =>
                        done_reg <= '0';
                        
                        if start = '1' then
                            data_reg  <= plaintext;
                            key_reg   <= key_in;
                            round_cnt <= to_unsigned(1, 5);
                            state     <= ROUND;
                        end if;

                    --------------------------------------------------
                    when ROUND =>
                        -- Th?c hi?n vòng i (i = 1..31)
                        -- AddRoundKey + S-box + P-layer
                        data_reg <= perm_out;
                        key_reg  <= next_key;

                        if round_cnt = 31 then
                            state <= FINAL;
                        else
                            round_cnt <= round_cnt + 1;
                        end if;

                    --------------------------------------------------
                    when FINAL =>
                        -- Vòng 32: ch? AddRoundKey
                        ct_reg   <= data_reg xor key_reg(79 downto 16);
                        done_reg <= '1';
                        state    <= DONE_STATE;

                    --------------------------------------------------
                    when DONE_STATE =>
                        -- ? FIX: GI? done='1' và ciphertext
                        -- Ch? start v? '0' ?? quay l?i IDLE
                        if start = '0' then
                            done_reg <= '0';
                            state    <= IDLE;
                        end if;

                end case;
            end if;
        end if;
    end process;

    ------------------------------------------------------------------
    -- OUTPUT
    ------------------------------------------------------------------
    ciphertext <= ct_reg;
    done       <= done_reg;

end rtl;