# Adds the titles of the SOC films to soc.dat in French and Japanese. Safe to rerun, after work/b20/build_soc.py:  python work/b23/film_titles.py
import json,sys
from pathlib import Path
sys.stdout.reconfigure(encoding="utf-8");O=Path('outputs/source')
T='''From setting fries down...|De la cuisson des frites...|ポテトの投入から
...To shaking the basket|...au secouage du panier|バスケットを振るまで
From removing the basket...|De la sortie du panier...|バスケットの引き上げから
...To transferring the fries|...au transfert des frites|ポテトを移すまで
French Fries (M-Size)|Frites (format M)|マックフライポテト（Mサイズ）
Bagging|Ensachage|バギング
Setting The Basket Down|Descente du panier|バスケットの投入から
And Removing It Again|et sortie du panier|引き上げまで
Bagging Hashbrowns|Ensachage des hashbrowns|ハッシュポテトのバギング
Breaking Eggs|Casser les œufs|たまごを割るところから
Add Hot Water|et ajouter l'eau chaude|お湯を入れるまで
Open Egg Cooker Lid|Ouvrir le couvercle|エッグクッカーのふたを開けて
Removing It|et retirer les œufs|取り出すまで
Splitting The Muffins|Ouvrir les muffins|マフィンを分けるところから
Toasting The Muffins|et les toaster|トーストするまで
Out Of The Toaster|De la sortie du toaster|トースターから取り出して
Arranging On UHC Tray|à la mise en bac UHC|UHCトレイに並べるまで
Assembling Patties|Préparer les steaks|パティの準備から
Arrange Patties On Grill|et les poser sur le gril|グリルに並べるまで
Opening The Platen|Ouvrir le plateau|プラテンを開けて
Removing The Patties|et retirer les steaks|パティを取り出すまで
Canadian Bacon Operations|Cuisson du bacon canadien|カナディアンベーコンの作業
Egg McMuffin Assembly|Assemblage de l'Egg McMuffin|エッグマックマフィンの組み立て
Toasting Buns|Toaster les pains|バンズのトースト
Regular Buns|Pains classiques|レギュラーバンズ
Big Mac Buns|Pains Big Mac|ビッグマックバンズ
Steaming Regular Buns|Pains classiques à la vapeur|レギュラーバンズのスチーム
Assembling Cheeseburgers|Assemblage des cheeseburgers|チーズバーガーの組み立て
Big Mac Assembly|Assemblage du Big Mac|ビッグマックの組み立て
Filet-O-Fish Assembly|Assemblage du Filet-O-Fish|フィレオフィッシュの組み立て
Fish Portions Down|Du plongeon du poisson|フィッシュポーションの投入から
Until Cooking in Frier|à la cuisson dans la friteuse|フライヤーでの調理まで
Remove fish portions|De la sortie du poisson|フィッシュポーションを取り出して
Until placed on UHC tray|à la mise en bac UHC|UHCトレイに置くまで'''
t={a:(b,c) for a,b,c in(x.split('|') for x in T.splitlines())}
B=json.loads((O/'en/soc.dat').read_text(encoding='utf8'))
F={p['f'] for c in B for i in c['items'] for p in i['pages'] if 'f' in p}
for n,l in enumerate(('fr','ja')):
 d=json.loads((O/l/'soc.dat').read_text(encoding='utf8'))
 for f in F:d[f]='\n'.join(t[x][n] if x in t else x for x in f.split('\n'))
 (O/l/'soc.dat').write_text(json.dumps(d,ensure_ascii=False,indent=0),encoding='utf8',newline='\n')
print(len(F),{x for f in F for x in f.split('\n') if x not in t})
