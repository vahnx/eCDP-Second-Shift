# One time change for Build 10: sau.gd serves Sausage, 10:1, 4:1 and Teriyaki Patty. Already applied.
p='outputs/source/sau.gd';s=open(p,encoding='utf8',newline='').read();crlf='\r\n' in s;s=s.replace('\r\n','\n');assert 'KINDS' not in s
def r(a,b,n=1):
 global s;assert s.count(a)==n,(s.count(a),a);s=s.replace(a,b)
r('# Sausage Patty, sixth Self Study activity.','# Sausage, 10:1, 4:1 and Teriyaki Patty: the four activities at the grill and freezer.')
r('# 10:1, 4:1 and Teriyaki Patty use the same grill and freezer, so this table can be the start for them.\n','''# season: shake the item once over each of the spots, in order.
# KINDS holds what differs. Points and costs of the other three are from ecdp-rust (see RUST-REFERENCE.md), and the
# points were all seen on the supplied game. Their shelves and timers were measured there. Pictures that look the same are shared (s_*).

const KINDS = {
	"sau":{"k":"s_","rows":4,"raise":[3,1],"lay":[4,3],"lower":[3,1],"hands":true,"towel":[4,2],"shelf":[3,1],"timer":[3,1],
		"area":Rect2(120,430,104,136),"clock":Vector2(146,458),"name":"SAUS"},
	"ten":{"k":"t_","rows":4,"raise":[2,1],"lay":[2,1],"lower":[3,1],"hands":true,"season":[2,1],"towel":[3,1],"shelf":[3,1],"timer":[3,1],
		"area":Rect2(120,430,104,136),"clock":Vector2(146,458),"name":"10:1","path":Vector2(116,458),
		"spots":[Vector2(248,600),Vector2(172,600),Vector2(168,562),Vector2(242,562),Vector2(236,524),Vector2(164,524),Vector2(160,486),Vector2(230,486)]},
	"four":{"k":"f_","rows":3,"raise":[4,2],"lay":[4,3],"lower":[4,2],"hands":true,"season":[4,2],"towel":[4,2],"shelf":[4,2],"timer":[8,6],
		"area":Rect2(20,430,100,136),"clock":Vector2(62,454),"name":"4:1","path":Vector2(120,470),
		"spots":[Vector2(246,588),Vector2(166,588),Vector2(162,544),Vector2(240,544),Vector2(234,500),Vector2(158,500)]},
	"teri":{"k":"k_","rows":4,"raise":[4,2],"lay":[4,3],"lower":[4,2],"hands":false,"towel":[4,2],"shelf":[4,2],"timer":[4,2],
		"area":Rect2(198,430,104,136),"clock":Vector2(280,446),"name":"TERI"}
}
''')
r('''func _init(game):
	g = game
''','''var spot = 0 # patties seasoned so far
var shaken = 0.0 # seconds the current shake still takes

func _init(game,kind="sau"):
	g = game
	var v = KINDS[kind]
	var k = v.k
	var low_row = 0 if v.rows==4 else -12 # the front row of the bigger patties lies further back
''')
r('"play":1.9,"pts":3,"cost":1,"hint":"Tap the green button to raise','"play":1.9,"pts":v.raise[0],"cost":v.raise[1],"hint":"Tap the green button to raise')
r('"spr":"s_pat","from":Vector2(256,624),"grab":Vector2(42,32)','"spr":k+"pat","from":Vector2(256,624),"grab":Vector2(42,32) if v.rows==4 else Vector2(46,40)')
r('"spr":"s_pat","from":Vector2(430,624),"grab":Vector2(42,32)','"spr":k+"pat","from":Vector2(430,624),"grab":Vector2(42,32) if v.rows==4 else Vector2(46,40)')
r('"film":["s_lay",8],"play":1.67,"pts":4,"cost":3','"film":[k+"lay",8],"play":1.67,"pts":v.lay[0],"cost":v.lay[1]')
r('"img":"s_raw","goal":Vector2(222,748),"film":["s_close",11],"play":1.9,"pts":3,"cost":1','"img":k+"raw","goal":Vector2(222,748),"film":[k+"close",11],"play":1.9,"pts":v.lower[0],"cost":v.lower[1]')
r('"film":["s_cook",15]','"film":[k+"cook",15]')
r('''front left of the grill"}
	]
''','''front left of the grill"}
	]
	if not v.hands:
		steps.remove_at(6)
	if v.has("season"):
		steps.append({"kind":"take","img":k+"c0","from":Vector2(262,664),"keep":true,"pts":v.season[0],"cost":v.season[1],"hint":"Pick up the seasoning shaker"})
		steps.append({"kind":"season","img":k+"n0","spr":k+"shaker","from":Vector2(262,680),"grab":Vector2(26,68),"spots":v.spots,"path":[k+"path",v.path],"pts":v.season[0],"cost":v.season[1],"hint":"Shake once over each patty, along the arrow"})
''')
r('var row = ["s_c","s_d"][c]','var row = k+"cd"[c]\n\t\tvar film = k+"pq"[c]')
r('"area":Rect2(136+x,626,100,100)','"area":Rect2(136+x,626+low_row,100,100)')
r('[["s_p0","s_q0"][c],5]','[film+"0",5]')
r('for i in 2:\n\t\t\tsteps','for i in v.rows-2:\n\t\t\tsteps')
r('Vector2([182,178][i]+x-[0,2][i]*(1-c),[662,624][i])','''Vector2(([182,178] if v.rows==4 else [176])[i]+x-([0,2] if v.rows==4 else [-4])[i]*(1-c),([662,624] if v.rows==4 else [644])[i])''')
r('[[["s_p1","s_p2"],["s_q1","s_q2"]][c][i],5]','[film+str(i+1),5]')
r('"img":row+"3","spr":"s_tools","from":Vector2(174+x-4*(1-c),586)','"img":row+str(v.rows-1),"spr":"s_tools","from":Vector2(174+x-4*(1-c),586) if v.rows==4 else Vector2(172+x+2*(1-c),600)')
r('"img":row+"4","spr":"s_load","from":Vector2(174+x-4*(1-c),534),"grab":Vector2(80,60)','"img":row+str(v.rows),"spr":k+"load","from":Vector2(174+x-4*(1-c),534) if v.rows==4 else Vector2(172+x+2*(1-c),548),"grab":Vector2(80,60) if v.rows==4 else Vector2(80,68)')
r('"img":"s_e0"','"img":k+"e0"')
r('"fade":true,"pts":4,"cost":2,"late":5','"fade":true,"pts":v.towel[0],"cost":v.towel[1],"late":5')
r('"img":"s_uhc","enter":true,"spr":"s_box"','"img":k+"uhc","enter":true,"spr":k+"box"')
r('"area":Rect2(120,430,104,136),"pts":3,"cost":1,"hint":"Slide the tray into the empty SAUS shelf"','"area":v.area,"pts":v.shelf[0],"cost":v.shelf[1],"hint":"Slide the tray into the empty "+v.name+" shelf"')
r('"img":"s_uhc2","goal":Vector2(146,458),"pts":3,"cost":1,"hint":"Tap the SAUS timer"','"img":k+"uhc2","goal":v.clock,"pts":v.timer[0],"cost":v.timer[1],"hint":"Tap the "+v.name+" timer"')
r('	heading = 0\n	shift','	heading = 0\n	spot = 0\n	shaken = 0.0\n	shift')
r('if held and now().kind=="carry":','if held and now().kind in ["carry","season"]:')
r('	quiet += dt\n','	shaken = maxf(0,shaken-dt)\n	quiet += dt\n')
r('''		"wipe":
			if not s''','''		"season":
			if shaken>0:
				pass
			elif not Rect2(s.spots[spot]-Vector2(32,40),Vector2(64,72)).has_point(h):
				low = -1.0
			elif low<0:
				low = h.y
			else:
				low = minf(low,h.y)
				if h.y-low>=5:
					low = -1.0
					spot += 1
					if spot==s.spots.size():
						arrive()
					else:
						shaken = 0.27
						quiet = 0.0
		"wipe":
			if not s''')
r('''		"take":
			return Vector2(256,560)
''','''		"take":
			return Vector2(256,560)
		"season":
			return s.spots[spot]
''')
r('''		if s.has("still") and not moved:''','''		if s.has("path"):
			sprite(s.path[0],s.path[1])
		if s.has("still") and not moved:''')
r('''	if s.has("enter") and time<0.4:''','''	if shaken>0:
		for i in 9: # falling grains
			g.draw_rect(Rect2(hand()+Vector2(-16+i*4,-2+fmod(i*7+(0.27-shaken)*90,24)),Vector2(2,2)),Color("d8c060"))
	if s.has("enter") and time<0.4:''')
r('g.scene(s.img if s.img!="s_open" else "s_grill")','g.scene(s.img)')
open(p,'w',encoding='utf8',newline='').write(s.replace('\n','\r\n') if crlf else s)
