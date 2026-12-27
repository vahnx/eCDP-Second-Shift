// Li'L Donuts. Port of outputs/source/donuts.gd: same names, same order, same rules.
// Flavours are numbers in KINDS. The drizzle is painted into a small picture while the player draws it (the PC draws every dot again each time).
#include "shift.h"
namespace {
const char*const KINDS[6]={"boston","maple","jelly","sprinkle","glazed","fritter"}; // as they lie in the case
const char*const NAMES[6]={"Boston Cream","Maple Caramel","Strawberry Jelly","Sprinkle","Double Glazed","Apple Fritter"};
enum { BOSTON,MAPLE,JELLY,SPRINKLE,GLAZED,FRITTER };
const char*const WORK[4]={"base","fill","ice","top"}; // the steps in which something is done to a donut
const Step PARTS[4][4]={{"round","custard","choc","choc"},{"round","caramel","maple","white"},{"round","jam","sugar",""},{"ring","","pink","sprinkles"}}; // the ones the player finishes
Color paint_of(const Step&s){ static const struct{const char*id;Color c;} P[]={{"custard","ffe07c"},{"caramel","d08838"},{"jam","d81e3c"},{"choc","5a3018"},{"maple","d49848"},{"pink","f48cb8"},{"sugar","fafafa"},{"white","fffaf0"}}; for(auto&p:P) if(s==p.id) return p.c; return WHITE; }
Color squeeze(const Step&s){return s=="choc"?Color("c88858"):Color("fffaf0");} // the drizzles, light enough to show on their icing
constexpr V2 SPOTS[3]={{62,143},{128,143},{194,143}}; // middles of the donuts on the tray
const char*const TANKS[3]={"custard","caramel","jam"}; const char*const TANK_NAMES[3]={"Custard","Caramel","Strawberry"};
const char*const BOWLS[4]={"choc","maple","pink","sugar"}; const char*const BOWL_NAMES[4]={"Chocolate","Maple","Pink icing","Sugar"};
V2 bottle(const Step&s){return s=="choc"?V2(161,74):V2(215,74);} // by the middle of their lower edge
constexpr V2 DISH(64,48); // sprinkles
constexpr float SPEED=0.6f; // of the filling, in a second
constexpr float PLUMP=0.78f; // from here on it is full enough
constexpr float BURST=1.2f,DIP=0.45f; // DIP: seconds in the icing
constexpr float RUB=120,DRIZZLE=90,SPREAD=14; // pixels of rolling in sugar; of drizzle; and how far down the donut it has to reach
constexpr V2 SMALL(110,188),BIG(160,188),PILES[2]={{28,190},{228,190}}; // the bags, by the middle of their lower edge
constexpr V2 INF(1e9f,1e9f); // between two strokes
const std::vector<std::vector<const char*>> CARDS={{"Customer's Expectations","The right flavours","Fresh and neat on top","The right number"},{"How to Make It","Fill, ice, then decorate","Put them in the display","Bag what was ordered"}};
const char*const FILLING[4]={"Fill Boston Cream with custard. Let go in the green","Fill Maple Caramel with caramel. Let go in the green","Fill it with strawberry jelly. Let go in the green",""};
const char*const ICING[4]={"Dip Boston Cream in the chocolate","Dip Maple Caramel in the maple icing","Roll Strawberry Jelly in the sugar","Dip Sprinkle in the pink icing"};
const char*const TOPPING[4]={"Zigzag the chocolate over Boston Cream","Zigzag the vanilla over Maple Caramel","","Press Sprinkle into the sprinkles"};
const char*tell(const Step&s){ static const char*const T[][2]={{"round","This one gets a filling: take a round donut"},{"ring","Sprinkle has a hole: take a ring"},{"case","Put every donut on its own shelf"},{"one","One donut: take a small bag"},{"more","More than one: take a big bag"},{"pack","Put each donut from the order in a small bag"},{"close","Swipe down to close the bag"},{"out","Slide the order to the counter"},{"serve","Put it on the tray"}}; for(auto&t:T) if(s==t[0]) return t[1]; return ""; }
const char*const OOPS[7]={"Check the list","Too much! Take a new donut","A little more filling","That is not its shelf","Small bag for one, big bag for more","Check the order","Something is missing"};
const char*const ASKS[3]={"Two Li'L Donuts, please!","Six Li'L Donuts, please!","Three donuts, but one in its own bag, please!"};
typedef std::vector<int> List;
int count(const List&l,int k){return (int)std::count(l.begin(),l.end(),k);}
struct Order { List made; std::vector<List> packs; int ask; };
struct Dough { int kind=0; bool did[4]={}; float level=0,rub=0,len=0,low=1e9f,high=-1e9f; std::vector<V2> line; bool shown=false; };
// The marks of the list, pixel for pixel as the PC's circles and lines come out here. Drawn as lines they cost too much, because the upper screen is worked out for every picture.
const char*const DISC[11]={"...####...",".##oooo##.","##oooooo##","#oooooooo#","#oooooooo#","#oooooooo#","#oooooooo#","#oooooooo#","##oooooo##",".##oooo##.","...####..."};
const char*const LINE[11]={"","","  -","  -----","     ---","   ----","  --","   -----","","",""}; // the drizzle on it
const char*const BITS[11]={"","","     PP","  OO PP","  OO   R","       R","  GG   R","  GG BB","     BB","",""}; // or the sprinkles
const char*const TICK[9]={".......PP",".......PP","......PPP","......PP.","..P..PP..","WPP..PP..","WWPPPP...",".WPPPP...","..WPP...."};
struct Marks { Image plain[7],drizzle[2],bits,tick; bool ready=false; };
const char*const FILLS[7]={"custard","caramel","jam","choc","maple","pink","sugar"};
constexpr int DW=36,DH=32; // the picture of a drizzle, with the middle of the donut in its middle

struct Donuts : Shift {
	std::vector<Order> orders; Dough tray[3]; Image drops[3]; // the three donuts being finished
	int hand=-1; Step holding=""; // which of them is held, or what else
	float dwell=0; int spot=-1; // how long it has been at the same place, and which place
	int fly=-1; V2 fly_from; float fly_left=0; // a donut going back
	List shown,sold; // flavours put in the case, and what was taken from them
	bool bag=false; int part_=0; List packed; std::vector<bool> ready_; // an empty bag stands ready; which bag of the order; what is in it; closed bags: true for a big one
	float pop=0; V2 place,from; // pop: seconds left of a small bag dropping into the big one

