# One time change, already applied: 15 more languages in main.gd, lot.gd and service.gd.
p='outputs/source/main.gd';s=open(p,encoding='utf8').read()
def r(a,b,n=1):
 global s;assert s.count(a)==n,(s.count(a),a);s=s.replace(a,b)
r('const languages = {"en":"English","fr":"Français","ja":"日本語"}','''const languages = {"en":"English","zh":"简体中文","zh-TW":"繁體中文","hi":"हिन्दी","es":"Español","ar":"العربية","fr":"Français","bn":"বাংলা","pt":"Português","ru":"Русский","ur":"اردو","id":"Indonesia","de":"Deutsch","ja":"日本語","ko":"한국어","it":"Italiano","tr":"Türkçe","pl":"Polski"}
# These have their own pictures and line breaks. The others share the wordless pictures in blank, and their words
# are written on top and wrapped by the game (words_on and fit).
const drawn = ["en","fr","ja"]
const scripts = {"zh":"cjk","zh-TW":"cjk","ko":"cjk","hi":"devanagari","bn":"bengali","ar":"arabic","ur":"arabic"}''')
r('var pixel = preload("res://pixel.ttf") # original style lettering, also covers Japanese','''const DOT = preload("res://pixel.ttf") # original style lettering, also covers Japanese
var pixel = DOT # lettering of the original screens in this language
var rounded = DOT # headings on the pictures
var art = {} # picture: the words on it, for the languages without pictures of their own
var fits = {}
var led = preload("res://led.gd").new()''')
r('''	set_language(TranslationServer.get_locale().split("_")[0])
	testing =''','''	add_child(led)
	art = JSON.parse_string(FileAccess.get_file_as_string("res://blank/art.dat"))
	testing =''')
