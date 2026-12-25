extends RefCounted
# Plays any Self Study activity from a table of steps (see bacon.gd and fish.gd). main.gd forwards input and drawing.
# All places in a table are pixels of the original lower screen (256 x 192), written with at() and box(), so they can be
# compared with ecdp-rust directly. The finger itself has to reach the goal, as in the original.
# kind: tap (press inside area), take (the same, the item is in the hand from then on), carry (bring the item into area),
#       hold (keep the item inside area for `time` seconds), count (count down from `time`), clock (run `time` down fast)
# from: where the item is at first, as the place of the finger that holds it. pick: where it can be picked up there,
#       if that is not around it. hit: where it can be picked up after it was moved, relative to the finger.
# spr: picture of the item and the finger's place inside it. rest: the same while it was not touched yet, false for none.
# img: the picture behind. out: the picture behind once the item has left its place. low: the item is never drawn lower.
# keep: the finger stays on the item for the next step. glide: moving onto the item picks it up too (not out of its box).
# slip: letting go halfway shows the hint, which costs points. Pressing next to the item or goal always does.
# carry_hint: a shown hint is charged on the next step instead. enter: the station scrolls in from this side.
# film: pictures of the lower screen played for `play` seconds before the step counts. fade: fade out while playing.
# loop: small pictures shown in turn at a place. dark: the step fades in. left: the item stays here while playing.
# side: a tap step that the Right (1) or Left (-1) key also finishes. mark: `wait` steps count from the end of this step.
# kind wait: nothing to do until `time` seconds after the mark, for food that cooks while the player is elsewhere.
# rows: the item only moves between these two heights. grab: it keeps its distance from the finger. span: how far left it goes.
# finger: the finger has to reach the goal, not the item. near: how close a finger still counts as holding after an animation.
# turn: pictures of an item that turns over between two places, as [axis, start, end, pictures]. safe: touching here is free.
# flick: a quick stroke to the right lets the item slide on by itself. height: it starts as high as the last one was left.
# glider: [picture, grab point, from, to] moves while playing.
# show: where the hint points, if that is not the goal. still: a loose picture that belongs to the background.

var g
var steps = []
var step = 0
var time = 0.0
var quiet = 0.0
var hinted = false
var held = false
var active = false # false once a step completes mid-touch, so lifting the finger does nothing
var moved = false # the item has left its place
var pos = Vector2.ZERO
var item = Vector2.ZERO
var kept = 0.0 # seconds the item was held in place
var playing = -1.0
var shift = Vector2.ZERO # from the finger to the item, for steps with grab
var sliding = false # flicked, so it moves by itself
var trail = [] # the last sixth of a second of a stroke
var clock = 0.0
var marked = 0.0

static func at(x,y):
	return Vector2(x*2,y*2+384)

static func box(x,y,w,h):
	# Centred on x, y like the areas in ecdp-rust.
	return Rect2(x*2-w,y*2-h+384,w*2,h*2)

func _init(game,table):
	g = game
	steps = table

func start():
	step = 0
	sliding = false
	marked = 0.0
	clock = 0.0
	hinted = false
	held = false
	active = false
	begin()

func begin():
	time = 0.0
	quiet = 0.0
	kept = 0.0
	playing = -1.0
	moved = false
	shift = Vector2.ZERO
	var last = item.y
	item = now().get("from",Vector2.ZERO)
	g.noise(now(),true)
	if now().kind=="count":
		g.bell(0x3d)
	if now().has("height") and last>384:
		item.y = clampf(last,410,744)
	sliding = sliding and now().has("flick")
	if not now().has("from"):
		held = false
	elif held:
		held = steps[step-1].kind=="take" or close().has_point(pos)
		if held:
			active = true
			grip(pos)
			if now().kind=="hold":
				check(pos)

func now():
	return steps[step]

func grip(p):
	# The item follows the finger.
	moved = true
	var s = now()
	item = p+shift
	if s.has("rows"):
		item.y = clampf(p.y,s.rows[0],s.rows[1])
	item.x = maxf(item.x,s.get("span",-INF))

func close():
	return Rect2(now().near.position+item,now().near.size) if now().has("near") else reach()

func reach():
	# Where the item can be picked up.
	var s = now()
	if not moved and s.has("pick"):
		return s.pick
	var r = s.hit
	r.position += item
	r.position.x = maxf(r.position.x,-r.size.x/2) # never centred beyond the edge
	return r

func arrive():
	# The step is done. Play its animation first if it has one.
	g.noise(now())
	if not now().get("keep",false):
		held = false
		active = false
	if now().has("play"):
		playing = 0.0
	else:
		advance()

func advance():
	var s = now()
	if s.has("mark"):
		marked = clock
	g.earn(s.get("pts",0))
	if not s.has("carry_hint"):
		if hinted:
			g.fault(s.get("cost",0))
		hinted = false
	step += 1
	if step==steps.size():
		held = false
		g.go("finish")
	else:
		begin()

func right_key():
	side_key(1)

func left_key():
	side_key(-1)

func side_key(way):
	if now().get("side",0)==way and playing<0:
		arrive()

func process(dt):
	time += dt
	clock += dt
	if playing>=0:
		playing += dt
		if playing>=now().play:
			advance()
		return
	var s = now()
	if s.kind=="count" or s.kind=="clock":
		if time>=(s.time if s.kind=="count" else s.time/60.0+0.25):
			advance()
		return
	if s.kind=="wait":
		if clock-marked>=s.time:
			advance()
		return
	if sliding:
		moved = true
		item.x += 1200*dt
		check(item)
		return
	if s.kind=="hold" and held and s.area.has_point(pos):
		if kept==0:
			g.bell(g.noises.DRIP)
		kept += dt
		quiet = 0.0
		if kept>=s.time:
			arrive()
		return
	quiet += dt
	if quiet>g.HINT_AFTER and not (held and s.has("flick")):
		hinted = true

