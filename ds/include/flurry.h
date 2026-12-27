// McFlurry (source/flurry.cpp only makes it). Port of outputs/source/flurry.gd: same names, same order, same rules.
// For rush.cpp: set orders, n, level, given (shots on the PC), mixed, syrup (and classic, spoon), then call cup_at(). Toppings are numbers in TOPS, syrups in SAUCES.
#pragma once
#include "shift.h"
namespace flurry {
constexpr float HEAD[2]={52,108}; constexpr int NOZZLE=57,REST=108,TIP=53,TALL=33,WIDE=28,FOOT=20; constexpr V2 MIXER(180,108),RACK(234,108); // the soft serve heads, where a cup stands, the mixer, the spoon holder
constexpr float LINE=0.8f,LOW=0.72f,HIGH=0.9f,SECONDS=6;
const char*const TOPS[6]={"cookie","candy","berry","honey","nut","mint"}; constexpr V2 WELLS[6]={V2(154,43),V2(195,43),V2(234,43),V2(154,72),V2(195,72),V2(234,72)};
const char*const SAUCES[3]={"choc","caramel","straw"}; constexpr V2 CONES[3]={V2(22,60),V2(66,60),V2(111,60)};
struct Flavour { const char*title; int syrup; Color tint; int many; Color bits[4]; };
const Flavour FLAVOURS[4]={{"Cookies",0,Color("cdbfb6"),3,{Color("2a1a16"),Color("54382e"),Color("f4eee2")}},{"Candy",1,Color("f4e2c4"),4,{Color("e02424"),Color("2468d8"),Color("28a040"),Color("f0b020")}},{"Strawberry",2,Color("fbc4d0"),2,{Color("d81838"),Color("f04058")}},{"Honeycomb",1,Color("f6dca0"),2,{Color("e8961c"),Color("c87010")}}};
constexpr Color SAUCE[3]={Color("4a2410"),Color("d88820"),Color("e83058")}; constexpr Color CREAM("fffdf6");
const char*const STATUS[2]={"READY","CLEANING"}; const char*const SIZES[2]={"Small","Regular"};
const std::vector<std::vector<const char*>> CARDS={{"Customer's Expectations","Cold and creamy","The right toppings","Mixed to the bottom"},{"How to Make It","Fill the cup to the line","Small: 2 shots, regular: 3","Syrup, then blend"},{"Which McFlurry?","1990s","Today",""}};
inline const char*tell(const Step&s){ static const char*const T[][2]={{"cup","Take a cup to the machine that is ready"},{"fill","Press and hold. Let go at the line"},{"go","Slide the cup to the right"},{"tops","Tap the topping on the order"},{"syrup","Now add the syrup"},{"return","Slide the cup back to the left"},{"mixer","Put the cup under the mixer"},{"spoon","Clip the spoon onto the mixer"},{"blend","Hold the cup and move it up and down"},{"wood","Give them a wooden spoon"},{"out","Slide the cup to the counter"},{"serve","Put it on the tray"}}; for(auto&t:T) if(s==t[0]) return t[1]; return ""; }
const char*const OOPS[7]={"This one is cleaning. Use the other!","A little more","Too full!","Check the order","That is too many","Not enough yet","Keep going"};
struct Order { int kind=0,size=1,broken=-1; };
struct Dice { // Godot's RandomNumberGenerator, so that every bit of topping lies where it does on the PC
	uint64_t state=0; static constexpr uint64_t INC=(1442695040888963407ull<<1)|1; Dice(uint64_t seed){ roll(); state+=seed; roll(); }
	u32_ roll(){ uint64_t o=state; state=o*6364136223846793005ull+INC; u32_ x=((o>>18)^o)>>27; int r=o>>59; return x>>r|x<<((-r)&31); }
	float randf(){ u32_ z=roll(); return z?ldexpf((float)(roll()|0x80000001u),-32-__builtin_clz(z)):0; }
};

struct Flurry : Shift {
	std::vector<Order> orders=std::vector<Order>(3); bool classic=true; V2 cup; int head=0; float level=0; bool pouring=false; int given=0; bool syrup=false; int adding=-1; // adding: what is falling into the cup, 0 to 5 a topping, 6 to 8 a syrup
	float mixed=0,stirring=0; int up=1; float turn_y=0; bool clipped=false; const char*spoon=""; // spoon: the one that stays in the cup
	const Order&now(){return orders[n];}
	void deal()override{ std::vector<int> k={1,2,3}; shuffle(k); int broken=1+randi()%2; orders.assign(3,Order()); for(int i=0;i<2;i++) orders[i+1]={k[i],(int)(randi()%2),broken==i+1?(int)(randi()%2):-1}; } // one of the later customers comes while a head is being cleaned
	void prepare()override{classic=g.get_value("classic_spoon",1);}
	Str title()override{return "McFlurry";} void icon(V2 at)override{g.draw_texture(g.picture("r_icon_flurry"),at);} const std::vector<std::vector<const char*>>&cards()override{return CARDS;} Str ask()override{return "One McFlurry, please!";}
	void begin()override{ level=0; given=0; syrup=false; adding=-1; mixed=stirring=0; pouring=clipped=false; spoon=""; scene="machine"; to("cup"); }
	int need(){return 2+now().size;} int right_syrup(){return FLAVOURS[now().kind].syrup;}
	static R2 side(int i){return R2(98+140*i,526,132,130);}
	void card_press(V2 p)override{
		if(page==2&&time>0.25f) for(int i=0;i<2;i++) if(side(i).has_point(p)){ classic=i==0; g.set_value("classic_spoon",classic); g.save(); g.bell(2); return; }
		Shift::card_press(p);
	}
	// --- touches
	void touch(V2 p)override{
		if(step=="cup"){ if(p.y>134&&p.y<180&&p.x<130){ held=true; grip=V2(0,14); follow(); g.bell(99); } }
		else if(step=="fill"){ if(fabsf(p.x-HEAD[head])<28&&p.y<122){ held=pouring=true; g.bell(104); } }
		else if(step.is({"go","return","mixer","out","serve"})){ if(take(cup,40,48,8)) quiet=0; }
		else if(step=="tops") top(p);
		else if(step.is({"spoon","wood"})){ if(fabsf(p.x-RACK.x)<22&&p.y>40&&p.y<122){ held=true; grip=V2(); follow(); g.bell(99); } }
		else if(step=="blend"){ if(take(cup,44,52,8)){ turn_y=p.y; quiet=0; } }
	}
	void top(V2 p){
		for(int k=0;k<6;k++) if(fabsf(p.x-WELLS[k].x)<19&&fabsf(p.y-WELLS[k].y)<14){
			if(k!=now().kind) slip(5,OOPS[3]); else if(given>=need()) slip(4,OOPS[4]); else { adding=k; g.bell(101); animate(0.55f,[this]{ given++; adding=-1; }); } return; }
		for(int k=0;k<3;k++) if(fabsf(p.x-CONES[k].x)<21&&fabsf(p.y-CONES[k].y)<30){
			if(k!=right_syrup()) slip(5,OOPS[3]); else if(given<need()) slip(4,OOPS[5]); else { adding=6+k; g.bell(0x44); animate(1,[this]{ syrup=true; adding=-1; good(); to("return"); }); } return; }
		quiet+=1;
	}
	void drag()override{
		if(step=="cup"){ follow(); for(int i=0;i<2;i++) if(fabsf(item.x-HEAD[i])<18&&item.y>66&&item.y<124){
			if(now().broken==i){ held=false; slip(4,OOPS[0]); return; } head=i; cup=V2(HEAD[i],REST); g.bell(105); good(); to("fill"); return; } }
		else if(step.is({"go","out"})){ follow(scene=="machine"?REST:150); cup=item; if(out(true)){ if(step=="go"){ cup=V2(100,150); to("tops","tops",1); } else { cup=V2(200,150); to("serve","counter",1); } } }
		else if(step=="return"){ follow(150); cup=item; if(out(false)){ cup=V2(HEAD[head],REST); to("mixer","machine",-1); } }
		else if(step=="mixer"){ follow(REST+4); cup=item; if(fabsf(cup.x-MIXER.x)<16){ cup=MIXER; g.bell(105); good(); to("spoon"); } }
		else if(step=="spoon"){ follow(); if(fabsf(pos.x-MIXER.x)<16&&pos.y<90){ clipped=true; g.bell(0x6b); good(); to("blend"); } }
		else if(step=="blend"){ float before=cup.y; cup.y=clampf(pos.y+grip.y,REST-20,REST);
			if(fabsf(pos.y-turn_y)>7&&(pos.y-turn_y)*up>0){ up=-up; turn_y=pos.y; stirring=0.7f; g.bell(up>0?0x58:0x59); } // a stroke the other way
			else if((pos.y-turn_y)*up<0) turn_y=pos.y; if(cup.y!=before) quiet=0; }
		else if(step=="wood"){ follow(); if(fabsf(pos.x-cup.x)<20&&pos.y>30&&pos.y<REST){ spoon="wood"; good(); to("out"); } }
		else if(step=="serve"){ follow(); cup=item; if(fabsf(cup.x-TRAY.x)<24&&fabsf(cup.y-TRAY.y)<26){ g.bell(106); serve(); } }
	}
	void let_go()override{
		if(step=="fill"){ pouring=false; g.hush(); if(level<LOW) g.message(OOPS[1]); else if(level<=HIGH){ good(); to("go"); } else spill(); }
		else if(step.is({"go","mixer"})) cup=V2(HEAD[head],REST); else if(step=="out") cup=MIXER; else if(step=="return") cup=V2(100,150); else if(step=="serve") cup=V2(200,150);
		else if(step=="blend"){ cup=MIXER; slip(3,OOPS[6]); }
	}
	void spill(){ held=pouring=false; g.hush(); slip(4,OOPS[2]); level=LINE; to("go"); } // the trainer wipes off the rest
	bool working(float dt)override{
		if(step=="fill"&&pouring&&held){ level+=dt/2.6f; if(level>1.04f) spill(); return true; }
		if(step=="blend"&&held){ stirring-=dt; if(stirring>0){ mixed+=dt; if(mixed>=SECONDS){ cup=MIXER; good(); if(classic){ clipped=false; spoon="plastic"; } to(classic?"out":"wood"); } return true; } } // the 1990s spoon lets go of the mixer and stays in the cup
		return held&&step!="blend";
	}
	Str help()override{return tell(step=="tops"&&given>=need()?Step("syrup"):step);}
	bool goal(V2&at)override{
		bool first=fmodf(time,3)<1.5f;
		if(step=="cup") at=first?V2(26,152):V2(HEAD[now().broken==0?1:0],94); else if(step=="fill") at=V2(HEAD[head],44); else if(step=="tops") at=given<need()?WELLS[now().kind]:CONES[right_syrup()];
		else if(step=="spoon") at=first?RACK-V2(0,30):V2(MIXER.x,56); else if(step=="wood") at=first?RACK-V2(0,30):cup-V2(0,20); else if(step=="mixer") at=first?cup-V2(0,16):MIXER-V2(0,20); else if(step=="serve") at=first?cup-V2(0,16):TRAY; else at=cup-V2(0,16); return true;
	}
	Str status()override{return step=="blend"?f_("Blend   %.1f / 6 s",mixed):Str();}
	// --- drawing
	void spoon_pic(const char*which,float x,float y){ char b[24]; snprintf(b,24,"r_spoon_%s",which); pic(b,x,y); }
	void ground(const char*st,float x)override{
		bool machine=!strcmp(st,"machine"); g.draw_texture(g.picture(machine?"r_machine":"r_tops"),V2(x*2,384)); if(!machine) return;
		for(int i=0;i<2;i++){ bool cleaning=now().broken==i,blink=!cleaning||fmodf(clock,1)<0.6f; say(STATUS[cleaning],R2((x+HEAD[i]-19)*2,402,76,26),14,blink?(cleaning?Color("ff6a6a"):Color("7dff9a")):Color("5a2a34")); }
		const char*kind_=step.is({"wood","out","serve"})&&!classic?"wood":classic?"plastic":"metal"; for(int i=0;i<3;i++) if(!(i==1&&held&&step.is({"spoon","wood"}))) spoon_pic(kind_,x+222+7*i,64+2*(i%2));
	}
	static float inner(float row){return FOOT/2.0f-1+(WIDE-FOOT)/2.0f*row/TALL;} // half the width of the cup, `row` pixels above its foot
	// The PC draws the cup from some two hundred small boxes. Here what is solid (cream, bits, sides) is painted into one small picture, and only when it changes.
	struct Bit { float over,in,late,across; }; Bit bits[36]; Image face; struct Look { int n=-1,kind=0,tall=0,given=0; float stir=0; bool operator==(const Look&)const=default; } painted; int diced=-1;
	static constexpr int W=32,H=40; // the cup's foot is at 16, 40
	void fill_(int x,int y,int w,int h,u16_ c){ for(int j=maxi(0,y+H);j<mini(H,y+H+h);j++) for(int i=maxi(0,x+W/2);i<mini(W,x+W/2+w);i++) face.put(i,j,c); }
	void paint(const Look&l){
		if(diced!=l.n){ diced=l.n; Dice d(7+l.n); for(auto&b:bits){ b.over=d.randf()*5-1; b.in=d.randf(); b.late=d.randf()*0.6f; b.across=d.randf(); } }
		if(!face.w) face.create(W,H); face.fill(CLEAR); painted=l; int tall=l.tall; const Flavour&f=FLAVOURS[l.kind]; Color cream=CREAM.lerp(f.tint,l.stir); u16_ c=cream.px(),dark=cream.darkened(0.08f).px(),fold=cream.darkened(0.1f).px();
		for(int row=1;row<tall;row++){ int half=(int)roundf(inner(row))-1; fill_(-half,-1-row,half*2,1,c); fill_(half-3,-1-row,3,1,dark); }
		if(tall>8){ static const int8_t HALF[6]={11,10,8,6,4,2}; for(int i=0;i<6;i++) fill_(-HALF[i],-1-tall-i,HALF[i]*2,1,i%3!=2?c:fold); } // the swirl on top
		for(int i=0,many=mini(36,l.given*12);i<many;i++){ const Bit&b=bits[i]; float row=lerpf(tall+b.over,2+b.in*(tall+1),smoothstep(0,1,clampf(l.stir*1.6f-b.late,0,1))),half=row<tall?inner(row)-3:9-(row-tall)*1.5f; // first on top, then all through it
			fill_((int)floorf(b.across*(2*half-1)-half+0.5f),(int)floorf(-1-row+0.5f),2,i%2?2:1,f.bits[i%f.many].px()); }
		for(int row=0;row<TALL;row++){ int half=(int)roundf(inner(row))+1; fill_(-half,-1-row,1,1,BLACK.px()); fill_(half-1,-1-row,1,1,BLACK.px()); } fill_(-FOOT/2,-1,FOOT,1,BLACK.px()); face.touch();
	}
	void cup_at(V2 at){
		int x=(int)roundf(at.x),y=(int)roundf(at.y); float stir=clampf(mixed/SECONDS,0,1); int tall=(int)(minf(level,1)*(TALL-1)); Look l{n,now().kind,tall,given,stir}; if(!(l==painted)) paint(l);
		dot(x-WIDE/2,y-TALL,WIDE,2,Color("9fb4c4")); for(int row=0;row<TALL;){ int half=(int)roundf(inner(row)),e=row+1; while(e<TALL&&(int)roundf(inner(e))==half) e++; dot(x-half,y-e,half*2,e-row,Color("dfeaf2",0.75f)); row=e; }
		if(*spoon) spoon_pic(spoon,x-3,y-TALL-24); // behind the ice cream
		g.draw_texture(&face,V2((x-W/2)*2,384+(y-H)*2));
		if(syrup||adding==6+right_syrup()){ static const int8_t WAVE[22]={0,2,1,-2,-2,0,2,0,-2,-2,1,2,0,-2,-1,1,2,0,-2,-1,2,2}; float part=syrup?1:1-busy; Color c(SAUCE[right_syrup()],1-0.75f*stir); // WAVE: int(3*sin(i*1.3))
			for(int i=0;i<(int)(22*part);i++) dot(x-10+(i*7)%20,y-1-tall-3+WAVE[i],3,1,c); for(int i=0;i<4;i++){ int h=(int)((3+i%2*4)*part*(1+stir)); if(h>0) dot(x-9+6*i,y-tall+1,1,h,c); } }
		for(int i=0;i<3;i++){ int half=(int)roundf(inner(7+i)); dot(x-half,y-10+i,half*2,1,i<2?Color("e02020"):Color("ffcb48")); }
		dot(x-9,y-28,1,16,Color(1,1,1,0.8f)); dot(x-WIDE/2-1,y-TALL-1,WIDE+2,1,BLACK);
	}
	void props(float)override{
		const char*mine=classic?"plastic":"metal";
		if(step=="cup"){ if(held) cup_at(item); }
		else if(step=="fill"){
			if(pouring){ float end=REST-2-minf(level,1)*(TALL-1); dot(HEAD[head]-3,NOZZLE,6,end-NOZZLE,BLACK); int beat=(int)(clock*30); Color dark=CREAM.darkened(0.12f); for(int y=NOZZLE;y<=(int)end;y++) dot(HEAD[head]-2+roundf(sinf(y*0.5f-clock*14)),y,4,1,(y+beat)%5?CREAM:dark); }
			cup_at(cup); float y=REST-1-LINE*(TALL-1); for(int i=0;i<6;i++) dot(HEAD[head]+(i<3?-26:4)+i*4,y,3,2,PINK); // the line to fill to
		} else if(step=="tops"){
			cup_at(cup); char b[24];
			if(adding>=0&&adding<6){ float f=1-busy/0.55f; const Flavour&k=FLAVOURS[adding%4]; snprintf(b,24,"r_scoop_%s",TOPS[adding]); pic(b,cup.x-13,cup.y-68+4*sinf(f*PI_)); for(int i=0;i<7;i++) dot(cup.x-8+(i*5)%16,cup.y-52+minf(24,f*42+(i%3)*4),2,2,k.bits[i%k.many]); }
			else if(adding>=6){ float sway=roundf(7*sinf(clock*12)); snprintf(b,24,"r_syrup_%s",SAUCES[adding-6]); pic(b,cup.x-17+sway,cup.y-90); dot(cup.x-1+sway,cup.y-46,2,10,SAUCE[adding-6]); }
		} else if(step=="blend"){ stick(mine,V2(MIXER.x,TIP),true); cup_at(cup); }
		else if(step.is({"spoon","wood"})){ if(clipped) stick("metal",V2(MIXER.x,TIP),false); cup_at(cup); if(held) stick(step=="wood"?"wood":mine,item-V2(0,4),false); }
		else { if(step.is({"out","serve"})&&clipped&&scene=="machine") stick("metal",V2(MIXER.x,TIP),false); cup_at(cup); }
	}
	void stick(const char*which,V2 at,bool spins){
		char b[24]; snprintf(b,24,"r_spoon_%s",which); Tex*t=g.picture(b); float w=12; if(spins&&held&&stirring>0){ static const float TURN[4]={12,7,3,7}; w=TURN[(int)(clock*24)%4]; } // turning: it looks narrower and wider
		g.draw_texture_rect(t,R2(roundf(at.x-w/2)*2,384+roundf(at.y)*2,w*2,t->get_height()));
	}
	void carried(V2 at)override{cup_at(at+V2(0,4));}
	void swatch(V2 from,bool well,V2 at,float k){ // a piece of the topping table as a small picture
		R2 r=well?R2(from-V2(13,7),V2(26,14)):R2(from-V2(13,18),V2(26,36)); g.draw_rect(R2(at-V2(2,2),r.size*k+V2(4,4)),BLACK); g.draw_texture_rect_region(g.picture("r_tops"),R2(at,r.size*k),R2(r.position*2,r.size*2)); }
	void ticket()override{
		auto&o=now(); say(FLAVOURS[o.kind].title,R2(290,100,212,36),24); say(SIZES[o.size],R2(290,132,212,30),20,PINK); swatch(WELLS[o.kind],true,V2(306,184),2);
		say(!lesson()&&quiet<=g.HINT_AFTER?Str("× ?"):f_("× %d",need()),R2(362,182,50,32),24); swatch(CONES[right_syrup()],false,V2(434,172),1.6f);
		for(int i=0;i<(lesson()?need():given);i++) g.draw_circle(V2(314+18*i,238),6,i<given?PINK:Color("d8d8de")); if(syrup) g.draw_circle(V2(455,246),6,PINK); // shots so far
	}
	void draw_page()override{
		if(page<2){ Shift::draw_page(); return; } g.draw_rect(R2(132,524,50,120),Color("fbfbfb")); // no check marks here
		for(int i=0;i<2;i++){ R2 b=side(i); bool on=classic==(i==0); g.box(b.position.x,b.position.y,b.size.x,b.size.y,on?PINK:Color("cdcdcd")); g.box(b.position.x+4,b.position.y+4,b.size.x-8,b.size.y-8,on?Color("ffe4f0"):WHITE);
			say(CARDS[2][i+1],R2(b.position+V2(6,4),V2(b.size.x-12,34)),22,on?PINK:INK); V2 at=(b.position-V2(0,384))/2+V2(27,19); if(i==0) pic("r_spoon_plastic",at.x,at.y-1); else { pic("r_spoon_metal",at.x-9,at.y-1); pic("r_spoon_wood",at.x+9,at.y-1); } }
	}
	// --- test (on the PC only)
#if defined(PC)||defined(AUTOTEST)
	void stroke(V2 a,V2 b){ g.press(px(a)); for(int i=0;i<8;i++) g.move_pointer(px(a.lerp(b,(i+1)/8.0f))); g.release(px(b)); }
	void run(bool late=false){ // plays all three customers without a mistake; late waits for help once with every step of the last one
		g.go("flurry"); wait(0.3f); for(size_t i=0;i<CARDS.size();i++){ wait(0.3f); g.tap(423,667); }
		for(int k=0;k<ORDERS;k++){
			CHECK(phase=="ask"&&n==k); wait(0.5f); g.tap(256,600); CHECK(phase=="work"&&step=="cup"); if(late&&k==2) wait(5.1f);
			stroke(V2(26,152),V2(HEAD[now().broken==0?1:0],94)); CHECK(step=="fill"); g.press(V2(HEAD[head]*2,480)); wait(2.1f); g.release(V2(HEAD[head]*2,480)); CHECK(step=="go");
			stroke(cup-V2(0,10),V2(240,100)); CHECK(step=="tops"); wait(0.4f); for(int i=0,m=need();i<m;i++){ g.tap(px(WELLS[now().kind])); wait(0.6f); } CHECK(given==need());
			g.tap(px(CONES[right_syrup()])); wait(1.1f); CHECK(step=="return"); stroke(cup-V2(0,10),V2(15,140)); wait(0.4f); stroke(cup-V2(0,10),MIXER-V2(0,10)); CHECK(step=="spoon"); stroke(V2(234,80),V2(182,60)); CHECK(step=="blend");
			g.press(V2(360,570)); for(int i=0;i<60;i++){ g.move_pointer(V2(360,i%2?540:570)); wait(0.15f); if(step!="blend") break; } g.release(V2(360,570));
			if(!classic){ CHECK(step=="wood"); stroke(V2(234,80),V2(180,90)); } CHECK(step=="out"&&!strcmp(spoon,classic?"plastic":"wood"));
			stroke(cup-V2(0,10),V2(240,100)); wait(0.4f); stroke(cup-V2(0,10),TRAY-V2(0,10)); CHECK(phase=="thanks"); wait(0.5f); g.tap(256,600);
		} CHECK(g.state=="finish");
	}
	void test()override{
		for(int old_way:{1,0}){ g.set_value("classic_spoon",old_way); run(); CHECK(g.final_score()==100&&classic==(bool)old_way); }
		run(true); CHECK(g.final_score()==100-HELP); g.set_value("classic_spoon",1);
		// Mistakes: free in the lesson, and counted once for each step after it.
		g.go("flurry"); phase="ask"; advance(); slide=0; step="tops"; touch(WELLS[5]); CHECK(g.faults==0); n=1; begin(); step="tops"; touch(WELLS[5]); touch(WELLS[5]); CHECK(g.faults==5&&given==0&&!clean);
		touch(CONES[right_syrup()]); CHECK(g.faults==9&&!syrup); begin(); orders[1].broken=0; g.age=1; g.press(V2(52,690)); g.move_pointer(V2(104,570)); CHECK(step=="cup"&&g.faults==13); g.release(V2(104,570)); // the syrup before all the shots
		orders[1].broken=-1; head=0; to("fill"); g.press(V2(104,480)); for(int i=0;i<180;i++) g._process(1/60.0f); CHECK(step=="go"&&level==LINE&&g.faults==17); g.release(V2(104,480));
	}
	void shots()override{ // a picture of every step: a small one with the 1990s spoon, then today's spoons, a head that is being cleaned
		auto hold=[&](V2 a,V2 b){ g.press(px(a)); for(int i=0;i<8;i++) g.move_pointer(px(a.lerp(b,(i+1)/8.0f))); wait(0.05f); };
		for(int k=0;k<2;k++){
			g.set_value("classic_spoon",!k); g.go("flurry"); orders[1]={1,0,-1}; orders[2]={2,1,0}; wait(0.3f); if(!k) g.shot("card"); page=2; time=0; g.shot("spoons"); n=k?2:0; phase="ask"; time=1; if(!k) g.shot("ask"); advance(); wait(1); g.shot("cup");
			V2 to_(HEAD[now().broken==0],94); hold(V2(26,152),V2(80,150)); g.shot("cup_held"); g.release(px(V2(80,150))); stroke(V2(26,152),to_); g.press(px(V2(HEAD[head],48))); wait(1); g.shot("fill"); wait(1.1f); g.shot("line"); g.release(px(V2(HEAD[head],48))); wait(0.1f);
			hold(cup-V2(0,10),V2(150,100)); g.shot("go"); g.move_pointer(px(V2(240,100))); wait(0.14f); g.shot("slide"); g.release(px(V2(240,100))); wait(0.3f); g.tap(px(WELLS[5])); g.shot("wrong"); for(int i=0,m=need();i<m;i++){ g.tap(px(WELLS[now().kind])); wait(0.3f); if(!i) g.shot("shot"); wait(0.3f); }
			wait(1.6f); g.shot("tops"); g.tap(px(CONES[right_syrup()])); wait(0.6f); g.shot("syrup"); wait(0.5f); stroke(cup-V2(0,10),V2(15,140)); wait(0.4f); g.shot("mixer"); stroke(cup-V2(0,10),MIXER-V2(0,10)); hold(V2(234,80),V2(215,75)); g.shot("spoon"); g.move_pointer(px(V2(182,60))); g.release(px(V2(182,60)));
			g.press(V2(360,570)); for(int i=0;i<60&&step=="blend";i++){ g.move_pointer(V2(360,i%2?540:570)); wait(0.15f); if(i==3||i==20||i==36) g.shot("blend"); } g.release(V2(360,570)); if(k){ hold(V2(234,80),V2(205,85)); g.shot("wood"); g.move_pointer(px(V2(180,90))); g.release(px(V2(180,90))); }
			wait(0.1f); g.shot("out"); stroke(cup-V2(0,10),V2(240,100)); wait(0.4f); g.shot("serve"); stroke(cup-V2(0,10),TRAY-V2(0,10)); wait(1.5f); g.shot("thanks");
		} g.set_value("classic_spoon",1);
	}
#endif
};
}
