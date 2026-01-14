library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity present_parallel_wrapper is
    port (
        clk        : in  std_logic;
        rst        : in  std_logic;
        start      : in  std_logic;
        plaintext  : in  std_logic_vector(63 downto 0);
        key_in     : in  std_logic_vector(79 downto 0);
        ciphertext : out std_logic_vector(63 downto 0);
        done       : out std_logic
    );
end entity;

architecture rtl of present_parallel_wrapper is

    type state_type is (IDLE, COMPUTE, DONE_STATE);
    signal state : state_type;

    signal cipher_comb : std_logic_vector(63 downto 0);
    signal cipher_reg  : std_logic_vector(63 downto 0);
    signal pt_reg      : std_logic_vector(63 downto 0);
    signal key_reg     : std_logic_vector(79 downto 0);

    -- start edge detection
    signal start_prev  : std_logic := '0';
    signal start_edge  : std_logic;

begin

    ----------------------------------------------------------------
    -- PRESENT PARALLEL CORE
    ----------------------------------------------------------------
    present_core_inst : entity work.present_core_parallel
        port map (
            plaintext  => pt_reg,
            key_in     => key_reg,
            ciphertext => cipher_comb
        );

    ----------------------------------------------------------------
    -- Detect rising edge of start
    ----------------------------------------------------------------
    start_edge <= '1' when (start = '1' and start_prev = '0') else '0';

    ----------------------------------------------------------------
    -- FSM + registers
    ----------------------------------------------------------------
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '0' then   -- active low reset
                state      <= IDLE;
                pt_reg     <= (others => '0');
                key_reg    <= (others => '0');
                cipher_reg <= (others => '0');
                done       <= '0';
                start_prev <= '0';

            else
                start_prev <= start;

                case state is
                    when IDLE =>
                        done <= '0';
                        if start_edge = '1' then
                            pt_reg  <= plaintext;
                            key_reg <= key_in;
                            state   <= COMPUTE;
                        end if;

                    when COMPUTE =>
                        cipher_reg <= cipher_comb;
                        state      <= DONE_STATE;

                    when DONE_STATE =>
                        done  <= '1';
                        state <= IDLE;   -- t? ??ng s?n sàng cho l?nh ti?p theo

                end case;
            end if;
        end if;
    end process;

    ciphertext <= cipher_reg;

end architecture;