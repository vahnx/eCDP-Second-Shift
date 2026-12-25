# One-time doc edit for Build 21. Already applied.
def sub(f,pairs):
 s=open(f,encoding='utf8',newline='').read();nl='\r\n' if '\r\n' in s else '\n';s=s.replace('\r\n','\n')
 for a,b in pairs:
  assert s.count(a)>=1,a;s=s.replace(a,b,1)
 open(f,'w',encoding='utf8',newline='').write(s.replace('\n',nl))
if __name__=='__main__':
 sub('outputs/README.md',[('Native practice 20','Native practice 21'),('* **French Fries.** Check all five','''* **MGR Mode.** The original's manager screens, opened with two taps on the main menu. Crew Entry registers up to ten crew members (ID, name, face, age and store number on the original's keyboard) and deletes them after a confirmation. Verification shows a crew member's chart: change crew with the arrows beside the figure, sign off what is pending with SOC Passed, and send the Take-Off message. Store Layout and Wi-Fi Network keep their settings like the original; every connection ends with the original's own notice that the service has closed. The game never uses the network, and there is no manager password.
* **French Fries.** Check all five''')])
 sub('HANDOFF.md',[('Continue from Build 20','Continue from Build 21'),('- **Build 20 has the whole SOC Guide**','- **Build 21 has MGR Mode** (mgr.gd, and the manager side of the chart in crew.gd): see "Build 21".\n- **Build 20 has the whole SOC Guide**'),
('## Texts still in English','''## Build 21

- **mgr.gd is MGR Mode**: menu, Crew Entry (register and delete), Store Layout, Wi-Fi Network and the eCDP Ranking screen. **Verification is crew.gd's Recognition Chart with manager = true**: change of crew, SOC Passed, Take-Off message.
- Records: crewN has id, age and store besides name and face; passed and status as in RUST-REFERENCE.md (Take-Off: sent 2, seen 3). crew/started says that crew entry has been used, so having no crew member at all is possible; without it the default crew member is made as before. shop holds prep, bagging, arch and any. As in the original, the layout settings change nothing in the activities.
- Two or more crew members: scores go to the one chosen in My History. Existing scores belong to the default crew member and stay.
- Wording: work/b21/words.txt (17 languages, order of keys.json) through build_mgr.py. **Run it after work/b20/build_soc.py.** Japanese is the original's wording, the rest are drafts. Art: work/b21/assets.py. patch.py and patch2.py were one-time changes.
- Approximations: the supplied game waits forever for a connection in the emulator, so the last Wi-Fi page (service ended) and the eCDP Ranking page follow ecdp-rust and the game's own texts, not a capture. The original asks for a manager password first; left out on purpose.
- Checks: work/b21/test.sh, shots.sh (18 languages), captures of the original in work/b20/ref. Verified: editor and packaged Windows tests, APK signature, browser play in English, French and Japanese with a restart in between. Not checked: a real Android device, play by hand on Windows.

## Texts still in English'''),
('2. MGR Mode: crew entry with keyboard and faces, sign-offs (Verification, a variant of crew.gd\'s chart), store layout, Wi-Fi notice (crewentry.rs, keyboard.rs, chart.rs, layout.rs, wifi.rs). Until then there is only one crew member.','2. ~~MGR Mode~~: done in Build 21.')])
