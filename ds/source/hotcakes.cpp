// Hotcakes. Port of outputs/source/hotcakes.gd: same names, same order, same rules.
// Different from the PC: a hotcake is painted with whole numbers from a table made once (Dough), and only the last LOOKS pictures are kept.
#include "shift.h"
namespace {
constexpr int S=54,LOOKS=24; constexpr float R=25; constexpr V2 BOWL(100,116),SACK(32,60),JUG(112,56),WHISK(178,64),GUN(219,162),SHELF(27,136),REST(196,172); // sack, jug, whisk, gun: by the middle of their lower edge
constexpr float LINE[2]={0.74f,1.12f},STIR=700,FILL=1.1f,FAST_=12,READY=60/FAST_,DONE=50/FAST_,WAIT=8; // water that is right, pixels of stirring, seconds of pouring, first and second side, how long a hotcake may wait
constexpr V2 MARKS[6]={V2(84,122),V2(146,122),V2(208,122),V2(84,72),V2(146,72),V2(208,72)};
constexpr R2 CLOCK(146,4,104,36); constexpr V2 BOX(95,111),KIT(216,112),SPOT(30,116); // the open tray, the clear bag, where the turner with the hotcakes waits
const std::vector<Step> FOOD={"sausage","eggs","muffin","hash"},BINS={"syrup","butter","fork","jelly","ketchup"},SET={"syrup","butter","fork"};
enum { PLAIN,SAUSAGE,DOUBLE }; const char*const MENU[3][2]={{"Hotcakes","Hotcakes, please!"},{"Hotcakes & Sausage","Hotcakes and sausage, please!"},{"Hotcakes for Two","Two orders of hotcakes, please!"}};
const std::vector<std::vector<const char*>> CARDS={{"Customer's Expectations","Hot and golden brown","Three in every order","Syrup and butter"},{"How to Make It","Pour three rounds of batter","Turn them when they bubble","Pack, seal and serve"}};
const char*tell(const Step&s){ static const char*const T[][2]={{"powder","Pour the hotcake mix into the bowl"},{"water","Hold the tap. Let go when the water is at the red line"},{"add","Pour all the water into the bowl"},{"whisk","Stir until there are no lumps. Do not whip it"},{"fill","Pour the batter into the dispenser"},
	{"timer","Tap the timer to start it"},{"pour","Hold the dispenser still over a mark until it is full"},{"wait","Wait until bubbles cover the top"},{"turn","Swipe up under a hotcake to turn it"},{"brown","Wait until the other side is golden"},{"lift","Swipe up again to lift it off"},
	{"go","Slide the hotcakes to the right"},{"tray","Put the hotcakes into the tray"},{"side","Add the sausage"},{"shut","Swipe down to close the lid"},{"kit","Put syrup, butter and cutlery into the bag"},{"seal","Pull the sealer down"},{"out","Slide the tray to the counter"},{"serve","Put it on the tray"}}; for(auto&t:T) if(s==t[0]) return t[1]; return ""; }
const char*const OOPS[9]={"Check the order","Too much water! Try again","There are still lumps in it","Fill the whole mark","Wait for the bubbles","The other side is not done yet","Too dark! Turn it sooner","Too dark! Lift it sooner","That is enough of that"},*const SIGNS[2]={"Turn Hotcakes","Remove Hotcakes"};
struct Cake { V2 at; float fill=0,t=0; int side=0; float over=0,dark=0,turn=0; bool gone=false,burnt=false; };
struct Hole { int8_t x,y; u8_ when,size; }; // when: heat, 0 to 240
struct Dough { int16_t r; int8_t light; u8_ row; }; // r: sixteenths of a pixel from the middle; light: 64 is 1; row: which row of colours (1: speck, 2: the middle)
struct Look { u32_ key=0,used=0; Image im; };
Color hexmix(const char*a,const char*b,int k){return Color(a).mix(Color(b),k);}

struct Hotcakes : Shift {
	std::vector<Dough> dough; std::vector<Hole> holes; std::vector<std::unique_ptr<Look>> looks; u32_ turn_=0; Image gold,mark; int trace[42][2],lump[30][2]; // 256 is a pixel
	std::vector<int> orders={0,0,0}; V2 place; float water=0,stirred=0; std::vector<Cake> cakes; int under=-1,spent=-1; float low=0; V2 tool=REST; std::vector<float> stack,tray; // stack: on the turner, how dark each one is
	bool meat=false,shut=false,sealed=false; std::vector<Step> kit; int portion=0; Step holding="";
	int now(){return orders[n];}
	void deal()override{ std::vector<int> k={SAUSAGE,DOUBLE}; shuffle(k); orders={PLAIN,k[0],k[1]}; }
	Str title()override{return "Hotcakes";} void icon(V2 at)override{g.draw_texture(g.picture("r_icon_hotcakes"),at);} const std::vector<std::vector<const char*>>&cards()override{return CARDS;}
	Str ask()override{return MENU[now()][1];} int portions(){return now()==DOUBLE?2:1;} int need(){return 3*portions();}
	void begin()override{
		water=0; stirred=0; cakes.clear(); for(int i=0;i<need();i++){ Cake c; c.at=MARKS[i]; cakes.push_back(c); } tool=REST; stack.clear(); portion=0; holding=""; empty_table();
		if(n==0){ scene="mix"; place=SACK; to("powder"); } else { scene="grill"; place=SHELF; to("timer"); } // the opening crew mixes the batter once for the whole morning
	}
	void empty_table(){ tray.clear(); meat=shut=sealed=false; kit.clear(); }
	void good()override{ Shift::good(); g.ttl=0; } // an old remark does not stay into the next step

