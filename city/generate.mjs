import {exportMesh} from 'sculta-3d';
import fs from 'node:fs';
const recipes=JSON.parse(fs.readFileSync('recipes.json','utf8'));
fs.mkdirSync('data',{recursive:true});
for(const [i,code] of recipes.entries()){
  const bytes=await exportMesh(code,'glb');
  fs.writeFileSync('data/'+i+'.glb',bytes);
}
