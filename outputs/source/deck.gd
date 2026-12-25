extends RefCounted
# Sound Test, our own addition: a list of tracks and a panel with the one playing.
# Portrait uses the usual 512 x 768. In a wide window it switches the canvas to 960 x 540 and puts them side by side.
# The game holds two archives. The second repeats much of the first, so only what sounds different is listed from it.
# The game has no song titles, only numbers. These are our own, after the place where each one plays (ecdp-rust Docs, "Sound").
const TALL = Vector2i(512,768)
const WIDE = Vector2i(960,540)
const ROW = 54.0
const HEAD = 34.0
const SPARE = [[0,1,2,3,4],[0,1,2,4,5,7,8,21,22,23,24,29,31,32,33,51,61,69,70,77,80,81,82,83,88,89,119,120,122]]
const UNKNOWN = "Place not known"
const SONGS = {
	2:["Reading the Guide",["SOC Guide"]],
	3:["On Shift",["Movie","Eggs","English Muffins","Lot & Lobby","Front Counter","Drive-Thru"]],
	4:["Main Menu",["Home","Self Check"]],
	5:["Choose a Challenge",["McDonald's quiz challenge."]],
	6:["Against the Clock",["McDonald's quiz challenge."]],
	8:["Final Score",["McDonald's quiz challenge."]],
	9:["Study Time",["Self Study","SOC Guide","Recognition Chart","MGR Mode"]],
	10:["Sandwich Rush",["Cheeseburger","Big Mac","Quarter Pounder","Filet-O-Fish","Egg McMuffin"]]}
const EFFECTS = {
	0:["Highlight","Menus"],1:["Confirm","Menus"],2:["Select","Menus"],3:["Back","Menus"],5:["Scroll","Menus"],
	7:["Wrong","Self Check"],8:["Correct","Self Check"],9:["New question","Self Check"],10:["Countdown","Self Check"],
	12:["Finish","Self Study"],13:["High score","McDonald's quiz challenge."],14:["Low score","McDonald's quiz challenge."],
	107:["Timer","UHC (UHC Table)"],108:["Tray","UHC (UHC Table)"],109:["Tray","UHC (UHC Table)"],
	113:["Fair score","McDonald's quiz challenge."],116:["Select","McDonald's quiz challenge."],117:["Start","McDonald's quiz challenge."],
	119:["Correct","McDonald's quiz challenge."],120:["Wrong","McDonald's quiz challenge."],122:["Perfect score","Self Check"]}
# The other effects belong to one activity each: first, last, activity.
const GROUPS = [[15,33,"French Fries"],[34,39,"Hashbrowns"],[40,47,"Fish Portions"],[48,60,"Clamshell Grill"],[61,61,"Canadian Bacon"],
	[62,74,"Prep Table"],[75,85,"Eggs"],[86,90,"English Muffins"],[91,91,"Eggs"],[92,92,"English Muffins"]]
const night = Color("0d1930")
const panel = Color("1f3557")
const line = Color("33507c")
const pale = Color("a9bddb")
var g
var tab = 0
var lists = [[],[]] # [archive, number], or a heading
var chosen = [1,1] # the row of each tab
var heard = null # [tab, row] in the panel
var loop = false
var playing = false
var top = 0.0 # how far the list is scrolled
var speed = 0.0
var grip = "" # what the finger holds: list or volume
var moved = false
var last = 0.0

func _init(game):
	g = game
	for t in 2:
		lists[t].append("In the game")
		for n in [11,123][t]:
			lists[t].append([0,n])
		lists[t].append("Spare versions")
		for n in SPARE[t]:
			lists[t].append([1,n])

func title(t,entry):
	var n = entry[1]
	if t==0:
		if entry[0]==1:
			return g.filled("Spare Song %d",n)
		return g.translated(note_of(SONGS[n][0])) if SONGS.has(n) else g.filled("Unknown Song %d",n)
	return g.translated(note_of(EFFECTS[n][0] if EFFECTS.has(n) else group(n)))

func group(n):
	for e in GROUPS:
		if n>=e[0] and n<=e[1]:
			return e[2]
	return "Unknown sound"

