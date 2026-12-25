# One-time edit of main.gd for Lot & Lobby. Already applied.
p='outputs/source/main.gd';s=open(p,encoding='utf8',newline='').read();crlf='\r\n' in s;s=s.replace('\r\n','\n')
def r(a,b,n=1):
 global s
 assert s.count(a)==n,(s.count(a),a);s=s.replace(a,b)
r('"egg":["ec0","ec1","ec2","ec3","ec4"]}','"egg":["ec0","ec1","ec2","ec3","ec4"],"lot":["lc0","lc1","lc2"]}')
r('var kitchens = {"hash":browns,"egg":eggs}','var lots = preload("res://lot.gd").new(self)\nvar kitchens = {"hash":browns,"egg":eggs,"lot":lots}')
r('	elif state == "review" and page > 0:','	elif state == "guide":\n		lots.guide_back()\n	elif state == "review" and page > 0:')
r('''		"hash","egg":
			kitchens[state].release(p)''','''		"hash","egg","lot":
			kitchens[state].release(p)
		"guide":
			lots.guide_release(p)''')
r('''				# Lot & Lobby, the third entry, is not built yet.
				var other = {0:"fries",1:"hash",3:"egg"}.get(int((p.y-415)/84),"")
				hit = Rect2(78,415,380,336) if other!="" else Rect2()
''','''				var other = ["fries","hash","lot","egg"][clampi(int((p.y-415)/84),0,3)]
				hit = Rect2(78,415,380,336)
''')
r('Choose French Fries, Hashbrowns or Eggs','Choose a training area')
r('"egg":"choice_egg"}[activity]','"egg":"choice_egg","lot":"choice_lot"}[activity]')
r('''		"hash","egg":
			kitchens[state].draw()''','''		"hash","egg","lot":
			kitchens[state].draw()
		"guide":
			lots.guide_draw()''')
r('''			scene({"fries":"fries_end","hash":"h_end","egg":"e_end"}[activity])
			var pop = smoothstep(0.0,0.35,age)
			var word = Vector2(300,80)*Vector2(1,pop)
			draw_texture_rect(picture("finish_word"),Rect2(Vector2(130,574)-Vector2(0,word.y/2),word),false)
''','''			if activity=="lot":
				lots.draw()
			else:
				scene({"fries":"fries_end","hash":"h_end","egg":"e_end"}[activity])
			finish_word(age)
''')
r('func box(x,y,w,h,color):','''func block(s,x,y,size,w,gap):
	# Several lines from the left, all at one size, in the pixel lettering of the original.
	var lines = translated(s).split("\\n")
	for line in lines:
		while size>13 and pixel.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>w:
			size -= 1
	for i in lines.size():
		if testing:
			filled_in[lines[i]] = strings.has(s)
			check_text(s,lines[i],size,w+4,pixel)
		draw_string(pixel,Vector2(x,y+i*gap),lines[i],HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color.BLACK)

func finish_word(time):
	var word = Vector2(300,80)*Vector2(1,smoothstep(0.0,0.35,time))
	draw_texture_rect(picture("finish_word"),Rect2(Vector2(130,574)-Vector2(0,word.y/2),word),false)

func box(x,y,w,h,color):''')
r('for i in 5:\n				var k = ["fries","hash","egg","quiz","pickup"][i]\n				var y = 170+102*i\n				box(28,y,456,90,','for i in 6:\n				var k = ["fries","hash","lot","egg","quiz","pickup"][i]\n				var y = 164+87*i\n				box(28,y,456,78,')
r('["French Fries","Hashbrowns","Eggs","Self Check","Modern pickup"][i],y+34','["French Fries","Hashbrowns","Lot & Lobby","Eggs","Self Check","Modern pickup"][i],y+31')
r('[100,100,100,10,5][i]','[100,100,100,100,10,5][i]');r('text_line(detail,y+70,22)','text_line(detail,y+62,21)')
r('''			words.append(s.hint)
''','''			words.append(s.hint)
	var blocks = [lots.FIRST,lots.ANOTHER,lots.AREA_DONE,lots.ALL_DONE,lots.CHAPTER]
	for a in lots.areas.values():
		for s in a:
			blocks.append(s.text)
	for leaf in lots.book:
		blocks.append_array([leaf[0],leaf[1]]+leaf[2])
''')
r('''		for title in stations:
			for line in translated(title).split("\\n"):
				assert''','''		for s in blocks:
			assert(code=="en" or strings.has(s),s)
			assert(translated(s).split("\\n").size()<=6,s)
		for title in stations:
			for line in translated(title).split("\\n"):
				assert''')
