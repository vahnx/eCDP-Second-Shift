# One time change: sausage wording for words.py. Already applied.
p='work/b4/words.py';s=open(p,encoding='utf8',newline='').read();assert "'sau_card'" not in s
nl='\r\n' if '\r\n' in s else '\n'
W=''' 'sau':(None,'Galette de saucisse','ソーセージパティ'),
 'sau_card':(None,'Galette de\\nsaucisse','ソーセージ\\nパティ'),
 'hot_patty':(None,'Bien chaude','熱々'),
 'juicy':(None,'Juteuse','ジューシー'),
 'cooked_patty':(None,'Bien cuite','正しい焼き加減'),
 'platen_temp':(None,'Température de la plaque','プラテンの温度'),
 'grill_temp':(None,'Température du gril','グリルの温度'),
 'led_sau':(None,'Saucisse','ソーセージ'),
 '82':('82 s','82 s','82秒'),
 'est':(None,'(environ)','（目安）'),
}
'''
S=''' 'Clamshell Grill':('Gril à double plaque','クラムシェルグリル'),
 'Grillside Freezer':('Congélateur du gril','グリル横の冷凍庫'),
 'Tap the green button to raise the grill plate':('Touchez le bouton vert pour lever la plaque','緑のボタンをタッチしてプラテンを上げよう'),
 'Tap the freezer to take the patties':('Touchez le congélateur pour prendre les galettes','冷凍庫をタッチしてパティを取り出そう'),
 'Slide the patties left to the grill':('Glissez les galettes à gauche vers le gril','パティを左のグリルへスライドしよう'),
 'Drag the patties onto the grill':('Glissez les galettes sur le gril','パティをグリルに並べよう'),
 'Tap the green button to lower the grill plate':('Touchez le bouton vert pour baisser la plaque','緑のボタンをタッチしてプラテンを下げよう'),
 'Drag a tray from the stack':('Prenez un plateau sur la pile','重ねてあるトレーを1枚取ろう'),
 'Put the tray at the front left of the grill':('Posez le plateau devant le gril, à gauche','グリルの左手前にトレーを置こう'),
 'Move the turner below the patties, then push up':('Placez la pelle sous les galettes, puis poussez','ターナーをパティの手前に置き、上へ押そう'),
 'Push the turner up under the next patty':('Poussez la pelle sous la galette suivante','ターナーを次のパティの下へ押し上げよう'),
 'Push up once more to lift the stack':('Poussez encore pour soulever la pile','もう一度押し上げて、重ねたパティをすくおう'),
 'Carry the stack down into the tray':('Portez la pile dans le plateau','重ねたパティをトレーに入れよう'),
 'Wipe the turner up and down on the towel':('Frottez la pelle de haut en bas sur le torchon','ターナーをタオルの上で上下にふこう'),
 'Slide the tray into the empty SAUS shelf':('Glissez le plateau à la place SAUS vide','空いているSAUSの棚にトレーを入れよう'),
 'Tap the SAUS timer':('Touchez la minuterie SAUS','SAUSのタイマーをタッチ'),
}
'''
t=s.replace('\r\n','\n');parts=t.split('\n}\n');assert len(parts)==3 and parts[2]=='',[len(x) for x in parts]
t=parts[0]+'\n'+W+parts[1]+'\n'+S
open(p,'w',encoding='utf8',newline='').write(t.replace('\n',nl))
