// Apple Pies. Port of outputs/source/pies.gd: same names, same order, same rules. A lesson (baked), the fried pies, and the lunch shift.
#include "shift.h"
namespace {
constexpr int COOL=10,GOOD_FOR=180,FRY=300; constexpr float DRAIN=5; // minutes, minutes in the warmer, seconds
constexpr int bake(int k){return k==4?9:12;} // minutes for a tray
constexpr V2 SHEET(180,98),WIRE(68,108),CRATE(52,100),START(132,184),INSIDE(132,112),SKIP(4,6),FRYSKIP(215,3),DOOR(55,42),BASKET(66,122),FEET(29,82),BOX(174,83),COMING(206,112),VAT(161,128),LIFTED(168,112),SWITCH[2]={V2(48,168),V2(168,168)},BIN(36,158),NEWS(138,158),PLATE(222,158),TRASH(228,110),READY(190,168);
const struct { int many; V2 at; } KEYS[3]={{4,V2(132,22)},{8,V2(164,22)},{12,V2(196,22)}};
constexpr int MORNING=660,STICKERS[3]={720,840,1020}; // 11:00, when the pies of the lesson go into their cartons
// the lunch shift
constexpr float SPEED=3,QUICK=4,PATIENCE=30,BURN=21; constexpr int TEAM=870,TEAMS=6,AHEAD=80,SPARE=8; constexpr R2 FAST(212,142,44,44);
const std::vector<std::vector<const char*>> CARDS={{"Customer's Expectations","Hot, with a crisp crust","Never past its time","No waiting in line"},{"Baked Pies","Leave gaps on the tray","Cool for 10 minutes","Good for 3 hours"},{"Bake Ahead","4 pies take 9 minutes","8 pies take 12 minutes","Oldest good pie first"}};
const char*asks(int k){ return k==0?"Two apple pies, please!":k==2?"Two fried apple pies, please! Like the old days.":k==3?"Three fried apple pies, please! Like the old days.":"I need 6 pies for my team at 2:30!"; }
const char*tell(const Step&s){ static const char*const T[][2]={{"lay","Put a frozen pie in each corner, to hold the paper down"},{"go","Slide the tray to the right"},{"in","Push the tray up into the oven"},{"key","Tap the button for 4 pies"},
	{"fast","Tap Fast Forward"},{"alarm","The bell! Tap the oven door"},{"out","Pull the tray out and slide it to the right"},{"fold","The pies have to cool. Tap the cartons to fold them"},
	{"cool","Let the pies cool..."},{"box","Slide each pie into a carton"},{"stamp","It is 11:00 and pies are good for 3 hours. Which sticker?"},{"away","Slide the cartons to the right"},
	{"stock","Put the new pies at the back, on the right"},{"old","This pie is past its time. Drag it into the bin"},{"take","Take the oldest pies first. Read the stickers"},{"serve","Put it on the tray"},
	{"fill","Drag the pies for this order into the basket"},{"send","Slide the basket left to the frier"},{"lower","Lower the basket into the oil"},{"switch","Tap the switch below the vat"},{"ring","Tap the flashing switch"},
	{"lift","Press the basket to lift it, and keep holding"},{"back","Slide the basket to the right"},{"sleeve","Tap the paper sleeves to open them"},{"slip","Careful, hot! Slide each pie into a sleeve"}}; for(auto&t:T) if(s==t[0]) return t[1]; return ""; }
const char*const BRIEF[4]={"Pick a tray, 4 or 8 pies, and it goes into the oven","Tap the oven when it rings. When the tray has cooled, tap it to fill the cartons","Tap a pie to serve it. Pies past their time go into the bin","The clock runs fast! The list shows who is coming. Bake ahead"};
const char*chore(const Step&s){ return s=="give"?"A customer is waiting. Tap the oldest good pie":s=="oven"?"The oven is ringing. Take the pies out":s=="pack"?"These have cooled. Tap the tray":s=="old"?"A pie is past its time. Drag it into the bin":s=="bake"?"Bake some more. Look at the list":nullptr; } // DUTY on the PC
const char*const OOPS[16]={"Leave a gap between the pies","The button says how many pies are on the tray","Let them cool first","Pies are good for 3 hours","New pies go behind the old ones","That pie is still good","That pie is past its time","The older one goes first","Check the order","That is the vat for fish","Let it drain for 5 seconds","The pies are burnt!","A customer left without a pie","The team had to wait","Old pies were left in the warmer","Too many pies were left over"};
const char*const TALK[7]={"The oven is full","They are still baking","There is no room on the rack","The warmer is full","Nobody is waiting yet","Before 1992 the pies were fried!","Tap a tray of pies first"};

struct Guest { int at=0,want=0,who=0; float left=0; int got=0; };
struct Order { const char*kind; int many; std::vector<Guest> plan; };
struct Tray { int n=0; float left=0,over=0; bool is_empty()const{return n==0;} }; // in the oven or on the rack
struct Hop { const char*name; V2 from,to; float at; }; // a thing that hops over
typedef std::array<int,6> Lane; typedef std::array<int,10> Warm;

struct Pies : Shift {
	std::vector<Order> orders;
	std::array<bool,4> laid{}; // corners with a pie
	V2 place; // what is moved as a whole
	float left=0,cooling=0; // seconds on the timer
	std::vector<int> folded; // cartons: 0 flat, 1 open, 2 with a pie
	std::array<bool,4> gone{}; // pies that left the rack
	int carrying=-1; float away=0; // how far the cartons were moved
	bool stuck=false; // the stickers are on
	Lane lane{}; // times on the cartons in the warmer, 0 is an empty place
	int taken=0; float drained=0; int full=0; // pies in the basket
	std::vector<Hop> fly; int clip=0; // page of the explanation
	float t=0; // minutes
	Tray oven,rack[2]; Warm warm{}; std::vector<Guest> queue,plan; bool quick=false; int served=0,lost=0;

