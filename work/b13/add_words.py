# One time change, already applied: the words of Build 13.
p='work/b4/words.py';s=open(p,encoding='utf8').read();assert 'qp_card' not in s
W=""" 'qp_card':(None,'Quart de livre','クォーターパウンダー'),
 'dq_card':(None,'Double\\nquart de livre','ダブルクォーター\\nパウンダー'),
 'em_card':(None,'Egg McMuffin','エッグマックマフィン'),
"""
i=s.index('\nS={');j=s.rindex('}',0,i);s=s[:j]+W+s[j:]
T=[
('Take the onions with the tongs','Prenez les oignons avec la pince','トングでオニオンを取ろう'),
('Lay the onions on the bun','Posez les oignons sur le pain','オニオンをバンズにのせよう'),
('Lay the cheese slices on the buns','Posez les tranches de fromage sur les pains','チーズをバンズにのせよう'),
('Tap the 4:1 tray to open it','Touchez le bac 4:1 pour l’ouvrir','4:1のトレーをタッチして開けよう'),
('Move the cheese slice onto the patty','Déplacez la tranche de fromage sur la viande','チーズをパティの上に移そう'),
('Lay the other patty on top','Posez l’autre viande dessus','もう1枚のパティを上に重ねよう'),
('Tap the MUFF tray to open it','Touchez le bac MUFF pour l’ouvrir','MUFFのトレーをタッチして開けよう'),
('Tap the EGG tray to open it','Touchez le bac EGG pour l’ouvrir','EGGのトレーをタッチして開けよう'),
('Tap the CBAC tray to open it','Touchez le bac CBAC pour l’ouvrir','CBACのトレーをタッチして開けよう'),
('Lay a muffin on the wrapping sheet','Posez un muffin sur la feuille d’emballage','マフィンをラップの上に置こう'),
('Lay a cheese slice on the muffin','Posez une tranche de fromage sur le muffin','マフィンにチーズをのせよう'),
('Take an egg with the turner','Prenez un œuf avec la spatule','ターナーで卵を取ろう'),
('Lay the egg on the cheese','Posez l’œuf sur le fromage','卵をチーズの上にのせよう'),
('Take the Canadian bacon with the tongs','Prenez le bacon canadien avec la pince','トングでカナディアンベーコンを取ろう'),
('Lay the Canadian bacon on the egg','Posez le bacon canadien sur l’œuf','カナディアンベーコンを卵の上にのせよう'),
('Turn the top half over onto the sandwich','Retournez l’autre moitié sur le sandwich','上の半分を裏返して重ねよう')]
s=s.rstrip();assert s.endswith('}')
for t in T:assert " '%s':("%t[0] not in s,t[0]
s=s[:-1]+''.join(" '%s':('%s','%s'),\n"%t for t in T)+'}\n'
open(p,'w',encoding='utf8',newline='').write(s)
