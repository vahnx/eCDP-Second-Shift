# Build 30: hooks for four new Modern activities (McRib, Hotcakes, Happy Meal, Drive-Thru Rush) and a second page in Modern's menu. Applied once.
import pathlib, shutil
S=pathlib.Path('outputs/source')
def edit(name,pairs):
    b=(S/name).read_bytes(); crlf=b'\r\n' in b; t=b.decode().replace('\r\n','\n')
    for a,z in pairs:
        assert t.count(a)==1,(name,t.count(a),a); t=t.replace(a,z)
    (S/name).write_bytes((t.replace('\n','\r\n') if crlf else t).encode())
K=['mcrib','hotcakes','happy','rush']; T=['McRib','Hotcakes','Happy Meal','Drive-Thru Rush']
edit('main.gd',[
 ('const remakes = ["flurry","shaker","pizza"]','const remakes = ["flurry","shaker","pizza","mcrib","hotcakes","happy","rush"] # in the order of LIST in modern.gd'),
 ('const drafts = []','const drafts = ["mcrib","hotcakes","happy","rush"]'),
 ('"pizza":preload("res://pizza.gd").new(self),','"pizza":preload("res://pizza.gd").new(self),'+''.join(f'"{k}":preload("res://{k}.gd").new(self),' for k in K)),
 ('"pizza":10,"pickup":-1','"pizza":10,"mcrib":10,"hotcakes":3,"happy":3,"rush":10,"pickup":-1'),
 ('"pizza":"modern",','"pizza":"modern",'+''.join(f'"{k}":"modern",' for k in K)),
 ('		var row = modern.row(i).get_center()\n		go("home")\n		tap(230,540)\n		assert(state=="modern")\n','		var row = modern.row(i).get_center()\n		go("home")\n		tap(230,540)\n		assert(state=="modern")\n		modern.sheet = i/modern.ROWS\n'),
 ('		assert(state=="modern")\n		tap(256,row.y)\n		tap(40,185)\n','		assert(state=="modern" and modern.sheet==i/modern.ROWS)\n		tap(256,row.y)\n		tap(40,185)\n'),
 ('	tap(256,modern.row(remakes.size()).get_center().y)\n','	modern.sheet = 0\n	tap(modern.NEXT.get_center().x,modern.NEXT.get_center().y)\n	assert(modern.sheet==1)\n	tap(256,modern.row(remakes.size()).get_center().y)\n'),
 ('	assert(kitchens.pizza.test())\n','	assert(kitchens.pizza.test())\n'+''.join(f'	assert(kitchens.{k}.test())\n' for k in K)),
])
edit('modern.gd',[
 ('["pizza","Personal Pizza"],','["pizza","Personal Pizza"],\n	'+','.join(f'["{k}","{t}"]' for k,t in zip(K,T))+','),
 ('const PITCH = 74\n','const PITCH = 74\nconst ROWS = 4 # on one page\nconst PREV = Rect2(196,694,72,66)\nconst NEXT = Rect2(420,694,72,66)\n'),
 ('var on = -1\n','var on = -1\nvar sheet = 0 # the page of the list\n'),
 ('func row(i): return Rect2(130,396+PITCH*i,362,60)','func sheets(): return ceili(LIST.size()/float(ROWS))\nfunc row(i): return Rect2(130,396+PITCH*(i%ROWS),362,60)\nfunc shown(): return range(sheet*ROWS,mini(LIST.size(),(sheet+1)*ROWS))'),
 ('	for i in LIST.size():\n		if Rect2(20,390+PITCH*i,476,72)','	for i in shown():\n		if Rect2(20,390+PITCH*(i%ROWS),476,72)'),
 ('		g.back()\n','		g.back()\n	elif PREV.has_point(p) and sheet>0 or NEXT.has_point(p) and sheet<sheets()-1:\n		sheet += 1 if NEXT.has_point(p) else -1\n		g.sound.play(0,1,1)\n		g.queue_redraw()\n'),
 ('	for i in LIST.size():\n		var r = row(i)','	for i in shown():\n		var r = row(i)'),
 ('	g.part("study",0,692,80,76,Vector2(0,692))','	for k in [[PREV,-1,sheet>0],[NEXT,1,sheet<sheets()-1]]:\n		if k[2]:\n			var c = k[0].get_center()\n			g.draw_circle(c,28,Color.WHITE)\n			g.draw_circle(c,25,PINK)\n			g.draw_colored_polygon(PackedVector2Array([c+Vector2(13*k[1],0),c+Vector2(-7*k[1],-13),c+Vector2(-7*k[1],13)]),Color.WHITE)\n	say("%d / %d" % [sheet+1,sheets()],Rect2(280,704,128,46),24,INK,1,"c",true)\n	g.part("study",0,692,80,76,Vector2(0,692))'),
])
for k,t in zip(K,T):
    (S/f'{k}.gd').write_text(f'''extends "res://shift.gd"
# {t} in Modern. PLACEHOLDER: only the hooks exist, see HANDOFF.md, "Build 30". Replace all of this; keep title(), words(), run() and test().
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