	Order&now(){return orders[n];}
	void deal()override{
		std::vector<int> wants={1,1,2,2,2,3},who={1,2,3,4,5}; shuffle(wants); shuffle(who); std::vector<Guest> list;
		for(int i=0;i<6;i++) list.push_back({675+i*28+randi_range(-3,3),wants[i],who[i%5]});
		list.push_back({TEAM,TEAMS,0}); orders={{"baked",2,{}},{"fried",randi_range(2,3),{}},{"shift",TEAMS,list}};
	}
	Str title()override{return "Apple Pies";} void icon(V2 at)override{g.draw_texture(g.picture("r_icon_pies"),at);} const std::vector<std::vector<const char*>>&cards()override{return CARDS;}
	int many(){return now().many;} bool fried(){return !strcmp(now().kind,"fried");}
	Str ask()override{ if(phase=="work"&&fried()) return help(); return asks(!strcmp(now().kind,"baked")?0:many()); } // the frier is new, so the trainer explains it for nothing; only the ring costs points
	void good()override{ Shift::good(); g.ttl=0; } // an old remark does not stay into the next step
	void begin()override{
		laid={}; folded.clear(); gone={}; carrying=-1; away=0; stuck=false; taken=0; drained=0; full=0; fly.clear(); left=0; cooling=0; lane={MORNING-5,750,0,0,0,0};
		if(!strcmp(now().kind,"baked")){ scene="lay"; to("lay"); }
		else if(fried()){ scene="bench"; to("fill"); g.message(TALK[5]); }
		else { open_shift(); scene="board"; to("brief"); }
	}
	void open_shift(){ clip=0; t=MORNING; oven=Tray(); rack[0]=rack[1]=Tray(); warm={680,700,735,735,770,0,0,0,0,0}; queue.clear(); plan=now().plan; quick=false; served=lost=0; }
	static Str hour(float v){ int m=(int)v; return f_("%d:%02d",(m/60+11)%12+1,m%60); }
	template<class L> static int find(const L&l,int v){ for(size_t i=0;i<l.size();i++) if(l[i]==v) return i; return -1; }

	// --- places
	static V2 corner(int i){return V2(i%2==0?-32:32,i<2?-36:36);} static V2 cart(int i){return V2(210,52+34*i);} static V2 shelf(int i){return V2(28+40*i,76);} static V2 label(int i){return V2(68,70+38*i);}
	static V2 slot(int i){return V2(24+38.6f*(i%5),i<5?95:122);} static V2 spot(int i){return V2(204,i==0?36:73);} static V2 stand(int i){return V2(22+70*i,162);} // spot: a tray on the rack
	int count(){return fried()?many():4;} bool near_(V2 at,float x,float y){return fabsf(pos.x-at.x)<=x&&fabsf(pos.y-at.y)<=y;}
	void hop(const char*name,V2 from,V2 to_){fly.push_back({name,from,to_,clock});}
	void hold(V2 at){ held=true; grip=at-pos; item=at; place=at; g.bell(99); }

	// --- touches
	void touch(V2 p)override{
		if(step=="lay"){ if(near_(CRATE,50,58)) hold(p); }
		else if(step=="go"){ if(near_(SHEET,72,68)) hold(SHEET); }
		else if(step=="in"){ if(near_(START-V2(0,16),62,34)) hold(START); }
		else if(step=="key"){ for(auto&k:KEYS) if(near_(k.at,16,20)){ if(k.many!=4){ slip(4,OOPS[1]); return; } g.bell(0x0f); good(); left=bake(4)*60; to("fast"); return; } }
		else if(step=="fast"){ if(R2((fried()?FRYSKIP:SKIP)-V2(8,8),V2(54,54)).has_point(p)){ g.bell(0x2c); good(); to("clock"); return; } }
		else if(step=="alarm"){ if(near_(V2(132,82),86,82)){ g.hush(); g.bell(0x3f); good(); to("out"); return; } }
		else if(step=="out"){ if(near_(INSIDE-V2(0,14),70,36)) hold(INSIDE); }
		else if(step=="fold"){ held=true; fold(); if(near_(WIRE,64,62)&&!fried()) slip(3,OOPS[2]); return; }
		else if(step=="cool"){ if(near_(WIRE,64,62)) slip(3,OOPS[2]); return; }
		else if(step=="box"){ for(int i=0;i<count();i++) if(!gone[i]&&near_(WIRE+corner(i),32,28)){ carrying=i; hold(WIRE+corner(i)); return; } }
		else if(step=="stamp"){ for(int i=0;i<3;i++) if(near_(label(i),56,19)){ if(STICKERS[i]!=MORNING+GOOD_FOR){ slip(5,OOPS[3]); return; } stuck=true; g.bell(0x6b); good(); animate(0.6f,[this]{ to("away"); }); return; } }
		else if(step=="away"){ if(p.x>150) hold(p); }
		else if(step=="stock"){ if(near_(NEWS,64,36)) hold(NEWS); }
		else if(step.is({"old","take"})){ for(int i=0;i<6;i++) if(lane[i]>0&&near_(shelf(i),20,34)){ carrying=i; hold(shelf(i)); return; } }
		else if(step=="serve"){ if(near_(place-V2(0,16),56,38)) hold(place); }
		else if(step.is({"fill","send"})){ if(near_(BOX,42,46)){ if(full<3){ carrying=0; hold(p); } return; } if(near_(BASKET-V2(0,40),36,54)){ carrying=-1; hold(BASKET); } }
		else if(step=="lower"){ if(near_(COMING-V2(0,40),36,54)) hold(COMING); }
		else if(step.is({"switch","ring"})){
			if(near_(SWITCH[0],34,18)){ slip(5,OOPS[9]); return; }
			if(near_(SWITCH[1],38,18)){ g.hush(); good(); g.bell(0x0f); if(step=="switch"){ left=FRY; to("fast"); } else to("lift"); return; } }
		else if(step=="lift"){ if(near_(VAT-V2(0,8),36,30)){ hold(LIFTED); drained=0; g.bell(0x2c); } }
		else if(step=="back"){ if(near_(LIFTED-V2(0,40),36,54)) hold(LIFTED); }
		else if(step=="brief"){ clip++; g.bell(1); if(clip==4){ g.ttl=0; to("shift"); } return; }
		else if(step=="shift"){ on_board(p); return; }
		if(!held&&busy<=0) quiet+=1;
	}
	void fold(){
		for(int i=0;i<count();i++) if(folded[i]==0&&near_(cart(i),38,17)){ folded[i]=1; quiet=0; g.bell(0x47); }
		if(find(folded,0)<0){ held=false; good(); to(fried()?"box":"cool"); }
	}
	void drag()override{
		if(step.is({"lay","box","old","take","shift"})) item=pos;
		else if(step.is({"fill","send"})){ if(carrying==0) item=pos; else { follow(BASKET.y); place=item; if(out(false)) send(); } }
		else if(step=="go"){ follow(); place=V2(maxf(item.x,SHEET.x-12),SHEET.y); if(out(true)) to("in","oven",1); }
		else if(step=="in"){ follow(START.y); place=item; if(fabsf(place.x-INSIDE.x)<44&&place.y<INSIDE.y+14){ g.bell(0x6d); good(); to("key"); } }
		else if(step=="out"){ follow(); place=V2(item.x,clampf(item.y,INSIDE.y,START.y)); if(out(true)){ g.bell(0x13); good(); packing(); } }
		else if(step=="fold") fold();
		else if(step=="away"){ away=maxf(0,pos.x+grip.x-item.x); if(away>30){ if(fried()){ place=READY; to("serve","counter",1); } else to("stock","warmer",1); } }
		else if(step=="stock"){ follow(); place=item; if(place.y<118){
			if(place.x<96){ place=NEWS; held=false; slip(4,OOPS[4]); return; }
			for(int i=0;i<4;i++) lane[2+i]=MORNING+GOOD_FOR; g.bell(0x6d); good(); to("old"); } }
		else if(step=="lower"){ follow(); place=V2(item.x,minf(item.y,VAT.y+6)); if(fabsf(place.x-VAT.x)<34&&place.y>VAT.y-3&&place.x<206){ g.bell(0x2b); good(); to("switch"); } }
		else if(step=="lift"){ follow(); place=V2(clampf(item.x,146,200),clampf(item.y,90,114)); }
		else if(step=="back"){ follow(); place=V2(maxf(item.x,150),minf(item.y,114)); if(out(true)) packing(); }
		else if(step=="serve"){ follow(); place=item; if(fabsf(place.x-TRAY.x)<32&&fabsf(place.y-TRAY.y)<34){ g.bell(106); serve(); } }
	}
	void packing(){ folded.assign(count(),0); gone={}; cooling=fried()?0:COOL*60; away=0; to("fold","pack",1); }
	void send(){ held=false; if(full!=many()){ place=BASKET; slip(5,OOPS[8]); return; } g.bell(0x29); good(); to("lower","frier",-1); }
	void let_go()override{
		if(step=="lay"){ V2 d=pos-SHEET; if(fabsf(d.x)<72&&fabsf(d.y)<70){ int i=(d.x>0?1:0)+(d.y>0?2:0); if(laid[i]){ slip(3,OOPS[0]); return; } laid[i]=true; quiet=0; g.bell(0x27); if(find(laid,false)<0){ good(); to("go"); } } }
		else if(step=="box"){ int i=find(folded,1); gone[carrying]=true; folded[i]=2; hop(fried()?"fried":"done",item,cart(i)); carrying=-1; quiet=0; g.bell(0x45); if(find(folded,1)<0){ good(); to(fried()?"away":"stamp"); } }
		else if(step=="old"){ int i=carrying; carrying=-1; if(lane[i]>MORNING){ if(near_(BIN,40,40)) slip(3,OOPS[5]); } else if(near_(BIN,40,44)){ lane[i]=0; g.bell(0x1c); good(); to("take"); } }
		else if(step=="take"){
			int i=carrying; carrying=-1; if(near_(BIN,30,30)){ slip(3,OOPS[5]); return; } for(int k=0;k<i;k++) if(lane[k]>0){ slip(3,OOPS[7]); return; }
			hop("box_up",item,PLATE+V2(8*taken,0)); lane[i]=0; taken++; quiet=0; g.ttl=0; g.bell(105); if(taken==many()){ good(); animate(0.5f,[this]{ place=READY; to("serve","counter",1); }); } }
		else if(step.is({"fill","send"})){
			if(carrying==0){ carrying=-1; if(fabsf(pos.x-BASKET.x)<52&&pos.y<150){ full++; quiet=0; g.bell(0x2a); } }
			else if(item.distance_to(BASKET)<8&&full>0){ full--; quiet=0; g.bell(99); } // a tap takes one back
			place=BASKET; }
		else if(step=="stock") place=NEWS; else if(step=="away") away=0; else if(step=="lower") place=COMING; else if(step=="back") place=LIFTED;
		else if(step=="lift"){ g.bell(0x2b); slip(3,OOPS[10]); drained=0; } else if(step=="serve") place=READY; else if(step=="shift") drop();
	}
	bool working(float dt)override{
		fly.erase(std::remove_if(fly.begin(),fly.end(),[this](const Hop&q){return clock-q.at>=0.3f;}),fly.end());
		if(step=="clock"){ left=maxf(0,left-dt*(fried()?110:200)); if(left<=0){ g.bell(0x11); to(fried()?"ring":"alarm"); } return true; }
		if(step=="fold") cooling=maxf(0,cooling-dt*120);
		else if(step=="cool"){ cooling=maxf(0,cooling-dt*400); if(cooling<=0){ good(); to("box"); } return true; }
		else if(step=="lift"){ if(held){ float before=drained; drained+=dt;
			if(drained>=DRAIN){ V2 where=place,hand=grip; good(); to("back"); held=true; place=where; grip=hand; } // the same finger can go on
			else if((int)(before*2)!=(int)(drained*2)) g.bell(noises::DRIP); } }
		else if(step=="brief"){ g.note=BRIEF[clip]; g.ttl=0.5f; return true; }
		else if(step=="shift"){ run_clock(dt*SPEED*(quick?QUICK:1)); return held||duty()==""; }
		return held;
	}