	// --- the hotcakes
	void prepare()override{
		if(!dough.empty()) return;
		u32_ q=11; auto rnd=[&]{ q=q*1664525+1013904223; return (q>>8)/16777216.0f; };
		for(int i=0;i<110;i++){ float r=sqrtf(rnd())*(R-3); V2 p=(V2::from_angle(i*2.39996f)*r).round(); Hole h; h.x=(int)p.x; h.y=(int)p.y; h.when=(int)ceilf(240*clampf(1-0.62f*r/R+rnd()*0.25f-0.15f,0.2f,0.97f)); h.size=(int)(rnd()*3); holes.push_back(h); }
		dough.resize(S*S);
		for(int y=0;y<S;y++) for(int x=0;x<S;x++){ Dough&k=dough[y*S+x]; bool speck=rnd()>=0.75f; V2 at(x-S/2+0.5f,y-S/2+0.5f); float l=at.length(),a=at.angle(),r=l+0.35f*sinf(a*3+1)+0.25f*sinf(a*7);
			k.r=(int)(r*16+0.5f); k.light=(int)(64*(-at.x-at.y)/(l+1)); k.row=(speck?1:0)|(l<3.5f?2:0); }
		gold.create(S,S); paint(gold,14,12,1,0);
		mark.create(S,S); for(int y=0;y<S;y++) for(int x=0;x<S;x++){ float l=V2(x-S/2+0.5f,y-S/2+0.5f).length(); if(l>R-0.75f&&l<R+0.75f) mark.set_pixel(x,y,WHITE); }
		for(int i=0;i<3;i++) for(int k=0;k<14;k++) { V2 v=V2::from_angle(i*0.5f+k*0.13f)*(256*(14+9*i)); trace[i*14+k][0]=v.x; trace[i*14+k][1]=v.y; }
		for(int i=0;i<30;i++){ V2 v=V2::from_angle(i*2.4f)*(256*(5+5.8f*sqrtf(i))); lump[i][0]=v.x; lump[i][1]=v.y; }
	}
	// The picture of a hotcake: side 0 is wet batter with its bubbles, side 1 is browned. fill: 0 to 14, heat: 0 to 12, dark: 0 to 6
	const Image*look(float fill,float heat,int side,float dark){
		int f=(int)ceilf(fill*14),h=(int)ceilf(heat*12),d=(int)ceilf(dark*6); if(side==1&&f==14&&h==12&&d==0) return &gold; // the upper screen shows this one, so it always stays
		u32_ key=1|f<<4|h<<8|side<<12|d<<16; Look*old=nullptr; turn_++;
		for(auto&l:looks){ if(l->key==key){ l->used=turn_; return &l->im; } if(!old||l->used<old->used) old=l.get(); }
		if((int)looks.size()<LOOKS){ looks.push_back(std::make_unique<Look>()); old=looks.back().get(); old->im.create(S,S); }
		old->key=key; old->used=turn_; paint(old->im,f,h,side,d); return &old->im;
	}
	void paint(Image&im,int fill,int heat,int side,int dark){
		// Colours only depend on how far a pixel is from the edge (d, sixteenths), so they are worked out once for each distance. Only the rim has light and shadow.
		static Color tone[4][66]; static u16_ flat[4][66]; int wide=(int)(R*16*sqrtf(fill/14.0f)+0.5f);
		for(int i=0;i<66;i++) for(int row=0;row<4;row++){ int d=i*2; Color c; 
			if(side==0){ if(row){ tone[row][i]=tone[0][i]; flat[row][i]=flat[0][i]; continue; } // it dries from the edge
				c=hexmix("fdf0c8","f4dca4",heat*179/12); if(d<16+80*heat/12) c=c.mix(Color("e8c484"),64+128*heat/12).mix(Color("5c2c10"),dark*205/6); }
			else { c=row&1?Color("e4aa56"):Color("dc9c44"); if(row&2) c=c.mix(Color("b06c28"),128); else if(d>128) c=c.mix(Color("cc8434"),77); if(d<64) c=c.mix(Color("f4d49c"),(64-d)*4); c=c.mix(Color("4c200c"),dark*218/6); }
			tone[row][i]=c; flat[row][i]=c.px(); }
		u16_ rim=(side||heat*10>36?Color("7c4c20"):Color("a88c5c")).px(); const Dough*k=dough.data(); u16_*o=im.direct;
		for(int i=0;i<S*S;i++,k++,o++){ int d=wide-k->r; if(d<0) *o=0; else if(d<16) *o=rim; else if(d<48){ int l=k->light; Color c=tone[k->row][d>>1]; *o=(l>0?c.mix(WHITE,side?l*51>>6:l):c.mix(BLACK,side?-l*51>>6:-l*46>>6)).px(); } else *o=flat[k->row][d>=130?65:d>>1]; }
		if(side==0&&fill>=14){ static constexpr u16_ A=Color("a06c34").px(),B=Color("b88448").px(),C=Color("c89858").px(),W=Color("fff8e0").px();
			for(auto&h:holes){ if(heat*20<h.when) continue; int x=h.x+S/2,y=h.y+S/2; im.put(x,y,A); if(h.size>0){ im.put(x+1,y,B); im.put(x,y+1,C); } if(h.size>1){ im.put(x,y+1,A); im.put(x+1,y+1,B); im.put(x+1,y+2,W); } im.put(x,y-1,W); } }
		im.touch();
	}
	const Image*golden(float dark=0){return look(1,1,1,dark);}
	bool ready_(const Cake&c){return c.fill>=1&&c.turn<=0&&!c.gone&&c.t>=(c.side==0?READY:DONE);} float patience(){return WAIT*portions();}
	int poured(){ int k=0; for(auto&c:cakes) k+=c.fill>=1; return k; } int turned(){ int k=0; for(auto&c:cakes) k+=c.side==1; return k; }
	void cook(float dt){
		for(auto&c:cakes){ if(c.fill<1||c.gone) continue; if(c.turn>0){ c.turn=maxf(0,c.turn-dt); continue; }
			bool before=ready_(c); c.t+=dt; if(ready_(c)&&!before) g.bell(c.side?0x5a:0x54);
			if(ready_(c)&&step=="cook"){ c.over+=dt; if(c.over>patience()) c.dark=minf(1,(c.over-patience())/6+0.35f); } } // nothing burns while batter is still being poured
	}

