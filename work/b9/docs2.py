# One time change: handoff after the switch to ecdp-rust as reference. Already applied.
p='HANDOFF.md';s=open(p,encoding='utf8',newline='').read();crlf='\r\n' in s;s=s.replace('\r\n','\n')
def r(a,b):
 global s;assert s.count(a)==1,(s.count(a),a);s=s.replace(a,b)
r('Work in D:\\Work','**Read RUST-REFERENCE.md next.** Since 2026-12-24 ecdp-rust is the main reference for steps, points, hint costs, touch areas and timings: look them up there instead of measuring. Take facts only, never code.\n\nWork in D:\\Work')
r('The ecdp-rust subdirectory is an unrelated research checkout. The root has no Git history to fall back on.','The ecdp-rust subdirectory is someone else\'s project, used as reference only. The root became a Git repository during Build 09, made by another session; archive copies are still made for every build.')
i=s.index('- ecdp-rust is Buck9874');j=s.index('\n',i)
s=s[:i]+'- ecdp-rust is Buck9874/ecdp-rust at reported commit 8550f32861b17b748f8ed83928aa6f380e8683bb. It is the main reference for rules, as RUST-REFERENCE.md explains (the user\'s decision, passed on by another session). No published license was found: do not run, vendor, copy or translate its code. Its claim of 20 passing games was not verified here. Use the supplied game for pictures, and when something looks wrong or disagrees with an earlier measurement. Avoid automatic ROM discovery or third-party extraction tools.'+s[j:]
i=s.index('- Letting go halfway shows the hint at once');j=s.index('\n',i)
s=s[:i]+'- Letting go halfway shows the hint at once and costs the same: patties, tray, turner before or during a push, lifted stack, turner on the way to the towel. Letting go is free only while the turner is still moving after a push.\n- Looked up in ecdp-rust: a hint while carrying the tray down costs 1; touching next to the turner between pushes, or next to the lifted stack, shows the hint; a hint while already rubbing the towel costs 5 instead of 2. Also the lengths of laying (1.67 s), cleaning hands (2 s), cooking (3 s) and a push (0.9 s).\n- **ecdp-rust differs for the cabinet.** For Sausage it puts the SAUS slot around x 352, y 532 and the timer at x 316, y 448. The supplied game ignored a drop there and took it near x 146 to 180, y 560, and the timer at x 128 to 138, y 454 to 458. grill.rs says it uses the default cabinet layout, so check the cabinet positions of every activity on the supplied game.'+s[j:]
r('animation lengths (taken from 4 to 10 frame steps), 30 pixels for the later pushes, the tray turning in three pictures, and that a finger resting on the turner after a push may be lifted for free. The pink success ring is left out. Not measured: what a hint during the tray\'s way down costs apart from letting go.','the grill plate taking 1.9 s, 30 pixels for the later pushes (ecdp-rust: about 44), and the tray turning in three pictures. The pink success ring is left out.')
r('Best next one. Green button 4 instead of 3, clean hands 0 on the same tap (not looked into).','Points differ, see grill.rs.')
r('- Verified: editor and packaged Windows tests; in the staged web build Sausage Patty','- docs2.py is also already applied.\n- Verified: editor and packaged Windows tests; in the staged web build Sausage Patty')
i=s.index('Do one activity per chat');j=s.index('2. Wire more')
s=s[:i]+'''Do one batch per chat, one at a time, because they all edit main.gd. The batches are from RUST-REFERENCE.md:

1. Remaining activities:
   - 10:1, 4:1 and Teriyaki Patty, on top of sau.gd
   - Canadian Bacon and Fish Portions
   - Cheeseburger, Big Mac, Teriyaki McBurger and Filet-O-Fish
   - Quarter Pounder, Double Quarter Pounder and Egg McMuffin
   - Front Counter and Drive-Thru

   Before them, Build 10 takes the four fries and hashbrowns corrections listed in that file. Another session has them.
'''+s[j:]
open(p,'w',encoding='utf8',newline='').write(s.replace('\n','\r\n') if crlf else s)
p='outputs/README.md';s=open(p,encoding='utf8',newline='').read();a='In Sausage Patty it goes for everything you drag.';assert s.count(a)==1
s=s.replace(a,a+' Touching beside the turner between two pushes does it too, and a hint while rubbing the towel costs 5.')
a='the pass mark of 90 and the cost of each hint were measured on the supplied game.';assert s.count(a)==1
s=s.replace(a,a+' A few Sausage Patty details follow notes from the ecdp-rust project.')
open(p,'w',encoding='utf8',newline='').write(s)