	// --- the lunch shift
	bool fresh(int i){return warm[i]>t;} bool done_(){return !oven.is_empty()&&oven.left<=0;} bool burnt(){return done_()&&oven.over>=BURN;}
	int spare_shelf(){return rack[0].is_empty()?0:rack[1].is_empty()?1:-1;} int ready(){ for(int i=0;i<2;i++) if(!rack[i].is_empty()&&rack[i].left<=0) return i; return -1; } // a tray that has cooled
	int oldest(bool expired=false){ int best=-1; for(int i=0;i<10;i++) if(warm[i]>0&&fresh(i)!=expired&&(best<0||warm[i]<warm[best])) best=i; return best; }
	void run_clock(float m){
		float was=t; t+=m; for(int v:warm) if(v>was&&v<=t) quick=false;
		if(!oven.is_empty()){
			if(oven.left>0){ oven.left-=m; if(oven.left<=0){ g.bell(0x11); quick=false; } }
			else { float before=oven.over; oven.over+=m; if(before<BURN&&oven.over>=BURN){ g.hush(); slip(5,OOPS[11]); } } }
		for(auto&r:rack) if(!r.is_empty()&&r.left>0){ r.left-=m; if(r.left<=0){ g.bell(0x6b); quick=false; } }
		while(!plan.empty()&&plan[0].at<=t){ Guest c=plan[0]; plan.erase(plan.begin()); c.left=PATIENCE; c.got=0; queue.push_back(c); g.bell(0x32); quick=false; }
		for(size_t i=0;i<queue.size();){ Guest&c=queue[i]; c.left-=m; if(c.left>0){ i++; continue; }
			if(c.who==0){ if(!in(Str(OOPS[13]),charged)) slip(5,OOPS[13]); i++; continue; }
			queue.erase(queue.begin()+i); lost++; clean=false; g.fault(5); g.bell(3); g.message(OOPS[12]); } // every one counts
	}
	int need(){ // Pies that will be missing before long, if every one in stock goes to the next customer it is still good for.
		int stock[48],k=0,first=0,now_=(int)(t*64); auto add=[&](int until,int many_){ while(many_-->0&&k<48) stock[k++]=until; }; // times in 64ths of a minute
		for(int i=0;i<10;i++) if(fresh(i)) add(warm[i]*64,1);
		for(auto&r:rack) add(now_+(int)(maxf(0,r.left)*64)+GOOD_FOR*64,r.n);
		if(!oven.is_empty()&&!burnt()) add(now_+(int)(maxf(0,oven.left)*64)+(COOL+GOOD_FOR)*64,oven.n);
		std::sort(stock,stock+k); int missing=0;
		for(auto*l:{&queue,&plan}) for(auto&c:*l){ int at=maxi(now_,c.at*64); if(at>now_+AHEAD*64) return missing;
			for(int i=c.got;i<c.want;i++){ while(first<k&&stock[first]<=at) first++; if(first==k) missing++; else first++; } }
		return missing;
	}
	Step duty(){ // What should be done now, the most urgent first.
		if(!queue.empty()&&oldest()>=0) return "give"; if(done_()&&(burnt()||spare_shelf()>=0)) return "oven"; if(ready()>=0&&find(warm,0)>=0) return "pack"; if(oldest(true)>=0) return "old"; if(oven.is_empty()&&need()>0) return "bake"; return "";
	}
	void on_board(V2 p){
		if(FAST.has_point(p)){ quick=!quick; g.bell(0x2c); }
		else if(p.y<78&&p.x<60){ if(!oven.is_empty()){ g.message(TALK[0]); return; } int k=p.y<39?8:4; oven=Tray{k,(float)bake(k),0}; quiet=0; g.bell(0x6d); }
		else if(p.y<78&&p.x<154){
			if(oven.is_empty()) g.message(TALK[6]); else if(!done_()) g.message(TALK[1]); else if(burnt()){ oven=Tray(); quiet=0; g.bell(0x1c); } else if(spare_shelf()<0) g.message(TALK[2]);
			else { g.hush(); rack[spare_shelf()]=Tray{oven.n,(float)COOL,0}; oven=Tray(); quiet=0; g.bell(0x13); } }
		else if(p.y<78){
			int i=p.y<39?0:1; Tray&r=rack[i]; if(r.is_empty()) return; if(r.left>0){ slip(3,OOPS[2]); return; } if(find(warm,0)<0){ g.message(TALK[3]); return; }
			while(r.n>0&&find(warm,0)>=0){ int k=find(warm,0); warm[k]=(int)t+GOOD_FOR; r.n--; hop("box_mini",spot(i)-V2(0,14),slot(k)); }
			if(r.n==0) r=Tray(); quiet=0; g.bell(0x47); }
		else if(p.y<141&&p.x<202){ int i=clampi((int)((p.x-4)/38.6f),0,4)+(p.y>=109?5:0); if(warm[i]>0){ carrying=i; hold(p); } }
	}
	void drop(){
		int i=carrying; carrying=-1; if(i<0||warm[i]==0) return; bool tapped=slot(i).distance_to(pos)<24;
		if(!tapped&&pos.y<141){ if(pos.x>198&&pos.y>70){ if(fresh(i)) slip(3,OOPS[5]); else { warm[i]=0; quiet=0; g.bell(0x1c); } } return; } // the bin
		if(!fresh(i)){ slip(6,OOPS[6]); return; } if(queue.empty()){ g.message(TALK[4]); return; }
		int k=tapped?0:clampi((int)(pos.x/70),0,(int)queue.size()-1); Guest&c=queue[k]; hop("box_mini",tapped?slot(i):pos,stand(k)); warm[i]=0; c.got++; quiet=0; g.bell(105); if(c.got<c.want) return;
		int who=c.who; queue.erase(queue.begin()+k); served++; good(); if(who==0) close_shift();
	}
	void close_shift(){
		g.hush(); int over=0,old_=0; for(int i=0;i<10;i++) if(warm[i]>0){ if(fresh(i)) over++; else old_++; } over+=rack[0].n+rack[1].n+oven.n;
		if(old_>0) slip(4,OOPS[14]); else if(over>SPARE) slip(3,OOPS[15]); place=READY; to("serve","counter",1);
	}

