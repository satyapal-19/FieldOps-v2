# python preview.py <filter> <out folder>: one PNG per PDF page, for checking
import sys,glob,os,pymupdf
here=os.path.dirname(os.path.abspath(__file__))
for f in glob.glob(os.path.join(here,'..','*%s*.pdf'%sys.argv[1])):
    d=pymupdf.open(f)
    for i,p in enumerate(d):
        o=os.path.join(sys.argv[2],os.path.basename(f)[:-4]+'_p%d.png'%(i+1)); p.get_pixmap(dpi=110).save(o); print(o)