	Marks marks; Image still; u32_ kept=0; // the lower screen without what moves, and what it was painted for


	const Order&now(){return orders[n];}
	static void stamp(Image&im,const char*const*rows,int h,const std::function<Color(char)>&c){ for(int y=0;y<h;y++) for(int x=0;rows[y][x];x++) if(rows[y][x]!='.'&&rows[y][x]!=' ') im.set_pixel(x,y,c(rows[y][x])); }
	static void disc(Image&im,Color c){ im.create(10,11); stamp(im,DISC,11,[c](char k){return k=='#'?INK:c;}); }
	void prepare()override{
		if(marks.ready) return;
		marks.ready=true; for(int i=0;i<7;i++) disc(marks.plain[i],paint_of(FILLS[i]));
		for(int i=0;i<2;i++){ disc(marks.drizzle[i],paint_of(i?"maple":"choc")); stamp(marks.drizzle[i],LINE,11,[i](char){return squeeze(i?"white":"choc");}); }
		auto colour=[](char k){return k=='O'?Color("f08020"):k=='P'?PINK:k=='R'?Color("e8283c"):k=='G'?Color("38b048"):k=='B'?Color("2c78e0"):WHITE;};
		disc(marks.bits,WHITE); stamp(marks.bits,BITS,11,colour); marks.tick.create(9,9); stamp(marks.tick,TICK,9,colour);
	}
	void deal()override{
		List a={BOSTON,MAPLE,JELLY,SPRINKLE},b=a; shuffle(a); shuffle(b); int more[3]={a[3],GLAZED,FRITTER};
		List six={a[0],a[1],a[2],GLAZED,FRITTER,more[randi_range(0,2)]}; std::sort(six.begin(),six.end());
		Order x={{a[0],a[1],a[2]},{six},1},y={{b[0],b[1],b[2]},{{b[0],randi_range(0,1)?GLAZED:FRITTER},{b[1]}},2}; if(randf()<0.5f) std::swap(x,y);
		orders={{{BOSTON,JELLY,SPRINKLE},{{BOSTON,SPRINKLE}},0},x,y};
	}
	Str title()override{return "Li'L Donuts";} void icon(V2 at)override{g.draw_texture(g.picture("r_small_donuts"),at);} const std::vector<std::vector<const char*>>&cards()override{return CARDS;} Str ask()override{return ASKS[now().ask];}
	void good()override{ Shift::good(); g.ttl=0; } // an old remark does not stay into the next step
	void begin()override{
		for(int i=0;i<3;i++){ kept=0; tray[i]=Dough(); tray[i].kind=now().made[i]; drops[i].create(DW,DH); }
		hand=-1; holding=""; dwell=0; spot=-1; fly=-1; shown.clear(); sold.clear(); bag=false; part_=0; packed.clear(); ready_.clear(); pop=0; place=V2(); scene="prep"; to("base");
	}
	int at_work(){ for(int i=0;i<4;i++) if(step==WORK[i]) return i; return -1; }
	Step wants(int i){ int w=at_work(); return w<0||i<0?Step(""):PARTS[tray[i].kind][w]; } // what this donut gets at this station
	bool open_(int i){ return !tray[i].did[at_work()]&&wants(i)!=""; } // and whether it is still waiting for it
	int following(){ // the first donut that still needs something here
		if(step!="case"&&at_work()<0) return -1;
		for(int i=0;i<3;i++) if(step=="case"?!tray[i].shown:open_(i)) return i;
		return -1;
	}
	void onward(){
		if(following()>=0) return;
		good();
		if(step=="base") to("fill","fill",1); else if(step=="fill") to("ice","ice",1); else if(step=="ice") to("top","top",1); else if(step=="top") to("case","case",1); else if(step=="case") to("bag");
	}
	const List&pack(){return now().packs[part_];} bool large(){return pack().size()>1;}
	static V2 section(int k){return V2(48+80*(k%3),21+52*(k/3));}
	static int section_at(V2 p){return p.y<112&&p.y>-20?clampi((int)((p.x-8)/80),0,2)+(p.y>55?3:0):-1;}
	int in_case(int k){return in(k,now().made)?count(shown,k)-count(sold,k):3;}
	V2 bag_at(){return large()?BIG:SMALL;}
	static V2 tank(int i){return V2(62+66*i,95);} // where a donut sits under a nozzle
	static V2 bowl(int i){return V2(33+63.5f*i,50);}
	static int which(const char*const*list,int many,const Step&s){ for(int i=0;i<many;i++) if(s==list[i]) return i; return 0; }
	void hold(V2 at){ held=true; grip=at-pos; item=at; dwell=0; spot=-1; g.bell(99); }
	void back_(){ // what is held goes back where it came from
		if(hand>=0){ fly=hand; fly_from=shown_at(); fly_left=0.16f; }
		hand=-1; holding=""; held=false; dwell=0; spot=-1;
	}
	void wrong(int cost,const char*words){ back_(); slip(cost,words); }
	V2 shown_at(){return spot>=0&&step=="fill"?tank(spot):item;} // a donut at work clicks into place
	// --- touches
	void touch(V2 p)override{
		from=p;
		if(step=="base"){ if(p.y<108){ holding=p.x<128?"round":"ring"; hold(p); } }
		else if(step.is({"fill","ice","top","case"})){
			for(int i=0;i<3;i++) if(fabsf(p.x-SPOTS[i].x)<33&&p.y>114&&p.y<192&&!(step=="case"?tray[i].shown:tray[i].did[at_work()])){ hand=i; hold(SPOTS[i]); }
			if(step=="top"&&p.y<108&&p.x>132){ holding=p.x<188?"choc":"white"; hold(p); }
		}
		else if(step=="bag"){ if(p.y>112&&(p.x<62||p.x>194)){ holding=p.x<62?"small":"big"; hold(PILES[p.x<62?0:1]); } }
		else if(step=="pack"){ int k=section_at(p); if(k>=0&&in_case(k)>0){ holding=KINDS[k]; hold(section(k)); } else if(fabsf(p.x-bag_at().x)<40&&p.y>112) held=true; }
		else if(step=="close") held=fabsf(p.x-bag_at().x)<44&&p.y>100;
		else if(step.is({"out","serve"})){ held=R2(BIG+place-V2(76,78),V2(120,90)).has_point(p); grip=place-p; }
		if(!held) quiet+=1;
	}
	template<class F> int near(int many,F where,float reach){ for(int i=0;i<many;i++) if(item.distance_to(where(i))<reach) return i; return -1; }
	void drag()override{
		if(hand>=0||holding!="") follow();
		if(step=="base"){
			if(item.y>116&&holding!=""){ int i=0; for(int k=0;k<3;k++) if(fabsf(item.x-SPOTS[k].x)<fabsf(item.x-SPOTS[i].x)) i=k; if(!tray[i].did[0]&&item.distance_to(SPOTS[i])<34) put_base(i); }
		}
		else if(step=="fill"){ int k=near(3,tank,19); if(spot>=0&&k!=spot){ filled(); return; } spot=k; }
		else if(step=="ice"){ spot=near(4,bowl,26); if(spot==3&&wants(hand)=="sugar"){ tray[hand].rub+=old.distance_to(pos); if(tray[hand].rub>=RUB) finish_(); } }
		else if(step=="top"){ if(hand>=0) spot=fabsf(item.x-DISH.x)<46&&fabsf(item.y-DISH.y)<30?0:-1; else drizzle(); }
		else if(step=="bag"){
			if(item.x>74&&item.x<186){ bool right=(holding=="big")==large(); back_(); if(right){ bag=true; g.bell(0x46); good(); to("pack"); } else slip(4,OOPS[4]); }
		}
		else if(step=="pack"){
			if(holding==""){ if(pos.y-from.y>18){ held=false; slip(5,OOPS[6]); } } // closing it too early
			else if(item.y>124) put_in();
		}
		else if(step=="close"){
			if(pos.y-from.y>16){ held=false; ready_.push_back(large()); g.bell(0x47); bag=false;
				animate(0.35f,[this]{ good(); packed.clear(); if(part_<(int)now().packs.size()-1){ part_++; to("bag"); } else to("out"); }); }
		}
		else if(step=="out"){ place.x=maxf(pos.x-from.x,-10); if(out(true)){ place=V2(40,-8); to("serve","counter",1); } }
		else if(step=="serve"){ place=pos+grip; V2 at=BIG+place; if(fabsf(at.x-20*(ready_.size()>1)-TRAY.x)<30&&fabsf(at.y-TRAY.y-10)<34){ g.bell(106); serve(); } }
	}
	void put_base(int i){
		if(holding!=wants(i)){ wrong(5,OOPS[0]); return; }
		tray[i].did[0]=true; held=false; holding=""; quiet=0; g.bell(101); onward();
	}
	void finish_(){ tray[hand].did[at_work()]=true; g.ttl=0; back_(); quiet=0; g.bell(106); onward(); } // this donut has what it gets here
	void filled(){ // taken off the nozzle
		if(tray[hand].level>=PLUMP){ finish_(); return; }
		bool some=tray[hand].level>0; back_(); if(some) g.message(OOPS[2]); // free: it keeps what it has
	}
	void squirt(int i,V2 a,V2 b){ // the line between two places, into the donut's own picture
		u16_ c=squeeze(PARTS[tray[i].kind][3]).px(); int many=maxi(1,(int)ceilf(a.distance_to(b)));
		for(int k=0;k<many;k++){ V2 q=a.lerp(b,k/(float)many); if((q.x*q.x)/256+(q.y*q.y)/196>=1) continue; int x=(int)roundf(q.x-1)+DW/2,y=(int)roundf(q.y-1)+DH/2; for(int v=0;v<2;v++) for(int u=0;u<2;u++) if(x+u>=0&&x+u<DW&&y+v>=0&&y+v<DH) drops[i].put(x+u,y+v,c); }
		drops[i].touch();
	}
	void drizzle(){
		for(int i=0;i<3;i++){
			Dough&t=tray[i]; V2 at=item-SPOTS[i]; Step top=PARTS[t.kind][3];
			if(!top.is({"choc","white"})||t.did[3]||V2(at.x/19,at.y/17).length()>1) continue;
			t.len+=old.distance_to(pos);
			if(holding!=top){ if(t.len>14){ t.len=0; wrong(5,OOPS[0]); } return; }
			if(t.line.empty()||t.line.back().distance_to(at)>1){ if(!t.line.empty()&&!(t.line.back()==INF)) squirt(i,t.line.back(),at); t.line.push_back(at); t.low=minf(t.low,at.y); t.high=maxf(t.high,at.y); }
			if(t.len>=DRIZZLE&&t.high-t.low>=SPREAD){ t.did[3]=true; back_(); quiet=0; g.bell(106); onward(); return; }
		}
		// a wrong bottle leaves nothing behind, and a new stroke starts a new line
		for(int i=0;i<3;i++) if(!tray[i].line.empty()&&!(tray[i].line.back()==INF)&&(item-SPOTS[i]).length()>21) tray[i].line.push_back(INF);
	}
	void put_in(){
		int k=which(KINDS,6,holding); back_();
		if(count(packed,k)>=count(pack(),k)){ slip(5,OOPS[5]); return; }
		packed.push_back(k); sold.push_back(k); quiet=0; g.bell(101); pop=0.45f;
		if(packed.size()==pack().size()) animate(0.5f,[this]{ good(); to("close"); });
	}
	void let_go()override{
		if(step=="fill"){ if(hand>=0&&spot>=0){ filled(); return; } }
		else if(step=="top"){ for(auto&t:tray) if(!t.line.empty()&&!(t.line.back()==INF)) t.line.push_back(INF); }
		else if(step=="case"){ int k=section_at(item); if(k>=0&&hand>=0){ if(k!=tray[hand].kind){ wrong(4,OOPS[3]); return; } tray[hand].shown=true; shown.push_back(k); hand=-1; quiet=0; g.bell(106); onward(); return; } }
		else if(step=="out") place=V2(); else if(step=="serve") place=V2(40,-8);
		back_();
	}
	void process(float dt)override{ Shift::process(dt); pop=maxf(0,pop-dt); if(fly>=0){ fly_left-=dt; if(fly_left<=0) fly=-1; } }
	bool working(float dt)override{
		if(!held||hand<0||spot<0) return held;
		Dough&t=tray[hand]; dwell+=dt; Step what=wants(hand);
		if(step=="fill"){
			if(what!=TANKS[spot]){ if(dwell>0.35f) wrong(5,OOPS[0]); }
			else { if(t.level==0) g.bell(0x46); t.level+=dt*SPEED; if(t.level>=BURST){ t.level=0; wrong(3,OOPS[1]); } }
		}
		else if(step=="ice"){ if(what!=BOWLS[spot]){ if(dwell>0.35f) wrong(5,OOPS[0]); } else if(what!="sugar"&&dwell>DIP) finish_(); }
		else if(step=="top"){ if(what!="sprinkles"){ if(dwell>0.35f) wrong(5,OOPS[0]); } else if(dwell>0.3f) finish_(); }
		return true;
	}
	List missing(){ // what the bag still needs, in the order of the list
		List have=packed,l; for(int k:pack()){ auto i=std::find(have.begin(),have.end(),k); if(i!=have.end()) have.erase(i); else l.push_back(k); } return l;
	}
	Str help()override{
		if(at_work()>=0){ int i=following(); if(i<0) return ""; int k=tray[i].kind; return step=="base"?tell(wants(i)):step=="fill"?FILLING[k]:step=="ice"?ICING[k]:TOPPING[k]; }
		return tell(step=="bag"?Step(large()?"more":"one"):step);
	}
	bool goal(V2&at)override{
		bool first=fmodf(time,2.6f)<1.2f; float f=fmodf(time,1.3f)/1.3f; int i=following(); if(i<0&&(at_work()>=0||step=="case")) return false;
		if(step=="base") at=first?(wants(i)=="round"?V2(66,54):V2(190,54)):SPOTS[i];
		else if(step=="fill") at=first?SPOTS[i]:tank(which(TANKS,3,wants(i)));
		else if(step=="ice") at=first?SPOTS[i]:bowl(which(BOWLS,4,wants(i)))+(wants(i)=="sugar"?V2(14*sinf(time*9),0):V2());
		else if(step=="top"){ if(wants(i)=="sprinkles") at=first?SPOTS[i]:DISH; else at=first?bottle(wants(i))-V2(0,24):SPOTS[i]+V2(14*sinf(time*9),-12+24*f); }
		else if(step=="case") at=first?SPOTS[i]:section(tray[i].kind);
		else if(step=="bag") at=first?PILES[large()]-V2(0,22):bag_at()-V2(0,28);
		else if(step=="pack"){ List l=missing(); if(l.empty()) return false; at=first?section(l[0]):SMALL-V2(0,34); }
		else if(step=="close") at=bag_at()+V2(0,-54+30*f); else if(step=="out") at=BIG-V2(0,30); else if(step=="serve") at=first?BIG+place-V2(0,30):TRAY-V2(0,14); else return false;
		return true;
	}
	Str status()override{return step=="pack"?f_("Packed   %d / %d",(int)packed.size(),(int)pack().size()):Str();}
	// --- drawing
	void mid(const char*name,V2 at){ char b[48]; snprintf(b,48,"r_donuts_%s",name); Tex*t=g.picture(b); g.draw_texture(t,V2(roundf(at.x-t->ow/4.0f)*2,384+roundf(at.y-t->oh/4.0f)*2)); }
	void mid(const char*a,const char*b,V2 at){ char s[32]; snprintf(s,32,"%s%s",a,b); mid(s,at); }
	void foot(const char*name,V2 at){ char b[48]; snprintf(b,48,"r_donuts_%s",name); Tex*t=g.picture(b); g.draw_texture(t,V2(roundf(at.x-t->ow/4.0f)*2,384+roundf(at.y-t->oh/2.0f)*2)); }
	void sign_(const char*s,float x,float y,float w,float h){say(s,R2(x*2+4,384+y*2,w*2-8,h*2),18);}
	void donut(int i,V2 at){
		Dough&t=tray[i]; const Step*p=PARTS[t.kind]; if(!t.did[0]) return; at=at.round(); char b[24];
		if(p[0]=="ring") mid("ring",at); else { snprintf(b,24,"round%d",clampi((int)(t.level*3.9f),0,3)); mid(b,at); }
		if(t.did[2]||t.rub>0){ if(p[2]=="sugar"){ snprintf(b,24,"on_sugar%d",t.did[2]?3:clampi((int)(t.rub/RUB*3)+1,1,2)); mid(b,at); } else mid("on_",p[2],at); }
		if(t.did[3]&&p[3]=="sprinkles") mid("on_sprinkles",at);
		if(!t.line.empty()) g.draw_texture(&drops[i],V2((at.x-DW/2)*2,384+(at.y-DH/2)*2)); // as the player drew it
		if(t.did[1]) mid("dot_",p[1],at+V2(0,14));
	}
	// What lies still is painted once, taken from the screen and shown again until something in it changes. draw() paints the lower
	// screen first, so that is where a new picture is taken; the second time, for the upper screen, it is there already.
	bool resting(int i){return i!=hand&&!tray[i].shown&&fly!=i&&(tray[i].line.empty()||tray[i].did[3]);} // a donut that is being drizzled changes all the time
	u32_ looks_like(){
		u32_ h=2166136261u; auto add=[&h](u32_ v){ h=(h^v)*16777619u; h^=h>>15; }; for(const char*c=step;*c;c++) add(*c); add(256); for(const char*c=holding;*c;c++) add(*c); add(257); add(shown.size()); add(packed.size()+16*sold.size());
		for(int k:shown) add(k); for(int k:sold) add(k+8);
		for(int i=0;i<3;i++){ Dough&t=tray[i]; add(t.kind); add(resting(i)); if(resting(i)) add(t.did[0]|t.did[1]<<1|t.did[2]<<2|t.did[3]<<3|clampi((int)(t.level*3.9f),0,3)<<4|(t.rub>0?clampi((int)(t.rub/RUB*3)+1,1,2):0)<<8); }
		return h|1;
	}
	void ground(const char*station,float x)override{
		if(slide>0){ station_(station,x); return; }
		u32_ like=looks_like();
		if(kept!=like){ station_(station,x); lying(x); if(!still.w) still.create(256,192); memcpy(still.data.data(),screen_low,256*192*2); still.touch(); kept=like; }
		else g.draw_texture(&still,V2(0,384));
	}
	void station_(const char*station,float x){
		Step s=station; char b[24]; snprintf(b,24,"r_donuts_%s",station); g.draw_texture(g.picture(b),V2(x*2,384));
		if(s=="prep"){ for(int k=0;k<2;k++){ for(int i=0;i<6;i++) mid(k?"ring":"round3",V2(33+124*k+33*(i%3)+x,32+33*(i/3))); dot(38+124*k+x,86,56,16,INK); dot(39+124*k+x,87,54,14,WHITE); sign_(k?"Rings":"Round",39+124*k+x,87,54,14); } }
		else if(s=="fill"){ for(int k=0;k<3;k++) sign_(TANK_NAMES[k],35+66*k+x,42,54,15); }
		else if(s=="ice"){ for(int k=0;k<4;k++) sign_(BOWL_NAMES[k],roundf(3+63.5f*k)+x,89,60,15); }
		else if(s=="top"){ sign_("Sprinkles",37+x,89,54,15); sign_("Chocolate",134+x,89,54,15); sign_("Vanilla",188+x,89,54,15); for(const char*k:{"choc","white"}) if(holding!=k) mid_bottle(k,x); }
		else if(s=="case"){ for(int k=0;k<6;k++){ V2 at=section(k)+V2(x,0); int many=in_case(k); if(holding==KINDS[k]) many--; for(int i=0;i<many;i++) mid(KINDS[k],at+V2(22*i-11*(many-1),0)); sign_(NAMES[k],at.x-37,at.y+19,75,14); } }
	}
	void mid_bottle(const char*k,float x){ foot(!strcmp(k,"choc")?"bottle_choc":"bottle_white",bottle(k)+V2(x,0)); }
	void props(float x)override{ g.draw_set_transform(); if(scene=="counter") meal(BIG+place+V2(x,0)); else { if(slide>0) lying(x); if(on_tray()) at_tray(x); else at_bags(x); } }
	bool on_tray(){return scene!="case"||step=="case";}
	void lying(float x){
		if(on_tray()){ pic("r_donuts_tray",20+x,114); for(int i=0;i<3;i++){ sign_(NAMES[tray[i].kind],SPOTS[i].x-31+x,165,62,17); if(resting(i)) donut(i,SPOTS[i]+V2(x,0)); } }
		else if(step.is({"bag","pack","close"})){ foot("small_pile",PILES[0]+V2(x,0)); foot("big_pile",PILES[1]+V2(x,0)); }
	}
	void at_tray(float x){
		for(int i=0;i<3;i++) if(i!=hand&&!tray[i].shown&&fly!=i&&!resting(i)) donut(i,SPOTS[i]+V2(x,0));
		if(fly>=0&&!tray[fly].shown) donut(fly,SPOTS[fly].lerp(fly_from,clampf(fly_left/0.16f,0,1))+V2(x,0));
		if(!held) return;
		if(holding.is({"round","ring"})) mid(holding=="round"?"round3":"ring",item);
		else if(holding!="") foot(holding=="choc"?"squeeze_choc":"squeeze_white",item);
		else if(hand>=0){
			V2 at=shown_at(); if(step.is({"ice","top"})&&spot>=0) at.y+=3; donut(hand,at);
			if(step=="fill"&&spot>=0) gauge(at+V2(24,-19),tray[hand].level);
			if(spot>=0&&(step=="top"||(step=="ice"&&spot<3))) mid("dip_",step=="ice"?BOWLS[spot]:"sprinkles",at+V2(0,11));
		}
	}
	void gauge(V2 at,float level){
		constexpr float H=36; at=at.round(); dot(at.x,at.y,10,H+2,INK); dot(at.x+1,at.y+1,8,H,WHITE); dot(at.x+1,at.y+1,8,H*(1-PLUMP/BURST)-4,Color("f8b0b0")); dot(at.x+1,at.y+1+H*(1-PLUMP/BURST)-9,8,9,Color("60d060"));
		float full=minf(1,level/BURST); if(full>0) dot(at.x+3,at.y+1+H*(1-full),4,H*full,paint_of(wants(hand)));
	}
	void at_bags(float x){
		V2 m(x+place.x,0);
		for(bool b:ready_) foot(b?"big_shut":"small_shut",(b?BIG:SMALL)+m);
		if(bag){
			float k=clampf(pop/0.45f,0,1);
			if(large()){
				foot("big_open",BIG+m); int many=(int)packed.size()-(pop>0); static const int AT[5]={-10,10,0,-6,7};
				for(int i=0;i<many;i++) foot("small_shut",BIG+m+V2(AT[i%5],-39-2*(i%2))); // the small bags stand in the big one
				if(pop>0){ float w=1-k; foot("small_shut",SMALL.lerp(BIG-V2(0,39),w)-V2(0,34*sinf(w*PI_))+m); } // and the new one hops over
				foot("big_front",BIG+m); if(step=="pack"&&packed.size()<pack().size()&&pop<=0.1f) foot("small_open",SMALL+m);
			} else { foot("small_open",SMALL+m); if(!packed.empty()){ mid(KINDS[packed.back()],SMALL+m+V2(0,-34-22*k*k)); foot("small_front",SMALL+m); } }
		}
		if(held&&holding!=""){ if(step=="bag") foot(holding=="big"?"big_shut":"small_shut",item); else { mid(holding,item); foot("tongs",item+V2(0,6)); } }
	}
	void meal(V2 at){ at=at.round(); if(ready_.empty()) return; if(ready_.size()>1) foot("small_shut",at-V2(50,0)); foot(ready_[0]?"big_shut":"small_shut",at); }
	void carried(V2 at)override{meal(at+V2(ready_.size()>1?24:0,8));}
	void ticket()override{
		if(at_work()>=0||step=="case"){
			for(int i=0;i<3;i++){
				float y=101+60*i; Dough&t=tray[i]; const Step*p=PARTS[t.kind]; char b[32]; snprintf(b,32,"r_donuts_%s",KINDS[t.kind]); g.draw_texture(g.picture(b),V2(290,y+2));
				say(NAMES[t.kind],R2(356,y+2,146,28),20,t.shown?PINK:INK,1,'l'); float x=366;
				for(int k=1;k<4;k++){
					if(p[k]=="") continue;
					const Image&m=p[k]=="sprinkles"?marks.bits:k==3?marks.drizzle[p[3]=="white"]:marks.plain[which(FILLS,7,p[k])];
					g.draw_texture(&m,V2(x-10,y+31)); if(t.did[k]) g.draw_texture(&marks.tick,V2(x+6,y+31)); // done
					x+=44;
				}
			}
			return;
		}
		struct Row{int kind,wanted,packed,bag;}; std::vector<Row> rows; int bags=now().packs.size();
		for(int b=0;b<bags;b++){ auto&l=now().packs[b]; for(int k=0;k<6;k++) if(in(k,l)) rows.push_back({k,count(l,k),b<part_||(step.is({"close","out","serve"})&&b==part_)?count(l,k):b==part_?count(packed,k):0,b}); }
		float gap=bags>1?14:0,high=minf(44,(182-gap)/rows.size()),y0=100+(180-gap-high*rows.size())/2;
		for(size_t i=0;i<rows.size();i++){
			Row&r=rows[i]; float y=y0+high*(i+0.5f)+gap*r.bag; Color c=r.packed>=r.wanted?PINK:INK; if(i>0&&rows[i-1].bag!=r.bag) g.draw_line(V2(292,y-high/2-gap/2),V2(498,y-high/2-gap/2),Color("b0b0b8"),2);
			char b[32]; snprintf(b,32,"r_donuts_%s_s",KINDS[r.kind]); g.draw_texture(g.picture(b),V2(294,y-18)); say(NAMES[r.kind],R2(344,y-15,128,30),20,c,1,'l'); say(f_("x%d",r.wanted),R2(470,y-15,34,30),22,c);
		}
	}
	// --- test (on the PC only)
#if defined(PC)||defined(AUTOTEST)
	typedef std::vector<V2> Way;
	void way_(const Way&p,bool lift=true){ g.press(px(p[0])); for(size_t i=1;i<p.size();i++) for(int k=0;k<6;k++) g.move_pointer(px(p[i-1].lerp(p[i],(k+1)/6.0f))); if(lift) g.release(px(p.back())); }
	void up(){g.release(px(pos));}
	Way zigzag(V2 a,int i,int k0=0,int k1=7){ Way l={a}; for(int k=k0;k<k1;k++) l.push_back(SPOTS[i]+V2(k%2?14:-14,-9+3*k)); return l; } // from side to side, down the donut
	Way rub_(V2 a){ Way l={a}; for(V2 d:{V2(0,0),V2(18,0),V2(-18,0),V2(18,6),V2(-18,6),V2(18,0)}) l.push_back(bowl(3)+d); return l; } // through the sugar
	void doit(int i,float seconds=1.6f){ // what donut i needs at this station
		if(step=="base") way_({wants(i)=="round"?V2(66,54):V2(190,54),SPOTS[i]});
		else if(step=="fill"){ way_({SPOTS[i],tank(which(TANKS,3,wants(i)))},false); wait(seconds); up(); }
		else if(step=="ice"){ if(wants(i)=="sugar") way_(rub_(SPOTS[i])); else { way_({SPOTS[i],bowl(which(BOWLS,4,wants(i)))},false); wait(0.6f); up(); } }
		else if(step=="top"){ if(wants(i)=="sprinkles"){ way_({SPOTS[i],DISH},false); wait(0.5f); up(); } else way_(zigzag(bottle(wants(i))-V2(0,24),i)); }
		else if(step=="case") way_({SPOTS[i],section(tray[i].kind)});
	}
	void put(int k){way_({section(k),SMALL-V2(0,34)});}
	void act_(){
		if(step=="bag") way_({PILES[large()]-V2(0,22),bag_at()-V2(0,28)}); else if(step=="pack") put(missing()[0]); else if(step=="close") way_({bag_at()-V2(0,50),bag_at()-V2(0,20)});
		else if(step=="out") way_({BIG-V2(20,30),V2(245,150)}); else if(step=="serve") way_({BIG+place-V2(0,20),TRAY-V2(0,10)}); else doit(following());
	}
	void make(const char*until=""){ // plays one customer up to the step named, without a mistake
		for(int i=0;i<60;i++){ if(phase!="work"||step==until) return; Step a=step; int f=following(); size_t c=packed.size(); act_(); wait(0.6f); if(phase=="work"&&step==a&&following()==f&&packed.size()==c){ printf("stuck at %s, order %d\n",step.s,n); g.problems++; return; } }
	}
	void run(bool late=false){
		g.go("donuts"); wait(0.3f); for(size_t i=0;i<cards().size();i++){ wait(0.3f); g.tap(423,667); }
		for(int k=0;k<ORDERS;k++){ CHECK(phase=="ask"&&n==k); wait(0.5f); g.tap(256,600); CHECK(phase=="work"&&step=="base"); if(late&&k==2) wait(5.1f); make(); CHECK(phase=="thanks"&&ready_.size()==now().packs.size()); wait(0.2f); if(phase=="thanks"&&time>0.4f) g.tap(256,600); }
		CHECK(g.state=="finish");
	}
	bool start_at(const Order&o,const char*until){ g.go("donuts"); g.age=1; n=1; orders[1]=o; phase="ask"; advance(); slide=0; make(until); return step==until&&g.faults==0; }
	const Order SIX={{MAPLE,SPRINKLE,BOSTON},{{BOSTON,MAPLE,SPRINKLE,GLAZED,GLAZED,FRITTER}},1};
	void test()override{
		run(); CHECK(g.final_score()==100); run(true); CHECK(g.final_score()==100-HELP);
		for(int i=0;i<40;i++){ // what is dealt can always be made
			deal(); auto&o=orders; CHECK((int)o.size()==ORDERS&&o[0].packs==std::vector<List>({{BOSTON,SPRINKLE}})); size_t most=0; for(int k=1;k<3;k++){ size_t s=0; for(auto&b:o[k].packs) s+=b.size(); most=std::max(most,s); } CHECK(most==6&&o[1].packs.size()+o[2].packs.size()==3);
			for(auto&q:o){ CHECK(q.made.size()==3); for(int k:q.made){ int c=0; for(auto&b:q.packs) c+=count(b,k); CHECK(count(q.made,k)==1); if(q.packs[0].size()<6) CHECK(c<=1); else CHECK(c==1); } }
		}
		CHECK(start_at(SIX,"serve")); make(); CHECK(phase=="thanks"&&clean&&g.faults==0);
		CHECK(start_at(SIX,"base")); way_({V2(190,54),SPOTS[0]}); CHECK(!tray[0].did[0]&&g.faults==5); // a ring cannot be filled
		way_({V2(190,54),SPOTS[2]}); CHECK(g.faults==5); // the same mistake counts once in a step
		way_({V2(66,54),V2(66,104)}); doit(2); CHECK(tray[2].did[0]&&g.faults==5); // let go on the way: free; any order will do
		make("fill"); doit(0,0.8f); CHECK(!tray[0].did[1]&&tray[0].level>0.3f&&g.faults==5); // too little is free, and stays in
		doit(0,0.9f); CHECK(tray[0].did[1]&&g.faults==5); doit(2,2.4f); CHECK(!tray[2].did[1]&&tray[2].level==0&&g.faults==8); // until it bursts
		way_({SPOTS[2],tank(2)},false); wait(0.5f); up(); CHECK(tray[2].level==0&&g.faults==13); // wrong filling
		way_({SPOTS[1],tank(0)},false); wait(0.5f); up(); CHECK(g.faults==13); // the ring gets none
		make("ice"); way_({SPOTS[0],bowl(1)}); CHECK(!tray[0].did[2]&&g.faults==13); // too quick: nothing happens
		way_({SPOTS[0],bowl(0)},false); wait(0.5f); up(); CHECK(!tray[0].did[2]&&g.faults==18);
		make("top"); way_(zigzag(bottle("choc")-V2(0,24),0)); CHECK(!tray[0].did[3]&&tray[0].line.empty()&&g.faults==23); // chocolate on maple
		V2 white=bottle("white")-V2(0,24); way_(zigzag(white,0,0,3)); CHECK(!tray[0].did[3]&&tray[0].len>40); // half a drizzle stays
		for(int k=0;k<4;k++) way_({white,SPOTS[0]-V2(14,9),SPOTS[0]+V2(14,-9)}); CHECK(!tray[0].did[3]&&g.faults==23); // only at the top: not finished
		way_(zigzag(white,0,2)); CHECK(tray[0].did[3]&&g.faults==23);
		make("case"); way_({SPOTS[0],section(BOSTON)}); CHECK(!tray[0].shown&&g.faults==27); way_({SPOTS[0],V2(100,130)}); // back on the tray: free
		make("bag"); CHECK(g.faults==27); way_({PILES[0]-V2(0,22),bag_at()-V2(0,28)}); CHECK(step=="bag"&&g.faults==31);
		make("pack"); put(JELLY); CHECK(packed.empty()&&g.faults==36); // not ordered
		put(GLAZED); wait(0.5f); put(GLAZED); wait(0.5f); put(MAPLE); wait(0.5f); put(MAPLE); CHECK(packed==List({GLAZED,GLAZED,MAPLE})&&g.faults==36); // there was only one: nothing happens
		way_({BIG-V2(0,50),BIG-V2(0,20)}); CHECK(step=="pack"&&g.faults==41); // closing it half full
		make(); CHECK(phase=="thanks"&&!clean);
		n=0; phase="ask"; advance(); slide=0; g.faults=0; way_({V2(190,54),SPOTS[0]}); CHECK(g.faults==0&&!tray[0].did[0]); // mistakes are free for the first customer
	}
	void shots()override{ // a picture of every step
		g.go("donuts"); wait(0.3f); g.shot("card"); wait(0.1f); g.tap(423,667); wait(0.1f); g.shot("card2"); phase="ask"; time=1; g.shot("ask");
		start_at(SIX,"base"); g.shot("base"); way_({V2(66,54),V2(110,110)},false); g.shot("base_held"); g.release(px(V2(66,54)));
		make("fill"); wait(0.5f); way_({SPOTS[0],tank(1)},false); wait(0.9f); g.shot("filling"); wait(0.6f); up(); wait(0.05f); g.shot("filled"); make("ice"); g.shot("ice"); way_({SPOTS[0],bowl(1)},false); wait(0.2f); g.shot("dipping"); wait(0.4f); up();
		make("top"); way_(zigzag(bottle("white")-V2(0,24),0,0,3),false); g.shot("drizzle"); up(); doit(0); way_({SPOTS[1],DISH},false); wait(0.1f); g.shot("sprinkles"); wait(0.5f); up(); wait(0.3f); g.shot("top");
		make("case"); wait(0.3f); g.shot("case"); doit(0); way_({SPOTS[1],V2(140,90)},false); g.shot("case_held"); up(); make("bag"); wait(0.3f); g.shot("bag"); way_({PILES[1]-V2(0,22),PILES[1]-V2(30,30)},false); g.shot("bag_held"); g.release(px(PILES[1]));
		make("pack"); way_({section(GLAZED),V2(110,90)},false); g.shot("tongs"); g.release(px(SMALL-V2(0,34))); wait(0.2f); g.shot("hop"); make("close"); g.shot("close"); make("out"); g.shot("out"); make("serve"); wait(0.3f); g.shot("serve"); make(); wait(1.5f); g.shot("thanks");
		start_at({{JELLY,BOSTON,MAPLE},{{JELLY,GLAZED},{BOSTON}},2},"ice"); wait(0.3f); Way r=rub_(SPOTS[0]); r.resize(5); way_(r,false); g.shot("sugar"); up(); make("bag"); act_(); wait(0.2f); put(JELLY); wait(0.6f); put(GLAZED); wait(0.6f); act_(); wait(0.6f); g.shot("second"); act_(); wait(0.3f); put(BOSTON); wait(0.1f); g.shot("small"); wait(0.6f); make("serve"); wait(0.3f); g.shot("two"); make(); wait(1.5f); g.shot("thanks2");
		n=0; phase="ask"; advance(); wait(0.5f); g.shot("lesson"); wait(1.2f); g.shot("lesson2");
	}
#endif
};
}
Activity*make_donuts(){return new Donuts;}
