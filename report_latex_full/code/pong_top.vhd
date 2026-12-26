library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity pong_top is
    Port (
        clk100 : in std_logic;
        reset  : in std_logic;

        sw1    : in std_logic;
        sw2    : in std_logic;

        vga_r  : out std_logic_vector(3 downto 0);
        vga_g  : out std_logic_vector(3 downto 0);
        vga_b  : out std_logic_vector(3 downto 0);

        hsync  : out std_logic;
        vsync  : out std_logic
    );
end pong_top;

architecture Behavioral of pong_top is

    -- Bo dong bo 2-FF cho tin hieu vao tu cong tac vat ly (tranh metastability)
    signal reset_sync1, reset_sync2 : std_logic := '0';
    signal sw1_sync1,   sw1_sync2   : std_logic := '0';
    signal sw2_sync1,   sw2_sync2   : std_logic := '0';

    attribute ASYNC_REG : string;
    attribute ASYNC_REG of reset_sync1 : signal is "TRUE";
    attribute ASYNC_REG of reset_sync2 : signal is "TRUE";
    attribute ASYNC_REG of sw1_sync1   : signal is "TRUE";
    attribute ASYNC_REG of sw1_sync2   : signal is "TRUE";
    attribute ASYNC_REG of sw2_sync1   : signal is "TRUE";
    attribute ASYNC_REG of sw2_sync2   : signal is "TRUE";

    signal div_count  : unsigned(1 downto 0) := "00";
    signal pixel_ce   : std_logic;

    signal hsync_int  : std_logic;
    signal vsync_int  : std_logic;
    signal video_on   : std_logic;
    signal pixel_x    : unsigned(9 downto 0);
    signal pixel_y    : unsigned(9 downto 0);
    signal frame_tick : std_logic;

    signal ball_x     : unsigned(9 downto 0);
    signal ball_y     : unsigned(9 downto 0);

    signal paddle1_y  : unsigned(9 downto 0);
    signal paddle2_y  : unsigned(9 downto 0);

    signal score1     : unsigned(3 downto 0);
    signal score2     : unsigned(3 downto 0);
    signal winner     : std_logic_vector(1 downto 0);

    signal rgb_next   : std_logic_vector(2 downto 0);
    signal rgb_reg    : std_logic_vector(2 downto 0) := "000";
    signal hsync_reg  : std_logic := '1';
    signal vsync_reg  : std_logic := '1';

    -- Kieu bitmap 5x7 cho chu cai thong bao thang
    type glyph_t is array (0 to 6) of std_logic_vector(0 to 4);

    constant GLYPH_P : glyph_t := (
        "11110",
        "10001",
        "10001",
        "11110",
        "10000",
        "10000",
        "10000"
    );

    constant GLYPH_1 : glyph_t := (
        "00100",
        "01100",
        "00100",
        "00100",
        "00100",
        "00100",
        "01110"
    );

    constant GLYPH_2 : glyph_t := (
        "01110",
        "10001",
        "00001",
        "00110",
        "01000",
        "10000",
        "11111"
    );

    constant GLYPH_W : glyph_t := (
        "10001",
        "10001",
        "10001",
        "10101",
        "10101",
        "11011",
        "10001"
    );

    constant GLYPH_I : glyph_t := (
        "01110",
        "00100",
        "00100",
        "00100",
        "00100",
        "00100",
        "01110"
    );

    constant GLYPH_N : glyph_t := (
        "10001",
        "11001",
        "10101",
        "10011",
        "10001",
        "10001",
        "10001"
    );

    -- Ham kiem tra pixel thuoc chu so ty so 7 doan (24x40 px)
    function in_score_digit(px, py : unsigned(9 downto 0); ox, oy : integer; val : unsigned(3 downto 0)) return boolean is
        variable dx, dy : unsigned(9 downto 0);
        variable seg_a, seg_b, seg_c, seg_d, seg_e, seg_f, seg_g : boolean;
        variable on_a, on_b, on_c, on_d, on_e, on_f, on_g : boolean;
    begin
        if px < to_unsigned(ox, 10) or px >= to_unsigned(ox + 24, 10) or
           py < to_unsigned(oy, 10) or py >= to_unsigned(oy + 40, 10) then
            return false;
        end if;

        dx := px - to_unsigned(ox, 10);
        dy := py - to_unsigned(oy, 10);

        on_a := (dy < 5);
        on_b := (dx >= 19 and dy < 22);
        on_c := (dx >= 19 and dy >= 18);
        on_d := (dy >= 35);
        on_e := (dx < 5 and dy >= 18);
        on_f := (dx < 5 and dy < 22);
        on_g := (dy >= 18 and dy < 23);

        case to_integer(val) is
            when 0 => seg_a:=true;  seg_b:=true;  seg_c:=true;  seg_d:=true;  seg_e:=true;  seg_f:=true;  seg_g:=false;
            when 1 => seg_a:=false; seg_b:=true;  seg_c:=true;  seg_d:=false; seg_e:=false; seg_f:=false; seg_g:=false;
            when 2 => seg_a:=true;  seg_b:=true;  seg_c:=false; seg_d:=true;  seg_e:=true;  seg_f:=false; seg_g:=true;
            when 3 => seg_a:=true;  seg_b:=true;  seg_c:=true;  seg_d:=true;  seg_e:=false; seg_f:=false; seg_g:=true;
            when 4 => seg_a:=false; seg_b:=true;  seg_c:=true;  seg_d:=false; seg_e:=false; seg_f:=true;  seg_g:=true;
            when 5 => seg_a:=true;  seg_b:=false; seg_c:=true;  seg_d:=true;  seg_e:=false; seg_f:=true;  seg_g:=true;
            when others => seg_a:=false; seg_b:=false; seg_c:=false; seg_d:=false; seg_e:=false; seg_f:=false; seg_g:=false;
        end case;

        return (seg_a and on_a) or (seg_b and on_b) or (seg_c and on_c) or
               (seg_d and on_d) or (seg_e and on_e) or (seg_f and on_f) or (seg_g and on_g);
    end function;

    -- Ham kiem tra pixel thuoc ky tu 5x7 phong to 8 lan (40x56 px)
    -- Dung dich bit (chia 8) thay cho phep chia / 6 de tiet kiem toi da LUT
    function in_glyph(px, py : unsigned(9 downto 0); ox, oy : integer; g : glyph_t) return boolean is
        variable dx, dy : unsigned(9 downto 0);
        variable col    : integer range 0 to 4;
        variable row    : integer range 0 to 6;
    begin
        if px < to_unsigned(ox, 10) or px >= to_unsigned(ox + 40, 10) or
           py < to_unsigned(oy, 10) or py >= to_unsigned(oy + 56, 10) then
            return false;
        end if;
        dx  := px - to_unsigned(ox, 10);
        dy  := py - to_unsigned(oy, 10);
        col := to_integer(dx(5 downto 3)); -- dx / 8 (0..4)
        row := to_integer(dy(5 downto 3)); -- dy / 8 (0..6)
        return g(row)(col) = '1';
    end function;

