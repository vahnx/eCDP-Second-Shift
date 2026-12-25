# One time change, already applied: the words of Build 14.
p='work/b4/words.py';s=open(p,encoding='utf8').read();assert 'fc_card' not in s
W=""" 'fc_card':(None,'Comptoir','フロント\\nカウンター'),
 'dt_card':(None,'Service au volant','ドライブスルー'),
 'speedy':(None,'Rapidité','すばやい'),
 'correct':(None,'Commande exacte','正確な商品'),
 'friendly':(None,'Accueil chaleureux','親しみのある会話'),
 'taking':(None,'Prise de commande','オーダーテイクの基本'),
 'listen':(None,'Écoutez le client\\njusqu’au bout sans\\nl’interrompre.','お客様の話は\\n最後まで聞き、\\n途中でさえぎらない。'),
 'smile':(None,'Souriez et gardez\\nle contact visuel.','いつも笑顔で\\n目を合わせる。'),
 'repeat':(None,'Répétez si la com-\\nmande est floue.','注文が不明なときは\\n復唱する。'),
 'target':(None,'Temps cible : 01:30','目標タイム　01:30'),
 # answer cards of Front Counter and Drive-Thru; Japanese keeps the original lettering
 'card0':('Greeting','Accueil',None),
 'card1':('Take order','Commande',None),
 'card2':('Payment','Paiement',None),
 'card3':('Assembly','Assemblage',None),
 'card4':('Drink','Boisson',None),
 'card5':('Sandwich','Sandwich',None),
 'card6':('Fries','Frites',None),
 'card7':('Hand over','Remise',None),
 'card8':('Suggest','Suggestion',None),
 'card9':('Cleaning','Nettoyage',None),
 'card10':('Wash hands','Se laver les\\nmains',None),
"""
i=s.index('\nS={');j=s.rindex('}',0,i);s=s[:j]+W+s[j:]
T=[
('You','Vous','あなた'),('Customer','Client','お客様'),
('Hello, welcome!\\nWill you be dining in?','Bonjour et bienvenue !\\nC’est pour manger sur place ?','いらっしゃいませ、こんにちは！\\n店内でお召し上がりですか？'),
('Hello, welcome!','Bonjour et bienvenue !','いらっしゃいませ、\\nこんにちは！'),
('Yes.','Oui.','はい。'),
('May I take your order?','Puis-je prendre votre\\ncommande ?','ご注文をお伺いします。'),
('I\\\'d like Big Mac, medium\\nfries, medium Coca-Cola.','Un Big Mac, une frite moyenne\\net un Coca-Cola moyen.','ビッグマック、ポテトのMと\\nコカ・コーラのMをください。'),
('Will that be all for today?','Ce sera tout pour\\naujourd’hui ?','ご注文は以上で\\nよろしいですか？'),
('Your total comes to XX\\nyen.','Cela fait XX yens\\nau total.','お会計はXX円に\\nなります。'),
('XX yen, that\\\'s perfect.','XX yens, le compte\\nest bon.','XX円ちょうど\\nお預かりいたします。'),
('Please wait a moment.','Un instant, s’il vous plaît.','少々お待ちください。'),
('Sorry for the wait. Your\\norder is ready.','Merci d’avoir patienté.\\nVotre commande est prête.','お待たせいたしました。\\nご注文の品でございます。'),
('Thank you very much.\\nEnjoy your food.','Merci beaucoup.\\nBon appétit !','ありがとうございます。\\nごゆっくりどうぞ。'),
('Please drive to the front.','Veuillez avancer jusqu’à\\nla fenêtre.','お車を前へ\\nお進めください。'),
('Thank you very much.\\nCome again soon.','Merci beaucoup.\\nÀ bientôt !','ありがとうございます。\\nまたお越しくださいませ。'),
('Get the order ready.','Préparez la commande.','ご注文の品を\\n揃えましょう。'),
('Order\\nassembly','Préparer la\\ncommande','注文の\\n取り揃え'),
('Condiments first','Condiments d’abord','コンディメントファースト'),
('Choose the next step','Choisissez l’étape suivante','次のステップを選択してください'),
('Target time: %02d:%02d','Temps cible : %02d:%02d','目標タイム　%02d:%02d')]
s=s.rstrip();assert s.endswith('}')
for t in T:assert " '%s':("%t[0] not in s,t[0]
s=s[:-1]+''.join(" '%s':('%s','%s'),\n"%t for t in T)+'}\n'
open(p,'w',encoding='utf8',newline='').write(s)
