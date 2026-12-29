//============================================================================
//  ks_pkg - bus between the Renegade, Super Dodge Ball and V'ball boards and ks_video
//  Copyright (C) 2026 Rodimus
//============================================================================
package ks_pkg;

typedef struct packed {
    logic        flip;                  // picture turned by the game
    logic        bank;                  // tile code bit 13
    logic  [2:0] tpal, spal;            // palette banks: tiles, sprites
    logic  [9:0] sx;
    logic  [8:0] sy;
} vid_i_t;

typedef struct packed {
    logic  [2:0] pph;                   // clock within the dot
    logic  [8:0] hc;
    logic  [8:0] idx;                   // line 0-271, picture = 0-239
    logic        line_start;            // first clock of a line
    logic        vblank;
} vid_o_t;

endpackage
