# One time change, already applied: the words of Build 11.
p='work/b4/words.py';s=open(p,encoding='utf8').read();assert 'bacon_card' not in s
W=""" 'bacon_card':(None,'Bacon\\ncanadien','カナディアン\\nベーコン'),
 'bacon_ok':(None,'Bien cuit','正しく焼けている'),
 'cooker_temp':(None,'Température du cuiseur','エッグクッカーの温度'),
 'fish_card':(None,'Portion de\\npoisson','フィッシュ\\nポーション'),
 'fresh_hot':(None,'Très chaud et frais','熱々でできたて'),
 'soft_in':(None,'Croustillant dehors,\\nmoelleux dedans','外はカリカリ\\n中はふんわり'),
 'fish_ok':(None,'Bien cuit','正しい火の通り'),
 'led_fish':(None,'Filet-O-Fish','フィレオフィッシュ'),
 '335':('3 min 35 s ± 5 s','3 min 35 s ± 5 s','3分35秒±5秒'),
"""
i=s.index('\nS={');j=s.rindex('}',0,i);s=s[:j]+W+s[j:]
T=[
('HLZ','HLZ','HLZ'),
('Reach-In Freezer','Congélateur vertical','リーチイン冷凍庫'),
('Frier-2\\n(McNuggets)','Friteuse 2\\n(McNuggets)','フライヤー2\\n（マックナゲット）'),
('Please slide basket to left.','Glissez le panier vers la gauche.','バスケットを左へスライドしてください。'),
('Take a tray from the shelf below','Prenez un plateau sur l’étagère du bas','下の棚からトレーを取ろう'),
('Put the tray in front of the egg cooker','Posez le plateau devant le cuiseur à œufs','トレーをエッグクッカーの前に置こう'),
('Tap the pack to open the bacon','Touchez le paquet pour ouvrir le bacon','ベーコンの袋をタッチして開けよう'),
('Lay a slice on the egg cooker, from right to left','Posez une tranche sur le cuiseur, de droite à gauche','ベーコンを右から順にエッグクッカーへ並べよう'),
('Bring the turner to the right of the slice to turn it','Amenez la pelle à droite de la tranche pour la tourner','ターナーをベーコンの右側に当てて裏返そう'),
('Collect the slices with the turner, from right to left','Ramassez les tranches avec la pelle, de droite à gauche','ターナーで右から順にベーコンを集めよう'),
('Carry the bacon to the tray','Portez le bacon dans le plateau','ベーコンをトレーに運ぼう'),
('Slide the tray into the empty CBAC shelf','Glissez le plateau à la place CBAC vide','空いているCBACの棚にトレーを入れよう'),
('Tap the CBAC timer','Touchez la minuterie CBAC','CBACのタイマーをタッチ'),
('Take a fish portion from the box','Prenez une portion de poisson dans la boîte','箱からフィッシュポーションを取ろう'),
('Put the fish portion into the basket','Mettez la portion dans le panier','フィッシュポーションをバスケットに入れよう'),
('Slide the basket left to the frier','Glissez le panier à gauche vers la friteuse','バスケットを左のフライヤーへスライドしよう'),
('Lower the basket into the oil','Plongez le panier dans l’huile','バスケットを油に入れよう'),
('Tap the switch below the vat','Touchez le bouton sous la cuve','油槽の下のスイッチをタッチ'),
('Tap the flashing switch','Touchez le bouton qui clignote','点滅しているスイッチをタッチ'),
('Press the basket to lift it, and keep holding','Appuyez sur le panier pour le lever, sans lâcher','バスケットを押して持ち上げ、そのまま押し続けよう'),
('Slide the basket right to the freezer','Glissez le panier à droite vers le congélateur','バスケットを右の冷凍庫へスライドしよう'),
('Hang the basket on the left','Accrochez le panier à gauche','バスケットを左側に掛けよう'),
('Pick up a fish portion with the tongs','Prenez une portion de poisson avec la pince','トングでフィッシュポーションをつかもう'),
('Lay the fish portion on the tray','Posez la portion sur le plateau','フィッシュポーションをトレーに置こう'),
('Slide the empty basket left to the frier','Glissez le panier vide vers la friteuse','空のバスケットを左のフライヤーへスライドしよう'),
('Hang the basket above the vat','Accrochez le panier au-dessus de la cuve','バスケットを油槽の上に掛けよう'),
('Slide the tray into the empty FISH shelf','Glissez le plateau à la place FISH vide','空いているFISHの棚にトレーを入れよう'),
('Tap the FISH timer','Touchez la minuterie FISH','FISHのタイマーをタッチ')]
s=s.rstrip();assert s.endswith('}');s=s[:-1]+''.join(" '%s':('%s','%s'),\n"%t for t in T)+'}\n'
open(p,'w',encoding='utf8',newline='').write(s)
