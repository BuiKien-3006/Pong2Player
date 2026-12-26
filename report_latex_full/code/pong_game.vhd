library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity pong_game is
    Port (
        clk        : in std_logic;
        reset      : in std_logic;
        frame_tick : in std_logic;

        sw1        : in std_logic; -- '1': Len, '0': Xuong (Nguoi choi 1)
        sw2        : in std_logic; -- '1': Len, '0': Xuong (Nguoi choi 2)

        ball_x_out    : out unsigned(9 downto 0);
        ball_y_out    : out unsigned(9 downto 0);

        paddle1_y_out : out unsigned(9 downto 0);
        paddle2_y_out : out unsigned(9 downto 0);

        score1_out    : out unsigned(3 downto 0);
        score2_out    : out unsigned(3 downto 0);
        winner_out    : out std_logic_vector(1 downto 0) -- "00": Dang choi, "01": P1 thang, "10": P2 thang
    );
end pong_game;

architecture Behavioral of pong_game is

    constant BALL_SIZE : integer := 10;
    constant PADDLE_W  : integer := 10;
    constant PADDLE_H  : integer := 70;
    constant MAX_SCORE : integer := 5;

    constant LEFT_X    : integer := 30;
    constant RIGHT_X   : integer := 600;

    signal ball_x    : unsigned(9 downto 0) := to_unsigned(320, 10);
    signal ball_y    : unsigned(9 downto 0) := to_unsigned(240, 10);

    signal paddle1_y : unsigned(9 downto 0) := to_unsigned(205, 10);
    signal paddle2_y : unsigned(9 downto 0) := to_unsigned(205, 10);

    signal ball_dx_right : std_logic := '1'; -- '1': sang phai (+4), '0': sang trai (-4)
    signal ball_dy_down  : std_logic := '1'; -- '1': di xuong (+4), '0': di len (-4)

    signal score1 : unsigned(3 downto 0) := (others => '0');
    signal score2 : unsigned(3 downto 0) := (others => '0');
    signal winner : std_logic_vector(1 downto 0) := "00";

    -- Pipeline 4 nhip clock (40 ns) de cat duong toi han, dat Fmax cao (>150 MHz)
    signal tick_s1 : std_logic := '0';
    signal tick_s2 : std_logic := '0';
    signal tick_s3 : std_logic := '0';

    signal nx_s1   : signed(10 downto 0)   := to_signed(320, 11);
    signal ny_s1   : signed(10 downto 0)   := to_signed(240, 11);
    signal nx_s2   : signed(10 downto 0)   := to_signed(320, 11);
    signal ny_s2   : unsigned(9 downto 0)  := to_unsigned(240, 10);
    signal nx_s3   : signed(10 downto 0)   := to_signed(320, 11);

