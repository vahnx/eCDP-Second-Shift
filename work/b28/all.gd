extends SceneTree
# Draws all 100 questions of the Challenge and the titles of the SOC films in one language, as contact sheets:
# ... --script work/b28/all.gd -- <folder> <language>. Prints the smallest lettering and every text that does not fit.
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
func shot(half=false):
	g.queue_redraw()
	await process_frame
	await process_frame
	var m = root.get_texture().get_image()
	m.convert(Image.FORMAT_RGB8)
	if m.get_width()!=512:
		m.resize(512,768)
	return m.get_region(Rect2i(0,0,512,384)) if half else m
func sheet(name,list,wide):
	var s = list[0].get_size()
	var all = Image.create(s.x*wide,s.y*ceili(list.size()/float(wide)),false,Image.FORMAT_RGB8)
	for i in list.size():
		all.blit_rect(list[i],Rect2i(Vector2i.ZERO,s),Vector2i(i%wide*s.x,i/wide*s.y))
	all.save_png("%s/%s_%s.png" % [out,code,name])
func run():
	await process_frame
	g.testing = true
	g.set_process(false)
	g.tunes.music(-1)
	g.set_language(code)
	var q = g.quiz
	g.go("challenge")
	q.begin("count")
	q.begin("start")
	q.mode = "ask"
	q.t = 1200.0
	q.marks = []
	var photos = []
	var rest = [] # [smallest size, picture]
	var all = []
	var least = {}
	for c in 2:
		q.course = c
		for k in 50:
			var e = g.quizzes[c][k]
			q.round_[0] = [e[0],int(e[1]),[e[2],e[3],e[4]],0]
			g.fits.clear()
			q.veil = 0.0
			var m = await shot()
			var low = 99
			for id in g.fits:
				for i in 4:
					if id[0]==[e[0],e[2],e[3],e[4]][i]:
						low = mini(low,g.fits[id].size)
						if g.fits[id].size<(15 if i==0 else 16):
							print("SMALL ",g.fits[id].size," ",c*50+k," ",id[0])
			least[low] = least.get(low,0)+1
			if e[1]>=0:
				photos.append(m)
			else:
				rest.append([low,rest.size(),m])
			m = m.duplicate()
			m.resize(256,384,Image.INTERPOLATE_LANCZOS)
			all.append(m)
	sheet("photo",photos,6)
	rest.sort_custom(func(a,b): return a[0]<b[0] or a[0]==b[0] and a[1]<b[1])
	sheet("small",rest.slice(0,12).map(func(r): return r[2]),6)
	sheet("all",all,17)
	print("SIZES ",least)
	g.go("guide")
	g.soc.open()
	var seen = {}
	var titles = []
	for c in g.soc.book.size():
		for i in g.soc.book[c].items.size():
			for p in g.soc.book[c].items[i].pages.size():
				if g.soc.book[c].items[i].pages[p].has("f"):
					g.go("guide")
					g.soc.cat = c
					g.soc.read(i)
					g.soc.page = p
					g.soc.play_film()
					g.fits.clear()
					g.film.frame_no = 20.0 # past the white, before the film
					var m = await shot(true)
					if not seen.has(g.film.title):
						seen[g.film.title] = 1
						titles.append(m)
						for id in g.fits:
							if id[0] in g.film.title and g.fits[id].size<18: print("TITLE ",g.fits[id].size," ",id[0])
	sheet("titles",titles,5)
	print("TITLES ",titles.size())
	for p in g.problems:
		print("PROBLEM ",p)
	print("DONE ",code)
	quit()
