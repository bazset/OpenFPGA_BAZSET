package system_consts;
    // Save state chunks, they are restored in this order. The TC0140SYT has the reset of the sound CPU and
    // of the YM2610, so it has to be before them.
    parameter int SSIDX_GLOBAL     = 0;
    parameter int SSIDX_CPU_RAM    = 1;
    parameter int SSIDX_SUB_RAM    = 2;
    parameter int SSIDX_SHARED_RAM = 3;
    parameter int SSIDX_OBJ_RAM    = 4;
    parameter int SSIDX_SCN_RAM_0  = 5;
    parameter int SSIDX_SCN_0      = 6;
    parameter int SSIDX_ROAD_RAM   = 7;
    parameter int SSIDX_ROAD       = 8;
    parameter int SSIDX_COLOR_RAM  = 9;
    parameter int SSIDX_110PCR     = 10;
    parameter int SSIDX_IOC        = 11;
    parameter int SSIDX_SYT        = 12;
    parameter int SSIDX_AUDIO_RAM  = 13;
    parameter int SSIDX_Z80        = 14;
    parameter int SSIDX_YM         = 15;
    parameter int SSIDX_MSO        = 16;
    parameter int SSIDX_OBJ_FB     = 17;
    parameter int SSIDX_ADC        = 18;
    parameter int SSIDX_VOLUME     = 19;
    parameter int SSIDX_480SCP     = 20;
    parameter int SSIDX_COUNT      = 21;

    parameter bit [31:0] SS_DDR_BASE       = 32'h3E00_0000;
    parameter bit [31:0] OBJ_FB_DDR_BASE   = 32'h3800_0000;
    parameter bit [31:0] OBJ_DATA_DDR_BASE = 32'h3810_0000;
    parameter bit [31:0] OBJ_MAP_DDR_BASE  = 32'h3850_0000;
    parameter bit [31:0] OBJ_ZOOM_DDR_BASE = 32'h3858_0000;
    parameter bit [31:0] DOWNLOAD_DDR_BASE = 32'h3000_0000;

    parameter bit [31:0] CPU_ROM_SDR_BASE       = 32'h0000_0000;
    parameter bit [31:0] SCN0_ROM_SDR_BASE      = 32'h0090_0000;
    parameter bit [31:0] ADPCMA_ROM_SDR_BASE    = 32'h00b0_0000;
    parameter bit [31:0] ADPCMB_ROM_SDR_BASE    = 32'h00d0_0000;
    parameter bit [31:0] AUDIO_ROM_BLOCK_BASE   = 32'h0010_0000;
    parameter bit [31:0] PRIO_PROM_BLOCK_BASE   = 32'h0020_0000;
    parameter bit [31:0] ROAD_ROM_SDR_BASE      = 32'h0100_0000;
    parameter bit [31:0] SUB_ROM_SDR_BASE       = 32'h0140_0000;

    typedef enum bit [3:0] {
        STORAGE_SDR,
        STORAGE_DDR,
        STORAGE_BLOCK
    } region_storage_t;

    typedef enum bit [3:0] {
        ENCODING_NORMAL
    } region_encoding_t;

    typedef struct packed {
        bit [31:0] base_addr;
        region_storage_t storage;
        region_encoding_t encoding;
    } region_t;

    parameter region_t REGION_CPU_ROM       = '{ base_addr:CPU_ROM_SDR_BASE,       storage:STORAGE_SDR,   encoding:ENCODING_NORMAL };
    parameter region_t REGION_SCN0          = '{ base_addr:SCN0_ROM_SDR_BASE,      storage:STORAGE_SDR,   encoding:ENCODING_NORMAL };
    parameter region_t REGION_OBJ0          = '{ base_addr:OBJ_DATA_DDR_BASE,      storage:STORAGE_DDR,   encoding:ENCODING_NORMAL };
    parameter region_t REGION_AUDIO_ROM     = '{ base_addr:AUDIO_ROM_BLOCK_BASE,   storage:STORAGE_BLOCK, encoding:ENCODING_NORMAL };
    parameter region_t REGION_ADPCMA        = '{ base_addr:ADPCMA_ROM_SDR_BASE,    storage:STORAGE_SDR,   encoding:ENCODING_NORMAL };
    parameter region_t REGION_ADPCMB        = '{ base_addr:ADPCMB_ROM_SDR_BASE,    storage:STORAGE_SDR,   encoding:ENCODING_NORMAL };
    parameter region_t REGION_ROAD          = '{ base_addr:ROAD_ROM_SDR_BASE,      storage:STORAGE_SDR,   encoding:ENCODING_NORMAL };
    parameter region_t REGION_SUB_ROM       = '{ base_addr:SUB_ROM_SDR_BASE,       storage:STORAGE_SDR,   encoding:ENCODING_NORMAL };

    parameter region_t REGION_OBJ_MAP       = '{ base_addr:OBJ_MAP_DDR_BASE,       storage:STORAGE_DDR,   encoding:ENCODING_NORMAL };
    parameter region_t REGION_OBJ_ZOOM      = '{ base_addr:OBJ_ZOOM_DDR_BASE,      storage:STORAGE_DDR,   encoding:ENCODING_NORMAL };
    parameter region_t REGION_PRIO_PROM     = '{ base_addr:PRIO_PROM_BLOCK_BASE,   storage:STORAGE_BLOCK, encoding:ENCODING_NORMAL };

    // The region numbers in an MRA, see util/mame2mra.toml
    parameter region_t LOAD_REGIONS[11] = '{
        REGION_CPU_ROM,
        REGION_SCN0,
        REGION_OBJ0,
        REGION_AUDIO_ROM,
        REGION_ADPCMA,
        REGION_ADPCMB,
        REGION_ROAD,
        REGION_SUB_ROM,
        REGION_OBJ_MAP,
        REGION_OBJ_ZOOM,
        REGION_PRIO_PROM
    };

    // The first byte of an MRA, see util/mame2mra.toml. What is different between them is in
    // game_board_config.sv
    typedef enum bit [7:0] {
        GAME_CONTCIRC = 8'h00,  // Continental Circus
        GAME_CHASEHQ  = 8'h01,  // Chase H.Q.
        GAME_ENFORCE  = 8'h02,  // Enforce
        GAME_BSHARK   = 8'h03,  // Battle Shark
        GAME_SCI      = 8'h04,  // Special Criminal Investigation
        GAME_NIGHTSTR = 8'h05,  // Night Striker
        GAME_AQUAJACK = 8'h06,  // Aqua Jack
        GAME_SPACEGUN = 8'h07,  // Space Gun
        GAME_DBLAXLE  = 8'h08,  // Double Axle
        GAME_RACINGB  = 8'h09   // Racing Beat
    } game_t;

    typedef struct packed {
        game_t    game;
        bit [7:0] unused;
    } board_cfg_t;

    // Selected when bits 23 to 12 of the address, with the mask, are the same as base
    typedef struct packed {
        bit [11:0] base;
        bit [11:0] mask;
    } addr_sel_t;

    parameter addr_sel_t NOT_THERE = '{ base:12'hfff, mask:12'h000 };

    // Memory map of a CPU
    typedef struct packed {
        addr_sel_t rom;
        addr_sel_t work;
        addr_sel_t shared;
        addr_sel_t io;          // TC0040IOC, TC0220IOC or TC0510NIO
        addr_sel_t ctrl;        // Control register
        addr_sel_t sound;       // TC0140SYT
        addr_sel_t ym;          // YM2610, on boards without a sound CPU
        addr_sel_t volume;      // The volumes of the YM2610, also only there
        addr_sel_t adc;         // ADC0809
        addr_sel_t color;       // TC0110PCR or palette RAM
        addr_sel_t screen;      // TC0100SCN or TC0480SCP
        addr_sel_t obj;         // Sprite RAM
        addr_sel_t obj_ctrl;    // Sprite control register
        addr_sel_t road;        // TC0150ROD
        bit [15:0] open;        // Megabytes with a DTACK for every address, bit 0 is 000000-0fffff
    } cpu_map_t;

    typedef struct packed {
        cpu_map_t  main;
        cpu_map_t  sub;

        // RAM and ROM
        bit        work_64k;            // Work RAM of the main CPU: 64KB, not 16KB
        bit        shared_64k;          // Shared RAM: 64KB, not 16KB
        bit        sub_rom_128k;        // The ROM of the sub CPU repeats after 128KB

        // CPUs
        bit        sub_always_runs;     // The control register does not reset the sub CPU
        bit        ctrl_sound_reset;    // Bit 0 of the control register resets the sound CPU
        bit  [2:0] vblank_level;        // Interrupt level of vblank, on both CPUs
        bit        obj_level6;          // Level 6 on the main CPU in every second frame

        // I/O
        bit        io_port;             // TC0040IOC: a data register, and one that selects the port
        bit        io_swap;             // TC0510NIO connected with the odd and even registers swapped
        bit        io_coin_high;        // The coin switches are 1 when they are closed, not 0
        bit        io_steer_8;          // The steering wheel is port 8 and 9, not 12 and 13
        bit        cpu_16mhz;           // 16 MHz for both CPUs, not 12 MHz
        bit        sub_dtack_fast;      // 1 wait state for the sub CPU in shared RAM, not 2
        bit        io_shooter;          // The switches of Battle Shark, not those of S.C.I.
        bit        io_gear_in0;         // The gear shift is on the first switch port, and a reverse gear

        // Video
        bit        palette_110pcr;      // TC0110PCR, not palette RAM with a TC0260DAR
        bit        color_xrgb;          // Red is in the high bits of a color, not in the low ones
        bit        tilemap_480scp;      // TC0480SCP, not TC0100SCN
        bit        no_road;             // Without a TC0150ROD
        bit        road_alt_colors;     // The background of the road is color 4 and the rest 1 to 3
        bit        road_bank_ctrl;      // The control register has the bank of the road's colors
        bit  [1:0] road_bank;           // else it is this
        bit        lines_224;           // 224 lines, without 8 of the 240 at the top and bottom
        bit        mirror;              // The cabinet has a mirror in front of the monitor

        // Sound
        bit        volume_z80;          // The Z80 has a TC0060DCA for the volume of the YM2610

        // Palette
        bit        color_wait_blank;    // The CPU only gets to the palette in blanking, ACCMODE of the TC0260DAR is low

        // Sprites
        bit        obj_mso;             // TC0370MSO and its chips, the only ones that are implemented
        bit        obj_60hz;            // A list is drawn in one frame, not in two
        bit        obj_rom_4m;          // 4MB of graphics, not 2MB
        bit  [4:0] obj_y;               // How much higher than its Y a sprite is on the screen
    } hw_cfg_t;

endpackage


