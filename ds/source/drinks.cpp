// Drinks & Coffee. Port of outputs/source/drinks.gd: same names, same order, same rules.
// Only the cups are drawn in another way: each is painted into a small picture (Paint), and only again when something in it has changed.
#include "shift.h"
namespace {
constexpr int TALL[2][3]={{32,39,46},{30,37,43}},WIDE[2][3]={{26,30,34},{24,28,32}},RACK[2][3]={{26,66,110},{24,64,108}}; // cold and hot cups, S M L, their width at the top, the cup holders
const char*const LETTERS[3]={"S","M","L"};
constexpr V2 MAT(80,114),NOZZLE(128,110),MIX(42,113),POUR(118,114),DESK(66,160); // where a cup stands: beside the ice, in the drinks machine, under cream and sugar, beside the pots, on the table
constexpr R2 BIN(132,28,122,92);
constexpr float ICE[3][3]={{0.45f,0.39f,0.55f},{0.22f,0.13f,0.32f},{0.0f,0.0f,0.03f}}; enum { FULL_ICE,LIGHT_ICE,NO_ICE }; // aim, least, most
const char*const ICES[3]={"With ice","Light ice","No ice"};
constexpr float LINE=0.86f,LOW=0.78f,HIGH=0.97f,FLOW=0.3f;
enum { COLA,DIET,ROOT,SPRITE,TEA,FRUIT };
struct Drink { const char*title; int button; float foam; Color colour,key; }; // button: number in BUTTONS
const Drink DRINKS[6]={{"Coca-Cola",0,0.55f,Color("4a1c10"),Color("e02020")},{"Diet Coke",1,0.85f,Color("4a1c10"),Color("b8bcc8")},{"Root Beer",3,0.7f,Color("5c2c10"),Color("8c5228")},
	{"Sprite",3,0.4f,Color("d8f0e4"),Color("30a850")},{"Iced Tea",2,0.06f,Color("b8641c"),Color("e0a020")},{"Fruitopia",3,0.05f,Color("f0506c"),Color("e050a0")}};
const char*const BUTTONS[4]={"COLA","DIET","TEA","OTHER"};
constexpr V2 LID(184,112); // the lid seen from above
enum { BLACK_,REGULAR,DOUBLE,TRIPLE }; struct Coffee { const char*title; int cream,sugar; };
const Coffee COFFEES[4]={{"Black Coffee",0,0},{"Regular Coffee",1,1},{"Double Double",2,2},{"Triple Triple",3,3}};
constexpr R2 CREAM(8,26,34,26),SUGAR(44,26,34,26),KEY(146,8,34,24);
constexpr int POTS[2]={188,231},STROKES=6;
constexpr V2 STICKS(152,98),BREWER[2]={V2(140,110),V2(224,112)},BASKET(140,66),FILTERS(44,164),PACKS[2]={V2(127,163),V2(210,163)},CARRIER(188,172),SMALL(186,166); // the two warmers, the basket while it is pulled out, coffee and decaf, the carrier on the table and on the counter
constexpr float FOUR=240,HALF_HOUR=1800; // seconds to brew, and to keep
const std::vector<std::vector<const char*>> CARDS={{"Customer's Expectations","Cold, with the right ice","The right drink in each cup","Fresh, hot coffee"},{"Cold Drinks","Ice up to the line","Press the button on the lid","Let the foam settle"},{"Cream and Sugar","Double Double: 2 of each","Triple Triple: 3 of each","Regular: 1 of each"}};
const char*const ASKS[][2]={{"lesson","A Coke and a double double, please!"},{"two","Two cold drinks, please!"},{"mixed","A cold drink and a coffee, please!"},{"three","A cold drink and two coffees, please!"}};
const char*const TELL[][2]={{"old","This pot is over 30 minutes old. Pour it into the sink"},{"filter","Put a fresh filter into the basket"},{"grounds","Now the bag of coffee"},{"push","Swipe up to push the basket in"},{"key","Tap BREW"},
	{"cup","Take the right size of cup"},{"ice","Hold the scoop over the cup until the ice is at the line"},{"go","Good. Slide the cup to the right"},{"soda","Tap the drink to pour. Tap again before it foams over"},{"foam","Let the foam settle..."},{"more","Now top it up to the line"},
	{"lid","Put the clear lid on"},{"hotlid","Put the coffee lid on"},{"button","Press the button for this drink"},{"rack","Put the cup into the carrier"},{"straw","Add a straw for each cold drink"},
	{"cream","Tap CREAM"},{"sugar","Tap SUGAR"},{"across","Slide the cup to the coffee"},{"wait","The coffee is almost ready"},{"pour","Hold a pot over the cup. Further left pours faster"},{"stir","Take a stick and stir from side to side"},
	{"carry","Slide the carrier to the counter"},{"serve","Put it on the tray"}};
template<int N> const char*find(const char*const(&list)[N][2],const Step&s){ for(auto&t:list) if(s==t[0]) return t[1]; return ""; }
const char*const LIGHT="Light ice: stop halfway to the line",*const BARE="No ice! Slide the cup to the right";
const char*const OOPS[13]={"That coffee is still fresh","The filter goes in first","That one is decaf","Check the size on the order","Too much ice","Check the ice on the order","Check the order","It foamed over! Stop sooner","That is the wrong lid","That is the wrong button","That is one too many","This pot is over 30 minutes old","Too full!"};
const char*const TALK[3]={"A little more","Fresh coffee is ready!","The coffee can brew while you make the cold drink"};

struct Cup { int hot=0,size=0,kind=0,ice=0; float cubes=0,level=0,foam=0,stir=0; int cream=0,sugar=0,button=-1; bool lid=false; };
struct Order { Step ask; std::vector<Cup> drinks; bool brew=false; float pots[2]={0,0}; };
Cup cold(int size,int kind,int ice){ Cup q; q.size=size; q.kind=kind; q.ice=ice; return q; }
Cup warm(int size,int kind){ Cup q; q.hot=1; q.size=size; q.kind=kind; return q; }
int size_(){return randi()%3;}

// A cup as a picture with a palette, so that it can be see-through in part. Its foot stands at MX, MY.
constexpr int PW=44,PH=60,MX=22,MY=58; Color canvas[PW*PH];
struct Paint { Tex t; u16_ pal[256]; u8_ al[256],px[PW*PH]; int key[14]={-1};
	static void rect(int x,int y,int w,int h,Color c){ int x1=mini(PW,x+w),y1=mini(PH,y+h); x=maxi(0,x); int k=c.a*257>>8;
		for(y=maxi(0,y);y<y1;y++) for(int i=x;i<x1;i++){ Color&d=canvas[y*PW+i]; if(c.a==255||!d.a) d=c; else { Color e=d.mix(c,k); e.a=c.a+d.a*(255-c.a)/255; d=e; } } }
	void finish(){ // the colours that are there become the palette
		u32_ seen[256]; int n=1; u32_ last=0; int at=0;
		for(int i=0;i<PW*PH;i++){ Color c=canvas[i]; if(!c.a){ px[i]=0; continue; } int k=(c.a*32+127)/255; u32_ v=c.px()|(u32_)k<<16;
			if(v!=last){ last=v; for(at=1;at<n&&seen[at]!=v;at++); if(at==n){ if(n<256){ seen[n]=v; pal[n]=v; al[n]=k; n++; } else at=255; } } px[i]=at; }
		pal[0]=0; al[0]=0; t.w=PW; t.h=PH; t.ow=PW*2; t.oh=PH*2; t.flag=3; t.pal=pal; t.al=al; t.px=px; t.version++; }
};

struct Drinks : Shift {
	std::vector<Order> orders; std::vector<Paint> paints; float wave[64]; // wave: the streaks in coffee that is not stirred
	int cur=0; // which drink of the order
	V2 cup; Step tool=""; bool flowing=false; float since=0; Step adding=""; // what the finger holds; a drink runs into the cup; when the finger went down on a key; cream or sugar
	float pots[2]={0,0}; int fresh=-1; float brewing=0; int pot=0; float tilt=0; int straws=0; V2 place; // seconds the pots are still good; the one brewed for this customer; which one is in the hand; the carrier
	int up_=1; float turn=0; // which way the stick goes