	// --- touches
	bool near(V2 at,float wide=30){return pos.distance_to(at)<wide;}
	void pick(V2 at,float wide,float high){ if(take(at,wide,high,10)) g.bell(99); }
	void lay_hand(){ held=true; grip=V2(); g.bell(99); }
	void touch(V2 p)override{
		if(step=="powder") pick(SACK,64,64);
		else if(step=="water"){ if(fabsf(p.x-JUG.x-8)<44&&p.y<64){ held=true; g.bell(0x0f); } }
		else if(step=="add") pick(JUG,56,64);
		else if(step=="timer"){ if(CLOCK.grow(8).has_point(p)){ g.bell(0x0f); good(); to("pour"); } }
		else if(step=="whisk"){ if(take(WHISK,40,72,8)||near(BOWL,46)){ if(!held){ held=true; grip=V2(); } g.bell(99); } } // or straight into the bowl
		else if(step=="fill"){ if(near(BOWL,54)) lay_hand(); }
		else if(step=="pour"){ if(take(SHELF,56,84,10)) g.bell(99); else for(auto&c:cakes) if(c.fill<1&&near(c.at,26)) lay_hand(); if(held) place=pos+grip; }
		else if(step=="cook"){ under=spent=-1; low=p.y; for(int i=0;i<(int)cakes.size();i++) if(!cakes[i].gone&&near(cakes[i].at,27)) under=i; if(p.y>46){ held=true; tool=p; g.bell(99); } } // the turner comes to the finger
		else if(step=="go"){ if(near(tool,46)) grab(tool); }
		else if(step=="tray"){ if(near(place,46)) grab(place); }
		else if(step=="side"){ if(p.y<46) pick_from(FOOD,(int)((p.x-2)/63),meat?std::vector<Step>{}:std::vector<Step>{"sausage"}); }
		else if(step=="kit"){ if(p.y>146) pick_from(BINS,(int)(p.x/51),missing()); }
		else if(step=="shut"){ if(fabsf(p.x-BOX.x)<72&&p.y<110&&p.y>44){ held=true; grip=p; } }
		else if(step=="seal"){ if(p.x>168&&p.y>38&&p.y<96){ held=true; grip=p; } }
		else if(step=="out"){ if(fabsf(p.x-place.x)<72&&fabsf(p.y-place.y)<48) grab(place); }
		else if(step=="serve"){ if(fabsf(p.x-place.x)<52&&fabsf(p.y-place.y)<44) grab(place); }
		if(!held&&busy<=0&&!(step=="cook"&&waiting())) quiet+=1;
	}
	std::vector<Step> missing(){ std::vector<Step> l; for(auto&k:SET) if(!in(k,kit)) l.push_back(k); return l; }
	void grab(V2 at){ held=true; grip=at-pos; item=at; g.bell(99); }
	void pick_from(const std::vector<Step>&list,int i,const std::vector<Step>&wanted){
		if(i<0||i>=(int)list.size()) return; Step k=list[i]; if(in(k,wanted)){ held=true; holding=k; g.bell(99); } else if(in(k,SET)) g.message(OOPS[8]); else slip(5,OOPS[0]);
	}
	bool over_bowl(){return fabsf(item.x-BOWL.x)<44&&item.y>62;}
	void drag()override{
		if(step=="powder"){ follow(150); if(over_bowl()){ g.bell(0x1f); g.bell(0x1f,25); animate(1,[this]{ good(); to("water"); }); } }
		else if(step=="add"){ follow(150); if(over_bowl()){ g.bell(0x55); g.bell(0x55,30); animate(1.2f,[this]{ good(); to("whisk"); }); } }
		else if(step=="whisk"){ if(near(BOWL,46)){ float far=pos.distance_to(old); if((int)(stirred/90)!=(int)((stirred+far)/90)) g.bell(0x1a); stirred+=far; quiet=0; if(stirred>=STIR){ good(); to("fill"); } } }
		else if(step=="fill"){ if(pos.x>172){ g.bell(0x55); animate(1,[this]{ good(); place=SHELF; to("timer","grill",1); }); } }
		else if(step=="pour") place=pos+grip;
		else if(step=="cook") stroke();
		else if(step=="go"){ follow(); tool=V2(maxf(item.x,60),item.y); if(out(true)){ place=SPOT; good(); to("tray","table",1); } }
		else if(step=="tray"){ follow(); place=item; if(fabsf(place.x-BOX.x)<36&&fabsf(place.y-BOX.y)<36){ int k=mini(3,stack.size()); tray.assign(stack.begin(),stack.begin()+k); stack.erase(stack.begin(),stack.begin()+k); place=SPOT; g.bell(0x35); good(); to(now()==SAUSAGE?"side":"shut"); } }
		else if(step=="side"){ if(fabsf(pos.x-BOX.x)<62&&fabsf(pos.y-BOX.y)<36){ meat=true; holding=""; g.bell(0x3b); good(); to("shut"); } }
		else if(step=="shut"){ if(pos.y-grip.y>20){ shut=true; g.bell(0x47); good(); to("kit"); } }
		else if(step=="kit"){ if(fabsf(pos.x-KIT.x)<38&&fabsf(pos.y-KIT.y)<34){ kit.push_back(holding); holding=""; held=false; g.bell(101); good(); if(kit.size()==SET.size()) to("seal"); } }
		else if(step=="seal"){ if(pos.y-grip.y>12){ g.bell(0x0f); animate(0.8f,[this]{ sealed=true; g.bell(0x46); good(); portion++; if(portion<portions()){ empty_table(); to("tray"); } else { place=BOX; to("out"); } }); } }
		else if(step=="out"){ follow(BOX.y+10); place=V2(maxf(item.x,BOX.x-20),BOX.y); if(out(true)){ place=V2(190,150); to("serve","counter",1); } }
		else if(step=="serve"){ follow(); place=item; if(fabsf(place.x-TRAY.x)<26&&fabsf(place.y-TRAY.y)<28){ g.bell(106); serve(); } }
	}
	void stroke(){ // the turner turns or lifts a hotcake when it is pushed up under it
		tool=pos; low=maxf(low,pos.y); if(spent>=0&&!near(cakes[spent].at,30)){ spent=-1; low=pos.y; } if(low-pos.y<9) return;
		for(int i=0;i<(int)cakes.size();i++){ Cake&c=cakes[i]; if(i==spent||c.gone||c.turn>0||!near(c.at,27)) continue;
			if(!ready_(c)){ if(i==under){ held=false; slip(4,c.side?OOPS[5]:OOPS[4]); return; } continue; } // going past it does not count
			if(c.dark>0) slip(4,c.side?OOPS[7]:OOPS[6]); else g.ttl=0;
			spent=i; under=-1; low=pos.y; quiet=0;
			if(c.side==0){ c.side=1; c.turn=0.5f; c.t=0; c.over=0; g.bell(0x3a); }
			else { c.gone=true; stack.push_back(c.dark); g.bell(0x3b); if((int)stack.size()==need()){ held=false; good(); to("go"); return; } }
			if(!c.gone) c.dark=0; if(c.side==1&&!c.gone&&g.ttl>0&&g.note==OOPS[6]) c.burnt=true; }
	}
	void let_go()override{
		if(step=="water"){ if(water>=LINE[0]){ good(); to("add"); } } else if(step=="whisk"){ if(stirred>STIR*0.1f) slip(3,OOPS[2]); }
		else if(step=="pour"){ place=SHELF; for(auto&c:cakes) if(c.fill>0&&c.fill<1){ slip(3,OOPS[3]); break; } }
		else if(step=="cook"){ if(under>=0&&spent<0&&near(cakes[under].at,30)) g.message(help()); tool=V2(clampf(tool.x,70,220),clampf(tool.y,70,176)); } // only tapped
		else if(step=="go") tool=V2(146,120); else if(step=="tray") place=SPOT; else if(step.is({"side","kit"})) holding=""; else if(step=="out") place=BOX; else if(step=="serve") place=V2(190,150);
	}
	bool waiting(){ for(auto&c:cakes) if(ready_(c)) return false; return true; }
	bool working(float dt)override{
		if(step=="water"){ if(!held) return false; if((int)(water*5)!=(int)((water+dt*0.45f)*5)) g.bell(0x55); water+=dt*0.45f; if(water>LINE[1]){ water=0; held=false; slip(4,OOPS[1]); } return true; }
		if(step=="pour"){ if(!held) return false;
			for(auto&c:cakes) if(c.fill<1&&place.distance_to(c.at)<13){ if(c.fill==0) g.bell(0x44); c.fill=minf(1,c.fill+dt/FILL); if(c.fill>=1){ good(); g.bell(0x3a); if(poured()==need()){ held=false; place=SHELF; to("cook"); } } return true; }
			return false; }
		if(step=="cook") return waiting();
		return held&&!step.is({"whisk","side","kit"});
	}
	void process(float dt)override{ Shift::process(dt); if(phase=="work"&&scene=="grill") cook(dt); }
	Str help()override{ if(step=="cook"){ Cake*c=target(); if(c) return tell(c->side?"lift":"turn"); return tell(turned()==need()?"brown":"wait"); } return tell(step); }
	Cake*target(){ Cake*best=nullptr; for(auto&c:cakes) if(ready_(c)&&(!best||c.over>best->over)) best=&c; return best; } // the hotcake that has waited the longest
	static int bin(const Step&k){ for(int i=0;i<(int)BINS.size();i++) if(BINS[i]==k) return i; return -1; }
	bool goal(V2&at)override{
		bool first=fmodf(time,3)<1.5f; float f=fmodf(time,1.5f)/1.5f;
		if(step=="powder") at=first?SACK-V2(0,30):BOWL; else if(step=="water") at=JUG+V2(25,-50); else if(step=="add") at=first?JUG-V2(0,26):BOWL; else if(step=="timer") at=CLOCK.get_center();
		else if(step=="whisk") at=BOWL+V2::from_angle(f*TAU)*26; else if(step=="fill") at=first?BOWL:GUN-V2(0,56);
		else if(step=="pour"){ for(auto&c:cakes) if(c.fill<1){ at=first?SHELF-V2(0,30):c.at; return true; } return false; }
		else if(step=="cook"){ Cake*c=target(); if(!c) return false; at=c->at+V2(0,20-30*f); }
		else if(step=="go") at=tool; else if(step=="tray") at=first?place:BOX; else if(step=="side") at=first?V2(33,22):BOX; else if(step=="shut") at=V2(BOX.x,62+36*f);
		else if(step=="kit"){ auto l=missing(); if(l.empty()) return false; at=first?V2(26+51*bin(l[0]),168):KIT; }
		else if(step=="seal") at=V2(KIT.x,52+20*f); else if(step=="out") at=place; else if(step=="serve") at=first?place:TRAY; else return false; return true;
	}
	Str status()override{
		if(step=="whisk") return f_("Smooth   %d / 100",mini(100,(int)(20*stirred/STIR)*5)); // in fives: each new number means drawing the whole upper screen;
		if(step=="pour") return f_("Batter   %d / %d",poured(),need());
		if(step=="cook") return turned()<need()?f_("Turned   %d / %d",turned(),need()):f_("Lifted   %d / %d",(int)stack.size(),need()); return "";
	}

