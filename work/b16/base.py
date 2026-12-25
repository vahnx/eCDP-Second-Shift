# What has to be translated, once per phrase. items() gives the numbered list that every work/b16/lang/<code>.txt follows.
import sys,json
sys.path.insert(0,'work/b4')
from words import W,S
SHELF=('MUFF','SAUS','10:1','4:1','TERI','CBAC','FISH');TIMER=SHELF+('EGG',);TRAY=('10:1','TERI','FISH','4:1','MUFF','EGG','CBAC')
TEMPLATES=[('Slide the tray into the empty %s shelf',SHELF),('Tap the %s timer',TIMER),('Tap the %s tray to open it',TRAY)]
SAME=('HLZ','WC')
# live text that takes its wording from another entry
ALIAS={'Slide basket to the right.':'Slide the basket to the right','Slide the basket right':'Slide the basket to the right','Please slide basket to right.':'Slide the basket to the right',
 'Press Fast Forward.':'Tap Fast Forward','MY HISTORY':'@history','SOUND TEST':'Sound Test','MODERN   /   PICKUP':'Modern pickup','①Cleaning Store':'Cleaning the Store','Order\nassembly':'@card3'}
# words on pictures that take their wording from live text
WALIAS={'fries':'French Fries','hash':'Hashbrowns','hash_card':'Hashbrowns','lot':'Lot & Lobby','lot_card':'Lot & Lobby','eggs':'Eggs','back':'Back','muf':'English Muffins','muf_card':'English Muffins',
 'sau':'Sausage Patty','sau_card':'Sausage Patty','ten_card':'10:1 Patty','four_card':'4:1 Patty','teri_card':'Teriyaki Patty','led_four':'4:1 Patty','led_teri':'Teriyaki Patty','led_sau':'Sausage Patty','led_hash':'Hashbrowns',
 'bacon_card':'Canadian Bacon','fish_card':'Fish Portions','cb_card':'Cheeseburger','bm_card':'Big Mac','tb_card':'Teriyaki McBurger','ff_card':'Filet-O-Fish','led_fish':'Filet-O-Fish','qp_card':'Quarter Pounder','dq_card':'Double Quarter Pounder',
 'em_card':'Egg McMuffin','fc_card':'Front Counter','dt_card':'Drive-Thru','choose':'Choose a training area','check':'Self Check','soc':'SOC Guide','card6':'French Fries','courtesy':'Courtesy to Customers',
 't_exercise':'@exercise','t_study':'@study','bacon_hot':'@hot_patty','bacon_ok':'@cooked_patty','fish_ok':'@cooked_patty','fresh_hot':'@hot'}
EN={'program':'eCrew Development Program','history':'My History','exercise':'eCDP Exercise','mgr':'MGR Mode (MGR stays)','challenge':"McDonald's Challenge",'study':'Self Study','practice':'Practice what is in the eCDP.',
 'stylus':"Practice McDonald's tasks with the stylus.",'t_score':'Your Score','before':"Before you start, let's review the procedure.",'begin':'Tap START! Press and hold for hints.','tick':'Touch the checkbox to continue.','tick_label':'CHECK',
 'expect':'Customer expectations','hot':'Fresh and piping hot','salted':'Salted just right','bag':'In full bags','crispy':'Crispy','golden':'Golden brown','temp':'Oil temperature','time':'Cooking time','vat':'(full vat)','size':'Size and weight',
 'small':'S:75g','large':'L:181g','wash':'Wash your hands!','start':'START!','finish':'FINISH!','good':'Good job!','again':'Try again...','points':'pts','cooked':'Cooked properly','shape':'Keep their shape','moist':'Warm and moist',
 'standard':'Standard','extended':'Extended','room':'Are the eggs at room temperature?','prices':'Prices are set with care for our customers.','needs':'Find out what the customer needs.','begin_lot':'Tap START! to begin.',
 'uneven':'Slightly uneven','crunch':'Crunchy','baked':'Toasted properly','shelf':'Is the shelf life respected?','hot_patty':'Nice and hot','juicy':'Juicy','cooked_patty':'Cooked properly (patty)','platen_temp':'Platen (top plate) temperature',
 'grill_temp':'Grill temperature','est':'(approx.)','ask':'Ask your manager','cooker_temp':'Egg cooker temperature','soft_in':'Crispy outside, soft inside','warm':'Warm','fresh':'Fresh','looks':'Looks good','safe':'Safe','prep':'Preparation time',
 'hold':'Are holding times respected?','speedy':'Speedy','correct':'Correct order','friendly':'Friendly','taking':'Taking orders','listen':'Listen to the customer to the end without interrupting.','smile':'Smile and keep eye contact.','repeat':'If the order is unclear, repeat it.',
 'card0':'Greeting','card1':'Take order','card2':'Payment','card3':'Assembly','card4':'Drink','card5':'Sandwich','card7':'Hand over','card8':'Suggest','card9':'Cleaning','card10':'Wash hands'}
FIXED=('255','245','200','230','50','85','82','38','80','335','3550','target','locations','led_ten') # built from units
QUIZ=json.load(open('work/b16/quiz_en.dat',encoding='utf8'))
QA=['Refrigerator','Warehouse','Meat Freezer',"Into %s's",'More than %s s',"You don't have to wait",'Big Tongs','Bagging Scoop','Your hands','Potato Bag','Triple Arch',"McDonald's M",'Single Arch','Circle','Cold when eaten','Face Shield','Stopwatch','Visor','Sweater','Nutrients','Carbon build-up','Heat','Salt']
def items():
 o=[];made={t%x for t,xs in TEMPLATES for x in xs}
 for k in S:
  if k in made or k in SAME or k in ALIAS or k=='SELF CHECK   /   FRENCH FRIES':continue
  o.append(k)
 o+=[t for t,_ in TEMPLATES]
 o+=['@'+k for k in EN]
 o+=['?%d'%i for i in range(len(QUIZ))]+['='+a for a in QA]
 return o
if __name__=='__main__':
 miss=[k for k in W if k not in WALIAS and k not in EN and k not in FIXED];assert not miss,miss
 I=items()
 for n,k in enumerate(I,1):
  s=EN[k[1:]] if k[0]=='@' else QUIZ[int(k[1:])][0] if k[0]=='?' else k[1:] if k[0]=='=' else k
  if n<=int(sys.argv[1]) or n>=int(sys.argv[2]):print(n,s.replace('\n',' ') if '\n\n' not in s else s.replace('\n\n',' || ').replace('\n',' '))
