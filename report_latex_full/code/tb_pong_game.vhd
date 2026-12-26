library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_pong_game is
end tb_pong_game;

architecture sim of tb_pong_game is

    signal clk        : std_logic := '0';
    signal reset      : std_logic := '1';
    signal frame_tick : std_logic := '0';

    signal sw1        : std_logic := '0';
    signal sw2        : std_logic := '0';

    signal ball_x     : unsigned(9 downto 0);
    signal ball_y     : unsigned(9 downto 0);

    signal paddle1_y  : unsigned(9 downto 0);
    signal paddle2_y  : unsigned(9 downto 0);

    signal score1     : unsigned(3 downto 0);
    signal score2     : unsigned(3 downto 0);
    signal winner     : std_logic_vector(1 downto 0);

begin

    clk <= not clk after 5 ns; -- 100 MHz

    DUT : entity work.pong_game
        port map (
            clk           => clk,
            reset         => reset,
            frame_tick    => frame_tick,

            sw1           => sw1,
            sw2           => sw2,

            ball_x_out    => ball_x,
            ball_y_out    => ball_y,

            paddle1_y_out => paddle1_y,
            paddle2_y_out => paddle2_y,

            score1_out    => score1,
            score2_out    => score2,
            winner_out    => winner
        );

    stimulus : process
        procedure step_frame is
        begin
            wait until falling_edge(clk);
            frame_tick <= '1';
            wait until falling_edge(clk);
            frame_tick <= '0';
            -- Cho du 4 nhip pipeline cap nhat xong
            for i in 1 to 4 loop
                wait until rising_edge(clk);
            end loop;
            wait for 1 ns;
        end procedure;

        variable scored : boolean := false;
    begin

        -- 1. Kiem tra Reset
        reset <= '1';
        sw1   <= '0';
        sw2   <= '0';
        wait for 25 ns;
        reset <= '0';
        wait until rising_edge(clk);
        wait for 1 ns;

        assert to_integer(ball_x) = 320
            report "Ball X reset error"
            severity failure;

        assert to_integer(ball_y) = 240
            report "Ball Y reset error"
            severity failure;

        assert to_integer(paddle1_y) = 205 and to_integer(paddle2_y) = 205
            report "Paddle reset error"
            severity failure;

        assert to_integer(score1) = 0 and to_integer(score2) = 0 and winner = "00"
            report "Score/Winner reset error"
            severity failure;

        report "PASS: Game reset";

        -- 2. Kiem tra 2 nguoi choi dieu khien bang 2 switch + bong di chuyen
        -- sw1 = '1' (P1 len: 205 -> 200), sw2 = '0' (P2 xuong: 205 -> 210)
        sw1 <= '1';
        sw2 <= '0';
        step_frame;

        assert to_integer(paddle1_y) = 200
            report "Player 1 movement error (expected 200, got " & integer'image(to_integer(paddle1_y)) & ")"
            severity failure;

        assert to_integer(paddle2_y) = 210
            report "Player 2 movement error (expected 210, got " & integer'image(to_integer(paddle2_y)) & ")"
            severity failure;

        assert to_integer(ball_x) = 324 and to_integer(ball_y) = 244
            report "Ball movement error (expected 324,244)"
            severity failure;

        report "PASS: Paddle 1 up, Paddle 2 down, Ball movement (+4,+4)";

        -- 3. Kiem tra ghi diem va thang tran (giu 2 thanh do o bien tren/duoi de bong lot qua)
        sw1 <= '1'; -- P1 ep sat len tren (y=0)
        sw2 <= '1'; -- P2 ep sat len tren (y=0)

        for f in 1 to 1000 loop
            step_frame;
            if to_integer(score1) > 0 or to_integer(score2) > 0 then
                scored := true;
            end if;
            exit when winner /= "00";
        end loop;

        assert scored
            report "ERROR: No score recorded within 1000 frames"
            severity failure;

        assert winner /= "00"
            report "ERROR: No winner reached 5 points within 1000 frames"
            severity failure;

        report "PASS: Scoring & Winner detection (score1=" &
               integer'image(to_integer(score1)) & ", score2=" &
               integer'image(to_integer(score2)) & ")";

        -- 4. Kiem tra bong dung yen sau khi co nguoi thang
        step_frame;
        assert to_integer(ball_x) = 320 and to_integer(ball_y) = 240
            report "ERROR: Ball moved after game finished"
            severity failure;

        report "PASS: Game freezes cleanly on win";
        report "PONG GAME TEST COMPLETED";

        wait;

    end process;

end sim;
