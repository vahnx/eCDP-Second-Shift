# One-time doc edit for Build 22. Already applied.
import sys;sys.path[:0]=['work/b21']
from docs import sub
if __name__=='__main__':
 sub('outputs/README.md',[('Native practice 21','Native practice 22'),('* **French Fries.** Check all five','''* **Challenge the McDonald's.** The original's quiz, opened with two taps on the main menu. Choose the Beginner or the Advance Course and tap Start. Each round asks ten of the course's 50 questions, some with a photo; tap one of three answers before the bar runs out after about 21 seconds. The O and X line keeps your score, ten points each, and the end has a comment for every result and a Retry button. The door at the top left leaves the quiz. No result is stored, as in the original.
* **French Fries.** Check all five''')])
 sub('HANDOFF.md',[('Continue from Build 21','Continue from Build 22'),('- **Build 21 has MGR Mode**','- **Build 22 has the quiz Challenge the McDonald\'s** (quiz.gd): see "Build 22".\n- **Build 21 has MGR Mode**'),
('## Texts still in English','''## Build 22

- **quiz.gd is Challenge the McDonald's**: course choice, dialog, countdown, ten questions, result. Order and texts from ecdp-rust (challenge.rs), all times and sounds from captures and the overlay's own calls: 64 frames per countdown number, START! 48, one letter every 3.3 frames, 1280 frames per question, O or X 19, then three blinks, FINISH! 100. Effects: 110 on the tenth question, 111 every 64 frames in the last 320, 118 next question, 119 right, 120 wrong.
- quiz.dat in each language, [course][50] = [question, picture or -1, right, wrong, wrong]. The answers are shuffled in the game. work/b22/lang/<code>.txt has a translation in the order of questions.txt, "/" separates nothing there: plain text, four fields with |.
- **Order of the text builders: work/b20/build_soc.py, work/b21/build_mgr.py, work/b22/build_quiz.py.** Art: work/b22/assets.py.
- Tools: work/b22/cast.js saves every emulator frame with its time, changes.py and regions.py read the timing out of it, find.py finds a sprite in a capture.
- Checks: test.sh, shots.sh (18 languages), web_steps.cjs. Verified: editor and packaged Windows tests, APK signature, a full round in the browser in English, French and Japanese. Not checked: a real Android device, play by hand on Windows.

## Texts still in English'''),
('3. Challenge the McDonald\'s: two courses of 50 questions (challenge.rs).','3. ~~Challenge the McDonald\'s~~: done in Build 22.')])
