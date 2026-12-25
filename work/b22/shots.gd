extends SceneTree
# Draws the Challenge screens in one language: ... --script work/b22/shots.gd -- <folder> <language>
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
func put(q,k):
	var e = g.quizzes[q.course][k]
	q.round_[mini(q.marks.size(),9)] = [e[0],int(e[1]),[e[3],e[2],e[4]],1]
func run():
	await process_frame
	g.testing = true
	g.set_process(false)
	g.tunes.music(-1)
	g.set_language(code)
	var q = g.quiz
	g.go("challenge")
	q.veil = 0.0
	q.slide = 80.0
	await snap("slide")
	q.slide = 200.0
	await snap("choose")
	for c in 2:
		q.course = c
		q.mode = "dialog"
		await snap("dialog%d" % c)
	q.course = 0
	q.begin("count")
	await snap("count3")
	q.t = 70.0
	await snap("count2")
	q.begin("start")
	await snap("start")
	q.mode = "ask"
	put(q,5)
	q.t = 80.0
	await snap("ask_typing")
	q.t = 700.0
	await snap("ask")
	q.answer(1)
	await snap("yes")
	q.mode = "blink"
	await snap("blink")
	q.marks = [true]
	q.mode = "ask"
	put(q,11)
	q.t = 6.0
	await snap("photo")
	q.t = 600.0
	await snap("ask_photo")
	put(q,23)
	await snap("ask_photo2")
	q.answer(0)
	await snap("no")
	q.course = 1
	q.marks = [true,false,true,true,false,false,false,true,false]
	q.mode = "ask"
	for k in [8,12,48]:
		put(q,k)
		q.t = 1000.0
		await snap("ask_b%d" % k)
	q.marks.append(false)
	q.mode = "finish"
	await snap("finish")
	q.mode = "result"
	q.t = 90.0
	for c in 2:
		q.course = c
		for n in [4,7,9,10]:
			for i in 10:
				q.marks[i] = i<n
			await snap("result%d_%d" % [c,n])
	for p in g.problems:
		print("PROBLEM ",p)
	print("DONE ",code)
	quit()
