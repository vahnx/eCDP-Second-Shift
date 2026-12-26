# Third batch of Build 30: hooks for Snack Wraps and Apple Pies in Modern. Applied once.
import pathlib, shutil
S=pathlib.Path('outputs/source')
def edit(name,pairs):
    t=(S/name).read_bytes().decode()
    for a,z in pairs:
        assert t.count(a)==1,(name,t.count(a),a); t=t.replace(a,z)
    (S/name).write_bytes(t.encode())
K=['wraps','pies']; T=['Snack Wraps','Apple Pies']
q=''.join(f',"{k}"' for k in K)
edit('main.gd',[
 ('"drinks","donuts"] # in the order','"drinks","donuts"'+q+'] # in the order'),
 ('"drinks","donuts"] # Modern activities','"drinks","donuts"'+q+'] # Modern activities'),
 ('"donuts":preload("res://donuts.gd").new(self),','"donuts":preload("res://donuts.gd").new(self),'+''.join(f'"{k}":preload("res://{k}.gd").new(self),' for k in K)),
 ('"donuts":3,"pickup":-1','"donuts":3,"wraps":10,"pies":3,"pickup":-1'),
 ('"donuts":"modern",','"donuts":"modern",'+''.join(f'"{k}":"modern",' for k in K)),
 ('\tassert(kitchens.donuts.test())\n','\tassert(kitchens.donuts.test())\n'+''.join(f'\tassert(kitchens.{k}.test())\n' for k in K)),
])
edit('modern.gd',[('["donuts","Donuts"],','["donuts","Donuts"],\n\t'+','.join(f'["{k}","{t}"]' for k,t in zip(K,T))+',')])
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
