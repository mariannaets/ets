import subprocess, sys, os
C, W = sys.argv[1], sys.argv[2]
# (clip, src_start, speed, out_dur, x_fraction, extra_filter)
H = 1/3
SEG = [
 # hook: six hero flashes
 ('c06',1.5,1,H,.5,''),('c08',1.5,1,H,.5,''),('c12',1.5,1,H,.45,''),('c18',1.5,1,H,.5,''),('c23',1.5,1,H,.45,''),('c28',1.5,1,H,.45,''),
 # e/ts title over A
 ('c32',0.6,1,2.0,.45,',eq=brightness=-0.07:saturation=1.05'),
 # A Z B G D E, two clips each, 1.6x
 ('c29',0.5,1.6,2,.45,''),('c31',0.5,1.6,2,.5,''),
 ('c24',0.5,1.6,2,.45,''),('c25',0.5,1.6,2,.5,''),
 ('c17',0.5,1.6,2,.4,''),('c19',0.5,1.6,2,.3,''),
 ('c13',0.5,1.6,2,.35,''),('c14',0.5,1.6,2,.5,''),
 ('c11',0.5,1.6,2,.5,''),('c09',0.5,1.6,2,.5,''),
 ('c03',0.5,1.6,2,.5,''),('c02',0.5,1.6,2,.5,''),
 # life montage
 ('c30',1.0,1.3,.4,.5,''),('c21',1.0,1.3,.4,.65,''),('c35',1.0,1.3,.4,.35,''),('c16',1.0,1.3,.4,.4,''),('c34',1.0,1.3,.4,.5,''),
]
os.makedirs(f'{W}/seg', exist_ok=True)
lst = []
for i,(c,ss,sp,d,xf,ex) in enumerate(SEG):
    src = next(f for f in os.listdir(C) if f.startswith(c+'.'))
    out = f'{W}/seg/s{i:02d}.mp4'
    vf = (f"setpts=PTS/{sp},fps=30,scale=-2:1920:flags=lanczos,crop=1080:1920:'(iw-1080)*{xf}':0,setsar=1{ex},format=yuv420p")
    subprocess.run(['ffmpeg','-v','error','-y','-ss',str(ss),'-i',f'{C}/{src}','-vf',vf,'-frames:v',str(round(d*30)),
                    '-an','-c:v','libx264','-preset','medium','-crf','14','-r','30',out],check=True)
    lst.append(f"file '{out}'")
# end card, 3 s
subprocess.run(['ffmpeg','-v','error','-y','-loop','1','-i',f'{W}/end.png','-vf','fps=30,format=yuv420p,fade=t=in:st=0:d=0.3:color=0xE1D9CE',
                '-frames:v','90','-c:v','libx264','-preset','medium','-crf','14',f'{W}/seg/end.mp4'],check=True)
lst.append(f"file '{W}/seg/end.mp4'")
open(f'{W}/list.txt','w').write('\n'.join(lst)+'\n')
subprocess.run(['ffmpeg','-v','error','-y','-f','concat','-safe','0','-i',f'{W}/list.txt','-c','copy',f'{W}/body.mp4'],check=True)
# e/ts overlays + silent audio
fc = ("[0:v][1:v]overlay=0:0:enable='between(t,2,4)'[a];"
      "[a][2:v]overlay=0:0:enable='between(t,2.5,4)'[b];"
      "[b][3:v]overlay=0:0:enable='between(t,4,30)',format=yuv420p[v]")
subprocess.run(['ffmpeg','-v','error','-y','-i',f'{W}/body.mp4','-loop','1','-i',f'{W}/big.png','-loop','1','-i',f'{W}/line.png',
                '-loop','1','-i',f'{W}/corner.png','-f','lavfi','-i','anullsrc=r=48000:cl=stereo','-filter_complex',fc,
                '-map','[v]','-map','4:a','-t','33','-c:v','libx264','-preset','slow','-crf','17','-profile:v','high',
                '-c:a','aac','-b:a','64k','-movflags','+faststart',f'{W}/etc-sunday-towers-reel.mp4'],check=True)
