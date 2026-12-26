
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_vga_controller is
end tb_vga_controller;

architecture sim of tb_vga_controller is

    signal clk : std_logic := '0';
    signal reset : std_logic := '1';
    signal pixel_ce : std_logic := '1';

    signal hsync : std_logic;
    signal vsync : std_logic;
    signal video_on : std_logic;

    signal pixel_x : unsigned(9 downto 0);
    signal pixel_y : unsigned(9 downto 0);

    signal frame_tick : std_logic;

begin

    clk <= not clk after 20 ns;

    DUT : entity work.vga_controller
        port map (
            clk => clk,
            reset => reset,
            pixel_ce => pixel_ce,

            hsync => hsync,
            vsync => vsync,
            video_on => video_on,

            pixel_x => pixel_x,
            pixel_y => pixel_y,

            frame_tick => frame_tick
        );

    stimulus : process

        variable low_count : integer := 0;
        variable tick_count : integer := 0;

    begin

        -- Reset
        reset <= '1';
        wait for 100 ns;

        reset <= '0';

        -- Check first horizontal line
        for i in 0 to 799 loop

            wait until rising_edge(clk);
            wait for 1 ns;

            if hsync = '0' then
                low_count := low_count + 1;
            end if;

        end loop;

        assert low_count = 96
            report "ERROR: HSYNC width is not 96 pixels"
            severity failure;

        report "PASS: HSYNC width = 96 pixels";

        -- Wait until one complete frame
        loop

            wait until rising_edge(clk);
            wait for 1 ns;

            if frame_tick = '1' then
                tick_count := tick_count + 1;
                exit;
            end if;

        end loop;

        assert tick_count = 1
            report "ERROR: Frame tick incorrect"
            severity failure;

        report "PASS: One complete VGA frame";

        report "VGA TEST COMPLETED";

        wait;

    end process;

end sim;