	Order&now(){return orders[n];}
	void deal()override{
		std::vector<int> ices={LIGHT_ICE,NO_ICE}; shuffle(ices); std::vector<Cup> two={cold(size_(),COLA,FULL_ICE),cold(size_(),DIET,ices[0])}; shuffle(two);
		Order first; first.ask="two"; first.drinks=two; std::vector<int> hots={0,1,2,3}; shuffle(hots); bool late=randf()<0.5f; // the coffee comes last, and has to be brewed again
		Order other; other.ask=late?"mixed":"three"; other.brew=late; int kind=randi_range(ROOT,FRUIT),s=size_(); other.drinks={cold(s,kind,randi()%2?FULL_ICE:ices[1]),warm(size_(),hots[0])}; if(!late) other.drinks.push_back(warm(size_(),hots[1]));
		other.pots[randi()%2]=60.0f*randi_range(9,19); Order one; one.ask="lesson"; one.drinks={cold(1,COLA,FULL_ICE),warm(1,DOUBLE)}; one.brew=true; one.pots[1]=240;
		orders.clear(); orders.push_back(one); orders.push_back(late?first:other); orders.push_back(late?other:first);
	}
	void prepare()override{ if(paints.empty()){ paints.resize(3); for(int i=0;i<64;i++) wave[i]=0.25f*sinf(i*1.7f); } }
	Str title()override{return "Drinks & Coffee";} void icon(V2 at)override{g.draw_texture(g.picture("r_icon_drinks"),at);} const std::vector<std::vector<const char*>>&cards()override{return CARDS;} Str ask()override{return find(ASKS,now().ask);}
	Cup&d(){return now().drinks[mini(cur,(int)now().drinks.size()-1)];}
	int colds(){ int c=0; for(auto&q:now().drinks) c+=!q.hot; return c; }
	void good()override{ Shift::good(); g.ttl=0; } // an old remark does not stay into the next step
	void begin()override{
		cur=0; straws=0; tool=""; flowing=false; adding=""; tilt=0; brewing=0; fresh=-1; for(int i=0;i<2;i++) pots[i]=now().pots[i];
		for(auto&q:now().drinks) q=q.hot?warm(q.size,q.kind):cold(q.size,q.kind,q.ice); // as new
		have=0; scene=""; if(now().brew){ scene="brew"; to("old"); } else next_drink(1);
	}
	void next_drink(int way_){ const char*station=d().hot?"coffee":"ice"; if(scene=="") scene=station; to("cup",station,way_); }