r('''		records.load(STATS)
''','''		records.load(STATS)
	set_language(records.get_value("settings","language",match_locale(OS.get_locale())))
''')
i=s.index('func set_language(code):');j=s.index('func go(next):')
s=s[:i]+'''func match_locale(locale):
	# "pt_BR", "zh_TW_#Hant" or "in_ID" to one of our languages.
	locale = locale.replace("-","_")
	var code = locale.get_slice("_",0).to_lower()
	if code=="zh" and not locale.contains("Hans"):
		for place in ["Hant","_TW","_HK","_MO"]:
			if locale.contains(place):
				return "zh-TW"
	if code=="in":
		code = "id" # Android's old name for Indonesian
	return code if languages.has(code) else "en"

func script_font(code):
	# The font for running text, able to write the whole language.
	if scripts.has(code):
		var f = load("res://fonts/"+scripts[code]+".woff2")
		f.fallbacks = [load("res://fonts/noto.woff2"),DOT]
		return f
	return DOT if code=="ja" else ThemeDB.fallback_font

func set_language(code):
	lang = code if languages.has(code) else "en"
	tex.clear()
	fits.clear()
	var path = "res://"+lang+"/strings.dat"
	strings = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else {}
	path = "res://"+lang+"/quiz.dat"
	questions = JSON.parse_string(FileAccess.get_file_as_string(path if FileAccess.file_exists(path) else "res://en/quiz.dat"))
	font = script_font(lang)
	pixel = DOT
	rounded = DOT
	if scripts.has(lang):
		pixel = font
		rounded = font
	elif not lang in drawn:
		rounded = load("res://fonts/round.ttf")
		if lang in ["pl","tr","ru"]:
			pixel = load("res://fonts/noto.woff2") # the dot lettering lacks some of their letters
			pixel.fallbacks = [DOT]
	if ResourceLoader.exists("res://"+lang+"/font.ttf"):
		font = load("res://"+lang+"/font.ttf")
	queue_redraw()

func choose_language(code):
	set_language(code)
	records.set_value("settings","language",lang)
	if not testing:
		records.save(STATS)

func picture(key):
	if not tex.has(key):
		var f = "res://"+lang+"/"+key+".png"
		if not ResourceLoader.exists(f):
			f = "res://"+("en" if lang in drawn or not art.has(key) else "blank")+"/"+key+".png"
		tex[key] = load(f)
	return tex[key]

# --- words of the languages without pictures of their own ----------------------------------------------------

func rtl():
	return lang in ["ar","ur"]

func pieces(line):
	# Where a line may break: after a space, and in Chinese between characters but not before closing marks.
	if not lang in ["zh","zh-TW"]:
		return Array(line.split(" ",false)).map(func(w): return w+" ")
	var out = []
	for i in line.length():
		var c = line[i]
		var before = line[i-1] if i>0 else ""
		var joined = c.unicode_at(0)<0x2e80 and before!="" and before.unicode_at(0)<0x2e80 and before!=" "
		if i>0 and (joined or c in "，。！？：；、）」》”…～ ■" or before in "（「《“■"):
			out[-1] += c
		else:
			out.append(c)
	return out

func wrapped(s,w,size,f):
	# The lines of a text at this size, or nothing if a single word is too wide.
	var out = []
	for line in s.split("\\n"):
		if width(line,size,f)<=w:
			out.append(line)
			continue
		var now = ""
		for piece in pieces(line):
			if width(piece.strip_edges(),size,f)>w:
				return []
			if now!="" and width((now+piece).strip_edges(),size,f)>w:
				out.append(now.strip_edges())
				now = ""
			now += piece
		out.append(now.strip_edges())
	return out

func width(line,size,f):
	return f.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x

func fit(s,w,rows,gap,size,least,f):
	# Largest size at which a text fits rows lines of the given pitch: its lines, that size and its own pitch.
	# Smaller letters may stand closer, so more lines fit.
	var id = [s,w,rows,gap,size,f]
	if not fits.has(id):
		var tight = 1.45 if scripts.has(lang) else 1.25
		var found = {}
		for n in range(size,7,-1):
			var lines = wrapped(s,w,n,f)
			if lines.size()>0 and (lines.size()<=rows or lines.size()*n*tight<=rows*gap):
				found = {"lines":lines,"size":n,"gap":minf(gap,rows*gap/float(lines.size()))}
				break
		if testing and (found.is_empty() or found.size<least):
			problems[lang+" does not fit: "+s] = true
		fits[id] = found if not found.is_empty() else {"lines":[s],"size":8,"gap":gap}
	return fits[id]

func write(found,x,y,w,align,f,color,edge=null,outline=0):
	# Lines from fit(). Right-to-left text keeps its block at the left but lines up at its right side.
	var widest = 0.0
	for line in found.lines:
		widest = maxf(widest,width(line,found.size,f))
	for i in found.lines.size():
		var spare = width(found.lines[i],found.size,f)
		var left = x
		if align=="c":
			left = x+(w-spare)/2
		elif align=="r":
			left = x+w-spare
		elif rtl():
			left = x+widest-spare
		var at = Vector2(left,y+i*found.gap)
		if outline>0:
			draw_string_outline(f,at,found.lines[i],HORIZONTAL_ALIGNMENT_LEFT,-1,found.size,outline,edge)
		draw_string(f,at,found.lines[i],HORIZONTAL_ALIGNMENT_LEFT,-1,found.size,color)

func words_on(key,at=Vector2.ZERO,region=Rect2(0,0,512,768),tint=Color.WHITE,stretch=1.0):
	if lang in drawn or not art.has(key):
		return
	for e in art[key]:
		var b = Rect2(e.box[0],e.box[1],e.box[2]-e.box[0],e.box[3]-e.box[1])
		if not region.encloses(b):
			continue
		var s = translated("@"+e.word)
		if testing and s=="@"+e.word:
			problems[lang+" missing: "+s] = true
		var f = rounded if e.font=="round" else pixel
		var pitch = e.size*(1.4 if scripts.has(lang) else e.gap)
		var rows = maxi(1,int((b.size.y+e.size*0.3)/pitch))
		if e.has("title") or e.has("led"):
			rows = 1
		var found = fit(s,b.size.x,rows,maxf(pitch,b.size.y/rows) if rows==1 else pitch,int(e.size),mini(int(e.least),10),f)
		var n = found.lines.size()
		var y = b.position.y+b.size.y/2-(n-1)*found.gap/2+found.size*0.36
		if e.valign=="t":
			y = b.position.y+found.size*(1.05 if scripts.has(lang) else 0.88)
		elif e.valign=="b":
			y = b.end.y-found.size*0.2
		var place = at-region.position if region.position!=Vector2.ZERO else at
		var left = place.x+b.position.x
		if e.has("led"):
			write({"lines":found.lines,"size":found.size,"gap":found.gap},left,place.y+y,b.size.x,"c",f,Color(e.edge),Color(e.edge),18)
			led.show_words(found.lines[0],Vector2(left+(b.size.x-width(found.lines[0],found.size,f))/2,place.y+y),f,found.size,Color(e.fill),Vector2(130,574) if key=="finish_word" else Vector2.ZERO,stretch)
		else:
			write(found,left,place.y+y,b.size.x,e.align,f,Color(e.fill)*tint,Color(e.edge)*tint,int(e.stroke*2))

func paint(key,at=Vector2.ZERO,tint=Color.WHITE):
	# A picture that may have words of its own.
	draw_texture(picture(key),at,tint)
	words_on(key,at,Rect2(0,0,512,768),tint)

'''+s[j:]
r('"packed":"home","done":"exercise"}','"packed":"home","langs":"home","done":"exercise"}')
r('''				set_language(languages.keys()[(languages.keys().find(lang)+1)%languages.size()])''','''				go("langs")
		"langs":
			if p.y>690:
				if p.x<170:
					go("home")
			else:
				for i in languages.size():
					if language_box(i).has_point(p):
						sound.play(0,1,0)
						choose_language(languages.keys()[i])
						go("home")''')
