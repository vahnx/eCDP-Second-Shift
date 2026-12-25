# Where the words on screen come from

Done in Build 04 for English, French and Japanese. To change wording, edit `work/b4/words.py`, run `python work/b4/translate.py`, then import, test and export.

| Kind | Where |
|---|---|
| Pictures with their own words, one copy per language in `outputs/source/<language>/` | main, pink, exercise, self, study, choice, choice_hash, fries, p1–p5, hc0–hc4, choice_egg, ec0–ec4 (made by `work/b6/translate_eggs.py`), choice_lot, lc0–lc2 (made by `work/b7/translate_lot.py`), choice_muf, mc0–mc4 (made by `work/b8/translate_muf.py`), choice_sau, sc0–sc5 (made by `work/b9/translate_sau.py`), t_choice, t_card0–5 (10:1), f_choice, f_card0–5 (4:1), k_choice, k_card0–5 (Teriyaki) (made by `work/b10/translate_grill.py`), b_choice, b_card0–3 (Canadian Bacon), p_choice, p_card0–4 (Fish Portions) (made by `work/b11/translate_cards.py`), finish_word, result, pass, fail |
| Kitchen pictures, no words, English folder only | everything else at 512 × 768. `scene()` in `main.gd` writes the station bubble, fast-forward label, message bar and min/sec |
| Self Study list | Only the upper screen and the Back button come from study and the choice pictures. The rows are live text on list, list_sel, list_knob, list_top and list_end (no words except Back, which is covered, and the OK stamp) |
| Sausage films | s_open0–10, s_close0–10, s_cook0–14, s_lay0–7, s_p*, s_q* are 512 × 384 pictures of the lower screen without words |
| Patty films | t_* (10:1), f_* (4:1), k_* (Teriyaki) with open names like the sausage films, also without words |
| Burgers | c_* (Cheeseburger), g_* (Big Mac), y_* (Teriyaki McBurger), o_* (Filet-O-Fish) and u_* (shared stations): no words, except choice and card0–4, which exist per language and are made by `work/b12/translate_cards.py` |
| Bacon and fish | b_* (Canadian Bacon) and p_* (Fish Portions) with other names: stations, films and loose parts, without words |
| Live text | `strings.dat`, `check.dat` |

Missing files fall back to English. finish_word is 300 × 80, pass and fail are 180 × 124, all transparent.

Same in every language: Stack Shift, eCDP and SOC names, the OK stamp, the toaster names HEMT-12 and MT-12, sound track codes, the arches, the MUFF, SAUS, EGG, 10:1, 4:1, TERI, CBAC and FISH lights on the holding cabinet, the restaurant sign, the tiny words on the wet floor sign and on the SOC Guide book, the temperatures in °C and °F on the sausage and patty cards, and the tiny unreadable ribbon on the hand washing badge. `finish` is an unused leftover from Build 02 and still has English words.

The English pictures no longer contain Japanese. The untouched originals are in `archive/Build03-source-before-languages/en`.

## The other 15 languages

zh, zh-TW, hi, es, ar, bn, pt, ru, ur, id, de, ko, it, tr and pl have no pictures of their own. They share the wordless pictures in `outputs/source/blank/`, and `words_on()` in `main.gd` writes the words where `blank/art.dat` says.

- To change wording, edit `work/b16/lang/<code>.txt` (one phrase per line, in the order of the numbered list in `work/b16/base.py`; `|` is a new line), then run `python work/b16/build_lang.py`, import, test and export.
- After changing an English picture or phrase that has words on it, also update `base.py` and all 15 files, and run `python work/b16/blank.py`.
- `sh work/b16/shots.sh de ar` draws every screen in those languages and lists missing or overflowing text. Without codes it does all 18.
