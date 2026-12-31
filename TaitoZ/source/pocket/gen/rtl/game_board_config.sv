import system_consts::*;

// What is different between the Taito Z boards.
//
// S.C.I. was measured, and most of Double Axle, see docs/discoveries.md. Racing Beat is taken to be the same as
// Double Axle. The others are from MAME (taito_z.cpp), so their wait states, mirrors, and what happens at
// addresses without anything are guesses. The CPUs are at 12 MHz, but at 16 MHz on Double Axle and Racing Beat.
//
// An address is { bits 23 to 12, mask }.

module game_board_config(
    input           clk,
    input  game_t   game,

    output hw_cfg_t cfg
);

hw_cfg_t c;

always_comb begin
    c = '0;

    c.main = { {14{NOT_THERE}}, 16'h0001 };
    c.sub = { {14{NOT_THERE}}, 16'h0001 };
    c.vblank_level = 3'd4;
    c.road_bank = 2'd3;

    case(game)
    GAME_CONTCIRC: begin
        // TC0040IOC, TC0110PCR. I/O and sound are on the sub CPU, the road on the main CPU
        c.main.rom       = {12'h000, 12'hfc0}; // 000000-03ffff
        c.main.work      = {12'h080, 12'hffc}; // 080000-083fff
        c.main.shared    = {12'h084, 12'hffc}; // 084000-087fff
        c.main.ctrl      = {12'h090, 12'hff0}; // 090000-09ffff
        c.main.color     = {12'h100, 12'hfc0}; // 100000-13ffff
        c.main.screen    = {12'h200, 12'hfc0}; // 200000-23ffff
        c.main.road      = {12'h300, 12'hfe0}; // 300000-31ffff
        c.main.obj       = {12'h400, 12'hff8}; // 400000-407fff
        c.main.open      = 16'h0001;

        c.sub.rom        = {12'h000, 12'hfc0}; // 000000-03ffff
        c.sub.work       = {12'h080, 12'hffc}; // 080000-083fff
        c.sub.shared     = {12'h084, 12'hffc}; // 084000-087fff
        c.sub.io         = {12'h100, 12'hfc0}; // 100000-13ffff
        c.sub.sound      = {12'h200, 12'hfc0}; // 200000-23ffff
        c.sub.open       = 16'h0007;

        c.sub_always_runs = 1'd1;
        c.ctrl_sound_reset = 1'd1;
        c.vblank_level = 3'd6;
        c.io_port = 1'd1;
        c.io_coin_high = 1'd1;
        c.io_steer_8 = 1'd1;
        c.palette_110pcr = 1'd1;
        c.color_xrgb = 1'd1;
        c.road_alt_colors = 1'd1;
        c.road_bank_ctrl = 1'd1;
        c.lines_224 = 1'd1;
    end

    GAME_CHASEHQ: begin
        // TC0040IOC, TC0110PCR. e00000 is the motor board
        c.main.rom       = {12'h000, 12'hf80}; // 000000-07ffff
        c.main.work      = {12'h100, 12'hff8}; // 100000-107fff
        c.main.shared    = {12'h108, 12'hff8}; // 108000-10ffff
        c.main.io        = {12'h400, 12'hfc0}; // 400000-43ffff
        c.main.ctrl      = {12'h800, 12'hfe0}; // 800000-81ffff
        c.main.sound     = {12'h820, 12'hfe0}; // 820000-83ffff
        c.main.color     = {12'ha00, 12'hfc0}; // a00000-a3ffff
        c.main.screen    = {12'hc00, 12'hfc0}; // c00000-c3ffff
        c.main.obj       = {12'hd00, 12'hff8}; // d00000-d07fff
        c.main.open      = 16'h4111;

        c.sub.rom        = {12'h000, 12'hfc0}; // 000000-03ffff
        c.sub.work       = {12'h100, 12'hff8}; // 100000-107fff
        c.sub.shared     = {12'h108, 12'hff8}; // 108000-10ffff
        c.sub.road       = {12'h800, 12'hfe0}; // 800000-81ffff
        c.sub.open       = 16'h0001;

        c.sub_rom_128k = 1'd1;
        c.io_port = 1'd1;
        c.io_coin_high = 1'd1;
        c.palette_110pcr = 1'd1;
    end

    GAME_ENFORCE: begin
        // TC0040IOC, TC0110PCR. I/O and sound are on the sub CPU, the road on the main CPU
        c.main.rom       = {12'h000, 12'hfc0}; // 000000-03ffff
        c.main.work      = {12'h100, 12'hffc}; // 100000-103fff
        c.main.shared    = {12'h104, 12'hffc}; // 104000-107fff
        c.main.ctrl      = {12'h200, 12'hfc0}; // 200000-23ffff
        c.main.obj       = {12'h300, 12'hff8}; // 300000-307fff
        c.main.road      = {12'h400, 12'hfe0}; // 400000-41ffff
        c.main.color     = {12'h500, 12'hfc0}; // 500000-53ffff
        c.main.screen    = {12'h600, 12'hfc0}; // 600000-63ffff
        c.main.open      = 16'h0005;

        c.sub.rom        = {12'h000, 12'hfc0}; // 000000-03ffff
        c.sub.work       = {12'h100, 12'hffc}; // 100000-103fff
        c.sub.shared     = {12'h104, 12'hffc}; // 104000-107fff
        c.sub.sound      = {12'h200, 12'hfc0}; // 200000-23ffff
        c.sub.io         = {12'h300, 12'hfc0}; // 300000-33ffff
        c.sub.open       = 16'h000d;

        c.sub_always_runs = 1'd1;
        c.ctrl_sound_reset = 1'd1;
        c.vblank_level = 3'd6;
        c.io_port = 1'd1;
        c.io_coin_high = 1'd1;
        c.io_steer_8 = 1'd1;
        c.palette_110pcr = 1'd1;
        c.color_xrgb = 1'd1;
        c.road_alt_colors = 1'd1;
        c.road_bank_ctrl = 1'd1;
        c.lines_224 = 1'd1;
    end

    GAME_BSHARK: begin
        // TC0220IOC, TC0260DAR. No sound CPU, the sub CPU has the YM2610. 800000 is an ADC
        c.main.rom       = {12'h000, 12'hf80}; // 000000-07ffff
        c.main.work      = {12'h100, 12'hff0}; // 100000-10ffff
        c.main.shared    = {12'h110, 12'hffc}; // 110000-113fff
        c.main.io        = {12'h400, 12'hfc0}; // 400000-43ffff
        c.main.ctrl      = {12'h600, 12'hfc0}; // 600000-63ffff
        c.main.adc       = {12'h800, 12'hfc0}; // 800000-83ffff
        c.main.color     = {12'ha00, 12'hfc0}; // a00000-a3ffff
        c.main.obj       = {12'hc00, 12'hff8}; // c00000-c07fff
        c.main.screen    = {12'hd00, 12'hfc0}; // d00000-d3ffff
        c.main.open      = 16'h0151;

        c.sub.rom        = {12'h000, 12'hf80}; // 000000-07ffff
        c.sub.work       = {12'h108, 12'hffc}; // 108000-10bfff
        c.sub.shared     = {12'h110, 12'hffc}; // 110000-113fff
        c.sub.volume     = {12'h400, 12'hfc0}; // 400000-43ffff
        c.sub.ym         = {12'h600, 12'hfc0}; // 600000-63ffff
        c.sub.road       = {12'h800, 12'hfe0}; // 800000-81ffff
        c.sub.open       = 16'h0051;

        c.work_64k = 1'd1;
        c.io_shooter = 1'd1;
        c.mirror = 1'd1;

        // Two frames for a list would be too slow for the game. That it is one was not measured
        c.obj_mso = 1'd1;
        c.obj_60hz = 1'd1;
        c.obj_y = 5'd7;
    end

    GAME_SCI: begin
        // TC0220IOC, TC0260DAR. This one is from the PALs of the board
        c.main.rom       = {12'h000, 12'hf80}; // 000000-07ffff
        c.main.work      = {12'h100, 12'hff8}; // 100000-107fff
        c.main.shared    = {12'h108, 12'hff8}; // 108000-10ffff
        c.main.io        = {12'h200, 12'hfc0}; // 200000-23ffff
        c.main.ctrl      = {12'h400, 12'hfe0}; // 400000-41ffff
        c.main.sound     = {12'h420, 12'hfe0}; // 420000-43ffff
        c.main.color     = {12'h800, 12'hfc0}; // 800000-83ffff
        c.main.screen    = {12'ha00, 12'hfc0}; // a00000-a3ffff
        c.main.obj       = {12'hc00, 12'hff8}; // c00000-c07fff
        c.main.obj_ctrl  = {12'hc08, 12'hff8}; // c08000-c0ffff
        c.main.open      = 16'h0015;

        c.sub.rom        = {12'h000, 12'hfc0}; // 000000-03ffff
        c.sub.work       = {12'h200, 12'hff8}; // 200000-207fff
        c.sub.shared     = {12'h208, 12'hff8}; // 208000-20ffff
        c.sub.road       = {12'ha00, 12'hfe0}; // a00000-a1ffff
        c.sub.open       = 16'h0001;

        c.sub_rom_128k = 1'd1;
        c.obj_level6 = 1'd1;

        c.obj_mso = 1'd1;
        c.obj_y = 5'd9;
    end

    GAME_NIGHTSTR: begin
        // TC0220IOC, TC0110PCR. e00000 is the motor board and e40000 an ADC
        c.main.rom       = {12'h000, 12'hf80}; // 000000-07ffff
        c.main.work      = {12'h100, 12'hff0}; // 100000-10ffff
        c.main.shared    = {12'h110, 12'hffc}; // 110000-113fff
        c.main.io        = {12'h400, 12'hfc0}; // 400000-43ffff
        c.main.ctrl      = {12'h800, 12'hfe0}; // 800000-81ffff
        c.main.sound     = {12'h820, 12'hfe0}; // 820000-83ffff
        c.main.color     = {12'ha00, 12'hfc0}; // a00000-a3ffff
        c.main.screen    = {12'hc00, 12'hfc0}; // c00000-c3ffff
        c.main.obj       = {12'hd00, 12'hff8}; // d00000-d07fff
        c.main.open      = 16'h4111;

        c.sub.rom        = {12'h000, 12'hfc0}; // 000000-03ffff
        c.sub.work       = {12'h100, 12'hffc}; // 100000-103fff
        c.sub.shared     = {12'h104, 12'hffc}; // 104000-107fff
        c.sub.road       = {12'h800, 12'hfe0}; // 800000-81ffff
        c.sub.open       = 16'h0001;

        c.work_64k = 1'd1;
        c.palette_110pcr = 1'd1;
    end

    GAME_AQUAJACK: begin
        // TC0220IOC, TC0110PCR. I/O and sound are on the sub CPU, the road on the main CPU
        c.main.rom       = {12'h000, 12'hfc0}; // 000000-03ffff
        c.main.work      = {12'h100, 12'hffc}; // 100000-103fff
        c.main.shared    = {12'h104, 12'hffc}; // 104000-107fff
        c.main.ctrl      = {12'h200, 12'hfc0}; // 200000-23ffff
        c.main.color     = {12'h300, 12'hfc0}; // 300000-33ffff
        c.main.road      = {12'h800, 12'hfe0}; // 800000-81ffff
        c.main.screen    = {12'ha00, 12'hfc0}; // a00000-a3ffff
        c.main.obj       = {12'hc40, 12'hff8}; // c40000-c47fff
        c.main.open      = 16'h0005;

        c.sub.rom        = {12'h000, 12'hfc0}; // 000000-03ffff
        c.sub.work       = {12'h100, 12'hffc}; // 100000-103fff
        c.sub.shared     = {12'h104, 12'hffc}; // 104000-107fff
        c.sub.io         = {12'h200, 12'hfc0}; // 200000-23ffff
        c.sub.sound      = {12'h300, 12'hfc0}; // 300000-33ffff
        c.sub.open       = 16'h030d;

        c.palette_110pcr = 1'd1;
        c.road_alt_colors = 1'd1;
        c.road_bank = 2'd0;
    end

    GAME_SPACEGUN: begin
        // TC0510NIO, TC0110PCR. No road, control register or sound CPU, the sub CPU has the YM2610.
        // f00000 is an ADC
        c.main.rom       = {12'h000, 12'hf80}; // 000000-07ffff
        c.main.work      = {12'h30c, 12'hffc}; // 30c000-30ffff
        c.main.shared    = {12'h310, 12'hff0}; // 310000-31ffff
        c.main.obj       = {12'h500, 12'hff8}; // 500000-507fff
        c.main.screen    = {12'h900, 12'hfc0}; // 900000-93ffff
        c.main.color     = {12'hb00, 12'hfc0}; // b00000-b3ffff
        c.main.open      = 16'h0001;

        c.sub.rom        = {12'h000, 12'hfc0}; // 000000-03ffff
        c.sub.work       = {12'h20c, 12'hffc}; // 20c000-20ffff
        c.sub.shared     = {12'h210, 12'hff0}; // 210000-21ffff
        c.sub.io         = {12'h800, 12'hfc0}; // 800000-83ffff
        c.sub.ym         = {12'hc00, 12'hfe0}; // c00000-c1ffff
        c.sub.open       = 16'hd101;

        c.shared_64k = 1'd1;
        c.sub_always_runs = 1'd1;
        c.palette_110pcr = 1'd1;
        c.color_xrgb = 1'd1;
        c.no_road = 1'd1;
    end

    GAME_DBLAXLE: begin
        // TC0510NIO, TC0260DAR, TC0480SCP. 500000 of the sub CPU is for the network
        c.main.rom       = {12'h000, 12'hf80}; // 000000-07ffff
        c.main.work      = {12'h200, 12'hff8}; // 200000-207fff
        c.main.shared    = {12'h210, 12'hff0}; // 210000-21ffff
        c.main.io        = {12'h400, 12'hfc0}; // 400000-43ffff
        c.main.ctrl      = {12'h600, 12'hfe0}; // 600000-61ffff
        c.main.sound     = {12'h620, 12'hfe0}; // 620000-63ffff
        c.main.color     = {12'h800, 12'hfc0}; // 800000-83ffff
        c.main.screen    = {12'ha00, 12'hfc0}; // a00000-a3ffff
        c.main.obj       = {12'hc00, 12'hff8}; // c00000-c07fff
        c.main.obj_ctrl  = {12'hc08, 12'hff8}; // c08000-c0ffff
        c.main.open      = 16'h0251;

        c.sub.rom        = {12'h000, 12'hfc0}; // 000000-03ffff
        c.sub.work       = {12'h100, 12'hff8}; // 100000-107fff
        c.sub.shared     = {12'h110, 12'hff0}; // 110000-11ffff
        c.sub.road       = {12'h300, 12'hfe0}; // 300000-31ffff
        c.sub.open       = 16'h0021;

        c.shared_64k = 1'd1;
        c.obj_level6 = 1'd1;
        c.io_swap = 1'd1;
        c.cpu_16mhz = 1'd1;
        c.sub_dtack_fast = 1'd1;
        c.io_gear_in0 = 1'd1;
        c.tilemap_480scp = 1'd1;
        c.volume_z80 = 1'd1;
        c.color_wait_blank = 1'd1;

        c.obj_mso = 1'd1;
        c.obj_rom_4m = 1'd1;
        c.obj_y = 5'd9;
    end

    GAME_RACINGB: begin
        // TC0510NIO, TC0260DAR, TC0480SCP. d00000 of the sub CPU is for the network
        c.main.rom       = {12'h000, 12'hf80}; // 000000-07ffff
        c.main.work      = {12'h100, 12'hff8}; // 100000-107fff
        c.main.shared    = {12'h110, 12'hff0}; // 110000-11ffff
        c.main.io        = {12'h300, 12'hfc0}; // 300000-33ffff
        c.main.ctrl      = {12'h500, 12'hfe0}; // 500000-51ffff
        c.main.sound     = {12'h520, 12'hfe0}; // 520000-53ffff
        c.main.color     = {12'h700, 12'hfc0}; // 700000-73ffff
        c.main.screen    = {12'h900, 12'hfc0}; // 900000-93ffff
        c.main.obj       = {12'hb00, 12'hff8}; // b00000-b07fff
        c.main.obj_ctrl  = {12'hb08, 12'hff8}; // b08000-b0ffff
        c.main.open      = 16'h0029;

        c.sub.rom        = {12'h000, 12'hfc0}; // 000000-03ffff
        c.sub.work       = {12'h400, 12'hff8}; // 400000-407fff
        c.sub.shared     = {12'h410, 12'hff0}; // 410000-41ffff
        c.sub.road       = {12'ha00, 12'hfe0}; // a00000-a1ffff
        c.sub.open       = 16'h2001;

        c.shared_64k = 1'd1;
        c.obj_level6 = 1'd1;
        c.io_swap = 1'd1;
        c.cpu_16mhz = 1'd1;
        c.sub_dtack_fast = 1'd1;
        c.io_gear_in0 = 1'd1;
        c.tilemap_480scp = 1'd1;
        c.volume_z80 = 1'd1;
        c.color_wait_blank = 1'd1;

        c.obj_mso = 1'd1;
        c.obj_rom_4m = 1'd1;
        c.obj_y = 5'd9;
    end

    default: begin
    end
    endcase
end

// Registered to help with timing
always_ff @(posedge clk) cfg <= c;

endmodule
