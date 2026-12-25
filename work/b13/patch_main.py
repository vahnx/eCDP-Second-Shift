# One time change, already applied: main.gd for Build 13.
p='outputs/source/main.gd';s=open(p,encoding='utf8').read();assert 'qp.gd' not in s
def r(a,b,n=1):
 global s
 assert s.count(a)==n,(s.count(a),a);s=s.replace(a,b)
Q=(('qp','q','Quarter Pounder','quarters','preload("res://qp.gd").table("q")'),('dq','d','Double Quarter Pounder','doubles','preload("res://qp.gd").table("d")'),('emc','z','Egg McMuffin','mcmuffins','preload("res://emc.gd").table()'))
r('"o_card3","o_card4"]}','"o_card3","o_card4"]'+''.join(',"%s":[%s]'%(k,','.join('"%s_card%d"'%(q,i) for i in range(5))) for k,q,*_ in Q)+'}')
for k,q,n,*_ in Q:r('["","%s"]'%n,'["%s","%s"]'%(k,n))
r('"filet":"o_choice"}','"filet":"o_choice"'+''.join(',"%s":"%s_choice"'%(k,q) for k,q,*_ in Q)+'}')
r('"filet":"o_end"}','"filet":"o_end"'+''.join(',"%s":"%s_end"'%(k,q) for k,q,*_ in Q)+'}')
r('c_end g_end y_end o_end"','c_end g_end y_end o_end q_hlz d_hlz q_end d_end z_10 z_10o z_11 z_11o z_14 z_14o z_15 z_hlz z_end"')
both=lambda t:' '.join(q+x for q in 'qd' for x in t.split())
r('y_1 y_1o y_2 o_1 o_1o o_2"','y_1 y_1o y_2 o_1 o_1o o_2 q_prep '+both('_lay _go2 _1 _1o _2 _2o _3 _3o _4o _5 _6')+'"')
r('y_11 y_uhc2 o_uhc"','y_11 y_uhc2 o_uhc '+both('_7 _8 _8o _9o _10 _10o _12 _12o _13 _uhc2')+' d_11 d_11o z_1 z_2 z_3 z_4 z_5 z_6 z_7 z_7o z_9o"')
r('"o_go2":"Press left on the D-pad."}','"o_go2":"Press left on the D-pad.","q_go2":"Press left on the D-pad.","d_go2":"Press left on the D-pad."}')
r('var kitchens = {',''.join('var %s = preload("res://act.gd").new(self,%s)\n'%(v,t) for *_,v,t in Q)+'var kitchens = {')
r('"filet":filets}','"filet":filets'+''.join(',"%s":%s'%(k,v) for k,_,_,v,_ in Q)+'}')
r('+filets.steps:','+filets.steps'+''.join('+%s.steps'%v for *_,v,_ in Q)+':')
r('+reviews["filet"]+["c_choice",','+reviews["filet"]'+''.join('+reviews["%s"]'%k for k,*_ in Q)+'+["q_choice","d_choice","z_choice","c_choice",')
# tests
r('''		[5,0,5,5,5,5,0,5,0,0,6,6,5,5,5,3,3,4,5,5,6,6,6,5],[1,0,0,2,3,3,0,3,0,0,5,5,3,3,3,1,1,1,3,2,5,5,4,2]]
''','''		[5,0,5,5,5,5,0,5,0,0,6,6,5,5,5,3,3,4,5,5,6,6,6,5],[1,0,0,2,3,3,0,3,0,0,5,5,3,3,3,1,1,1,3,2,5,5,4,2]]
	for two in [false,true]:
		var q = [[203,93],[203,93,226,93,248,93],[40,93,80,50,104,8],right,[28 if two else 91,12],left,null,[107,91,180,91,248,91],[40,91,90,120,127,134],[22,62,90,80,122,106],[66,62,90,80,122,106],
			[155,82],[155,82,130,130,108,178],[156,132,196,132,236,132],[196,39,185,90,177,147],[234,41,215,90,200,134],[228,132,238,132,248,132],[36,43],[201,35,120,70,40,93],[37,61],[64,93,50,140,36,176],[86,134,60,134,40,134]]
		if two:
			q.append([14,153,20,165,36,176])
		q += [[84,138,60,136,41,134],[86,136],[40,133,150,133,248,133],[40,133,156,133,246,133]]
		var all = q.slice(1).filter(func(a): return a!=null)
		if two:
			out.dq = [q,[14,all,[5,9,9,13,13,17,21,25,29,33,38,42,46,50,54,58,62,66,71,76,81,86,96,96,100],53],
				[5,0,4,0,4,0,0,4,4,4,4,4,5,4,4,4,4,4,4,4,5,5,5,5,10,0,4],[1,0,2,0,2,0,0,2,2,2,2,1,5,1,2,2,1,2,2,1,4,4,4,4,6,0,1]]
		else:
			out.qp = [q,[13,all,[5,9,9,13,13,17,21,26,31,36,41,46,51,56,61,66,71,76,80,84,88,96,96,100],53],
				[5,0,4,0,4,0,0,4,4,5,5,5,5,5,5,5,5,5,5,5,4,4,4,8,0,4],[1,0,2,0,2,0,0,2,2,3,3,2,5,2,3,3,2,3,2,1,3,3,3,5,0,1]]
	var e = [[64,185],[36,43],[36,50,60,110,74,138],[37,61],[193,8,130,80,74,144],[128,43],[225,45,180,80,130,93],[128,61],[154,93,110,150,74,184],[122,134,180,134,248,134],
		[82,69],[161,140,120,130,84,117],[83,87],[108,117,90,150,74,190],[74,116,74,130,74,142],[74,142],[74,142,156,142,246,142]]
	out.emc = [e,[10,e,[6,12,18,24,30,36,42,48,55,55,62,69,76,82,88,94,100],62],[6,6,6,6,6,6,6,6,7,0,7,7,7,6,6,6,6],[2,4,4,3,4,4,4,3,6,0,5,5,4,5,4,2,3]]
''')
r('fish portions and four burgers to 100','fish portions, six burgers and egg mcmuffin to 100')
open(p,'w',encoding='utf8',newline='').write(s)
