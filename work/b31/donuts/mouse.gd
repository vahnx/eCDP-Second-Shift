extends SceneTree
# Plays all three orders through the window's own mouse events (from Modern's menu, in real time) instead of calling the game directly.
# godot --path work/b31/copies/donuts --script <this file> ; about 50 seconds
var g; var p
func _initialize():
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.testing = true # own records are left alone
	g.records = ConfigFile.new()
	g.crew.ensure()
	g.set_language("en")
	p = g.kitchens.donuts
	g.go("modern"); g.modern.sheet = 2
	await rest(0.4)
	await click(Vector2(240,396+74+30))
	print("state ",g.state)
	for i in 2: await rest(0.6); await click(Vector2(423,667))
	var steps = 0
	while g.state=="donuts" and steps<400:
		steps += 1
		if p.phase!="work" or p.busy>0 or p.slide>0:
			if p.phase in ["ask","thanks"] and p.time>0.6: await click(Vector2(256,600))
			await rest(0.05)
			continue
		await act()
		await rest(0.06)
	print("END ",g.state," score ",g.final_score()," faults ",g.faults," strokes ",steps)
	quit()
func rest(s): await create_timer(s).timeout
func send(at,down,moving=false):
	var e = InputEventMouseMotion.new() if moving else InputEventMouseButton.new()
	var q = root.get_final_transform()*at
	e.position = q; e.global_position = q
	if moving: e.button_mask = MOUSE_BUTTON_MASK_LEFT
	else: e.button_index = MOUSE_BUTTON_LEFT; e.pressed = down
	Input.parse_input_event(e)
func click(at): send(at,true); await rest(0.05); send(at,false); await rest(0.05)
func stroke(points,hold=0.0):
	send(p.px(points[0]),true); await process_frame
	for i in range(1,points.size()):
		for k in 5: send(p.px(points[i-1].lerp(points[i],(k+1)/5.0)),true,true); await process_frame
	if hold>0: await rest(hold)
	send(p.px(points[-1]),false); await process_frame
func act():
	var i = p.following() if p.step in ["base","fill","ice","top","case"] else -1
	var w = p.wants(i) if i>=0 else ""
	match p.step:
		"base": await stroke([Vector2(66,54) if w=="round" else Vector2(190,54),p.SPOTS[i]])
		"fill": await stroke([p.SPOTS[i],p.tank(p.TANKS.find(w))],1.5)
		"ice":
			if w=="sugar": await stroke([p.SPOTS[i]]+p.rub_())
			else: await stroke([p.SPOTS[i],p.bowl(p.BOWLS.find(w))],0.6)
		"top":
			if w=="sprinkles": await stroke([p.SPOTS[i],p.DISH],0.5)
			else: await stroke([p.BOTTLES[w]-Vector2(0,24)]+p.zigzag(i))
		"case": await stroke([p.SPOTS[i],p.section(p.tray[i].kind)])
		"bag": await stroke([p.PILES[int(p.large())]-Vector2(0,22),p.bag_at()-Vector2(0,28)])
		"pack": await stroke([p.section(p.missing()[0]),p.SMALL-Vector2(0,34)])
		"close": await stroke([p.bag_at()-Vector2(0,50),p.bag_at()-Vector2(0,20)])
		"out": await stroke([p.BIG-Vector2(20,30),Vector2(248,150)])
		"serve": await stroke([p.BIG+p.place-Vector2(0,20),p.TRAY-Vector2(0,10)])
