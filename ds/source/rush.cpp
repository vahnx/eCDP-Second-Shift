// Drive-Thru Rush. Port of outputs/source/rush.gd: one timed shift at the present window. Uses the cup of McFlurry and the pizza of Personal Pizza.
#include "flurry.h"
#include "pizza.h"
#include "shaker.h"
namespace {
typedef std::vector<int> Keys; // food is a number: family * 10 + flavour
enum { BURGER=0,COLA=10,FLURRY=20,SHAKER=30,PIZZA=40 };
constexpr int family(int k){return k/10*10;} const char*const PLACE_OF[5]={"","","flurry","shaker","pizza"}; const char*made_at(int k){return PLACE_OF[k/10];}
const char*label(int k){ static const char*const N[5][4]={{"Big Mac"},{"Coca-Cola"},{"Cookies","Candy","Strawberry","Honeycomb"},{"Dill Pickle","Cheddar","Red Pepper"},{"Pepperoni","Sausage","Cheese"}}; return N[k/10][k%10]; }
const char*food(int k){ static const char*const N[5][4]={{"r_rush_burger"},{"r_rush_cola"},{"r_rush_flurry_cookie","r_rush_flurry_candy","r_rush_flurry_berry","r_rush_flurry_honey"},{"r_rush_shaker_pickle","r_rush_shaker_cheddar","r_rush_shaker_pepper"},{"r_rush_pizza_pepperoni","r_rush_pizza_sausage","r_rush_pizza_cheese"}}; return N[k/10][k%10]; }
const char*const PACKS[3]={"pickle","cheddar","pepper"}; const int TUB[3]={1,2,0},PIE[3]={0,2,1}; // pizza flavours as Personal Pizza numbers its tubs and its menu
bool apart(int k){return family(k)==COLA||family(k)==FLURRY;} bool slow(int k){return family(k)==PIZZA;}
constexpr int LESSONS=2,RUSH=8,BAYS=2,STROKES=6,NAV=160,SHELF=7; constexpr float SHIFT=300,WINDOW=35,TOTAL=120,PARKED=210,PAY=9,DRIVE=1.1f,BAKE=330,OVEN=11,WAIT=8,LOW=0.72f,HIGH=0.9f,NEAR=0.75f;
constexpr V2 DRIVER(184,62),BAG(150,157),SIGN(110,156),PAN(150,112),SACK(180,150),BOARD(63,110),AWAY(560,58);
struct Tile { const char*id; int x; const char*pic,*tell; }; const Tile TILES[4]={{"window",3,"","Tap the window button below"},{"flurry",37,"r_small_flurry","Tap the McFlurry button below"},{"shaker",71,"r_small_shaker","Tap the Shaker Fries button below"},{"pizza",105,"r_small_pizza","Tap the pizza button below"}};
constexpr Color GREEN("5ee07a"),YELLOW("ffd83c"),RED("ff5a5a"),BLUE("6cb4ff");
const std::vector<std::vector<const char*>> CARDS={{"Customer's Expectations","Fast at the window","Nothing forgotten","Fresh and hot"},{"How to Work","Make what they order","Fill the bag and check it","Slide it to the car"},{"Watch the Clock","35 seconds at the window","2 minutes after the order","Slow food? Park it!"}};
const char*const OOPS[11]={"Check the order","Something is missing!","No need to park. It is quick to make","The parking bays are full","A little more","Too full!","Nobody ordered that","The oven is busy","Keep shaking","This car waited too long!","Stay on the line"};
const char*const FREE="A lesson first. Mistakes are free!";
struct Car { int no=0; Keys items; int lane=1; float talk=5,due=0; int paint=0; Keys bag; Step state="home"; float t=0,clock=0,here=0; int bay=0; V2 from; bool slow_=false,late_=false; };
struct Fly { int key; V2 a,b; float t; };
struct Plan { const char*act="wait"; V2 at,to; bool has=false,way=false; const char*say="Get ready for the next car"; };
Str mmss(float t){return f_("%d:%02d",(int)t/60,(int)t%60);}
void take_out(Keys&l,int k){ for(size_t i=0;i<l.size();i++) if(l[i]==k){ l.erase(l.begin()+i); return; } } int count(const Keys&l,int k){ int n=0; for(int e:l) n+=e==k; return n; }

struct Rush : Shift {
	flurry::Flurry mcf; pizza::Pizza pza; std::vector<Car> cars; u32_ dice=1; int fixed=-1; Keys decks[5]; int next=0,served=0,focus=0; bool rushing=false,up_=false; float left=SHIFT,since=0; Keys shelf; float cream=0; bool pouring=false; int blend=-1,pack=-1,strokes=0,side=0; float edge=0,lean=0;
	int raw=-1,baking=-1,cuts=0,from=0,helps=0; V2 pan=PAN; float oven=0,along=0; bool cutting=false; std::map<int,Image> faces; std::vector<Fly> flying; std::vector<std::pair<int,int>> counted;
	Str title()override{return "Drive-Thru Rush";} void icon(V2 at)override{g.draw_texture(g.picture("r_icon_rush"),at);} const std::vector<std::vector<const char*>>&cards()override{return CARDS;} Str ask()override{return "";} void begin()override{} void right_key()override{} bool lesson(){return !rushing;}
	// --- the shift
	int roll(int a,int b){ dice^=dice<<13; dice^=dice>>17; dice^=dice<<5; return a+dice%(u32_)(b-a+1); }
	int any(int f){ Keys&p=decks[f/10]; if(p.empty()){ int n=f==FLURRY?4:3; for(int i=0;i<n;i++) p.push_back(i); for(int i=n-1;i>0;i--) std::swap(p[i],p[roll(0,i)]); } int k=p.back(); p.pop_back(); return f+k; }
	void deal()override{
		dice=fixed>=0?(fixed+1)*2654435761u:randi()|1; for(auto&d:decks) d.clear(); cars.clear(); Keys paints={0,1,2,3,4,5,6,7};
		auto car=[&](Keys k,int lane,float talk,float due){ Car c; c.no=cars.size(); c.items=k; c.lane=lane; c.talk=talk; c.due=due; cars.push_back(c); };
		{ int a=any(SHAKER); car({a,COLA},1,5,0); } { int a=any(FLURRY); car({PIZZA,a},1,5,0); }
		std::vector<Keys> small(3); small[0]={any(FLURRY),BURGER}; small[1]={any(SHAKER),COLA}; { int a=any(SHAKER),b=any(FLURRY); small[2]={a,b,BURGER}; }
		int i=roll(0,2); Keys a=small[i]; small.erase(small.begin()+i); if(roll(0,1)) std::swap(small[0],small[1]);
		car(a,1,6,1); car(small[0],2,5,11); car({any(PIZZA),COLA},1,5,24); { int x=any(FLURRY),y=any(SHAKER); car({x,y},1,13,40); } car({BURGER,COLA},2,5,42); car(small[1],1,5,56); { int x=any(PIZZA),y=any(FLURRY); car({x,y},2,5,68); } car({any(SHAKER),BURGER},1,5,80);
		for(int k=7;k>0;k--) std::swap(paints[k],paints[roll(0,k)]); for(auto&c:cars) c.paint=paints[c.no%8];
	}
	void prepare()override{
		if(pza.looks.empty()){ pza.prepare(); for(auto&s:pza.shown){ std::vector<u16_>().swap(s.data); s.direct=nullptr; s.w=s.h=0; } } mcf.orders[0]={0,0,-1}; mcf.n=0; mcf.classic=true;
		next=served=focus=0; rushing=up_=false; left=SHIFT; since=0; shelf.clear(); cream=0; pouring=false; blend=pack=raw=baking=-1; strokes=0; pan=PAN; oven=0; cuts=0; cutting=false; flying.clear(); helps=0; lean=0; helped=false; quiet=0; counted.clear(); scene="window"; from_scene="";
	}
	void go_on(){ time=0; if(phase=="card"){ if(page<2) page++; else { phase="work"; g.message(FREE); } } else if(phase=="rush"){ phase="work"; rushing=true; quiet=0; g.ttl=0; } else if(phase=="board") g.go("finish"); } // advance()
	void card_press(V2 p)override{ if(time>0.25f&&R2(384,626,80,80).has_point(p)){ g.bell(1); go_on(); } }
	void move_to(Car&c,const char*s){ c.from=spot(c); c.state=s; c.t=0; }
	V2 place_of(const Car&c){ if(c.state=="talk") return V2(66,c.lane==1?34:82); if(c.state=="bay") return V2(454,c.bay==1?34:82); if(c.state=="gone") return AWAY; if(c.state=="home") return V2(-30,c.lane==1?34:82); return c.state=="pay"?V2(214,58):V2(330,58); }
	V2 spot(const Car&c){ V2 p=place_of(c); return c.t<DRIVE?c.from.lerp(p,smoothstep(0,1,c.t/DRIVE)):p; }
	Car*who(const char*s){ for(auto&c:cars) if(c.state==s) return &c; return nullptr; } Car*in_bay(int b){ for(auto&c:cars) if(c.state=="bay"&&c.bay==b) return &c; return nullptr; }
	int heard(const Car&c){ int n=c.items.size(); return c.state=="home"?0:c.state!="talk"?n:clampi((int)((c.t-DRIVE)/(c.talk-1)*n+0.01f),0,n); } // how many things of the order were said so far
	static bool is_open(const Car&c){return c.state!="home"&&c.state!="gone";} int many_open(){ int n=0; for(auto&c:cars) n+=is_open(c); return n; }
	Car*client(){ Car*c=focus==0?who("window"):in_bay(focus); return c&&c->t>=DRIVE?c:nullptr; }
	Keys missing(const Car&c){ Keys r(c.items.begin(),c.items.begin()+heard(c)); for(int k:c.bag) take_out(r,k); return r; }
	bool stock(int k){return k<FLURRY||in(k,shelf);}
	int wanted(int k){ int n=0; for(auto&c:cars) if(is_open(c)) n+=count(missing(c),k); return n-count(shelf,k)-(baking==k)-(blend>=0&&FLURRY+blend==k)-(pack>=0&&SHAKER+pack==k); }
	static Color colour(float t,float goal){return t<goal*NEAR?GREEN:t<=goal?YELLOW:RED;} static float total(const Car&c){return c.state=="bay"?PARKED:TOTAL;}
	void process(float dt)override{
		clock+=dt; time+=dt; slide=maxf(0,slide-dt); for(int i=(int)flying.size()-1;i>=0;i--){ flying[i].t+=dt*4; if(flying[i].t>=1) flying.erase(flying.begin()+i); }
		if(phase!="work") return; traffic(dt); if(phase!="work") return;
		if(baking>=0&&oven>0){ oven=maxf(0,oven-dt*OVEN); if(oven==0){ g.bell(0x11); g.message("The pizza is done!"); } }
		if(busy>0){ busy-=dt; if(busy<=0){ busy=0; auto f=done; done=nullptr; if(f) f(); } return; }
		if(pouring){ cream+=dt/1.7f; if(cream>1.04f) spill(); }
		quiet=held||!strcmp(plan().act,"wait")?0:quiet+dt; if(quiet>WAIT&&!helped){ helped=true; helps++; if(rushing) g.fault(HELP); }
	}
	void traffic(float dt){
		if(rushing){ since+=dt; left=maxf(0,left-dt); if(left==0){ for(auto&c:cars) if(c.state!="gone") g.fault(8); up_=true; end_shift(); return; } }
		if(next<(int)cars.size()&&(rushing||next<LESSONS)){ Car&c=cars[next]; bool free=true; for(auto&o:cars) if(o.state=="talk"&&o.lane==c.lane) free=false; free=free&&(rushing?since>=c.due&&many_open()<4:served==next); if(free){ move_to(c,"talk"); next++; for(int i=0;i<c.lane;i++) g.bell(99,i*14); } }
		for(auto&c:cars){ c.t+=dt; if(!is_open(c)) continue; if(c.state!="talk") c.clock+=dt; if(c.state=="window"&&c.t>=DRIVE) c.here+=dt;
			if(c.state=="pay"&&c.t>=DRIVE+PAY&&!who("window")){ move_to(c,"window"); for(auto&o:cars) if(is_open(o)&&o.state!="bay"){ if(&o!=&c) g.message("This car came out of turn. Look at its picture!"); break; } }
			if(rushing){ late(c.slow_,c.here>WINDOW,3); late(c.late_,c.clock>total(c),6); } }
		if(!who("pay")){ Car*f=nullptr; for(auto&c:cars) if(c.state=="talk"&&c.t>=c.talk+DRIVE&&(!f||c.t-c.talk>f->t-f->talk)) f=&c; if(f) move_to(*f,"pay"); }
	}
	void late(bool&mark,bool yes,int cost){ if(yes&&!mark){ mark=true; g.fault(cost); g.bell(3); g.message(OOPS[9]); } }
	void end_shift(){ phase="board"; time=0; held=pouring=false; g.hush(); g.ttl=0; }
	void right(){ helped=false; quiet=0; }
	void wrong(int cost,const char*w,int id){ g.bell(3); g.message(w); quiet=0; std::pair<int,int> k(id,served); if(rushing&&!in(k,counted)){ counted.push_back(k); g.fault(cost); } } // id: what went wrong, once for each car
	static int row_of(const Step&s){ for(int i=0;i<4;i++) if(s==TILES[i].id) return i; return -1; }
	void walk(const char*to_){ held=pouring=cutting=false; if(scene==to_) return; from_scene=scene; way=row_of(to_)>row_of(scene)?1:-1; scene=to_; slide=SLIDE; if(scene!="pizza"&&baking<0) faces.clear(); }
	void look_at(int b){ focus=b; walk("window"); }
	void finish_food(int k,V2 at){ shelf.push_back(k); g.bell(8); right(); walk("window"); flying.push_back({k,at,shelf_at(shelf.size()-1),0}); }
	// --- touches
	void press(V2 p)override{
		pos=ds(p); old=pos; if(g.age<0.2f||(p.x<85&&g.on_back(p.y))) return;
		if(phase.is({"card","rush"})) card_press(p); else if(phase=="board"){ if(time>0.6f){ g.bell(1); go_on(); } } else if(phase=="work"&&pos.y>=0){ if(pos.y>=NAV-1) nav(pos); else if(busy<=0&&slide<=0) touch(pos); }
	}
	void nav(V2 p){
		if(busy>0) return; for(int b=1;b<=BAYS;b++){ Car*c=in_bay(b); if(fabsf(p.x-bay_at(b).x)<20&&c&&c->t>=DRIVE){ g.bell(1); look_at(b); right(); return; } }
		for(auto&t:TILES) if(fabsf(p.x-t.x-15)<=17){ g.bell(1); if(!strcmp(t.id,"window")) look_at(0); else walk(t.id); quiet=0; return; }
	}
	static V2 bay_at(int b){return V2(186+42*(b-1),176);} static V2 shelf_at(int i){return V2(18+31*((i+2)%3),30+35*((i+2)/3));} static V2 bin_at(int i){return V2(18+31*i,30);} static V2 pack_at(int i){return V2(30+38*i,120);} // bins: Big Mac and cola always stand there
	void touch(V2 p)override{
		if(scene=="window") at_window(p);
		else if(scene=="flurry"){ if(blend>=0) return; if(cream<LOW){ if(fabsf(p.x-flurry::HEAD[0])<34&&p.y<124){ held=pouring=true; g.bell(104); } return; }
			for(int k=0;k<6;k++) if(fabsf(p.x-flurry::WELLS[k].x)<20&&fabsf(p.y-flurry::WELLS[k].y)<14){ if(k>3||wanted(FLURRY+k)<=0){ wrong(5,OOPS[0],100+k); return; } blend=k; right(); g.bell(101); g.bell(0x58,30); g.bell(0x59,60); animate(1.6f,[this]{ int f=FLURRY+blend; blend=-1; cream=0; finish_food(f,V2(100,140)); }); return; } }
		else if(scene=="shaker"){
			if(pack<0){ for(int i=0;i<3;i++) if(fabsf(p.x-pack_at(i).x)<18&&fabsf(p.y-pack_at(i).y+17)<26){ if(wanted(SHAKER+i)<=0){ wrong(5,OOPS[0],110+i); return; } pack=i; strokes=0; right(); g.bell(0x45); g.bell(0x1f,16); animate(0.8f,nullptr); return; } }
			else if(fabsf(p.x-SACK.x)<56&&p.y>50){ held=true; edge=p.x; side=0; } }
		else if(baking>=0&&oven<=0){ if(p.distance_to(BOARD)<64){ held=true; cutting=false; g.bell(99); cut(); } }
		else if(raw<0){ for(int i=0;i<8;i++) if(fabsf(p.x-pza.tub(i).x)<24&&fabsf(p.y-pza.tub(i).y)<13){ int k=i==1?0:i==2?1:i==0?2:-1; if(baking>=0) g.message(OOPS[7]); else if(k<0||wanted(PIZZA+k)<=0) wrong(5,OOPS[0],120+i); else { raw=k; right(); g.bell(101); } return; } }
		else if(p.distance_to(pan)<50){ held=true; grip=pan-p; }
	}
	static bool near(V2 p,V2 at){return fabsf(p.x-at.x)<16&&p.y<=at.y+3&&p.y>at.y-33;}
	void at_window(V2 p){
		Car*c=client();
		if(p.x<97&&p.y<107){ int key=-1; V2 at; for(int i=0;i<2;i++) if(near(p,bin_at(i))){ key=i*10; at=bin_at(i); } for(size_t i=0;i<shelf.size();i++) if(near(p,shelf_at(i))){ key=shelf[i]; at=shelf_at(i); }
			if(key<0||!c) return; if(!in(key,missing(*c))){ wrong(5,OOPS[in(key,c->bag)?6:0],key); return; }
			take_out(shelf,key); c->bag.push_back(key); right(); g.bell(105); flying.push_back({key,at,BAG+V2(apart(key)?56:0,-8),0}); return; }
		if(!c) return; if(focus==0&&fabsf(p.x-SIGN.x)<16&&p.y>108) park(*c); else if(p.y>106&&p.x>124){ held=true; grip=V2(); g.bell(99); }
	}
	void park(Car&c){ bool any_=false; for(int k:missing(c)) any_|=slow(k)&&!in(k,shelf); if(!any_){ wrong(2,OOPS[2],200); return; }
		for(int b=1;b<=BAYS;b++) if(!in_bay(b)){ c.bay=b; move_to(c,"bay"); g.bell(0x47); g.message("Sorry, this needs a little longer. Please park, we will bring it to you!"); right(); return; } g.message(OOPS[3]); }
	void drag()override{
		if(scene=="window"){ grip=pos; if(pos.y<92&&pos.x>98){ held=false; hand_out(client()); } }
		else if(scene=="shaker"){ lean=clampf((pos.x-old.x)*0.08f+lean*0.8f,-0.3f,0.3f);
			if((side==0&&fabsf(pos.x-edge)>9)||(pos.x-edge)*side<-12){ side=(int)(pos.x-edge)>0?1:-1; edge=pos.x; strokes++; quiet=0; g.bell(strokes%2?0x20:0x1a); if(strokes>=STROKES){ int k=SHAKER+pack; pack=-1; strokes=0; lean=0; finish_food(k,SACK); } } else if((pos.x-edge)*side>0) edge=pos.x; }
		else if(scene=="pizza"){ if(baking>=0&&oven<=0) cut(); else if(raw>=0){ pan=V2(maxf(PAN.x-10,pos.x+grip.x),PAN.y); if(out(true)){ held=false; baking=PIZZA+raw; oven=BAKE; cuts=0; raw=-1; pan=PAN; right(); g.bell(0x6d); g.bell(0x0f,30); animate(1.3f,[this]{ walk("window"); }); } } }
	}
	V2 end(int s){return BOARD+(cuts==0?V2(0,46*s):V2(46*s,0));}
	void cut(){
		V2 d=pos-BOARD; float t=cuts==0?d.y:d.x; if(!cutting){ for(int s:{-1,1}) if(pos.distance_to(end(s))<18){ cutting=true; from=s; along=46*s; g.bell(0x26); } return; }
		if(fabsf(cuts==0?d.x:d.y)>18){ held=cutting=false; g.message(OOPS[10]); return; } if((t-along)*from<0) along=t;
		if(along*from<-34){ cuts++; cutting=false; right(); g.bell(0x45); if(cuts==2){ held=false; int k=baking; baking=-1; g.bell(0x47,12); finish_food(k,BOARD); } }
	}
	void let_go()override{
		if(scene=="flurry"&&pouring){ pouring=false; g.hush(); if(cream<LOW) g.message(OOPS[4]); else if(cream<=HIGH){ g.bell(8); right(); } else spill(); } else if(scene=="pizza"){ pan=PAN; cutting=false; } else if(scene=="shaker") lean=0; }
	void release(V2 p)override{ if(phase=="work"&&busy<=0&&held){ move(p); if(held){ held=false; let_go(); } } held=pouring=false; }
	void spill(){ held=pouring=false; g.hush(); wrong(4,OOPS[5],201); cream=0.8f; }
	void hand_out(Car*c){ if(!c) return; if(!missing(*c).empty()){ wrong(5,OOPS[1],202); return; } g.bell(106); g.message("Here you are. Enjoy!"); move_to(*c,"gone"); served++; right(); focus=0; if(served==LESSONS&&!rushing){ phase="rush"; time=0; } else if(served==(int)cars.size()) end_shift(); }
	// --- what to do next: one answer for the lesson, the help and the tests
	static Plan tap_(V2 at,const char*say){ Plan p; p.act="tap"; p.at=at; p.has=true; p.say=say; return p; } static Plan pull(const char*act,V2 a,V2 b,const char*say){ Plan p=tap_(a,say); p.act=act; p.to=b; p.way=true; return p; }
	static Plan tile(const Step&k,const char*w=nullptr){ const Tile&t=TILES[row_of(k)]; return tap_(V2(t.x+15,176),w?w:t.tell); }
	Plan plan(){
		if(scene=="flurry"&&blend<0){ int k=somebody(FLURRY); if(cream>0||k>=0){ if(cream<LOW){ Plan p=tap_(V2(flurry::HEAD[0],60),"Press and hold. Let go at the line"); p.act="fill"; return p; } if(k>=0) return tap_(flurry::WELLS[k%10],"Tap the topping on the order"); } }
		if(scene=="shaker"){ if(pack>=0){ Plan p=tap_(SACK-V2(0,30),"Swipe left and right to shake the bag"); p.act="shake"; return p; } int k=somebody(SHAKER); if(k>=0) return tap_(pack_at(k%10)-V2(0,17),"Tap the packet on the order"); }
		if(scene=="pizza"){ if(baking>=0&&oven<=0) return pull("cut",end(-1),end(1),"Pull the cutter along the line"); if(raw>=0) return pull("slide",PAN,V2(246,PAN.y),"Slide the pan to the right"); int k=somebody(PIZZA); if(k>=0&&baking<0) return tap_(pza.tub(TUB[k%10]),"Tap the topping on the order"); }
		if(baking>=0&&oven<=0) return tile("pizza","The pizza is done! Tap its button"); if(baking<0&&somebody(PIZZA)>=0) return tile("pizza");
		for(int b=1;b<=2;b++){ Car*c=in_bay(b); if(c&&c->t>=DRIVE){ bool all=true; for(int k:missing(*c)) all&=stock(k); if(all) return scene=="window"&&focus==b?serve_(*c):tap_(bay_at(b),"The rest is ready. Tap the parked car below"); } }
		Car*c=who("window"); bool here=scene=="window"&&focus==0;
		if(c&&c->t>=DRIVE){ Keys rest=missing(*c); int ready=0; bool all_slow=true; for(int k:rest){ ready+=stock(k); all_slow&=slow(k); } if(ready==(int)rest.size()||(ready>0&&here)) return here?serve_(*c):tile("window");
			for(int k:rest) if(!stock(k)&&!slow(k)&&wanted(k)>0) return tile(made_at(k)); if(all_slow&&(!in_bay(1)||!in_bay(2))) return here?tap_(SIGN-V2(0,24),"The pizza takes a while. Tap P to park the car"):tile("window"); }
		for(auto&o:cars) if(is_open(o)) for(int k:missing(o)) if(k>=FLURRY&&!slow(k)&&wanted(k)>0&&shelf.size()<SHELF) return tile(made_at(k)); return Plan();
	}
	Plan serve_(Car&c){ for(int k:missing(c)) if(stock(k)){ V2 at=bin_at(k/10); for(int i=(int)shelf.size()-1;i>=0;i--) if(shelf[i]==k) at=shelf_at(i); return tap_(at-V2(0,14),"Tap the food for this car"); } return pull("slide",BAG-V2(0,20),DRIVER,"Check the order, then slide the bag to the car"); }
	int somebody(int f){ Car*w=who("window"); if(w) for(int k:missing(*w)) if(family(k)==f&&wanted(k)>0) return k; for(auto&c:cars) if(is_open(c)&&&c!=w) for(int k:missing(c)) if(family(k)==f&&wanted(k)>0) return k; return -1; }
	// --- drawing: the upper screen
	void pic2(const char*name,V2 at,float scale=1,Color tint=WHITE){ Tex*t=g.picture(name); V2 s=t->get_size()*scale; g.draw_texture_rect(t,R2((at-V2(s.x/2,s.y)).round(),s),tint); }
	void draw()override{ if(phase=="card") card_(FREE,CARDS[page].data(),3); else if(phase=="rush"){ static const char*const R[4]={"Here comes the rush!","8 cars in 5 minutes","Work ahead while they pay","Match the picture"}; card_(R[0],R,1.5f); } else if(phase=="board") draw_board(); else draw_work(); }
	void draw_work()override{
		g.draw_texture_rect_region(plain("k_card0"),R2(0,118,512,196),R2(0,0,512,20)); g.draw_texture_rect_region(plain("k_card0"),R2(0,314,512,70),R2(0,314,512,70)); lane();
		int i=0; for(auto&c:cars) if(is_open(c)&&i<4) ticket_of(c,R2(79+108*i++,122,104,188));
		if(rushing){ g.box(4,252,70,56,Color("14141c")); say("Shift",R2(6,254,66,22),18,Color("b8c4d8")); say(mmss(ceilf(left)),R2(6,274,66,32),24,left<30?RED:WHITE); }
		Plan todo=plan(); bool show=busy<=0&&(lesson()||helped); Str line=g.ttl>0?g.note:blend>=0?Str("Blending..."):show?Str(todo.say):Str(); if(!line.empty()) say(line,R2(14,316,484,48),22,g.ttl>0?Color("ff92fb"):WHITE,2);
		if(slide>0){ float x=256*(slide/SLIDE)*way; station(from_scene,x-256*way); station(scene,x); } else station(scene,0);
		for(auto&f:flying){ V2 at=f.a.lerp(f.b,smoothstep(0,1,f.t))-V2(0,26*sinf(f.t*PI_)); pic2(food(f.key),at*2+V2(0,384)); } strip();
		if(show&&slide<=0&&!held&&todo.has){ V2 at=todo.at; if(todo.way) at=at.lerp(todo.to,smoothstep(0.2f,0.8f,fmodf(time,1.6f)/1.6f)); if(!strcmp(todo.act,"shake")) at.x+=22*sinf(clock*6); g.pulse((at*2+V2(0,384)).clamp(V2(30,428),V2(482,730))); }
	}
	void lane(){ // the lane map: the cars, where they stand, and their clocks in green, yellow or red
		g.draw_rect(R2(0,0,512,118),Color("0a0c14")); Color road("4a5060"); for(int y:{34,82}){ g.draw_line(V2(0,y),V2(110,y),road,34); g.draw_line(V2(104,y),V2(166,58),road,34); g.draw_line(V2(380,58),V2(420,y),road,34); g.draw_line(V2(414,y),V2(488,y),Color("28406c"),34); }
		g.draw_line(V2(160,58),V2(512,58),road,34); for(int x=160;x<400;x+=24) g.draw_line(V2(x,58),V2(x+10,58),Color("8890a0"),2);
		static const struct{const char*s;V2 at;} N[4]={{"Order",V2(66,58)},{"Pay",V2(214,88)},{"Window",V2(330,88)},{"Bay",V2(454,58)}}; for(auto&e:N) say(e.s,R2(e.at.x-46,e.at.y-11,92,22),18,&e==N+3?BLUE:Color("dfe6f2"));
		for(auto&c:cars){ if(c.state=="home"||(c.state=="gone"&&c.t>=DRIVE)) continue; V2 at=spot(c); char b[24]; snprintf(b,24,"r_rush_top%d",c.paint); Tex*t=g.picture(b); g.draw_texture(t,(at-t->get_size()/2).round()); if(c.state.is({"pay","window","bay"})) say(mmss(c.clock),R2(at.x-32,at.y-34,64,22),18,c.state=="bay"&&c.clock<=PARKED?BLUE:colour(c.clock,total(c))); }
	}
	void ticket_of(Car&c,R2 r){ // on the DS the name stands below its picture, where there is room for letters that can be read
		bool mine=lesson()&&&c==client(); V2 p=r.position; g.box(p.x-2,p.y-2,r.size.x+4,r.size.y+4,mine?PINK:c.state=="bay"?BLUE:Color("30384c")); g.box(p.x,p.y,r.size.x,r.size.y,Color("fbfbfb")); char b[24]; snprintf(b,24,"r_rush_side%d",c.paint); g.draw_texture(g.picture(b),p+V2(4,6)); R2 at(p+V2(54,6),V2(48,26));
		if(c.state=="window"&&c.t>=DRIVE){ Color k=colour(c.here,WINDOW); say(mmss(c.here),at,20,k==GREEN?Color("108830"):k==YELLOW?Color("b07800"):Color("d81818")); } else if(c.state=="bay") say(f_("P%d",c.bay),at,20,Color("2468d8")); else say(c.state=="talk"?Str("..."):mmss(c.clock),at,20,INK);
		g.draw_rect(R2(p+V2(6,36),V2(r.size.x-12,2)),Color("cdcdcd")); Keys got=c.bag; for(int i=0,m=heard(c);i<m;i++){ float y=p.y+40+49*i; pic2(food(c.items[i]),V2(p.x+52,y+29),0.5f); say(label(c.items[i]),R2(p.x+1,y+28,r.size.x-2,20),17,INK);
			if(mine&&in(c.items[i],got)){ take_out(got,c.items[i]); V2 a(p.x+80,y+18); g.draw_polyline({a+V2(-8,-2),a+V2(-2,6),a+V2(12,-12)},Color("e01020"),5); } }
	}
	// --- drawing: the lower screen
	void station(const Step&s,float x){ if(!*s.s) return; x=roundf(x); if(s=="window") draw_window(x); else if(s=="flurry") draw_flurry(x); else if(s=="shaker") draw_shaker(x); else draw_pizza(x); }
	void draw_window(float x){
		pic(focus==0?"r_rush_back":"r_rush_lot",x,0); Car*view=focus==0?who("window"):in_bay(focus); if(focus==0) for(auto&c:cars) if(c.state=="gone"&&c.t<0.7f&&(!view||view->t<0.2f)) car_at(c,x,60*c.t/0.7f,1-c.t/0.7f);
		if(view) car_at(*view,x,focus==0?-160*(1-smoothstep(DRIVE-0.7f,DRIVE,view->t)):0,1); pic("r_rush_front",x,0);
		if(focus>0){ V2 c((x+118)*2,418); g.box(c.x-24,c.y-20,48,40,Color("2468d8")); say(f_("P%d",focus),R2(c-V2(24,20),V2(48,40)),26,WHITE); }
		for(int i=0;i<2;i++) pic2(food(i*10),(bin_at(i)+V2(x,0))*2+V2(0,384)); for(size_t i=0;i<shelf.size();i++){ bool comes=false; for(auto&f:flying) comes|=f.b==shelf_at(i); if(!comes) pic2(food(shelf[i]),(shelf_at(i)+V2(x,0))*2+V2(0,384)); }
		if(focus==0) pic("r_rush_park",x+SIGN.x-15,SIGN.y-42,client()?WHITE:Color(1,1,1,0.35f)); Car*c=client(); if(!c) return; bool on=held&&scene=="window"; V2 off(x,0); if(on) off+=(grip-(BAG-V2(0,20))).clamp(V2(-24,-90),V2(70,2)); bagged(*c,BAG+off,on&&pos.y<130);
	}
	void bagged(Car&c,V2 at,bool closed){ // what is in the open bag shows through its paper
		Keys a,b; for(int k:c.bag) (apart(k)?a:b).push_back(k); V2 w=at*2+V2(0,384); for(size_t i=0;i<a.size();i++) pic2(food(a[i]),w+V2(88+52*(int)i,-8)); bool carrier=false; for(int k:c.items) carrier|=apart(k); if(carrier) pic2("r_rush_carrier",w+V2(114,0));
		pic2(closed?"r_rush_bag_shut":"r_rush_bag",w); for(size_t i=0;i<b.size();i++) pic2(food(b[i]),w+V2(b.size()>1?-24+46*(int)i:0,-10),0.75f,Color(1,1,1,0.85f)); }
	void car_at(Car&c,float x,float off,float alpha){ off=roundf(off); float a=maxf(96,96+off),e=minf(256,256+off); if(e<=a) return; char b[24]; snprintf(b,24,"r_rush_car%d",c.paint); g.draw_texture_rect_region(g.picture(b),R2((a+x)*2,392,(e-a)*2,200),R2((a-96-off)*2,0,(e-a)*2,200),Color(1,1,1,alpha)); }
	void draw_flurry(float x){
		mcf.orders[0].kind=blend>=0?blend:0; mcf.level=cream; mcf.given=0; mcf.mixed=0; mcf.syrup=false; mcf.adding=-1; mcf.spoon=""; mcf.step="cup"; mcf.clock=clock; bool top_=blend>=0||(cream>=LOW&&!pouring); pic(top_?"r_tops":"r_machine",x,0); g.draw_set_transform(V2(x*2,0));
		if(top_){ V2 at(100,140); if(blend>=0){ float f=1-busy/1.6f; mcf.given=f>0.2f?2:1; mcf.mixed=6*smoothstep(0.35f,1,f); if(f<0.3f){ char b[24]; snprintf(b,24,"r_scoop_%s",flurry::TOPS[blend]); pic(b,at.x-13,at.y-66); } else at.y-=roundf(4*fabsf(sinf(f*22))); } mcf.cup_at(at); }
		else { float h=flurry::HEAD[0]; int N=flurry::NOZZLE; if(pouring){ float y=flurry::REST-2-minf(cream,1)*(flurry::TALL-1); dot(h-3,N,6,y-N,BLACK); dot(h-2,N,4,y-N+1,Color("fffdf6")); } mcf.cup_at(V2(h,flurry::REST)); float y=flurry::REST-1-0.8f*(flurry::TALL-1); for(int i=0;i<6;i++) dot(i<3?h-26+i*4:h+4+i*4,y,3,2,PINK); } g.draw_set_transform();
	}
	void draw_shaker(float x){
		g.draw_texture_rect(plain("k_table"),R2(x*2,384,512,384)); char b[32]; for(int i=0;i<3;i++){ snprintf(b,32,"r_pack_%s",PACKS[i]); pic(b,x+pack_at(i).x-13,pack_at(i).y-34,pack>=0?Color(1,1,1,0.4f):WHITE); }
		bool shut=pack>=0&&busy<=0.2f; Tex*t=g.picture(shut?"r_bag_shut":"r_bag_open"); g.draw_set_transform(V2((SACK.x+x)*2+(held?roundf(lean*60):0),384+(SACK.y-30)*2),held?lean:0); g.draw_texture(t,V2(-t->ow/2,60-t->oh)); g.draw_set_transform(); float mouth=SACK.y-t->oh/2.0f+4;
		if(!shut) for(int i=0;i<9;i++) dot(x+SACK.x-17+i*4,SACK.y-82-(i*5)%7,3,12+(i*5)%7,i%2?Color("ffc848"):Color("e0a028"));
		if(pack>=0&&busy>0.2f){ snprintf(b,32,"r_pack_%s_torn",PACKS[pack]); pic(b,x+SACK.x-13,mouth-46+2*sinf(clock*30)); for(int i=0;i<18;i++) dot(x+SACK.x-9+(i*7)%19,mouth-10+fmodf(clock*40+i*5,16),2,1,shaker::DUST[pack][i%2]); }
		if(pack>=0&&busy<=0) for(int i=0;i<STROKES;i++) g.draw_circle(V2((x+30+16*i)*2,676),9,i<strokes?PINK:Color("c8c8d0"));
	}
	Image&pizza_face(int k,bool baked){ int id=(k+1)*2+baked; auto i=faces.find(id); if(i!=faces.end()) return i->second; if(faces.size()>3) faces.clear(); Image&m=faces[id]; m.create(pizza::S,pizza::S); pizza::Pie one; one.crust=true; one.pan=!baked; std::fill(one.sauce.begin(),one.sauce.end(),1); one.cheese=one.sauce; one.bake=baked; if(k>=0) one.tops=pizza::Pizza::marks(pizza::MENU[PIE[k]]); pza.paint(one,m); return m; }
	void draw_pizza(float x){
		if(baking>=0&&oven>0){ pic("r_oven",x,0); Image&f=pizza_face(baking%10,oven<BAKE/2); float at=busy>0?lerpf(128,20,clampf(busy/1.3f*1.6f-0.3f,0,1)):128; g.draw_texture_rect(&f,R2((x+at-32)*2,568,128,44)); pic("r_oven_front",x,0); say(mmss(ceilf(oven)),R2((x+76)*2,410,124,48),40,Color("ff6a6a")); }
		else if(baking>=0){ pic("r_cut",x,0); g.draw_texture_rect(&pizza_face(baking%10,true),R2((x+BOARD.x-44)*2,384+(BOARD.y-44)*2,176,176)); auto on=[&](int i){return BOARD+(cuts==0?V2(0,i):V2(i,0));}; for(int i=-46;i<47;i+=6){ V2 p=on(i); dot(x+p.x-1,p.y-1,3,3,WHITE); dot(x+p.x,p.y,2,2,PINK); }
			if(cuts>0) dot(x+BOARD.x-1,BOARD.y-39,2,79,Color("6c3410")); if(cutting) for(int i=-39;i<40;i++) if(i*from>along*from){ V2 p=on(i); dot(x+p.x-1,p.y-1,2,2,Color("6c3410")); } V2 tool=cutting?BOARD+(cuts==0?V2(0,along):V2(along,0)):held?pos:V2(30,34); pic("r_cutter",x+roundf(tool.x)-10,roundf(tool.y)-44); }
		else { pic("r_pizza",x,0); g.draw_texture_rect(&pizza_face(raw,false),R2((x+pan.x-44)*2,384+(pan.y-44)*2,176,176)); }
	}
	void strip(){
		g.draw_rect(R2(0,384+NAV*2,512,64),Color("23273a")); g.draw_rect(R2(0,384+NAV*2,512,2),BLACK); g.draw_rect(R2(0,386+NAV*2,512,2),Color("6a7290"));
		for(auto&t:TILES){ V2 p(t.x*2,390+NAV*2); bool win=!strcmp(t.id,"window"),piz=!strcmp(t.id,"pizza"),on=scene==t.id&&(focus==0||!win),hot=piz&&baking>=0&&oven<=0&&fmodf(clock,0.6f)<0.35f; if(on||hot) g.box(p.x-3,p.y-3,64,60,on?PINK:YELLOW);
			if(win){ g.box(p.x,p.y,58,54,Color("4b6fa6")); pic2("r_rush_bag",p+V2(29,48),0.42f); } else g.draw_texture_rect(g.picture(t.pic),R2(p+V2(2,0),V2(54,54))); if(piz&&baking>=0&&oven>0){ g.box(p.x+1,p.y+28,56,26,Color("14141c")); say(mmss(ceilf(oven)),R2(p+V2(1,28),V2(56,26)),18,Color("ff6a6a")); } }
		for(int b=1;b<=BAYS;b++){ V2 p(bay_at(b).x*2-38,390+NAV*2); Car*c=in_bay(b); g.box(p.x-2,p.y-2,80,58,c&&focus==b&&scene=="window"?PINK:Color("5a78b0")); g.box(p.x+1,p.y+1,74,52,c?Color("2468d8"):Color("23304c")); if(!c) say(f_("P%d",b),R2(p,V2(76,56)),24,Color("5a78b0"));
			else { char s[24]; snprintf(s,24,"r_rush_side%d",c->paint); g.draw_texture(g.picture(s),p+V2(13,2)); say(f_("P%d %s",b,mmss(c->clock).c_str()),R2(p+V2(1,30),V2(74,22)),18,c->clock<=PARKED?WHITE:RED); } }
	}
	void back_picture(){ g.draw_texture(plain("k_card0"),V2()); g.draw_rect(R2(284,97,222,186),Color("fbfbfb")); say(title(),R2(290,38,212,54),26,PINK,1,'c',round_font()); icon(V2(347,142)); }
	void card_(const char*says,const char*const*l,float after){ back_picture(); say(says,R2(16,30,240,68),22,BLACK,3); say("Tap the check box to proceed.",R2(16,320,480,38),23,Color("ffa4cb")); say("Back",R2(11,733,56,26),20,Color("717171")); say(l[0],R2(166,474,280,42),24,BLACK,1,'l'); for(int i=0;i<3;i++) say(l[i+1],R2(170,522+40*i,i<2?276:216,36),22,BLACK,1,'l'); if(time>after) g.pulse(V2(423,667)); }
	struct Result{int done,good;float mean;}; Result result(){ Result r{0,0,0}; for(size_t i=LESSONS;i<cars.size();i++) if(cars[i].state=="gone"){ r.done++; r.good+=!cars[i].slow_&&!cars[i].late_; r.mean+=cars[i].clock; } r.mean/=maxi(1,r.done); return r; }
	void draw_board(){
		back_picture(); Result r=result(); say(up_?"Time is up!":"Shift over",R2(16,30,240,68),24,BLACK,2); g.draw_texture_rect_region(plain("k_card0"),R2(0,690,84,78),R2(90,712,84,56)); g.box(68,440,398,270,Color("0a0c14"));
		const char*const N[3]={"Cars served","On time","Average time"}; Str v[3]={f_("%d / %d",r.done,RUSH),f_("%d / %d",r.good,RUSH),r.done?mmss(r.mean):Str("-")}; Color c[3]={r.done==RUSH?GREEN:RED,r.good==RUSH?GREEN:r.good>=RUSH/2?YELLOW:RED,r.done?colour(r.mean,TOTAL):RED};
		for(int i=0;i<3;i++){ say(N[i],R2(94,474+72*i,220,56),24,Color("dfe6f2"),1,'l'); say(v[i],R2(314,474+72*i,130,56),32,c[i],1,'c',round_font()); } say("Tap to continue",R2(16,320,480,38),23,Color("ffa4cb"));
	}
	// --- test (on the PC only)
#if defined(PC)||defined(AUTOTEST)
	void rest(float s){ for(int i=0,k=ceilf(s*30);i<k;i++) g._process(1/30.0f); }
	void path(const std::vector<V2>&p){ g.press(px(p[0])); for(size_t i=1;i<p.size();i++) for(int k=0;k<6;k++) g.move_pointer(px(p[i-1].lerp(p[i],(k+1)/6.0f))); g.release(px(p.back())); }
	void act(){ Plan t=plan(); Step a=t.act; if(a=="tap") g.tap(px(t.at)); else if(a.is({"slide","cut"})) path({t.at,t.to}); else if(a=="shake"){ std::vector<V2> p={t.at}; for(int i=0;i<=STROKES;i++) p.push_back(t.at+V2(i%2?-22:22,0)); path(p); } else if(a=="fill"){ g.press(px(t.at)); rest(0.8f*1.7f); g.release(px(t.at)); } }
	bool play(std::function<bool()> until=nullptr,float pause=0.6f){ for(int i=0;i<1500;i++){ if(g.state!="rush"||phase=="board"||(until&&until())) return true; if(phase=="rush"){ rest(0.7f); g.tap(423,667); continue; } if(busy<=0&&slide<=0) act(); rest(pause); } printf("stuck at %s: %s\n",scene.s,plan().say); return false; }
	void begin_test(int s=1){ fixed=s; g.go("rush"); fixed=-1; rest(0.4f); for(int i=0;i<3;i++){ rest(0.3f); g.tap(423,667); } CHECK(phase=="work"); }
	void run(int s,float pause=0.6f){ begin_test(s); CHECK(play(nullptr,pause)); CHECK(phase=="board"&&served==(int)cars.size()&&!up_); rest(0.7f); g.tap(423,667); CHECK(g.state=="finish"); }
	void to_rush(int s=1){ begin_test(s); CHECK(play([&]{return rushing;})); CHECK(g.faults==0); }
	void test()override{
		for(int s=0;s<12;s++){ run(s); if(g.final_score()!=100||result().good!=RUSH){ printf("seed %d: %d points, %d in time\n",s,g.final_score(),result().good); g.problems++; } }
		run(3,1.6f); printf("unhurried: %d, %d in time\n",g.final_score(),result().good); CHECK(result().done==RUSH&&g.final_score()>=70);
		begin_test(2); CHECK(play([&]{return client()&&!missing(*client()).empty();})); hand_out(client()); CHECK(g.faults==0&&served==0); CHECK(play([&]{return rushing;})&&g.faults==0);
		CHECK(play([&]{return cars[6].state=="window";})); CHECK(cars[5].state.is({"talk","pay"}));
		to_rush(); CHECK(play([&]{return client()&&client()->no==2&&!missing(*client()).empty();})); Car&c=*client(); walk("window"); slide=0; int no=in((int)BURGER,c.items)?1:0,before=g.faults; for(int i=0;i<2;i++) touch(bin_at(no)-V2(0,14)); CHECK(g.faults==before+5&&c.bag.size()<c.items.size());
		for(int i=0;i<2;i++) path({BAG-V2(0,20),DRIVER}); CHECK(g.faults==before+10&&c.state=="window"); touch(SIGN-V2(0,20)); CHECK(g.faults==before+12&&c.state=="window");
		walk("pizza"); slide=0; if(baking<0){ touch(pza.tub(3)); CHECK(g.faults==before+17&&raw<0); } walk("flurry"); slide=0; cream=0; held=pouring=true; for(int i=0;i<90;i++) process(1/30.0f); CHECK(g.faults>=before+16&&cream==0.8f&&!pouring);
		to_rush(); CHECK(play([&]{return cars[4].state=="bay";})); CHECK(!who("window")&&in_bay(1)==&cars[4]&&total(cars[4])==PARKED); CHECK(play([&]{return cars[4].state=="gone";})&&g.faults==0);
		to_rush(); for(int i=0;i<9400&&phase=="work";i++) g._process(1/30.0f); CHECK(phase=="board"&&up_&&result().done==0&&g.final_score()==40); rest(0.7f); g.tap(256,600); CHECK(g.state=="finish");
	}
	void shots()override{
		fixed=1; g.go("rush"); fixed=-1; rest(0.3f); g.shot("card"); begin_test(); int left_=30; Str last; float since_=9;
		CHECK(play([&]{ Str k=Str(scene.s)+plan().say; since_+=1; if(k!=last&&left_>0&&since_>1&&busy<=0){ g.shot(scene.s); last=k; left_--; since_=0; } return phase=="rush"; })); g.shot("rush"); rest(1); g.tap(423,667); left_=8;
		CHECK(play([&]{ if(many_open()>3&&left_>0){ g.shot("four"); left_--; } return cars[4].state=="bay"&&cars[4].t>2; })); g.shot("bay"); walk("shaker"); slide=0; pack=0; strokes=3; busy=0.5f; g.shot("dust"); busy=0; g.shot("shake"); pack=-1; walk("flurry"); slide=0; cream=0.8f; blend=1; busy=1; g.shot("blend"); blend=-1; busy=0; cream=0; CHECK(play()); g.shot("board");
	}
#endif
};
}
Activity*make_rush(){return new Rush;}