	// --- help
	Str help()override{
		if(step=="clock") return tell("fast"); if(step=="brief") return BRIEF[clip]; if(step=="shift"){ const char*s=chore(duty()); return s?Str(s):ask(); }
		if(step=="fold") return tell(fried()?"sleeve":"fold"); if(step=="box") return tell(fried()?"slip":"box"); if(step=="fill") return tell(full==many()?"send":"fill"); return tell(step);
	}
	bool goal(V2&at)override{
		bool first=fmodf(time,3)<1.5f; float f=fmodf(time,1.5f)/1.5f;
		if(step=="lay") at=first?CRATE:SHEET+corner(find(laid,false)); else if(step=="go") at=SHEET+V2(50*f,0); else if(step=="in") at=first?START-V2(0,14):INSIDE-V2(0,14); else if(step=="key") at=KEYS[0].at;
		else if(step=="fast") at=(fried()?FRYSKIP:SKIP)+V2(18,18); else if(step=="alarm") at=V2(132,92); else if(step=="out") at=INSIDE+V2(90*f,-14); else if(step=="fold") at=cart(find(folded,0));
		else if(step=="box"){ for(int i=0;i<count();i++) if(!gone[i]){ at=first?WIRE+corner(i):cart(find(folded,1)); return true; } return false; }
		else if(step=="stamp") at=label(1)+V2(36,0); else if(step=="away") at=cart(1)+V2(30*f,0); else if(step=="stock") at=first?NEWS:shelf(3)+V2(20,0); else if(step=="old") at=first?shelf(0)+V2(0,14):BIN;
		else if(step=="take"){ for(int i=0;i<6;i++) if(lane[i]>0){ at=shelf(i)+V2(0,14); return true; } return false; }
		else if(step=="serve") at=first?place-V2(0,16):TRAY; else if(step=="fill") at=full==many()?BASKET-V2(50*f,40):full>many()?BASKET-V2(0,40):first?BOX:BASKET-V2(0,30);
		else if(step=="lower") at=first?COMING-V2(0,40):VAT-V2(0,6); else if(step.is({"switch","ring"})) at=SWITCH[1]; else if(step=="lift") at=VAT-V2(0,6); else if(step=="back") at=LIFTED+V2(50*f,-40);
		else if(step=="shift"){ Step d=duty(); if(d=="give") at=slot(oldest())+V2(0,9); else if(d=="oven") at=V2(107,48); else if(d=="pack") at=spot(ready())-V2(0,14); else if(d=="old") at=first?slot(oldest(true))+V2(0,9):TRASH; else if(d=="bake") at=V2(30,need()>4?20:58); else return false; }
		else return false; return true;
	}
	Str status()override{
		if(step.is({"fold","cool"})) return fried()?Str():"Cooling   "+led(cooled()); if(step=="lift") return held?f_("Draining   %d",(int)ceilf(DRAIN-drained)):Str(); return step=="brief"?"Tap to go on":"";
	}
	float cooled(){ float k=step=="cool"?50:15; return ceilf(cooling/k)*k; } // DS: in steps of 15 or 50 seconds, 8 times a second, as each new time draws the whole upper screen again
	static Str led(float s){ int k=(int)ceilf(s); return f_("%d:%02d",k/60,k%60); }

