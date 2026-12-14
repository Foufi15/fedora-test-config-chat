import os, pathlib, shutil, sys, tempfile, json, datetime
P=pathlib.Path; home=P.home(); cfg=P(os.environ.get('XDG_CONFIG_HOME',home/'.config')); state=P(os.environ.get('XDG_STATE_HOME',home/'.local/state'))/'fedora-minimal'; repo=P(__file__).resolve().parents[1]
targets={cfg/'hypr':repo/'config/hypr',cfg/'waybar':repo/'config/waybar',cfg/'wofi':repo/'config/wofi',cfg/'mako':repo/'config/mako',cfg/'ghostty':repo/'config/ghostty',cfg/'quickshell/fedora-minimal':repo/'config/quickshell',home/'.local/share/fedora-minimal/bin':repo/'bin'}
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
if sys.argv[1]=='rollback':
 snaps=sorted(state.glob('backup-*'))
 if not snaps: sys.exit('No backup found')
 snap=snaps[-1]; print('Restoring',snap); restore(snap); snap.rename(snap.with_name('restored-'+snap.name)); sys.exit(0)
state.mkdir(parents=True,exist_ok=True)
snap=P(tempfile.mkdtemp(prefix='backup-'+datetime.datetime.now().strftime('%Y%m%d-%H%M%S-'),dir=state)); records=[]
for i,p in enumerate(targets):
 records.append({'path':str(p),'exists':exists(p)})
 if exists(p): copy(p,snap/str(i))
(snap/'manifest.json').write_text(json.dumps(records))
try:
 for p,src in targets.items(): remove(p); copy(src,p)
 h=cfg/'hypr'; (h/('hyprland.conf' if int(os.environ['FM_MINOR'])>=55 else 'hyprland.lua')).unlink()
 (h/'shell-mode').write_text('fallback' if os.environ.get('FM_MODE')=='--fallback' else 'auto')
except BaseException:
 restore(snap); raise
print('Backup:',snap)
