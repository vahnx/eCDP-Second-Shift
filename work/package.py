from pathlib import Path
import zipfile
p=Path('outputs')
with zipfile.ZipFile(p/'eCDP-Remastered-source.zip','w',8) as z:
 for f in list((p/'source').rglob('*'))+[p/'README.md',p/'Godot-LICENSE.txt',p/'Fonts-LICENSE.txt']:
  if f.is_file() and '.godot' not in f.parts and f.name!='export_credentials.cfg':z.write(f,f.relative_to(p))
with zipfile.ZipFile(p/'eCDP-Remastered-source.zip') as z:
 print(z.testzip(),len(z.namelist()))
 print([x for x in z.namelist() if not x.startswith('source/en/')])