r('	draw_texture(picture(choices[activity] if selected else "study"),Vector2.ZERO)','	paint(choices[activity] if selected else "study")')
r('	draw_texture(picture("result"),Vector2.ZERO)','	paint("result")')
r('	draw_texture(picture("pass" if good else "fail"),Vector2(170,172))','	paint("pass" if good else "fail",Vector2(170,172))')
r('			draw_texture(picture(key),Vector2.ZERO)\n			if state=="main":','			paint(key)\n			if state=="main":')
r('			draw_texture(picture(reviews[activity][page]),Vector2.ZERO)','			paint(reviews[activity][page])')
r('''			problems[lang+" missing: "+labels[key]] = true
		var lines =''','''			problems[lang+" missing: "+labels[key]] = true
		if not lang in drawn:
			var found = fit(translated(labels[key]),234,2,25,22,13,pixel)
			write(found,at.x+132,at.y+(55 if found.lines.size()==1 else 42),244,"c",pixel,Color.BLACK)
		var lines = [] if not lang in drawn else''')
r('''func block(s,x,y,size,w,gap):
	# Several lines from the left, all at one size, in the pixel lettering of the original.
''','''func block(s,x,y,size,w,gap,rows=6):
	# Several lines from the left, all at one size, in the pixel lettering of the original.
	if not lang in drawn:
		if testing and not strings.has(s):
			problems[lang+" missing: "+s] = true
		var found = fit(translated(s),w,rows,gap,size,13,pixel)
		write(found,x+(w-widest_of(found) if rtl() else 0.0),y,w,"l",pixel,Color.BLACK)
		return
''')
r('''func finish_word(time):
	var word = Vector2(300,80)*Vector2(1,smoothstep(0.0,0.35,time))
	draw_texture_rect(''','''func widest_of(found):
	var most = 0.0
	for line in found.lines:
		most = maxf(most,width(line,found.size,pixel))
	return most

func finish_word(time):
	var word = Vector2(300,80)*Vector2(1,smoothstep(0.0,0.35,time))
	if not lang in drawn:
		var tall = maxf(0.01,word.y/80)
		draw_set_transform(Vector2(130,574-word.y/2),0,Vector2(1,tall))
		words_on("finish_word",Vector2.ZERO,Rect2(0,0,512,768),Color.WHITE,tall)
		draw_set_transform(Vector2.ZERO)
		return
	draw_texture_rect(''')
r('	draw_texture_rect_region(picture(key),Rect2(at,Vector2(w,h)),Rect2(x,y,w,h))','	draw_texture_rect_region(picture(key),Rect2(at,Vector2(w,h)),Rect2(x,y,w,h))\n	words_on(key,at,Rect2(x,y,w,h))')
r('''func _draw():
	draw_rect(Rect2(0,0,512,768),ink)
''','''func language_box(i):
	return Rect2(24+236*(i%2),96+65*(i/2),228,57)

func globe(at,r,c):
	draw_arc(at,r,0,TAU,40,c,2,true)
	draw_line(at-Vector2(r,0),at+Vector2(r,0),c,2)
	draw_line(at-Vector2(0,r),at+Vector2(0,r),c,2)
	for side in [-1,1]:
		var curve = PackedVector2Array()
		for i in 21:
			var a = PI*i/20-PI/2
			curve.append(at+Vector2(cos(a)*r*0.5*side,sin(a)*r))
		draw_polyline(curve,c,2,true)

func _draw():
	led.clear()
	draw_rect(Rect2(0,0,512,768),ink)
''')
r('''			draw_string(pixel if lang=="ja" else font,Vector2(0,733),languages[lang],HORIZONTAL_ALIGNMENT_CENTER,512,21)''','''			box(136,694,240,54,Color("273f60"))
			globe(Vector2(166,721),13,Color.WHITE)
			draw_string(font,Vector2(190,729),languages[lang],HORIZONTAL_ALIGNMENT_CENTER,156,21)
		"langs":
			globe(Vector2(256,48),26,gold)
			for i in languages.size():
				var code = languages.keys()[i]
				var b = language_box(i)
				box(b.position.x,b.position.y+4,b.size.x,b.size.y,Color("0b182b"))
				box(b.position.x,b.position.y,b.size.x,b.size.y,gold if code==lang else Color("f3f7ff"))
				draw_string(script_font(code),b.position+Vector2(0,37),languages[code],HORIZONTAL_ALIGNMENT_CENTER,b.size.x,23,ink)''')
