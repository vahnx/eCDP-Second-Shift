# One time change: muffin and list wording for words.py. Already applied.
p='work/b4/words.py';s=open(p,encoding='utf8',newline='').read();assert "'muf_card'" not in s
nl='\r\n' if '\r\n' in s else '\n'
W=''' 'muf':(None,'Muffins anglais','イングリッシュマフィン'),
 'muf_card':(None,'Muffins\\nanglais','イングリッシュ\\nマフィン'),
 'uneven':(None,'Légèrement inégaux','ほどよい凹凸'),
 'crunch':(None,'Croustillants','カリッとした食感'),
 'baked':(None,'Bien grillés','正しい焼き加減'),
 '50':('50 - 55 s','50 à 55 s','50～55秒'),
 '85':('85 - 90 s','85 à 90 s','85～90秒'),
 'shelf':(None,'Durée de conservation\\nrespectée ?','保存期限を\\n守っていますか？'),
}
'''
S=''' 'English Muffins':('Muffins anglais','イングリッシュマフィン'),
 'Sausage Patty':('Galette de saucisse','ソーセージパティ'),
 'Canadian Bacon':('Bacon canadien','カナディアンベーコン'),
 '10:1 Patty':('Galette 10:1','10:1パティ'),
 '4:1 Patty':('Galette 4:1','4:1パティ'),
 'Teriyaki Patty':('Galette teriyaki','テリヤキパティ'),
 'Egg McMuffin':('Egg McMuffin','エッグマックマフィン'),
 'Cheeseburger':('Cheeseburger','チーズバーガー'),
 'Big Mac':('Big Mac','ビッグマック'),
 'Quarter Pounder':('Quart de livre','クォーターパウンダー'),
 'Double Quarter Pounder':('Double quart de livre','ダブルクォーターパウンダー'),
 'Teriyaki McBurger':('McBurger teriyaki','テリヤキマックバーガー'),
 'Filet-O-Fish':('Filet-O-Fish','フィレオフィッシュ'),
 'Fish Portions':('Portions de poisson','フィッシュポーション'),
 'Front Counter':('Comptoir','フロントカウンター'),
 'Drive-Thru':('Service au volant','ドライブスルー'),
 'This training is not ready yet':('Cette formation n’est pas encore prête','このトレーニングは準備中です'),
 'Muffin Toaster':('Grille-muffins','マフィントースター'),
 'Drag a muffin to the toaster':('Glissez un muffin vers le grille-muffins','マフィンをトースターへ運ぼう'),
 'Put the muffin on the plate':('Posez le muffin sur la plaque','マフィンをプレートに置こう'),
 'Pull the handle down':('Tirez la poignée vers le bas','取っ手を下に引こう'),
 'Pull the handle down again':('Tirez encore la poignée vers le bas','もう一度、取っ手を下に引こう'),
 'Push the plate up into the slot':('Poussez la plaque dans la fente du haut','プレートを上の段に押し込もう'),
 'Push the plate into the lower slot':('Poussez la plaque dans la fente du bas','プレートを下の段に押し込もう'),
 'Push the plate back up one slot':('Remontez la plaque d’une fente','プレートを1段上に戻そう'),
 'Lift the plate to the top':('Remontez la plaque tout en haut','プレートを一番上まで上げよう'),
 'Tap the knob on the left':('Touchez le bouton de gauche','左のノブをタッチ'),
 'Spray oil from the right muffin':('Vaporisez l’huile à partir du muffin de droite','右のマフィンから油をスプレーしよう'),
 'Swipe the muffins up into the tray':('Glissez les muffins vers le haut, dans le plateau','マフィンを上のトレーへスライドしよう'),
 'Swipe the other halves up too':('Glissez aussi les autres moitiés vers le haut','残りの半分も上へスライドしよう'),
 'Slide the tray into the empty MUFF shelf':('Glissez le plateau à la place MUFF vide','空いているMUFFの棚にトレーを入れよう'),
 'Tap the MUFF timer':('Touchez la minuterie MUFF','MUFFのタイマーをタッチ'),
}
'''
t=s.replace('\r\n','\n');parts=t.split('\n}\n');assert len(parts)==3 and parts[2]=='',[len(x) for x in parts]
t=parts[0]+'\n'+W+parts[1]+'\n'+S
open(p,'w',encoding='utf8',newline='').write(t.replace('\n',nl))