begin

    process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                ball_x        <= to_unsigned(320, 10);
                ball_y        <= to_unsigned(240, 10);

                paddle1_y     <= to_unsigned(205, 10);
                paddle2_y     <= to_unsigned(205, 10);

                ball_dx_right <= '1';
                ball_dy_down  <= '1';

                score1        <= (others => '0');
                score2        <= (others => '0');
                winner        <= "00";

                tick_s1       <= '0';
                tick_s2       <= '0';
                tick_s3       <= '0';

                nx_s1         <= to_signed(320, 11);
                ny_s1         <= to_signed(240, 11);
                nx_s2         <= to_signed(320, 11);
                ny_s2         <= to_unsigned(240, 10);
                nx_s3         <= to_signed(320, 11);

            else
                tick_s1 <= frame_tick;
                tick_s2 <= tick_s1;
                tick_s3 <= tick_s2;

                -- Buoc 1 (tai frame_tick): Cap nhat 2 thanh do + tinh toa do bong tiep theo
                if frame_tick = '1' and winner = "00" then
                    if sw1 = '1' then
                        if paddle1_y > to_unsigned(5, 10) then
                            paddle1_y <= paddle1_y - 5;
                        else
                            paddle1_y <= (others => '0');
                        end if;
                    else
                        if paddle1_y < to_unsigned(405, 10) then
                            paddle1_y <= paddle1_y + 5;
                        else
                            paddle1_y <= to_unsigned(410, 10);
                        end if;
                    end if;

                    if sw2 = '1' then
                        if paddle2_y > to_unsigned(5, 10) then
                            paddle2_y <= paddle2_y - 5;
                        else
                            paddle2_y <= (others => '0');
                        end if;
                    else
                        if paddle2_y < to_unsigned(405, 10) then
                            paddle2_y <= paddle2_y + 5;
                        else
                            paddle2_y <= to_unsigned(410, 10);
                        end if;
                    end if;

                    if ball_dx_right = '1' then
                        nx_s1 <= signed('0' & ball_x) + 4;
                    else
                        nx_s1 <= signed('0' & ball_x) - 4;
                    end if;

                    if ball_dy_down = '1' then
                        ny_s1 <= signed('0' & ball_y) + 4;
                    else
                        ny_s1 <= signed('0' & ball_y) - 4;
                    end if;
                end if;

                -- Buoc 2 (tre 1 clock): Va cham bien tren va bien duoi
                if tick_s1 = '1' and winner = "00" then
                    nx_s2 <= nx_s1;

                    if ny_s1 <= to_signed(0, 11) then
                        ny_s2        <= (others => '0');
                        ball_dy_down <= '1';
                    elsif ny_s1 >= to_signed(470, 11) then
                        ny_s2        <= to_unsigned(470, 10);
                        ball_dy_down <= '0';
                    else
                        ny_s2        <= unsigned(ny_s1(9 downto 0));
                    end if;
                end if;

                -- Buoc 3 (tre 2 clock): Va cham 2 thanh do
                if tick_s2 = '1' and winner = "00" then
                    -- Va cham thanh do trai
                    if ball_dx_right = '0' and
                       nx_s2 <= to_signed(LEFT_X + PADDLE_W, 11) and
                       nx_s2 >= to_signed(LEFT_X, 11) and
                       ny_s2 + BALL_SIZE >= paddle1_y and
                       ny_s2 <= paddle1_y + PADDLE_H then
                        ball_dx_right <= '1';
                        nx_s3         <= to_signed(LEFT_X + PADDLE_W + 1, 11);

                    -- Va cham thanh do phai
                    elsif ball_dx_right = '1' and
                          nx_s2 + BALL_SIZE >= to_signed(RIGHT_X, 11) and
                          nx_s2 <= to_signed(RIGHT_X + PADDLE_W, 11) and
                          ny_s2 + BALL_SIZE >= paddle2_y and
                          ny_s2 <= paddle2_y + PADDLE_H then
                        ball_dx_right <= '0';
                        nx_s3         <= to_signed(RIGHT_X - BALL_SIZE - 1, 11);

                    else
                        nx_s3         <= nx_s2;
                    end if;
                end if;

                -- Buoc 4 (tre 3 clock): Kiem tra ghi diem va cap nhat toa do bong
                if tick_s3 = '1' and winner = "00" then
                    -- Nguoi choi 2 ghi diem
                    if nx_s3 < to_signed(0, 11) then
                        if score2 >= to_unsigned(MAX_SCORE - 1, 4) then
                            score2 <= to_unsigned(MAX_SCORE, 4);
                            winner <= "10";
                        else
                            score2 <= score2 + 1;
                        end if;
                        ball_x        <= to_unsigned(320, 10);
                        ball_y        <= to_unsigned(240, 10);
                        ball_dx_right <= '1';
                        ball_dy_down  <= '1';

                    -- Nguoi choi 1 ghi diem
                    elsif nx_s3 > to_signed(630, 11) then
                        if score1 >= to_unsigned(MAX_SCORE - 1, 4) then
                            score1 <= to_unsigned(MAX_SCORE, 4);
                            winner <= "01";
                        else
                            score1 <= score1 + 1;
                        end if;
                        ball_x        <= to_unsigned(320, 10);
                        ball_y        <= to_unsigned(240, 10);
                        ball_dx_right <= '0';
                        ball_dy_down  <= '0';

                    else
                        ball_x <= unsigned(nx_s3(9 downto 0));
                        ball_y <= ny_s2;
                    end if;
                end if;
            end if;
        end if;
    end process;

    ball_x_out    <= ball_x;
    ball_y_out    <= ball_y;
    paddle1_y_out <= paddle1_y;
    paddle2_y_out <= paddle2_y;
    score1_out    <= score1;
    score2_out    <= score2;
    winner_out    <= winner;

end Behavioral;