r('''			draw_multiline_string(font,Vector2(32,210),questions[question][0],HORIZONTAL_ALIGNMENT_CENTER,448,25)''','''			if lang in drawn:
				draw_multiline_string(font,Vector2(32,210),questions[question][0],HORIZONTAL_ALIGNMENT_CENTER,448,25)
			else:
				write(fit(questions[question][0],448,5,35,25,16,font),32,200,448,"c",font,Color.WHITE)''')
r('["history","sound","quiz","result","modern","packed"]:\n		button("Back"','["history","sound","quiz","result","modern","packed","langs"]:\n		button("Back"')
r('					detail += "  ·  %s %d / %d" %','					detail += ("  ·  %s \\u2066%d / %d\\u2069" if rtl() else "  ·  %s %d / %d") %')
# tests
r('''	for code in languages:
		set_language(code)
		assert(lang==code and questions.size()==10)
''','''	for code in languages:
		if not code in drawn:
			shared_language(code,words,blocks)
	for code in drawn:
		set_language(code)
		assert(lang==code and questions.size()==10)
''')
r('''	set_language("xx")
	assert(lang=="en")
	return true
''','''	set_language("xx")
	assert(lang=="en")
	for a in [["pt_BR","pt"],["zh_CN","zh"],["zh_TW_#Hant","zh-TW"],["zh_Hans_HK","zh"],["zh-HK","zh-TW"],["in_ID","id"],["fr_CA","fr"],["nl_NL","en"],["en_US","en"]]:
		assert(match_locale(a[0])==a[1],a[0])
	# The language list: every box picks its language, and the choice is kept.
	for i in languages.size():
		go("home")
		tap(256,720)
		assert(state=="langs")
		var c = language_box(i).get_center()
		tap(c.x,c.y)
		assert(state=="home" and lang==languages.keys()[i] and records.get_value("settings","language")==lang)
	go("langs")
	tap(80,720)
	assert(state=="home")
	records.erase_section("settings")
	set_language("en")
	return true

func shared_language(code,words,blocks):
	# A language without pictures of its own: no phrase missing, every letter in its font, and every text on a picture fits.
	set_language(code)
	assert(lang==code and questions.size()==10)
	for s in words+blocks:
		assert(strings.has(s),code+" "+s)
	var letters = {}
	for s in strings.values()+questions.reduce(func(a,b): return a+b,[]):
		for c in s:
			letters[c] = true
	for c in letters:
		for f in ([pixel] if c in "①■" else [font,pixel,rounded]): # headings and menus never use those two
			assert(c in "\\n\\u2066\\u2069" or f.has_char(c.unicode_at(0)),code+" cannot write "+c)
	for word in words:
		if not stations.has(word):
			assert(width(translated(word).replace("\\n"," "),12,font)<=502,word)
	for q in questions:
		assert(q.size()==5)
		fit(q[0],448,5,35,25,16,font)
	for key in art:
		assert(load("res://blank/"+key+".png").get_size()==load("res://en/"+key+".png").get_size(),key)
		assert(picture(key)==load("res://blank/"+key+".png"),key)
		for e in art[key]:
			assert(strings.has("@"+e.word),code+" "+e.word)
	assert(picture("vat")==load("res://en/vat.png"))
''')
open(p,'w',encoding='utf8',newline='\n').write(s)

p='outputs/source/lot.gd';s=open(p,encoding='utf8').read()
r('g.block(now[0],38,120,24,430,40)','g.block(now[0],38,120,24,430,40,1)')
r('g.block(now[1],38,160,24,244 if photo else 440,40)','g.block(now[1],38,160,24,244 if photo else 440,40,5)')
open(p,'w',encoding='utf8',newline='\n').write(s)
p='outputs/source/service.gd';s=open(p,encoding='utf8').read()
r('''	var size = 22
	var lines = g.translated(s).split("\\n")
''','''	if not g.lang in g.drawn:
		if g.testing and not g.strings.has(s):
			g.problems[g.lang+" missing: "+s] = true
		var found = g.fit(g.translated(s),w,2,30,22,14,g.pixel)
		g.write(found,cx-w/2.0,y-(found.lines.size()-1)*found.gap/2,w,"c",g.pixel,Color.BLACK)
		return
	var size = 22
	var lines = g.translated(s).split("\\n")
''')
r('g.block(PANEL,338,42,22,150,26)','g.block(PANEL,338,42,22,150,26,2)')
r('''	g.draw_texture(g.picture("v_card%d" % cards[i]),Vector2(SLOTS[i],0)+places.card+off,tint)''','''	g.paint("v_card%d" % cards[i],Vector2(SLOTS[i],0)+places.card+off,tint)''')
open(p,'w',encoding='utf8',newline='\n').write(s)
