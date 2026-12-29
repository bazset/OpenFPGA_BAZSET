`timescale 1ns/1ps
module tb_adapter;
 reg clk=0,reset=1;always #5 clk=~clk;
 reg [31:0] a=0;reg rd=0,wr=0;reg [7:0] bc=1,be=8'hff;wire busy,rr,fault,req,rnw;wire [63:0] q,din;wire [26:0] sa;wire [7:0] sbe;reg ack=0;
 f2_ddr64_adapter d(clk,reset,a,rd,wr,bc,be,64'h1234,busy,rr,q,fault,req,ack,sa,din,sbe,rnw,64'hA5A5);
 integer reqs=0;always @(posedge clk)if(!reset&&req!=ack)begin repeat(3)@(posedge clk);ack<=req;reqs=reqs+1;end
 task burst(input [31:0] ad,input [7:0] n);integer c,t;reg z;begin c=0;t=0;z=1;@(negedge clk);a=ad;bc=n;rd=1;@(negedge clk);rd=0;
  while(c<n&&t<2000)begin @(negedge clk);t=t+1;if(rr)begin c=c+1;if(q!=0)z=0;end end
  repeat(4)@(negedge clk);$display("ADAPTER read %h beats=%0d/%0d blank=%0d idle=%0d",ad,c,n,z,!busy);end endtask
 initial begin repeat(4)@(negedge clk);reset=0;burst(32'h38100000,16);burst(32'h38100000+32'h00FFFF00,32);burst(32'h38100080,16);
  @(negedge clk);a=32'h30000000;bc=1;wr=1;@(negedge clk);wr=0;repeat(12)@(negedge clk);$display("ADAPTER bad write idle=%0d",!busy);burst(32'h38100000,16);$finish;end
endmodule
module tb_tas;
 reg clk=0,reset=1;always #5 clk=~clk;
 reg as=1,rw=1;reg [1:0] ds=3;reg [14:0] ad=15'h123;reg [15:0] wd=0;wire [15:0] q;wire dn,req,rnw;wire [26:0] sa;wire [15:0] sd;wire [1:0] be;reg ack=0;reg [63:0] res=0;
 f2_workram_bridge d(clk,reset,1'b1,as,rw,ds,ad,wd,q,dn,sa,req,rnw,sd,be,ack,res);
 reg [15:0] mem[0:32767];integer w=0;
 always @(posedge clk)if(!reset&&req!=ack)begin repeat(6)@(posedge clk);if(!rnw)begin w=w+1;if(be[0])mem[sa[15:1]][7:0]=sd[7:0];if(be[1])mem[sa[15:1]][15:8]=sd[15:8];end
  else res={mem[{sa[15:3],2'd3}],mem[{sa[15:3],2'd2}],mem[{sa[15:3],2'd1}],mem[{sa[15:3],2'd0}]};ack<=req;end
 task cyc(input r,input [1:0] s,input [15:0] v,input last);integer t;begin @(negedge clk);as=0;rw=r;wd=v;repeat(2)@(negedge clk);ds=s;t=0;repeat(4)@(negedge clk);while(dn&&t<500)begin @(negedge clk);t=t+1;end repeat(4)@(negedge clk);ds=3;if(last)as=1;repeat(4)@(negedge clk);end endtask
 integer i;initial begin for(i=0;i<32768;i=i+1)mem[i]=0;repeat(4)@(negedge clk);reset=0;
  cyc(1,2'b01,0,0);cyc(0,2'b01,16'h8080,1);cyc(1,2'b00,0,1);$display("TAS lock byte in RAM=%h readback=%h writes=%0d (expect 80xx,80xx,1)",mem[15'h123],q,w);
  cyc(0,2'b00,16'h1234,1);cyc(1,2'b00,0,1);$display("RAM word readback=%h writes=%0d (expect 1234,2)",q,w);$finish;end
endmodule
module tb_host;
 reg h=0,s=0,reset=1;always #7 h=~h;always #9 s=~s;
 reg [31:0] ba=0,bd=0;reg bw=0;wire rn;wire [31:0] rd;wire sreq,sack,sok,ac,hf,lb,le,bv,sf,cv;wire [15:0] sid;wire [31:0] ssz,rb,crc;wire [7:0] b;
 reg setup=0;reg gate_old=0;wire rtr;
 core_bridge_cmd c(.clk(h),.reset_n(rn),.bridge_endian_little(1'b0),.bridge_addr(ba),.bridge_rd(1'b0),.bridge_rd_data(rd),.bridge_wr(bw),.bridge_wr_data(bd),
  .status_boot_done(1'b1),.status_setup_done(
`ifdef OLD
  setup&&!rn