r('"choice_egg","fries","p1"','"choice_egg","choice_lot","lc0","lc1","lc2","fries","p1"')
r('''	tap(260,626)
	assert(not selected)
	tap(260,710)
	assert(selected and activity=="egg")''','''	tap(260,710)
	assert(selected and activity=="egg")''')
r('func run_tests():','''func clean_area(skip=[]):
	for i in lots.areas[lots.area].size():
		if not skip.has(i):
			var p = lots.center(i)
			assert(lots.find(p)==i)
			tap(p.x,p.y)
			assert(lots.spot==i)
			tap(p.x,p.y) # reading cannot be skipped
			_process(8.0)

func test_lot():
	go("study")
	selected = false
	tap(260,626)
	assert(selected and activity=="lot")
	tap(260,626)
	assert(state=="review")
	for i in 2:
		tap(420,666)
	tap(256,575)
	assert(state=="lot" and points==100 and lots.area=="lobby")
	# These spots answered, or did not, in the supplied game.
	for t in [["lobby",[277,491,0],[357,537,1],[129,483,2],[160,561,3],[207,611,4],[424,611,4],[143,711,5],[233,490,-1],[443,526,-1],[86,526,-1],[36,576,-1],[71,669,-1],[271,420,-1]],
	 ["wc",[63,583,0],[113,457,1],[141,526,1],[331,607,2],[189,683,3],[374,640,4],[274,526,5],[24,469,-1],[32,533,-1],[89,726,-1],[346,411,-1]],
	 ["out",[321,627,0],[401,597,1],[177,603,2],[70,469,3],[234,683,4],[220,726,5],[234,511,-1],[356,440,-1],[163,554,-1],[149,619,-1],[34,697,-1]]]:
		lots.area = t[0]
		for p in t.slice(1):
			assert(lots.find(Vector2(p[0],p[1]))==p[2],str(p))
	lots.area = "lobby"
	clean_area()
	assert(lots.complete("lobby") and lots.bubble()==lots.AREA_DONE)
	_process(6.0) # waiting in a clean area is free
	tap(207,611)
	tap(53,441)
	assert(lots.area=="wc")
	clean_area()
	tap(461,441)
	assert(lots.area=="lobby")
	tap(461,441)
	assert(lots.area=="out")
	clean_area()
	assert(state=="finish" and final_score()==100 and lots.bubble()==lots.ALL_DONE)
	_process(3.1)
	assert(state=="done" and records.get_value("lot","best")==100)
	# Reference: three waits gave 91, one stray tap costs 3, five more cost nothing extra.
	go("lot")
	for i in 3:
		_process(5.2)
		var p = lots.center(i)
		tap(p.x,p.y)
		_process(8.0)
	assert(final_score()==91)
	for i in 6:
		tap(36,576)
	assert(final_score()==91)
	tap(277,491) # already clean: charged, and the hint is gone
	assert(final_score()==88 and lots.spot<0)
	tap(277,491)
	assert(final_score()==88)
	tap(36,576)
	tap(53,441)
	tap(63,583)
	assert(lots.spot==0 and final_score()==85)
	# The SOC Guide ends the run without a score.
	var runs = records.get_value("lot","runs")
	_process(8.0)
	tap(450,710)
	tap(189,683)
	assert(lots.spot<0)
	_process(3.1)
	assert(state=="guide" and records.get_value("lot","runs")==runs)
	tap(130,500)
	assert(lots.leaf==0)
	tap(460,730)
	assert(lots.tip==0)
	tap(376,500)
	tap(376,500)
	assert(lots.tip==1)
	tap(36,740)
	assert(state=="guide" and lots.tip==-1)
	for i in 9:
		tap(376,500)
	assert(lots.leaf==7)
	tap(460,730)
	assert(lots.tip==-1)
	back()
	assert(state=="review" and page==2)
	tap(256,575)
	assert(state=="lot" and points==100 and lots.done.wc.is_empty())
	back()
	assert(state=="study")
	activity = "fries"
	return true

func run_tests():''')
r('	assert(test_egg())\n','	assert(test_egg())\n	assert(test_lot())\n')
r('PASS fries, hashbrowns and eggs to 100,','PASS fries, hashbrowns, lot & lobby and eggs to 100, SOC guide,')
open(p,'w',encoding='utf8',newline='').write(s.replace('\n','\r\n') if crlf else s)
