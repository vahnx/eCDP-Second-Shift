# Adds the film player's words to strings.dat of 17 languages. Safe to rerun, after build_quiz.py:  python work/b23/build_film.py
import sys,json
from pathlib import Path
sys.path[:0]=['work/b21']
import build_mgr as m
K=["Play","Pause","Back to Top"];O=Path('outputs/source')
T='''zh|播放|暂停|回到开头
zh-TW|播放|暫停|回到開頭
hi|चलाएँ|रोकें|शुरू से
es|Reproducir|Pausa|Al principio
ar|تشغيل|إيقاف مؤقت|من البداية
fr|Lecture|Pause|Retour au début
bn|চালান|থামান|শুরু থেকে
pt|Reproduzir|Pausar|Voltar ao início
ru|Пуск|Пауза|В начало
ur|چلائیں|روکیں|شروع سے
id|Putar|Jeda|Ke awal
de|Abspielen|Pause|Zum Anfang
ja|再生|一時停止|最初に戻る
ko|재생|일시정지|처음으로
it|Riproduci|Pausa|Dall'inizio
tr|Oynat|Duraklat|Başa dön
pl|Odtwórz|Pauza|Od początku'''
for x in T.splitlines():
 l,*w=x.split('|');old=json.loads((O/l/'strings.dat').read_text(encoding='utf8'))
 for k,v in zip(K,w):
  if old.get(k,v)!=v:print(l,'changes',k,old[k],'->',v)
 m.write(l,w,K,())