	// --- touches
	bool near(V2 at,float x,float y){return fabsf(pos.x-at.x)<=x&&fabsf(pos.y-at.y)<=y;}
	static int tall(const Cup&q){return TALL[q.hot][q.size];}
	void hold(V2 at,const char*what=""){ held=true; tool=what; grip=at-pos; item=at; g.bell(99); }
	bool grab(){ float t=tall(d())/2; if(near(cup-V2(0,t),26,t+10)){ hold(cup,"cup"); return true; } return false; } // the cup itself, with some room around it
	bool ice_ok(){return d().cubes>=ICE[d().ice][1]&&d().cubes<=ICE[d().ice][2];}
	bool cream_ok(){return d().cream==COFFEES[d().kind].cream&&d().sugar==COFFEES[d().kind].sugar;}
	static R2 key(int i){return R2(46+55*(i%3),4+23*(i/3),54,21);}
	static V2 lid_button(int i){return LID+V2(i%2==0?-20:20,i<2?-15:15);}
	void touch(V2 p)override{ touched(p); if(!held&&busy<=0&&!skip) quiet+=1; skip=false; }
	bool skip=false; // where the PC version returns before it counts a tap that did nothing
	void touched(V2 p){
		if(step=="old"){ for(int i=0;i<2;i++) if(near(BREWER[i]-V2(0,22),26,30)){ skip=true; if(pots[i]>0) slip(5,OOPS[0]); else { pot=i; hold(BREWER[i],"pot"); } return; } }
		else if(step.is({"filter","grounds"})){
			for(int i=0;i<2;i++) if(near(PACKS[i],38,28)){ skip=true; if(step=="filter") slip(4,OOPS[1]); else if(i==1) slip(5,OOPS[2]); else hold(p,"pack"); return; }
			if(step=="filter"&&near(FILTERS,40,30)) hold(p,"filter"); }
		else if(step=="push"){ if(near(BASKET,52,32)) hold(p,"basket"); }
		else if(step=="key"){ if(KEY.grow(5).has_point(p)){ skip=true; g.bell(0x0f); g.bell(0x31,8); good(); brewing=FOUR; next_drink(1); g.message(TALK[2]); } }
		else if(step=="cup"){ for(int i=0;i<3;i++) if(near(V2(RACK[d().hot][i],160),20,32)){ skip=true; if(i!=d().size) slip(5,OOPS[3]); else hold(p+V2(0,20),"cup"); return; } }
		else if(step=="ice"){ if(BIN.has_point(p)) hold(p,"scoop"); else grab(); }
		else if(step=="soda"){
			if(flowing){ skip=true; stop(); return; }
			for(int i=0;i<6;i++) if(key(i).grow(1).has_point(p)){ skip=true; if(i!=d().kind) slip(5,OOPS[6]); else { flowing=true; held=true; tool="key"; since=time; g.bell(100); } return; } }
		else if(step.is({"away","out","rack"})) grab();
		else if(step=="lid"){ for(int i=0;i<2;i++) if(near(V2(42+76*i,28),36,28)){ skip=true; if(i!=d().hot) slip(4,OOPS[8]); else hold(p,"lid"); return; } }
		else if(step=="button"){ for(int i=0;i<4;i++) if(near(lid_button(i),19,14)){ skip=true; if(i!=DRINKS[d().kind].button) slip(3,OOPS[9]); else { d().button=i; g.bell(0x0f); animate(0.6f,[this]{ good(); to("rack"); }); } return; } }
		else if(step=="straw"){ if(p.x>156&&p.y<58) hold(p,"straw"); }
		else if(step=="mix"){
			for(int k=0;k<2;k++) if((k?SUGAR:CREAM).grow(1).has_point(p)){ skip=true; const Coffee&c=COFFEES[d().kind];
				if((k?d().sugar:d().cream)>=(k?c.sugar:c.cream)) slip(4,OOPS[10]); else { adding=k?"sugar":"cream"; g.bell(k?101:104); animate(0.45f,[this,k]{ (k?d().sugar:d().cream)++; adding=""; }); } return; }
			grab(); }
		else if(step=="pour"){ for(int i=0;i<2;i++) if(near(V2(POTS[i],92),22,28)){ skip=true; if(pots[i]<=0) slip(5,OOPS[11]); else { pot=i; tilt=0; hold(p,"pot"); } return; } }
		else if(step=="stir"){ if(near(STICKS,14,26)||near(cup-V2(0,24),24,38)){ hold(p,"stick"); grip=V2(); up_=1; turn=p.x; } }
		else if(step.is({"carry","serve"})){ if(near(place-V2(0,22),64,42)) hold(place,"carrier"); }
	}
	void drag()override{
		if(step=="old"){ follow(); if(item.x<86&&item.y<150){ held=false; g.bell(0x44); g.bell(0x44,18); animate(0.9f,[this]{ pots[1]=maxf(pots[0],pots[1]); pots[0]=0; good(); to("filter"); }); } } // the empty one goes under the basket
		else if(step.is({"filter","grounds"})){ follow(); if(near(BASKET,46,34)){ held=false; if(step=="filter"){ g.bell(0x59); good(); to("grounds"); } else { g.bell(101); g.bell(101,8); animate(0.6f,[this]{ good(); to("push"); }); } } }
		else if(step=="push"){ if(pos.y-(item.y-grip.y)<-12){ g.bell(0x6d); good(); to("key"); } }
		else if(step=="cup"){ follow(); V2 spot=d().hot?MIX:MAT; if(fabsf(item.x-spot.x)<34&&item.y<140){ cup=spot; g.bell(105); good(); to(d().hot?"mix":"ice"); } }
		else if(step=="ice"){
			if(tool=="scoop"){ item=pos; return; }
			follow(MAT.y); cup=V2(maxf(item.x,60),MAT.y); if(out(true)){ cup=MAT; if(!ice_ok()){ held=false; slip(4,OOPS[5]); return; } cup=NOZZLE; good(); to("soda","soda",1); } }
		else if(step.is({"away","out"})){ follow(cup.y); cup.x=maxf(item.x,(step=="away"?NOZZLE.x:POUR.x)-20); if(out(true)){ cup=DESK; to("lid","table",1); } }
		else if(step=="lid"){ follow(); if(near(cup-V2(0,tall(d())),26,24)){ d().lid=true; g.bell(0x6b); good(); to(d().hot?"rack":"button"); } }
		else if(step=="rack"){ follow(); cup=item; if(item.x>130&&item.y>112){ held=false; g.bell(105); good(); cur++; if(cur<(int)now().drinks.size()) next_drink(-1); else if(colds()>0) to("straw"); else to("carry"); place=CARRIER; } }
		else if(step=="straw"){ follow(); if(pos.x>126&&pos.y>112){ held=false; straws++; quiet=0; g.bell(0x59); if(straws>=colds()){ good(); to("carry"); } } }
		else if(step=="mix"){ follow(MIX.y); cup=V2(clampf(item.x,30,POUR.x),MIX.y);
			if(item.x>POUR.x-22){ if(!cream_ok()){ held=false; cup=MIX; slip(4,OOPS[6]); return; } cup=POUR; d().level=0.035f*(d().cream+d().sugar); g.bell(105); good(); to(brewing>0?"wait":"pour"); } }
		else if(step=="pour"){ item=pos; tilt=pos.y<130?clampf((POUR.x+50-pos.x)/42,0,1):0; }
		else if(step=="stir"){ item=pos; if(near(cup-V2(0,28),30,44)){
			if((pos.x-turn)*up_>5){ up_=-up_; turn=pos.x; d().stir=minf(1,d().stir+1.0f/STROKES); quiet=0; g.bell(up_>0?0x58:0x59); if(d().stir>0.99f){ d().stir=1; good(); to("out"); } } else if((pos.x-turn)*up_<0) turn=pos.x; } }
		else if(step=="carry"){ follow(CARRIER.y); place=V2(maxf(item.x,CARRIER.x-10),CARRIER.y); if(out(true)){ place=SMALL; to("serve","counter",1); } }
		else if(step=="serve"){ follow(); place=item; if(fabsf(place.x-TRAY.x)<34&&fabsf(place.y-TRAY.y)<34){ g.bell(106); serve(); } }
	}
	void let_go()override{
		if(step=="ice"){ if(tool=="cup") cup=MAT; else if(d().cubes>0&&!ice_ok()) g.message(TALK[0]); }
		else if(step=="soda"){ if(flowing&&time-since>0.35f) stop(); } // held down instead of tapped
		else if(step=="away") cup=NOZZLE; else if(step=="out") cup=POUR; else if(step=="rack") cup=DESK; else if(step=="mix") cup=MIX; else if(step=="carry") place=CARRIER; else if(step=="serve") place=SMALL;
		else if(step=="pour"){ tilt=0; g.hush(); if(d().level>=LOW) poured(); else if(d().level>0.3f) g.message(TALK[0]); }
		tool="";
	}
	void stop(){ flowing=false; held=false; g.hush(); if(d().level>=LOW){ good(); to("away"); } }
	void poured(){ good(); to(d().cream+d().sugar>0?"stir":"out"); }
	void process(float dt)override{
		Shift::process(dt); if(phase!="work") return;
		for(auto&q:now().drinks) if(!flowing) q.foam=maxf(0,q.foam-dt*0.25f);
		for(float&p:pots) if(p>0) p=maxf(1,p-dt);
		if(brewing>0){ // the clock runs 16 times as fast, or faster if somebody waits for it
			brewing-=dt*(step=="wait"?90:16); if(brewing<=0){ brewing=0; pots[0]=HALF_HOUR; fresh=0; g.bell(0x11); if(step=="wait"){ good(); to("pour"); } g.message(TALK[1]); } }
	}
	bool working(float dt)override{
		Cup&q=d();
		if(step=="ice"&&held&&tool=="scoop"){
			if(over_cup()){ float before=q.cubes; q.cubes+=dt*0.28f; if((int)(before*22)!=(int)(q.cubes*22)) g.bell(101);
				if(q.cubes>ICE[q.ice][2]){ held=false; tool=""; slip(4,q.ice==NO_ICE?OOPS[5]:OOPS[4]); q.cubes=ICE[q.ice][0]; } } // the trainer takes out the rest
			return true; }
		if(step=="soda"){
			if(flowing){ q.level+=dt*FLOW; q.foam+=dt*FLOW*DRINKS[q.kind].foam;
				if(q.level+q.foam>1.04f||q.level>HIGH){ flowing=false; held=false; g.hush(); slip(4,q.foam>0.1f?OOPS[7]:OOPS[12]); q.level=minf(q.level,LINE); q.foam=minf(q.foam,0.14f); if(q.level>=LOW) to("away"); }
				return true; }
			return q.foam>0.1f; }
		if(step=="pour"&&held){
			if(tilt>0.1f){ float before=q.level; q.level+=dt*0.5f*tilt; if((int)(before*8)!=(int)(q.level*8)) g.bell(0x44);
				if(q.level>HIGH){ held=false; tool=""; tilt=0; g.hush(); slip(4,OOPS[12]); q.level=LINE; to(q.cream+q.sugar>0?"stir":"out"); } }
			return true; }
		return step=="wait"||(held&&step!="stir");
	}
	bool over_cup(){return fabsf(pos.x-MAT.x)<24&&pos.y<MAT.y-tall(d())+14;}
	bool hinting(){return lesson()||quiet>g.HINT_AFTER;}
	Str help()override{
		Step s=step; Cup&q=d();
		if(s=="ice"){ if(ice_ok()){ if(q.ice==NO_ICE) return BARE; s="go"; } else if(q.ice==LIGHT_ICE) return LIGHT; }
		else if(s=="soda"){ if(!flowing&&q.foam>0.1f) s="foam"; else if(!flowing&&q.level>0.3f) s="more"; }
		else if(s.is({"away","out"})) s="go"; else if(s=="lid"){ if(q.hot) s="hotlid"; } else if(s=="mix") s=cream_ok()?"across":q.cream<COFFEES[q.kind].cream?"cream":"sugar";
		return find(TELL,s);
	}
	bool goal(V2&at)override{return target(at)&&at.y>=22;} // higher up the ring would reach into the upper screen, which is then drawn again each time: ring() draws a smaller one
	void ring(){ V2 at; if(hinting()&&busy<=0&&slide<=0&&!held&&target(at)&&at.y<22){ float k=at.y*2/44; g.draw_set_transform(at*2+V2(0,384),0,V2(k,k)); g.pulse(V2()); g.draw_set_transform(); } }
	bool target(V2&at){
		bool first=fmodf(time,3)<1.5f; float f=fmodf(time,1.5f)/1.5f; Cup&q=d(); V2 body=cup-V2(0,tall(q)/2);
		if(step=="old") at=first?BREWER[pots[0]<=0?0:1]-V2(0,22):V2(42,100); else if(step=="filter") at=first?FILTERS:BASKET; else if(step=="grounds") at=first?PACKS[0]:BASKET; else if(step=="push") at=BASKET-V2(0,24*f); else if(step=="key") at=KEY.get_center();
		else if(step=="cup") at=first?V2(RACK[q.hot][q.size],158):(q.hot?MIX:MAT)-V2(0,20); else if(step=="ice") at=ice_ok()?body:first?BIN.get_center():MAT-V2(0,tall(q)+6);
		else if(step=="soda"){ if(!flowing&&q.foam>0.1f) return false; at=key(q.kind).get_center(); } else if(step.is({"away","out"})) at=body;
		else if(step=="lid") at=first?V2(42+76*q.hot,28):cup-V2(0,tall(q)); else if(step=="button") at=lid_button(DRINKS[q.kind].button); else if(step=="rack") at=first?body:CARRIER-V2(0,24); else if(step=="straw") at=first?V2(204,28):CARRIER-V2(0,24);
		else if(step=="mix") at=cream_ok()?body:q.cream<COFFEES[q.kind].cream?CREAM.get_center():SUGAR.get_center(); else if(step=="pour") at=first?V2(POTS[pots[0]>0?0:1],92):V2(POUR.x+18,70);
		else if(step=="stir") at=first?STICKS:cup-V2(10*sinf(f*TAU),24); else if(step=="carry") at=place-V2(0,20); else if(step=="serve") at=first?place-V2(0,20):TRAY; else return false;
		return true;
	}
	static Str clock_(float s){ int c=(int)ceilf(s); return f_("%d:%02d",c/60,c%60); }
	Str status()override{return brewing>0?f_("Coffee ready in   %s",clock_(brewing).c_str()):Str();}

