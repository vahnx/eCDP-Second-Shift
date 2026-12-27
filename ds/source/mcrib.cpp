// McRib. Port of outputs/source/mcrib.gd: same names, same order, same rules.
#include "shift.h"
namespace {
constexpr V2 MARKS[6]={{106,50},{163,50},{220,50},{106,86},{163,86},{220,86}},DRAWER(35,70);
const char*const KEYS[3]={"10:1","4:1","McRib"}; constexpr int COOK=163; // seconds, Garland's own setting for the McRib
constexpr V2 FLAT(6,146),TURNER(194,154),SKIP(214,146),DRY(8,64),PAN(132,64),IN(8,6); // tray before the grill, spatula's blade, .., tray beside the sauce, corner of the pan, what is in it
constexpr int STEP=13,W=82,H=99; // from one patty to the next; size of six
constexpr V2 FORK(243,150),BUNS[2]={{45,68},{45,110}},SLOT(174,10),CHUTE[2]={{140,166},{208,166}},PILE[2]={{50,88},{50,134}},BOX(110,57),NEAR(10,66),CROWN(54,30),HEEL(54,90),MIDDLE(54,60);
constexpr float ENOUGH=0.85f,DRIPS=1; const char*const TUBS[4]={"onion","pickle","lettuce","cheese"};
struct Kind { const char*id,*title,*ask; int lo,hi,pickles; };
const Kind MENU[5]={{"plain","McRib","One McRib, please!",8,12,2},{"no_onion","No onions","A McRib with no onions, please!",0,0,2},{"no_pickle","No pickles","A McRib with no pickles, please!",8,12,0},
	{"more_onion","Extra onions","A McRib with extra onions, please!",16,22,2},{"more_pickle","Extra pickles","A McRib with extra pickles, please!",8,12,3}};
const std::vector<std::vector<const char*>> CARDS={{"Customer's Expectations","Sauce all over","Onions and two pickles","A warm, toasted bun"},{"How to Make It","Grill six, ribs down","Cover them with sauce","Build it in the box"}};
const char*tell(const Step&s){ static const char*const T[][2]={{"lay","Take the frozen patties. Lay them on the marks, ribs down"},{"key","Tap the McRib button"},{"fast","Tap Fast Forward"},{"alarm","They are done! Tap the McRib button"},
	{"lift","Take the spatula and go over all six"},{"tray","Slide the tray to the right"},{"tip","Tip the tray into the warm sauce"},{"soak","Take the fork and push the patties under the sauce"},
	{"in","Push the pan up into the cabinet"},{"toast","Put both halves of the bun into the toaster"},{"out","Slide the buns to the right"},{"buns","Put the bun into the box, one half on each side"},
	{"onions","Take onions and sprinkle them on the top half"},{"pickles","Put pickles on the onions, side by side"},{"go","Slide the box to the right"},{"patty","Lift a patty, let it drip, then put it on the bun"},
	{"shut","Swipe down to close the box"},{"carry","Slide the box to the counter"},{"serve","Put it on the tray"}}; for(auto&t:T) if(s==t[0]) return t[1]; return ""; }
const char*const OOPS[6]={"Check the order","That is not the McRib button","Onions first, then pickles","That is too many onions","The pickles must not overlap","Let it drip over the pan first"};
const char*const TALK[4]={"A few more onions","That is enough of that","The pan has more patties. Start with the bun","The pan is empty. Cook six more"};

struct Mcrib : Shift {
	std::vector<int> orders={0,0,0}; std::vector<int> laid,lifted; // marks with a patty; marks that are in the tray
	bool cooked=false,down=false; float left=0; int stock=0; // down: the grill's upper plate; stock: patties in the sauce
	Image plain_,saucy,sheet,risen,full; int baked=-1; std::vector<u8_> mask; int whole=0,cover=0; // the six patties dry, in sauce, and as they are now; risen: the lifted one with its light edge; full: the pan with what is in it (baked: how many patties, 9: the sheet, -1: none)
	float pan_y=0; V2 tray_at=DRY; bool into[2]={false,false}; int carrying=0; bool toasted=false; V2 place; int holding=-1; // holding: 0 onion, 1 pickle (number in TUBS)
	std::vector<V2> onions,pickles; V2 last=V2(9999,9999); bool filled_=false,meat=false,shut=false; float drip=0;
	const Kind&order(){return MENU[orders[n]];}
	void deal()override{ std::vector<int> k={1,2,3,4}; shuffle(k); orders={0,k[0],k[1]}; }
	Str title()override{return "McRib";} void icon(V2 at)override{g.draw_texture(g.picture("r_icon_mcrib"),at);} const std::vector<std::vector<const char*>>&cards()override{return CARDS;} Str ask()override{return order().ask;}
	void prepare()override{
		if(whole) return;
		six("r_mcrib_patty",plain_); six("r_mcrib_sauced",saucy); for(u16_ p:plain_.data) whole+=p!=0;
		// Color(9,7,4) and Color(1.25,1.2,1.15) on the PC: tints brighter than white, painted once here.
		Tex*t=g.picture("r_mcrib_sauced"); risen.create(t->w+2,t->h+2); auto lit=[](u16_ p,int r,int gr,int b){ Color c=Color::of(p); return Color::raw(mini(255,c.r*r/100),mini(255,c.g*gr/100),mini(255,c.b*b/100)).px(); };
		const int D[5][2]={{0,1},{2,1},{1,0},{1,2},{1,1}}; for(int k=0;k<5;k++) for(int y=0;y<t->h;y++) for(int x=0;x<t->w;x++) if(u16_ p=t->at(x,y)) risen.put(x+D[k][0],y+D[k][1],k<4?lit(p,900,700,400):lit(p,125,120,115));
		risen.touch();
	}
	void six(const char*name,Image&all){ all.create(W,H); Tex*one=g.picture(name); for(int i=0;i<6;i++) all.blend(one,0,STEP*i); }
	void begin()override{
		into[0]=into[1]=toasted=false; holding=-1; onions.clear(); pickles.clear(); filled_=meat=shut=down=false; drip=0;
		if(n==1){ stock=5; scene="toaster"; to("toast"); g.message(TALK[2]); return; } // the batch of the first customer is still warm
		stock=0; laid.clear(); lifted.clear(); cooked=false; left=0; tray_at=DRY; pan_y=0; cover=0; baked=-1; mask.assign(W*H,0); sheet.copy(&plain_); scene="grill"; to("lay"); if(n==2) g.message(TALK[3]);
	}
	void good()override{ Shift::good(); g.ttl=0; } // an old remark does not stay into the next step
	// --- touches
	static R2 key(int i){return R2(128+41*i,118,38,18);} V2 corner(){return scene=="sauce"?NEAR:BOX;} V2 box_mid(){return corner()+MIDDLE;} static V2 tub(int i){return V2(35+62*i,22);}
	void hold(V2 at){ held=true; grip=at-pos; item=at; g.bell(99); }
	bool near(V2 at,float x,float y){return fabsf(pos.x-at.x)<=x&&fabsf(pos.y-at.y)<=y;}
	void touch(V2 p)override{
		if(step=="lay"){ if(near(DRAWER,34,46)) hold(p); }
		else if(step.is({"key","alarm"})){ for(int i=0;i<3;i++) if(key(i).grow(i==2?4:0).has_point(p)){
			if(i!=2) slip(5,OOPS[1]); else if(step=="key"){ g.bell(0x0f); g.bell(0x31,8); good(); down=true; left=COOK; to("fast"); } else { g.hush(); good(); to("lift"); } return; } }
		else if(step=="fast"){ if(R2(SKIP-V2(6,6),V2(48,50)).has_point(p)){ g.bell(0x0f); good(); to("clock"); } }
		else if(step=="lift"){ if(near(TURNER+V2(0,10),22,36)||R2(76,26,176,86).has_point(p)){ hold(p); drag(); } }
		else if(step=="tray"){ if(near(FLAT+V2(84,21),90,28)) hold(FLAT); }
		else if(step=="tip"){ if(near(DRY+V2(49,63),54,68)) hold(DRY); }
		else if(step=="soak"){ if(near(FORK-V2(0,30),24,50)||R2(PAN,V2(98,110)).has_point(p)){ hold(p); drag(); } }
		else if(step=="in"){ if(near(PAN+V2(49,63),54,68)) hold(PAN); }
		else if(step=="toast"){ for(int i=0;i<2;i++) if(!into[i]&&near(BUNS[i],44,22)){ carrying=i; hold(BUNS[i]); return; } }
		else if(step=="out"){ if(near(V2(174,166),80,28)) hold(V2(174,166)); }
		else if(step=="buns"){ if(near(V2(50,111),48,50)) hold(PILE[0]); }
		else if(step.is({"onions","pickles"})) rail(p);
		else if(step.is({"go","carry"})){ if(near(box_mid(),60,66)) hold(box_mid()); }
		else if(step=="patty"){ if(R2(PAN,V2(98,110)).has_point(p)||near(FORK-V2(0,30),24,50)){ drip=0; hold(p); g.bell(0x44); } }
		else if(step=="shut"){ if(near(corner()+V2(54,30),58,40)){ held=true; grip=p; } } // where the swipe began
		else if(step=="serve"){ if(near(place-V2(0,20),44,34)) hold(place); }
		if(!held&&busy<=0) quiet+=1;
	}
	void rail(V2 p){
		for(int i=0;i<4;i++){ if(fabsf(p.x-tub(i).x)>31||p.y>44) continue;
			if(i==(step=="onions"?0:1)){ holding=i; last=V2(9999,9999); hold(p); } else if(i==1&&order().pickles>0) slip(4,OOPS[2]); else if(i==0&&order().hi>0) g.message(TALK[1]); else slip(5,OOPS[0]); return; }
	}
	bool on_crown(V2 p,float inset=0){ V2 d=p-corner()-CROWN; return V2(maxf(0,fabsf(d.x)-19),d.y).length()<=20-inset; }
	void top_done(){ to(step=="onions"&&order().pickles>0?"pickles":"go"); }
	void drag()override{
		if(step.is({"lay","lift"})){ bool lay=step=="lay"; auto&l=lay?laid:lifted; item=pos; for(int i=0;i<6;i++) if(!in(i,l)&&near(MARKS[i],20,14)){ l.push_back(i); g.bell(lay?0x34:0x35); quiet=0; }
			if(l.size()==6){ held=false; good(); to(lay?"key":"tray"); } }
		else if(step=="tray"){ follow(); if(out(true)) to("tip","sauce",1); }
		else if(step=="tip"){ follow(); tray_at=item; if(item.x>PAN.x-34){ held=false; g.bell(0x36); g.bell(0x44,10); animate(0.5f,[this]{ tray_at=DRY; stock=6; good(); to("soak"); }); } }
		else if(step=="soak") soak();
		else if(step=="in"){ follow(); pan_y=clampf(PAN.y-item.y,0,122); if(pan_y>70){ g.bell(0x6d); animate(0.35f,[this]{ pan_y=122; good(); to("toast","toaster",1); }); } }
		else if(step=="toast"){ follow(); if(fabsf(item.x-SLOT.x)<46&&item.y<44){ held=false; into[carrying]=true; g.bell(0x59); if(into[0]&&into[1]) animate(1.8f,[this]{ toasted=true; g.bell(0x18); good(); to("out"); }); } }
		else if(step=="out"){ follow(); place=V2(maxf(item.x,160),166); if(out(true)) to("buns","table",1); }
		else if(step=="buns"){ follow(); if(near(box_mid(),46,54)){ filled_=true; g.bell(105); good(); to(order().hi>0?"onions":"pickles"); } }
		else if(step=="onions"){ if(on_crown(pos)&&pos.distance_to(last)>=8){ last=pos; quiet=0;
			if((int)onions.size()>=order().hi){ held=false; holding=-1; slip(4,OOPS[3]); top_done(); return; }
			int k=onions.size(); V2 at=pos-corner()-CROWN+V2((k*7)%9-4,(k*5)%11-5); onions.push_back(V2(clampf(at.x,-28,28),clampf(at.y,-11,11)).round()); g.bell(101); } }
		else if(step=="pickles") item=pos;
		else if(step=="go"){ follow(); place=V2(maxf(item.x,box_mid().x-20),box_mid().y); if(out(true)) to("patty","sauce",1); }
		else if(step=="patty"){ item=pos; if(pos.x<118&&drip<DRIPS){ held=false; slip(3,OOPS[5]); } else if(pos.distance_to(corner()+HEEL)<34){ meat=true; stock--; g.bell(105); good(); to("shut"); } }
		else if(step=="shut"){ if(pos.y-grip.y>24){ shut=true; g.bell(0x47); good(); to("carry"); } }
		else if(step=="carry"){ follow(); place=V2(maxf(item.x,box_mid().x-20),box_mid().y); if(out(true)){ place=V2(190,160); to("serve","counter",1); } }
		else if(step=="serve"){ follow(); place=item; if(fabsf(place.x-TRAY.x)<28&&fabsf(place.y-TRAY.y)<30){ g.bell(106); serve(); } }
	}
	void soak(){ // The fork pushes what is under it into the sauce. Whole numbers, and only the pixels under the fork.
		item=pos; int ax=(int)roundf(pos.x-PAN.x-IN.x),ay=(int)roundf(pos.y-PAN.y-IN.y),x0=maxi(0,ax-13),x1=mini(W,ax+13),y0=maxi(0,ay-12),y1=mini(H,ay+12),before=cover;
		for(int y=y0;y<y1;y++) for(int x=x0;x<x1;x++){ int i=y*W+x; if(!mask[i]&&(x-ax)*(x-ax)+(y-ay)*(y-ay)<169&&plain_.data[i]){ mask[i]=1; cover++; sheet.data[i]=saucy.data[i]; if(baked==9) full.put(x+(int)IN.x,y+(int)IN.y,sheet.data[i]); } }
		if(cover==before) return; quiet=0; sheet.touch(); full.touch(); if(before*7/whole!=cover*7/whole) g.bell(0x44);
		if(cover>=whole*ENOUGH){ sheet.copy(&saucy); baked=-1; held=false; good(); to("in"); }
	}
	bool overlaps(V2 q){ for(V2 w:pickles) if(w.distance_to(q)<17) return true; return false; }
	void let_go()override{
		if(step=="tip") tray_at=DRY; else if(step=="in") pan_y=0;
		else if(step=="onions"){ holding=-1; if((int)onions.size()>=order().lo){ good(); top_done(); } else if(onions.size()) g.message(TALK[0]); }
		else if(step=="pickles"){ holding=-1; if(on_crown(pos,3)){ V2 at=(pos-corner()-CROWN).round(); if(overlaps(at)) slip(3,OOPS[4]); else { pickles.push_back(at); g.bell(101); quiet=0; if((int)pickles.size()==order().pickles){ good(); top_done(); } } } }
		else if(step=="serve") place=V2(190,160);
	}
	bool working(float dt)override{
		if(step=="clock"){ left=maxf(0,left-dt*60); if(left<=0){ down=false; cooked=true; g.bell(0x30); g.bell(0x11); to("alarm"); } return true; }
		if(step=="patty"&&held){ float before=drip; drip+=dt; if(before<DRIPS&&drip>=DRIPS) g.bell(99); else if((int)(before*4)!=(int)(drip*4)&&drip<DRIPS) g.bell(noises::DRIP); }
		return held&&!step.is({"lay","lift","soak","onions"});
	}
	Str help()override{return tell(step=="clock"?Step("fast"):step);}
	std::vector<V2> spots(){ if(order().pickles==3) return {V2(-24,0),V2(0,0),V2(24,0)}; return {V2(-15,0),V2(15,0)}; } // where the pickles would go
	V2 free_spot(){ for(V2 q:spots()) if(!overlaps(q)) return q; return V2(); }
	bool goal(V2&at)override{
		bool first=fmodf(time,3)<1.5f; float f=fmodf(time,1.5f)/1.5f;
		if(step.is({"lay","lift"})){ bool lay=step=="lay"; for(int i=0;i<6;i++) if(!in(i,lay?laid:lifted)){ at=!first?MARKS[i]:lay?DRAWER:TURNER; return true; } return false; }
		if(step.is({"key","alarm"})) at=key(2).get_center(); else if(step=="fast") at=SKIP+V2(17,18); else if(step=="tray") at=FLAT+V2(84,21); else if(step=="tip") at=(first?DRY:PAN)+V2(49,56);
		else if(step=="soak") at=first?FORK-V2(0,8):PAN+V2(49+26*sinf(f*TAU*2),14+84*f); else if(step=="in") at=PAN+V2(49,100-60*f); else if(step=="toast") at=first?(into[0]?BUNS[1]:BUNS[0]):SLOT+V2(0,8);
		else if(step=="out") at=V2(174,166); else if(step=="buns") at=first?V2(50,111):box_mid(); else if(step=="onions") at=first?tub(0):corner()+CROWN+V2(24*sinf(f*TAU),6*cosf(f*TAU*2)); else if(step=="pickles") at=first?tub(1):corner()+CROWN+free_spot();
		else if(step.is({"go","carry"})) at=box_mid(); else if(step=="patty") at=first?PAN+V2(49,60):corner()+HEEL; else if(step=="shut") at=corner()+V2(54,24+50*f); else if(step=="serve") at=first?place-V2(0,20):TRAY; else return false; return true;
	}
	Str status()override{
		if(step.is({"lay","toast"})) return lesson()?Str():f_("Patties in the cabinet   %d",stock);
		if(step=="soak") return f_("Sauce   %d / 100",mini(100,(int)(100*cover/(whole*ENOUGH)))); if(step=="patty"&&held) return drip<DRIPS?"Dripping...":"Now put it on the bun"; return "";
	}
	// --- drawing. What reaches above the lower screen is left out: the trainer covers it anyway, and it would make the upper screen be drawn again each time.
	void low(const Tex*t,float x,float y,Color tint=WHITE){ // corner, in PC places
		float cut=y<384?384-y:0; if(cut>=t->oh) return; cut=ceilf(cut/2)*2; g.draw_texture_rect_region(t,R2(x,y+cut,t->ow,t->oh-cut),R2(0,cut,t->ow,t->oh-cut),tint);
	}
	void pic(const char*name,float x,float y){ low(g.picture(name),x*2,384+roundf(y)*2); }
	void mid(const Tex*t,V2 at,Color tint=WHITE){ V2 p=(at*2+V2(0,384)-t->get_size()/2).round(); low(t,p.x,p.y,tint); }
	void mid(const char*name,V2 at,Color tint=WHITE){mid(g.picture(name),at,tint);}
	void onion(int i,V2 at){ static const char*const N[3]={"r_mcrib_onion0","r_mcrib_onion1","r_mcrib_onion2"}; mid(N[i%3],at); }
	void part(const Tex*t,int x0,int y0,int x1,int y1){ if(x1>x0&&y1>y0) g.draw_texture_rect_region(t,R2(x0*2,384+y0*2,(x1-x0)*2,(y1-y0)*2),R2(x0*2,y0*2,(x1-x0)*2,(y1-y0)*2)); }
	void ground(const char*st,float x)override{ Step s=st;
		if(s=="sauce"&&slide<=0){ // only what will be seen: not the front (at_sauce draws it), nor what is under the pan and the tray
			const Tex*t=g.picture("r_mcrib_cabinet"); bool building=step.is({"go","patty","shut","carry"}); int y0=PAN.y+6,y1=PAN.y+120; if(!building&&pan_y>0) y1=y0;
			int l0=0,l1=0,r0=PAN.x+6,r1=PAN.x+92; if(!building&&tray_at==DRY){ l0=DRY.x+6; l1=DRY.x+92; }
			part(t,0,26,256,y0); part(t,0,y0,l0,y1); part(t,l1,y0,r0,y1); part(t,r1,y0,256,y1); part(t,0,y1,256,192); return; }
 g.draw_texture(g.picture(s=="grill"?"r_mcrib_grill":s=="sauce"?"r_mcrib_cabinet":s=="toaster"?"r_mcrib_toaster":"r_mcrib_table"),V2(x*2,384)); }
	void props(float x)override{ g.draw_set_transform(); V2 o(roundf(x),0); if(scene=="grill") at_grill(o); else if(scene=="sauce") at_sauce(o); else if(scene=="toaster") at_toaster(o); else if(scene=="table") at_table(o); else if(scene=="counter") small_box(place+o); }
	void at_grill(V2 o){
		for(int i=0;i<6;i++){ V2 at=MARKS[i]+o; bool on=in(i,laid),gone=in(i,lifted);
			if(on&&!gone){ mid(cooked?"r_mcrib_done":"r_mcrib_raw",at); int c=(int)(clock*8); if(cooked&&(c+i)%4==0) dot(at.x-18+(i*11+c*7)%36,at.y+11,2,1,Color("ffe8b0")); } // it sizzles
			else if(step=="lay"||(step=="lift"&&lifted.empty()&&!on)) outline(R2(at-V2(21,11),V2(42,22))); }
		if(step=="clock"||(step=="alarm"&&time<0.8f)) for(int i=0;i<12;i++){ float f=fmodf(clock*0.9f+i*0.29f,1); dot(o.x+84+(i*37)%160+4*sinf(f*9+i),26-f*22,3,3,Color(1,1,1,0.55f*(1-f))); } // steam
		if(down) pic("r_mcrib_platen_down",o.x+77,24); else pic("r_mcrib_platen_up",o.x+77,0);
		bool lit=step!="alarm"||fmodf(clock,0.6f)<0.4f; int t=(int)ceilf(left); say(f_("%d:%02d",t/60,t%60),R2((o.x+78)*2,384+238,90,34),30,lit?Color("6cff5c"):Color("1c4018"),1,'c',round_font());
		for(int i=0;i<3;i++){ V2 r=key(i).position; pic(i==2&&(down||(step=="alarm"&&lit))?"r_mcrib_key_on":"r_mcrib_key",r.x+o.x,r.y); say(KEYS[i],R2((r.x+o.x)*2+4,384+r.y*2+2,68,32),20,INK); }
		V2 at=FLAT+o; if(step=="tray"&&held) at=V2(maxf(item.x,FLAT.x-10)+o.x,FLAT.y); pic("r_mcrib_tray_flat",at.x,at.y); for(size_t i=0;i<lifted.size();i++) pic("r_mcrib_done",at.x+14+19*i,at.y+9);
		if(step.is({"fast","clock"})) pic(step=="clock"?"r_skip_on":"r_skip",o.x+SKIP.x,SKIP.y);
		V2 tool=step=="lift"&&held?pos:TURNER+o; pic("r_mcrib_spatula",tool.x-15,tool.y-12); if(step=="lay"&&held) pic("r_mcrib_stack",pos.x-25,pos.y-20);
	}
	void outline(R2 r){ // A dashed frame: here goes something.
		const Color c("ffe0a0"); V2 a=r.position,b=r.end(); for(int i=0;i<(int)r.size.x;i+=6){ dot(a.x+i,a.y,3,1,c); dot(a.x+i,b.y,3,1,c); } for(int i=0;i<(int)r.size.y;i+=6){ dot(a.x,a.y+i,1,3,c); dot(b.x,a.y+i,1,3,c); }
	}
	void at_sauce(V2 o){
		bool building=step.is({"go","patty","shut","carry"}); float up=building?0:pan_y; if(step=="in"&&busy>0) up=lerpf(122,pan_y,busy/0.35f); up=roundf(up);
		int want=building?stock-(step=="patty"&&held):stock>0?9:0; if(want!=baked){ baked=want; full.copy(g.picture("r_mcrib_pan")); if(want==9) full.blend(&sheet,IN.x,IN.y); else for(int i=0;i<want;i++) full.blend(g.picture("r_mcrib_sauced"),IN.x,IN.y+STEP*i); }
		low(&full,(PAN.x+o.x)*2,384+(PAN.y-up)*2);
		// The cabinet's front hides what is in the slot; the shelf itself stays below the pan.
		g.draw_texture_rect_region(g.picture("r_mcrib_cabinet"),R2(o.x*2,384,512,52),R2(0,0,512,52)); dot(PAN.x+o.x+29,8,40,9,Color("0c140c")); say("MRIB",R2((PAN.x+o.x+29)*2,384+14,80,22),18,Color("6cff5c"));
		if(building) open_box(step!="carry"||!held?NEAR+o:V2(place.x-54+o.x,NEAR.y));
		else { V2 a=tray_at+o; pic("r_mcrib_tray",a.x,a.y); if(stock==0){ float gone=step=="tip"&&busy>0?6*(1-busy/0.5f):0; for(int i=0;i<6;i++){ V2 c=(i>=gone?a:PAN+o)+IN; pic("r_mcrib_patty",c.x,c.y+STEP*i); } } }
		V2 tool=FORK+o; if(step=="soak"&&held) tool=pos;
		if(step=="patty"&&held){ V2 high=pos-V2(0,10); mid("r_mcrib_sauced",pos+V2(3,8),Color(0,0,0,0.45f)); mid(&risen,high); tool=high+V2(6,2); // above the pan, with its shadow below
			for(int i=0;i<7;i++) if(i<7*(1-drip/DRIPS)){ float f=fmodf(clock*2.2f+i*0.31f,1); dot(pos.x-34+i*11,pos.y+6+f*30,3,4+i%2,Color("f07840")); } } // fewer and fewer drops
		pic("r_mcrib_fork",tool.x-13,tool.y-66);
	}
	void at_toaster(V2 o){
		const char*const N[2]={"r_mcrib_crown","r_mcrib_cut"};
		for(int i=0;i<2;i++) if(!into[i]&&!toasted&&!(step=="toast"&&held&&carrying==i)) mid(N[i],BUNS[i]+o);
		pic("r_mcrib_toaster_front",104+o.x,0);
		if(step=="toast"){ for(int i=0;i<2;i++) if(into[i]) dot(o.x+124+4*i,i==0?5:3,100-8*i,2,Color("e8a850"));
			if(busy>0){ dot(o.x+116,111,120,9,Color(1,0.45f,0.1f,0.35f+0.25f*sinf(clock*9))); for(int i=0;i<8;i++){ float f=fmodf(clock*0.8f+i*0.37f,1); dot(o.x+124+(i*29)%100,2-f*2,3,2,Color(1,1,1,0.5f*(1-f))); } }
			else if(held) mid(N[carrying],item); }
		if(toasted&&step=="out"){ float dx=held?place.x-174:0; for(V2 c:CHUTE) mid("r_mcrib_toasted",c+o+V2(dx,0)); }
	}
	void small_box(V2 at){pic("r_mcrib_box_small",roundf(at.x)-38,roundf(at.y)-38);}
	void open_box(V2 at){
		if(shut){ pic("r_mcrib_box_shut",roundf(at.x),at.y+56); return; } pic("r_mcrib_box_open",roundf(at.x),at.y); if(!filled_) return;
		V2 c=at.round()+CROWN; mid("r_mcrib_toasted",c); mid("r_mcrib_toasted",at.round()+HEEL); for(size_t i=0;i<onions.size();i++) onion(i,c+onions[i]); for(V2 p:pickles) mid("r_mcrib_pickle",c+p); if(meat) mid("r_mcrib_sauced",at.round()+HEEL);
	}
	void at_table(V2 o){
		V2 at=BOX+o; if(step=="go"&&held) at.x=place.x-54+o.x; open_box(at);
		if(step=="buns"){ V2 p=held?item:PILE[0]+o; mid("r_mcrib_toasted",p+V2(0,46)); mid("r_mcrib_toasted",p); }
		if(step=="pickles"&&(lesson()||quiet>g.HINT_AFTER)) for(V2 q:spots()) if(!overlaps(q)) g.draw_arc((at+CROWN+q)*2+V2(0,384),17,0,TAU,24,PINK,2);
		if(held&&holding==0) for(int i=0;i<5;i++) onion(i,pos+V2((i*9)%17-8,(i*7)%11-12)); else if(held&&holding==1) mid("r_mcrib_pickle",pos);
	}
	void carried(V2 at)override{small_box(at+V2(0,8));}
	void ticket()override{
		auto&o=order(); say(o.title,R2(290,100,212,36),24); g.draw_texture(g.picture("r_mcrib_side"),V2(331,134)); bool playing=phase=="work";
		for(int k=0;k<2;k++){ int y=k?258:222,have=!playing?0:k?pickles.size():onions.size(),lo=k?o.pickles:o.lo,hi=k?o.pickles:o.hi; Tex*t=g.picture(k?"r_mcrib_pickle":"r_mcrib_onion1"); g.draw_texture(t,(V2(314,y)-t->get_size()/2).round());
			if(hi==0) g.draw_line(V2(298,y+14),V2(330,y-14),PINK,4); // crossed out
			Str want=k||hi==0?f_("%d",hi):f_("%d - %d",lo,hi); say(f_("%d  /  %s",have,want.c_str()),R2(338,y-17,156,34),22,have>=lo&&have<=hi?PINK:INK); }
	}
	// --- test (on the PC only)
#if defined(PC)||defined(AUTOTEST)
	std::vector<V2> rub(){ std::vector<V2> l={FORK}; for(int i=0;i<7;i++){ int s=i%2?1:-1; l.push_back(PAN+V2(49-34*s,12+16*i)); l.push_back(PAN+V2(49+34*s,12+16*i)); } return l; } // with the fork over the whole pan
	std::vector<V2> sprinkle(int many){ std::vector<V2> l={tub(0)}; V2 c=corner()+CROWN; for(int i=0;i<many;i++) l.push_back(c+V2((i/4)%2==0?-27+18*(i%4):27-18*(i%4),-8+4*(i/4))); return l; } // a stroke that drops about this many onions
	std::vector<V2> twice(){ auto l=sprinkle(20),b=l; l.insert(l.end(),b.begin()+1,b.end()); return l; }
	void push_button(int i){g.tap(px(key(i).get_center()));}
	void careful(){ // Sprinkles until there are enough, and lets go.
		auto l=twice(); g.press(px(l[0])); for(size_t i=1;i<l.size();i++) for(int k=0;k<5;k++){ g.move_pointer(px(l[i-1].lerp(l[i],(k+1)/5.0f))); if((int)onions.size()>=order().lo){ g.release(px(pos)); return; } } g.release(px(pos));
	}
	void one(){ // plays the step that is on
		if(step=="lay") way_({DRAWER,MARKS[0],MARKS[1],MARKS[2],MARKS[5],MARKS[4],MARKS[3]}); else if(step.is({"key","alarm"})) push_button(2); else if(step=="fast") g.tap(468,712); else if(step=="clock") wait(3);
		else if(step=="lift") way_({TURNER,MARKS[3],MARKS[4],MARKS[5],MARKS[2],MARKS[1],MARKS[0]}); else if(step=="tray") way_({V2(80,166),V2(245,166)}); else if(step=="tip"){ way_({DRY+V2(49,60),PAN+V2(49,60)}); wait(0.6f); } else if(step=="soak") way_(rub());
		else if(step=="in"){ way_({PAN+V2(49,90),PAN+V2(49,5)}); wait(0.4f); } else if(step=="toast"){ way_({BUNS[0],SLOT}); way_({BUNS[1],SLOT}); wait(2); } else if(step=="out") way_({V2(174,166),V2(245,166)}); else if(step=="buns") way_({PILE[0],BOX+CROWN});
		else if(step=="onions") careful(); else if(step=="pickles") way_({tub(1),corner()+CROWN+free_spot()}); else if(step.is({"go","carry"})) way_({box_mid(),V2(250,box_mid().y)});
		else if(step=="patty"){ way_({PAN+V2(49,50),PAN+V2(49,20)},false); wait(1.1f); g.move_pointer(px(NEAR+HEEL)); g.release(px(NEAR+HEEL)); } else if(step=="shut") way_({NEAR+V2(54,20),NEAR+V2(54,70)}); else if(step=="serve") way_({place-V2(0,20),TRAY-V2(0,20)});
	}
	void make(const char*until=""){ // Plays one order, from where it is to the step named, without a mistake.
		for(int i=0;i<40;i++){ if(phase!="work"||step==until) return; Step a=step; size_t c=pickles.size(); one(); wait(0.35f); if(phase=="work"&&step==a&&pickles.size()==c){ printf("stuck at %s %s cover %d / %d onions %d\n",a.s,order().id,cover,whole,(int)onions.size()); g.problems++; return; } }
	}
	void run(bool late){
		g.go("mcrib"); wait(0.3f); for(int i=0;i<2;i++){ wait(0.3f); g.tap(423,667); }
		for(int k=0;k<ORDERS;k++){ CHECK(phase=="ask"&&n==k); wait(0.5f); g.tap(256,600); CHECK(phase=="work"&&step==(k==1?"toast":"lay")); if(late&&k==2) wait(5.1f); make();
			const int S[3]={5,4,5}; CHECK(phase=="thanks"&&shut&&meat&&(int)pickles.size()==order().pickles&&stock==S[k]); CHECK((int)onions.size()>=order().lo&&(int)onions.size()<=order().hi); wait(0.2f); if(phase=="thanks"&&time>0.4f) g.tap(256,600); }
		CHECK(g.state=="finish");
	}
	bool start_at(int kind,const char*until,int who=1){ g.go("mcrib"); g.age=1; n=who; orders[who]=kind; phase="ask"; advance(); slide=0; make(until); slide=0; return step==until&&g.faults==0; }
	void test()override{
		run(false); CHECK(g.final_score()==100); run(true); CHECK(g.final_score()==100-HELP);
		for(int k=0;k<5;k++) for(int who:{1,2}){ CHECK(start_at(k,"serve",who)); make(); CHECK(phase=="thanks"&&clean&&g.faults==0); } // every order, with a new batch and from the cabinet
		CHECK(start_at(0,"key",2)); push_button(0); push_button(1); CHECK(g.faults==5&&step=="key"&&!down); push_button(2); CHECK(down&&step=="fast"); // one mistake, counted once
		CHECK(start_at(0,"lay",2)); way_({DRAWER,MARKS[0],MARKS[1]}); CHECK(laid.size()==2&&g.faults==0&&step=="lay"); way_({DRAWER,MARKS[2],MARKS[5],MARKS[4],MARKS[3]}); CHECK(step=="key"); // letting go early is no mistake
		CHECK(start_at(0,"onions")); g.tap(px(tub(1))); CHECK(g.faults==4&&pickles.empty()); g.tap(px(tub(3))); CHECK(g.faults==9); // pickles too early; cheese is not on it
		way_({tub(0),BOX+CROWN}); CHECK(step=="onions"&&onions.size()>0&&onions.size()<8&&g.faults==9); way_(twice()); CHECK(step=="pickles"&&onions.size()==12&&g.faults==13); // too few: only a remark, and they stay; too many
		way_({tub(1),BOX+CROWN}); way_({tub(1),BOX+CROWN+V2(8,2)}); CHECK(pickles.size()==1&&g.faults==16); way_({tub(1),V2(30,150)}); CHECK(pickles.size()==1&&g.faults==16); // on the other one; beside the box: nothing happens
		way_({tub(1),BOX+CROWN+V2(22,0)}); CHECK(pickles.size()==2&&step=="go");
		CHECK(start_at(1,"pickles")); g.tap(px(tub(0))); CHECK(g.faults==5&&onions.empty()); CHECK(start_at(2,"go")&&pickles.empty());
		CHECK(start_at(0,"patty")); way_({PAN+V2(49,50),NEAR+HEEL}); CHECK(g.faults==3&&!meat&&stock==5); make("shut"); CHECK(meat&&stock==4&&g.faults==3); // without letting it drip
		CHECK(start_at(0,"soak",2)); way_({FORK,PAN+V2(49,50)}); CHECK(step=="soak"&&cover>0&&g.faults==0); auto l=rub(); l.erase(l.begin()); way_(l); CHECK(step=="in"); // what is covered stays covered; without fetching the fork
		n=0; phase="ask"; advance(); slide=0; make("key"); push_button(0); CHECK(g.faults==0&&step=="key"); // and the lesson is free
	}
	void shots()override{ // a picture of every step, and of some half done
		g.go("mcrib"); wait(0.3f); g.shot("card"); page=1; g.shot("card2"); phase="ask"; time=1; g.shot("ask"); start_at(4,"lay",2); Step last_="";
		for(int i=0;i<40&&phase=="work";i++){ bool fresh=step!=last_; if(fresh) g.shot(step.s); last_=step; auto half=[&](std::vector<V2> l,const char*name){ way_(l,false); g.shot(name); };
			if(fresh){
				if(step=="lay") half({DRAWER,MARKS[0],MARKS[1],MARKS[2]},"laying"); else if(step=="clock"){ wait(1); g.shot("cooking"); } else if(step=="lift") half({TURNER,MARKS[3],MARKS[4]},"lifting"); else if(step=="tray") half({V2(80,166),V2(140,166)},"tray_half");
				else if(step=="tip") half({DRY+V2(49,60),DRY+V2(90,60)},"tipping"); else if(step=="soak") half({FORK,PAN+V2(15,12),PAN+V2(83,12),PAN+V2(83,40),PAN+V2(15,40),PAN+V2(60,60)},"soaking"); else if(step=="in") half({PAN+V2(49,90),PAN+V2(49,50)},"pushing");
				else if(step=="toast"){ half({BUNS[0],V2(110,70)},"bun"); g.move_pointer(px(SLOT)); g.release(px(SLOT)); way_({BUNS[1],SLOT}); wait(0.8f); g.shot("toasting"); wait(1.4f); continue; } else if(step=="buns") half({PILE[0],V2(80,95)},"bun_box"); else if(step=="onions") half({tub(0),BOX+CROWN-V2(20,0),BOX+CROWN+V2(20,0)},"sprinkling");
				else if(step=="pickles") half({tub(1),BOX+V2(40,10)},"pickle"); else if(step=="patty"){ way_({PAN+V2(49,50),PAN+V2(30,30)},false); wait(0.4f); g.shot("dripping"); wait(0.8f); g.shot("dripped"); } else if(step=="carry") half({box_mid(),box_mid()+V2(40,0)},"carrying");
				if(held&&step!="patty") g.release(px(pos)); else if(held){ g.move_pointer(px(NEAR+HEEL)); g.release(px(NEAR+HEEL)); wait(0.35f); continue; }
			}
			if(phase=="work"&&step==last_) one(); wait(0.35f); }
		wait(1.5f); g.shot("thanks"); n=0; phase="ask"; advance(); wait(0.5f); g.shot("lesson"); make("pickles"); wait(1); g.shot("lesson_pickles");
	}
#endif
};
}
Activity*make_mcrib(){return new Mcrib;}