begin

    -- Dong bo cac tin hieu vao tu cong tac theo clk100
    process(clk100)
    begin
        if rising_edge(clk100) then
            reset_sync1 <= reset;
            reset_sync2 <= reset_sync1;
            sw1_sync1   <= sw1;
            sw1_sync2   <= sw1_sync1;
            sw2_sync1   <= sw2;
            sw2_sync2   <= sw2_sync1;
        end if;
    end process;

    -- Chia xung 100 MHz xuong 25 MHz (clock enable)
    pixel_ce <= '1' when div_count = 3 else '0';

    process(clk100)
    begin
        if rising_edge(clk100) then
            if reset_sync2 = '1' then
                div_count <= "00";
            else
                div_count <= div_count + 1;
            end if;
        end if;
    end process;

    -- Khoi dieu khien dong bo VGA
    VGA_INST : entity work.vga_controller
        port map (
            clk        => clk100,
            reset      => reset_sync2,
            pixel_ce   => pixel_ce,
            hsync      => hsync_int,
            vsync      => vsync_int,
            video_on   => video_on,
            pixel_x    => pixel_x,
            pixel_y    => pixel_y,
            frame_tick => frame_tick
        );

    -- Khoi logic tro choi
    GAME_INST : entity work.pong_game
        port map (
            clk           => clk100,
            reset         => reset_sync2,
            frame_tick    => frame_tick,
            sw1           => sw1_sync2,
            sw2           => sw2_sync2,
            ball_x_out    => ball_x,
            ball_y_out    => ball_y,
            paddle1_y_out => paddle1_y,
            paddle2_y_out => paddle2_y,
            score1_out    => score1,
            score2_out    => score2,
            winner_out    => winner
        );

    -- Bo ket xuat do hoa Pixel Renderer
    process(video_on, pixel_x, pixel_y, paddle1_y, paddle2_y, ball_x, ball_y, score1, score2, winner)
        variable in_win_text : boolean;
    begin
        rgb_next <= "000";

        if video_on = '1' then

            -- 1. Hien thi bang thong bao "P1 WIN" hoac "P2 WIN" khi co nguoi cham 5 diem
            if winner /= "00" and pixel_x >= 176 and pixel_x < 464 and pixel_y >= 196 and pixel_y < 284 then
                in_win_text := in_glyph(pixel_x, pixel_y, 196, 212, GLYPH_P) or
                               in_glyph(pixel_x, pixel_y, 308, 212, GLYPH_W) or
                               in_glyph(pixel_x, pixel_y, 356, 212, GLYPH_I) or
                               in_glyph(pixel_x, pixel_y, 404, 212, GLYPH_N);

                if winner = "01" then
                    in_win_text := in_win_text or in_glyph(pixel_x, pixel_y, 244, 212, GLYPH_1);
                else
                    in_win_text := in_win_text or in_glyph(pixel_x, pixel_y, 244, 212, GLYPH_2);
                end if;

                -- Vien khung vang bao quanh bang thong bao
                if pixel_x < 180 or pixel_x >= 460 or pixel_y < 200 or pixel_y >= 280 then
                    rgb_next <= "110"; -- Vang
                elsif in_win_text then
                    if winner = "01" then
                        rgb_next <= "100"; -- Chu do cho P1 WIN
                    else
                        rgb_next <= "011"; -- Chu xanh lo cho P2 WIN
                    end if;
                else
                    rgb_next <= "000"; -- Nen den ben trong khung de chu ro net
                end if;

            -- 2. Hai thanh do trang
            elsif (pixel_x >= 30 and pixel_x < 40 and pixel_y >= paddle1_y and pixel_y < paddle1_y + 70) or
                  (pixel_x >= 600 and pixel_x < 610 and pixel_y >= paddle2_y and pixel_y < paddle2_y + 70) then
                rgb_next <= "111";

            -- 3. Qua bong (an bong khi tran dau da ket thuc)
            elsif winner = "00" and
                  pixel_x >= ball_x and pixel_x < ball_x + 10 and
                  pixel_y >= ball_y and pixel_y < ball_y + 10 then
                rgb_next <= "111";

            -- 4. Ty so Nguoi choi 1 (chu so lon ben trai vach giua san)
            elsif in_score_digit(pixel_x, pixel_y, 250, 20, score1) then
                rgb_next <= "100"; -- Do

            -- 5. Ty so Nguoi choi 2 (chu so lon ben phai vach giua san)
            elsif in_score_digit(pixel_x, pixel_y, 366, 20, score2) then
                rgb_next <= "011"; -- Xanh lo

            -- 6. Vach giua san net dut (chu ky 32 px: 16 bat / 16 tat, khong dung phep mod)
            elsif pixel_x >= 319 and pixel_x <= 320 and pixel_y(4) = '0' then
                rgb_next <= "010"; -- Xanh la

            end if;
        end if;
    end process;

    -- Chot tin hieu dau ra VGA qua Flip-Flop de dong bo va chong nhieu (glitch-free)
    process(clk100)
    begin
        if rising_edge(clk100) then
            if reset_sync2 = '1' then
                rgb_reg   <= "000";
                hsync_reg <= '1';
                vsync_reg <= '1';
            else
                rgb_reg   <= rgb_next;
                hsync_reg <= hsync_int;
                vsync_reg <= vsync_int;
            end if;
        end if;
    end process;

    -- Xuat du 4 bit moi kenh mau cho Digilent Pmod VGA (100% do sang)
    vga_r <= (others => rgb_reg(2));
    vga_g <= (others => rgb_reg(1));
    vga_b <= (others => rgb_reg(0));
    hsync <= hsync_reg;
    vsync <= vsync_reg;

end Behavioral;
