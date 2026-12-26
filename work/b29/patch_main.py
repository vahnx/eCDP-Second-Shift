# One time change, already applied: hooks for Personal Pizza and the list of drafts.
import re
def edit(p,pairs):
    s=open(p,encoding='utf8',newline='').read(); nl='\r\n' if '\r\n' in s else '\n'
    for a,b in pairs:
        a,b=a.replace('\n',nl),b.replace('\n',nl); assert s.count(a)==1,(p,s.count(a),a); s=s.replace(a,b)
    open(p,'w',encoding='utf8',newline='').write(s)
O='outputs/source/'
edit(O+'main.gd',[
('const remakes = ["flurry","shaker"]\n','''const remakes = ["flurry","shaker","pizza"]
const drafts = ["pizza"] # Modern activities still being tweaked, in English only: their missing translations are listed, not failed on.
# Empty this for a finished build, or test with --final, and missing text fails again.
var untranslated = {} # what was listed
'''),
('"shaker":preload("res://shaker.gd").new(self),','"shaker":preload("res://shaker.gd").new(self),"pizza":preload("res://pizza.gd").new(self),'),
('"flurry":3,"shaker":10,','"flurry":3,"shaker":10,"pizza":10,'),
('"flurry":"modern","shaker":"modern","langs"','"flurry":"modern","shaker":"modern","pizza":"modern","langs"'),
('func filled(pattern,values):','''func draft(s):
	# True for text of an activity that is not translated yet, which is allowed until the build is finished.
	if "--final" in OS.get_cmdline_user_args():
		return false
	for k in drafts:
		if s in kitchens[k].words():
			untranslated[s] = true
			return true
	return false

func filled(pattern,values):'''),
('		if lang!="en" and not strings.has(pattern):','		if lang!="en" and not strings.has(pattern) and not draft(pattern):'),
('	for m in [modern,kitchens.flurry,kitchens.shaker]:\n		words.append_array(m.words())','	for m in [modern]+remakes.map(func(k): return kitchens[k]):\n		words.append_array(m.words().filter(func(s): return strings.has(s) or not draft(s)))'),
('	for i in 2:\n		go("home")\n		tap(230,540)','	for i in remakes.size():\n		var row = modern.row(i).get_center()\n		go("home")\n		tap(230,540)'),
('		assert(state=="modern")\n		tap(256,430+100*i)\n		assert(state==remakes[i] and activity==state)','		assert(state=="modern")\n		tap(256,row.y)\n		assert(state==remakes[i] and activity==state)'),
('		tap(256,430+100*i)\n		tap(40,185)','		tap(256,row.y)\n		tap(40,185)'),
('	tap(256,630)\n	assert(state=="pickup"','	tap(256,modern.row(remakes.size()).get_center().y)\n	assert(state=="pickup"'),
('	assert(kitchens.shaker.test())\n','	assert(kitchens.shaker.test())\n	assert(kitchens.pizza.test())\n'),
('	assert(problems.is_empty())\n	print("PASS','	assert(problems.is_empty())\n	if not untranslated.is_empty():\n		print("NOT TRANSLATED YET (%d texts of %s): fine for a draft, not for a finished build" % [untranslated.size(),", ".join(drafts)])\n	print("PASS'),
('McFlurry and shaker fries in Modern to 100','McFlurry, shaker fries and personal pizza in Modern to 100'),
])
edit(O+'shift.gd',[
('# flurry.gd and shaker.gd hold','# flurry.gd, shaker.gd and pizza.gd hold'),
('and not g.strings.has(s):','and not g.strings.has(s) and not g.draft(s):'),
('what the two activities fill in','what the activities fill in')])
edit(O+'modern.gd',[
('const LIST = [["flurry","McFlurry","r_icon_flurry"],["shaker","Shaker Fries","r_icon_shaker"],["pickup","Pickup","r_icon_pickup"]]','const LIST = [["flurry","McFlurry"],["shaker","Shaker Fries"],["pizza","Personal Pizza"],["pickup","Pickup"]]\nconst PITCH = 74'),
('Rect2(130,404+100*i,362,60)','Rect2(130,396+PITCH*i,362,60)'),
('Rect2(20,396+100*i,476,88)','Rect2(20,390+PITCH*i,476,72)'),
('g.draw_texture(g.picture(LIST[i][2]),Vector2(22,r.position.y-18))','g.draw_texture(g.picture("r_small_"+LIST[i][0]),Vector2(34,r.position.y-6))'),
])
p='outputs/source/pizza.gd';s=open(p,encoding='utf8').read()
i=s.index('		if step in ["load","timer","fast","clock","alarm"] or from');j=s.index('		if step in ["fast","clock"]:\n			pic(')
b=s[i:j].split('\n')[1:];s=s[:i]+'\n'.join(x[1:] for x in b)+s[j:] if False else s[:i]+'\n'.join(x[1:] if x.startswith('\t\t\t') else x for x in b)+s[j:]
s=s.replace('	if not held and step==step and busy<=0:','	if not held and busy<=0:')
open(p,'w',encoding='utf8',newline='\n').write(s)