	// --- drawing
	void disc(V2 at,float r,Color c,float flat=1){ int h=(int)(r*flat); float x=roundf(at.x),y0=roundf(at.y),k=1/(flat*flat); (void)x; for(int y=-h;y<=h;y++){ float w=roundf(sqrtf(maxf(0,r*r-y*y*k))); if(w>0) g.draw_rect(R2(roundf(at.x-w)*2,384+(y0+y)*2,4*w,2),c); } }
	void cake(V2 at,const Tex*t,float squash=1,float scale=1){ float w=S*2*scale; g.draw_texture_rect(t,R2(roundf(at.x)*2-w/2,384+roundf(at.y)*2-w*squash/2,w,w*squash)); }
	void pile(V2 at,const std::vector<float>&l){ // 0.96 as high: the two rows in the middle are left out, so nothing has to be scaled. Of the lower ones only the front half shows.
		float x=roundf(at.x)*2-S; for(int i=0;i<(int)l.size();i++){ const Image*t=golden(l[i]); for(int k:{3,0}){ float y=384+(roundf(at.y-4*i+k)-26)*2; if(i==(int)l.size()-1&&!k) g.draw_texture_rect_region(t,R2(x,y,S*2,52),R2(0,0,S*2,52)); g.draw_texture_rect_region(t,R2(x,y+52,S*2,52),R2(0,56,S*2,52)); } } }
	Tex*tex(const char*name){ char b[32]; snprintf(b,32,"r_hotcakes_%s",name); return g.picture(b); }
	void put_(const char*name,float x,float y,float scale=1){ Tex*t=tex(name); g.draw_texture_rect(t,R2(x*2,384+y*2,t->ow*scale,t->oh*scale)); } // pic("r_hotcakes_"+name)
	void stands(const char*name,V2 at){ Tex*t=tex(name); put_(name,roundf(at.x-t->ow/4.0f),roundf(at.y-t->oh/2.0f)); } // by the middle of its lower edge
	void ground(const char*st,float x)override{ g.draw_texture(tex(st),V2(x*2,384)); }
	void props(float x)override{ g.draw_set_transform(); if(scene=="mix") at_bowl(x); else if(scene=="grill") at_grill(x); else if(scene=="table") at_table(x); else if(scene=="counter") bundle(place+V2(x,0)); }
	void at_bowl(float x){
		V2 o(x,0); stands("gun",GUN+o+V2(0,8)); V2 bowl_at=BOWL+o; if(step=="fill"){ if(busy>0) bowl_at=V2(182,84)+o; else if(held) bowl_at=V2(maxf(pos.x,BOWL.x-10),BOWL.y)+o; }
		if(step=="fill"&&busy>0){ // tipped over the dispenser
			g.draw_set_transform(V2(bowl_at.x*2,384+bowl_at.y*2),0.5f,V2(0.62f,0.4f)); g.draw_texture(tex("bowl"),V2(-108,-108)); g.draw_circle(V2(-4,-6),84,Color("f8e4b0")); g.draw_set_transform();
			dot(GUN.x-4+o.x,88,8,24,Color("fdf0c8")); dot(GUN.x-4+o.x,88,1,24,Color("e8c484")); }
		else { put_("bowl",bowl_at.x-54,bowl_at.y-52); in_bowl(bowl_at); }
		if(step!="fill"||busy<=0) disc(V2(GUN.x+o.x,112),13,Color("55555f"),0.24f); // still empty
		stands("whisk",(held&&step=="whisk"?pos+V2(0,16):WHISK)+o); V2 at=(held&&step=="add"?item:JUG)+o;
		if(step=="add"&&busy>0){ at=V2(BOWL.x+34,62)+o; dot(BOWL.x+11+o.x,48,4,60,Color("90ccf0")); dot(BOWL.x+12+o.x,48,1,60,Color("e0f4ff")); }
		else if(step=="water"&&held) dot(113+o.x,11,3,43-26*water,Color("90ccf0"));
		jug(at);
		if(step=="powder"&&busy>0){ g.draw_set_transform(V2(BOWL.x*2+30,384+104),2.3f); g.draw_texture(tex("sack"),V2(-50,-58)); g.draw_set_transform(); for(int i=0;i<40;i++) dot(BOWL.x-9+(i*7)%17,74+fmodf(clock*70+i*11,36),2,2,i%3?Color("fffdf4"):Color("e8d8b0")); }
		else stands("sack",(held&&step=="powder"?item:SACK)+o);
	}
	void jug(V2 at){
		stands("jug",at); float level=26*(step.is({"water","add"})?water*(busy>0?busy/1.2f:1):0);
		if(level>=1){ dot(at.x-17,at.y-3-level,27,level,Color("70b8e8")); dot(at.x-17,at.y-3-level,27,1,Color("d8f0ff")); } dot(at.x-18,at.y-3-26*0.9f,28,2,Color("e02028"));
	}
	// What is in the bowl is painted into one small picture first: that is much quicker than hundreds of draw_rect.
	static constexpr int P=88; Image pot; float pot_was[3]={-1,-1,-1};
	void round_(int cx,int cy,float r,Color c){ int h=(int)r,w=h+1,q=(int)(4*r*r); u16_ v=c.px(); for(int y=0;y<=h;y++){ while(w>0&&(2*w-1)*(2*w-1)>q-4*y*y) w--; for(int k:{cy-y,cy+y}) if(k>=0&&k<P) for(int x=maxi(0,cx-w);x<mini(P,cx+w);x++) pot.put(x,k,v); } }
	void small(int cx,int cy,int r,Color c){ static const u8_ W[4][4]={{0,0,0,0},{1,0,0,0},{2,2,0,0},{3,3,2,0}}; u16_ v=c.px(); for(int j=1-r;j<r;j++){ int w=W[r][j<0?-j:j]; for(int x=cx-w;x<cx+w;x++) pot.put(x,cy+j,v); } }
	void in_bowl(V2 at){
		if(step=="powder"&&busy<=0) return; bool batter=!step.is({"powder","water","add"}); float full=step=="powder"?1-busy:1,wet=step=="add"&&busy>0?42-18*busy/1.2f:0; constexpr int M=P/2;
		if(pot_was[0]!=full||pot_was[1]!=wet||pot_was[2]!=(batter?stirred:-1)){ pot_was[0]=full; pot_was[1]=wet; pot_was[2]=batter?stirred:-1; if(!pot.w) pot.create(P,P); else pot.fill(CLEAR);
			if(!batter){ if(wet>0) round_(M,M,wet,Color("cfe4e8")); round_(M,M,30*full,Color("f8ecd0")); round_(M-3,M-4,18*full,Color("fffaf0")); }
			else { float s=clampf(stirred/STIR,0,1); round_(M,M,43,Color("e8d0a0")); round_(M,M,42,Color("ece0c4").lerp(Color("f8e4b0"),s)); static constexpr u16_ T=Color("fff8dc").px();
				int c=(int)(256*cosf(stirred*0.03f)),k=(int)(256*sinf(stirred*0.03f)); for(auto&v:trace){ int x=((v[0]*c-v[1]*k+32768)>>16)+M,y=((v[0]*k+v[1]*c+32768)>>16)+M; pot.put(x,y,T); pot.put(x+1,y,T); } // the trace of the whisk
				c=(int)(256*cosf(stirred*0.012f)); k=(int)(256*sinf(stirred*0.012f)); for(int i=(int)ceilf(30*s*1.02f);i<30;i++){ int x=((lump[i][0]*c-lump[i][1]*k+32768)>>16)+M,y=((lump[i][0]*k+lump[i][1]*c+32768)>>16)+M; small(x,y,i%3?3:2,Color("d8c090")); small(x-1,y-1,i%3?2:1,Color("fffdf4")); } } // lumps
			pot.touch(); }
		g.draw_texture(&pot,(at.round()-V2(M,M))*2+V2(0,384));
	}
	void at_grill(float x){
		V2 o(x,0); timer(x);
		if(step=="pour") for(auto&c:cakes) if(c.fill<1) g.draw_texture(&mark,(c.at+o-V2(S/2,S/2))*2+V2(0,384),Color(1,1,1,0.55f)); // where the batter goes
		if(step.is({"cook","go"})) put_("turner",roundf(tool.x+x)-24,roundf(tool.y)-18); else put_("turner",REST.x+x-24,REST.y-18);
		for(int i=0;i<(int)cakes.size();i++){ Cake&c=cakes[i]; if(c.gone||c.fill<=0) continue; V2 at=c.at+o;
			if(c.turn>0){ float f=1-c.turn/0.5f; disc(at+V2(2,6),R*0.9f,Color(0,0,0,0.25f),0.9f); cake(at-V2(0,20*sinf(f*PI_)),f>0.5f?golden(c.burnt?0.75f:0):look(1,1,0,0),maxf(0.08f,fabsf(cosf(f*PI_)))); continue; }
			float dark=maxf(c.dark,c.burnt&&c.side?0.75f:0); cake(at,c.side==0?look(c.fill,minf(1,c.t/READY),0,dark):golden(dark));
			if(c.side&&c.t<DONE&&fmodf(clock+i*0.3f,0.5f)<0.25f) for(int k=0;k<5;k++){ V2 p=at+V2::from_angle(k*1.26f+i+floorf(clock*4))*(R+1); dot(p.x,p.y,2,1,Color("fff8e0")); } // sizzling at the edge
			if(ready_(c)) for(int k=0;k<3;k++){ float f=fmodf(clock*0.7f+k*0.33f+i*0.21f,1); Color tint=dark>0?Color(0.35f,0.3f,0.3f,0.7f*(1-f)):Color(1,1,1,0.75f*(1-f)); for(int q=0;q<4;q++) dot(at.x-10+10*k+roundf(2*sinf(f*9+q)),at.y-14-22*f-q*2,2,2,tint); } } // steam
		if(step.is({"cook","go"})&&!stack.empty()) pile(tool+o-V2(0,8),stack);
		stands("gun",(step=="pour"&&held?place:SHELF)+o+V2(0,9));
	}
	void timer(float x){ // says when to turn and when to take them off, and counts the seconds for the next one
		put_("timer",CLOCK.position.x+x,CLOCK.position.y); R2 box((CLOCK.position.x+x+8)*2,384+(CLOCK.position.y+5)*2,176,30); Cake*c=target();
		if(step=="cook"&&c){ if(fmodf(clock,0.6f)<0.42f) say(SIGNS[c->side],box,20,Color("70f0ff")); }
		else if(step.is({"pour","cook"})){ float left=60; for(auto&k:cakes) if(k.fill>=1&&!k.gone) left=minf(left,((k.side==0?READY:DONE)-k.t)*FAST_); say(left<60?f_("0:%02d",maxi(0,(int)ceilf(left))):Str("1:00"),box,22,Color("70f0ff")); }
	}
	V2 bed(int i){return meat||now()==SAUSAGE?V2(-32+12*i,0):V2(-27+27*i,0);}
	void at_table(float x){
		V2 o(x,0),box=(step=="out"?place:BOX)+o;
		if(step=="out"||shut) put_("shut",roundf(box.x)-65,box.y-40);
		else { put_("open",box.x-65,box.y-62); for(int i=0;i<(int)tray.size();i++) cake(box+bed(i)+V2(0,1),golden(tray[i]),0.92f); if(meat) put_("sausage",box.x+21,box.y-13); }
		if(step=="tray"){ put_("turner",roundf(place.x+x)-24,roundf(place.y)-10); pile(place+o,stack); }
		else if(!stack.empty()){ put_("turner",SPOT.x-50+x,SPOT.y-10); pile(SPOT+o-V2(26,0),stack); } // the second order keeps warm on the turner
		float down=0; if(step=="seal") down=busy>0?20:held?clampf(pos.y-grip.y,0,18):0;
		V2 bag=(step!="out"?KIT:V2(place.x,place.y-6))+o;
		if(step!="out"||sealed){ for(auto&k:kit){ V2 at=bag+(k=="syrup"?V2(-28,-2):k=="butter"?V2(0,-2):V2(-17,-20)); put_(k,roundf(at.x),roundf(at.y)); } put_(sealed?"bag_shut":"bag",roundf(bag.x)-30,roundf(bag.y)-34); }
		put_("arm",178+x,46+down); if(step=="seal"&&busy>0&&fmodf(clock,0.2f)<0.12f) dot(184+x,80,64,1,Color("ff6040"));
		if(holding!=""){ Tex*t=tex(holding); put_(holding,roundf(pos.x-t->ow/4.0f),roundf(pos.y-t->oh/4.0f)); }
	}
	void bundle(V2 at){ // the closed trays with their bags on top, as they are handed over
		for(int i=0;i<portions();i++){ float X=roundf(at.x),y=roundf(at.y)-16-12*i; put_("small",X-38,y); if(i==portions()-1){ put_("bag_shut",X-15,y-14,0.5f); put_("syrup",X-14,y+3,0.45f); put_("butter",X+1,y+3,0.45f); } }
	}
	void carried(V2 at)override{bundle(at);}
	void ticket()override{
		int k=now(),many=portions(); say(MENU[k][0],R2(290,100,212,34),24); bool packed=scene.is({"table","counter"});
		for(int j=0;j<2;j++){ int size=j?3:k==SAUSAGE?2:1;
			for(int i=0;i<size;i++){ Step what=j?SET[i]:i?Step("sausage"):Step("cakes"); float cx=395+(i-(size-1)/2.0f)*72,top=136+74*j; int full=many,got=0;
				if(what=="cakes"){ full=need(); for(int q=0;q<3;q++) g.draw_texture_rect(golden(),R2(cx-26,top+2-6*q+4,52,40)); got=mini(full,packed?3*portion+(portion<many?(int)tray.size():0):(int)stack.size()); }
				else { Tex*t=tex(what); V2 z=t->get_size()*(t->oh>40?0.75f:1); g.draw_texture_rect(t,R2((V2(cx,top+23)-z/2).round(),z)); if(j) got=portion+(in(what,kit)&&portion<many?1:0); else got=meat||(phase=="work"&&scene=="counter")||step=="out"; }
				int n_=phase=="work"?got:0; say(f_("%d / %d",n_,full),R2(cx-34,top+46,68,24),20,n_==full?PINK:INK); } }
	}

