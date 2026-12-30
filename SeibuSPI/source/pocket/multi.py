# multicore: the instance JSON writes the game's mod byte to 0x50000000; set id and scaler slot follow it
import os
p = os.path.dirname(os.path.abspath(__file__))
def sub(f, a, b):
    t = open(f, 'rb').read().decode('utf-8'); nl = '\r\n' if '\r\n' in t else '\n'
    a, b = a.replace('\n', nl), b.replace('\n', nl)
    if b in t: return
    assert t.count(a) == 1, (f, a)
    open(f, 'wb').write(t.replace(a, b).encode('utf-8'))
import glob
tops = [os.path.join(p, 'src', 'section.sv')] + [f for f in glob.glob(os.path.join(p, 'fpga', 'core', 'core_top*')) ]
for f in tops:
    sub(f, "// bridge writes to 0x0xxxxxxx -> loader FIFO\n", """// which game: mod byte (bits 3:1 = game), written by the instance JSON before Reset Exit
reg [7:0] game_mb = 8'h11;
always @(posedge clk_74a) if (bridge_wr && bridge_addr == 32'h50000000)
    game_mb <= (bridge_wr_data[7:0] != 8'd0) ? bridge_wr_data[7:0] : bridge_wr_data[31:24];
reg [2:0] g1 = 0, game = 0;
always @(posedge clk_sys) begin g1 <= game_mb[3:1]; game <= g1; end
wire [3:0] set_id = {1'b0, game} + 4'd1;          // 1 rdft, 2 rdft2, 3 rfjet, 4 viprp1, 5 senkyu

// bridge writes to 0x0xxxxxxx -> loader FIFO
""")
    sub(f, "    .host_reset_n(s_reset_n[2]), .host_done(s_done[2]),", "    .host_reset_n(s_reset_n[2]), .host_done(s_done[2]), .set_id(set_id),")
    sub(f, "// during blanking the rgb word after DE falls selects the scaler slot (0 = vertical)\n",
           "// end-of-line word after DE falls selects the scaler slot: 0 vertical, 1 horizontal (senkyu)\nwire [23:0] slotw = {8'd0, 2'd0, set_id == 4'd5, 13'd0};\n")
    sub(f, "o_rgb <= (o_de && !p_de) ? 24'd0 : p_rgb;", "o_rgb <= (o_de && !p_de) ? slotw : p_rgb;")
for f in [os.path.join(p, 'src', 'spi_pocket.sv')] + glob.glob(os.path.join(p, 'fpga', '*', 'spi_pocket.sv')):
    sub(f, "    host_reset_n, host_done,", "    host_reset_n, host_done,\n\tinput       [3:0] set_id,") if False else None
    sub(f, "host_reset_n, host_done,\n", "host_reset_n, host_done,\n\tinput       [3:0] set_id,\n")
    sub(f, ".set_id(4'd1)", ".set_id(set_id)")
print('multicore applied', tops)
