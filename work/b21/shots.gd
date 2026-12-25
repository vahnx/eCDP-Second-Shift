extends SceneTree
# Draws every MGR Mode screen in one language: ... --script work/b21/shots.gd -- <folder> <language>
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
func snap(name):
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
	var c = g.crew
	var m = g.mgr
	c.add("みり",10)
	c.add("かなえ",11)
	c.add("Nick",3)
	for i in 3:
		for e in [["id","SV3819"],["age","22"],["store","160700"]]:
			g.records.set_value("crew%d" % i,e[0],e[1])
	g.records.set_value("crew","started",true)
	g.go("mgr")
	await snap("menu")
	for k in ["verify","wifi","entry","layout","none"]:
		m.chosen = k
		await snap("menu_"+k)
	m.open("entry")
	await snap("entry")
	m.form = {"id":"AB12C3","name":"Ab","face":7,"age":"21","store":"160700"}
	for k in ["id","twice","name","face","age","store","confirm","ask","saved"]:
		m.show(k)
		if k in ["id","name"]:
			m.typed = "AB"
		if k=="name":
			await snap("kana")
			m.last = "は"
			m.hira = false
			await snap("kata")
			m.kana = false
			m.upper = false
		await snap(k)
	m.doomed = 0
	for k in ["pick","delete","erased","layout","wifi"]:
		m.show(k)
		await snap(k)
	m.said = 9
	m.mode = "layout"
	await snap("layout_saved")
	m.said = 0
	m.show("wifi")
	for k in ["send","set"]:
		m.chosen = k
		await snap("wifi_"+k)
	for k in ["settings","card","send","link","closed"]:
		m.show(k)
		m.clock = 0
		await snap(k)
	m.show("settings")
	m.zone = 1
	await snap("settings_any")
	m.ranking()
	await snap("ranking")
	for n in [0,1]:
		c.put(0,"ses",n,95)
		c.put(0,"sec",n,100)
	c.put(0,"passed",1,1)
	c.put(0,"status",1,3)
	c.verify()
	await snap("verify")
	c.area = 2
	await snap("takeoff")
	c.asking = true
	await snap("takeoff_ask")
	c.sign_off()
	await snap("takeoff_sent")
	c.leave_manager()
	c.top = 0
	g.go("history")
	await snap("history")
	for p in g.problems:
		print("PROBLEM ",p)
	print("DONE ",code)
	quit()
