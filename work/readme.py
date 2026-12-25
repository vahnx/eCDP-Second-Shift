from pathlib import Path
p=Path('outputs/README.md')
s=p.read_text(encoding='utf8').replace('practice 01','practice 02').replace('The other original tiles are reference artwork except Self Check, which opens a ten-question French Fries quiz.', 'My History opens a local record of practice completions and best scores. Self Check opens a ten-question French Fries quiz. Other tiles are reference artwork.')
s=s[:s.index('At 2:25')]+"""At 2:25 lift the basket, then move the handle up and down three times and lower it again. Tap fast-forward again, then the flashing timer. Lift and hold for five seconds. Slide the basket to the right edge.
* Tap the holding timer above the bagging table. Drag the basket into the left tray. After it empties, slide the basket off the left edge, hang it on the bar above the vat and tap the right edge or press Right.
* Drag the salt shaker across the three arches. Stir by dragging the scoop up and down three times in the fries. Drag the indicated carton over the fries and shake it left and right three times. Release, then drag the filled carton to the rack. Repeat for three cartons.
* Hold for hints, or wait three seconds. Escape or Android Back goes back. Local practice history uses Godot user storage. It is independent of your original save. No scores are uploaded.
"""+s[s.index('* Modern'):]
s=s.replace('The original startup, login, progression, other training areas, cooking after the shake, draining, seasoning and serving are absent.', 'The original startup, login, crew progression, other training areas and original scoring are absent. The later cartons reuse captured art. Practice completion and local statistics are custom.').replace('Mixing, envelope','Audio mixing, envelope')
p.write_text(s,encoding='utf8')
