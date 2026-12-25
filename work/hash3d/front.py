"""The front bars of the rack, which hide what stands behind them -> add/blank/k_bars.png. Which bars was measured in the films."""
from PIL import Image
b=Image.open('outputs/source/blank/k_table.png').convert('RGB');S=Image.new('RGBA',b.size);n=0
for x0,y0,x1,y1 in((130,130,233,137),(130,138,237,145),(130,146,242,166)):
    for y in range(y0,y1+1):
        for x in range(x0,x1+1):
            r,g,c=p=b.getpixel((x,y))
            # grey and cream only: not the tan table, its shadow or the green glass
            if max(p)-min(p)<34 and r>=g-2:S.putpixel((x,y),p+(255,));n+=1
S.save('work/hash3d/add/blank/k_bars.png');print(n,'pixels')
t=Image.new('RGB',b.size,(255,0,255));t.paste(S,(0,0),S);t.crop((120,95,256,192)).resize((1360,970),0).save('work/hash3d/_m.png')