	// --- drawing
	static Tex*art(const char*name){ char b[32]; snprintf(b,32,"r_pies_%s",name); return g.picture(b); }
	static Tex*art(const char*name,int k){ char b[32]; snprintf(b,32,"r_pies_%s%d",name,k); return g.picture(b); }
	static void mid(Tex*q,V2 at,float scale=1,Color tint=WHITE){ V2 s=q->get_size()*scale; g.draw_texture_rect(q,R2((at*2+V2(0,384)-s/2).round(),s),tint); }
	static void mid(const char*name,V2 at){mid(art(name),at);} static void low(Tex*q,V2 at,float scale=1){mid(q,V2(at.x,at.y-q->get_height()*scale/4),scale);}
	static void basket(Tex*q,V2 at){g.draw_texture(q,V2(roundf(at.x-FEET.x)*2,384+roundf(at.y-FEET.y)*2));}
	static R2 box(float x,float y,float w,float h){return R2(x*2,384+y*2,w*2,h*2);}
	void green(const Str&s,R2 r,int size=30,bool on=true){say(s,r,size,on?Color("6cff5c"):Color("1c4018"),1,'c',round_font());}
	void sticker(int m,V2 at,float w,float h,int size){ dot(at.x-w/2,at.y-h/2,w,h,BLACK); dot(at.x-w/2+1,at.y-h/2+1,w-2,h-2,WHITE); say(hour(m),box(roundf(at.x-w/2)+1,roundf(at.y-h/2)+1,w-2,h-2),size,INK); } // the time on a carton
	void ground(const char*st,float x)override{
		const char*name=st; if(!strcmp(st,"oven")) name=step.is({"in","out"})?"oven_open":"oven"; if(!strcmp(st,"frier")&&(step.is({"switch","fast","clock","ring"})||(step=="lift"&&!held))) name="frying"; if(!quick_ground(name)) g.draw_texture(art(name),V2(x*2,384));
	}
	// DS: painting the ground takes 15 of the 33 ms there are for a picture. So it is kept with its colours and copied straight into the lower screen.
	// draw() can run a second time for the upper screen; only the first run after process() may do this.
	Image back; const char*back_of=""; bool lower=false,baked=false;
	void process(float dt)override{ lower=true; Shift::process(dt); }
	void draw()override{ baked=false; Shift::draw(); lower=false; }
	bool quick_ground(const char*name){
#if defined(PC)||defined(AUTOTEST)
		return false;
#endif
		if(!lower||slide>0) return false;
		const char*key=!strcmp(name,"pack")&&fried()?"pack fried":name;
		if(strcmp(back_of,key)){ back.copy(art(name)); if(!strcmp(name,"pack")){ back.blend(art("wire"),4,46); if(!fried()) back.blend(art("sheet"),4,46); } back_of=key; } // 4, 46: the corner of both, at WIRE
		memcpy(screen_low,back.direct,256*192*2); baked=true; return true;
	}
	void props(float x)override{
		g.draw_set_transform(); V2 o(roundf(x),0);
		if(scene=="lay") at_lay(o); else if(scene=="oven") at_oven(o); else if(scene=="pack") at_pack(o); else if(scene=="warmer") at_warmer(o); else if(scene=="bench") at_bench(o); else if(scene=="frier") at_frier(o); else if(scene=="board") at_board(o); else if(scene=="counter") parcel(place+o);
		for(auto&q:fly){ float f=clampf((clock-q.at)/0.28f,0,1); if(f<1) mid(q.name,q.from.lerp(q.to,f)-V2(0,18*sinf(f*PI_))); }
	}
	void at_lay(V2 o){
		V2 at=(step=="go"&&held?place:SHEET)+o; mid("sheet",at);
		for(int i=0;i<4;i++){ if(laid[i]) mid("raw",at+corner(i)); else if(step=="lay") g.draw_rect(box(at.x+corner(i).x-26,at.y+corner(i).y-14,52,28),Color(PINK,0.55f),false,2); }
		if(step=="lay"&&held) mid("raw",item);
	}
	void at_oven(V2 o){
		bool closed=step.is({"key","fast","clock","alarm"}); V2 at=(step.is({"in","out"})&&held?place:step=="in"?START:INSIDE)+o; low(art(step.is({"in","key","fast"})||(step=="clock"&&left>bake(4)*30)?"pan_raw4":"pan_done4"),at);
		if(closed){ pic("r_pies_door",DOOR.x+o.x,DOOR.y); if(step!="key") green(led(left),box(o.x+54,10,55,25),34,step!="alarm"||fmodf(clock,0.6f)<0.4f); }
		for(auto&k:KEYS){ V2 c=k.at+o; bool on=k.many==4&&step.is({"fast","clock","alarm"}); dot(c.x-15,c.y-13,30,26,BLACK); dot(c.x-14,c.y-12,28,24,on?Color("ffc828"):WHITE); say(f_("%d",k.many),box(c.x-14,c.y-12,28,24),30,INK,1,'c',round_font()); }
		if(step.is({"fast","clock"})) pic(step=="clock"?"r_skip_on":"r_skip",o.x+SKIP.x,SKIP.y);
	}
	void at_pack(V2 o){
		const char*hot=fried()?"fried":"done"; if(!baked){ mid("wire",WIRE+o); if(!fried()) mid("sheet",WIRE+o); }
		if(step=="stamp"&&busy<=0) for(int i=0;i<3;i++) sticker(STICKERS[i],label(i)+o,92,32,34);
		for(int i=0;i<count();i++) if(!gone[i]&&!(held&&carrying==i)) mid(hot,WIRE+corner(i)+o);
		if(cooling>0){ for(int i=0;i<6;i++){ float f=fmodf(clock*0.7f+i*0.31f,1); g.draw_circle((WIRE+o+V2((i*37)%100-50+3*sinf(clock*3+i),(i*23)%70-30-22*f))*2+V2(0,384),5+6*f,Color(1,1,1,0.55f*(1-f)*minf(1,cooling/150))); } // steam
			dot(o.x+6,3,60,20,BLACK); green(led(cooled()),box(o.x+6,3,60,20)); }
		static const char*const SLEEVE[3]={"sleeve_flat","sleeve_open","sleeve_shut"},*const CARTON[3]={"box_flat","box_open","box_shut"};
		for(int i=0;i<(int)folded.size();i++){ V2 c=cart(i)+o+V2(away,0); mid((fried()?SLEEVE:CARTON)[folded[i]],c); if(stuck) sticker(MORNING+GOOD_FOR,c+V2(13,-3),30,13,19); }
		if(step=="box"&&held) mid(hot,item);
	}
	void at_warmer(V2 o){
		for(int i=0;i<6;i++) if(lane[i]>0&&!(held&&carrying==i)) upright(lane[i],shelf(i)+o);
		mid("bin",BIN+o);
		if(step=="stock"){ V2 at=(held?place:NEWS)+o; for(int i=0;i<4;i++) upright(MORNING+GOOD_FOR,at+V2(-51+34*i,0)); if(held||lesson()) g.draw_rect(box(o.x+90,48,158,56),Color(PINK,0.7f),false,3); } // where they go
		for(int i=0;i<taken;i++) mid("box_up",PLATE+o+V2(8*i,0));
		if(step.is({"old","take"})&&held&&carrying>=0) upright(lane[carrying],item);
	}
	void upright(int m,V2 at){ mid("box_up",at); sticker(m,at-V2(0,15),30,16,20); }
	void at_bench(V2 o){ mid("crate",BOX+o); V2 at=(held&&carrying!=0?place:BASKET)+o; basket(full==0?art("basket"):art("basket_fraw",full),at); if(held&&carrying==0) mid("fraw",item); }
	void at_frier(V2 o){
		for(int k=0;k<2;k++){ float x=o.x+(k?150:44); dot(x,54,62,15,BLACK); dot(x+1,55,60,13,k?Color("ffc828"):WHITE); say(k?"PIES":"FISH",box(x+1,55,60,13),22,INK); }
		if(step.is({"switch","fast","clock","ring"})||(step=="lift"&&!held)) g.draw_texture(art("bub",(int)(clock*8)%4),V2((126+o.x)*2,384+230));
		if(step.is({"fast","clock","ring"})){ dot(o.x+103,77,50,20,BLACK); green(led(left),box(o.x+103,77,50,18),30,step!="ring"||fmodf(clock,0.6f)<0.4f); }
		if((step=="ring"&&fmodf(clock,0.5f)<0.3f)||step.is({"fast","clock"})){ g.draw_rect(box(o.x+152,161,31,14),Color(1,0.2f,1,0.9f),false,6); if(step=="ring") g.draw_rect(box(o.x+154,164,27,8),WHITE); }
		if(step.is({"fast","clock"})) pic(step=="clock"?"r_skip_on":"r_skip",o.x+FRYSKIP.x,FRYSKIP.y);
		if(step=="lower") basket(art("basket_fraw",many()),(held?place:COMING)+o);
		if((step=="lift"&&held)||step=="back"){ V2 at=(held?place:LIFTED)+o; basket(art("basket_fried",many()),at);
			for(int i=0;i<5;i++){ float f=fmodf(clock*1.8f+i*0.37f,1); if(step=="lift"&&i<6*(1-drained/DRAIN)) dot(at.x-12+i*6,at.y-2+f*14,2,3,Color("ffb020")); } } // fewer and fewer drops
	}
	void at_board(V2 o){
		for(int k:{8,4}){ float y=k==8?2:39; mid(art("pan_raw",k),V2(30,y+24)+o,0.6f); say(k==8?"8":"4",box(o.x+4,y+1,30,17),28,INK,1,'c',round_font()); }
		if(!oven.is_empty()){
			mid(art(burnt()?"pan_burnt":oven.left<=4?"pan_done":"pan_raw",oven.n),V2(107,49)+o,0.8f); green(led(maxf(0,oven.left)*60),box(o.x+86,6,41,13),20,oven.left>0||fmodf(clock,0.6f)<0.35f);
			if(oven.left<=0) g.draw_rect(box(o.x+62,2,90,74),Color(PINK,0.4f+0.5f*fabsf(sinf(clock*6))),false,6);
			if(oven.over>BURN*0.4f) for(int i=0;i<4;i++){ float f=fmodf(clock*0.8f+i*0.27f,1); g.draw_circle((V2(85+i*15,40-24*f)+o)*2+V2(0,384),8+8*f,Color(0.2f,0.2f,0.2f,0.5f*(1-f))); } } // smoke
		for(int i=0;i<2;i++){ Tray&r=rack[i]; if(r.is_empty()) continue; low(art("pan_done",r.n>4&&r.n<8?4:r.n),spot(i)+o); // the warmer was full: some are still here
			if(r.left>0){ dot(o.x+226,spot(i).y-34,24,12,BLACK); green(led(r.left*60),box(o.x+226,spot(i).y-34,24,11),17); } else g.draw_rect(box(o.x+158,spot(i).y-33,92,33),Color(PINK,0.4f+0.5f*fabsf(sinf(clock*5))),false,4); }
		for(int i=0;i<10;i++) if(warm[i]>0&&!(held&&carrying==i)) little(warm[i],slot(i)+o);
		mid("bin_board",TRASH+o);
		for(int i=0;i<(int)queue.size();i++){ Guest&c=queue[i]; V2 at=stand(i)+o; mid(art("head",c.who),at-V2(0,1)); dot(at.x+19,144,30,21,BLACK); dot(at.x+20,145,28,19,WHITE); say(f_("%d",c.want-c.got),box(at.x+20,145,28,19),32,PINK,1,'c',round_font());
			dot(at.x+19,169,30,7,BLACK); if(c.who==0&&c.left<=0) continue; float f=clampf(c.left/PATIENCE,0,1); dot(at.x+20,170,roundf(28*f),5,f>0.5f?Color("48c040"):f>0.25f?Color("f0b020"):Color("e02828")); }
		pic(quick?"r_skip_on":"r_skip",o.x+FAST.position.x+4,FAST.position.y+3); if(held&&carrying>=0) little(warm[carrying],item);
		if(step=="brief"){ static const struct { int page; float x,y,w,h; } R[]={{0,0,0,60,78},{1,60,0,94,78},{1,154,0,101,78},{2,0,77,202,65},{2,203,79,52,62},{3,212,142,43,42}}; for(auto&r:R) if(r.page==clip) g.draw_rect(box(r.x,r.y,r.w,r.h),Color(PINK,0.55f+0.45f*sinf(clock*5)),false,7); }
	}
	void little(int m,V2 at){ mid("box_mini",at); sticker(m,at-V2(0,4),34,15,23); }
	void parcel(V2 at){
		int q=many(); const char*name=fried()?"sleeve_front":"box_front";
		if(q==TEAMS) for(int i=0;i<6;i++) low(art(name),at+V2((i%3-1)*33,-(1-i/3)*17+2),0.7f);
		else if(q==3){ low(art(name),at+V2(0,-20)); for(int i=0;i<2;i++) low(art(name),at+V2(-24+48*i,2)); }
		else for(int i=0;i<q;i++) low(art(name),at+V2(-24+48*i,0));
	}
	void carried(V2 at)override{parcel(at);}
	static void mid_px(Tex*q,V2 at,float scale=0.5f){ g.draw_texture_rect(q,R2((at-q->get_size()*scale/2).round(),q->get_size()*scale)); } // in the upper screen
	void ticket()override{
		if(step.is({"brief","shift"})){ // DS: with Fast Forward the clock shows every third minute, as each new time draws the whole upper screen again
			g.draw_rect(R2(292,102,206,44),BLACK); green(hour(quick?t-(int)t%3:t),R2(292,102,206,42),42); say("Coming up",R2(292,148,206,24),17,INK,1,'l'); float y=172;
			for(int i=0;i<4&&i<(int)plan.size();i++){ Guest&c=plan[i]; if(c.who==0) g.draw_rect(R2(288,y,214,26),Color("ffd8e8")); mid_px(art("head",c.who),V2(304,y+13),0.33f); say(hour(c.at),R2(322,y,60,26),20,INK,1,'l'); say(c.who==0?"Team":"",R2(388,y,52,26),18,PINK,1,'l'); mid_px(art("done"),V2(478,y+13),0.3f); say(f_("%d",c.want),R2(442,y,18,26),22,INK,1,'r'); y+=27; }
			return; }
		mid_px(art(fried()?"fried":"done"),V2(394,132),0.8f); say(f_("%d Apple Pies",many()),R2(292,160,206,36),24); say(fried()?"Fried":"Baked",R2(292,194,206,30),20,PINK);
	}

