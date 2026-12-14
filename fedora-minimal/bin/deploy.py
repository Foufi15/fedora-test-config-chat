import os, pathlib, re, shutil, subprocess, sys, tempfile, json, datetime
P=pathlib.Path; home=P.home(); cfg=P(os.environ.get('XDG_CONFIG_HOME',home/'.config')); state_home=P(os.environ.get('XDG_STATE_HOME',home/'.local/state')); state=state_home/'fedora-minimal'; repo=P(__file__).resolve().parents[1]
# Replaced on every install.
targets={cfg/'hypr':repo/'config/hypr',cfg/'waybar':repo/'config/waybar',cfg/'wofi':repo/'config/wofi',cfg/'mako':repo/'config/mako',cfg/'ghostty':repo/'config/ghostty',home/'.local/share/fedora-minimal/bin':repo/'bin'}
# Starting points the user then owns (by hand or through the DMS settings window): only created when missing,
# so neither install nor rollback ever changes an existing one.
# user.* stay under ~/.config because the Hyprland configs load them from there.
seeds={home/'.config/fedora-minimal/user.conf':repo/'config/user/user.conf',home/'.config/fedora-minimal/user.lua':repo/'config/user/user.lua'}
if os.environ.get('FM_MODE')=='dms': seeds|={**{cfg/'dms'/n:repo/'config/dms'/n for n in ('settings.json','plugin_settings.json','plugins.lock.json')},state_home/'dms/session.json':repo/'config/dms/session.json'}
def exists(p): return p.exists() or p.is_symlink()
def remove(p):
 if p.is_symlink() or p.is_file(): p.unlink()
 elif p.is_dir(): shutil.rmtree(p)
def copy(a,b):
 b.parent.mkdir(parents=True,exist_ok=True)
 if a.is_symlink(): b.symlink_to(os.readlink(a))
 elif a.is_dir(): shutil.copytree(a,b,symlinks=True)
 else: shutil.copy2(a,b)
def restore(snap):
 records=json.loads((snap/'manifest.json').read_text())
 for i,r in reversed(list(enumerate(records))):
  p=P(r['path']); remove(p)
  if r['exists']: copy(snap/str(i),p)
def verify(conf):
 # Hyprland exits 0 even for a broken config, so only the printed verdict counts.
 r=subprocess.run(['Hyprland','--verify-config','-c',str(conf)],stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,timeout=60)
 if not re.search(r'^config ok\s*$',r.stdout,re.M): raise RuntimeError('Hyprland rejects the configuration:\n'+r.stdout[-3000:])
if sys.argv[1]=='rollback':
 snaps=sorted(state.glob('backup-*'))
 if not snaps: sys.exit('No backup found')
 snap=snaps[-1]; print('Restoring',snap); restore(snap); snap.rename(snap.with_name('restored-'+snap.name)); sys.exit(0)
state.mkdir(parents=True,exist_ok=True)
snap=P(tempfile.mkdtemp(prefix='backup-'+datetime.datetime.now().strftime('%Y%m%d-%H%M%S%f-'),dir=state)); records=[]
for i,p in enumerate(targets):
 records.append({'path':str(p),'exists':exists(p)})
 if exists(p): copy(p,snap/str(i))
(snap/'manifest.json').write_text(json.dumps(records))
try:
 for p,src in targets.items(): remove(p); copy(src,p)
 for p,src in seeds.items():
  if not exists(p): copy(src,p)
 h=cfg/'hypr'; lua=int(os.environ['FM_MINOR'])>=55
 (h/('hyprland.conf' if lua else 'hyprland.lua')).unlink()
 (h/'shell-mode').write_text(os.environ.get('FM_MODE','fallback'))
 verify(h/('hyprland.lua' if lua else 'hyprland.conf'))
except BaseException:
 restore(snap); snap.rename(snap.with_name('failed-'+snap.name)); print('Installation failed; previous configuration restored.',file=sys.stderr); raise
print('Backup:',snap)
