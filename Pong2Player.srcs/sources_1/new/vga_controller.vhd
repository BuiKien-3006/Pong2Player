
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity vga_controller is
    Port (
        clk       : in  std_logic;
        reset     : in  std_logic;
        pixel_ce  : in  std_logic;

        hsync     : out std_logic;
        vsync     : out std_logic;
        video_on  : out std_logic;

        pixel_x   : out unsigned(9 downto 0);
        pixel_y   : out unsigned(9 downto 0);

        frame_tick : out std_logic
    );
end vga_controller;

architecture Behavioral of vga_controller is

    constant H_VISIBLE : integer := 640;
    constant H_FRONT   : integer := 16;
    constant H_SYNC    : integer := 96;
    constant H_BACK    : integer := 48;
    constant H_TOTAL   : integer := 800;

    constant V_VISIBLE : integer := 480;
    constant V_FRONT   : integer := 10;
    constant V_SYNC    : integer := 2;
    constant V_BACK    : integer := 33;
    constant V_TOTAL   : integer := 525;

    signal h_count : integer range 0 to H_TOTAL-1 := 0;
    signal v_count : integer range 0 to V_TOTAL-1 := 0;

begin

    process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                h_count <= 0;
                v_count <= 0;

            elsif pixel_ce = '1' then

                if h_count = H_TOTAL-1 then
                    h_count <= 0;

                    if v_count = V_TOTAL-1 then
                        v_count <= 0;
                    else
                        v_count <= v_count + 1;
                    end if;

                else
                    h_count <= h_count + 1;
                end if;

            end if;
        end if;
    end process;

    -- Horizontal synchronization
    hsync <= '0' when
        (h_count >= H_VISIBLE + H_FRONT and
         h_count < H_VISIBLE + H_FRONT + H_SYNC)
        else '1';

    -- Vertical synchronization
    vsync <= '0' when
        (v_count >= V_VISIBLE + V_FRONT and
         v_count < V_VISIBLE + V_FRONT + V_SYNC)
        else '1';

    -- Visible display region
    video_on <= '1' when
        (h_count < H_VISIBLE and v_count < V_VISIBLE)
        else '0';

    pixel_x <= to_unsigned(h_count, 10);
    pixel_y <= to_unsigned(v_count, 10);

    -- One pulse at the end of each frame
    frame_tick <= '1' when
        (pixel_ce = '1' and
         h_count = H_TOTAL-1 and
         v_count = V_TOTAL-1)
        else '0';

end Behavioral;
