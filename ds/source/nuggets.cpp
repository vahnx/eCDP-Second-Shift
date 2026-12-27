// Chicken McNuggets. Port of outputs/source/nuggets.gd: same names, same order, same rules.
// art/r_nuggets_bub0-3.png are the PC game's p_bub0-3 (the bubbles in the vat), which convert.py does not take by itself.
#include "shift.h"
namespace {
constexpr int BATCH=25,COOK=210,KNOCKS=3,SHAKES=6,FLOOR=174,MIDDLE=194; constexpr float DRAIN=5; // BATCH: five rows of five in the wire tray
constexpr V2 BASKET(66,122),FEET(29,82),BAG(176,106),MOUTH(66,58),COMING(206,112),VAT(161,128),LIFTED(168,112),SKIP(215,3),BENCH(166,120),DESK(118,166),SHELF(118,108),WIRE(6,54),UP(0,40); // the middle of the lower edge
constexpr V2 SWITCH[2]={V2(48,168),V2(168,168)},TIMERS[2]={V2(42,84),V2(126,84)};
struct Box { int size; V2 pile; int w,d,row,sauces; const char*ask,*pile_pic,*open_pic,*shut_pic; }; // width and depth of the box, nuggets in a row, how many sauces
const Box BOXES[4]={{4,V2(163,72),48,42,2,1,"4 McNuggets, please!","box4","open4","shut4"},{6,V2(217,72),66,42,3,1,"6 McNuggets, please!","box6","open6","shut6"},{10,V2(192,112),104,42,5,2,"10 McNuggets, please!","box10","open10","shut10"},{20,V2(192,156),104,66,5,3,"20 McNuggets, please!","box20","open20","shut20"}};
const Box&box_of(int size){ for(auto&b:BOXES) if(b.size==size) return b; return BOXES[0]; }
const char*const POTS[4]={"pot_bbq","pot_sour","pot_mustard","pot_honey"}; const char*const NAMES[4]={"Barbecue","Sweet & Sour","Hot Mustard","Honey"}; constexpr int BBQ=0,SOUR=1,HONEY=3;
constexpr int RANK[4]={0,3,2,1}; // the PC sorts the sauces by their short names
const char*const DONE[4]={"done0","done1","done2","done3"},*const RAW[4]={"raw0","raw1","raw2","raw3"},*const FILL[3]={"basket_fill0","basket_fill1","basket_fill2"},*const BUB[4]={"r_nuggets_bub0","r_nuggets_bub1","r_nuggets_bub2","r_nuggets_bub3"};
const std::vector<std::vector<const char*>> CARDS={{"Customer's Expectations","Hot and crispy","The right number","The right sauce"},{"How to Make It","Cook 3 minutes 30 seconds","Drain for 5 seconds","Hold up to 20 minutes"}};
const char*tell(const Step&s){ static const char*const T[][2]={{"knock","Knock the frozen bag on the table. Tap it 3 times"},{"pour","Hold the bag over the basket until it is empty"},{"shake","Shake the basket from side to side"},
	{"go","Slide the basket left to the frier"},{"lower","Lower the basket into the oil"},{"switch","Tap the switch below the vat"},{"fast","Tap Fast Forward"},{"alarm","Tap the flashing switch"},
	{"lift","Press the basket to lift it, and keep holding"},{"back","Slide the basket to the right"},{"tip","Tip the basket into the wire tray"},{"next","Slide the tray to the right"},
	{"shelf","Push the tray up into the empty NUGG shelf"},{"timer","Tap the timer above your tray"},{"box","Tap the box of the right size"},{"count","Count the McNuggets into the box"},
	{"close","The number is right! Swipe the lid down"},{"less","Too many. Tap the box to take one back"},{"sauce","Take the sauce from the back of the table"},{"carry","Slide the order to the counter"},{"serve","Put it on the tray"}}; for(auto&t:T) if(s==t[0]) return t[1]; return ""; }
const char*const OOPS[6]={"That is the other vat","Let it drain for 5 seconds","That is the other shelf","Check the order","Too few. Count again","Too many. Count again"};
const char*const TALK[2]={"There are still some in the cabinet","The tray is empty. Cook a new batch"};
struct Order { int size; std::vector<int> sauces; };
struct Put { int from; float when; }; // a nugget in the box: where it came from, when

struct Nuggets : Shift {
	std::vector<Order> orders=std::vector<Order>(3); int knocks=0,shakes=0; float kick=0,fill=0,turn=0,dir=0,left=0,drained=0,lit=0; V2 place; std::vector<u8_> tray; std::vector<Put> put; bool open_=false,shut=false; Step doing; std::vector<int> got; int holding=-1;
	const Order&now(){return orders[n];} int size(){return now().size;} const Box&kind(){return box_of(size());}
	static int count(const std::vector<int>&l,int k){return std::count(l.begin(),l.end(),k);} int need(int k){return count(now().sauces,k);} int many(){return put.size();}
	static std::vector<int> some(int many){ std::vector<int> l; for(int i=0;i<many;i++) l.push_back(randi_range(0,3)); sort(l); return l; }
	static void sort(std::vector<int>&l){ std::sort(l.begin(),l.end(),[](int a,int b){return RANK[a]<RANK[b];}); }
	void deal()override{ int second=randi_range(0,1)?10:4,third=second==10?20:randi_range(0,1)?20:10; orders={{6,{BBQ}},{second,some(box_of(second).sauces)},{third,some(box_of(third).sauces)}}; }
	Str title()override{return "Chicken McNuggets";} void icon(V2 at)override{g.draw_texture(g.picture("r_icon_nuggets"),at);} const std::vector<std::vector<const char*>>&cards()override{return CARDS;} Str ask()override{return kind().ask;}
	void begin()override{
		put.clear(); got.clear(); open_=shut=false; holding=-1; doing="";
		if(n==1){ // the batch of the first customer is still warm
			if((int)tray.size()!=BATCH||std::count(tray.begin(),tray.end(),0)!=6){ full_tray(); for(int i=0;i<6;i++) tray[i]=0; }
			scene="table"; to("box"); g.message(TALK[0]); return; }
		full_tray(); knocks=0; kick=0; fill=0; shakes=0; drained=0; left=0; lit=0; scene="bench"; to("knock"); if(n==2) g.message(TALK[1]);
	}
	void full_tray(){tray.assign(BATCH,1);} int first(){ for(int i=0;i<(int)tray.size();i++) if(tray[i]) return i; return 0; }
	void good()override{ Shift::good(); g.ttl=0; } // an old remark does not stay into the next step
	// --- places
	static V2 lies(int i){return WIRE+V2(19+22*(i%5)+(i*7)%5-2,19+22*(i/5)+(i*3)%5-2);} static int form(int i){return (i*i+i/5+i/3)%4;} static V2 tub(int i){return V2(35+62*i,20);} // form: ball, bell, boot or bow tie
	R2 base(){ auto&b=kind(); return R2(MIDDLE-b.w/2,FLOOR-b.d,b.w,b.d); } // the lower half of the open box
	R2 lid(){ R2 b=base(); float h=minf(54,b.size.y); return R2(b.position-V2(0,h),V2(b.size.x,h)); }
	V2 seat(int i){ int row=kind().row,k=i%size(); return base().position+V2(15+18.5f*(k%row),17+13.4f*(k/row))-V2(0,5*(i/size())); } // of a nugget in the box; those too many lie on top
	V2 beside(int i){return V2(MIDDLE+(i-((int)now().sauces.size()-1)/2.0f)*34,82);} // of a sauce, behind the closed box
	bool near(V2 at,float x,float y){return fabsf(pos.x-at.x)<=x&&fabsf(pos.y-at.y)<=y;}
	void hold(V2 at){ held=true; grip=at-pos; item=at; place=at; g.bell(99); }
	// --- touches
	void touch(V2 p)override{
		if(step=="knock"){ if(near(BAG,42,38)){ knocks++; kick=0.25f; quiet=0; g.bell(0x32); if(knocks==KNOCKS){ good(); to("pour"); } return; } }
		else if(step=="pour"){ if(near(BAG,42,38)) hold(BAG); }
		else if(step=="shake"){ if(near(BASKET-UP,34,52)){ hold(BASKET); turn=p.x; dir=0; } }
		else if(step=="go"){ if(near(BASKET-UP,34,52)) hold(BASKET); }
		else if(step=="lower"){ if(near(COMING-UP,36,54)) hold(COMING); }
		else if(step.is({"switch","alarm"})){
			if(near(SWITCH[0],34,18)){ slip(5,OOPS[0]); return; }
			if(near(SWITCH[1],38,18)){ good(); if(step=="switch"){ g.bell(0x0f); left=COOK; to("fast"); } else { g.hush(); g.bell(0x0f); to("lift"); } return; } }
		else if(step=="fast"){ if(R2(SKIP-V2(8,4),V2(50,50)).has_point(p)){ g.bell(0x2c); good(); to("clock"); return; } }
		else if(step=="lift"){ if(near(VAT-V2(0,8),36,30)){ hold(LIFTED); drained=0; g.bell(0x2c); } }
		else if(step=="back"){ if(near(LIFTED-UP,36,54)) hold(LIFTED); }
		else if(step=="tip"){ if(near(BASKET-UP,36,54)) hold(BASKET); }
		else if(step=="next"){ if(near(BENCH-V2(0,20),46,34)) hold(BENCH); }
		else if(step=="shelf"){ if(near(DESK-V2(0,20),46,34)) hold(DESK); }
		else if(step=="timer"){
			if(near(TIMERS[1],30,16)){ g.bell(0x6b); good(); lit=0.001f; animate(0.8f,[this]{to("box","table",1);}); return; }
			if(p.y<106&&p.x<156){ slip(4,OOPS[2]); return; } }
		else if(step=="box"){ for(auto&b:BOXES){ V2 t=look(b.pile_pic)->get_size()/4; if(near(b.pile,t.x+3,t.y+1)){ if(b.size==size()){ open_=true; g.bell(0x47); good(); to("count"); } else slip(5,OOPS[3]); return; } } }
		else if(step=="count"){
			if(R2(WIRE,V2(128,126)).has_point(p)){ held=true; doing="pick"; pick(); }
			else if(base().grow(3).has_point(p)&&p.y>base().position.y+2){ if(!put.empty()){ tray[put.back().from]=1; put.pop_back(); g.bell(99); quiet=0; } return; }
			else if(lid().grow(8).has_point(p)){ held=true; doing="lid"; grip=p; g.bell(99); } } // grip: where the swipe began
		else if(step=="sauce"){ for(int i=0;i<4;i++) if(fabsf(p.x-tub(i).x)<=31&&p.y<46){ if(count(got,i)>=need(i)) slip(5,OOPS[3]); else { holding=i; hold(p); } return; } }
		else if(step=="carry"){ if(near(V2(MIDDLE,120),58,66)) hold(V2(MIDDLE,120)); }
		else if(step=="serve"){ if(near(place-V2(0,18),46,36)) hold(place); }
		if(!held&&busy<=0) quiet+=1;
	}
	void pick(){ for(int i=0;i<BATCH;i++) if(tray[i]&&near(lies(i),10,10)&&many()<size()+4){ tray[i]=0; put.push_back({i,clock}); g.bell(101); quiet=0; } }
	void drag()override{
		if(step=="pour"){ follow(); place=item; }
		else if(step=="shake"){
			follow(); place=V2(clampf(item.x,36,120),BASKET.y-fabsf(sinf(pos.x*0.2f))*4); float d=pos.x-turn;
			if(dir==0||signf(d)!=dir){ if(fabsf(d)>=14){ dir=signf(d); turn=pos.x; shakes++; quiet=0; g.bell(0x10); if(shakes>=SHAKES){ good(); to("go"); } } } else if(d*dir>0) turn=pos.x; }
		else if(step=="go"){ follow(BASKET.y); place=item; if(out(false)){ g.bell(0x29); place=COMING; to("lower","frier",-1); } }
		else if(step=="lower"){ follow(); place=V2(item.x,minf(item.y,VAT.y+6)); if(fabsf(place.x-VAT.x)<34&&place.y>VAT.y-3&&place.x<206){ g.bell(0x2b); good(); to("switch"); } }
		else if(step=="lift"){ follow(); place=V2(clampf(item.x,146,200),clampf(item.y,90,114)); }
		else if(step=="back"){ follow(); place=V2(maxf(item.x,150),minf(item.y,114)); if(out(true)){ place=BASKET; to("tip","bench",1); } }
		else if(step=="tip"){ follow(BENCH.y); place=item; if(place.x>BENCH.x-34){ g.bell(0x25); g.bell(0x1c,12); place=V2(BENCH.x-26,92); animate(0.7f,[this]{ g.bell(0x13); good(); to("next"); }); } }
		else if(step=="next"){ follow(BENCH.y); place=V2(maxf(item.x,BENCH.x-10),BENCH.y); if(out(true)){ place=DESK; to("shelf","cabinet",1); } }
		else if(step=="shelf"){ follow(DESK.y); place=item; if(fabsf(place.x-SHELF.x)<24&&place.y<SHELF.y+10){ g.bell(0x6d); good(); to("timer"); } }
		else if(step=="count"){ if(doing=="pick") pick(); else if(pos.y-grip.y>22) close_lid(); }
		else if(step=="sauce") item=pos;
		else if(step=="carry"){ follow(); place=V2(maxf(item.x,MIDDLE-16),120); if(out(true)){ place=V2(190,164); to("serve","counter",1); } }
		else if(step=="serve"){ follow(); place=item; if(fabsf(place.x-TRAY.x)<30&&fabsf(place.y-TRAY.y)<32){ g.bell(106); serve(); } }
	}
	void close_lid(){ held=false; doing=""; if(many()!=size()){ slip(5,many()<size()?OOPS[4]:OOPS[5]); return; } shut=true; g.bell(0x47); good(); to("sauce"); }
	void let_go()override{
		doing=""; if(step=="pour") place=BAG; else if(step=="lift"){ g.bell(0x2b); slip(3,OOPS[1]); drained=0; } else if(step=="back") place=LIFTED; else if(step=="lower") place=COMING; else if(step=="shelf") place=DESK;
		else if(step=="sauce"){ got.push_back(holding); holding=-1; g.bell(105); quiet=0; if(got.size()==now().sauces.size()){ good(); to("carry"); } } // a tap on the bin is enough
		else if(step=="serve") place=V2(190,164);
	}
	bool working(float dt)override{
		kick=maxf(0,kick-dt); if(step=="clock"){ left=maxf(0,left-dt*70); if(left<=0){ g.bell(0x11); to("alarm"); } return true; }
		if(step=="pour"&&held&&pouring()){ float before=fill; fill=minf(1,fill+dt/1.4f); if((int)(before*8)!=(int)(fill*8)) g.bell(0x27); if(fill>=1){ place=BASKET; good(); to("shake"); } }
		if(step=="lift"&&held){ float before=drained; drained+=dt;
			if(drained>=DRAIN){ V2 where=place,hand=grip; good(); to("back"); held=true; place=where; grip=hand; } // the same finger can go on
			else if((int)(before*2)!=(int)(drained*2)) g.bell(noises::DRIP); }
		return held&&step!="count";
	}
	bool pouring(){return fabsf(place.x-MOUTH.x)<46&&place.y<92;}
	Str help()override{ if(step=="count"){ if(many()==size()) return tell("close"); if(many()>size()) return tell("less"); } return tell(step=="clock"?Step("fast"):step); }
	bool goal(V2&at)override{
		bool one=fmodf(time,3)<1.5f; float f=fmodf(time,1.5f)/1.5f;
		if(step=="knock") at=BAG; else if(step=="pour") at=one?BAG:MOUTH; else if(step=="shake") at=BASKET-V2(24*sinf(f*TAU),40); else if(step=="go") at=BASKET-V2(50*f,40); else if(step=="lower") at=one?COMING-UP:VAT-V2(0,6);
		else if(step.is({"switch","alarm"})) at=SWITCH[1]; else if(step=="fast") at=SKIP+V2(19,19); else if(step=="lift") at=VAT-V2(0,6); else if(step=="back") at=LIFTED+V2(50*f,-40); else if(step=="tip") at=one?BASKET-UP:BENCH-V2(0,20);
		else if(step=="next") at=BENCH+V2(50*f,-20); else if(step=="shelf") at=one?DESK-V2(0,20):SHELF-V2(0,8); else if(step=="timer") at=TIMERS[1]; else if(step=="box") at=kind().pile;
		else if(step=="count") at=many()==size()?lid().get_center()+V2(0,40*f-10):many()>size()?base().get_center():lies(first());
		else if(step=="sauce"){ for(int k:now().sauces) if(count(got,k)<need(k)){ at=tub(k); return true; } return false; }
		else if(step=="carry") at=V2(MIDDLE+40*f,130); else if(step=="serve") at=one?place-V2(0,18):TRAY; else return false; return true;
	}
	Str status()override{ if(step=="shake") return f_("Shake   %d / %d",shakes,SHAKES); if(step=="lift"&&held) return f_("Draining   %d",(int)ceilf(DRAIN-drained));
		if(step=="count"&&(lesson()||quiet>g.HINT_AFTER)) return f_("McNuggets   %d / %d",many(),size()); return ""; } // later you count yourself
	// --- drawing
	static Tex*look(const char*name){ char b[40]; snprintf(b,40,"r_nuggets_%s",name); return g.picture(b); }
	void mid(const char*name,V2 at,float scale=1){ Tex*t=look(name); V2 s=t->get_size()*scale; g.draw_texture_rect(t,R2((at*2+V2(0,384)-s/2).round(),s)); }
	void low(const char*name,V2 at){mid(name,V2(at.x,at.y-look(name)->get_height()/4.0f));} // by the middle of its lower edge
	void basket(const char*name,V2 at){ char b[40]; snprintf(b,40,"r_nuggets_%s",name); pic(b,roundf(at.x-FEET.x),roundf(at.y-FEET.y)); }
	const char*filled(){return fill<=0?"basket":FILL[mini(2,(int)(fill*3))];}
	void ground(const char*st,float x)override{
		Step s=st; const char*name=st; if(s=="frier"&&step.is({"switch","fast","clock","alarm","lift"})&&!(step=="lift"&&held)) name="frying"; if(s=="cabinet"&&step=="shelf") name="cabinet_gap"; g.draw_texture(look(name),V2(x*2,384));
	}
	void props(float x)override{ g.draw_set_transform(); V2 o(roundf(x),0); if(scene=="bench") at_bench(o); else if(scene=="frier") at_frier(o); else if(scene=="cabinet") at_cabinet(o); else if(scene=="table") at_table(o); else if(scene=="counter") parcel(place+o); }
	void at_bench(V2 o){
		if(step.is({"tip","next"})){
			low(step=="next"?"tray":"tray_empty",(step=="next"&&held?place:BENCH)+o); if(step!="tip") return;
			if(busy<=0){ basket("basket_done",(held?place:BASKET)+o); return; }
			float f=1-busy/0.7f; basket("basket",place+o); for(int i=0;i<14;i++){ float t=clampf(f*2-i*0.07f,0,1); if(t<1) mid(DONE[i%4],o+V2(place.x+6+(i*5)%22+8*t,place.y-20+(i*3)%9+t*30)); }
			return; }
		const char*name=step=="go"||(step=="shake"&&shakes>=SHAKES/2)?"basket_raw":step=="shake"?"basket_ice":filled(); basket(name,(step.is({"shake","go"})&&held?place:BASKET)+o);
		if(step=="knock"||(step=="pour"&&!held)) mid("bag",BAG+o-V2(0,8*sinf(kick/0.25f*PI_)));
		else if(step=="pour"){ if(!pouring()){ mid("bag",place); return; }
			for(int i=0;i<9;i++){ float f=fmodf(clock*2.4f+i*0.37f,1); mid(RAW[i%4],V2(lerpf(place.x-16,BASKET.x-1,f)+(i*7)%13-6,lerpf(place.y+10,BASKET.y-16,f*f)),0.5f); }
			basket(filled(),BASKET); mid("bag_tip",place+V2(sinf(clock*30),-16)); }
	}
	void at_frier(V2 o){
		if(step.is({"switch","fast","clock","alarm"})||(step=="lift"&&!held)) g.draw_texture(g.picture(BUB[(int)(clock*8)%4]),V2((126+o.x)*2,384+230));
		if(step.is({"fast","clock","alarm"})){ bool on=step!="alarm"||fmodf(clock,0.6f)<0.4f; dot(o.x+103,75,50,20,BLACK); int t=(int)ceilf(left); say(f_("%d:%02d",t/60,t%60),R2((o.x+103)*2,384+152,100,36),30,on?Color("6cff5c"):Color("1c4018"),1,'c',round_font()); }
		if((step=="alarm"&&fmodf(clock,0.5f)<0.3f)||step.is({"fast","clock"})){ g.draw_rect(R2((o.x+152)*2,384+322,62,28),Color(1,0.2f,1,0.9f),false,6); if(step=="alarm") g.draw_rect(R2((o.x+154)*2,384+328,54,16),WHITE); }
		if(step.is({"fast","clock"})) pic(step=="clock"?"r_skip_on":"r_skip",o.x+SKIP.x,SKIP.y);
		if(step=="lower") basket("basket_raw",(held?place:COMING)+o);
		if((step=="lift"&&held)||step=="back"){ V2 at=(held?place:LIFTED)+o; basket("basket_done",at); for(int i=0;i<5;i++){ float f=fmodf(clock*1.8f+i*0.37f,1); if(step=="lift"&&i<6*(1-drained/DRAIN)) dot(at.x-12+i*6,at.y-2+f*14,2,3,Color("ffb020")); } } // fewer and fewer drops
	}
	void at_cabinet(V2 o){
		if(step=="shelf"){ V2 at=(held?place:DESK)+o; low("tray",at); if(at.y-41<90) g.draw_texture_rect_region(look("cabinet_gap"),R2(o.x*2,384,336,178),R2(0,0,336,178)); } // the shelf hides what is behind it
		else if(step=="timer"||lit>0){ dot(o.x+110,80,28,8,BLACK); say(lit>0?"20:00":"NUGG",R2((o.x+110)*2,384+158,56,20),17,lit>0||fmodf(clock,0.6f)<0.4f?Color("6cff5c"):Color("3c6c30")); }
	}
	// The wire tray with its nuggets, and the table behind its corners. Blending all of it for each picture is too slow on the DS, so it is only painted when a nugget goes or comes back.
	Image wired,full; std::vector<u8_> painted;
	void paint_tray(){
		if(painted==tray&&full.w) return; int X=(int)WIRE.x,Y=(int)WIRE.y;
		if(!wired.w){ Tex*t=look("wire"); wired.create(t->w,t->h); Tex*b=look("table"); for(int y=0;y<wired.h;y++) for(int x=0;x<wired.w;x++) wired.put(x,y,b->at(X+x,Y+y)); wired.blend(look("wire"),0,0); full.create(wired.w,wired.h); }
		full.data=wired.data; full.direct=full.data.data(); painted=tray;
		for(int i=0;i<(int)tray.size();i++) if(tray[i]){ Tex*t=look(DONE[form(i)]); V2 at=((lies(i)-WIRE)*2-t->get_size()/2).round(); full.blend(t,(int)floorf(at.x/2+0.5f),(int)floorf(at.y/2+0.5f)); }
		full.touch();
	}
	void at_table(V2 o){
		for(int i=0;i<4;i++) say(NAMES[i],R2((o.x+tub(i).x-25)*2,384+61,100,19),17);
		paint_tray(); g.draw_texture(&full,V2((WIRE.x+o.x)*2,384+WIRE.y*2));
		if(step=="box"){ for(auto&b:BOXES) mid(b.pile_pic,b.pile+o); return; }
		if(!shut){ if(!open_) return; V2 top=lid().position; char b[40]; snprintf(b,40,"r_nuggets_%s",kind().open_pic); pic(b,top.x+o.x,top.y);
			for(int i=0;i<many();i++){ float f=clampf((clock-put[i].when)/0.18f,0,1); const char*nug=DONE[form(put[i].from)]; if(f>=1) mid(nug,seat(i)+o); else mid(nug,lies(put[i].from).lerp(seat(i),f)-V2(0,20*sinf(f*PI_))); } return; }
		V2 away=step=="carry"&&held?V2(place.x-MIDDLE,0):V2(); low(kind().shut_pic,V2(MIDDLE,FLOOR)+o+away);
		for(int i=0;i<(int)now().sauces.size();i++){ if(i<(int)got.size()) mid(POTS[got[i]],beside(i)+o+away); else if(step=="sauce") g.draw_arc((beside(i)+o)*2+V2(0,384),24,0,TAU,24,PINK,2); }
		if(holding>=0&&held) mid(POTS[holding],pos);
	}
	void parcel(V2 at){ low(kind().pile_pic,at); int c=now().sauces.size(); for(int i=0;i<c;i++) mid(POTS[now().sauces[i]],at+V2((i-(c-1)/2.0f)*26,4)); }
	void carried(V2 at)override{parcel(at+V2(0,2));}
	void draw_talk()override{
		Shift::draw_talk(); if(phase!="ask") return;
		g.draw_rect(R2(200,30,286,64),WHITE); say(ask(),R2(190,20,306,30),22,BLACK); auto&l=now().sauces; // the sauces stand in the balloon, below the words
		for(int i=0;i<(int)l.size();i++){ float x=343+(i-((int)l.size()-1)/2.0f)*98; mid_px(POTS[l[i]],V2(x,62)); say(NAMES[l[i]],R2(x-46,75,92,20),16); }
	}
	void mid_px(const char*name,V2 at){ Tex*t=look(name); g.draw_texture_rect(t,R2((at-t->get_size()/4).round(),t->get_size()/2)); } // half as large, in the upper screen
	void ticket()override{
		mid_px(kind().pile_pic,V2(328,130)); say(f_("%d McNuggets",size()),R2(370,108,130,44),20,INK,2,'l'); int y=180;
		for(int k=0;k<4;k++){ if(need(k)==0) continue; mid_px(POTS[k],V2(308,y)); say(NAMES[k],R2(328,y-17,112,34),18,INK,1,'l'); int c=phase=="work"?count(got,k):0; say(f_("%d / %d",c,need(k)),R2(444,y-17,56,34),20,c==need(k)?PINK:INK); y+=36; }
	}
	// --- test (on the PC only)
#if defined(PC)||defined(AUTOTEST)
	void tap_(V2 p){g.tap(px(p));} void shut_it(){ V2 c=lid().get_center(); way_({c,c+V2(0,34)}); } void grab(int c){ for(int i=0;i<c;i++) tap_(lies(first())); } int rest(){return std::count(tray.begin(),tray.end(),1);}
	std::vector<V2> wag(){ V2 a=BASKET-UP,d(20,0); return {a,a+d,a-d,a+d,a-d,a+d,a-d}; } // to and fro, often enough
	void one(){ // plays the step that is on
		if(step=="knock") tap_(BAG); else if(step=="pour"){ way_({BAG,MOUTH+V2(10,-10)},false); wait(1.6f); g.release(px(pos)); } else if(step=="shake") way_(wag()); else if(step=="go") way_({BASKET-UP,V2(12,80)}); else if(step=="lower") way_({COMING-UP,VAT-UP+V2(0,4)});
		else if(step.is({"switch","alarm"})) tap_(SWITCH[1]); else if(step=="fast") tap_(SKIP+V2(19,19)); else if(step=="clock") wait(3.2f); else if(step=="lift"){ way_({VAT-V2(0,6),VAT-V2(0,24)},false); wait(5.1f); g.move_pointer(px(V2(246,100))); g.release(px(V2(246,100))); }
		else if(step=="back") way_({LIFTED-UP,V2(246,70)}); else if(step=="tip"){ way_({BASKET-UP,BENCH-UP}); wait(0.8f); } else if(step=="next") way_({BENCH-V2(0,20),V2(246,100)}); else if(step=="shelf") way_({DESK-V2(0,20),SHELF-V2(0,20)}); else if(step=="timer"){ tap_(TIMERS[1]); wait(0.9f); }
		else if(step=="box") tap_(kind().pile); else if(step=="count"){ grab(size()-many()); shut_it(); } else if(step=="sauce"){ auto l=now().sauces; for(int k:l) if(count(got,k)<need(k)) way_({tub(k),beside(0)}); }
		else if(step=="carry") way_({V2(MIDDLE,130),V2(250,130)}); else if(step=="serve") way_({place-V2(0,18),TRAY-V2(0,18)}); }
	void make(const char*until=""){ // plays one order, from where it is to the step named, without a mistake
		for(int i=0;i<60;i++){ if(phase!="work"||step==until) return; Step a=step; int k=knocks; one(); wait(0.35f); if(phase=="work"&&step==a&&knocks==k){ printf("stuck at %s size %d place %g %g put %d\n",a.s,size(),place.x,place.y,many()); g.problems++; return; } } }
	void run(bool late=false){
		g.go("nuggets"); wait(0.3f); for(int i=0;i<(int)CARDS.size();i++){ wait(0.3f); g.tap(423,667); }
		for(int k=0;k<ORDERS;k++){ CHECK(phase=="ask"&&n==k); wait(0.5f); g.tap(256,600); CHECK(phase=="work"&&step==(k==1?"box":"knock")); if(late&&k==2) wait(5.1f); make(); auto a=got; sort(a);
			CHECK(phase=="thanks"&&shut&&many()==size()&&a==now().sauces); CHECK(rest()==BATCH-size()-(k==1?6:0)); wait(0.2f); if(phase=="thanks"&&time>0.4f) g.tap(256,600); }
		CHECK(g.state=="finish"); }
	bool start_at(int size_,std::vector<int> sauces_,const char*until,int who=1){ g.go("nuggets"); g.age=1; n=who; orders[who]={size_,sauces_}; phase="ask"; advance(); slide=0; make(until); slide=0; return step==until&&g.faults==0; }
	void test()override{
		run(); CHECK(g.final_score()==100); run(true); CHECK(g.final_score()==100-HELP);
		for(int i=0;i<40;i++){ deal(); auto&o=orders; CHECK(o.size()==ORDERS&&o[0].size==6&&o[1].size!=o[2].size&&in(o[1].size,{4,10})&&in(o[2].size,{10,20})); for(auto&q:o) CHECK((int)q.sauces.size()==box_of(q.size).sauces); } // what is dealt
		for(auto&b:BOXES) for(int who=b.size<20?1:2;who<3;who++){ CHECK(start_at(b.size,some(b.sauces),"serve",who)); make(); CHECK(phase=="thanks"&&clean&&g.faults==0); } // every size, with a new batch and from the cabinet
		CHECK(start_at(10,{BBQ,HONEY},"pour",2)); way_({BAG,MOUTH},false); wait(0.4f); g.release(px(MOUTH)); CHECK(step=="pour"&&fill>0&&fill<1&&g.faults==0); // letting go early is no mistake
		make("switch"); tap_(SWITCH[0]); tap_(SWITCH[0]); CHECK(g.faults==5&&step=="switch"); // one mistake, counted once
		make("lift"); way_({VAT-V2(0,6),VAT-V2(0,24)},false); wait(2); g.release(px(pos)); CHECK(g.faults==8&&step=="lift"&&drained==0); // not drained
		way_({VAT-V2(0,6),VAT-V2(0,24)},false); wait(5.1f); g.release(px(pos)); CHECK(step=="back"&&g.faults==8); // drained, and let go: nothing is lost
		make("timer"); tap_(TIMERS[0]); CHECK(g.faults==12&&step=="timer"); make("box"); tap_(BOXES[0].pile); CHECK(g.faults==17&&step=="box");
		make("count"); shut_it(); CHECK(g.faults==22&&!shut); grab(12); CHECK(many()==12&&help()==tell("less")); shut_it(); CHECK(g.faults==27&&!shut); // empty, then too many
		tap_(base().get_center()); tap_(base().get_center()); CHECK(many()==10&&rest()==BATCH-10&&help()==tell("close")); shut_it(); CHECK(shut&&step=="sauce"&&g.faults==27);
		tap_(tub(SOUR)); CHECK(g.faults==32&&got.empty()); tap_(tub(BBQ)); CHECK(got==std::vector<int>{BBQ}); // not ordered; a tap is enough
		tap_(tub(BBQ)); CHECK(got==std::vector<int>{BBQ}&&g.faults==32); tap_(tub(HONEY)); CHECK(step=="carry"&&g.faults==32); // only one of it; the same mistake in the same step
		CHECK(start_at(4,{SOUR},"count")); way_({lies(10)-V2(14,0),lies(14)}); CHECK(many()==5); for(auto&q:put) CHECK(q.from/5==2); // a stroke along a row takes all five
		CHECK(start_at(10,{BBQ,BBQ},"box",2)); n=0; tap_(BOXES[0].pile); CHECK(g.faults==0&&step=="box"); // the lesson is free
	}
	void shots()override{ // a picture of every step, and of what is moving in between
		g.go("nuggets"); wait(0.3f); g.shot("card"); phase="ask"; time=1; g.shot("ask"); start_at(10,{BBQ,HONEY},"knock",2); wait(2); Step last="";
		for(int i=0;i<40&&phase=="work";i++){ if(step!=last) g.shot(step.s); last=step;
			if(step=="pour"){ way_({BAG,MOUTH+V2(10,-10)},false); wait(0.8f); g.shot("pouring"); }
			if(step=="go"){ way_({BASKET-UP,V2(12,80)}); wait(0.1f); g.shot("sliding"); wait(0.3f); continue; }
			if(step=="lift"){ way_({VAT-V2(0,6),VAT-V2(0,24)},false); wait(1); g.shot("draining"); wait(4.1f); g.shot("drained"); g.release(px(pos)); continue; }
			if(step=="tip"){ way_({BASKET-UP,BENCH-UP}); wait(0.3f); g.shot("tipping"); wait(0.8f); continue; }
			if(step=="shelf"){ way_({DESK-V2(0,20),V2(118,120)},false); g.shot("pushing"); }
			if(step=="timer"){ tap_(TIMERS[1]); wait(0.3f); g.shot("started"); wait(1); continue; }
			if(step=="count"){ grab(12); wait(0.3f); g.shot("too_many"); shut_it(); tap_(base().get_center()); tap_(base().get_center()); }
			if(step=="sauce"){ way_({tub(BBQ),V2(120,80)},false); g.shot("a_sauce"); g.release(px(pos)); }
			one(); wait(0.35f); }
		wait(1.5f); g.shot("thanks"); for(auto&b:BOXES){ start_at(b.size,some(b.sauces),"sauce",2); wait(0.3f); g.shot("shut"); }
		start_at(20,{BBQ,SOUR,HONEY},"count",2); grab(20); wait(0.3f); g.shot("twenty"); phase="ask"; time=1; g.shot("ask_20"); start_at(4,{SOUR},"count"); grab(4); wait(0.3f); g.shot("four"); start_at(6,{BBQ},"serve"); wait(0.3f); g.shot("serve_6"); n=0; phase="ask"; advance(); wait(0.5f); g.shot("lesson");
	}
#endif
};
}
Activity*make_nuggets(){return new Nuggets;}