	// --- drawing
	bool upper=false; // a second pass for the upper screen, which happens 16 times a second while the clock in it runs: the station below is not worked out again
	void draw()override{ u16_ was=screen_low[0]; g.draw_set_transform(); g.draw_rect(R2(0,384,2,2),was==BLACK.px()?WHITE:BLACK); upper=screen_low[0]==was; Shift::draw(); }
	void mid(const char*name,V2 at){ Tex*t=g.picture(name); g.draw_texture(t,(at*2+V2(0,384)-t->get_size()/2).round()); }
	// What stands still at a station is worked out once and then copied: the room, the keys of the drinks machine, the table while a button is pressed.
	std::vector<u16_> still; int have=0,want=0; bool kept=false; // have: what is in it, want: what this picture needs, kept: it was copied
	bool resting(){return step=="button"&&d().foam<=0;}
	void keep(){ if(!want) return; still.assign(screen_low,screen_low+256*192); have=want; }
	void ground(const char*station,float x)override{
		if(upper) return; Step s=station; bool soda=s=="soda",rest=s=="table"&&resting();
		want=slide>0?0:soda?(flowing?20+d().kind:10):rest?30+d().button:s=="brew"?1:s=="ice"?2:s=="coffee"?3:4; kept=want&&want==have; if(kept){ memcpy(screen_low,still.data(),256*192*2); return; }
		char b[32]; snprintf(b,32,"r_drinks_%s",station); g.draw_texture(g.picture(b),V2(x*2,384)); if(!soda&&!rest) keep();
	}
	template<class F> static void lid_with(F dot,float x,float y,const Cup&q,float k){
		float w=roundf(WIDE[q.hot][q.size]*k/2)+2; int h=q.hot;
		dot(x-w,y-4,w*2,5,BLACK); dot(x-w+1,y-3,w*2-2,3,h?Color("6b4430"):Color("dcebf5")); dot(x-w+3,h?y-7:y-6,w*2-6,h?3:2,BLACK); dot(x-w+4,h?y-6:y-5,w*2-8,h?3:2,h?Color("8c6048"):WHITE);
	}
	void lid_at(V2 at,const Cup&q){ lid_with([this](float x,float y,float w,float h,Color c){ dot(x,y,w,h,c); },at.x,at.y,q,1); }
	void paint(Paint&p,const Cup&q,float k,int h,int top,int ice_top,int foam,int shift){
		auto R=[](float x,float y,float w,float hh,Color c){ int X=(int)floorf(x+0.5f),Y=(int)floorf(y+0.5f); Paint::rect(MX+X,MY+Y,maxi(1,(int)(w+0.5f)),maxi(1,(int)(hh+0.5f)),c); }; // dot(), from the foot of the cup
		std::fill(canvas,canvas+PW*PH,CLEAR); float W=WIDE[q.hot][q.size]*k,a=W*0.36f,b=W*0.14f/(tall(q)*k); float half[80]; int hw[80]; for(int i=0;i<80;i++){ half[i]=a+b*i; hw[i]=(int)(half[i]+0.5f); } // half the width of a cup, i pixels above its foot
		auto I=[](int x,int y,int w,int hh,Color c){ Paint::rect(MX+x,MY+y,w,hh,c); };
		for(int row=0;row<h;row++) I(-hw[row],-1-row,hw[row]*2,1,Color("f2f2ec",0.82f));
		Color dark=Color("3a1c0a"),milk=Color("e8c8a0"),base=q.hot?dark:DRINKS[q.kind].colour;
		if(q.hot){ if(q.level<=0) base=q.cream>0?Color("fff6dc"):WHITE; else base=dark.lerp(dark.lerp(milk,0.22f*q.cream),q.stir); // cream and sugar alone, or coffee
			for(int row=1;row<=top;row++){ int w=hw[row]-1; Color c=base; if(q.level>0&&q.cream>0&&q.stir<1) c=base.lerp(milk,(1-q.stir)*clampf(0.8f-row*1.6f/h+wave[row],0,0.8f)); // not mixed yet: lighter at the bottom, in streaks
				I(-w,-1-row,w*2,1,c); I(w-3,-1-row,3,1,c.darkened(0.12f)); } }
		else {
			Color side=base.darkened(0.15f); for(int row=1;row<=top;row++){ int w=hw[row]-1; I(-w,-1-row,w*2,1,base); I(w-3,-1-row,3,1,side); }
			u32_ noise=11; int lift=ice_top>0?maxi(0,top-ice_top):0,s=maxi(2,(int)(5*k)),many=(int)(ice_top/(float)s+0.6f)*5;
			for(int i=0;i<many;i++){ noise=noise*1664525+1013904223; int row=(i/5)*s+(noise>>30&1); float w=half[row+lift]-s-1,cx=-w+w*2*((i%5)/4.0f)-s/2.0f; bool wet=top>row+lift; // cubes, which float up with the drink
				R(cx,-1-row-lift-s,s,s,Color("6fa8cc",wet?0.55f:0.95f)); R(cx,-1-row-lift-s,s-1,s-1,Color("d4ecfa",wet?0.5f:1.0f)); }
			Color thick=base.lerp(Color("fff4e0"),0.75f),thin=base.lerp(Color("fff4e0"),0.6f); for(int row=top+1;row<mini(top+foam+1,h+3);row++){ int w=hw[mini(row,h)]-1; I(-w,-1-row,w*2,1,(row+shift)%3?thick:thin); }
		}
		for(int row=0;row<h;row++){ int w=hw[row]+1; I(-w,-1-row,1,1,BLACK); I(w-1,-1-row,1,1,BLACK); } // the sides
		I(-hw[0],-1,hw[0]*2,1,BLACK); for(int i=0;i<4;i++){ int row=(int)(h*0.24f)-i,w=hw[row]; I(-w,-1-row,w*2,1,i<3?(q.hot?Color("8c5228"):Color("e02020")):Color("ffcb48")); } // what is printed on it
		if(!q.hot&&!q.lid){ int row=(int)(ICE[0][0]*(h-3)),w=hw[row]; R(-w,-2-row,6*k,1,Color("e02020")); R(w-6*k,-2-row,6*k,1,Color("e02020")); } // the line for the ice
		R(-(a+b*h*0.8f)+3,-h*0.9f,1,h*0.5f,Color(1,1,1,0.8f)); int w=hw[h]+1; I(-w-1,-h-1,w*2+2,1,BLACK); if(q.lid) lid_with(R,0,-h,q,k); p.finish();
	}
	void cup_at(V2 at,Cup&q,float k=1){
		float x=roundf(at.x),y=roundf(at.y); int h=(int)(tall(q)*k),top=(int)(q.level*(h-3)); if(q.hot&&q.level<=0) top=(int)(0.035f*(q.cream+q.sugar)*(h-3))+(q.cream+q.sugar>0);
		int ice_top=(int)(q.cubes*(h-3)),foam=(int)(q.foam*(h-3)),shift=foam?posmod((int)x,3):0; Paint&p=paints[clampi(&q-now().drinks.data(),0,2)];
		int key[14]={q.hot,q.size,q.kind,h,top,ice_top,foam,shift,q.lid,q.cream,q.sugar,(int)(q.stir*60+0.5f),q.level>0,k<1};
		if(memcmp(key,p.key,sizeof key)){ memcpy(p.key,key,sizeof key); paint(p,q,k,h,top,ice_top,foam,shift); }
		float cut=maxf(0,MY-y); g.draw_texture_rect_region(&p.t,R2((x-MX)*2,384+(y-MY+cut)*2,PW*2,(PH-cut)*2),R2(0,cut*2,PW*2,(PH-cut)*2)); // nothing above the lower screen, or the upper one is drawn again each time
		if(!q.hot&&top>6&&DRINKS[q.kind].foam>0.2f&&!q.lid) for(int i=0;i<5;i++){ float f=fmodf(clock*0.7f+i*0.23f,1); int up=3+(int)(f*(top-4)),mark=(int)(h*0.24f)+1; if(up<mark-3||up>mark) dot(x-7+(i*5)%15,y-up,1,1,Color(1,1,1,0.7f)); } // bubbles
	}
	void marks(V2 at,const Cup&q,float share){ // dashes on both sides of the cup: up to here
		float y=roundf(at.y)-2-(int)(share*(tall(q)-3)),w=WIDE[q.hot][q.size]/2.0f+3; for(int i=0;i<3;i++){ dot(at.x-w-4*i-3,y,3,2,PINK); dot(at.x+w+4*i,y,3,2,PINK); } }
	void digits(const Str&s,R2 r,bool lit=true){ say(s,R2(r.position*2+V2(0,384),r.size*2),24,lit?Color("6cff5c"):Color("ff5a4a"),1,'c',round_font()); }
	void timer(float left,R2 r){ if(left>0) digits(clock_(left),r); else if(fmodf(clock,0.8f)<0.5f) digits("0:00",r,false); } // how long a pot is still good. Zero blinks in red
	void props(float x)override{
		g.draw_set_transform(); if(upper) return; V2 o(roundf(x),0);
		if(scene=="brew") at_brew(o); else if(scene=="ice") at_ice(o); else if(scene=="soda") at_soda(o); else if(scene=="coffee") at_coffee(o); else if(scene=="table") at_table(o); else if(scene=="counter") carrier(place+o);
		ring();
	}
	void glass(const char*kind,V2 at){ char b[32]; snprintf(b,32,"r_drinks_pot_%s",kind); pic(b,at.x-22,at.y-45); }
	void pouring(const char*kind,int tip,float x,float y){ char b[32]; snprintf(b,32,"r_drinks_pour_%s%d",kind,tip); pic(b,x,y); }
	void at_brew(V2 o){
		digits(fmodf(clock,4)<2?"200 °F":"93 °C",R2(o+V2(100,6),V2(42,15))); bool lit=step=="key"&&fmodf(clock,0.8f)<0.5f; V2 k=(KEY.position+o)*2+V2(0,384),s=KEY.size*2;
		g.box(k.x,k.y,s.x,s.y,BLACK); g.box(k.x+3,k.y+3,s.x-6,s.y-6,lit?Color("ff5060"):Color("b01830")); say("BREW",R2(k.x+4,k.y+4,s.x-8,s.y-8),20,WHITE);
		pic("r_drinks_pack",PACKS[0].x-19+o.x,PACKS[0].y-13); pic("r_drinks_decaf",PACKS[1].x-19+o.x,PACKS[1].y-13); say("DECAF",R2((PACKS[1].x-30+o.x)*2,384+274,120,24),16,Color("ffd8a0"));
		R2 left(o+V2(100,24),V2(42,14)),right(o+V2(205,60),V2(39,14));
		if(step=="old"){
			for(int i=0;i<2;i++){ bool tipping=i==pot&&pots[i]<=0; if(tipping&&busy>0){ pouring(busy>0.45f?"full":"low",3,44-30+o.x,56-30); dot(43+o.x,58,3,46,Color("3a1c0a")); } else if(!(tipping&&held)) glass(pots[i]<=0?"full":"low",BREWER[i]+o); }
			pic("r_drinks_basket",101+o.x,42); timer(pots[0],left); timer(pots[1],right); if(held) glass("full",item); return; }
		glass("empty",BREWER[0]+o); glass("low",BREWER[1]+o); timer(pots[1],right);
		bool pushed=step=="key"||(slide>0&&step=="cup"); int y=pushed?42:60; if(!pushed&&step!="filter") pic("r_drinks_filter",BASKET.x-29+o.x,y-7);
		if(step=="push"||(step=="grounds"&&busy>0)) for(int i=0;i<5;i++) dot(BASKET.x-22+4*i+o.x,y-4-i%2,i<3?24-4*i:12,4,Color("4a2410"));
		pic("r_drinks_basket",101+o.x,y);
		if(step=="grounds"&&busy>0){ mid("r_drinks_pack",BASKET-V2(6,36)+o); for(int i=0;i<14;i++) dot(BASKET.x-14+(i*7)%20,BASKET.y-22+fmodf(i*5+clock*60,18),2,2,Color("54300f")); }
		if(held&&tool=="filter") mid("r_drinks_filter",item); if(held&&tool=="pack") mid("r_drinks_pack",item);
	}
	void at_ice(V2 o){
		Cup&q=d(); if(step=="cup"){ if(held) cup_at(item,q); else if(hinting()) marks(MAT+o,q,0); } else if(step!="soda") cup_at(cup+o,q);
		if(step=="ice"&&hinting()&&!(held&&tool=="cup")&&q.ice!=NO_ICE) marks(MAT+o,q,ICE[q.ice][0]);
		if(step=="ice"&&held&&tool=="scoop"){ V2 at=pos-V2(0,6);
			if(over_cup()){ at=V2(MAT.x+15,minf(pos.y,MAT.y-tall(q)-12)); float from=at.y+4,to_=MAT.y-3-q.cubes*(tall(q)-3);
				for(int i=0;i<5;i++){ float f=fmodf(clock*2.6f+i*0.2f,1); V2 c(MAT.x-6+(i*5)%13,lerpf(from,to_,f*f)); dot(c.x,c.y,5,5,Color("86b4d4")); dot(c.x,c.y,4,4,Color("f0f9ff")); } }
			pic("r_drinks_scoop_full",at.x-14,at.y-14); }
		else pic("r_drinks_scoop",178+o.x,54);
	}
	void at_soda(V2 o){
		Cup&q=d(); if(!kept) for(int i=0;i<6;i++){ R2 r=key(i); bool on=flowing&&i==q.kind; V2 at((r.position.x+o.x)*2,384+r.position.y*2);
			g.box(at.x,at.y,r.size.x*2-2,r.size.y*2-2,BLACK); g.box(at.x+3,at.y+3,r.size.x*2-8,r.size.y*2-8,on?Color("fff0a0"):Color("fbfbfb")); g.draw_rect(R2(at+V2(6,6),V2(10,r.size.y*2-14)),DRINKS[i].key); say(DRINKS[i].title,R2(at+V2(18,4),V2(r.size.x*2-26,r.size.y*2-10)),17,INK); }
		if(!kept) keep(); if(!step.is({"soda","away"})) return;
		if(flowing){ Color c=DRINKS[q.kind].colour; float end=cup.y-2-(q.level+q.foam)*(tall(q)-3); dot(cup.x-3,61,6,end-61,BLACK); dot(cup.x-2,61,4,end-61,c); dot(cup.x-1+(int)(clock*20)%2,61,1,end-61,c.lightened(0.4f)); }
		cup_at(cup+o,q); if(step=="soda") marks(cup+o,q,LINE);
	}
	void at_coffee(V2 o){
		Cup&q=d(); for(int k=0;k<2;k++){ R2 r=k?SUGAR:CREAM; V2 at((r.position.x+o.x)*2,384+r.position.y*2); int many=k?q.sugar:q.cream;
			g.box(at.x,at.y,r.size.x*2,r.size.y*2,BLACK); g.box(at.x+3,at.y+3,r.size.x*2-6,r.size.y*2-6,adding==(k?"sugar":"cream")?Color("fff0a0"):k?WHITE:Color("fff6dc")); say(k?"SUGAR":"CREAM",R2(at+V2(4,6),V2(r.size.x*2-8,24)),15,INK);
			if(step=="mix") for(int i=0;i<many;i++) g.draw_circle(at+V2(r.size.x+(i-(many-1)/2.0f)*14,38),5,PINK); }
		for(int i=0;i<2;i++){ R2 r(o+V2(POTS[i]-18,30),V2(36,17));
			if(brewing>0&&i==0){ digits(clock_(brewing),r); glass("empty",V2(POTS[0],111)+o); dot(POTS[0]-3+o.x,58,2,50,Color("3a1c0a")); float up=12*(1-brewing/FOUR); dot(POTS[0]-14+o.x,107-up,25,2+up,Color("3a1c0a",0.9f)); continue; }
			timer(pots[i],r); if(!(step=="pour"&&held&&pot==i)) glass(i==fresh?"full":"low",V2(POTS[i],111)+o); }
		if(pots[0]>0||pots[1]>0) for(int i=0;i<6;i++){ float f=fmodf(clock*0.6f+i*0.37f,1); int from=POTS[pots[0]>0?0:1]; dot(o.x+from-8+(i*7)%18+2*sinf(f*8+i),66-f*8,2,2,Color(1,1,1,0.5f*(1-f))); } // steam
		if(step=="cup"||cup.x>240){ if(held) cup_at(item,q); return; }
		if(adding!=""){ float end=cup.y-3; if(adding=="cream") dot(cup.x-5,69,3,end-69,Color("fff6dc")); else for(int i=0;i<10;i++) dot(cup.x+3+(i%3),69+fmodf(i*9+clock*90,end-69),1,2,WHITE); }
		if(!step.is({"mix","wait","pour","stir","out"})) return;
		if(step=="stir"&&held) pic("r_drinks_stick",item.x-2,minf(item.y,cup.y-22)-26);
		cup_at(cup+o,q); if(step.is({"pour","wait"})) marks(cup+o,q,LINE);
		if(step=="pour"&&held){ const char*full=pot==fresh?"full":"low";
			if(pos.x<POUR.x+60&&pos.y<130){ V2 lip(cup.x+4,cup.y-tall(q)-10); pouring(full,clampi((int)(tilt*4),0,3),lip.x-30,lip.y-30); if(tilt>0.1f){ int w=1+(int)(tilt*3); dot(lip.x-w/2,lip.y+1,w,cup.y-2-q.level*(tall(q)-3)-lip.y,Color("3a1c0a")); } }
			else glass(full,pos+V2(0,22)); }
	}
	void at_table(V2 o){
		if(!step.is({"lid","button","rack","straw","carry"})){ carrier(CARRIER+o); return; }
		bool rest=resting(); if(rest&&kept) return;
		carrier((step=="carry"?place:CARRIER)+o); if(cur<(int)now().drinks.size()) cup_at(cup+o,d());
		if(held&&tool=="lid") lid_at(item,d()); if(held&&tool=="straw") mid("r_drinks_straw",item);
		if(step=="button"){ pic("r_drinks_lid",LID.x-47+o.x,LID.y-47);
			for(int i=0;i<4;i++){ V2 c=(lid_button(i)+o)*2+V2(0,384); bool on=d().button==i; g.box(c.x-37,c.y-22,74,44,Color("4a6478")); g.box(c.x-34,on?c.y-14:c.y-19,68,on?28:38,on?Color("ff9cc4"):WHITE); say(BUTTONS[i],R2(c-V2(33,18),V2(66,36)),18,INK); } }
		if(rest) keep();
	}
	void carrier(V2 at){ // the carton carrier with the drinks that are done
		pic("r_drinks_back",roundf(at.x)-56,at.y-24); for(int i=0;i<mini(cur,now().drinks.size());i++) cup_at(at+V2(-35+35*i,-4),now().drinks[i],0.9f);
		for(int i=0;i<straws;i++){ dot(at.x-20+35*i,at.y-46,5,40,Color("70707c")); dot(at.x-19+35*i,at.y-45,3,38,Color("fdfdfd")); dot(at.x-18+35*i,at.y-42,1,34,Color("f0a0a8")); }
		pic("r_drinks_front",roundf(at.x)-56,at.y-19);
	}
	void carried(V2 at)override{carrier(at+V2(0,8));}
	void ticket()override{
		auto&list=now().drinks; int size=list.size(),pitch=size>2?62:84;
		for(int i=0;i<size;i++){ auto&q=list[i]; int y=97+(186-pitch*size)/2+pitch*i; bool done_=i<cur; if(i==cur&&phase=="work"&&!step.is({"old","filter","grounds","push","key"})) g.draw_rect(R2(286,y+1,218,pitch-3),Color("ffe4f0"));
			g.draw_texture(g.picture(q.hot?"r_drinks_mini_hot":"r_drinks_mini_cold"),V2(290,y+pitch/2-22),Color(1,1,1,done_?0.45f:1)); Color c=done_?Color("a0a0a8"):INK;
			say(LETTERS[q.size],R2(324,y+4,30,pitch-10),30,done_?c:PINK,1,'c',round_font()); say(q.hot?COFFEES[q.kind].title:DRINKS[q.kind].title,R2(356,y+pitch/2-30,146,32),20,c,1,'l');
			if(q.hot){ if(hinting()&&!done_) say(f_("%d cream, %d sugar",COFFEES[q.kind].cream,COFFEES[q.kind].sugar),R2(356,y+pitch/2,146,26),16,PINK,1,'l'); } else say(ICES[q.ice],R2(356,y+pitch/2,146,26),17,q.ice==FULL_ICE||done_?c:PINK,1,'l');
			if(done_) g.draw_polyline({V2(476,y+pitch/2+10),V2(482,y+pitch/2+17),V2(495,y+pitch/2)},Color("28a048"),4); }
	}

