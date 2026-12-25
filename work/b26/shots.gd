extends SceneTree
# Measures every page and Advice of the SOC Guide in one language and draws some: ... --script work/b26/shots.gd -- <folder> <language> [cat,item,page[,tip] ...]
var g
func _initialize():
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	run()
func run():
	var a = OS.get_cmdline_user_args()
	await process_frame
	g.testing = true
	g.set_language(a[1])
	g.go("guide")
	g.soc.open()
	var s = g.soc
	var all = []
	for c in s.book.size():
		for i in s.book[c].items.size():
			for n in s.book[c].items[i].pages.size():
				var p = s.book[c].items[i].pages[n]
				var t = s.told(p.t)
				if t==p.t: print("ENGLISH ",c,",",i,",",n," ",t.left(40).replace("\n","|"))
				var cut = t.find("\n")
				measure(all,t if cut<0 else t.left(cut),1,220,[c,i,n],"head")
				if cut>=0: measure(all,t.substr(cut+1),5,122 if p.has("p") else 220,[c,i,n],"body")
				for k in p.get("a",[]).size():
					if s.told(p.a[k])==p.a[k]: print("ENGLISH ",c,",",i,",",n,",",k)
					measure(all,s.told(p.a[k]),6,220,[c,i,n,k],"tip")
	all.sort_custom(func(x,y): return x[0]<y[0])
	var count = {}
	for x in all: count[x[0]] = count.get(x[0],0)+1
	print("sizes ",count)
	for x in all.slice(0,16): print(x)
	for spec in a.slice(2):
		var v = spec.split(",")
		s.cat = int(v[0]); s.read(int(v[1])); s.page = int(v[2]); s.tip = int(v[3]) if v.size()>3 else -1
		g.queue_redraw()
		await process_frame
		await process_frame
		root.get_texture().get_image().save_png("%s/%s_%s.png" % [a[0],a[1],spec.replace(",","-")])
	for k in g.problems: print("PROBLEM ",k)
	print("DONE")
	quit()
func measure(all,t,rows,w,where,kind):
	var f = g.fit(t,w*2,rows,40.0,24,11,g.pixel)
	var over = g.widest_of(f)>w*2+1 or f.lines.size()*f.gap>rows*40+1
	all.append([f.size-(100 if over else 0),kind,",".join(where.map(func(x): return str(x))),t.left(60).replace("\n","|")])
