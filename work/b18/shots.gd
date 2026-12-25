extends SceneTree
# Draws the Self Check screens in one language, and every question to see that it fits:
# ... --script work/b18/shots.gd -- <folder> <language>
var g
var c
var out
var code
func _initialize():
	var a = OS.get_cmdline_user_args()
	out = a[0]
	code = a[1]
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	run()
func snap(name,save=true):
	g.queue_redraw()
	await process_frame
	await process_frame
	if save:
		root.get_texture().get_image().save_png("%s/%s_%s.png" % [out,code,name])
func ask(cat,q,mode="ask",time=400,picked=-1):
	c.cat = cat
	c.asked = range(10)
	c.n = q
	c.order = [0,1,2,3]
	c.mode = mode
	c.time = time
	c.used = 500
	c.picked = picked
func run():
	await process_frame
	g.testing = true
	g.set_process(false)
	g.tunes.music(-1)
	g.records.clear()
	g.set_language(code)
	c = g.check
	g.go("exercise")
	await snap("exercise")
	g.tile = "check"
	g.selected = true
	g.age = 0.1
	await snap("tile")
	g.go("check")
	await snap("list")
	for i in 3:
		c.top = [0,4,8][i]
		c.chosen = c.top+[1,2,3][i]
		await snap("list%d" % i)
	for i in 12:
		c.cat = i
		c.mode = "start"
		c.time = 0
		await snap("start%02d" % i,i in [0,7])
	c.mode = "count"
	c.time = 30
	await snap("count",code=="en")
	for i in 12:
		for q in 10:
			ask(i,q)
			await snap("q%02d_%d" % [i,q],code=="en" or q==i%10 or i==8 and q==7)
	ask(3,2,"mark",0,0)
	await snap("right")
	ask(3,2,"mark",0,2)
	await snap("wrong")
	ask(3,2,"mark",0,-1)
	c.used = c.LIMIT
	await snap("timeout")
	c.mode = "finish"
	c.time = 20
	await snap("finish")
	c.mode = "result"
	for r in [0,2,10]:
		c.right = r
		c.time = 100
		await snap("result%d" % r)
	c.time = 5
	await snap("result_early",code=="en")
	for p in g.problems:
		print("PROBLEM ",p)
	print("DONE ",code)
	quit()
