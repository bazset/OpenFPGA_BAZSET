`timescale 1ns/1ps
// End-to-end synthetic image (abcdefg), decoded bus, masked physical writes
// and explicit durable response model. No commercial ROM, board or firmware.
module tb_issue6 #(parameter integer MODE=0);
localparam [31:0] H=32'hf8000000,T=32'hf8001000,IM=32'h10000000,TRACE=32'h00f11000;
localparam [31:0] IB=MODE==1 ? TRACE : MODE==2 ? 32'h00f30000 : MODE==3 ? 32'h00f40000 : IM;
reg clk=0,rst=1,memory_initialized=0,abort_load=0,bus_write=0;
reg [31:0] bus_addr=0,bus_wdata=0;
wire [31:0] bus_rdata;
wire bus_selected,map_conflict,blocked_access;
reg [4:0] slot_index=0;
wire slot_valid,slot_write_rejected;
wire [15:0] slot_id;
wire [47:0] slot_bytes;
wire mem_valid,mem_rsp_ready,mem_session_active,mem_draining,mem_quarantined,mem_fault_event;
reg mem_ready=1,mem_rsp_valid=0,mem_rsp_error=0;
wire [3:0] mem_addr,mem_mask;
wire [31:0] mem_data;
wire [2:0] mem_fault_code;
wire game_rst_n,image_ready,image_busy;
wire [2:0] image_error;
wire [31:0] bytes_written,rtc_epoch,rtc_date,rtc_time,cartridge_info,display_info;
wire host_complete,initial_ready,boot_fault,host_protocol_error,target_protocol_error,load_timeout,rtc_valid,in_menu,docked;
wire word_accepted,ingress_active,ingress_done,ingress_fault_event,image_session_begin,watchdog_abort,load_abort_active;
wire [2:0] ingress_fault_code;
wire [31:0] ingress_bytes_captured,ingress_bytes_emitted;
wire pixel_ce,reset_entry_accepted;
reg frame_start=0,raster_qualified=1;
reg [7:0] rgb_r=8'h12,rgb_g=8'h34,rgb_b=8'h56;
reg hs=1,vs=0,hblank=0,vblank=1,sample_valid=1,mute=0,safe_boundary=0,p1_valid=1,p2_valid=1;
reg signed [15:0] left=-1234,right=5678;
reg [15:0] p1_host=16'h00c1,p2_host=16'h0082;
reg pause_requested=0,cfg_valid=0;
reg [31:0] cfg_dips=0;
wire native_ce,native_hs,native_vs,native_de,pcm_valid,pause_core,settings_pending,av_active,waiting_frame;
wire [23:0] native_rgb;
wire signed [15:0] pcm_l,pcm_r;
wire [15:0] p1_core,p2_core;
wire [31:0] desired_dips,active_dips;
bf_pocket_pilot #(.ADDR_W(4),.IMAGE_BASE(IB),.WINDOW_BYTES(16),.EXPECTED_BYTES(7),.PRIMARY_SLOT(16),.TRACE_POWER_ON_ENABLE(1),
    .EXPECTED_CRC32(32'h312a6aa6),.LOAD_TIMEOUT_CYCLES(120),.READY_TIMEOUT_CYCLES(40),
    .BUILD_DATE(32'h20261216),.BUILD_TIME(32'h00102030),.BUILD_ID(32'hbf000028),
    .DIP_MASK(32'h3),.DIP_DEFAULT(32'h1),.PIXEL_CE_DEN(2)) dut(.*);
always #5 clk=~clk;
integer checks=0, accepted=0, durable=0,k;
reg [7:0] memory [0:15];
reg allow_response=0,inject_error=0;
reg pending=0;
reg [3:0] pending_addr,pending_mask;
reg [31:0] pending_data;
task check(input bit c,input string label);
begin if(!c)$fatal(1,"Pilot check %0d: %s",checks,label);checks=checks+1;end endtask
// Commands are accepted once; a successful response corresponds to data
// actually written into the model array. A stalled or failed response never
// masquerades as a durable write. The model represents an external controller.
always @(posedge clk) begin
    if(rst) begin pending<=0;mem_rsp_valid<=0;mem_rsp_error<=0;accepted<=0;durable<=0;
      for(k=0;k<16;k=k+1)memory[k]<=8'ha5;end
    else begin
      if(mem_valid && mem_ready) begin
        if(pending || mem_rsp_valid)$fatal(1,"two outstanding writes");
        pending<=1;pending_addr<=mem_addr;pending_mask<=mem_mask;pending_data<=mem_data;
        accepted<=accepted+1;
      end
      if(pending && allow_response && !mem_rsp_valid) begin
        mem_rsp_valid<=1;mem_rsp_error<=inject_error;pending<=0;
        if(!inject_error) begin
          for(k=0;k<4;k=k+1)if(pending_mask[k])memory[int'(pending_addr)+k]<=pending_data[8*k+:8];
          durable<=durable+1;
        end
      end
      if(mem_rsp_valid && mem_rsp_ready)begin mem_rsp_valid<=0;mem_rsp_error<=0;end
    end
end
task step;begin @(posedge clk);#1;@(negedge clk);end endtask
task wr(input [31:0] a,v);begin bus_addr=a;bus_wdata=v;bus_write=1;step();bus_write=0;end endtask
task rd(input [31:0] a,v);begin bus_addr=a;#1;check(bus_selected&&!map_conflict&&bus_rdata===v,"decoded readback");end endtask
task cmd(input [15:0] code,input [31:0] a,b,c,input [15:0] result);
begin wr(H+32'h20,a);wr(H+32'h24,b);wr(H+32'h28,c);wr(H,{16'h434d,code});
step();step();rd(H,{16'h4f4b,result});end endtask
task image_words(input [31:0] tail);
begin wr(IM,32'h64636261);wr(IM+4,tail);end endtask
task wait_for_image;
integer n;begin n=0;while(!image_ready && n<80)begin step();n=n+1;end
check(image_ready,"durable image becomes ready");end endtask
task check_payload;
begin check(memory[0]=="a"&&memory[1]=="b"&&memory[2]=="c"&&memory[3]=="d","first durable word");
check(memory[4]=="e"&&memory[5]=="f"&&memory[6]=="g"&&memory[7]==8'ha5,"partial tail and untouched neighbor");
end endtask

integer S,d;
task raw(input [15:0] code,input [31:0] a,b);begin wr(H+32'h20,a);wr(H+32'h24,b);wr(H+32'h28,0);wr(H,{16'h434d,code});repeat(4)step();end endtask
task ack(input [15:0] c);integer n;begin n=0;while(bus_rdata!==32'h636d0140&&n<300)begin bus_addr=T;step();n=n+1;end
 wr(T,32'h62750000);step();wr(T,{16'h6f6b,c});repeat(6)step();end endtask
initial begin
 allow_response=1; if(!$value$plusargs("S=%d",S))S=0;
 step();rst=0;step();memory_initialized=1;step();raw(0,0,0);
 if(S==9)raw(16'h0011,0,0);                       // Reset Exit before any load
 if(S==20)begin raw(16'h0082,0,123);end raw(16'h0082,16,7);
 image_words(S==7?32'hff676666:32'hff676665);     // S7: corrupt ROM
 if(S==3)raw(16'h0011,0,0);                       // Reset Exit before 008F
 repeat(60)step();
 if(S==4)raw(16'h00c0,1,0);                       // unknown notify before 008F
 raw(16'h008f,0,0);
 if(S==5)raw(16'h00c0,1,0);                       // unknown notify after 008F
 d=(S==1||S==2)?200:3;repeat(d)step();            // 200 cycles = 5x READY_TIMEOUT
 if(S==2)begin raw(16'h0011,0,0);ack(0);end       // host exits reset, then answers 0140
 else if(S==8)raw(16'h0011,0,0);                  // host never answers 0140
 else begin if(S!=7)ack(S==10?1:0);
  if(S!=3)begin raw(16'h0090,1,2);wr(32'h50000000,0);wr(32'h50000010,1);raw(16'h0011,0,0);end end
 if(S==6)begin repeat(5)step();raw(16'h00c0,1,0);end // unknown notify while running
 if(S==11)begin raw(16'h0010,0,0);if(game_rst_n)$display("S11 RESET_ENTER_IGNORED");raw(16'h0011,0,0);end
 repeat(20)step();
 $display("S%0d game_running=%0d boot_fault=%0d image_ready=%0d",S,game_rst_n,boot_fault,image_ready);$finish;
end
initial begin #200000;$display("S%0d TIMEOUT",S);$finish;end
endmodule
