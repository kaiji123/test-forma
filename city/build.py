import json, pathlib, shutil, subprocess, os
from pathlib import Path
root=Path(__file__).resolve().parent
os.chdir(root)
work=Path('work')
work.mkdir(exist_ok=True)
models=[]
for i in range(24):
    cols=3+i%4
    rows=4+i//4
    width=6.8+(i%3)*.35
    height=rows*1.65+.7
    dx=width/cols
    dims=[width,height,4.8]
    hole=[round(dx*.63,5),.94,6]
    points=[[round((x-(cols-1)/2)*dx,5),round((y-(rows-1)/2)*1.65,5),0] for x in range(cols) for y in range(rows)]
    fmt=lambda v: '('+','.join(map(str,v))+')'
    code='tower = box'+fmt(dims)+' | cut(box'+fmt(hole)+', at=['+','.join(map(fmt,points))+'])'
    models.append(dict(dims=dims,hole=hole,points=points,code=code))
for name in ['Blender','Forma','Procedural']:
    d=work/name
    d.mkdir(exist_ok=True)
    (d/'data').mkdir(exist_ok=True)
    (d/'layout.json').write_text(json.dumps([m['dims'] for m in models]))
(work/'models.json').write_text(json.dumps(models))
for name in ['Forma','Procedural']:
    d=work/name
    (d/'recipes.json').write_text(json.dumps([m['code'] for m in models]))
    shutil.copy('generate.mjs',d)
    subprocess.run(['npm.cmd','install','--prefer-offline','--ignore-scripts','--no-audit','--no-fund','sculta-3d@0.4.6'],cwd=d,check=True)
subprocess.run(['node','generate.mjs'],cwd=work/'Forma',check=True)
subprocess.run([os.getenv('BLENDER',r'D:\Blender\blender.exe'),'-b','--factory-startup','--python-exit-code','1','-P','blender.py'],check=True)