`else
  setup&&!hf
`endif
  ),.status_running(rn&&setup&&!hf),.dataslot_requestread_ack(1'b1),.dataslot_requestread_ok(1'b0),.dataslot_requestwrite(sreq),.dataslot_requestwrite_id(sid),.dataslot_requestwrite_size(ssz),
  .dataslot_requestwrite_ack(sack),.dataslot_requestwrite_ok(sok),.dataslot_allcomplete(ac),.savestate_supported(1'b0),.savestate_addr(0),.savestate_size(0),.savestate_maxloadsize(0),
  .savestate_start_ack(1'b0),.savestate_start_busy(1'b0),.savestate_start_ok(1'b0),.savestate_start_err(1'b1),.savestate_load_ack(1'b0),.savestate_load_busy(1'b0),.savestate_load_ok(1'b0),.savestate_load_err(1'b1),
  .target_dataslot_read(1'b0),.target_dataslot_write(1'b0),.target_dataslot_getfile(1'b0),.target_dataslot_openfile(1'b0),.target_dataslot_id(16'd0),.target_dataslot_slotoffset(0),.target_dataslot_bridgeaddr(0),.target_dataslot_length(0),
  .target_buffer_param_struct(0),.target_buffer_resp_struct(0),.datatable_addr(10'd0),.datatable_wren(1'b0),.datatable_data(0));
 f2_apf_word_cdc l(.host_clk(h),.sys_clk(s),.reset(reset),.slot_req(sreq),.slot_id(sid),.slot_size(ssz),.slot_ack(sack),.slot_ok(sok),
  .word_valid(bw&&ba[31:24]==8'h10),.word_addr(ba-32'h10000000),.word_data(bd),.allcomplete(ac),.host_fault(hf),.begin_ready(1'b1),.byte_ready(1'b1),.load_begin(lb),.load_end(le),.byte_valid(bv),.byte_data(b),.sys_fault(sf),.received_bytes(rb),.stream_crc(crc),.crc_valid(cv));
 task wr(input [31:0] a,d);begin @(negedge h);ba=a;bd=d;bw=1;@(negedge h);bw=0;repeat(3)@(negedge h);end endtask
 task cmd(input [15:0] k,input [31:0] a,z);begin wr(32'hf8000020,a);wr(32'hf8000024,z);wr(32'hf8000000,{16'h434d,k});repeat(20)@(negedge h);end endtask
 integer S,i;reg seen=0;always @(posedge h)if(c.target_0==32'h636D0140)seen=1;
 always @(posedge s)if(cv)setup=1;
 initial begin if(!$value$plusargs("S=%d",S))S=0;repeat(9)@(negedge h);reset=0;repeat(20)@(negedge h);
  cmd(16'h0010,0,0);cmd(16'h0082,0,300);cmd(16'h0082,1,983058);
  if(S==2)cmd(16'h0082,0,300);            // instance JSON announced again mid-load
  for(i=0;i<245765;i=i+1)begin @(negedge h);ba=32'h10000000+i*4;bd=i;bw=1;@(negedge h);bw=0;repeat(8)@(negedge h);end
  if(S==1)cmd(16'h0011,0,0);              // early Reset Exit
  cmd(16'h008f,0,0);repeat(3000)@(negedge h);
  if(S==3)begin cmd(16'h0080,1,0);cmd(16'h008f,0,0);end // second all-complete
  if(S==4)cmd(16'h0082,0,300);            // slot 0 again after the load
  if(S!=1)cmd(16'h0011,0,0);repeat(50)@(negedge h);
  $display("HOST S%0d running=%0d fault=%0d ready_to_run_sent=%0d",S,rn&&setup&&!hf,hf,seen);$finish;end
endmodule
module mf_datatable(input [9:0] address_a,address_b,input clock_a,clock_b,input [31:0] data_a,data_b,input wren_a,wren_b,output [31:0] q_a,q_b);assign q_a=0;assign q_b=0;endmodule
