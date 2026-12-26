extends "res://shift.gd"
# The menu of Modern, our remake: what the original does not have. Original itself never leads here.
const LIST = [["flurry","McFlurry"],["shaker","Shaker Fries"],["pizza","Personal Pizza"],
	["mcrib","McRib"],["hotcakes","Hotcakes"],["happy","Happy Meal"],["rush","Drive-Thru Rush"],
	["nuggets","Chicken McNuggets"],["drinks","Drinks & Coffee"],["donuts","Li'L Donuts"],
	["wraps","Snack Wraps"],["pies","Apple Pies"],["pickup","Pickup"]]
const PITCH = 74
const ROWS = 4 # on one page
const PREV = Rect2(196,694,72,66)
const NEXT = Rect2(420,694,72,66)
const CHOOSE = "Choose what to make"
const BEST = "Best  %d"
const NEW = "New!"
var on = -1
var sheet = 0 # the page of the list

func words(): return ["Modern","Pickup",CHOOSE,BEST,NEW]

func sheets(): return ceili(LIST.size()/float(ROWS))
func row(i): return Rect2(130,396+PITCH*(i%ROWS),362,60)
func shown(): return range(sheet*ROWS,mini(LIST.size(),(sheet+1)*ROWS))

func at(p):
	for i in shown():
		if Rect2(20,390+PITCH*(i%ROWS),476,72).has_point(p):
			return i
	return -1

func press(p): on = at(p)

func move(p):
	if on!=at(p):
		on = -1

func release(p):
	var i = on
	on = -1
	if p.x<92 and p.y>690:
		g.back()
	elif PREV.has_point(p) and sheet>0 or NEXT.has_point(p) and sheet<sheets()-1:
		sheet += 1 if NEXT.has_point(p) else -1
		g.sound.play(0,1,1)
		g.queue_redraw()
	elif i>=0 and i==at(p):
		g.sound.play(0,1,1)
		if LIST[i][0]=="pickup":
			g.round_no = 0
			g.score = 0
			g.new_ticket()
		else:
			g.activity = LIST[i][0]
			g.go(LIST[i][0])

func draw():
	g.draw_texture_rect_region(plain("study"),Rect2(0,0,512,384),Rect2(0,0,512,384))
	say(CHOOSE,Rect2(40,174,432,38),24,Color.WHITE)
	say("Modern",Rect2(168,318,332,52),44,Color.WHITE,1,"r",false,round_font())
	g.draw_texture(g.picture("x_floor"),Vector2(0,384))
	for i in shown():
		var r = row(i)
		if on==i:
			g.draw_texture(g.picture("r_row_on"),r.position-Vector2(13,9))
		else:
			g.draw_texture(g.picture("r_row"),r.position)
		g.draw_texture(g.picture("r_small_"+LIST[i][0]),Vector2(34,r.position.y-6))
		if on==i: # the pen covers the score
			say(LIST[i][1],Rect2(r.position+Vector2(20,8),Vector2(210,44)),24,INK,1,"l")
			continue
		var best = g.records.get_value(LIST[i][0],"best",-1)
		say(LIST[i][1],Rect2(r.position+Vector2(20,8),Vector2(210,44)),24,INK,1,"l")
		var words_ = NEW if best<0 else "%d / 5" % best if LIST[i][0]=="pickup" else g.filled(BEST,[best])
		say(words_,Rect2(r.position+Vector2(236,8),Vector2(112,44)),20,PINK,1,"c",best>=0)
	for k in [[PREV,-1,sheet>0],[NEXT,1,sheet<sheets()-1]]:
		if k[2]:
			var c = k[0].get_center()
			g.draw_circle(c,28,Color.WHITE)
			g.draw_circle(c,25,PINK)
			g.draw_colored_polygon(PackedVector2Array([c+Vector2(13*k[1],0),c+Vector2(-7*k[1],-13),c+Vector2(-7*k[1],13)]),Color.WHITE)
	say("%d / %d" % [sheet+1,sheets()],Rect2(280,704,128,46),24,Color.WHITE,1,"c",true)
	g.part("study",0,692,80,76,Vector2(0,692))