	// --- test (on the PC only)
#if defined(PC)||defined(AUTOTEST)
	void push(int i){ V2 a=cakes[i].at; way_({a+V2(0,20),a-V2(0,2)}); }
	void pour(){ for(int i=0;i<(int)cakes.size();i++){ if(step!="pour") return; if(cakes[i].fill>=1) continue; V2 a=cakes[i].at-V2(0,20); way_({SHELF-V2(0,20),a},false); wait(FILL+0.1f); g.release(px(a)); } }
	std::vector<V2> stirring(int k){ std::vector<V2> l={WHISK-V2(0,20)}; for(int i=0;i<k;i++) l.push_back(BOWL+V2::from_angle(i*0.6f)*28); return l; }
	void one(){ // plays the step that is on
		if(step=="powder"){ way_({SACK-V2(0,20),BOWL}); wait(1.1f); } else if(step=="water"){ way_({JUG-V2(0,20)},false); wait(2); g.release(px(JUG-V2(0,20))); } else if(step=="add"){ way_({JUG-V2(0,20),BOWL-V2(0,20)}); wait(1.3f); }
		else if(step=="timer") g.tap(px(CLOCK.get_center())); else if(step=="whisk") way_(stirring(60)); else if(step=="fill"){ way_({BOWL,GUN-V2(0,40)}); wait(1.1f); } else if(step=="pour") pour();
		else if(step=="cook"){ Cake*c=target(); if(!c) wait(0.25f); else push(c-cakes.data()); } else if(step=="go") way_({tool,V2(250,120)}); else if(step=="tray") way_({place,BOX}); else if(step=="side") way_({V2(33,22),BOX});
		else if(step=="shut") way_({V2(BOX.x,62),V2(BOX.x,100)}); else if(step=="kit"){ for(auto&k:missing()) way_({V2(26+51*bin(k),168),KIT}); } else if(step=="seal"){ way_({V2(KIT.x,54),V2(KIT.x,76)}); wait(0.9f); }
		else if(step=="out") way_({BOX,V2(250,BOX.y)}); else if(step=="serve") way_({place,TRAY}); }
	void make(const char*until=""){ for(int i=0;i<200;i++){ if(phase!="work"||step==until) return; one(); wait(step=="cook"?0.05f:0.3f); } printf("stuck at %s %d\n",step.s,now()); g.problems++; }
	void run(bool late){ g.go("hotcakes"); wait(0.3f); for(int i=0;i<2;i++){ wait(0.3f); g.tap(423,667); }
		for(int k=0;k<ORDERS;k++){ CHECK(phase=="ask"&&n==k); wait(0.5f); g.tap(256,600); CHECK(phase=="work"&&step==(k==0?"powder":"timer")); if(late&&k==2) wait(5.1f); make(); CHECK(phase=="thanks"&&portion==portions()&&stack.empty()); wait(0.2f); if(phase=="thanks"&&time>0.4f) g.tap(256,600); } CHECK(g.state=="finish"); }
	bool start_at(int k,const char*until){ g.go("hotcakes"); g.age=1; n=1; orders[1]=k; phase="ask"; advance(); slide=0; make(until); slide=0; return step==until&&g.faults==0; }
	void test()override{
		run(false); CHECK(g.final_score()==100); run(true); CHECK(g.final_score()==100-HELP); for(int k=0;k<3;k++){ CHECK(start_at(k,"serve")); make(); CHECK(phase=="thanks"&&clean&&g.faults==0); } // every order can be made without a mistake
		CHECK(start_at(PLAIN,"pour")); way_({SHELF-V2(0,20),cakes[0].at-V2(0,20)},false); wait(FILL/2); g.release(px(cakes[0].at)); CHECK(g.faults==3&&cakes[0].fill>0.3f&&cakes[0].fill<1); // let go too early: 3, and it can be filled up
		pour(); CHECK(step=="cook"&&g.faults==3); push(2); CHECK(g.faults==7&&cakes[2].side==0); wait(READY); push(0); CHECK(cakes[0].side==1&&g.faults==7); wait(0.6f); push(0); CHECK(g.faults==11&&!cakes[0].gone); // no bubbles yet; the other side is not done
		way_({cakes[0].at+V2(0,20),V2(146,150),cakes[1].at-V2(0,2),cakes[1].at+V2(0,28),cakes[2].at+V2(0,20),cakes[2].at-V2(0,2)}); CHECK(turned()==3&&g.faults==11); // several in one go
		CHECK(start_at(PLAIN,"cook")); wait(READY+WAIT+1); push(1); CHECK(cakes[1].side==1&&g.faults==4+HELP&&cakes[1].burnt); // turned too late, and the trainer had to help
		CHECK(start_at(PLAIN,"cook")); wait(READY); g.tap(px(cakes[0].at)); CHECK(cakes[0].side==0&&g.note==tell("turn")&&g.faults==0); way_({V2(146,178),V2(146,120)}); CHECK(cakes[1].side==1&&g.faults==0); // a tap only explains; from the front of the grill
		CHECK(start_at(DOUBLE,"cook")); wait(READY+4); for(auto&c:cakes) CHECK(c.dark==0); // six wait for longer
		CHECK(start_at(SAUSAGE,"side")); g.tap(px(V2(95,22))); CHECK(g.faults==5&&holding==""); make("kit"); g.tap(px(V2(230,168))); CHECK(g.faults==10); // eggs were not ordered, nor ketchup
		way_({V2(26,168),KIT}); g.tap(px(V2(26,168))); CHECK(g.faults==10&&kit==std::vector<Step>{"syrup"}&&!held); // one syrup is enough: only a remark
		n=0; phase="ask"; advance(); slide=0; g.faults=0; make("water"); way_({JUG-V2(0,20)},false); wait(2.7f); CHECK(step=="water"&&water==0&&g.faults==0); g.release(px(JUG)); make(); CHECK(phase=="thanks"&&g.faults==0); // too much water: free in the lesson, and it starts again
		CHECK((int)looks.size()<=LOOKS);
	}
	void shots()override{ // a picture of every step
		g.go("hotcakes"); wait(0.3f); g.shot("00_card"); phase="ask"; time=1; g.shot("01_ask"); g.age=1; advance(); wait(0.5f); g.shot("02_powder"); way_({SACK-V2(0,20),BOWL}); wait(0.5f); g.shot("03_pouring"); wait(0.8f);
		way_({JUG-V2(0,20)},false); wait(1.2f); g.shot("04_water"); wait(0.8f); g.release(px(JUG)); wait(0.3f); g.shot("05_add"); way_({JUG-V2(0,20),BOWL-V2(0,20)}); wait(0.6f); g.shot("06_adding"); wait(0.9f); g.shot("07_whisk"); way_(stirring(20),false); g.shot("08_stir"); g.release(px(BOWL)); one(); wait(0.3f); g.shot("09_fill"); way_({BOWL,GUN-V2(0,40)}); wait(0.5f); g.shot("10_filling"); wait(0.62f); g.shot("11_slide");
		start_at(DOUBLE,"timer"); g.shot("12_timer"); one(); for(int i=0;i<3;i++){ way_({SHELF-V2(0,20),cakes[i].at-V2(0,20)},false); wait(i==2?0.5f:FILL+0.1f); if(i==2) g.shot("13_pour"); else g.release(px(cakes[i].at-V2(0,20))); } wait(0.7f); g.release(px(cakes[2].at)); pour(); g.shot("14_cook"); wait(2.5f); g.shot("15_bubbles"); wait(READY); g.shot("16_ready"); push(0); wait(0.12f); g.shot("17_turning"); wait(0.18f); g.shot("18_over"); push(1); push(2); push(3); wait(1); g.shot("19_brown"); wait(13); g.shot("20_dark"); make("go"); g.shot("21_go"); make("tray"); g.shot("22_tray"); make("shut"); g.shot("23_shut"); make("seal"); g.shot("24_seal"); make("out"); g.shot("25_out"); make("serve"); g.shot("26_serve"); one(); wait(1.2f); g.shot("27_thanks");
		start_at(SAUSAGE,"side"); way_({V2(33,22),V2(60,60)},false); g.shot("28_side"); g.release(px(BOX)); wait(0.3f); one(); wait(0.3f); way_({V2(26,168),KIT}); way_({V2(77,168),V2(150,140)},false); g.shot("29_kit"); g.release(px(KIT)); make("seal"); way_({V2(KIT.x,54),V2(KIT.x,76)}); wait(0.4f); g.shot("30_sealing");
	}
#endif
};
}
Activity*make_hotcakes(){return new Hotcakes;}
