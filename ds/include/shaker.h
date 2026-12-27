// Shaker Fries (source/shaker.cpp only makes it). Port of outputs/source/shaker.gd: same names, same order, same rules.
// The cartons, live 3D on the PC, are pictures here: r_shaker_* from tools/shaker_art.py, drawn from the same model.
#pragma once
#include "shift.h"
namespace shaker { // a namespace of its own, because rush.cpp uses DUST too
constexpr V2 SLOT[3]={{212,126},{208,118},{180,126}},BAG(72,176); constexpr int MOUTH=94; // BAG: its foot
const char*const PACKS[3]={"pickle","cheddar","pepper"},*const NAMES[3]={"Dill Pickle","Cheddar","Red Pepper"};
constexpr V2 PACK[3]={{146,190},{180,190},{214,190}};
constexpr Color DUST[3][2]={{Color("7cc850"),Color("d8f0a0")},{Color("ffb020"),Color("ffe080")},{Color("e03020"),Color("ff9070")}}; // in the order of PACKS
constexpr Color FRY_EDGE=Color("b86c10"),FRY[2]={Color("f0b030"),Color("ffc848")};
constexpr int LEAST=10,MOST=14; constexpr R2 TEAR(46,30,52,68); // the packet held up large, in front of the bag
const std::vector<std::vector<const char*>> CARDS={{"Customer's Expectations","Hot, fresh fries","The right seasoning","Well shaken"},{"How to Make It","Fries first, then the packet","Tear, pour and fold","Shake it 10 times"}};
inline const char*tell(const Step&s){ static const char*const T[][2]={{"fries","Tip the fries into the bag"},{"pack","Hold the packet from the order over the bag"},{"tear","Swipe across the top to tear it"},{"fold","Swipe down to fold the bag"},{"shake","Shake the bag 10 times, then let go"},{"out","Slide the bag to the counter"},{"serve","Put it on the tray"}}; for(auto&t:T) if(s==t[0]) return t[1]; return ""; }
const char*const OOPS[3]={"Check the order","Keep shaking","Too much! The fries break"};
constexpr int PROP=64; // the carton pictures are this wide and high, with the carton's place in the middle

struct Shaker : Shift {
	std::vector<int> orders={0,1,2}; V2 bag=BAG; bool shut=false,torn=false; int pack=0,strokes=0,side=0; Step pouring=""; // pouring: fries or season
	float edge=0,lean=0; // edge: where the last stroke turned
	int right_pack(){return orders[n];} // the order is the number of its packet in PACKS
	void deal()override{ orders={0,1,2}; shuffle(orders); }
	Str title()override{return "Shaker Fries";} void icon(V2 at)override{g.draw_texture(g.picture("r_icon_shaker"),at);} const std::vector<std::vector<const char*>>&cards()override{return CARDS;} Str ask()override{return "One bag of shaker fries, please!";}
	void begin()override{ scene="table"; bag=BAG; shut=torn=false; pouring=""; strokes=0; lean=0; to("fries"); }
	// --- touches
	bool over_bag(){return fabsf(pos.x-BAG.x)<28&&pos.y<136;}
	void touch(V2 p)override{
		if(step=="fries"){ if(take(SLOT[n]+V2(0,20),40,54,8)) g.bell(99); }
		else if(step=="pack"){ for(int i=0;i<3;i++) if(fabsf(p.x-PACK[i].x)<17&&p.y>150){ pack=i; held=true; grip=V2(0,17); follow(); g.bell(99); } }
		else if(step=="tear"){ held=TEAR.grow(12).has_point(p); edge=p.x; }
		else if(step=="fold"){ held=fabsf(p.x-bag.x)<40&&p.y<140; edge=p.y; }
		else if(step=="shake"){ if(take(bag,60,90,8)) edge=p.x; }
		else if(step.is({"out","serve"})) take(bag,60,90,8);
		if(!held) quiet+=1;
	}
	void drag()override{
		if(step=="fries"){ follow(); if(over_bag()){ pouring="fries"; g.bell(0x16); animate(1.2f,[this]{ pouring=""; good(); to("pack"); }); } }
		else if(step=="pack"){ follow(); if(over_bag()){ if(pack!=right_pack()){ held=false; slip(5,OOPS[0]); } else { good(); to("tear"); } } }
		else if(step=="tear"){ if(fabsf(pos.x-edge)>30){ torn=true; pouring="season"; g.bell(0x45); g.bell(0x1f,20); g.bell(0x1f,45); animate(1.4f,[this]{ pouring=""; good(); to("fold"); }); } }
		else if(step=="fold"){ if(pos.y-edge>22){ shut=true; g.bell(0x46); good(); to("shake"); } }
		else if(step=="shake"){
			bag=V2(clampf(pos.x+grip.x,40,128),clampf(pos.y+grip.y,140,182)); lean=clampf((pos.x-old.x)*0.08f+lean*0.8f,-0.3f,0.3f);
			if((side==0&&fabsf(pos.x-edge)>10)||(pos.x-edge)*side<-14){ // a stroke the other way
				side=pos.x>edge?1:-1; edge=pos.x; strokes++; g.bell(strokes%2?0x20:0x1a); if(strokes==MOST+1) slip(4,OOPS[2]); }
			else if((pos.x-edge)*side>0) edge=pos.x;
		}
		else if(step=="out"){ follow(BAG.y); bag=item; if(out(true)){ bag=V2(196,166); to("serve","counter",1); } }
		else if(step=="serve"){ follow(); bag=item; if(fabsf(bag.x-TRAY.x)<26&&fabsf(bag.y-TRAY.y)<30){ g.bell(106); serve(); } }
	}
	void let_go()override{
		if(step=="shake"){ bag=BAG; lean=0; side=0; if(strokes>=LEAST){ good(); to("out"); } else if(strokes>0) slip(3,OOPS[1]); }
		else if(step=="out") bag=BAG; else if(step=="serve") bag=V2(196,166);
	}
	bool working(float)override{return held;}
	Str help()override{return tell(step);}
	bool goal(V2&at)override{
		bool first=fmodf(time,3)<1.5f; float f=fmodf(time,1.2f)/1.2f;
		if(step=="fries") at=first?SLOT[n]:V2(BAG.x,MOUTH+6); else if(step=="pack") at=first?PACK[right_pack()]-V2(0,17):V2(BAG.x,MOUTH+6);
		else if(step=="tear") at=TEAR.position+V2(4+48*f,11); else if(step=="fold") at=V2(BAG.x,MOUTH+34*f); else if(step=="shake") at=V2(BAG.x+20*sinf(time*7),BAG.y-34);
		else if(step=="serve") at=first?bag-V2(0,30):TRAY; else at=bag-V2(0,30); return true;
	}
	Str status()override{return step=="shake"?f_("Shake   %d / 10",strokes):Str();}
	// --- drawing
	void ground(const char*,float x)override{g.draw_texture(g.picture("r_shaker_table"),V2(x*2,384));}
	void prop(const char*name,V2 at){ at=at.round(); pic(name,at.x-PROP/2,at.y-PROP/2); }
	static const char*upright(float x){return x>196?"r_shaker_0":x>160?"r_shaker_1":x>120?"r_shaker_2":"r_shaker_3";} // turned a little by its place
	void cartons(float x){ // the ones behind first
		for(int i=2;i>n;i--) prop(upright(SLOT[i].x),SLOT[i]+V2(x,0));
		if(step!="fries") return;
		if(pouring=="fries"){ float f=1-busy/1.2f; int turn=(int)roundf(8*smoothstep(0,0.3f,f)); char b[20]; snprintf(b,20,"r_shaker_t%d",turn*15); prop(f>=0.55f?"r_shaker_empty":turn?b:"r_shaker_3",V2(BAG.x+20+x,MOUTH-34)); }
		else { V2 at=held?item-V2(0,20):SLOT[n]; prop(upright(at.x),at+V2(x,0)); }
	}
	void bag_at(V2 at,bool closed,float angle=0){ Tex*t=g.picture(closed?"r_bag_shut":"r_bag_open"); g.draw_set_transform(V2(roundf(at.x)*2,384+roundf(at.y-30)*2),angle); g.draw_texture(t,V2(-t->get_width()/2.0f,60-t->get_height())); g.draw_set_transform(); }
	void packet(int i,float x,float y,float scale=1){ char b[24]; snprintf(b,24,"r_pack_%s",PACKS[i]); pic(b,x,y,WHITE,scale); }
	void props(float x)override{
		g.draw_set_transform(); if(scene=="counter"){ bag_at(bag+V2(x,0),true); return; }
		const Color*dust=DUST[right_pack()]; bag_at(bag+V2(x,0),shut,lean);
		if(!shut&&step!="fries") for(int i=0;i<9;i++){ // the fries looking out of the bag
			float px=BAG.x-17+i*4; int k=(i*5)%7; dot(px,MOUTH-6-k,3,12+k,FRY_EDGE); dot(px,MOUTH-6-k,2,11+k,FRY[i%2]);
			if(step.is({"tear","fold"})&&torn&&busy<0.7f){ dot(px,MOUTH-4-k,1,1,dust[0]); dot(px+1,MOUTH-1-(i*3)%5,1,1,dust[1]); } }
		for(int i=0;i<3;i++){ if((step=="pack"&&held&&pack==i)||(i==right_pack()&&!step.is({"fries","pack"}))) continue; packet(i,PACK[i].x-13,PACK[i].y-34); }
		cartons(x);
		if(step=="pack"&&held) packet(pack,item.x-13,item.y-34);
		if(step=="tear"){
			if(!torn) packet(pack,TEAR.position.x,TEAR.position.y,2);
			else { // upside down over the bag, tapped twice
				char b[28]; snprintf(b,28,"r_pack_%s_torn",PACKS[pack]); Tex*t=g.picture(b); float tap_=roundf(3*fabsf(sinf(busy*9)));
				g.draw_set_transform(V2(BAG.x*2,384+(TEAR.position.y+26+tap_)*2),PI_); g.draw_texture(t,-t->get_size()/2); g.draw_set_transform();
				for(int i=0;i<26;i++){ float f=fmodf(clock*1.8f+i*0.137f,1); dot(BAG.x-9+(i*7)%19,TEAR.position.y+42+f*24,1+i%2,1+i%2,dust[i%2]); } } }
		if(pouring=="fries"){ float f=1-busy/1.2f; for(int i=0;i<14;i++){ float a=(f-0.2f-i*0.035f)*3.2f; if(a>0&&a<1){ V2 at(BAG.x+9-12*a+(i*5)%9-4,MOUTH-32+34*a*a); dot(at.x-1,at.y-1,4,11,FRY_EDGE); dot(at.x,at.y,2,9,FRY[i%2]); } } }
	}
	void carried(V2 at)override{bag_at(at+V2(0,10),true);}
	void ticket()override{ int k=right_pack(); say(NAMES[k],R2(290,100,212,36),24); char b[24]; snprintf(b,24,"r_pack_%s",PACKS[k]); g.draw_texture(g.picture(b),V2(369,144)); for(int i=0;i<LEAST;i++) g.draw_circle(V2(308+19.5f*i,246),7,i<strokes?PINK:Color("d8d8de")); }
	// --- test (on the PC only)
#if defined(PC)||defined(AUTOTEST)
	std::vector<V2> strokes_(int k){ std::vector<V2> l={V2(72,140)}; for(int i=0;i<k;i++) l.push_back(V2(i%2?56:92,140)); return l; }
	void run(int shakes=11){
		g.go("shaker"); wait(0.3f); for(int i=0;i<2;i++){ wait(0.3f); g.tap(423,667); }
		for(int k=0;k<ORDERS;k++){
			CHECK(phase=="ask"&&n==k); wait(0.5f); g.tap(256,600); CHECK(step=="fries"); way_({SLOT[k],V2(74,100)}); wait(1.3f);
			CHECK(step=="pack"); way_({PACK[right_pack()]-V2(0,15),V2(74,100)}); CHECK(step=="tear"); way_({V2(48,40),V2(96,42)}); wait(1.5f);
			CHECK(step=="fold"); way_({V2(72,90),V2(72,125)}); CHECK(step=="shake"&&shut); way_(strokes_(shakes)); CHECK(step=="out"&&strokes==shakes);
			way_({V2(72,140),V2(240,140)}); wait(0.4f); CHECK(step=="serve"); way_({V2(196,140),V2(74,104)}); CHECK(phase=="thanks"); wait(0.5f); g.tap(256,600); }
		CHECK(g.state=="finish");
	}
	void test()override{
		run(); CHECK(g.final_score()==100); run(MOST+2); CHECK(g.final_score()==92); // too hard: free for the first customer, then 4 each
		g.go("shaker"); n=1; phase="work"; begin(); step="pack"; g.age=1; V2 wrong=PACK[(right_pack()+1)%3]; int before=g.faults;
		g.press(V2(wrong.x*2,730)); g.move_pointer(V2(144,580)); CHECK(step=="pack"&&!held&&g.faults==before+5); g.release(V2(144,580));
		step="shake"; shut=true; before=g.faults; way_(strokes_(4)); CHECK(step=="shake"&&strokes==4&&g.faults==before+3); way_(strokes_(7)); CHECK(step=="out"&&strokes==11&&g.faults==before+3); // let go too early, then go on
	}
	void shots()override{ // a picture of every step
		g.go("shaker"); g.shot("card"); orders={0,1,2}; g.age=1; phase="ask"; time=1; g.shot("ask"); phase="work"; begin(); g.shot("fries");
		held=true; pos=V2(120,90); grip=V2(0,17); follow(); g.shot("carry"); held=false; pouring="fries";
		for(int f:{5,10,15,20,30,50,70}){ busy=1.2f*(1-f/100.0f); g.shot(f_("pour%02d",f).c_str()); }
		pouring=""; busy=0; to("pack"); g.shot("pack"); pack=0; to("tear"); g.shot("tear"); torn=true; pouring="season"; busy=0.6f; g.shot("season"); pouring=""; busy=0; to("fold"); g.shot("fold");
		shut=true; to("shake"); held=true; strokes=4; lean=0.3f; bag=V2(90,160); g.shot("shake"); held=false; lean=0; bag=V2(196,166); to("serve","counter",1); slide=0; g.shot("serve"); phase="thanks"; time=1.1f; g.shot("thanks");
		// the other two customers, and a station moving in
		n=1; phase="work"; begin(); quiet=6; g.shot("second"); to("pack"); held=true; pack=2; item=V2(110,120); g.shot("packet"); n=2; begin(); g.shot("third"); held=true; item=V2(185,120); g.shot("lifted"); shut=true; to("out"); bag=V2(196,166); to("serve","counter",1); slide=0.14f; g.shot("slide");
	}
#endif
};
}