func place(t,entry):
	var n = entry[1]
	if entry[0]==1:
		return g.translated(note_of("Hidden in the game files"))
	if t==0 and SONGS.has(n):
		return " · ".join(SONGS[n][1].map(func(s): return g.translated(note_of(s))))
	if t==1 and EFFECTS.has(n):
		return g.translated(note_of(EFFECTS[n][1]))
	return g.translated(note_of("Self Study" if t==1 and group(n)!="Unknown sound" else UNKNOWN))

func note_of(s):
	# While testing, report wording without a translation.
	if g.testing and g.lang!="en" and not g.strings.has(s):
		g.problems[g.lang+" missing: "+s] = true
	return s

func seconds(t,entry):
	var e = g.sound.banks[entry[0]].groups[t][entry[1]]
	return 1.25/e[1]*e[2]

func wide():
	return g.get_window().content_scale_size==WIDE

func adapt(leaving=false):
	var w = g.get_window()
	var want = WIDE if not leaving and w.size.x>w.size.y*1.15 else TALL
	if w.content_scale_size!=want:
		w.content_scale_size = want
		top = clampf(top,0,most())
		grip = ""

func open():
	stop()
	speed = 0.0
	adapt()

func places():
	if wide():
		return {"all":Rect2(0,0,960,540),"back":Rect2(16,12,60,44),"head":Rect2(84,12,356,44),"card":Rect2(16,70,424,236),
			"keys":Rect2(16,322,424,72),"volume":Rect2(16,418,424,48),"tabs":Rect2(456,12,488,48),"list":Rect2(456,70,488,428),"foot":Rect2(456,502,488,30)}
	return {"all":Rect2(0,0,512,768),"back":Rect2(16,12,60,44),"head":Rect2(84,12,344,44),"card":Rect2(16,66,480,206),
		"keys":Rect2(16,284,480,68),"volume":Rect2(16,358,480,44),"tabs":Rect2(16,410,480,48),"list":Rect2(16,466,480,270),"foot":Rect2(16,738,480,28)}

func keys(r):
	# Loop, previous, play, next.
	var w = (r.size.x-36)/4
	return range(4).map(func(i): return Rect2(r.position.x+i*(w+12),r.position.y,w,r.size.y))

func slider(r):
	return Rect2(r.position.x+128,r.position.y,r.size.x-150,r.size.y)

func high(e):
	return HEAD if e is String else ROW

func offset(row):
	var y = 0.0
	for i in row:
		y += high(lists[tab][i])
	return y

func most():
	return maxf(0,offset(lists[tab].size())-places().list.size.y)

func row_at(p):
	var y = p.y-places().list.position.y+top
	for i in lists[tab].size():
		y -= high(lists[tab][i])
		if y<0:
			return i
	return -1

func reveal():
	var y = offset(chosen[tab])
	var h = places().list.size.y
	if y-HEAD<top:
		top = y-HEAD
	elif y+ROW>top+h:
		top = y+ROW-h
	top = clampf(top,0,most())
	speed = 0.0

func stop():
	playing = false
	g.sound.halt()

func start(row):
	chosen[tab] = row
	heard = [tab,row]
	var e = lists[tab][row]
	g.sound.play(e[0],tab,e[1])
	playing = true

func toggle():
	if playing:
		stop()
	else:
		start(chosen[tab])

func step(by):
	var n = lists[tab].size()
	var row = posmod(chosen[tab]+by,n)
	while lists[tab][row] is String:
		row = posmod(row+by,n)
	start(row)
	reveal()

func show_tab(t):
	if t!=tab:
		tab = t
		top = 0.0
		reveal()

func set_volume(p):
	var r = slider(places().volume)
	g.sound.gain = clampf((p.x-r.position.x)/r.size.x,0,1)
	g.tunes.gain = g.sound.gain

func press(p):
	var r = places()
	grip = ""
	moved = false
	last = p.y
	if r.list.has_point(p):
		grip = "list"
		moved = absf(speed)>60 # a touch that catches the moving list does not choose
		speed = 0.0
	elif slider(r.volume).grow_individual(16,0,16,0).has_point(p):
		grip = "volume"
		set_volume(p)

func move(p):
	if grip=="volume":
		set_volume(p)
	elif grip=="list":
		if absf(p.y-g.origin.y)>10:
			moved = true
		if moved and p.y!=last:
			top = clampf(top+last-p.y,0,most())
			speed = (last-p.y)*60
			last = p.y

