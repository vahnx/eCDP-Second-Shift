# One time change, already applied: main.gd for Build 14.
p='outputs/source/main.gd';s=open(p,encoding='utf8').read();assert 'service.gd' not in s
def r(a,b,n=1):
 global s
 assert s.count(a)==n,(s.count(a),a);s=s.replace(a,b)
Q=(('counter','fc','Front Counter','counters'),('drive','dt','Drive-Thru','drives'))
r('"z_card3","z_card4"]}','"z_card3","z_card4"]'+''.join(',"%s":[%s]'%(k,','.join('"v_%s_card%d"'%(q,i) for i in range(5))) for k,q,*_ in Q)+'}')
for k,q,n,_ in Q:r('["","%s"]'%n,'["%s","%s"]'%(k,n))
r('"emc":"z_choice"}','"emc":"z_choice","counter":"v_fc_choice","drive":"v_dt_choice"}')
r('var kitchens = {',''.join('var %s = preload("res://service.gd").new(self,"%s")\n'%(v,k) for k,_,_,v in Q)+'var kitchens = {')
r('"emc":mcmuffins}','"emc":mcmuffins,"counter":counters,"drive":drives}')
r('			if activity=="lot":\n				lots.draw()','			if activity in ["lot","counter","drive"]:\n				kitchens[activity].draw()')
r('+reviews["emc"]+["q_choice"','+reviews["emc"]+reviews["counter"]+reviews["drive"]+["v_fc_choice","v_dt_choice","v_card0","v_card1","v_card2","v_card3","v_card4","v_card5","v_card6","v_card7","v_card8","v_card9","v_card10","q_choice"')
# the words of the two services
r('''		for s in a:
			blocks.append(s.text)
''','''		for s in a:
			blocks.append(s.text)
	for v in counters.visits.values():
		for scene_steps in v.scenes:
			for c in scene_steps:
				if c is Array:
					blocks.append(c[1])
	blocks.append_array([counters.STEP,counters.READY,counters.PANEL,counters.MOTTO,counters.TIME,counters.EXACT,"You","Customer"])
''')
# all twenty can be played now
r('''	words.append("This training is not ready yet")
''','')
r('''				if hit.has_point(p) and other=="":
					selected = false
					message("This training is not ready yet")
					return
''','')
r('func test_tables():','''func serve(kind,wrong=[],wait=0.0):
	# Plays one customer. wrong: questions to miss twice first. wait: idle seconds at the first question.
	go(kind)
	var m = kitchens[kind]
	var asked = []
	var spoken = []
	var time = 0.0
	while state==kind and time<400:
		if m.who>0 and (spoken.is_empty() or spoken[-1]!=m.line):
			spoken.append(m.line)
		if m.asking():
			if asked.is_empty() and wait>0:
				_process(wait)
				time += wait
			var right = m.cards.find(m.now())
			assert(m.cards.size()==3 and right>=0 and m.cards.count(m.now())==1)
			if asked.size() in wrong:
				for i in 2:
					tap(m.SLOTS[(right+1+i)%3],700)
				assert(m.asking() and m.missed)
			tap(40+m.SLOTS[1],500) # beside the cards nothing happens
			assert(m.asking())
			asked.append(m.now())
			tap(m.SLOTS[right],700)
			assert(not m.asking())
			tap(m.SLOTS[(right+1)%3],700)
		_process(0.1)
		time += 0.1
	return [asked,spoken,time]

func test_service():
	for kind in ["counter","drive"]:
		go("exercise")
		go("study")
		selected = false
		for i in 16:
			tap(482,722)
		var row = 2 if kind=="counter" else 3
		for i in 2:
			tap(260,458+84*row)
		assert(state=="review" and activity==kind)
		for i in 4:
			tap(420,666)
		tap(256,575)
		assert(state==kind and points==100)
		tap(20,20)
		assert(state=="study")
		var m = kitchens[kind]
		var seen = serve(kind)
		assert(seen[0]==([0,1,2,3,4,5,6,7,0] if kind=="counter" else [0,1,3,4,5,6,2,7,0]),str(seen[0]))
		assert(seen[1].size()==(12 if kind=="counter" else 11),str(seen[1]))
		assert(state=="finish" and final_score()==100 and m.left>20 and m.left<45,str(m.left))
		_process(3.1)
		assert(state=="done" and records.get_value(kind,"best")==100)
		# Seen on the supplied game: several misses on one question cost 5 together.
		serve(kind,[0])
		assert(final_score()==95)
		serve(kind,[1,4])
		assert(final_score()==90)
		# Out of time: the customer is still served, and 20 points go at the end.
		serve(kind,[0],100.0)
		assert(state=="finish" and m.left==0 and final_score()==75)
		serve(kind,range(9),100.0)
		assert(points-faults==35 and final_score()==40)
		for e in m.events.values():
			for shot in e[1]:
				for c in ["_a","_b"]:
					var key = "v_"+shot[1]
					assert(shot[1]=="" or ResourceLoader.exists("res://en/"+key+".png") or ResourceLoader.exists("res://en/"+key+c+".png"),key)
	back()
	activity = "fries"
	return true

func test_tables():''')
r('	assert(test_burgers())\n','	assert(test_burgers())\n	assert(test_service())\n')
r('six burgers and egg mcmuffin to 100','six burgers, egg mcmuffin, front counter and drive-thru to 100')
open(p,'w',encoding='utf8',newline='').write(s)
