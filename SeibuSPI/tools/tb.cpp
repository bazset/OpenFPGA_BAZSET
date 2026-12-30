// Runs the core's own rom_loader then spi_flash_derive over an SDRAM model and
// dumps the resulting 64 MB window's low 32 MB.
#include "Vrom_loader.h"
#include "Vspi_flash_derive.h"
#include <cstdio>
#include <cstdlib>
#include <cstdint>
#include <vector>
static std::vector<uint8_t> mem(64<<20,0);
static std::vector<uint8_t> load(const char*n){FILE*f=fopen(n,"rb");std::vector<uint8_t>v;if(!f){fprintf(stderr,"cannot open %s\n",n);exit(2);}int c;while((c=fgetc(f))!=EOF)v.push_back(c);fclose(f);return v;}
int main(int argc,char**argv){
  if(argc!=4){fprintf(stderr,"usage: seibuspi_conv ioctl0 ioctl1 out\n");return 2;}
  auto rom=load(argv[1]), cfg=load(argv[2]); if(cfg.size()<25){fprintf(stderr,"bad config\n");return 2;}
  uint8_t ee[128]; for(auto&e:ee)e=0; int eew=0;
  uint32_t job=cfg[16]|cfg[17]<<8|cfg[18]<<16|(uint32_t)cfg[19]<<24, stamp=cfg[20]|cfg[21]<<8|cfg[22]<<16|(uint32_t)cfg[23]<<24;
  Vrom_loader l; int idx=(cfg[0]>>1)&7; int sid=1+idx; l.set_id=sid; l.set_upd=1; for(int i=0;i<4;i++)l.part_codec[i]=0;
  bool ack=0; long wr=0;
  auto tick=[&]{ l.clk=0;l.eval(); if(l.sdr_req!=ack){uint32_t a=l.sdr_addr&0x3FFFFFE; if(!l.sdr_rnw){if(l.sdr_be&1)mem[a]=l.sdr_din&0xff; if(l.sdr_be&2)mem[a+1]=l.sdr_din>>8; wr++;} else {printf("loader read?\n");exit(1);} ack=l.sdr_req; l.sdr_ack=ack;} l.clk=1;l.eval(); if(l.ee_we){ee[l.ee_addr]=l.ee_din;eew++;} };
  l.reset=1; for(int i=0;i<10;i++)tick(); l.reset=0;
  l.ioctl_index=0; l.ioctl_download=1; for(int i=0;i<10;i++)tick();
  for(size_t i=0;i<rom.size();i++){ int g=0; while(l.ioctl_wait){tick(); if(++g>1000000){printf("stall at %zu\n",i);return 1;}} l.ioctl_dout=rom[i]; l.ioctl_wr=1; tick(); l.ioctl_wr=0; tick(); tick(); tick(); }
  for(int i=0;i<200;i++)tick(); l.ioctl_download=0; for(int i=0;i<1000 && !l.rom_ready;i++)tick();
  printf("loader: ready=%d in=%u out=%u part_end=%u sdram writes=%ld ee writes=%d\n",l.rom_ready,l.bytes_in,l.bytes_out,l.part_end,wr,eew);
  if(!l.rom_ready)return 1;
  Vspi_flash_derive d; bool ack2=0; long w2=0; uint64_t pend=0;
  d.job_table=job; d.stamp_addr=stamp; d.gen=cfg[24]&3; d.stamp_en=1; d.start_blank=0; d.snd01_en=(sid!=4); d.pcmsrc_en=1; d.pcmsrc_1lane=(sid>=4); d.pcmsrc_base=0x1100000+3*(sid==2?0x600000:sid==3?0x800000:0x400000);
  auto t2=[&]{ d.clk=0;d.eval(); if(d.sdr_req!=ack2){uint32_t a=d.sdr_addr&0x3FFFFFE; if(d.sdr_rnw){uint64_t q=0; for(int i=0;i<4;i++){uint32_t w=(a&~7u)|((a+2*i)&7); q|=(uint64_t)(mem[w]|(mem[w+1]<<8))<<(16*i);} d.sdr_dout=q;} else {if(d.sdr_be&1)mem[a]=d.sdr_din&0xff; if(d.sdr_be&2)mem[a+1]=d.sdr_din>>8; w2++;} ack2=d.sdr_req; d.sdr_ack=ack2;} d.clk=1;d.eval(); };
  d.reset=1; for(int i=0;i<10;i++)t2(); d.reset=0; d.start=1; t2(); d.start=0;
  for(long i=0;i<400000000 && !d.done && !d.err_overrun && !d.err_badjob;i++)t2();
  for(int i=0;i<100;i++)t2();
  printf("derive: done=%d overrun=%d badjob=%d jobs=%u bytes=%u writes=%ld\n",d.done,d.err_overrun,d.err_badjob,d.jobs_done,d.bytes_out,w2);
  int nz=0; for(auto e:ee) nz+=e!=0; size_t end=0x1100000+3*(sid==2?0x600000:sid==3?0x800000:0x400000); printf("image end %zu ee_nonzero %d\n",end,nz); if(!d.done)return 1; FILE*f=fopen(argv[3],"wb"); if(!f)return 2; size_t n=fwrite(mem.data(),1,end+0x300000,f); if(fclose(f)||n!=end+0x300000)return 2;
  return !d.done;
}