	// --- test (on the PC only)
#if defined(PC)||defined(AUTOTEST)
	void tap_(V2 p){g.tap(px(p));}
	void until_(std::function<bool()> f){ for(int i=0;i<900;i++){ if(f()) return; g._process(1/60.0f); } printf("waited too long at %s\n",step.s); g.problems++; }
	void pour_soda(){ V2 at=key(d().kind).get_center(); Cup&q=d(); tap_(at); until_([&]{return q.level>=LINE||q.level+q.foam>0.95f;}); tap_(at); if(step=="soda") until_([&]{return q.foam<0.08f;}); }
	void scoop(float to_){ Cup&q=d(); way_({BIN.get_center(),MAT-V2(0,tall(q)+4)},false); until_([&]{return q.cubes>=to_||!held;}); g.release(px(pos)); }
	void pour_coffee(float to_){ Cup&q=d(); way_({V2(POTS[pots[0]>0?0:1],92),V2(POUR.x+25,70)},false); until_([&]{return q.level>=to_||!held;}); g.release(px(pos)); }
	V2 body(){return cup-V2(0,tall(d())/2);}
	void one(){ // the next thing to do, without a mistake
		Cup&q=d();
		if(step=="old"){ way_({BREWER[pots[0]<=0?0:1]-V2(0,20),V2(44,80)}); wait(1); } else if(step=="filter") way_({FILTERS,BASKET}); else if(step=="grounds"){ way_({PACKS[0],BASKET}); wait(0.7f); } else if(step=="push") way_({BASKET,BASKET-V2(0,30)}); else if(step=="key") tap_(KEY.get_center());
		else if(step=="cup") way_({V2(RACK[q.hot][q.size],160),(q.hot?MIX:MAT)-V2(0,20)}); else if(step=="ice"){ if(ice_ok()) way_({body(),V2(246,90)}); else scoop(ICE[q.ice][0]); } else if(step=="soda") pour_soda(); else if(step.is({"away","out"})) way_({body(),V2(246,90)});
		else if(step=="lid") way_({V2(42+76*q.hot,28),cup-V2(0,tall(q))}); else if(step=="button"){ tap_(lid_button(DRINKS[q.kind].button)); wait(0.7f); } else if(step=="rack") way_({body(),CARRIER-V2(0,20)}); else if(step=="straw") way_({V2(204,28),CARRIER-V2(0,20)});
		else if(step=="mix"){ if(cream_ok()) way_({body(),POUR-V2(0,20)}); else { tap_((q.cream<COFFEES[q.kind].cream?CREAM:SUGAR).get_center()); wait(0.5f); } } else if(step=="wait") wait(0.5f); else if(step=="pour") pour_coffee(LINE);
		else if(step=="stir"){ V2 c=cup-V2(0,24); std::vector<V2> l={STICKS}; for(int i=0;i<9;i++) l.push_back(c+V2(i%2==0?-9:9,0)); way_(l); }
		else if(step=="carry") way_({place-V2(0,20),V2(250,150)}); else if(step=="serve") way_({place-V2(0,20),TRAY-V2(0,20)});
	}
	void make(const char*until="",int which=-1){ // plays one order, from where it is to the step named (of that drink), without a mistake
		for(int i=0;i<90;i++){ if(phase!="work"||(step==until&&(which<0||which==cur))) return; one(); wait(0.35f); } printf("stuck at %s\n",step.s); g.problems++; }
	bool start_at(const Order&order,const char*until="",int who=1){ g.go("drinks"); g.age=1; n=who; orders[who]=order; phase="ask"; advance(); slide=0; if(*until) make(until); slide=0; return (!*until||step==until)&&g.faults==0; }
	static Order order_(std::vector<Cup> list,bool brew=false,float a=600,float b=0){ Order o; o.ask="mixed"; o.drinks=list; o.brew=brew; o.pots[0]=a; o.pots[1]=b; return o; }
	void run(bool late=false){
		g.go("drinks"); wait(0.3f); for(size_t i=0;i<cards().size();i++){ wait(0.3f); g.tap(423,667); }
		for(int k=0;k<ORDERS;k++){ CHECK(phase=="ask"&&n==k); wait(0.5f); g.tap(256,600); CHECK(phase=="work"&&step==(now().brew?"old":"cup")); if(late&&k==2) wait(5.1f); make();
			CHECK(phase=="thanks"&&straws==colds()); for(auto&q:now().drinks) CHECK(q.lid&&q.level>=LOW); wait(0.2f); if(phase=="thanks"&&time>0.4f) g.tap(256,600); }
		CHECK(g.state=="finish");
	}
	void test()override{
		for(int i=0;i<3;i++){ run(); CHECK(g.final_score()==100); } run(true); CHECK(g.final_score()==100-HELP);
		for(int i=0;i<40;i++){ deal(); auto&o=orders; CHECK((int)o.size()==ORDERS&&o[0].ask=="lesson"&&o[0].brew); bool two=false,both=false; // what is dealt: both sides, a carrier with both, look-alikes with different buttons
			for(int k=0;k<ORDERS;k++){ int hot=0,ice=0; for(auto&q:o[k].drinks) (q.hot?hot:ice)++; if(k) two|=o[k].ask=="two"&&!hot; if(k) both|=hot&&ice; CHECK(o[k].ask=="two"||o[k].brew||maxf(o[k].pots[0],o[k].pots[1])>0); } CHECK(two&&both); }
		for(int k=0;k<6;k++) for(int s=0;s<3;s++){ CHECK(start_at(order_({cold(s,k,(s+k)%3)}))); make(); CHECK(phase=="thanks"&&clean&&g.faults==0); } // every drink, size, ice and coffee can be made without a mistake
		for(int k=0;k<4;k++) for(int s=0;s<3;s++){ CHECK(start_at(order_({warm(s,k)},s==1,0,s?300:900))); make(); CHECK(phase=="thanks"&&clean&&g.faults==0&&straws==0); }
		// Mistakes, each counted once in its step.
		CHECK(start_at(order_({warm(1,DOUBLE)},true,0,300))); tap_(BREWER[1]-V2(0,20)); tap_(BREWER[1]-V2(0,20)); CHECK(step=="old"&&g.faults==5); // the fresh pot
		make("filter"); tap_(PACKS[0]); CHECK(step=="filter"&&g.faults==9); make("grounds"); tap_(PACKS[1]); CHECK(step=="grounds"&&g.faults==14); // coffee before the filter, decaf
		make("cup"); CHECK(brewing>0); way_({V2(RACK[1][2],160),MIX}); CHECK(step=="cup"&&g.faults==19); make("mix"); way_({body(),POUR-V2(0,20)}); CHECK(step=="mix"&&cup==MIX&&g.faults==23); // nothing in it yet
		for(int i=0;i<3;i++){ tap_(CREAM.get_center()); wait(0.5f); } CHECK(d().cream==2&&g.faults==27); make("pour"); CHECK(brewing==0&&pots[0]>1700&&g.faults==27);
		pour_coffee(0.5f); CHECK(step=="pour"&&g.faults==27); pour_coffee(2); CHECK(step=="stir"&&d().level==LINE&&g.faults==31); // letting go early is no mistake, too full is
		way_({STICKS,cup-V2(9,24),cup-V2(-9,24)}); CHECK(step=="stir"&&d().stir>0&&g.faults==31); make("lid"); tap_(V2(42,28)); CHECK(step=="lid"&&g.faults==35); // the lid for cold drinks
		CHECK(start_at(order_({warm(0,BLACK_)},false,0,600),"pour")); tap_(V2(POTS[0],92)); CHECK(step=="pour"&&g.faults==5&&!held); make("out"); CHECK(step=="out"&&g.faults==5); // the old pot; black: nothing to stir
		CHECK(start_at(order_({cold(1,DIET,LIGHT_ICE)}),"ice")); way_({body(),V2(246,90)}); CHECK(step=="ice"&&cup==MAT&&g.faults==4); scoop(2); CHECK(step=="ice"&&ice_ok()&&g.faults==8); // without the ice, too much
		make("soda"); tap_(key(0).get_center()); CHECK(step=="soda"&&d().level==0&&g.faults==13); tap_(key(1).get_center()); wait(3); CHECK(step=="soda"&&!flowing&&d().level<LOW&&g.faults==17); // Coca-Cola instead of Diet Coke; nobody stops it
		make("button"); tap_(lid_button(0)); CHECK(step=="button"&&g.faults==20); make(); CHECK(phase=="thanks"&&!clean&&g.faults==20);
		CHECK(start_at(order_({cold(2,COLA,NO_ICE)}),"ice")); scoop(2); CHECK(d().cubes==0&&g.faults==4);
		CHECK(start_at(order_({cold(1,TEA,FULL_ICE)}),"soda")); g.press(px(key(4).get_center())); until_([this]{return d().level>=LINE;}); g.release(px(key(4).get_center())); CHECK(step=="away"&&g.faults==0); // holding the key down works as well
		CHECK(start_at(order_({warm(1,DOUBLE)},true,0,300),"",0)); tap_(BREWER[1]-V2(0,20)); CHECK(g.faults==0&&step=="old"); // and the lesson is free
	}
	void shots()override{ // a picture of every step, and of what moves in between
		g.go("drinks"); wait(0.3f); for(int i=0;i<3;i++){ page=i; g.shot("card"); } phase="ask"; time=1; g.shot("ask");
		for(int round=0;round<2;round++){
			start_at(round?order_({cold(2,SPRITE,LIGHT_ICE),warm(0,TRIPLE),warm(2,REGULAR)},false,0,700):order_({cold(1,COLA,FULL_ICE),warm(1,DOUBLE)},true,0,240),"",round); Step last=""; int which=-1;
			for(int i=0;i<90&&phase=="work";i++){ if(step!=last||cur!=which) g.shot(step.s); last=step; which=cur; Cup&q=d();
				if(step=="old"){ way_({BREWER[0]-V2(0,20),V2(44,80)}); wait(0.3f); g.shot("sink"); wait(1); }
				else if(step=="grounds"){ way_({PACKS[0],BASKET}); wait(0.3f); g.shot("bag"); wait(1); }
				else if(step=="cup"&&round){ way_({V2(RACK[q.hot][q.size],160),V2(150,130)},false); g.shot("cup_held"); g.release(px(pos)); one(); }
				else if(step=="ice"&&!ice_ok()){ way_({BIN.get_center(),MAT-V2(0,tall(q)+4)},false); until_([&]{return q.cubes>=ICE[q.ice][0]*0.6f;}); g.shot("scoop"); until_([&]{return q.cubes>=ICE[q.ice][0];}); g.release(px(pos)); g.shot("iced"); }
				else if(step=="soda"){ tap_(key(q.kind).get_center()); wait(q.level<0.1f?1.2f:0.2f); g.shot("flow"); until_([&]{return q.level>=LINE||q.level+q.foam>0.95f;}); tap_(key(q.kind).get_center()); g.shot("foam"); if(step=="soda") until_([&]{return q.foam<0.08f;}); }
				else if(step=="button"){ tap_(lid_button(DRINKS[q.kind].button)); wait(0.2f); g.shot("pressed"); wait(0.6f); }
				else if(step=="mix"&&!cream_ok()){ tap_((q.cream<COFFEES[q.kind].cream?CREAM:SUGAR).get_center()); wait(0.2f); g.shot("adding"); wait(0.4f); }
				else if(step=="pour"){ way_({V2(POTS[pots[0]>0?0:1],92),V2(POUR.x+25,70)},false); until_([&]{return q.level>0.5f;}); g.shot("pouring"); until_([&]{return q.level>=LINE;}); g.release(px(pos)); }
				else if(step=="stir"){ way_({STICKS,cup-V2(9,24),cup-V2(-9,24),cup-V2(9,24)},false); g.shot("stirring"); g.release(px(pos)); one(); }
				else if(step=="straw"){ way_({V2(204,28),V2(200,90)},false); g.shot("straw_held"); g.release(px(pos)); one(); }
				else one();
				wait(0.35f); }
			wait(1.2f); g.shot("thanks"); }
		n=0; start_at(order_({cold(0,TEA,FULL_ICE)}),"",1); g.tap(px(V2(110,160))); slide=0.14f; g.shot("slip");
	}
#endif
};
}
Activity*make_drinks(){return new Drinks;}
