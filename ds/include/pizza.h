// Personal Pizza (source/pizza.cpp only makes it). Port of outputs/source/pizza.gd: same names, same order, same rules. The pattern for the other activities.
#pragma once
#include "shift.h"
namespace pizza { // a namespace of its own, because rush.cpp uses this too
constexpr int S=88; constexpr float EDGE=40,FACE=35; constexpr V2 PAN(150,114),STACK(40,110),POT(31,27),BOARD(63,113),REST(30,34),BOX(196,132),SKIP(217,2);
constexpr R2 START(66,4,124,42); constexpr float ENOUGH=0.85f,REACH=46; constexpr int BELT=104,MIDDLE=128,BAKE=330;
const char*const TUBS[8]={"cheese","pepperoni","sausage","peppers","mushrooms","onions","ham","pineapple"};
struct Kind { const char*id,*title; std::vector<std::pair<int,int>> need; }; // need: topping (number in TUBS), how many
const Kind MENU[5]={{"pepperoni","Pepperoni",{{1,7}}},{"cheese","Cheese",{}},{"sausage","Sausage",{{2,9}}},{"deluxe","Deluxe",{{2,5},{3,5},{4,5},{5,5}}},{"canada","Ham & Pineapple",{{6,6},{7,6}}}};
const std::vector<std::vector<const char*>> CARDS={{"Customer's Expectations","Hot from the oven","The right toppings","Cut in four slices"},{"How to Make It","Sauce, cheese, toppings","Bake it for 5:30","Cut it and box it"}};
inline const char*tell(const Step&s){ static const char*const T[][2]={{"crust","Put a crust on the pan"},{"sauce","Take the ladle. Spread the sauce from the middle out"},{"cheese","Take cheese and sprinkle it all over"},{"tops","Take a topping and move it over the marks"},{"in","Slide the pan to the right"},{"load","Slide the pizza into the oven"},{"timer","Tap the red button to start the timer"},{"fast","Tap Fast Forward"},{"alarm","It is done! Tap the red button"},{"out","Slide the pizza to the right"},{"cut","Pull the cutter along the line"},{"box","Put the pizza into the box"},{"shut","Swipe down to close the box"},{"go","Slide the box to the counter"},{"serve","Put it on the tray"}}; for(auto&t:T) if(s==t[0]) return t[1]; return ""; }
const char*const OOPS[6]={"Check the order","Sauce, then cheese, then toppings","Cover the whole pizza","Stay on the line","Cut all the way across","That is enough of that"};
struct Top { int kind; V2 at; bool operator==(const Top&o)const{return kind==o.kind&&at==o.at;} };
struct Pie { bool crust=false,pan=true; std::vector<u8_> sauce=std::vector<u8_>(S*S),cheese=std::vector<u8_>(S*S); std::vector<Top> tops; float bake=0; int cuts=0; };
// What the PC works out for each pixel with floats is worked out once here, in prepare(), and kept as whole numbers.
struct Look { u8_ ring; int8_t light; u8_ grain,swirl,pool,strand,burn; }; // ring: 0 outside, 1 black, 2 rim of the pan, 3 pan, 4 dark edge, 5 rim, 6 face

struct Pizza : Shift {
	std::vector<Look> looks; std::vector<int> orders={0,0,0}; Pie pie; Image face,bare,shown[3]; int cover=0,whole=0,holding=-1; V2 place=PAN; float left=0; int cuts=0; bool cutting=false,shut=false; int from=0; float along=0;
	const Kind&now(){return MENU[orders[n]];}
	void deal()override{ std::vector<int> k={1,2,3,4}; shuffle(k); orders={0,k[0],k[1]}; }
	Str title()override{return "Personal Pizza";} void icon(V2 at)override{g.draw_texture(g.picture("r_icon_pizza"),at);} const std::vector<std::vector<const char*>>&cards()override{return CARDS;} Str ask()override{return "One personal pizza, please!";}
	void prepare()override{
		if(looks.empty()){
			std::vector<u8_> grain(S*S); u32_ q=5; for(auto&v:grain){ q=q*1664525+1013904223; v=q>>24; } looks.resize(S*S);
			auto patch=[&](int x,int y,float size,int skip){ float a=(0.8f*x+0.6f*y)/size,b=(0.8f*y-0.6f*x+60)/size,u=smoothstep(0,1,a-floorf(a)),v=smoothstep(0,1,b-floorf(b)); int i=skip+(int)b*31+(int)a; return lerpf(lerpf(grain[i],grain[i+1],u),lerpf(grain[i+31],grain[i+32],u),v)/255; };
			for(int y=0;y<S;y++) for(int x=0;x<S;x++){ Look&k=looks[y*S+x]; V2 at(x-S/2+0.5f,y-S/2+0.5f); float r=at.length(),li=(-at.x-at.y)/(r+1)*0.09f; k.grain=grain[y*S+x];
				k.ring=r>43.5f?0:r>42.4f?1:r>EDGE?2:r>39.2f?4:r>FACE?5:6; k.light=(int)(li*256*(k.ring==2?3:2)); k.swirl=k.ring==6?(int)(255*(0.5f+0.5f*sinf(r*1.1f-at.angle()))):0;
				k.strand=grain[((x+y)/3*37+(x-y+S)*5)%(S*S)]; k.pool=k.ring>=5?Color::u(patch(x,y,5,0)+maxf(0,r-29)*0.09f):0; k.burn=k.ring>=5?Color::u(patch(x,y,6,3000)):0; }
			whole=0; for(auto&k:looks) whole+=k.ring==6; Pie one; one.crust=true; one.pan=false; bare.create(S,S); paint(one,bare);
		}
		for(int i=0;i<3;i++){ Pie one; one.crust=true; one.pan=false; std::fill(one.sauce.begin(),one.sauce.end(),1); one.cheese=one.sauce; one.bake=1; one.tops=marks(MENU[orders[i]]); shown[i].create(S,S); paint(one,shown[i]); }
	}
	void begin()override{ pie=Pie(); face.create(S,S); repaint(); cover=0; holding=-1; left=0; cuts=0; cutting=shut=false; place=PAN; scene="table"; to("crust"); }
	// --- the pizza
	void good()override{ Shift::good(); g.ttl=0; }
	static std::vector<Top> marks(const Kind&k){ int many=0; for(auto&e:k.need) many+=e.second; std::vector<Top> l; for(int i=0;i<many;i++){ float r=30*sqrtf((i+0.4f)/many); l.push_back({k.need[i%k.need.size()].first,(V2::from_angle(i*2.39996f+0.6f)*r).round()}); } return l; }
	static Color lit(Color c,int k){return k>0?c.mix(Color::raw(255,255,255),k):c.mix(Color::raw(0,0,0),-k);}
	Color shade(const Pie&one,int x,int y,int hot){ // hot: 0 to 256
		const Look&k=looks[y*S+x];
		if(k.ring<4||!one.crust){ if(!one.pan||!k.ring) return CLEAR; if(k.ring==1) return BLACK; if(k.ring==2) return lit(Color("a8a8b4"),k.light); return (x+y)%2?Color("70707c"):Color("666672"); }
		if(k.ring==4) return Color("8a6434").mix(Color("5c3010"),hot); if(k.ring==5) return lit(Color("f4dcae").mix(Color("d8923c"),mini(256,hot*(140+179*k.burn/255)>>8)),k.light);
		int i=y*S+x; Color c=k.grain<237?Color("f8e8c0").mix(Color("e8c080"),hot):Color("e4c890"); if(one.sauce[i]) c=k.grain<242?Color("d03a1c").mix(Color("b02c10"),k.swirl):Color("7c2010");
		if(one.cheese[i]&&k.strand+((k.pool-k.strand)*hot>>8)<184+(30*hot>>8)){ Color raw=k.strand<77?Color("fff6cc"):k.strand<140?Color("ffe898"):Color("e8c468"),melted=k.pool<115?Color("fff2cc"):k.pool<173?Color("fbe2a4"):Color("f0b868"); int burn=k.burn+k.grain*2/25;
			if(burn>206) melted=Color("a85420"); else if(burn>183) melted=Color("d4843c"); else if(burn>171) melted=Color("f0bc70"); c=raw.mix(melted,hot); }
		return c;
	}
	void paint(const Pie&one,Image&im,int x0=0,int y0=0,int x1=S,int y1=S){
		int hot=(int)(one.bake*256); for(int y=y0;y<y1;y++) for(int x=x0;x<x1;x++){ Color c=shade(one,x,y,hot); im.put(x,y,c.a?c.px():0); }
		for(auto&p:one.tops) drop(im,p,one.bake>0.5f);
		for(int k=0;k<one.cuts;k++) for(int t=-39;t<40;t++) for(int w=0;w<2;w++) im.put(k==0?S/2-1+w:S/2+t,k==0?S/2+t:S/2-1+w,(w?Color("6c3410"):Color("fff0c0")).px()); im.touch();
	}
	Tex*top(int k){ char b[24]; snprintf(b,24,"r_top_%s",TUBS[k]); return g.picture(b); }
	void drop(Image&im,const Top&p,bool baked){ Tex*t=top(p.kind); int X=(int)p.at.x+S/2-t->w/2,Y=(int)p.at.y+S/2-t->h/2; for(int y=0;y<t->h;y++) for(int x=0;x<t->w;x++){ u16_ c=t->at(x,y); if(c) im.set_pixel(X+x,Y+y,baked?Color::of(c).mix(Color("7a3010"),61):Color::of(c)); } }
	void repaint(){ paint(pie,face); }
	void spread(std::vector<u8_>&mask,int wide){
		int ax=(int)roundf(pos.x-PAN.x)+S/2,ay=(int)roundf(pos.y-PAN.y)+S/2,x0=clampi(ax-wide,0,S),x1=clampi(ax+wide,0,S),y0=clampi(ay-wide,0,S),y1=clampi(ay+wide,0,S),before=cover;
		for(int y=y0;y<y1;y++) for(int x=x0;x<x1;x++){ int i=y*S+x; if(!mask[i]&&(x-ax)*(x-ax)+(y-ay)*(y-ay)<wide*wide&&looks[i].ring==6){ mask[i]=1; cover++; } }
		if(cover==before) return; quiet=0; bool sauce=step=="sauce"; if(before==0||before*6/whole!=cover*6/whole) g.bell(sauce?0x44:101);
		if(cover>=whole*ENOUGH){ std::fill(mask.begin(),mask.end(),1); cover=0; holding=-1; repaint(); good(); if(sauce) to("cheese"); else to(waiting().empty()?"in":"tops"); } else paint(pie,face,x0,y0,x1,y1);
	}
	std::vector<Top> waiting(){ std::vector<Top> l; for(auto&p:marks(now())) if(!in(p,pie.tops)) l.push_back(p); return l; }
	int has(int k){ int c=0; for(auto&p:pie.tops) c+=p.kind==k; return c; }
	// --- touches
	static V2 tub(int i){return V2(87+48*(i%4),14+26*(i/4));} bool on_pizza(V2 at,float far=46){return pos.distance_to(at)<far;} void hold(V2 at){held=true;grip=at-pos;item=at;}
	void touch(V2 p)override{
		if(step=="crust"){ if(on_pizza(STACK,44)){ held=true; grip=V2(); follow(); g.bell(99); } }
		else if(step.is({"sauce","cheese","tops"})) rail(p);
		else if(step=="in"){ if(on_pizza(PAN,48)) hold(PAN); }
		else if(step.is({"load","out"})){ if(fabsf(p.x-place.x)<40&&fabsf(p.y-BELT)<30) hold(place); }
		else if(step.is({"timer","alarm"})){ if(START.has_point(p)){ g.bell(0x0f); good(); if(step=="timer"){ left=BAKE; to("fast"); } else { g.hush(); g.bell(0x18); animate(0.9f,[this]{ place=V2(223,BELT); to("out"); }); } } }
		else if(step=="fast"){ if(R2(SKIP-V2(6,6),V2(46,48)).has_point(p)){ g.bell(0x0f); good(); to("clock"); } }
		else if(step=="cut"){ if(p.distance_to(REST-V2(0,14))<26||p.distance_to(end(-1))<18||p.distance_to(end(1))<18){ held=true; cutting=false; g.bell(99); drag(); } }
		else if(step=="box"){ if(on_pizza(BOARD)) hold(BOARD); }
		else if(step=="shut"){ if(fabsf(p.x-BOX.x)<56&&p.y<BOX.y){ held=true; grip=p; } }
		else if(step.is({"go","serve"})){ if(fabsf(p.x-place.x)<54&&fabsf(p.y-place.y)<50) hold(place); }
		if(!held&&busy<=0) quiet+=1;
	}
	void rail(V2 p){
		if(p.distance_to(POT)<32||(step=="sauce"&&cover>0&&on_pizza(PAN,FACE))){ if(step=="sauce"){ held=true; g.bell(99); drag(); } return; }
		if(step=="cheese"&&cover>0&&on_pizza(PAN,FACE)){ held=true; drag(); return; }
		for(int i=0;i<8;i++) if(fabsf(p.x-tub(i).x)<24&&fabsf(p.y-tub(i).y)<13){
			if(wanted(i)){ held=true; holding=i; g.bell(99); } else if(step=="sauce"||(step=="cheese"&&i!=0)) slip(4,OOPS[1]);
			else { bool on=i==0; for(auto&e:now().need) on|=e.first==i; if(on) g.message(OOPS[5]); else slip(5,OOPS[0]); } return; }
	}
	bool wanted(int k){ if(step=="cheese") return k==0; if(step=="tops") for(auto&p:waiting()) if(p.kind==k) return true; return false; } // holding_for() on the PC
	V2 end(int side){return BOARD+(cuts==0?V2(0,REACH*side):V2(REACH*side,0));}
	void drag()override{
		if(step=="crust"){ follow(); if(item.distance_to(PAN)<26){ pie.crust=true; repaint(); g.bell(105); good(); to("sauce"); } }
		else if(step=="sauce") spread(pie.sauce,10); else if(step=="cheese") spread(pie.cheese,12);
		else if(step=="tops"){ for(auto&p:waiting()) if(p.kind==holding&&pos.distance_to(PAN+p.at)<9){ pie.tops.push_back(p); drop(face,p,false); face.touch(); g.bell(101); quiet=0; if(waiting().empty()){ held=false; good(); to("in"); return; } }
			if(!wanted(holding)){ held=false; good(); } }
		else if(step=="in"){ follow(); place=V2(maxf(item.x,PAN.x-20),PAN.y); if(out(true)){ place=V2(34,BELT); to("load","oven",1); } }
		else if(step=="load"){ follow(); place=V2(clampf(item.x,30,80),BELT); if(place.x>62){ g.bell(0x6d); animate(0.9f,[this]{ place=V2(MIDDLE,BELT); good(); to("timer"); }); } }
		else if(step=="out"){ follow(); place=V2(maxf(item.x,215),BELT); if(out(true)){ place=BOARD; pie.pan=false; repaint(); to("cut","cut",1); } }
		else if(step=="cut") cut();
		else if(step=="box"){ follow(); place=item; if(item.distance_to(BOX)<24){ place=BOX; g.bell(105); good(); to("shut"); } }
		else if(step=="shut"){ if(pos.y-grip.y>22){ shut=true; g.bell(0x47); good(); to("go"); } }
		else if(step=="go"){ follow(); place=V2(maxf(item.x,BOX.x-20),BOX.y); if(out(true)){ place=V2(190,150); to("serve","counter",1); } }
		else if(step=="serve"){ follow(); place=item; if(fabsf(place.x-TRAY.x)<26&&fabsf(place.y-TRAY.y)<28){ g.bell(106); serve(); } }
	}
	void cut(){
		V2 d=pos-BOARD; float t=cuts==0?d.y:d.x,off=fabsf(cuts==0?d.x:d.y);
		if(!cutting){ for(int s:{-1,1}) if(pos.distance_to(end(s))<13){ cutting=true; from=s; along=REACH*s; g.bell(0x26); } return; }
		if(off>13){ held=false; cutting=false; slip(4,OOPS[3]); return; } if((t-along)*from<0){ along=t; quiet=0; }
		if(along*from<-38){ cuts++; pie.cuts=cuts; cutting=false; repaint(); g.bell(0x45); good(); if(cuts==2) to("box"); }
	}
	void let_go()override{
		if(step.is({"sauce","cheese"})){ holding=-1; if(cover>0) slip(3,OOPS[2]); } else if(step=="tops") holding=-1; else if(step=="in") place=PAN; else if(step=="load") place=V2(34,BELT); else if(step=="out") place=V2(223,BELT);
		else if(step=="cut"){ if(cutting){ cutting=false; slip(3,OOPS[4]); } } else if(step=="box") place=BOARD; else if(step=="go") place=BOX; else if(step=="serve") place=V2(190,150);
	}
	bool working(float dt)override{
		if(step=="clock"){ left=maxf(0,left-dt*60); float hot=snappedf(1-left/BAKE,0.125f); if(hot!=pie.bake){ pie.bake=hot; repaint(); } if(left<=0){ g.bell(0x11); to("alarm"); } return true; }
		return held&&!step.is({"sauce","cheese","tops","cut"});
	}
	Str help()override{return tell(step=="clock"?Step("fast"):step);}
	bool goal(V2&at)override{
		bool first=fmodf(time,3)<1.5f; float f=fmodf(time,1.5f)/1.5f;
		if(step=="crust") at=first?STACK:PAN; else if(step=="sauce") at=first?POT:PAN+V2::from_angle(f*TAU*2)*FACE*f; else if(step=="cheese") at=first?tub(0):PAN+V2(24*sinf(f*TAU*2),50*f-25);
		else if(step=="tops"){ auto p=waiting(); if(p.empty()) return false; at=first?tub(p[0].kind):PAN+p[0].at; } else if(step=="in") at=PAN; else if(step.is({"load","out","go"})) at=place;
		else if(step.is({"timer","alarm"})) at=V2(163,25); else if(step=="fast") at=SKIP+V2(17,18); else if(step=="cut") at=end(-1).lerp(end(1),f); else if(step=="box") at=first?BOARD:BOX; else if(step=="shut") at=V2(BOX.x,64+40*f); else if(step=="serve") at=first?place:TRAY; else return false; return true;
	}
	Str status()override{ int c=mini(100,(int)(100*cover/(whole*ENOUGH))); return step=="sauce"?f_("Sauce   %d / 100",c):step=="cheese"?f_("Cheese   %d / 100",c):step=="cut"?f_("Cuts   %d / 2",cuts):Str(); }
	// --- drawing
	void pizza_at(V2 at){g.draw_texture_rect(&face,R2((at.x-S/2)*2,384+(at.y-S/2)*2,S*2,S*2));}
	void on_belt(V2 at){ R2 r((at.x-32)*2,384+(at.y-12)*2,128,44); g.draw_texture_rect(&face,R2(r.position+V2(0,6),r.size),Color(0.2f,0.2f,0.24f)); g.draw_texture_rect(&face,r); }
	void ground(const char*st,float x)override{
		Step s=st; g.draw_texture(g.picture(s=="table"?"r_pizza":s=="oven"?"r_oven":"r_cut"),V2(x*2,384)); if(s!="oven") return;
		V2 at=place; if(step=="load"&&busy>0) at.x=lerpf(MIDDLE,62,busy/0.9f); if(step=="alarm"&&busy>0) at.x=lerpf(223,MIDDLE,busy/0.9f); if(scene=="oven") on_belt(at+V2(x,0));
		if(step=="clock") for(int k=0;k<5;k++) for(int y=0;y<8;y++) dot(x+90+18*k+roundf(3*sinf(y*0.9f+clock*9+k)),62+y*4,2,2,Color(1,0.8f,0.4f,0.45f));
		g.draw_texture(g.picture("r_oven_front"),V2(x*2,384)); bool lit=step!="alarm"||fmodf(clock,0.6f)<0.4f; int t=(int)ceilf(left); say(f_("%d:%02d",t/60,t%60),R2((x+76)*2,384+26,124,48),40,lit?Color("ff6a6a"):Color("4a2028"),1,'c',round_font());
		if(step.is({"fast","clock"})) pic(step=="clock"?"r_skip_on":"r_skip",x+SKIP.x,SKIP.y);
	}
	void props(float x)override{ g.draw_set_transform(); if(scene=="table") at_table(x); else if(scene=="cut") at_board(x); else if(scene=="counter") pic("r_pbox_small",roundf(place.x+x)-38,roundf(place.y)-20); }
	void at_table(float x){
		pizza_at(place+V2(x,0));
		if(step=="tops") for(auto&p:waiting()){ V2 at=(PAN+p.at)*2+V2(0,384); if(holding<0){ Tex*t=top(p.kind); g.draw_texture(t,(at-t->get_size()/2).round(),Color(1,1,1,0.5f)); } else if(p.kind==holding){ g.draw_arc(at,9,0,TAU,16,Color(1,1,1,0.9f),4); g.draw_arc(at,9,0,TAU,16,PINK,2); } }
		if(!held) return;
		if(step=="crust") g.draw_texture_rect(&bare,R2((item.x-S/2)*2,384+(item.y-S/2)*2,S*2,S*2)); else if(step=="sauce") pic("r_ladle",pos.x-11,pos.y-30);
		else if(step=="cheese"){ for(int i=0;i<16;i++) dot(pos.x-10+(i*7)%19,pos.y-12+(i*5)%13+fmodf(clock*40+i*3,8),3,1,i%3?Color("fff6cc"):Color("e8b850")); }
		else if(step=="tops"&&holding>=0){ char b[24]; snprintf(b,24,"r_top_%s",TUBS[holding]); for(V2 v:{V2(-9,-14),V2(1,-17),V2(-4,-9)}) pic(b,pos.x+v.x,pos.y+v.y); }
	}
	void at_board(float x){
		if(shut){ pic("r_pbox_shut",roundf(place.x+x)-50,place.y-47); pic("r_cutter",x+REST.x-10,REST.y-44); return; }
		pic("r_pbox_open",x+BOX.x-50,BOX.y-86); pizza_at(place+V2(x,0));
		if(step=="cut"){ for(int i=-REACH;i<=REACH;i+=6){ V2 at=BOARD+(cuts==0?V2(0,i):V2(i,0)); dot(at.x-1+x,at.y-1,3,3,WHITE); dot(at.x+x,at.y,2,2,PINK); }
			if(cutting) for(int i=-39;i<40;i++) if(i*from>along*from){ V2 at=BOARD+(cuts==0?V2(0,i):V2(i,0)); dot(at.x-1+x,at.y-1,2,2,Color("6c3410")); } }
		V2 tool=REST; if(step=="cut"&&held){ tool=pos; if(cutting) tool=BOARD+(cuts==0?V2(0,along):V2(along,0)); } pic("r_cutter",x+roundf(tool.x)-10,roundf(tool.y)-44);
	}
	void carried(V2 at)override{pic("r_pbox_small",at.x-38,roundf(at.y)-20);}
	void ticket()override{
		auto&o=now(); say(o.title,R2(290,100,212,36),24); int many=o.need.size(),row=0; g.draw_texture_rect(&shown[n],R2(many?299:351,152,88,88));
		for(auto&e:o.need){ float y=196+(row-(many-1)/2.0f)*32; Tex*t=top(e.first); g.draw_texture(t,(V2(415,y)-t->get_size()/2).round()); int k=phase=="work"?has(e.first):0; say(f_("%d / %d",k,e.second),R2(432,y-15,66,30),20,k==e.second?PINK:INK); row++; }
	}
	// --- test (on the PC only)
#if defined(PC)||defined(AUTOTEST)
	std::vector<V2> spiral(V2 a){ std::vector<V2> l={a}; for(int i=0;i<70;i++) l.push_back(PAN+V2::from_angle(i*0.32f)*minf(31,i*0.55f)); return l; }
	std::vector<V2> rows(V2 a){ std::vector<V2> l={a}; for(int i=0;i<5;i++){ int s=i%2?1:-1; l.push_back(PAN+V2(-32*s,-30+15*i)); l.push_back(PAN+V2(32*s,-30+15*i)); } return l; }
	void lay(int k){ std::vector<V2> l={tub(k)}; for(auto&p:waiting()) if(p.kind==k) l.push_back(PAN+p.at); way_(l); }
	void one(){ // plays the step that is on
		if(step=="crust") way_({STACK,PAN}); else if(step=="sauce") way_(spiral(POT)); else if(step=="cheese") way_(rows(tub(0))); else if(step=="tops"){ for(auto&e:now().need) lay(e.first); } else if(step=="in") way_({PAN,V2(245,114)}); else if(step=="load"){ way_({place,V2(90,BELT)}); wait(1); }
		else if(step=="timer") g.tap(326,434); else if(step=="fast") g.tap(468,424); else if(step=="clock") wait(5.7f); else if(step=="alarm"){ g.tap(326,434); wait(1); } else if(step=="out") way_({place,V2(250,BELT)}); else if(step=="cut") way_({end(-1),end(1)}); else if(step=="box") way_({BOARD,BOX});
		else if(step=="shut") way_({V2(BOX.x,66),V2(BOX.x,110)}); else if(step=="go") way_({BOX,V2(250,132)}); else if(step=="serve") way_({place,TRAY}); }
	void make(const char*until=""){ for(int i=0;i<30;i++){ if(phase!="work"||step==until) return; Step a=step; int c=cuts; one(); wait(0.35f); if(phase=="work"&&step==a&&cuts==c){ printf("stuck at %s %s %d / %d\n",a.s,now().id,cover,whole); g.problems++; return; } } }
	void run(bool late){ g.go("pizza"); wait(0.3f); for(int i=0;i<2;i++){ wait(0.3f); g.tap(423,667); } for(int k=0;k<ORDERS;k++){ CHECK(phase=="ask"&&n==k); wait(0.5f); g.tap(256,600); CHECK(phase=="work"&&step=="crust"); if(late&&k==2) wait(5.1f); make(); CHECK(phase=="thanks"&&pie.cuts==2&&pie.bake==1&&shut); wait(0.2f); if(phase=="thanks"&&time<=0.4f) wait(0.3f); g.tap(256,600); } CHECK(g.state=="finish"); }
	bool start_at(int k,const char*until){ g.go("pizza"); g.age=1; n=1; orders[1]=k; prepare(); phase="ask"; advance(); slide=0; make(until); return step==until&&g.faults==0; }
	void test()override{
		run(false); CHECK(g.final_score()==100); run(true); CHECK(g.final_score()==100-HELP); for(int k=0;k<5;k++){ CHECK(start_at(k,"serve")); CHECK(pie.tops.size()==marks(MENU[k]).size()); make(); CHECK(phase=="thanks"&&clean&&g.faults==0); }
		CHECK(start_at(3,"sauce")); g.tap(px(tub(0))); g.tap(px(tub(1))); CHECK(g.faults==4&&step=="sauce"); way_({POT,PAN,PAN+V2(12,0)}); CHECK(g.faults==7&&cover>0&&step=="sauce"); way_(spiral(PAN)); CHECK(step=="cheese"&&g.faults==7);
		CHECK(start_at(3,"tops")); g.tap(px(tub(1))); CHECK(g.faults==5&&holding==-1&&!held); lay(5); CHECK(has(5)==5&&step=="tops"); g.tap(px(tub(5))); CHECK(g.faults==5&&!held);
		CHECK(start_at(1,"cut")); way_({end(-1),BOARD,BOARD+V2(25,0)}); CHECK(cuts==0&&g.faults==4); way_({end(1),BOARD}); CHECK(cuts==0&&g.faults==7); way_({REST-V2(0,10),end(-1),end(1)}); CHECK(cuts==1); way_({end(1),end(-1)}); CHECK(cuts==2&&step=="box"&&g.faults==7);
	}
	void shots()override{ // a picture of every step
		g.go("pizza"); wait(0.3f); g.shot("card"); phase="ask"; time=1; g.shot("ask"); start_at(3,"crust"); Step last=""; for(int i=0;i<30&&phase=="work";i++){ if(step!=last) g.shot(step.s); last=step; if(step=="cheese"){ way_(spiral(tub(0)),false); g.shot("cheese_half"); } if(step=="cut"&&cuts==0){ way_({end(-1),BOARD},false); g.shot("cutting"); g.release(px(end(1))); } one(); wait(0.35f); } wait(1.5f); g.shot("thanks"); n=0; phase="ask"; advance(); wait(0.5f); g.shot("lesson");
	}
#endif
};
}
