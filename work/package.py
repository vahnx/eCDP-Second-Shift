from pathlib import Path
import sys,zipfile
p=Path('outputs');src=Path(sys.argv[1]) if len(sys.argv)>1 else p/'source' # the copy a build was exported from

with zipfile.ZipFile(p/'eCDP-Second-Shift-source.zip','w',8) as z:
 for f in list(src.rglob('*'))+[p/'README.md',p/'Godot-LICENSE.txt',p/'Fonts-LICENSE.txt']:
  if f.is_file() and '.godot' not in f.parts and f.name!='export_credentials.cfg':z.write(f,Path('source')/f.relative_to(src) if src in f.parents else f.relative_to(p))
with zipfile.ZipFile(p/'eCDP-Second-Shift-source.zip') as z:
 print(z.testzip(),len(z.namelist()))
 print([x for x in z.namelist() if not x.startswith('source/en/')])
