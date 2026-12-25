import re
def sub(f,pairs):
 s=open(f,encoding='utf8',newline='').read();nl='\r\n' if '\r\n' in s else '\n'
 for a,b in pairs:
  assert s.count(a)>=1,a;s=s.replace(a,b.replace('\n',nl),1)
 open(f,'w',encoding='utf8',newline='').write(s)
sub('outputs/README.md',[('Native practice 19','Native practice 20'),
('The pink SOC Guide book ends the training without a score and opens eight pages to read; pages with an exclamation mark have extra Advice.','The pink SOC Guide book ends the training without a score and opens the matching pages of the SOC Guide; Back starts the training again.'),
('* **French Fries.**','* **SOC Guide.** Select eCDP Exercise, then SOC Guide, tapping each twice. Pick one of eleven areas, then a chapter, again with two taps each. Turn the pages with Prev Page and Next Page; the round button with the exclamation mark opens extra Advice. The original\'s 24 films are not in yet: their Movie button says so. The page texts are in English in every language so far; titles, lists and buttons are translated.\n* **French Fries.**'),
])
sub('HANDOFF.md',[('Continue from Build 19','Continue from Build 20'),
('## Current state\n'.replace('\n','\r\n') if b'\r\n' in open('HANDOFF.md','rb').read() else '## Current state\n','## Current state\n\n- **Build 20 has the whole SOC Guide** (soc.gd): see "Build 20".'),
('Build 19 in the current D: outputs folder is the working copy, archived in archive\\Build19, with its source in archive\\Build19-source; it was exported by work/build19.sh.','The newest build in the D: outputs folder is the working copy. Every build NN since 17 is archived in archive\\BuildNN, its source in archive\\BuildNN-source, exported by work/buildNN.sh; since 20 work/release.sh NN does the copying.'),
('## What the replica still lacks','''## Build 20

- **soc.gd is the original's SOC Guide**: category list, item lists, 622 pages with 299 pictures, 672 pages of Advice, and the tile on eCDP Exercise. The old chapter in lot.gd is gone; the pink book of Lot & Lobby and the soc rows of the Recognition Chart open the right place and lead back.
- **ui.gd is the base of all screens made since then**: sprites from one sheet per feature at the DS's size, positions in DS pixels, lettering. work/b20/pack.py packs the sheets from the supplied game's files.
- Text: en/soc.dat holds chapters, items and pages. The other languages have a soc.dat with English text to translation; anything missing shows English. work/b20/build_soc.py writes them from titles.txt and text/<language>.txt. **Run it after work/b18/build_check.py.**
- Missing translations: see "Texts still in English".
- Some page pictures contain Japanese words, as in the original with the English patch.
- Leaving an item list records the chapter as read for the current crew member.
- Checks: work/b20/test.sh, shots.sh (18 languages), cmp.py (beside captures of the supplied game), node work/web.cjs b20 en work/b20/web_steps.cjs (plays the staged web build; web.cjs works for every later build). Verified: editor and packaged Windows tests, all 18 languages, the web build in English, French and Japanese, APK signature.

## Texts still in English

- The SOC Guide's page and Advice texts in all languages except English (about 1,000 texts). Titles, lists and buttons are translated, and so is the chapter Cleaning Store.

## What the replica still lacks'''),
('1. SOC Guide: 10 of 11 chapters, and the original\'s category and item lists (soc.rs).','1. ~~SOC Guide~~: done in Build 20, except its films (4) and page translations.')])
