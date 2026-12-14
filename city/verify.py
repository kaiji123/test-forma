from PIL import Image,ImageChops
from pathlib import Path
import zipfile,io,json,statistics
data=json.loads(Path('results.json').read_text())
for name,r in data.items():
 print(name,len(r['runs']))
 if r['runs']:
  print({k:round(statistics.median(s[k] for s in r['runs']),3) for k in r['runs'][0] if k!='gpu'})
 a=Image.open('Blender.png').convert('RGB')
 b=Image.open(name+'.png').convert('RGB')
 d=ImageChops.difference(a,b)
 print('changed pixels',sum(p!=(0,0,0) for p in d.get_flattened_data()),'max difference',d.getextrema())
 with zipfile.ZipFile('work/'+name+'.zip') as z:
  print('assets',sum(f.compress_size for f in z.infolist() if f.filename.endswith(('.glb','recipes.json'))))
  print('zip integrity', z.testzip())
print('identical',Path('Forma.png').read_bytes()==Path('Procedural.png').read_bytes())
