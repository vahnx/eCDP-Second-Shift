extends RefCounted
# Shared by the screens made since Build 20: sprites from a sheet at the DS's own size, places in DS pixels
# (256 x 192 for each screen; DOWN moves them to the lower one), lettering, and words on buttons.
const DOWN = 192
const PINK = Color("de3983")
const WINE = Color("bd2073")
const DARK = Color("8b0841")
const GREY = Color("626262")
const PALE = Color("cdcdcd")
const ROSE = Color("ffa4cd")
var g
var sheet
var art
var clock = 0.0 # frames since the screen opened, for the moving pictures

func _init(game,key,script):
	g = game
	sheet = key
	art = script.SHEET

func near(p,x,y,w,h):
	return absf(p.x-x)<w/2.0 and absf(p.y-y)<h/2.0

func ds(p):
	return p/2-Vector2(0,DOWN)

func frame(name,t=clock,once=false):
	var frames = art[name]
	if frames.size()==1:
		return frames[0]
	var length = 0
	for e in frames:
		length += e[2]
	t = minf(t,length-1) if once else fmod(t,length)
	for e in frames:
		t -= e[2]
		if t<0:
			return e
	return frames[-1]

func pic(name,x,y,lower=0,t=clock,once=false,tint=Color.WHITE,scale=1.0):
	var f = frame(name,t,once)
	if f[0].size.x>0:
		g.draw_texture_rect_region(g.picture(sheet),Rect2((Vector2(x,y+lower)+f[1]*scale)*2,f[0].size*2*scale),f[0],tint)

func back(key,lower=0):
	# A whole screen, kept at the DS's size or twice that.
	g.draw_texture_rect(g.picture(key),Rect2(0,lower*2,512,384),false)

func known(s):
	if g.testing and g.lang!="en" and not g.strings.has(s):
		g.problems[g.lang+" missing: "+s] = true

func text(s,x,y,w,color,lower=0,align="c",live=false):
	# One line; y is its middle.
	g.crew.text(s,x,y-7,w,align,color,lower,24,live)

func lines(s,x,y,w,color,lower=0,gap=13,shadow=null,live=false):
	# Centred lines around y.
	if not live:
		known(s)
	var all = (s if live else g.translated(s)).split("\n")
	for i in all.size():
		var at = y+gap*i-gap*(all.size()-1)/2.0
		if shadow!=null:
			text(all[i],x+1,at+1,w,shadow,lower,"c",true)
		text(all[i],x,at,w,color,lower,"c",true)

func word(s,box,size=30,color=PINK,rows=1,lower=0,align="l",edge=Color.WHITE):
	# Words of a button whose own were taken off: box in DS pixels, in the round lettering.
	known(s)
	if not g.loaded_fonts.has("round"):
		g.loaded_fonts["round"] = load("res://fonts/round.ttf")
	var f = g.loaded_fonts["round"] if g.lang in g.drawn else g.rounded
	for c in g.translated(s):
		if not f.has_char(c.unicode_at(0)):
			f = g.rounded
	var found = g.fit(g.translated(s),box.size.x*2,rows,box.size.y*2/rows,size,11,f)
	var n = found.lines.size()
	var y = (box.position.y+lower)*2+box.size.y-(n-1)*found.gap/2+found.size*0.36
	g.write(found,box.position.x*2,y,box.size.x*2,align,f,color,edge,3)

func home(name="back",x=16,y=169):
	pic(name,x,y,DOWN)
	if g.lang!="en":
		var pink = name.ends_with("_on")
		g.draw_rect(Rect2((x-12)*2,(y+7+DOWN)*2,58,17),Color("f6b4d5") if pink else Color.WHITE)
		text("Back",x+3,y+14,27,WINE if pink else Color("5b5b5b"),DOWN)
