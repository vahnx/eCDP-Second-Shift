# One time change that joined soc.gd to Build 19. Already applied.
import re
P='outputs/source/'
def edit(f,pairs):
 s=open(P+f,encoding='utf8',newline='').read();crlf='\r\n' in s;s=s.replace('\r\n','\n')
 for a,b in pairs:
  assert s.count(a)==1,(f,s.count(a),a);s=s.replace(a,b)
 open(P+f,'w',encoding='utf8',newline='').write(s.replace('\n','\r\n') if crlf else s)
if __name__=='__main__':
 edit('main.gd',[
 ('var check = preload("res://check.gd").new(self)\n','var check = preload("res://check.gd").new(self)\nvar soc = preload("res://soc.gd").new(self)\n'),
 ('"review":9,"guide":2,','"review":9,"guide":9,'),
 ('		lots.guide_back()\n','		soc.back_key()\n'),
 ('	if state=="exercise" and selected and tile=="check":\n		queue_redraw()\n','	if state=="guide":\n		soc.process(dt)\n		queue_redraw()\n	if state=="exercise" and selected and tile!="exercise":\n		queue_redraw()\n'),
 ('	elif state=="check":\n		check.press(p)\n','	elif state=="check":\n		check.press(p)\n	elif state=="guide":\n		soc.press(p)\n'),
 ('		"guide":\n			lots.guide_release(p)\n','		"guide":\n			soc.release(p)\n'),
 ('		"guide":\n			lots.guide_draw()\n','		"guide":\n			soc.draw()\n'),
 ('''			if state=="exercise" and check.TILE.has_point(p):
				# one tap highlights the tile, the next opens the list
				if selected and tile=="check":
					sound.play(0,1,check.OK)
					go("check")
				else:
					sound.play(0,1,check.SELECT)
					selected = true
					tile = "check"
				return
			if state=="exercise" and tile=="check":
''','''			if state=="exercise" and (check.TILE.has_point(p) or soc.TILE.has_point(p)):
				# one tap highlights the tile, the next opens the list
				var which = "check" if check.TILE.has_point(p) else "soc"
				if selected and tile==which:
					sound.play(0,1,check.OK)
					go("check" if which=="check" else "guide")
					if which=="soc":
						soc.open()
				else:
					sound.play(0,1,check.SELECT)
					selected = true
					tile = which
				return
			if state=="exercise" and tile!="exercise":
'''),
 ('''				if tile=="check":
					check.draw_tile()
''','''				if tile=="check":
					check.draw_tile()
				elif tile=="soc":
					soc.draw_tile()
'''),
 ('lots.ALL_DONE,lots.CHAPTER,lots.READ','lots.ALL_DONE,lots.READ'),
 ('crew.words()+check.words())\n	for leaf in lots.book:\n		blocks.append_array([leaf[0],leaf[1]]+leaf[2])\n','crew.words()+check.words()+soc.words())\n'),
 ('["guide",2],["home",4]','["guide",9],["home",4]'),
 ('	assert(state=="guide")\n	back()\n	assert(state=="chart" and crew.value(1,"soc",1)==1','	assert(state=="guide" and soc.mode=="items" and soc.cat==1)\n	back()\n	assert(state=="chart" and crew.value(1,"soc",1)==1'),
 ('	assert(test_check())\n','	assert(test_check())\n	assert(test_soc())\n'),
 ('func run_tests():\n','''func test_soc():
	records.clear()
	crew.ensure()
	from_chart = false
	go("exercise")
	tap(130,520) # one tap highlights the tile, the next opens the chapters
	assert(state=="exercise" and selected and tile=="soc")
	tap(130,520)
	assert(state=="guide" and soc.mode=="cats" and soc.chosen==-1 and tunes.song==9)
	assert(soc.book.size()==11 and soc.book.reduce(func(n,c): return n+c.items.size(),0)==73)
	drag_test(Vector2(484,384+2*soc.knob()),Vector2(484,760))
	assert(soc.top==7)
	drag_test(Vector2(484,384+2*soc.knob()),Vector2(484,390))
	tap(484,740)
	assert(soc.top==1)
	tap(484,400)
	tap(484,400)
	assert(soc.top==0)
	var pages = 0
	var films = 0
	for c in 11:
		soc.top = clampi(c-3,0,soc.limit())
		soc.chosen = -1
		var y = 384+2*soc.ROWS[c-soc.top]
		tap(260,y)
		assert(soc.mode=="cats" and soc.chosen==c)
		tap(260,y)
		assert(soc.mode=="items" and soc.cat==c and soc.chosen==-1)
		for i in soc.book[c].items.size():
			soc.top = clampi(i-3,0,soc.limit())
			y = 384+2*soc.ROWS[i-soc.top]
			tap(260,y)
			if soc.mode=="items":
				tap(260,y)
			assert(soc.mode=="pages" and soc.item==i and tunes.song==2)
			var last = soc.book[c].items[i].pages.size()-1
			tap(140,500)
			assert(soc.page==0)
			for n in last+1:
				assert(soc.page==n)
				pages += 1
				var p = soc.now()
				tap(470,734)
				assert(soc.tip==(0 if p.has("a") else -1))
				if p.has("a"):
					for k in p.a.size()+1:
						tap(384,500)
					assert(soc.tip==p.a.size()-1 and soc.page==n)
					tap(36,732)
					assert(soc.mode=="pages" and soc.tip==-1)
				films += int(p.has("f"))
				tap(384,500)
			assert(soc.page==last)
			tap(36,732)
			assert(soc.mode=="items" and soc.chosen==i and tunes.song==9)
			soc.chosen = -1
		assert(crew.value(0,"soc",c)==0)
		tap(36,732)
		assert(soc.mode=="cats" and soc.chosen==c and crew.value(0,"soc",c)==1)
	assert(pages==621 and films==24)
	back()
	assert(state=="exercise")
	return true

func run_tests():
'''),
 ])
 s=open(P+'main.gd',encoding='utf8',newline='').read();n='\r\n' if '\r\n' in s else '\n';s=s.replace('\r\n','\n')
 a=s.index('	_process(3.1)\n	assert(state=="guide" and records.get_value("lot","runs")==runs)');b=s.index('	assert(state=="review" and page==2)\n	tap(256,575)\n	assert(state=="lot" and points==100 and lots.done.wc')
 s=s[:a]+'''	_process(3.1)
	assert(state=="guide" and records.get_value("lot","runs")==runs)
	assert(soc.mode=="pages" and soc.cat==1 and soc.item==2) # the chapter about the room
	tap(384,500)
	assert(soc.page==1)
	back()
'''+s[b:]
 s=s.replace('	elif state=="check":\n		check.move(p)\n','	elif state=="check":\n		check.move(p)\n	elif state=="guide":\n		soc.move(p)\n')
 open(P+'main.gd','w',encoding='utf8',newline='').write(s.replace('\n',n))
 s=open(P+'lot.gd',encoding='utf8',newline='').read();n='\r\n' if '\r\n' in s else '\n';s=s.replace('\r\n','\n')
 a=s.index('# SOC Guide, chapter 1');b=s.index('var g\n');s=s[:a]+s[b:]
 s=s[:s.index('# --- SOC Guide ---')].rstrip()+'\n'
 s=s.replace('			leaf = 0\n			tip = -1\n			g.go("guide")\n','			# The book opens on what this room is about, and closes to START.\n			g.page = g.reviews.lot.size()-1\n			g.go("guide")\n			g.soc.open(1,{"lobby":1,"wc":2,"out":3}[area],"review")\n').replace('var leaf = 0\nvar tip = -1\n','')
 s=s.replace(' Also holds the SOC Guide chapter opened by the pink book.','')
 open(P+'lot.gd','w',encoding='utf8',newline='').write(s.replace('\n',n))
 edit('crew.gd',[('	elif kind=="soc" and n==1:\n		g.lots.leaf = 0\n		g.lots.tip = -1\n		g.go("guide")\n','	elif kind=="soc":\n		g.go("guide")\n		g.soc.open(n)\n')])