	// --- test (on the PC only)
#if defined(PC)||defined(AUTOTEST)
	static void tap_(V2 p){g.tap(px(p));}
	void act(const Step&what){ // Does one duty of the lunch shift.
		if(what=="give") tap_(slot(oldest())); else if(what=="oven") tap_(V2(107,48)); else if(what=="pack") tap_(spot(ready())-V2(0,14)); else if(what=="old") way_({slot(oldest(true)),TRASH}); else if(what=="bake") tap_(V2(30,need()>4?20:58)); else if(!quick) tap_(FAST.get_center());
	}
	void work_shift(float until=9999){ for(int i=0;i<3000;i++){ if(step!="shift"||t>=until) return; act(duty()); wait(0.05f); } printf("the shift does not end\n"); g.problems++; } // Plays the lunch shift the way help would.
	void one(){ // plays the step that is on
		V2 up(0,40);
		if(step=="lay") way_({CRATE,SHEET+corner(find(laid,false))}); else if(step=="go") way_({SHEET,V2(248,98)}); else if(step=="in") way_({START-V2(0,14),INSIDE-V2(0,14)}); else if(step=="key") tap_(KEYS[0].at); else if(step=="fast") tap_((fried()?FRYSKIP:SKIP)+V2(18,18)); else if(step=="clock") wait(3);
		else if(step=="alarm") tap_(V2(132,90)); else if(step=="out") way_({INSIDE-V2(0,14),V2(180,140),V2(250,150)}); else if(step=="fold") tap_(cart(find(folded,0))); else if(step=="cool") wait(1.6f);
		else if(step=="box"){ for(int i=0;i<count();i++) if(!gone[i]){ way_({WIRE+corner(i),cart(find(folded,1))}); return; } }
		else if(step=="stamp"){ tap_(label(1)); wait(0.7f); } else if(step=="away") way_({cart(1),cart(1)+V2(40,0)}); else if(step=="stock") way_({NEWS,V2(170,80)}); else if(step=="old") way_({shelf(0),BIN});
		else if(step=="take"){ for(int i=0;i<6;i++) if(lane[i]>0){ tap_(shelf(i)); break; } wait(0.55f); }
		else if(step=="serve") way_({place-V2(0,16),TRAY-V2(0,16)}); else if(step=="fill"){ if(full<many()) way_({BOX,BASKET-V2(0,30)}); else way_({BASKET-up,V2(12,80)}); }
		else if(step=="lower") way_({COMING-up,VAT-up+V2(0,4)}); else if(step.is({"switch","ring"})) tap_(SWITCH[1]);
		else if(step=="lift"){ way_({VAT-V2(0,6),VAT-V2(0,24)},false); wait(5.1f); g.move_pointer(px(V2(246,100))); g.release(px(V2(246,100))); }
		else if(step=="back") way_({LIFTED-up,V2(246,70)}); else if(step=="brief") tap_(V2(120,100)); else if(step=="shift") work_shift();
	}
	void make(const char*until=""){ // Plays one order, from where it is to the step named, without a mistake.
		for(int i=0;i<60;i++){ if(phase!="work"||step==until) return; Step a=step; auto l=laid; auto f=folded; int b=full,c=taken,d=clip; one(); wait(0.35f);
			if(phase=="work"&&step==a&&l==laid&&f==folded&&b==full&&c==taken&&d==clip){ printf("stuck at %s %s\n",step.s,now().kind); g.problems++; return; } }
	}
	void run(bool late){
		g.go("pies"); wait(0.3f); for(size_t i=0;i<CARDS.size();i++){ wait(0.3f); g.tap(423,667); }
		for(int k=0;k<ORDERS;k++){ CHECK(phase=="ask"&&n==k); wait(0.5f); g.tap(256,600); static const char*const FIRST[3]={"lay","fill","brief"}; CHECK(phase=="work"&&step==FIRST[k]); if(late&&k==1) wait(5.1f); make(); CHECK(phase=="thanks"); if(k==2) CHECK(lost==0&&served==7&&plan.empty()); wait(0.2f); if(phase=="thanks"&&time>0.4f) g.tap(256,600); }
		CHECK(g.state=="finish");
	}
	bool start_at(int who,const char*until,int q=0){ g.go("pies"); g.age=1; n=who; if(q>0) orders[who].many=q; phase="ask"; advance(); slide=0; make(until); slide=0; return step==until&&g.faults==0; }
	void test()override{
		g.activity="pies"; run(false); CHECK(g.final_score()==100); run(true); CHECK(g.final_score()==100-HELP); CHECK(hour(660)=="11:00"&&hour(720)=="12:00"&&hour(870)=="2:30");
		for(int i=0;i<30;i++){ deal(); auto&p=orders[2].plan; CHECK(p.size()==7&&p.back().at==TEAM&&p.back().want==TEAMS); for(int k=0;k<6;k++) CHECK(p[k+1].at-p[k].at>=20); } // what is dealt
		// the lesson: everything wrong, and free
		auto lying=[this]{ return std::count(laid.begin(),laid.end(),true); }; auto empty=[this]{ return std::count(warm.begin(),warm.end(),0); };
		CHECK(start_at(0,"lay")); way_({CRATE,SHEET+corner(0)}); way_({CRATE,SHEET+corner(0)+V2(8,8)}); CHECK(lying()==1&&step=="lay"&&g.note==OOPS[0]); way_({CRATE,V2(110,20)}); CHECK(lying()==1); // beside the tray: nothing happens
		make("key"); tap_(KEYS[1].at); CHECK(step=="key"); make("fold"); way_({WIRE,WIRE+V2(20,0)}); way_({cart(0),cart(3)}); CHECK(step=="cool"); // one stroke folds them all
		make("stamp"); tap_(label(0)); CHECK(step=="stamp"&&!stuck); make("stock"); way_({NEWS,V2(40,80)}); CHECK(step=="stock"&&lane[2]==0); // in front of the old ones
		make("old"); way_({shelf(1),BIN}); CHECK(step=="old"&&lane[1]>0); make("take"); tap_(shelf(4)); CHECK(taken==0); make(); CHECK(phase=="thanks"&&g.faults==0);
		// the fried pies
		for(int q:{2,3}){ CHECK(start_at(1,"serve",q)); make(); CHECK(phase=="thanks"&&clean&&g.faults==0); }
		CHECK(start_at(1,"fill",2)); way_({BASKET-V2(0,40),V2(12,80)}); CHECK(g.faults==5&&step=="fill"); // empty
		for(int i=0;i<3;i++) way_({BOX,BASKET-V2(0,30)}); CHECK(full==3); tap_(BASKET-V2(0,40)); CHECK(full==2); // one back
		make("switch"); tap_(SWITCH[0]); tap_(SWITCH[0]); CHECK(g.faults==10&&step=="switch"); // one mistake, counted once
		make("lift"); way_({VAT-V2(0,6),VAT-V2(0,24)},false); wait(2); g.release(px(pos)); CHECK(g.faults==13&&step=="lift"); make(); CHECK(phase=="thanks"&&g.faults==13&&!clean);
		// the lunch shift: always possible, with leftovers in bounds
		for(int i=0;i<6;i++) CHECK(start_at(2,"serve")&&lost==0&&clean);
		CHECK(start_at(2,"shift")); tap_(slot(0)); CHECK(warm[0]==680&&g.faults==0); way_({slot(4),TRASH}); CHECK(warm[4]==770&&g.faults==3); // nobody there; still good
		tap_(V2(30,58)); CHECK(oven.n==4); wait(3.2f); CHECK(done_()); tap_(V2(107,48)); CHECK(oven.is_empty()&&rack[0].n==4); tap_(spot(0)-V2(0,14)); CHECK(rack[0].n==4&&g.faults==6); // too hot
		wait(3.4f); tap_(spot(0)-V2(0,14)); CHECK(rack[0].is_empty()&&empty()==1&&warm[5]==(int)t+GOOD_FOR); CHECK(warm[0]<=t&&queue.size()==1); tap_(slot(0)); CHECK(g.faults==12&&warm[0]==680); // past its time
		int want=queue[0].want; for(int i=0;i<want;i++) way_({slot(oldest()),stand(0)}); CHECK(queue.empty()&&served==1); // dragging works too
		tap_(V2(30,20)); wait(4.2f+BURN/SPEED); CHECK(burnt()&&g.faults>=17); tap_(V2(107,48)); CHECK(oven.is_empty()); // 8 pies, forgotten in the oven
		CHECK(start_at(2,"shift")); wait(80); CHECK(lost==6&&g.faults==HELP+30+5&&step=="shift"&&queue.size()==1); work_shift(); CHECK(step=="serve"&&g.ttl>=0); // doing nothing: help once, six customers gone, the team waits
		CHECK(start_at(2,"shift")); for(int i=0;i<10;i++) warm[i]=i<7?900:0; rack[0]=Tray{8,0,0}; tap_(spot(0)-V2(0,14)); CHECK(rack[0].n==5&&empty()==0); // a full warmer keeps the rest on the rack
		struct End { Warm w; Tray r; int cost; }; for(auto&k:{End{{900,900,900,900,900,900,680},{},4},End{{900,900,900,900,900,900},{8,0,0},0},End{{900,900,900,900,900,900,900},{8,0,0},3}}){ // what is left when the team goes
			CHECK(start_at(2,"shift")); t=TEAM+1; warm=k.w; rack[0]=k.r; queue={{TEAM,TEAMS,0,PATIENCE,0}}; plan.clear(); for(int i=0;i<TEAMS;i++) tap_(slot(oldest())); CHECK(step=="serve"&&g.faults==k.cost&&clean==(k.cost==0)); }
	}
	void order_shots(){ Step last=""; for(int i=0;i<60&&phase=="work";i++){ if(step!=last){ time=0; g.shot(step.s); }
		if(step!=last&&step=="lay"){ way_({CRATE,V2(130,70)},false); g.shot("lay_held"); g.release(px(CRATE)); } if(step!=last&&step=="clock"){ wait(1.2f); g.shot("clock_half"); } if(step!=last&&step=="fold"){ tap_(cart(0)); g.shot("fold_one"); }
		if(step!=last&&step=="box"){ way_({WIRE+corner(0),V2(140,80)},false); g.shot("box_held"); g.release(px(cart(0))); wait(0.14f); g.shot("box_hop"); } if(step!=last&&step=="lift"){ way_({VAT-V2(0,6),VAT-V2(0,24)},false); wait(1); g.shot("lift_held"); wait(4.1f); g.shot("back"); g.release(px(VAT-V2(0,24))); }
		if(step=="shift") return; last=step; one(); if(slide>0){ wait(0.12f); g.shot("slide"); } wait(0.35f); } }
	void shots()override{ // a picture of every step
		g.go("pies"); wait(0.3f); for(int i=0;i<3;i++){ g.shot("card"); wait(0.3f); g.tap(423,667); } time=1; g.shot("ask"); advance(); order_shots(); wait(1.5f); g.shot("thanks");
		start_at(1,"fill",3); order_shots(); wait(1.5f); g.shot("thanks_fried");
		start_at(2,"brief"); for(int i=0;i<4;i++){ g.shot("brief"); tap_(V2(120,100)); wait(0.1f); } g.shot("shift"); for(int m:{690,720,750,780,810,840,868}){ work_shift(m); g.shot("shift"); } make("serve"); g.shot("serve_team"); make(); wait(1.5f); g.shot("thanks_team");
		start_at(2,"shift"); tap_(V2(30,20)); wait(4.4f); tap_(V2(107,48)); tap_(V2(30,20)); wait(8.5f); g.shot("smoke"); wait(3.5f); g.shot("burnt"); wait(5); g.shot("left");
	}
#endif
};
}
Activity*make_pies(){ return new Pies; }
