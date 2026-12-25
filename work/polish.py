from pathlib import Path
p=Path('outputs/source/main.gd')
s=p.read_text(encoding='utf8')
s=s.replace('if state=="vat" and age<0.27:', '''if state in ["tray","hang","salt"] and age<0.23:
		var previous = {"tray":"transfer","hang":"returning","salt":"right"}[state]
		var direction = -1 if state=="hang" else 1
		var shift = int(512*smoothstep(0.0,0.23,age))
		draw_texture(picture(previous),Vector2(-shift*direction,0))
		draw_texture(picture("arches" if state=="salt" else state),Vector2((512-shift)*direction,0))
	if state=="vat" and age<0.27:''')
s=s.replace('if state in hints or state == "review":', 'if state in hints or state == "review":')
s=s.replace('if next=="tray":','''if next=="tray":''')
s=s.replace('if not testing:\n			records.save(STATS)', 'if not testing and records.save(STATS)!=OK:\n			message("Could not save practice history")')
s=s.replace('if state=="drain" and grab==5:', '''if state in ["bag","filled"]:
		box(168,16,176,47,ink)
		text_line("Carton %d / 3" % carton,48,22,gold,168,176)
	if state=="drain" and grab==5:''')
s=s.replace('if state=="bag":\n			var center', 'if state=="bag":\n			var center')
s=s.replace('part("salt",259,682,31,86,Vector2(292,682))','draw_texture_rect_region(picture("bag2"),Rect2(289,699,57,69),Rect2(262,699,24,69))')
s=s.replace('var temp = "user://test-roundtrip.cfg"', 'var temp = "user://test-roundtrip-%d.cfg" % Time.get_ticks_usec()')
s=s.replace('assert(records.save(temp)==OK)', 'var saved = records.save(temp)\n	assert(saved==OK)').replace('assert(check.load(temp)==OK and', 'var loaded = check.load(temp)\n	assert(loaded==OK and')
p.write_text(s,encoding='utf8')
