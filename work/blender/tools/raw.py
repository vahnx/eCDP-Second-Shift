"""PNG captures -> raw 256x192 lower screens for numpy, and clean backgrounds without the moving props."""
from PIL import Image
import glob,os
def low(n):return Image.open(f'cap/{n}.png').convert('RGB').crop((0,384,512,768)).resize((256,192),0)
b=low('tip_012').copy();b.paste(low('s_fries_bag').crop((0,33,256,105)),(0,33));b.paste(low("tip_000").crop((0,105,256,192)),(0,105))
b.save('cap/bg_table.png')
# no lift picture shows the fryer without the basket, but the empty oil bath of fries_vat does
f=low('s_fries_vat').copy();f.paste(low('s_f225').crop((0,40,60,130)),(0,40));f.save('cap/bg_fryer.png')
for n in ['tip','pour','lift']:
    for q in glob.glob(f'cap/{n}_*.png'):
        k=os.path.basename(q)[:-4];open(f'cap/{k}.bin','wb').write(low(k).tobytes())
for n in('bg_table','bg_fryer'):open(f'cap/{n}.bin','wb').write(Image.open(f'cap/{n}.png').tobytes())
