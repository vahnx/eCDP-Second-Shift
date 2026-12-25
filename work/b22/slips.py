# Corrections to the English of the two quizzes. The game's text cuts lines in the middle of words and has misspellings.
# work/b22/assets.py and work/b18/build_check.py apply them too. To correct the finished files:  python work/b22/slips.py
import json,re,textwrap
from pathlib import Path
# Challenge: course, number, the whole question. Lines are broken between words here.
ASK={(0,2):"How often are grill settings checked to ensure proper patty cooking temperature?",
(0,3):"Which sandwich has lettuce in it?",
(0,6):"Where does the lettuce used in Japanese McDonald's come from?",
(0,8):"How are the small bones in the whitefish used in Filet-O-Fish removed?",
(0,14):"What is the manufacturing system for providing freshly made burgers called?",
(0,19):"How long did it take to build the first McDonald's in Japan?",
(0,20):"Where in Japan was the 5,000th McDonald's store built?",
(0,22):"Is it true that the world standard for McDonald's pickles is the Japanese one?",
(0,32):"Where was the first McDonald's Drive-Thru in Japan?",
(0,35):"In a cheeseburger, does the cheese or the patty go on top?",
(0,36):"Where was the first McDonald's store ever located?",
(0,37):"Where in Japan are the Filet-O-Fish fish caught?",
(0,39):"How many beef patties are in a Big Mac?",
(0,42):"Which of the following is most abundant in milk?",
(0,43):"Which of the following is most abundant in tomatoes?",
(0,46):"Which of these is true about a double cheeseburger?",
(0,48):"What are the special meals for children called?",
(0,49):"Where at McDonald's do you buy food from your car?",
(1,1):"Which of these is what requires appointing a food sanitation officer?",
(1,5):"What is the most important aspect of effective hand-washing?",
(1,6):"Which part are you most likely to forget when washing hands?",
(1,7):"Which of these is a pest which carries diseases?",
(1,12):"Which of these causes Staphylococcus aureus food poisoning?",
(1,23):"At what temperature do bacteria start to stop growing?",
(1,25):"How many bacteria does it take to spoil food?",
(1,27):"What is the correct way to use the broom & dustpan?",
(1,28):"How many microbes per gramme is safe for meat-based McDonald's sandwiches?",
(1,30):"What is most important for the effectiveness of cleaning?",
(1,36):"When washing your hands, we fill the cup to 80% full. What size cup are we using?",
(1,40):"What is the scientific basis for predicting hazard analysis (HA)?",
(1,41):"Which of these is the Critical Control Point (CCP) for making hamburgers?",
(1,43):"What is the law regarding proper labelling of agricultural and fishing products?",
(1,44):"What is the term for how long food stays in the best quality when stored properly?",
(1,45):"What do you call symptoms such as hives caused by protein content?"}
WORDS={"hygenic":"hygienic","Hygenic":"Hygienic","Orignal":"Original","Calander":"Calendar","in 1976":"In 1976","2 Patty 0 Cheese":"2 Patties, 0 Cheese",
"0 Patty, 2 Cheese":"0 Patties, 2 Cheese","10 Oz Cup":"10 oz Cup","6 months":"6 Months","At least 1,000":"At Least 1,000","Keep it 70% Full":"Keep It 70% Full",
"More in Summer":"More In Summer","Norovirus in Winter":"Norovirus In Winter","Clean 1-a-month":"Clean Once A Month"}
# Self Check
CHECK={"seating [      ]":"seating [     ]","temperautre":"temperature","frier ":"fryer ","Into 4's":"Into 4s","Into 3's":"Into 3s","Into 6's":"Into 6s","Into 8's":"Into 8s","The\n1/10 patty":"The\n10:1 patty","the\n1/10 patty":"the\n10:1 patty"}
WIDE={0xff10+n:str(n) for n in range(10)}|{0x3000:"  "}
def swap(s,d):
 for a,b in d.items():s=s.replace(a,b)
 return s
def quiz(D):
 return [[[swap("\n".join(textwrap.wrap(ASK[c,k],29,break_on_hyphens=False)) if (c,k) in ASK else q[0],WORDS),q[1]]+[swap(a,WORDS) for a in q[2:]] for k,q in enumerate(x)] for c,x in enumerate(D)]
def check(s):
 return re.sub(r" +(?=\n)","",swap(s.translate(WIDE),CHECK))
if __name__=="__main__":
 p=Path("outputs/source/en")
 f=p/"quiz.dat";f.write_bytes(json.dumps(quiz(json.loads(f.read_text(encoding="utf8"))),ensure_ascii=False,indent=0).encode("utf8"))
 f=p/"check.dat";f.write_bytes(json.dumps([[[check(s) for s in q] for q in x] for x in json.loads(f.read_text(encoding="utf8"))],ensure_ascii=False,indent=1).encode("utf8"))
