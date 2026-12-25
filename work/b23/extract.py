# Takes the films and their titles out of the supplied game file into work/b23/mods:  python work/b23/extract.py
import sys;sys.path[:0]=['work/b17']
from rom import rom
R=rom()
for f in R.files:
 if f.endswith('.mods') or 'soc_mtc' in f:open('work/b23/mods/'+f.split('/')[-1],'wb').write(R.read(f))
