"""Local-only Dragon Gun DGR2 builder. ROM files and DVI LUT are supplied by the user."""
from pathlib import Path
import argparse, hashlib, json, struct, tempfile, zipfile, zlib, sys
import rom_prepare as prep
import build_local_dgr2 as dgr2
from dvi_preprocess import authenticate_lut
ROOT=Path(__file__).resolve().parent
RECIPE=ROOT/'Dragon Gun (builder input only).mra'
REQUIREMENT='REQUIRES A MAME 0.290 OR NEWER DRAGON GUN ROM SET. dragngun.zip must contain dvi_decrypt.bin (1,024 bytes, CRC32 2d049a30).'
def get_lut(romdir,external):
 if external:
  b=external.read_bytes();authenticate_lut(b);return b
 for name in ('dragngun.zip','dragngunj.zip'):
  p=romdir/name
  if p.is_file():
   with zipfile.ZipFile(p) as z:
    for i in z.infolist():
     if i.file_size==1024 and i.CRC==0x2d049a30:
      b=z.read(i);authenticate_lut(b);return b
 raise ValueError('Missing dvi_decrypt.bin. Use a dragngun ROM set from MAME 0.290 or newer (1,024 bytes, CRC32 2d049a30). Sets from 0.289 or older do not include it.')
def build(romdir,out,region='Both',lutfile=None):
 dgr2.schema_check()
 if not romdir.is_dir() or not out.is_dir():raise ValueError('Select existing input and output directories.')
 lut=get_lut(romdir,lutfile); table=prep.load_descriptor()
 picks={'US':('dragngun',),'Japan':('dragngunj',),'Both':('dragngun','dragngunj')}[region]
 with tempfile.TemporaryDirectory(prefix='dragon_gun_local_') as wd:
  paths=[]
  for g in picks:
   flag=int(g=='dragngunj');r=dgr2.REGIONS[flag]
   data,receipt=prep.prepare(prep.assemble_mra(RECIPE,romdir,g),g,lut,table)
   seg=[data[n+'.bin'] for n,*_ in prep.MAP]+[data['dvi_decoded.bin']]
   blob=b'DGR1'+struct.pack('>I',flag)+b''.join(seg)
   if len(blob)!=dgr2.TOTAL or hashlib.sha256(blob).hexdigest()!=dgr2.DGR1_HASH[r]:raise ValueError('Authenticated DGR1 digest mismatch: '+r)
   p=Path(wd)/dgr2.name(r);p.write_bytes(blob);paths.append(p)
  return dgr2.publish_outputs(paths,out)
