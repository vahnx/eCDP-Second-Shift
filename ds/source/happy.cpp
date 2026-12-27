// Happy Meal. Port of outputs/source/happy.gd: same names, same order, same rules. Open the flat box, press its bottom flat, pack what was
// ordered, close it, add the drink outside, hand it over.
#include "shift.h"
namespace {
constexpr V2 FOLD(94,62),PACK(82,68),STACK(43,152),MAT(168,124),INSIDE(100,58),SET(112,176); // see happy.gd
constexpr float PULL=44,PRESS=0.7f; constexpr R2 OPENING(82,76,94,108);
const char*const TOYS[4]={"Toy for age 2","1: Robot","2: Dinosaur","3: Rocket"},*const TOY[4]={"toy0","toy1","toy2","toy3"};
struct Spot { const char*k; V2 at; };
const Spot HOME[11]={{"burger",{36,26}},{"cheese",{97,26}},{"nuggets",{159,25}},{"fries",{220,21}},{"apple",{40,81}},{"yogurt",{40,123}},{"sauce",{40,165}},{"toy1",{199,84}},{"toy2",{233,84}},{"toy3",{199,148}},{"toy0",{233,148}}};
const Spot PLACE[11]={{"fries",{65,50}},{"apple",{26,53}},{"yogurt",{24,50}},{"burger",{46,58}},{"cheese",{46,58}},{"nuggets",{46,57}},{"sauce",{58,61}},{"toy0",{38,50}},{"toy1",{38,50}},{"toy2",{38,50}},{"toy3",{38,50}}}; // in the box's picture, back to front
struct Column { const char*k; int x; }; const Column DRINKS[3]={{"milk",56},{"juice",129},{"water",201}}; // their columns in the fridge
const std::vector<std::vector<const char*>> CARDS={{"Customer's Expectations","The right toy","Hot food, cold drink","Nothing missing"},{"How to Make It","Fold the box first","Pack it, then close it","Add the drink"}};
const char*const YOUNG="This child is 2: take the toy for under 3";
const char*const OOPS[4]={"Check the order","Hold it until the bottom is flat","Something is missing","Lock both sides, or it opens again"};
const char*const ASKS[3]={"One Happy Meal, please!","A Happy Meal with nuggets, please!","A Happy Meal for my two-year-old, please!"};
const char*look_up(const char*const(*t)[2],int n,const char*k){ for(int i=0;i<n;i++) if(!strcmp(t[i][0],k)) return t[i][1]; return ""; }
const char*name_of(const char*k){ static const char*const T[][2]={{"burger","Hamburger"},{"cheese","Cheeseburger"},{"nuggets","4 Nuggets"},{"fries","Fries"},{"apple","Apple Slices"},{"yogurt","Yogurt"},{"sauce","Sauce"},{"milk","Milk"},{"juice","Apple Juice"},{"water","Water"}}; return look_up(T,10,k); }
const char*tell(const char*k){ static const char*const T[][2]={{"flat","Put a flat box on the mat"},{"open","Push the side in to open the box"},{"bottom","Press and hold until the bottom is flat"},{"pack","Put everything from the order into the box"},{"handles","Swipe up to bring the handles together"},{"sides","Push in both side tips to lock the box"},{"go","Slide the box to the right"},{"drink","Put the drink next to the box"},{"out","Slide the meal to the counter"},{"serve","Put it on the tray"}}; return look_up(T,10,k); }
V2 home(const Step&k){ for(auto&h:HOME) if(k==h.k) return h.at; return V2(); }
V2 drink_at(const Step&k){ for(auto&d:DRINKS) if(k==d.k) return V2(d.x,82); return V2(); }
bool is_toy(const Step&k){return !strncmp(k.s,"toy",3);}
struct Order { Step main,side,drink; int toy,ask; };

struct Happy : Shift {
	std::vector<Order> orders; float pull=0,pressed=0; bool flat=false; Step holding=""; std::vector<Step> inside; bool tucked[2]={false,false},shut=false,drink=false; V2 place,from;
	Image small[6]; // the ticket's little pictures: made smooth once for each order
	Image wall; int painted=0; // see paint_wall()
	const Order&now(){return orders[n];}
	static Step any_drink(){return DRINKS[randi_range(0,2)].k;} static Step any_side(){return randi_range(0,1)?"apple":"yogurt";}
	void deal()override{
		Order a={"nuggets",any_side(),any_drink(),randi_range(1,3),1},b={randi_range(0,1)?"burger":"cheese",any_side(),any_drink(),0,2},first={"burger","apple","milk",1,0};
		if(randf()<0.5f) orders={first,a,b}; else orders={first,b,a};
	}
	Str title()override{return "Happy Meal";} void icon(V2 at)override{g.draw_texture(g.picture("r_small_happy"),at+V2(4,4));} const std::vector<std::vector<const char*>>&cards()override{return CARDS;} Str ask()override{return ASKS[now().ask];}
	void good()override{ Shift::good(); g.ttl=0; } // an old remark does not stay into the next step
	void begin()override{ pull=pressed=0; flat=false; holding=""; inside.clear(); tucked[0]=tucked[1]=shut=drink=false; place=V2(); scene="fold"; to("flat"); shrink(); }
	std::vector<Step> needs(){ auto&o=now(); std::vector<Step> l={o.side,o.main}; if(o.main=="nuggets") l.push_back("sauce"); l.push_back("fries"); l.push_back(TOY[o.toy]); return l; } // in the order the help shows it
	std::vector<Step> waiting(){ std::vector<Step> l; for(auto&k:needs()) if(!in(k,inside)) l.push_back(k); return l; }
	static Tex*tex(const char*k){ char b[32]; snprintf(b,32,"r_happy_%s",k); return g.picture(b); }
	static V2 size_of(const char*k){return tex(k)->get_size()/2;}
	void hold(V2 at){ held=true; grip=at-pos; item=at; g.bell(99); }
	// --- touches
	void touch(V2 p)override{
		from=p;
		if(step=="flat"){ if(R2(2,120,84,70).has_point(p)) hold(STACK); }
		else if(step=="open") held=R2(FOLD+V2(60,40),V2(90,80)).has_point(p);
		else if(step=="bottom") held=R2(INSIDE,V2(140,130)).has_point(p);
		else if(step=="pack"){
			for(auto&h:HOME) if(fabsf(p.x-h.at.x)<maxf(17,size_of(h.k).x/2+4)&&fabsf(p.y-h.at.y)<23){ if(in(Step(h.k),inside)) return; holding=h.k; hold(h.at); return; } // inside: the box has one already
			held=OPENING.has_point(p); }
		else if(step.is({"sides","handles"})) held=OPENING.grow(14).has_point(p);
		else if(step=="go") held=OPENING.grow(8).has_point(p);
		else if(step=="drink"){ for(auto&d:DRINKS) if(fabsf(p.x-d.x)<34&&p.y>4&&p.y<110){ holding=d.k; hold(V2(d.x,p.y)); } }
		else if(step.is({"out","serve"})) held=R2(SET+place-V2(44,64),V2(96,72)).has_point(p);
		if(step=="serve") grip=place-p;
		if(!held) quiet+=1;
	}
	void drag()override{
		if(step=="flat"){ follow(); if(item.distance_to(MAT)<40){ g.bell(105); good(); to("open"); } }
		else if(step=="open"){ pull=clampf((from.x-pos.x)/PULL,0,1); if(pull>=1){ g.bell(0x46); animate(0.35f,[this]{ good(); to("bottom"); }); } }
		else if(step=="pack"){
			if(holding==""){ if(pos.distance_to(from)>18){ held=false; slip(5,OOPS[2]); } return; } // closing it too early
			follow(); if(OPENING.has_point(item)) put_in(); }
		else if(step=="sides"){
			V2 way_=pos-from; int k=from.x<PACK.x+32?0:from.x>PACK.x+60?1:-1; // which tip, or the box itself
			if(k<0||tucked[k]){ if(way_.length()>18){ held=false; slip(4,OOPS[3]); } } // carried off too early
			else if(way_.y>12||way_.x*(k==0?1:-1)>12){ tucked[k]=true; held=false; quiet=0; g.bell(0x46); if(tucked[0]&&tucked[1]){ good(); to("go"); } } }
		else if(step=="handles"){ if(fabsf(pos.y-from.y)>18){ shut=true; held=false; g.bell(0x47); animate(0.3f,[this]{ good(); to("sides"); }); } }
		else if(step=="go"){ place.x=maxf(pos.x-from.x,-10); if(out(true)){ place=V2(); to("drink","cold",1); } }
		else if(step=="drink"){ follow(); if(item.distance_to(SET+V2(34,-22))<40){ bool right=holding==now().drink; held=false; holding=""; if(right){ drink=true; g.bell(106); good(); to("out"); } else slip(5,OOPS[0]); } }
		else if(step=="out"){ place.x=maxf(pos.x-from.x,-10); if(out(true)){ place=V2(84,-8); to("serve","counter",1); } }
		else if(step=="serve"){ place=pos+grip; V2 at=SET+place; if(fabsf(at.x-TRAY.x)<26&&fabsf(at.y-TRAY.y)<30){ g.bell(106); serve(); } }
	}
	void put_in(){
		Step k=holding; held=false; holding="";
		if(!in(k,needs())) slip(5,now().toy==0&&is_toy(k)?YOUNG:OOPS[0]);
		else { inside.push_back(k); quiet=0; g.bell(101); if(waiting().empty()){ good(); to("handles"); } }
	}
	void let_go()override{
		if(step=="open") pull=0; else if(step=="bottom"){ if(pressed>0.12f) slip(3,OOPS[1]); pressed=0; } // a mere tap does not count
		else if(step.is({"go","out"})) place=V2(); else if(step=="serve") place=V2(84,-8);
		holding="";
	}
	bool working(float dt)override{
		if(step=="bottom"&&held){ pressed+=dt; if(pressed>=PRESS){ flat=true; held=false; g.bell(0x47); animate(0.6f,[this]{ good(); to("pack","pack",1); }); } return true; }
		return held;
	}
	Str help()override{ if(step=="pack"&&now().toy==0){ auto w=waiting(); if(w.size()==1&&w[0]=="toy0") return YOUNG; } return tell(step); }
	bool goal(V2&at)override{
		bool first=fmodf(time,3)<1.5f; float f=fmodf(time,1.5f)/1.5f; V2 mouth=PACK+V2(46,46);
		if(step=="flat") at=first?STACK:MAT; else if(step=="open") at=FOLD+V2(130-PULL*f,90); else if(step=="bottom") at=INSIDE+V2(70,64);
		else if(step=="pack"){ auto w=waiting(); if(w.empty()) return false; at=first?home(w[0]):mouth; }
		else if(step=="sides") at=PACK+(!tucked[0]?V2(-2+18*f,46+8*f):V2(94-18*f,46+8*f)); else if(step=="handles") at=PACK+V2(46,64-36*f); else if(step=="go") at=PACK+V2(46,86);
		else if(step=="drink") at=first?drink_at(now().drink):SET+V2(34,-22); else if(step=="out") at=SET-V2(0,24); else if(step=="serve") at=first?SET+place-V2(0,20):TRAY-V2(0,14); else return false; return true;
	}
	Str status()override{return step=="pack"?f_("Packed   %d / %d",(int)inside.size(),(int)needs().size()):Str();}
	// --- drawing
	void part(const char*k,float x,float y,Color tint=WHITE){ char b[32]; snprintf(b,32,"r_happy_%s",k); pic(b,x,y,tint); }
	void thing(const char*k,V2 at,Color tint=WHITE){ V2 s=size_of(k); part(k,roundf(at.x-s.x/2),roundf(at.y-s.y/2),tint); } // a picture by its middle
	void stamp(const char*k,V2 at,bool dark=false){ // like thing(), but into the wall
		Tex*t=tex(k); V2 s=t->get_size()/2; int X=roundf(at.x-s.x/2),Y=roundf(at.y-s.y/2); if(t->flag&1){ wall.blend(t,X,Y); return; }
		u16_ pal[256]; for(int i=1;i<256;i++) pal[i]=dark?(Color::of(t->pal[i])*Color(0.8f,0.75f,0.75f)).px():t->pal[i];
		for(int y=maxi(0,-Y);y<t->h&&Y+y<192;y++) for(int x=maxi(0,-X);x<t->w&&X+x<256;x++) if(int i=t->px[y*t->w+x]) wall.put(X+x,Y+y,pal[i]);
	}
	void paint_wall(){ // the shelves with everything on them in one picture: painted only when something was taken, as twenty pictures each time are too slow
		int key=1; for(int i=0;i<11;i++) if(in(Step(HOME[i].k),inside)||holding==HOME[i].k) key|=2<<i; // then the front one is missing
		if(key==painted) return; painted=key; if(wall.data.empty()) wall.create(256,192);
		Tex*t=tex("pack"); for(int i=0;i<256*192;i++) wall.data[i]=t->pal[t->px[i]];
		for(int j=0;j<11;j++){ auto&h=HOME[j]; Step k=h.k; bool gone=key>>j&2;
			if(k.is({"burger","cheese","nuggets"})){ stamp(k,h.at+V2(-11,-5),true); if(!gone) stamp(k,h.at+V2(7,1)); }
			else if(k=="yogurt"){ for(int i=0;i<(gone?3:4);i++) stamp(k,h.at+V2(-18+12*i,0)); }
			else if(k=="sauce"){ for(int i=0;i<(gone?3:4);i++) stamp(k,h.at+V2(-13+26*(i%2),-9+16*(i/2))); }
			else if(!gone) stamp(k,h.at); }
		wall.touch();
	}
	void ground(const char*st,float x)override{
		Step s=st;
		if(s=="pack"){ paint_wall(); g.draw_texture(&wall,V2(x*2,384));
			for(int i=0;i<4;i++){ V2 at=home(TOY[i]); say(i?f_("%d",i):Str("Under 3"),R2((at.x-16+x)*2,384+(at.y+19)*2,64,30),i?26:18,i?INK:PINK,1,'c',round_font()); } return; }
		g.draw_texture(tex(st),V2(x*2,384));
		if(s=="cold") for(auto&d:DRINKS){ float h=size_of(d.k).y; for(int i=0;i<6;i++) if(i!=4||holding!=d.k) thing(d.k,V2(d.x+x+(i%3-1)*22,(i<3?55:105)-h/2)); }
	}
	void props(float x)override{
		g.draw_set_transform(); if(scene=="fold") at_mat(x); else if(scene=="pack") at_table(x);
		else if(scene.is({"cold","counter"})){ meal(SET+place+V2(x,0)); if(scene=="cold"&&holding!=""&&held) thing(holding,item); }
	}
	void at_mat(float x){
		V2 at=FOLD+V2(x,0);
		if(step=="flat"){ if(held) part("tube0",roundf(item.x)-68,roundf(item.y)-60); }
		else if(step=="open"){ if(pull<1) part(pull<0.15f?"tube0":pull<0.4f?"tube1":pull<0.7f?"tube2":"tube3",at.x,at.y); else { part("back",at.x,at.y); part("front",at.x,at.y); } }
		else part(flat?"in2":pressed>0.25f?"in1":"in0",INSIDE.x+x,INSIDE.y);
	}
	void at_table(float x){
		V2 at=PACK+V2(x+roundf(place.x),0);
		if(shut){ part(tucked[0]?"ear_l_in":"ear_l",at.x-10,at.y+34); part(tucked[1]?"ear_r_in":"ear_r",at.x+77,at.y+34); part("shut",at.x,at.y); return; }
		part("back",at.x,at.y); for(auto&p:PLACE) if(in(Step(p.k),inside)) thing(p.k,at+p.at); part("front",at.x,at.y); if(holding!=""&&held) thing(holding,item);
	}
	void meal(V2 at){ at=at.round(); part("small",at.x-23,at.y-52); if(drink){ V2 s=size_of(now().drink); part(now().drink,at.x+34-roundf(s.x/2),at.y-s.y); } }
	void carried(V2 at)override{meal(at+V2(-10,8));}
	std::vector<Step> listed(){ auto l=needs(); l.push_back(now().drink); return l; }
	void shrink(){ // each point of the little picture is the mean of what lies under it
		auto l=listed(); float high=180.0f/l.size();
		for(int i=0;i<6;i++){ if(i>=(int)l.size()||l[i]=="toy0"){ small[i].create(1,1); continue; }
			Tex*t=tex(l[i]); float s=minf(0.5f,(high-1)/t->get_height()); int w=maxi(1,(int)roundf(t->ow*s/2)),h=maxi(1,(int)roundf(t->oh*s/2)); Image&im=small[i]; im.create(w,h);
			for(int y=0;y<h;y++) for(int x=0;x<w;x++){ int x0=x*t->w/w,x1=maxi(x0+1,(x+1)*t->w/w),y0=y*t->h/h,y1=maxi(y0+1,(y+1)*t->h/h),R=0,G=0,B=0,c=0,all=(x1-x0)*(y1-y0);
				for(int v=y0;v<y1;v++) for(int u=x0;u<x1;u++){ u16_ p=t->at(u,v); if(p){ Color q=Color::of(p); R+=q.r; G+=q.g; B+=q.b; c++; } }
				if(c*2>=all) im.set_pixel(x,y,Color::raw(R/c,G/c,B/c)); } }
	}
	void ticket()override{
		auto l=listed(); float high=180.0f/l.size();
		for(int i=0;i<(int)l.size();i++){ Step k=l[i]; float y=100+high*(i+0.5f); bool done_=phase!="ask"&&(in(k,inside)||(k==now().drink&&drink));
			if(k=="toy0") say("?",R2(293,y-15,32,30),26,PINK,1,'c',round_font()); // which toy that is, the player has to know
			else g.draw_texture(&small[i],(V2(309,y)-small[i].get_size()/2).round());
			say(is_toy(k)?TOYS[now().toy]:name_of(k),R2(334,y-15,138,30),20,done_?PINK:INK,1,'l'); g.draw_circle(V2(488,y),7,done_?PINK:Color("d8d8de")); }
	}
	// --- test (on the PC only)
#if defined(PC)||defined(AUTOTEST)
	void put(const char*k){way_({home(k),PACK+V2(46,46)});}
	void one(){ // plays the step that is on
		V2 mid=PACK+V2(46,56);
		if(step=="flat") way_({STACK,MAT}); else if(step=="open"){ way_({FOLD+V2(130,90),FOLD+V2(70,90)}); wait(0.4f); } else if(step=="bottom"){ way_({MAT,MAT},false); wait(1.4f); g.release(px(MAT)); }
		else if(step=="pack"){ for(auto&k:needs()) put(k); } else if(step=="sides"){ way_({PACK+V2(0,48),PACK+V2(20,54)}); way_({PACK+V2(92,48),PACK+V2(72,54)}); } else if(step=="handles"){ way_({mid,mid-V2(0,30)}); wait(0.4f); }
		else if(step=="go") way_({mid,V2(245,130)}); else if(step=="drink") way_({drink_at(now().drink),SET+V2(34,-22)}); else if(step=="out") way_({SET-V2(0,20),V2(245,150)}); else if(step=="serve") way_({SET+place-V2(0,20),TRAY-V2(0,20)});
	}
	void make(const char*until=""){ // plays one meal, from the order to the step named, without a mistake
		for(int i=0;i<30;i++){ if(phase!="work"||step==until) return; Step a=step; one(); wait(0.35f); if(phase=="work"&&step==a){ printf("stuck at %s, %d inside\n",a.s,(int)inside.size()); g.problems++; return; } }
	}
	void run(bool late=false){
		g.go("happy"); wait(0.3f); for(size_t i=0;i<CARDS.size();i++){ wait(0.3f); g.tap(423,667); }
		for(int k=0;k<ORDERS;k++){ CHECK(phase=="ask"&&n==k); wait(0.5f); g.tap(256,600); CHECK(phase=="work"&&step=="flat"); if(late&&k==2) wait(5.1f); make();
			CHECK(phase=="thanks"&&shut&&tucked[0]&&tucked[1]&&drink&&waiting().empty()); wait(0.2f); if(phase=="thanks"&&time>0.4f) g.tap(256,600); }
		CHECK(g.state=="finish");
	}
	void enter(int k){ n=k; phase="ask"; advance(); slide=0; }
	bool start_at(const Order&o,const char*until){ g.go("happy"); g.age=1; orders[1]=o; enter(1); make(until); return step==until&&g.faults==0; }
	bool has(std::initializer_list<const char*> l){ if(l.size()!=inside.size()) return false; int i=0; for(auto k:l) if(inside[i++]!=k) return false; return true; }
	void test()override{
		run(); CHECK(g.final_score()==100); run(true); CHECK(g.final_score()==100-HELP);
		for(auto m:{"burger","cheese","nuggets"}) for(int toy=0;toy<4;toy++) for(auto&d:DRINKS){ CHECK(start_at({m,toy%2?"apple":"yogurt",d.k,toy,0},"serve")); make(); CHECK(phase=="thanks"&&clean&&g.faults==0); } // every order can be made without a mistake
		for(int i=0;i<30;i++){ deal(); int kids=0,nuggets=0; for(auto&q:orders){ kids+=q.toy==0; nuggets+=q.main=="nuggets"; } CHECK(orders.size()==ORDERS&&orders[0].toy==1&&kids==1&&nuggets==1); } // one with nuggets, one for a small child
		CHECK(start_at({"cheese","yogurt","juice",0,2},"open")); way_({FOLD+V2(130,90),FOLD+V2(110,90)}); CHECK(step=="open"&&pull==0&&g.faults==0); // not far enough: it falls flat again, free
		make("bottom"); way_({MAT,MAT},false); wait(0.3f); g.release(px(MAT)); CHECK(step=="bottom"&&!flat&&g.faults==3); // let go too early
		make("pack"); put("fries"); CHECK(has({"fries"})&&g.faults==3); // any order will do
		put("burger"); CHECK(g.faults==8); put("toy2"); CHECK(g.faults==13&&has({"fries"})); // not ordered; not for a child of two
		put("cheese"); put("cheese"); CHECK(has({"fries","cheese"})&&g.faults==13); // one is enough: nothing happens
		way_({PACK+V2(8,50),PACK+V2(46,50)}); CHECK(step=="pack"&&g.faults==18); // closing it half empty
		put("toy0"); put("yogurt"); CHECK(step=="handles"&&g.faults==18);
		make("sides"); way_({PACK+V2(0,48),PACK+V2(20,54)}); way_({PACK+V2(46,80),PACK+V2(90,80)}); CHECK(step=="sides"&&shut&&tucked[0]&&!tucked[1]&&g.faults==22); // away with one side still open
		make("drink"); way_({drink_at("milk"),SET+V2(34,-22)}); CHECK(step=="drink"&&!drink&&g.faults==27); make(); CHECK(phase=="thanks"&&!clean);
		enter(0); g.faults=0; make("pack"); put("cheese"); CHECK(g.faults==0&&inside.empty()); // mistakes are free for the first customer
	}
	void shots()override{ // a picture of every step
		g.go("happy"); wait(0.3f); g.shot("card"); page=1; g.shot("card2"); phase="ask"; time=1; g.shot("ask"); start_at({"nuggets","apple","juice",2,1},"flat"); Step last="";
		for(int i=0;i<30&&phase=="work";i++){
			if(step!=last) g.shot(step.s); last=step; V2 mid=PACK+V2(46,56);
			if(step=="flat"){ way_({STACK,V2(100,140)},false); g.shot("flat_held"); g.release(px(V2(100,140))); }
			if(step=="open"){ way_({FOLD+V2(130,90),FOLD+V2(105,90)},false); g.shot("half_open"); g.release(px(FOLD+V2(105,90))); way_({FOLD+V2(130,90),FOLD+V2(70,90)}); g.shot("opened"); wait(0.7f); continue; }
			if(step=="bottom"){ way_({MAT,MAT},false); wait(0.4f); g.shot("pressing"); wait(0.5f); g.shot("pressed"); g.release(px(MAT)); wait(0.6f); slide=0.14f; g.shot("sliding"); wait(0.5f); continue; }
			if(step=="pack"){ put("fries"); put("nuggets"); put("sauce"); way_({home("toy2"),V2(190,100)},false); g.shot("packing"); g.release(px(V2(190,100))); put("burger"); g.shot("wrong"); g.ttl=0; put("toy2"); put("apple"); wait(0.35f); continue; }
			if(step=="sides"){ way_({PACK+V2(0,48),PACK+V2(20,54)}); g.shot("one_side"); }
			if(step=="go"){ way_({mid,mid+V2(40,0)},false); g.shot("going"); g.release(px(mid+V2(40,0))); }
			if(step=="drink"){ way_({drink_at("juice"),V2(150,110)},false); g.shot("drink_held"); g.release(px(V2(150,110))); }
			one(); wait(0.35f); }
		wait(1.5f); g.shot("thanks"); enter(0); wait(0.5f); g.shot("lesson"); start_at({"cheese","yogurt","water",0,2},"pack"); quiet=6; for(auto k:{"yogurt","cheese","fries"}) put(k); quiet=6; g.shot("young");
	}
#endif
};
}
Activity*make_happy(){return new Happy;}
