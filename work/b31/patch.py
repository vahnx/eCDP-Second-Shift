# Second batch of Build 30: hooks for McNuggets, Drinks & Coffee and Donuts in Modern. Applied once.
import pathlib, shutil
S=pathlib.Path('outputs/source')
def edit(name,pairs):
    t=(S/name).read_bytes().decode()
    for a,z in pairs:
        assert t.count(a)==1,(name,t.count(a),a); t=t.replace(a,z)
    (S/name).write_bytes(t.encode())
K=['nuggets','drinks','donuts']; T=['Chicken McNuggets','Drinks & Coffee','Donuts']
q=''.join(f',"{k}"' for k in K)
edit('main.gd',[
 ('"happy","rush"] # in the order','"happy","rush"'+q+'] # in the order'),
 ('const drafts = ["mcrib","hotcakes","happy","rush"]','const drafts = ["mcrib","hotcakes","happy","rush"'+q+']'),
 ('"rush":preload("res://rush.gd").new(self),','"rush":preload("res://rush.gd").new(self),'+''.join(f'"{k}":preload("res://{k}.gd").new(self),' for k in K)),
 ('"rush":10,"pickup":-1','"rush":10,"nuggets":10,"drinks":3,"donuts":3,"pickup":-1'),
 ('"rush":"modern",','"rush":"modern",'+''.join(f'"{k}":"modern",' for k in K)),
 ('	tap(modern.NEXT.get_center().x,modern.NEXT.get_center().y)\n	assert(modern.sheet==1)\n','	for i in modern.sheets()-1:\n		tap(modern.NEXT.get_center().x,modern.NEXT.get_center().y)\n		assert(modern.sheet==i+1)\n'),
 ('	assert(kitchens.rush.test())\n','	assert(kitchens.rush.test())\n'+''.join(f'	assert(kitchens.{k}.test())\n' for k in K)),
])
edit('modern.gd',[('["rush","Drive-Thru Rush"],','["rush","Drive-Thru Rush"],\n	'+','.join(f'["{k}","{t}"]' for k,t in zip(K,T))+',')])
for k,t in zip(K,T):
    assert not (S/f'{k}.gd').exists()
    (S/f'{k}.gd').write_text(f'''extends "res://shift.gd"
# {t} in Modern. PLACEHOLDER: only the hooks exist. Replace all of this; keep title(), words(), run() and test().
const CARDS = [["{t}","Coming soon","",""]]

func title(): return "{t}"
func cards(): return CARDS
func words(): return [title(),CARDS[0][1]]
func icon(at): g.draw_texture(g.picture("r_small_{k}"),at)
func deal(): return [{{}},{{}},{{}}]
func card_press(_p): pass # nothing to play yet

# Called by test_modern in main.gd: has to play the whole activity without a mistake and end in the state "finish".
func run():
	g.go("{k}")

func test(): return true
''',encoding='utf-8',newline='\n')
    shutil.copy(S/'en/r_small_pickup.png',S/f'en/r_small_{k}.png')
