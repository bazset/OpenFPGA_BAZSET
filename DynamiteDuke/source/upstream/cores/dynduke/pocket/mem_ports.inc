`ifdef JTFRAME_SRAM
    output    [16:0]  sram_addr,
    output    [15:0]  sram_din,
    input     [15:0]  sram_dout,
    output            sram_wen,
    output    [ 1:0]  sram_dsn,
    input             sram_ok,
`endif
    input fm_cen, // 3579544 = 48000000*4808/64473 Hz 
    input oki_cen, // 1000000 = 48000000*1/48 Hz 

    // Audio channels
    
    output signed [15:0] fm,
    output signed [13:0] pcm,
    // Memory ports
`ifdef JTFRAME_SDRAM_XL
    input   [23:0]  prog_addr,
`elsif JTFRAME_SDRAM_LARGE
    input   [22:0]  prog_addr,
`else
    input   [21:0]  prog_addr,
`endif
    input   [ 7:0]  prog_data,
    input           prog_we,
    input   [ 1:0]  prog_ba,
`ifdef JTFRAME_SDRAM_XL
    input   [26:0]  ioctl_addr,
`else
    input   [25:0]  ioctl_addr,
`endif
    input           prom_we,
`ifdef JTFRAME_HEADER
    input           header,
`endif
`ifdef JTFRAME_IOCTL_RD
    input           ioctl_wr,
    output   [ 7:0] ioctl_din,
    input    [ 7:0] ioctl_dout, `endif
    input           ioctl_ram,
    input           ioctl_cart,
    // Explicit ports
    // Buses to BRAM

    // Buses to SDRAM
    input    [15:0] main_data,
    output          main_cs,
    output   [18:1] main_addr,
    input           main_ok,

    input    [15:0] sub_data,
    output          sub_cs,
    output   [16:1] sub_addr,
    input           sub_ok,

    input    [ 7:0] snd_data,
    output          snd_cs,
    output   [16:0] snd_addr,
    input           snd_ok,

    input    [ 7:0] adpcm_data,
    output          adpcm_cs,
    output   [15:0] adpcm_addr,
    input           adpcm_ok,

    input    [31:0] chr_data,
    output          chr_cs,
    output   [14:2] chr_addr,
    input           chr_ok,

    input    [31:0] scr2_data,
    output          scr2_cs,
    output   [20:2] scr2_addr,
    input           scr2_ok,

    input    [31:0] scr1_data,
    output          scr1_cs,
    output   [19:2] scr1_addr,
    input           scr1_ok,

    input    [31:0] spr_data,
    output          spr_cs,
    output   [20:2] spr_addr,
    input           spr_ok
