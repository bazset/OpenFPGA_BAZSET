import system_consts::*;

// Selects of one CPU, from its memory map in game_board_config.sv
module address_translator(
    input  cpu_map_t    map,

    input               active,     // Address strobe, and not an interrupt acknowledge
    input               rw,
    input  [23:0]       cpu_word_addr,

    output logic        ROMn,
    output logic        WORKn,
    output logic        SHAREDn,
    output logic        IOn,
    output logic        CTRLn,
    output logic        SOUNDn,
    output logic        YMn,
    output logic        VOLUMEn,
    output logic        ADCn,
    output logic        COLORn,
    output logic        SCREENn,
    output logic        OBJECTn,
    output logic        OBJCTRLn,
    output logic        ROADn,

    // There is a DTACK for this address. The chips that make the CPU wait can still hold it back
    output logic        decoded
);

function automatic bit match_n(input addr_sel_t sel);
    return ~(active & (cpu_word_addr[23:12] & sel.mask) == sel.base);
endfunction

always_comb begin
    ROMn     = match_n(map.rom) | ~rw;
    WORKn    = match_n(map.work);
    SHAREDn  = match_n(map.shared);
    IOn      = match_n(map.io);
    CTRLn    = match_n(map.ctrl);
    SOUNDn   = match_n(map.sound);
    YMn      = match_n(map.ym);
    VOLUMEn  = match_n(map.volume);
    ADCn     = match_n(map.adc);
    COLORn   = match_n(map.color);
    SCREENn  = match_n(map.screen);
    OBJECTn  = match_n(map.obj);
    OBJCTRLn = match_n(map.obj_ctrl);
    ROADn    = match_n(map.road);

    decoded  = (active & map.open[cpu_word_addr[23:20]]) |
               ~&{ WORKn, SHAREDn, IOn, CTRLn, SOUNDn, YMn, VOLUMEn, ADCn, COLORn, SCREENn, OBJECTn, OBJCTRLn, ROADn };
end

endmodule
