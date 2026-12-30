# makes pocket/kp_top_pocket.sv from upstream kp_top.sv: savestate logic in the sound chips off
import os
h=os.path.dirname(os.path.abspath(__file__))
s=open(os.path.join(h,'..','upstream','rtl','kaneko','kp_top.sv'),encoding='utf-8').read()
def rep(a,b,n):
    global s
    assert s.count(a)==n,(a,s.count(a)); s=s.replace(a,b)
rep('rmMSM6295 #(.P_OVF','rmMSM6295 #(.P_SS(1\'b0), .P_OVF',2)
rep('rmYM2203 u_ym2203 (','rmYM2203 #(.HAS_SS(1\'b0)) u_ym2203 (',1)
open(os.path.join(h,'kp_top_pocket.sv'),'w',encoding='utf-8',newline='\n').write(s)
