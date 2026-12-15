# python sheet.py <folder>: joins the previews in a folder into contact sheets of 4 pages
import sys,glob
from PIL import Image
fs=sorted(f for f in glob.glob(sys.argv[1]+'/*_p?.png'))
for n in range(0,len(fs),4):
    ims=[Image.open(f) for f in fs[n:n+4]];w,h=ims[0].size
    s=Image.new('RGB',(w*2+10,h*2+10))
    for i,m in enumerate(ims): s.paste(m,((i%2)*(w+10),(i//2)*(h+10)))
    s.save(sys.argv[1]+'/sheet%d.png'%(n//4))
