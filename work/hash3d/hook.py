"""Adds the live Hashbrowns kitchen to a copy of the game. python hook.py path/to/project
Changes main.gd (view and tests), hash.gd (goes on as soon as a prop is in place) and noises.gd (a sound per patty). Stops, changing nothing, if a line it needs has changed."""
import sys,os
out={}
class File:
    def __init__(s,name):
        s.path=os.path.join(sys.argv[1],name);t=open(s.path,encoding='utf-8',newline='').read();s.nl='\r\n' if '\r\n' in t else '\n';s.t=t.replace('\r\n','\n');out[name]=s
    def sub(s,a,b):
        if s.t.count(a)!=1:sys.exit(f'STOP, nothing changed: {s.path} has {s.t.count(a)} times:\n{a}')
        s.t=s.t.replace(a,b)
    def cut(s,a,b,new):
        for q in(a,b):
            if s.t.count(q)!=1:sys.exit(f'STOP, nothing changed: {s.path} has {s.t.count(q)} times:\n{q}')
        i,j=s.t.index(a),s.t.index(b)
        if j<i:sys.exit(f'STOP, nothing changed: order in {s.path}')
        s.t=s.t[:i]+new+s.t[j:]
m=File('main.gd')
if 'hash3d.gd' in m.t:sys.exit('STOP, nothing changed: already hooked')
m.sub('var browns = preload("res://hash.gd").new(self)\n','var browns = preload("res://hash.gd").new(self)\nvar hash3 = preload("res://hash3d.gd").new(self)\n')
m.sub('	fries3.process(dt)\n','	fries3.process(dt)\n	hash3.process(dt)\n')
m.sub('			elif activity=="fries":\n				fries3.draw()\n','			elif activity=="fries":\n				fries3.draw()\n			elif activity=="hash":\n				hash3.draw()\n')
m.sub('	drag_test(Vector2(368,632),Vector2(160,588))\n	_process(1.2)\n	assert(points==10)\n','	drag_test(Vector2(368,632),Vector2(160,588))\n	_process(2.6)\n	assert(points==10)\n')
m.sub('	drag_test(Vector2(84,500),Vector2(182,621))\n	_process(0.8)\n','	drag_test(Vector2(84,500),Vector2(182,621))\n	_process(2.1)\n')
m.sub('	assert(fries3.test())\n','	assert(fries3.test())\n	assert(hash3.test())\n')
h=File('hash.gd')
h.sub('"img":"h_bag","time":1.1,','"img":"h_bag","time":150/60.0,')
h.sub('"at":Vector2(90,490),"time":0.7}','"at":Vector2(90,490),"time":120/60.0}')
h.sub('var previous = ""\n','var previous = ""\nvar carried = false # the tongs were already in the hand when this step began\n')
h.sub('func begin():\n','func begin():\n	carried = false\n')
h.sub('		gripped = true\n\nfunc release(p):\n','''		gripped = true
	# As in the original a step goes on as soon as the prop is in place, without lifting the finger.
	if held and active and g.hash3.arrived(p):
		var on = now().get("part","")=="tongs"
		advance()
		if on: # the tongs stay in the hand for the way down
			keep(p)

func release(p):
''')
h.sub('''				advance()
			else:
				g.message(s.hint)
		"slide":''','''				advance()
			elif not carried:
				g.message(s.hint)
		"slide":''')
h.sub('''		"slide":
			if had and (p.x-origin.x)*s.dir>64:
				advance()
			else:
''','''		"slide":
			if had and (p.x-origin.x)*s.dir>64:
				advance()
			elif not carried:
''')
h.sub('''		if drained>=5:
			advance()
''','''		if drained>=5:
			advance()
			keep(pos) # it stays in the hand
''')
h.sub('func lifted():\n','''func keep(p):
	# The next step goes on with the same prop in the same touch.
	held = true
	active = true
	carried = true
	origin = p

func lifted():
''')
h.cut('	var shift = 0\n	if s.has("enter") and time<0.25','	if s.kind=="clock":\n		g.clock(','	g.hash3.draw()\n')
h.cut('\nfunc patty(at):\n','	g.draw_set_transform(Vector2.ZERO)\n','@@')
h.sub('@@	g.draw_set_transform(Vector2.ZERO)\n','')
# One sound as each of the eight patties lands, 15 frames apart (hash.rs).
n=File('noises.gd')
n.sub('[[10,0x27],[20,0x27],[30,0x27],[40,0x27],[50,0x27],[60,0x27]]','['+','.join('[%d,0x27]'%(15*k) for k in range(1,9))+']')
# The basket closes once, when it is full; not again after draining.
n.sub('"Slide basket to the right.":0x22','"h_freezer|Slide basket to the right.":0x22')
for f in out.values():open(f.path,'w',encoding='utf-8',newline='').write(f.t.replace('\n',f.nl))
print('hooked',sys.argv[1])