func release(p):
	var r = places()
	var was = grip
	grip = ""
	if was=="volume":
		return
	if was=="list":
		if not moved and r.list.has_point(p):
			var row = row_at(p)
			if row>=0 and not lists[tab][row] is String:
				if playing and heard==[tab,row]:
					stop()
				else:
					start(row)
		return
	if r.back.grow(8).has_point(p):
		g.back()
		return
	var k = keys(r.keys)
	for i in 4:
		if k[i].grow(4).has_point(p) and k[i].grow(4).has_point(g.origin):
			match i:
				0: loop = not loop
				1: step(-1)
				2: toggle()
				3: step(1)
			return
	if r.tabs.has_point(p):
		show_tab(int(p.x>=r.tabs.get_center().x))

func key(e):
	# Mouse wheel and keyboard. True when it was used.
	if e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		top = clampf(top+(-ROW if e.button_index==MOUSE_BUTTON_WHEEL_UP else ROW),0,most())
		speed = 0.0
	elif e.is_action_pressed("ui_down",true):
		step(1)
	elif e.is_action_pressed("ui_up",true):
		step(-1)
	elif e.is_action_pressed("ui_accept"):
		toggle()
	elif e.is_action_pressed("ui_left") or e.is_action_pressed("ui_right"):
		show_tab(1-tab)
	else:
		return false
	g.queue_redraw()
	return true

func process(dt):
	adapt()
	if grip=="list":
		speed *= pow(0.01,dt)
	elif speed!=0:
		var to = clampf(top+speed*dt,0,most())
		speed = 0.0 if to==top or absf(speed)<8 else speed*pow(0.04,dt)
		top = to
	if playing and g.sound.elapsed>g.sound.duration+0.1:
		if loop:
			var e = lists[heard[0]][heard[1]]
			g.sound.play(e[0],heard[0],e[1])
		else:
			playing = false

func say(s,x,y,w,size,color,align="l",rows=1,gap=22):
	# Text that is translated already.
	var f = g.fit(s,w,rows,gap,size,11,g.font)
	if align=="l" and g.rtl():
		align = "r"
	g.write(f,x,y,w,align,g.font,color)
	return f.lines.size()

func words(s,x,y,w,size,color,align="l"):
	say(g.translated(note_of(s)),x,y,w,size,color,align)

func plate(r,color,radius=14,edge=null):
	var style = StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(radius)
	if edge!=null:
		style.border_color = edge
		style.set_border_width_all(2)
	g.draw_style_box(style,r)

func time(t):
	return "%d:%02d" % [int(t)/60,int(t)%60]

func bars(at,h,color):
	# Small level bars that move while something sounds.
	for i in 4:
		var tall = h*(0.25+0.75*absf(sin(g.sound.elapsed*(5.1+i*1.7)+i*1.3))) if playing and g.sound.voices.size()>0 else h*0.2
		g.draw_rect(Rect2(at.x+i*7,at.y-tall,5,tall),color)

func icon(i,c,color):
	match i:
		0:
			g.draw_arc(c,12,-PI*0.12,PI*1.5,32,color,3,true)
			g.draw_colored_polygon(PackedVector2Array([c+Vector2(-1,-20),c+Vector2(11,-12),c+Vector2(-1,-4)]),color)
		1,3:
			var d = -1 if i==1 else 1
			g.draw_colored_polygon(PackedVector2Array([c+Vector2(-9*d,-12),c+Vector2(8*d,0),c+Vector2(-9*d,12)]),color)
			g.draw_rect(Rect2(c.x+(8 if d>0 else -12),c.y-12,4,24),color)
		2:
			if playing:
				g.draw_rect(Rect2(c-Vector2(11,11),Vector2(22,22)),color)
			else:
				g.draw_colored_polygon(PackedVector2Array([c+Vector2(-9,-14),c+Vector2(15,0),c+Vector2(-9,14)]),color)