def gui(smoke=None):
 import tkinter as tk
 from tkinter import ttk,filedialog,messagebox
 from threading import Thread
 from queue import Queue,Empty
 BG,PANEL,INK,MUTED,GOLD,BLUE='#0B1727','#142C43','#EAF2F9','#A6B9CC','#F5BC2B','#284E70'
 app=tk.Tk();app.title('BAZSET ROM BUILDER | Dragon Gun');app.configure(bg=BG);app.resizable(True,False)
 try:app.iconbitmap(str(ROOT/'app.ico'))
 except tk.TclError:pass
 ttk.Style(app).theme_use('clam')
 f=tk.Frame(app,bg=BG,padx=24,pady=18);f.pack(fill='both',expand=True)
 def label(p,text,color=INK,size=10,bold=False,**kw):
  return tk.Label(p,text=text,fg=color,bg=p.cget('bg'),font=('Segoe UI',size,'bold' if bold else 'normal'),justify='left',anchor='w',**kw)
 def btn(p,text,cmd,primary=False):
  return tk.Button(p,text=text,command=cmd,bg=GOLD if primary else BLUE,fg=BG if primary else INK,activebackground='#FFD65D',activeforeground=BG,relief='flat',padx=13,pady=6,font=('Segoe UI',10,'bold'),cursor='hand2')
 head=tk.Frame(f,bg=BG);head.pack(fill='x')
 app.logo=tk.PhotoImage(file=str(ROOT/'logo.png'))
 tk.Label(head,image=app.logo,bg=BG,borderwidth=0).pack(side='left',padx=(0,20))
 hh=tk.Frame(head,bg=BG);hh.pack(side='left')
 label(hh,'BAZSET  /  POCKET TOOLKIT',GOLD,13,True).pack(anchor='w')
 label(hh,'ROM BUILDER',INK,27,True).pack(anchor='w')
 label(hh,'Dragon Gun  |  Data East  |  1.0.0 (Q205)',MUTED,12).pack(anchor='w')
 label(f,REQUIREMENT,BG,11,True,wraplength=640).pack(fill='x',pady=(14,0),ipadx=10,ipady=8)
 f.winfo_children()[-1].configure(bg=GOLD)
 body=tk.Frame(f,bg=PANEL,padx=16,pady=12);body.pack(fill='x',pady=(12,8));body.columnconfigure(1,weight=1)
 fields={};q=Queue()
 def row(i,key,text,folder):
  var=tk.StringVar();fields[key]=var;label(body,text).grid(row=i,column=0,sticky='w',pady=4,padx=(0,8))
  tk.Entry(body,textvariable=var,width=44,font=('Segoe UI',10),bg=INK,fg=BG,relief='flat').grid(row=i,column=1,sticky='ew')
  def choose():
   path=filedialog.askdirectory() if folder else filedialog.askopenfilename(title='Select your own dvi_decrypt.bin',filetypes=[('Binary','*.bin'),('All files','*.*')])
   if path:var.set(path)
  btn(body,'Browse',choose).grid(row=i,column=2,padx=(6,0))
 row(0,'romdir','Local ROM archive folder',True);row(1,'lut','dvi_decrypt.bin (if not in ZIP)',False);row(2,'out','Output folder',True)
 region=tk.StringVar(value='Both');label(body,'Region').grid(row=3,column=0,sticky='w');ttk.Combobox(body,textvariable=region,values=['Both','US','Japan'],state='readonly').grid(row=3,column=1,sticky='w')
 owned=tk.BooleanVar();tk.Checkbutton(body,text='I own the local ROM inputs.',variable=owned,bg=PANEL,fg=INK,selectcolor=BG,activebackground=PANEL,activeforeground=INK).grid(row=4,column=0,columnspan=3,sticky='w',pady=6)
 status=tk.StringVar(value='Ready. No ROMs are supplied or downloaded.')
 def run():
  if not owned.get():messagebox.showerror('Confirmation required','Confirm you own the local ROM inputs.');return
  vals={k:v.get() for k,v in fields.items()};sel=region.get()
  if not vals['romdir'] or not vals['out']:messagebox.showerror('Missing input','Select archive and output folders.');return
  button.configure(state='disabled');status.set('Building and verifying DGR2 locally...')
  def worker():
   try:q.put((True,build(Path(vals['romdir']),Path(vals['out']),sel,Path(vals['lut']) if vals['lut'] else None)))
   except Exception as e:q.put((False,str(e)))
  Thread(target=worker,daemon=True).start()
 def poll():
  try:ok,result=q.get_nowait()
  except Empty:app.after(150,poll);return
  button.configure(state='normal')
  if ok:status.set('Success: '+', '.join(x['filename'] for x in result));messagebox.showinfo('Verified','All selected output digests matched.')
  else:status.set('Error: '+result);messagebox.showerror('Build failed',result)
  app.after(150,poll)
 button=btn(f,'VERIFY & BUILD ROM',run,True);button.pack(anchor='w')
 tk.Label(f,textvariable=status,fg=GOLD,bg=BG,font=('Segoe UI',10,'bold'),wraplength=640,justify='left',anchor='w').pack(fill='x',pady=8)
 label(f,'BAZSET   |   patreon.com/bazset   |   x.com/bazset_   |   Happy Gaming!',MUTED).pack(anchor='w')
 if smoke:app.update();Path(smoke).write_text('GUI initialized: '+app.title()+chr(10)+REQUIREMENT,encoding='utf-8');app.destroy();return
 app.after(150,poll);app.mainloop()
def main():
 if len(sys.argv)==1:gui();return
 if len(sys.argv)==3 and sys.argv[1]=='--gui-smoke':gui(sys.argv[2]);return
 a=argparse.ArgumentParser(description=__doc__);a.add_argument('--romdir',type=Path);a.add_argument('--out-dir',type=Path);a.add_argument('--region',choices=['US','Japan','Both'],default='Both');a.add_argument('--lut',type=Path);a.add_argument('--confirm-owned-local-inputs',action='store_true');a.add_argument('--schema-check',action='store_true')
 n=a.parse_args()
 if n.schema_check:print(json.dumps(dgr2.schema_check()));return
 if not n.confirm_owned_local_inputs or not n.romdir or not n.out_dir:a.error('Select local dirs and confirm owned inputs.')
 print(json.dumps(build(n.romdir,n.out_dir,n.region,n.lut),indent=2))
if __name__=='__main__':main()