func wrong():
	hinted = true
	quiet = maxf(quiet,g.HINT_AFTER+0.01)

func press(p):
	pos = p
	active = playing<0 and not sliding and not now().kind in ["count","clock","wait"]
	held = false
	if not active:
		held = now().get("keep",false) and playing>=0 # touching again during the animation
		return
	var s = now()
	trail = [[clock,p]]
	if s.has("safe") and s.safe.has_point(p):
		return
	if s.kind=="tap" or s.kind=="take":
		if s.area.has_point(p):
			held = s.kind=="take"
			arrive()
		else:
			wrong()
	elif reach().has_point(p):
		held = true
		if s.has("grab"):
			shift = Vector2(item.x-p.x,0)
		grip(p)
		check(p if s.has("finger") else item)
	else:
		wrong()

func move(p):
	var old = pos
	pos = p
	if playing>=0 or not active and not held:
		return
	var s = now()
	if not s.has("from"):
		return
	if not held:
		if s.has("glide") and (moved or s.get("rest",true)) and reach().has_point(p):
			held = true
		else:
			return
	active = true
	trail.append([clock,p])
	# Look along the way too, so a quick stroke does not jump over a small goal.
	var n = maxi(1,int(old.distance_to(p)/12))
	for i in n:
		var q = old.lerp(p,(i+1.0)/n)
		grip(q)
		if check(q if s.has("finger") else item):
			return

func check(p):
	var s = now()
	if s.kind=="hold":
		if not s.area.has_point(p):
			kept = 0.0
			wrong()
	elif s.area.has_point(p):
		arrive()
		return true
	return false

func release(p):
	if playing<0 and active and held:
		var before = step
		move(p)
		if before!=step or playing>=0:
			held = false
			active = false
			return
		if now().has("flick"):
			while trail.size()>1 and clock-trail[0][0]>1.0/6:
				trail.pop_front()
			var way = p-trail[0][1]
			sliding = way.x>20 and absf(way.y)<20
			if sliding:
				g.bell(g.noises.FLICK[g.state])
		if now().has("slip") or now().kind=="hold":
			wrong()
		elif not sliding:
			g.message(now().hint)
		if now().kind=="hold":
			item = now().from
			moved = false
			kept = 0.0
	held = false
	active = false

func sprite(key,where):
	g.draw_texture(g.picture(key),where)

func place():
	# Where the item is drawn.
	return Vector2(item.x,minf(item.y,now().get("low",768)))

func thing(s,where,offset=Vector2.ZERO):
	if not s.has("spr"):
		return
	var look = s.spr if moved else s.get("rest",s.spr)
	if moved and s.has("turn"):
		var t = s.turn
		look = t[3][int(round(clampf(inverse_lerp(t[1],t[2],item[t[0]]),0,1)*(t[3].size()-1)))]
	if look:
		var key = look[0]
		if look.size()>2: # several pictures shown in turn
			key += str(int(time*6)%look[2])
		sprite(key,where-look[1]+offset)

func draw():
	var s = now()
	if playing>=0:
		draw_play(s)
	elif s.has("enter") and time<0.3:
		var x = int(512*s.enter*(1-smoothstep(0.0,0.3,time)))
		var before = steps[step-1]
		g.scene(before.get("out",before.img),Vector2(x-512*s.enter,0))
		g.scene(s.img,Vector2(x,0))
		thing(s,place(),Vector2(x,0))
	else:
		g.scene(s.out if moved and s.has("out") else s.img)
		if s.has("loop"):
			sprite(s.loop[0]+str(int(time*8)%s.loop[2]),s.loop[1])
		if s.has("still"):
			sprite(s.still[0],s.still[1])
		if s.kind=="count":
			var digit = s.digits+str(clampi(ceili(s.time-time),1,s.time))
			sprite(digit,s.where-g.picture(digit).get_size()/2)
		elif s.kind=="clock":
			g.clock(maxi(0,s.time-int(time*60)))
		elif s.has("spr"):
			thing(s,place())
	if s.has("dark") and time<0.4:
		g.draw_rect(Rect2(0,0,512,768),Color(0,0,0,1-time/0.4))
	if playing>=0 or not s.has("hint"):
		return
	if s.kind=="hold" and held:
		g.banner(g.filled("Drain   %.1f / 5 s",kept))
		g.draw_rect(Rect2(0,365,512*kept/s.time,6),g.gold)
	elif quiet>g.HINT_AFTER or g.ttl>0:
		g.banner(s.hint)
		if not s.has("area"):
			return
		var goal = s.get("show",s.area.get_center())
		if s.has("from") and not held and fmod(time,3.0)<1.5:
			goal = reach().get_center()
		g.pulse(goal.clamp(Vector2(24,410),Vector2(488,744)))

func draw_play(s):
	var f = playing/s.play
	g.scene(s.get("after",s.img))
	if s.has("film"):
		sprite(s.film[0]+str(mini(s.film[1]-1,int(f*s.film[1]))),Vector2(0,384))
	if s.has("left"): # the item stays here meanwhile
		sprite(s.spr[0],s.left-s.spr[1])
	if s.has("glider"):
		sprite(s.glider[0],s.glider[2].lerp(s.glider[3],f)-s.glider[1])
	if s.has("fade"):
		g.draw_rect(Rect2(0,0,512,768),Color(0,0,0,clampf(f*1.6-0.6,0,1)))
