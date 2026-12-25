"""Adds the live French Fries kitchen to a main.gd. python hook.py path/to/main.gd   Stops if a line it needs has changed."""
import sys
f=sys.argv[1];s=open(f,encoding='utf-8',newline='').read();nl='\r\n' if '\r\n' in s else '\n';s=s.replace('\r\n','\n')
def sub(a,b):
    global s
    assert s.count(a)==1,(s.count(a),a);s=s.replace(a,b)
sub('var browns = preload("res://hash.gd").new(self)','var fries3 = preload("res://fries3d.gd").new(self)\nvar browns = preload("res://hash.gd").new(self)')
sub('	if state=="dump" and age>0.7:','	if state=="dump" and age>44/60.0: # as long as the original tips the basket')
sub('	if state in hints or state == "review":\n		queue_redraw()\n','	if state in hints or state == "review":\n		queue_redraw()\n	fries3.process(dt)\n	if state=="dump":\n		queue_redraw()\n')
sub('			if activity in ["lot","counter","drive"]:\n				kitchens[activity].draw()\n','			if activity in ["lot","counter","drive"]:\n				kitchens[activity].draw()\n			elif activity=="fries":\n				fries3.draw()\n')
sub('			scene("clock" if state=="finish_clock" else state)\n','			fries3.draw()\n')
sub('''				if state in ["lift","shake"]:
					part("drain",340,530,110,138,Vector2(340,530))
					part("lift",352,552,76,107,Vector2(352,clampf(pos.y-14,506,555)))
					banner''','''				if state in ["lift","shake"]:
					banner''')
sub('''				draw_arc(pos,28,0,TAU,32,gold,6)
				draw_line(origin,pos,gold,3)
''','')
a=s.index('	if state in ["tray","hang","salt"] and age<0.23:');b=s.index('	if state in hints or kitchens.has(state):\n		box(8,back_top()');s=s[:a]+s[b:]
sub('		"freezer":\n			if drag==4 and p.y<615:','		"freezer":\n			if drag==10:\n				pass\n			elif drag==4 and p.y<615:')
sub('		"fill":\n			if drag==4:','		"fill":\n			if drag==10:\n				pass # poured on the way\n			elif drag==4:')
sub('	if (state in ["shake","lift"] and grab==5) or','''	if state in ["freezer","fill"] and grab in [4,10]:
		# As in the original the bag pours as soon as it is over the next basket, and then goes on with the pen.
		var i = fries3.over_basket(p)
		if i>=0 and i==fills.find(fills.min()) and fills[i]<2 and (grab==4 or i!=poured and fries3.pour_left<=0):
			if state=="freezer":
				go("fill")
				held = true
			grab = 10
			pour(p)
	if (state in ["shake","lift"] and grab==5) or''')
sub('			last_x = minf(last_x,p.x)\n','			last_x = minf(last_x,p.x)\n')
sub('''	pos = p
	queue_redraw()

func back_top():''','''	pos = p
	queue_redraw()
	if held and not arriving and fries3.active() and fries3.arrived(p):
		arriving = true
		release(p)

func back_top():''')
sub('''func release(p):
	move_pointer(p)
''','''func release(p):
	if not arriving:
		move_pointer(p)
		if arriving: # that was the last bit of the way, and it is dealt with
			arriving = false
			return
	elif not held:
		return
''')
sub('func press(p):\n','func press(p):\n	arriving = false\n')
sub('var fries3 = ','var arriving = false # a prop of French Fries reached its goal during this touch\nvar fries3 = ')
sub('	assert(test_faults())\n','	assert(test_faults())\n	assert(fries3.test())\n')
a=s.index('func draw_finish():');b=s.index('func tap(x,y):')
s=s[:a]+'''func draw_finish():
	fries3.draw()
	if state in ["bag","filled"]:
		if state=="bag":
			if grab!=8:
				pulse(Vector2(251+carton*34,729))
			elif strokes<20:
				banner(filled("Fill  %d / 10",mini(10,strokes/2)))
			else:
				banner(hints["filled"])
		box(168,16,176,47,ink)
		text_line(filled("Carton %d / 3",carton),48,22,gold,168,176)
	if state=="drain" and grab==5:
		banner(filled("Drain   %.1f / 5 s",drain_time))
		draw_rect(Rect2(0,365,512*drain_time/5,6),gold)
	elif grab==6:
		banner(filled("Salt   %d / 3",mini(3,(crossed+1)/2)))
	elif grab==7:
		banner(filled("Stir   %d / 4",mini(4,(strokes+1)/2)))
	elif state=="right":
		button("›",433,535,65,67,true)

func draw_station():
	fries3.draw()
	if state=="freezer":
		if grab<0 and age>2:
			pulse(Vector2(317,700))
	elif state=="rack":
		pulse(hooks[hung.size()])
	elif grab<0 and pour_time<=0:
		pulse(bag)

'''+s[b:]
open(f,'w',encoding='utf-8',newline='').write(s.replace('\n',nl));print('hooked',f)
