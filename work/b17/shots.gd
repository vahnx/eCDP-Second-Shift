extends SceneTree
# Draws the crew screens in one language: ... --script work/b17/shots.gd -- <folder> <language>
var g
var out
var code
func _initialize():
	var a = OS.get_cmdline_user_args()
	out = a[0]
	code = a[1]
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	run()
func snap(name,age=0.1):
	g.age = age
	g.queue_redraw()
	await process_frame
	await process_frame
	root.get_texture().get_image().save_png("%s/%s_%s.png" % [out,code,name])
func run():
	await process_frame
	g.testing = true
	g.set_process(false)
	g.tunes.music(-1)
	g.records.clear()
	g.set_language(code)
	g.crew.add("Miri",10)
	g.crew.add("",11)
	g.crew.add("Nick",0)
	g.crew.put(0,"passed",2,1)
	g.crew.put(2,"passed",2,1)
	g.go("main")
	for t in ["history","mgr","challenge"]:
		g.tile = t
		g.selected = true
		await snap("main_"+t)
	g.go("history")
	await snap("list")
	for i in 16:
		g.records.set_value("crew%d" % (i%10),"avatar",i)
		g.records.set_value("crew%d" % (i%10),"name","Crew%d" % i)
		for n in 20: g.crew.put(i%10,"ses",n,(i*37+n*11)%101)
		for n in 12:
			g.crew.put(i%10,"sec",n,100 if (i+n)%3==0 else (i*13+n*7)%100)
			g.crew.put(i%10,"passed",n,1 if n<i*7%13 else 0)
	g.records.set_value("crew1","name","")
	g.records.set_value("crew","now",1)
	await snap("full")
	for n in 20: g.crew.put(1,"ses",n,100 if n%2 else 45)
	for n in 11: g.crew.put(1,"soc",n,n%2)
	for n in 12: g.crew.put(1,"status",n,[0,3,0,2][n%4])
	g.go("chart")
	for n in 12:
		g.crew.area = n
		g.crew.first = 0
		await snap("area%02d" % n)
	g.crew.area = 8
	g.crew.first = 5
	await snap("area_end")
	g.crew.area = 2
	g.crew.put(1,"status",2,g.crew.READ)
	await snap("takeoff")
	g.message("This training is not ready yet")
	await snap("message")
	for p in g.problems:
		print("PROBLEM ",p)
	print("DONE ",code)
	quit()
