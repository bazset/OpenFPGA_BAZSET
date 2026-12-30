# Pocket timing: ym2608 ADPCM-A did decode + volume + mix in one clock. Register the accumulator, mix a clock later.
import sys
def patch(text):
    def rep(a, b):
        nonlocal text
        assert text.count(a) == 1, a
        text = text.replace(a, b)
    rep("    a16  = {n_acc, 4'b0000};", "    a16  = {mx_acc, 4'b0000};")
    rep("    plc  = pl[c];\n    vol  = {2'b00, ~plc[4:0]}", "    plc  = pl[c];\n    vol  = {2'b00, ~mx_pl[4:0]}")
    rep("assign rdy = (st == A_IDLE);", "assign rdy = (st == A_IDLE);\nlogic [11:0] mx_acc;\nlogic [6:0]  mx_pl;\nlogic        mx_v = 1'b0, mx_last = 1'b0;")
    rep("        if (adv) begin                               // channel c clocked: state written, output summed\n",
        "        mx_v    <= adv;\n        mx_last <= adv && (c == 3'd5);\n        mx_acc  <= n_acc;\n        mx_pl   <= plc;\n"
        "        if (mx_v) begin\n            if (mx_pl[6])\n                sum_l <= sum_l + {{2{v16[15]}}, v16};\n"
        "            if (mx_pl[5])\n                sum_r <= sum_r + {{2{v16[15]}}, v16};\n        end\n        if (mx_last)\n            done <= 1'b1;\n"
        "        if (adv) begin                               // channel c clocked: state written\n")
    rep("            if (plc[6])\n                sum_l <= sum_l + {{2{v16[15]}}, v16};\n            if (plc[5])\n                sum_r <= sum_r + {{2{v16[15]}}, v16};\n            if (c == 3'd5) begin\n                done <= 1'b1;\n",
        "            if (c == 3'd5) begin\n")
    rep("        sum_r  <= 18'sd0;\n        ra_req <= 1'b0;", "        sum_r  <= 18'sd0;\n        mx_v    <= 1'b0;\n        mx_last <= 1'b0;\n        ra_req <= 1'b0;")
    return text
