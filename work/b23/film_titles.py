# Adds the titles of the SOC films to soc.dat of 17 languages. T has the English with French and Japanese; W has the
# other 15, one line each, in the order of T. Safe to rerun, after work/b20/build_soc.py:  python work/b23/film_titles.py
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
W='''zh|从放下薯条...|...到摇晃炸篮|从提起炸篮...|...到倒出薯条|薯条（中份）|装袋|从放下炸篮|到再次提起|薯饼装袋|从打鸡蛋|到加热水|从打开煎蛋机盖|到取出鸡蛋|从分开松饼|到烘烤松饼|从烘烤机取出|到摆上UHC托盘|从准备肉饼|到摆上煎炉|从打开压板|到取出肉饼|加拿大烟肉的制作|吉士蛋麦满分的组装|烘烤面包|普通面包|巨无霸面包|蒸普通面包|吉士汉堡的组装|巨无霸的组装|麦香鱼的组装|从放下鱼排|到入炸炉烹炸|从取出鱼排|到放上UHC托盘
zh-TW|從放下薯條...|...到搖晃炸籃|從提起炸籃...|...到倒出薯條|薯條（中份）|裝袋|從放下炸籃|到再次提起|薯餅裝袋|從打雞蛋|到加熱水|從打開煎蛋機蓋|到取出雞蛋|從分開瑪芬|到烘烤瑪芬|從烘烤機取出|到擺上UHC托盤|從準備肉排|到擺上煎爐|從打開壓板|到取出肉排|加拿大培根的製作|滿福堡加蛋的組裝|烘烤麵包|一般麵包|大麥克麵包|蒸一般麵包|吉事漢堡的組裝|大麥克的組裝|麥香魚的組裝|從放下魚排|到入炸爐烹炸|從取出魚排|到放上UHC托盤
hi|फ्राइज़ नीचे डालने से...|...टोकरी हिलाने तक|टोकरी निकालने से...|...फ्राइज़ पलटने तक|फ्रेंच फ्राइज़ (M साइज़)|पैकिंग|टोकरी नीचे रखने से|उसे फिर निकालने तक|हैश ब्राउन की पैकिंग|अंडे तोड़ने से|गरम पानी डालने तक|एग कुकर का ढक्कन खोलने से|अंडे निकालने तक|मफ़िन अलग करने से|मफ़िन टोस्ट करने तक|टोस्टर से निकालने से|UHC ट्रे पर सजाने तक|पैटी तैयार करने से|ग्रिल पर रखने तक|ऊपरी प्लेट खोलने से|पैटी निकालने तक|कैनेडियन बेकन का काम|एग मैकमफ़िन की असेंबली|बन टोस्ट करना|सामान्य बन|बिग मैक बन|सामान्य बन को भाप देना|चीज़बर्गर की असेंबली|बिग मैक की असेंबली|फ़िले-ओ-फ़िश की असेंबली|फ़िश पोर्शन डालने से|फ़्रायर में पकने तक|फ़िश पोर्शन निकालने से|UHC ट्रे पर रखने तक
es|De bajar las papas...|...a sacudir la canasta|De sacar la canasta...|...a pasar las papas|Papas fritas (tamaño M)|Embolsado|De bajar la canasta|a volver a sacarla|Embolsado de hash browns|De romper los huevos|a añadir agua caliente|De abrir la tapa del cocedor|a sacar los huevos|De separar los muffins|a tostarlos|De sacarlos del tostador|a ponerlos en la bandeja UHC|De preparar la carne|a ponerla en la parrilla|De abrir la placa|a retirar la carne|Preparación del tocino canadiense|Montaje del Egg McMuffin|Tostado de panes|Panes normales|Panes de Big Mac|Panes normales al vapor|Montaje de hamburguesas con queso|Montaje del Big Mac|Montaje del Filet-O-Fish|De bajar el pescado|a cocinarlo en la freidora|De sacar el pescado|a ponerlo en la bandeja UHC
ar|من إنزال البطاطس...|...إلى هز السلة|من رفع السلة...|...إلى نقل البطاطس|بطاطس مقلية (حجم ‏M)|التعبئة|من إنزال السلة|إلى رفعها ثانية|تعبئة الهاش براون|من كسر البيض|إلى إضافة الماء الساخن|من فتح غطاء جهاز البيض|إلى إخراج البيض|من فصل المافن|إلى تحميصه|من الإخراج من المحمصة|إلى الترتيب على صينية ‏UHC|من تحضير الأقراص|إلى ترتيبها على الشواية|من فتح اللوح العلوي|إلى إزالة الأقراص|تحضير البيكون الكندي|تجميع إيج ماك مافن|تحميص الخبز|الخبز العادي|خبز بيج ماك|تبخير الخبز العادي|تجميع التشيز برجر|تجميع بيج ماك|تجميع فيليه أو فيش|من إنزال قطع السمك|إلى طهيها في المقلاة|من إخراج قطع السمك|إلى وضعها على صينية ‏UHC
bn|ফ্রাই নামানো থেকে...|...ঝুড়ি ঝাঁকানো পর্যন্ত|ঝুড়ি তোলা থেকে...|...ফ্রাই ঢালা পর্যন্ত|ফ্রেঞ্চ ফ্রাই (M সাইজ)|প্যাকিং|ঝুড়ি নামানো থেকে|আবার তোলা পর্যন্ত|হ্যাশ ব্রাউন প্যাকিং|ডিম ভাঙা থেকে|গরম পানি দেওয়া পর্যন্ত|এগ কুকারের ঢাকনা খোলা থেকে|ডিম বের করা পর্যন্ত|মাফিন আলাদা করা থেকে|মাফিন টোস্ট করা পর্যন্ত|টোস্টার থেকে বের করা থেকে|UHC ট্রেতে সাজানো পর্যন্ত|প্যাটি প্রস্তুত করা থেকে|গ্রিলে সাজানো পর্যন্ত|উপরের প্লেট খোলা থেকে|প্যাটি তোলা পর্যন্ত|কানাডিয়ান বেকনের কাজ|এগ ম্যাকমাফিন অ্যাসেম্বলি|বান টোস্ট করা|সাধারণ বান|বিগ ম্যাক বান|সাধারণ বান ভাপানো|চিজবার্গার অ্যাসেম্বলি|বিগ ম্যাক অ্যাসেম্বলি|ফিলে-ও-ফিশ অ্যাসেম্বলি|মাছের টুকরা নামানো থেকে|ফ্রায়ারে রান্না পর্যন্ত|মাছের টুকরা তোলা থেকে|UHC ট্রেতে রাখা পর্যন্ত
pt|De baixar as batatas...|...a sacudir o cesto|De retirar o cesto...|...a transferir as batatas|Batatas fritas (tamanho M)|Embalagem|De baixar o cesto|a retirá-lo de novo|Embalagem de hash browns|De quebrar os ovos|a pôr água quente|De abrir a tampa do cozedor|a retirar os ovos|De separar os muffins|a tostá-los|De tirar do tostador|a arrumar na bandeja UHC|De preparar as carnes|a colocá-las na chapa|De abrir a placa|a retirar as carnes|Preparo do bacon canadense|Montagem do Egg McMuffin|Tostar os pães|Pães comuns|Pães de Big Mac|Pães comuns no vapor|Montagem de cheeseburgers|Montagem do Big Mac|Montagem do Filet-O-Fish|De baixar as porções de peixe|a cozinhar na fritadeira|De retirar as porções de peixe|a pôr na bandeja UHC
ru|От закладки картофеля...|...до встряхивания корзины|От подъёма корзины...|...до пересыпания картофеля|Картофель фри (размер M)|Фасовка|От опускания корзины|до её подъёма|Фасовка хашбраунов|Разбить яйца|и добавить горячую воду|Открыть крышку яйцеварки|и достать яйца|Разделить маффины|и поджарить их|От выемки из тостера|до укладки на лоток UHC|Подготовить котлеты|и выложить на гриль|Открыть верхнюю плиту|и снять котлеты|Работа с канадским беконом|Сборка Эгг МакМаффина|Поджаривание булочек|Обычные булочки|Булочки для Биг Мака|Обычные булочки на пару|Сборка чизбургеров|Сборка Биг Мака|Сборка Филе-О-Фиш|От закладки рыбы|до жарки во фритюре|От выемки рыбы|до укладки на лоток UHC
ur|فرائز ڈالنے سے...|...ٹوکری ہلانے تک|ٹوکری نکالنے سے...|...فرائز پلٹنے تک|فرنچ فرائز ‏(M سائز)|پیکنگ|ٹوکری نیچے رکھنے سے|اسے دوبارہ نکالنے تک|ہیش براؤن کی پیکنگ|انڈے توڑنے سے|گرم پانی ڈالنے تک|انڈا کُکر کا ڈھکن کھولنے سے|انڈے نکالنے تک|مفن الگ کرنے سے|مفن ٹوسٹ کرنے تک|ٹوسٹر سے نکالنے سے|‏UHC ٹرے پر سجانے تک|پیٹی تیار کرنے سے|گرل پر رکھنے تک|اوپری پلیٹ کھولنے سے|پیٹی نکالنے تک|کینیڈین بیکن کا کام|ایگ میک مفن کی اسمبلی|بن ٹوسٹ کرنا|عام بن|بگ میک بن|عام بن کو بھاپ دینا|چیز برگر کی اسمبلی|بگ میک کی اسمبلی|فلے او فش کی اسمبلی|مچھلی کے ٹکڑے ڈالنے سے|فرائر میں پکنے تک|مچھلی کے ٹکڑے نکالنے سے|‏UHC ٹرے پر رکھنے تک
id|Dari menurunkan kentang...|...sampai menggoyang keranjang|Dari mengangkat keranjang...|...sampai menuang kentang|Kentang Goreng (ukuran M)|Pengemasan|Dari menurunkan keranjang|sampai mengangkatnya lagi|Pengemasan Hash Brown|Dari memecahkan telur|sampai menambah air panas|Dari membuka tutup pemasak telur|sampai mengeluarkan telur|Dari membelah muffin|sampai memanggangnya|Dari keluar pemanggang|sampai ditata di baki UHC|Dari menyiapkan patty|sampai menatanya di panggangan|Dari membuka pelat atas|sampai mengangkat patty|Pengolahan Bacon Kanada|Perakitan Egg McMuffin|Memanggang roti|Roti biasa|Roti Big Mac|Mengukus roti biasa|Perakitan Cheeseburger|Perakitan Big Mac|Perakitan Filet-O-Fish|Dari menurunkan potongan ikan|sampai digoreng|Dari mengangkat potongan ikan|sampai ditaruh di baki UHC
de|Vom Absenken der Pommes...|...bis zum Schütteln des Korbs|Vom Herausnehmen des Korbs...|...bis zum Umfüllen der Pommes|Pommes frites (Größe M)|Abfüllen|Vom Absenken des Korbs|bis zum Herausnehmen|Hash Browns verpacken|Vom Aufschlagen der Eier|bis zum Zugeben von heißem Wasser|Vom Öffnen des Eierkochers|bis zum Herausnehmen der Eier|Vom Teilen der Muffins|bis zum Toasten|Vom Herausnehmen aus dem Toaster|bis zum Auslegen auf dem UHC-Tablett|Vom Vorbereiten der Patties|bis zum Auflegen auf den Grill|Vom Öffnen der Deckplatte|bis zum Abnehmen der Patties|Zubereitung von kanadischem Speck|Zubereitung des Egg McMuffin|Buns toasten|Normale Buns|Big-Mac-Buns|Normale Buns dämpfen|Zubereitung von Cheeseburgern|Zubereitung des Big Mac|Zubereitung des Filet-O-Fish|Vom Absenken der Fischportionen|bis zum Garen in der Fritteuse|Vom Herausnehmen der Fischportionen|bis zum Ablegen auf dem UHC-Tablett
ko|감자튀김 투입부터...|...바구니 흔들기까지|바구니 꺼내기부터...|...감자튀김 옮기기까지|감자튀김 (M 사이즈)|포장|바구니 내리기부터|다시 꺼내기까지|해시브라운 포장|달걀 깨기부터|뜨거운 물 붓기까지|달걀 조리기 뚜껑 열기부터|달걀 꺼내기까지|머핀 나누기부터|머핀 굽기까지|토스터에서 꺼내기부터|UHC 트레이에 놓기까지|패티 준비부터|그릴에 올리기까지|위판 열기부터|패티 꺼내기까지|캐나디안 베이컨 작업|에그 맥머핀 조립|번 토스트|일반 번|빅맥 번|일반 번 스팀|치즈버거 조립|빅맥 조립|필레 오 피쉬 조립|생선 패티 투입부터|튀김기 조리까지|생선 패티 꺼내기부터|UHC 트레이에 놓기까지
it|Dal calare le patatine...|...allo scuotere il cestello|Dal togliere il cestello...|...al versare le patatine|Patatine fritte (misura M)|Confezionamento|Dal calare il cestello|al toglierlo di nuovo|Confezionare gli hash brown|Dal rompere le uova|all'aggiungere acqua calda|Dall'aprire il coperchio del cuociuova|al togliere le uova|Dal dividere i muffin|al tostarli|Dall'uscita dal tostapane|alla disposizione sul vassoio UHC|Dal preparare la carne|al disporla sulla piastra|Dall'aprire la piastra superiore|al togliere la carne|Preparazione del bacon canadese|Assemblaggio dell'Egg McMuffin|Tostatura dei pani|Pani normali|Pani Big Mac|Pani normali al vapore|Assemblaggio dei cheeseburger|Assemblaggio del Big Mac|Assemblaggio del Filet-O-Fish|Dal calare le porzioni di pesce|alla cottura nella friggitrice|Dal togliere le porzioni di pesce|al metterle sul vassoio UHC
tr|Patatesleri indirmekten...|...sepeti sallamaya|Sepeti çıkarmaktan...|...patatesleri aktarmaya|Patates kızartması (M boy)|Paketleme|Sepeti indirmekten|yeniden çıkarmaya|Hash brown paketleme|Yumurta kırmaktan|sıcak su eklemeye|Yumurta pişiricinin kapağını açmaktan|yumurtaları çıkarmaya|Muffinleri ayırmaktan|kızartmaya|Kızartıcıdan çıkarmaktan|UHC tepsisine dizmeye|Köfteleri hazırlamaktan|ızgaraya dizmeye|Üst plakayı açmaktan|köfteleri almaya|Kanada pastırması işlemleri|Egg McMuffin montajı|Ekmek kızartma|Normal ekmekler|Big Mac ekmekleri|Normal ekmekleri buharlama|Cheeseburger montajı|Big Mac montajı|Filet-O-Fish montajı|Balık porsiyonlarını indirmekten|fritözde pişirmeye|Balık porsiyonlarını çıkarmaktan|UHC tepsisine koymaya
pl|Od włożenia frytek...|...do potrząśnięcia koszem|Od wyjęcia kosza...|...do przesypania frytek|Frytki (rozmiar M)|Pakowanie|Od opuszczenia kosza|do jego wyjęcia|Pakowanie hash browns|Od wbicia jajek|do dolania gorącej wody|Od otwarcia pokrywy urządzenia|do wyjęcia jajek|Od rozdzielenia muffinów|do ich opieczenia|Od wyjęcia z opiekacza|do ułożenia na tacy UHC|Od przygotowania kotletów|do ułożenia na grillu|Od otwarcia górnej płyty|do zdjęcia kotletów|Przygotowanie bekonu kanadyjskiego|Składanie Egg McMuffin|Opiekanie bułek|Zwykłe bułki|Bułki Big Mac|Parowanie zwykłych bułek|Składanie cheeseburgerów|Składanie Big Maca|Składanie Filet-O-Fish|Od włożenia porcji ryby|do smażenia we frytownicy|Od wyjęcia porcji ryby|do położenia na tacy UHC'''
R=[x.split('|') for x in T.splitlines()];E=[r[0] for r in R]
V={'fr':[r[1] for r in R],'ja':[r[2] for r in R]}
for x in W.splitlines():
 l,*w=x.split('|');assert len(w)==len(E),(l,len(w));V[l]=w
B=json.loads((O/'en/soc.dat').read_text(encoding='utf8'))
F={p['f'] for c in B for i in c['items'] for p in i['pages'] if 'f' in p}
for l,w in V.items():
 t=dict(zip(E,w));d=json.loads((O/l/'soc.dat').read_text(encoding='utf8'))
 for f in F:d[f]='\n'.join(t.get(x,x) for x in f.split('\n'))
 (O/l/'soc.dat').write_text(json.dumps(d,ensure_ascii=False,indent=0),encoding='utf8',newline='\n')
print(len(F),len(V),{x for f in F for x in f.split('\n') if x not in E})