func draw():
	var r = places()
	g.draw_rect(r.all,night)
	draw_list(r) # first, so that the rest covers the rows that stick out
	g.draw_rect(Rect2(r.list.position.x,0,r.list.size.x,r.list.position.y),night)
	g.draw_rect(Rect2(r.list.position.x,r.list.end.y,r.list.size.x,r.all.size.y-r.list.end.y),night)
	plate(r.back,panel)
	var c = r.back.get_center()
	g.draw_polyline(PackedVector2Array([c+Vector2(5,-10),c+Vector2(-6,0),c+Vector2(5,10)]),Color.WHITE,4,true)
	words("Sound Test",r.head.position.x,r.head.position.y+32,r.head.size.x,28,g.gold,"c")
	draw_card(r.card)
	var k = keys(r.keys)
	for i in 4:
		var on = i==2 or i==0 and loop
		plate(k[i],g.gold if on else panel)
		icon(i,k[i].get_center(),g.ink if on else Color.WHITE)
	var v = slider(r.volume)
	var y = v.get_center().y
	words("Volume",r.volume.position.x+4,y+6,108,17,pale)
	plate(Rect2(v.position.x,y-4,v.size.x,8),line,4)
	plate(Rect2(v.position.x,y-4,maxf(8,v.size.x*g.sound.gain),8),g.gold,4)
	g.draw_circle(Vector2(v.position.x+v.size.x*g.sound.gain,y),12,Color.WHITE)
	plate(r.tabs,panel)
	var half = Vector2(r.tabs.size.x/2,r.tabs.size.y)
	for i in 2:
		var at = r.tabs.position+Vector2(half.x*i,0)
		if i==tab:
			plate(Rect2(at,half).grow(-4),g.gold,11)
		words(["Music","Effects"][i],at.x+10,at.y+31,half.x-20,20,g.ink if i==tab else Color.WHITE,"c")
	words("Titles are our own, not official",r.foot.position.x,r.foot.position.y+19,r.foot.size.x,13,pale,"c")

func draw_card(r):
	plate(r,panel,18)
	var x = r.position.x+20
	var w = r.size.x-40
	var y = r.position.y+(8 if wide() else 0)
	if heard==null:
		words("Tap a track to play it",x,r.get_center().y+8,w,24,Color.WHITE,"c")
		return
	var e = lists[heard[0]][heard[1]]
	words("Now playing" if playing else "Tap a track to play it",x,y+32,w-120,15,g.gold)
	bars(Vector2(r.end.x-46,y+34),20,g.gold)
	say(title(heard[0],e),x,y+76,w,32,Color.WHITE)
	say(place(heard[0],e),x,y+106,w,16,pale,"l",2,21)
	var whole = maxf(g.sound.duration,0.1)
	var now = clampf(g.sound.elapsed,0,whole) if playing else 0.0
	var track = Rect2(x,r.end.y-52,w,8)
	plate(track,line,4)
	if now>0:
		plate(Rect2(track.position,Vector2(maxf(8,w*now/whole),8)),g.gold,4)
	g.draw_string(ThemeDB.fallback_font,Vector2(x,r.end.y-18),time(now),HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color.WHITE)
	g.draw_string(ThemeDB.fallback_font,Vector2(x,r.end.y-18),length(whole),HORIZONTAL_ALIGNMENT_RIGHT,w,16,pale)

func length(t):
	return time(t) if t>=1 else "< 0:01"

func draw_list(r):
	var y = r.list.position.y-top
	var x = r.list.position.x
	var w = r.list.size.x-14
	for i in lists[tab].size():
		var e = lists[tab][i]
		var h = high(e)
		if y+h>r.list.position.y and y<r.list.end.y:
			if e is String:
				words(e,x+6,y+23,w-12,15,g.gold)
			else:
				var on = playing and heard==[tab,i]
				plate(Rect2(x,y+2,w,h-5),panel if on or i==chosen[tab] else Color("162744"),12,g.gold if on else null)
				if on:
					bars(Vector2(x+16,y+36),20,g.gold)
				else:
					g.draw_string(ThemeDB.fallback_font,Vector2(x+8,y+33),"%02d" % e[1],HORIZONTAL_ALIGNMENT_CENTER,42,16,pale)
				say(title(tab,e),x+60,y+34,w-140 if tab==0 else w-76,20,g.gold if on else Color.WHITE)
				if tab==0:
					g.draw_string(ThemeDB.fallback_font,Vector2(x+w-72,y+33),time(seconds(tab,e)),HORIZONTAL_ALIGNMENT_RIGHT,58,16,pale)
		y += h
	var all = offset(lists[tab].size())
	if most()>0:
		var tall = maxf(36,r.list.size.y*r.list.size.y/all)
		plate(Rect2(r.list.end.x-7,r.list.position.y+(r.list.size.y-tall)*top/most(),5,tall),line,2)
