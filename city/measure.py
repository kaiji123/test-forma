from pathlib import Path
import subprocess as sp,os,shutil,time,json,zipfile,hashlib,struct,psutil
os.chdir(Path(__file__).resolve().parent)
work=Path('work').resolve()
names=['Blender','Forma','Procedural']
def run(cmd,d):
    start=time.perf_counter()
    p=psutil.Popen(cmd,cwd=d,creationflags=sp.CREATE_NO_WINDOW)
    peak=0
    while p.poll() is None:
        try: peak=max(peak,p.memory_info().peak_wset)
        except psutil.NoSuchProcess: pass
        if time.perf_counter()-start>90:
            p.kill()
            raise TimeoutError(cmd)
        time.sleep(.015)
    assert p.returncode==0,p.returncode
    return dict(wall_ms=(time.perf_counter()-start)*1000,peak_ram=peak)
def digest(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()
def inspect(file):
    b=file.read_bytes()
    j=json.loads(b[20:20+struct.unpack_from('<I',b,12)[0]])
    prim=j['meshes'][0]['primitives'][0]
    assert set(prim['attributes'])=={'POSITION','NORMAL'}
    pos=j['accessors'][prim['attributes']['POSITION']]
    return [round(x,4) for x in pos['min']+pos['max']],j['accessors'][prim['indices']]['count']//3
def package(d,files,suffix=''):
    name=work/(d.name+suffix+'.zip')
    with zipfile.ZipFile(name,'w',zipfile.ZIP_DEFLATED,compresslevel=6) as z:
        for p in files: z.write(p,p.relative_to(d))
    return name.stat().st_size
results={}
for name in names:
    d=work/name
    shutil.copy(Path(os.environ['APPDATA'])/'Godot/export_templates/4.7.2.stable/windows_release_x86_64.exe',d/'Harbor.exe')
    shutil.copy(work/'Harbor.pck',d)
    files=[d/x for x in ['Harbor.exe','Harbor.pck','layout.json']]
    r=results[name]={'runs':[]}
    if name=='Procedural':
        files.extend([d/'recipes.json',d/'generate.mjs'])
        files.extend(p for p in (d/'node_modules/sculta-3d').rglob('*') if p.is_file())
        (d/'play.cmd').write_text('@echo off\ncd /d "%~dp0"\nif exist data\\23.glb goto play\nnode generate.mjs || exit /b 1\n:play\nHarbor.exe\n')
        files.append(d/'play.cmd')
        r['shared_node_zip']=package(d,files,'-shared-node')
        shutil.copy(shutil.which('node'),d/'node.exe')
        files.append(d/'node.exe')
        r['node_bytes']=(d/'node.exe').stat().st_size
        r['generation']=[run([str(d/'node.exe'),'generate.mjs'],d) for _ in range(3)]
    glbs=[d/'data'/f'{i}.glb' for i in range(24)]
    if name!='Procedural': files.extend(glbs)
    r['glb_bytes']=sum(f.stat().st_size for f in glbs)
    r['payload_bytes']=r['glb_bytes'] if name!='Procedural' else (d/'recipes.json').stat().st_size
    r['pck_bytes']=(d/'Harbor.pck').stat().st_size
    r['exe_bytes']=(d/'Harbor.exe').stat().st_size
    r['zip_bytes']=package(d,files)
    r['installed_bytes']=sum(p.stat().st_size for p in set(files+glbs))
    r['triangles']=sum(inspect(p)[1] for p in glbs)
    for f in glbs:
        assert inspect(f)[0]==inspect(work/'Blender/data'/f.name)[0]
        if name=='Procedural': assert digest(f)==digest(work/'Forma/data'/f.name)
    print(name,r,flush=True)
    run([str(d/'Harbor.exe'),'--quit-after','30','--','--shot'],d)
    shutil.copy(d/'view.png',name+'.png')
for i in range(3):
    for name in names[i:]+names[:i]:
        d=work/name
        out=d/'result.json'
        before=out.stat().st_mtime_ns if out.exists() else None
        stats=run([str(d/'Harbor.exe'),'--quit-after','740','--','--bench'],d)
        assert out.stat().st_mtime_ns!=before
        stats.update(json.loads(out.read_text()))
        results[name]['runs'].append(stats)
        print(name,stats,flush=True)
        Path('results.json').write_text(json.dumps(results,indent=2))
