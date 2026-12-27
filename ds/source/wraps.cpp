// Snack Wraps. Port of outputs/source/wraps.gd: same names, same order, same rules. What is fact and what is ours: work/b32/wraps/RESEARCH.md.
#include "shift.h"
namespace {
constexpr V2 PLATE(180,118),PILE(52,153); constexpr R2 STEAMER(112,54,136,118); // places are the middle, in pixels of the lower screen
constexpr float WARM=6,GREEN[2]={0.5f,0.9f}; // seconds from cold to dry, and where the needle is right
constexpr V2 C(128,118),O(78,68); // middle of the tortilla on the table, corner of its picture
constexpr float FOLD=144,SIDE=112; // height of the lower fold, and place of the one on the left
constexpr V2 PAPER(72,58),PACK(108,61),SEAL(128,108);
const char*const SAUCES[4]={"ranch","pepper","honey","chipotle"}; constexpr V2 STANDS[4]={V2(31,111),V2(31,175),V2(225,111),V2(225,175)}; // lower edge of the bottles
constexpr float LINE[2]={82,130}; constexpr int CELLS=14;
const char*const BINS[4]={"lettuce","cheese","crispy","grilled"};
constexpr float PORTION[2]={16,10},RANGE[2][2]={{14,20},{8,13}},FLOW[2]={8,5.5f},MOST[2]={28,20}; // lettuce, cheese: grams, what is good enough, grams a second, the most
constexpr V2 STAMPS[2]={V2(36,118),V2(220,118)}; // crispy, grilled
constexpr float SPIN=2.6f; // rolls a second at most: 0.4 s for one
const std::vector<std::vector<const char*>> CARDS={{"Customer's Expectations","A soft, warm tortilla","The right sauce and chicken","Rolled up tightly"},{"How to Make It","Lettuce: 16 grams","Cheese: 10 grams","Too full won't close"}};
const char*const ASKS[2]={"1 Snack Wrap, please!","2 Snack Wraps, please!"};
const char*const TELL[][2]={{"load","Put a tortilla into the steamer"},{"lid","Swipe the lid down"},{"open","Tap the steamer when the needle is in the green"},{"go","Slide the warm tortilla to the right"},
	{"sauce","Take the sauce and draw a line down the middle"},{"lettuce","Hold lettuce over the tortilla. Let go in the green"},{"cheese","Now the cheese. Let go in the green"},{"chicken","Put the chicken on top"},
	{"fold","Swipe the bottom of the tortilla up"},{"less","Tap the filling to take some out"},{"side","Swipe the left side over the filling"},{"tuck","Pull it back to the left to make it tight"},{"roll","Roll it to the right, not too fast"},
	{"paper","Swipe the paper over from the left"},{"sticker","Tap the sticker for this chicken"},{"carry","Slide the wrap to the right"},{"serve","Put it on the tray"}};
const char*const OOPS[7]={"It is still cold. Wait for the green","Too long, it dried out. Take a new one","Check the order","Sauce, lettuce, cheese, then chicken","Too full! Take some out","Too fast! It came open","It came open. Roll it all the way"};
const char*const TALK="One done. Now the next one";
struct Piece { Step sauce,meat; bool operator==(const Piece&o)const{return sauce==o.sauce&&meat==o.meat;} };
int find(const char*const*l,int n,const Step&s){ for(int i=0;i<n;i++) if(s==l[i]) return i; return -1; }
int sauce_no(const Step&s){return find(SAUCES,4,s);} int bin_no(const Step&s){return find(BINS,4,s);} int meat_no(const Step&s){return s=="grilled";}
const char*name_of(const Step&s){ static const char*const T[][2]={{"ranch","Ranch"},{"pepper","Spicy Pepper"},{"honey","Honey Mustard"},{"chipotle","Chipotle BBQ"},{"lettuce","Lettuce"},{"cheese","Cheese"},{"crispy","Crispy"},{"grilled","Grilled"}}; for(auto&t:T) if(s==t[0]) return t[1]; return ""; }
const char*tell(const Step&s){ for(auto&t:TELL) if(s==t[0]) return t[1]; return ""; }
float pull_of(const Step&s){return s=="tuck"?26:s=="roll"?80:s=="paper"?44:40;} // how far the finger goes
struct Name { char s[32]; Name(const char*a,const char*b="",int i=-1){ if(i<0) snprintf(s,32,"r_wraps_%s%s",a,b); else snprintf(s,32,"r_wraps_%s%s%d",a,b,i); } operator const char*()const{return s;} };

struct Wraps : Shift {
	std::vector<std::vector<Piece>> orders;
	int w=0,loaded=0; float heat=0; V2 place; bool line[CELLS]={}; float amount[2]={0,0}; // which wrap of the order, tortillas in the steamer
	Step chicken="",holding=""; bool known=false; // known: the player has seen that it is too full
	float f=0,aim=0; int spill=0; // how far the fold or the roll is, and how far the finger is; rings while pouring
	Image bare; int have=-1; Image heaps; int heaped=-1; // the table with its bottles and words as one picture, for speed, and what it shows (see layer); the same for all that lies on the tortilla

	const std::vector<Piece>&now(){return orders[n];}
	void deal()override{
		std::vector<Piece> all; for(auto s:SAUCES) for(int m=2;m<4;m++) if(strcmp(s,"ranch")||m!=2) all.push_back({s,BINS[m]});
		shuffle(all); std::vector<Piece> third={all[1]};
		for(size_t i=2;i<all.size();i++) if(all[i].sauce!=all[1].sauce){ third.push_back(all[i]); break; }
		orders={{{"ranch","crispy"}},{all[0]},third};
	}
	Str title()override{return "Snack Wraps";}
	void icon(V2 at)override{g.draw_texture(g.picture("r_icon_wraps"),at);}
	const std::vector<std::vector<const char*>>&cards()override{return CARDS;}
	Str ask()override{return ASKS[now().size()-1];}
	const Piece&one(){return now()[mini(w,(int)now().size()-1)];}
	bool last(){return w==(int)now().size()-1;}
	void begin()override{ w=0; loaded=0; heat=0; empty(); scene="warm"; to("load"); forget(); }
	void empty(){ for(bool&b:line) b=false; amount[0]=amount[1]=0; chicken=""; holding=""; known=false; f=aim=0; }
	void good()override{ Shift::good(); g.ttl=0; } // an old remark does not stay into the next step
	void turn(const char*next){ f=aim=0; holding=""; to(next); } // to a step on the table
	int over(){ for(int k=0;k<2;k++) if(amount[k]>RANGE[k][1]) return k; return -1; }
	bool near(V2 at,float x,float y){return fabsf(pos.x-at.x)<=x&&fabsf(pos.y-at.y)<=y;}
	static V2 bin(int i){return V2(33.5f+63*i,22);}
	int laid(){ int k=0; for(bool b:line) k+=b; return k; }
	static float cell(int i){return lerpf(LINE[0],LINE[1],i/(CELLS-1.0f));}
	void hold(V2 at){ held=true; grip=at-pos; item=at; place=at; g.bell(99); }

	// --- touches
	void touch(V2 p)override{
		if(step=="load"){ if(near(PILE,52,34)) hold(PILE); }
		else if(step=="lid"){ if(STEAMER.grow(6).has_point(p)&&p.y<140){ held=true; grip=p; } }
		else if(step=="open"){
			if(STEAMER.grow(6).has_point(p)){
				if(heat<GREEN[0]) slip(3,OOPS[0]);
				else { g.bell(0x3f); good(); to("go"); } // too late is seen to in working
				return;
			}
		}
		else if(step=="go"){ if(near(PLATE,60,34)) hold(PLATE); }
		else if(step=="sauce"){
			for(int i=0;i<4;i++) if(near(STANDS[i]-V2(0,22),31,33)){
				if(one().sauce!=SAUCES[i]){ slip(5,OOPS[2]); return; }
				holding=SAUCES[i]; held=true; g.bell(99); return;
			}
			early(p); return;
		}
		else if(step.is({"lettuce","cheese"})){
			int i=at_bin(p); if(i>=0){
				if(step==BINS[i]){ holding=step; held=true; spill=0; g.bell(99); }
				else if(i>bin_no(step)) slip(4,OOPS[3]);
				return;
			}
		}
		else if(step=="chicken"){
			int i=at_bin(p); if(i>=2){
				if(one().meat==BINS[i]){ holding=BINS[i]; hold(p); } else slip(5,OOPS[2]);
				return;
			}
		}
		else if(step.is({"fold","side","tuck","roll","paper"})){
			if(step=="fold"&&over()>=0&&known&&p.y<FOLD-14&&near(C,40,56)){ // take some out again
				int k=over(); amount[k]=maxf(PORTION[k],amount[k]-3); g.bell(101); quiet=0; if(over()<0) good(); return;
			}
			if(near(C,66,68)){ held=true; grip=p; aim=f; }
		}
		else if(step=="sticker"){
			for(int k=0;k<2;k++) if(near(STAMPS[k],34,34)){
				if(k!=meat_no(one().meat)){ slip(5,OOPS[2]); return; }
				g.bell(105); animate(0.3f,[this]{ good(); turn("carry"); }); return;
			}
		}
		else if(step=="carry"){ if(near(PACK+V2(20,46),40,60)) hold(PACK); }
		else if(step=="serve"){ if(near(place,50,36)) hold(place); }
		if(!held&&busy<=0) quiet+=1;
	}
	int at_bin(V2 p){ for(int i=0;i<4;i++) if(fabsf(p.x-bin(i).x)<=31.5f&&p.y<48) return i; return -1; }
	void early(V2 p){ if(at_bin(p)>=0) slip(4,OOPS[3]); else quiet+=1; }

	void drag()override{
		if(step=="load"){
			follow(); place=item;
			if(near(PLATE-grip,38,34)){ loaded++; g.bell(105); held=false; quiet=0; if(loaded==(int)now().size()){ good(); to("lid"); } }
		}
		else if(step=="lid"){ if(pos.y-grip.y>24){ g.bell(0x3e); good(); heat=0; to("open"); } }
		else if(step=="go"){ follow(PLATE.y+20); place=item; if(out(true)){ g.bell(0x29); to("sauce","table",1); } }
		else if(step=="sauce"){
			if(fabsf(pos.x-C.x)<18){
				for(int i=0;i<CELLS;i++) if(!line[i]&&fabsf(pos.y-cell(i))<5){ line[i]=true; quiet=0; if(laid()%5==1) g.bell(0x44); }
				if(laid()==CELLS){ good(); turn("lettuce"); }
			}
		}
		else if(step=="chicken") item=pos;
		else if(step=="fold") pull(grip.y-pos.y);
		else if(step.is({"side","paper"})) pull(pos.x-grip.x);
		else if(step=="tuck") pull(grip.x-pos.x);
		else if(step=="roll"){ float before=aim; aim=clampf((pos.x-grip.x)/pull_of(step),0,1); if(aim>before) quiet=0; if(aim-f>0.45f) open_up(OOPS[5]); }
		else if(step=="carry"){ follow(); place=V2(maxf(item.x,PACK.x-14),PACK.y); if(out(true)) away(); }
		else if(step=="serve"){ follow(); place=item; if(fabsf(place.x-TRAY.x)<32&&fabsf(place.y-TRAY.y+8)<34){ g.bell(106); serve(); } }
	}
	void pull(float far){
		f=clampf(far/pull_of(step),0,1);
		if(step=="fold"&&f>0.6f&&over()>=0){ held=false; f=0; known=true; g.bell(0x32); slip(5,OOPS[4]); }
		else if(f>=1){
			if(step=="fold"){ g.bell(101); good(); turn("side"); }
			else if(step=="side"){ g.bell(101); good(); turn("tuck"); }
			else if(step=="tuck"){ g.bell(101); good(); turn("roll"); }
			else if(step=="paper"){ g.bell(0x45); animate(0.35f,[this]{ good(); turn("sticker"); }); }
		}
	}
	void open_up(const char*words){ held=false; f=aim=0; g.bell(0x32); slip(3,words); }
	void rolled(){ held=false; f=1; g.bell(101); animate(0.35f,[this]{ good(); turn("paper"); }); }
	void away(){
		g.bell(0x48);
		if(last()){ forget(); place=V2(190,150); to("serve","counter",1); return; }
		w++; empty(); good(); turn("sauce"); g.message(TALK);
	}
	void let_go()override{
		if(step.is({"lettuce","cheese"})){
			holding=""; int k=bin_no(step);
			if(amount[k]>=RANGE[k][0]){ if(amount[k]<=RANGE[k][1]) good(); turn(k==0?"cheese":"chicken"); }
		}
		else if(step=="sauce") holding=""; // what is on the tortilla stays
		else if(step=="chicken"){ chicken=holding; g.bell(105); good(); turn("fold"); } // a tap on the pan is enough
		else if(step.is({"fold","side","tuck","paper"})) f=0;
		else if(step=="roll"){ if(aim>0.85f){ aim=1; held=false; } else if(aim>0.15f) open_up(OOPS[6]); else f=aim=0; }
		else if(step=="serve") place=V2(190,150);
	}
	bool working(float dt)override{
		if(step=="open"){
			float before=heat; heat+=dt/WARM;
			if(lesson()) heat=minf(heat,0.7f); // the needle waits in the lesson
			if(before<GREEN[0]&&heat>=GREEN[0]) g.bell(0x41);
			if(heat>=1){ slip(3,OOPS[1]); loaded=0; heat=0; to("load"); }
			return heat<GREEN[0];
		}
		if(step.is({"lettuce","cheese"})){
			if(held&&above()){ int k=bin_no(step); amount[k]=minf(MOST[k],amount[k]+FLOW[k]*dt); if((int)(amount[k]/3)!=spill){ spill=(int)(amount[k]/3); g.bell(101); } }
		}
		else if(step=="roll"&&aim>f){
			float before=f; f=minf(aim,f+SPIN*dt); if((int)(before*4)!=(int)(f*4)) g.bell(0x27);
			if(f>=1||(!held&&f>=aim)) rolled();
			return true;
		}
		return held;
	}
	bool above(){return near(C,54,62);}
	Str help()override{ return tell(step=="fold"&&over()>=0&&(known||!lesson())?Step("less"):step); }
	bool goal(V2&at)override{
		bool first=fmodf(time,3)<1.5f; float t=fmodf(time,1.5f)/1.5f;
		if(step=="load") at=first?PILE-V2(0,10):PLATE;
		else if(step=="lid") at=V2(180,66+40*t);
		else if(step=="open"){ if(heat<GREEN[0]) return false; at=V2(180,116); }
		else if(step=="go") at=PLATE+V2(50*t,0);
		else if(step=="sauce") at=first?STANDS[sauce_no(one().sauce)]-V2(0,24):V2(C.x,lerpf(LINE[0],LINE[1],t));
		else if(step.is({"lettuce","cheese"})) at=first?bin(bin_no(step)):C;
		else if(step=="chicken") at=first?bin(bin_no(one().meat)):C;
		else if(step=="fold") at=known&&over()>=0?C-V2(0,10):V2(C.x,FOLD+16-40*t);
		else if(step.is({"side","paper"})) at=V2(92+44*t,C.y);
		else if(step=="tuck") at=V2(144-28*t,C.y);
		else if(step=="roll") at=V2(118+70*t,C.y);
		else if(step=="sticker") at=STAMPS[meat_no(one().meat)];
		else if(step=="carry") at=V2(C.x+60*t,C.y);
		else if(step=="serve") at=first?place:TRAY-V2(0,8);
		else return false;
		return true;
	}
	Str status()override{
		if(step.is({"lettuce","cheese"})){ int k=bin_no(step); return f_("%s   %d / %d g",name_of(step),(int)roundf(amount[k]),(int)PORTION[k]); }
		return now().size()>1&&scene=="table"?f_("Wrap %d / %d",w+1,(int)now().size()):Str();
	}

	// --- drawing
	void mid(const char*name,V2 at,Color tint=WHITE){ Tex*t=g.picture(name); g.draw_texture(t,(at*2+V2(0,384)-t->get_size()/2).round(),tint); }
	void put(const char*name,V2 at){pic(name,roundf(at.x),roundf(at.y));}
	void low(const char*name,V2 at){mid(name,at-V2(0,g.picture(name)->oh/4.0f));}
	void bit(const char*name,R2 from,R2 to_){ // a part of a picture, pressed into another size
		if(to_.size.x<0.5f||to_.size.y<0.5f) return;
		g.draw_texture_rect_region(g.picture(name),R2(to_.position*2+V2(0,384),to_.size*2),R2(from.position*2,from.size*2));
	}
	int layer(){return step.is({"paper","sticker"})?5:holding==""?4:sauce_no(holding)<0?4:sauce_no(holding);} // the stickers, all the bottles, or all but one
	void forget(){ have=-1; std::vector<u16_>().swap(bare.data); bare.direct=nullptr; bare.w=bare.h=0; }
	void ground(const char*station,float x)override{ if(slide<=0&&scene=="table"&&have==layer()){ g.draw_texture(&bare,V2(0,384)); return; } g.draw_texture(g.picture(Name(station)),V2(x*2,384));}
	void props(float x)override{
		g.draw_set_transform(); V2 o(roundf(x),0);
		if(scene=="warm") at_steamer(o); else if(scene=="table") at_table(o); else if(scene=="counter") parcels(place+o);
	}
	void steam(V2 at,float r,float al){g.draw_circle(at*2+V2(0,384),r,Color(1,1,1,al));}
	void at_steamer(V2 o){
		put("r_wraps_pile",V2(10,130)+o);
		if(step=="open"){
			put("r_wraps_shut",V2(112,80)+o);
			for(int i=0;i<7;i++){ float t=fmodf(clock*0.5f+i*0.37f,1); steam(o+V2(120+i*20+4*sinf(clock*2+i),84-t*46),10+t*16,(1-t)*minf(0.55f,0.15f+heat*0.6f)); } // more and more
			dial(o); return;
		}
		put("r_wraps_open",V2(112,54)+o); V2 at=(step=="go"&&held?place:PLATE)+o;
		for(int i=0;i<loaded;i++){
			mid("r_wraps_flat",at-V2(0,i*5));
			if(step=="go") for(int k=0;k<3;k++){ float t=fmodf(clock*0.7f+k*0.33f,1); steam(at+V2(-20+20*k,-10-t*26),6+t*10,(1-t)*0.4f); }
		}
		if(step=="load"&&held) mid("r_wraps_flat",place);
	}
	void dial(V2 o){
		R2 r((112+o.x)*2,384+28,272,36); float x=r.position.x,y=r.position.y,W=r.size.x,H=r.size.y;
		g.draw_rect(r.grow(4),BLACK); g.draw_rect(r,Color("5898e0")); g.draw_rect(R2(x+W*GREEN[0],y,W*(GREEN[1]-GREEN[0]),H),Color("40c048")); g.draw_rect(R2(x+W*GREEN[1],y,W*(1-GREEN[1]),H),Color("e04030"));
		needle(r,heat);
	}
	void needle(R2 r,float t){
		float x=roundf(r.position.x+r.size.x*clampf(t,0,1));
		g.draw_rect(R2(x-5,r.position.y-8,10,r.size.y+16),BLACK); g.draw_rect(R2(x-3,r.position.y-6,6,r.size.y+12),WHITE);
	}
	void fixed(V2 o){
		for(int i=0;i<4;i++) say(name_of(BINS[i]),R2((o.x+bin(i).x-25)*2,384+65,100,18),17,INK);
		if(step.is({"paper","sticker"})) for(int k=0;k<2;k++){ mid(Name("sticker_",BINS[2+k]),STAMPS[k]+o); say(name_of(BINS[2+k]),R2((STAMPS[k]+o).x*2-46,384+STAMPS[k].y*2+4,92,24),19,WHITE); }
		else for(int i=0;i<4;i++){ if(holding!=SAUCES[i]) low(Name("b_",SAUCES[i]),STANDS[i]+o); say(name_of(SAUCES[i]),R2((STANDS[i]+o).x*2-60,384+STANDS[i].y*2+1,120,20),17,INK); }
	}
	void at_table(V2 o){
		if(slide>0) fixed(o);
		else if(have!=layer()){ // a new state is always drawn into the lower screen first, so it can be copied from there
			fixed(o); if(bare.w!=256) bare.create(256,192); memcpy(bare.direct,screen_low,256*192*2); bare.touch(); have=layer();
		}
		whole(step=="sauce"&&w>0?o+V2(roundf(-130*(1-smoothstep(0,0.25f,time))),0):o);
		if(step.is({"lettuce","cheese"})) scale(o);
		if(held&&holding!=""){
			int b=bin_no(holding);
			if(b<0) low(Name("u_",holding),pos);
			else if(b<2){
				for(int i=0;i<3;i++) mid(Name(holding,"",i),pos+V2(-8+8*i,-14-4*(i%2)));
				if(above()) for(int i=0;i<8;i++){ float t=fmodf(clock*2.6f+i*0.37f,1); dot(pos.x-10+(i*7)%21,pos.y-8+t*22,4,2,b==0?Color("a8d858"):Color("ffb828")); }
			}
			else mid(Name(holding),pos);
		}
	}
	void scale(V2 o){ // the kitchen scale: how much there is, and what is right
		int k=bin_no(step); R2 r((79+o.x)*2,384+344,196,22); float most=MOST[k],a=RANGE[k][0]/most,b=RANGE[k][1]/most,x=r.position.x,y=r.position.y,W=r.size.x,H=r.size.y;
		g.draw_rect(r.grow(4),BLACK); g.draw_rect(r,Color("e8e8f0")); g.draw_rect(R2(x,y,W*amount[k]/most,H),k==0?Color("a8d858"):Color("ffb828"));
		g.draw_rect(R2(x+W*a,y,W*(b-a),H),Color("20a030"),false,5); needle(r,amount[k]/most);
	}
	static V2 heap(int i){ static constexpr V2 H[7]={V2(-3,-25),V2(4,-14),V2(-4,-3),V2(3,6),V2(-17,-14),V2(17,-4),V2(-16,4)}; return C+H[i]; } // the first four are a neat line, the rest makes it wide
	void filling(V2 o){
		static constexpr Color INKS[4][2]={{Color("fffff8"),Color("a89868")},{Color("f07038"),Color("b84018")},{Color("f4c030"),Color("b88810")},{Color("9c4420"),Color("5c240c")}};
		static constexpr int WAVE[CELLS]={0,2,-1,-1,2,0,-2,1,1,-2,0,2,-1,-1}; // round(2*sin(i*1.9))
		bool aside=step=="tuck"||(step=="side"&&f>0.5f); // lettuce and cheese: not past the fold on the left
		int many[2],what=sauce_no(one().sauce)|(chicken==""?0:1+meat_no(chicken))<<2; for(int k=0;k<2;k++){ many[k]=mini(7,(int)ceilf(amount[k]/PORTION[k]*4-0.4f)); what=what<<3|many[k]; } for(bool b:line) what=what<<1|b; what=what<<1|aside;
		constexpr V2 AT(92,66); // corner of the picture
		if(what!=heaped){
			heaped=what; if(heaps.w!=78) heaps.create(78,80); heaps.fill(CLEAR); auto&ink=INKS[sauce_no(one().sauce)];
			auto blob=[&](int x,int y,int w,int h,Color c){ for(int j=0;j<h;j++) for(int i=0;i<w;i++) heaps.set_pixel(x-(int)AT.x+i,y-(int)AT.y+j,c); };
			auto lay=[&](const char*name,V2 at){ Tex*t=g.picture(name); V2 p=((at-AT)*2-t->get_size()/2).round(); heaps.blend(t,(int)floorf(p.x/2+0.5f),(int)floorf(p.y/2+0.5f)); };
			for(int layer=0;layer<2;layer++) for(int i=0;i<CELLS;i++) if(line[i]){ int x=C.x+WAVE[i],y=roundf(cell(i)-2); if(layer==0) blob(x-4,y,9,5,ink[1]); else blob(x-3,y,7,4,ink[0]); }
			for(int k=0;k<2;k++) for(int i=0;i<many[k];i++) lay(Name(BINS[k],"",(i+k)%4),heap(i)+(k?V2(1,3):V2())+(aside?V2(5,0):V2()));
			if(chicken!="") lay(Name(chicken),V2(C.x,102));
		}
		g.draw_texture(&heaps,(AT+o)*2+V2(0,384));
	}
	void whole(V2 o){
		V2 at=O+o; float turn_=cosf(f*PI_); // from lying open (1) to lying folded over (-1)
		if(step.is({"sticker","carry"})){
			put(step=="carry"?Name("done_",one().meat):Name("parcel"),(step=="carry"&&held?place:PACK)+o);
			if(step=="sticker"&&busy>0) mid(Name("seal_",one().meat),STAMPS[meat_no(one().meat)].lerp(SEAL,1-busy/0.3f)+o);
			return;
		}
		if(step=="paper"){
			V2 p=PAPER+o; float shrink=busy>0?busy/0.35f:1; const char*paper="r_wraps_paper"; // then the right side goes under
			bit(paper,R2(36,0,40,122),R2(p.x+36,p.y,40,122)); bit(paper,R2(76,0,36,122),R2(p.x+76,p.y,36*shrink,122));
			if(turn_>0) bit(paper,R2(0,0,36,122),R2(p.x+36-36*turn_,p.y,36*turn_,122));
			put("r_wraps_roll1",V2(C.x-15,61)+o);
			if(turn_<0) bit("r_wraps_paper_left",R2(0,0,40,122),R2(p.x+36,p.y+20,-40*turn_,lerpf(102,72,1-shrink)));
			return;
		}
		put("r_wraps_paper",PAPER+o); const char*tort="r_wraps_tort",*cut="r_wraps_cut",*flap="r_wraps_flap",*left="r_wraps_left";
		if(step=="fold"){
			put(cut,at); if(turn_>0) bit(tort,R2(0,76,101,25),R2(at.x,FOLD,101,25*turn_));
			filling(o); if(turn_<0) bit(flap,R2(0,0,101,25),R2(at.x,FOLD+1+25*turn_,101,-25*turn_));
		}
		else if(step.is({"side","tuck"})){
			bool side=step=="side"; bit(cut,R2(34,0,67,77),R2(at.x+34,at.y,67,77));
			if(side&&turn_>0) bit(cut,R2(0,0,34,77),R2(SIDE+o.x-34*turn_,at.y,34*turn_,77));
			filling(o); bit(flap,R2(34,0,67,25),R2(at.x+34,FOLD-24,67,25));
			if(side&&turn_>0) bit(flap,R2(0,0,34,25),R2(SIDE+o.x-34*turn_,FOLD-24,34*turn_,25));
			else if(side) bit(left,R2(0,0,35,77),R2(SIDE+o.x,at.y,-35*turn_,77));
			else bit(left,R2(0,0,35,77),R2(SIDE+o.x,at.y,35-6*f,77));
		}
		else if(step=="roll"){
			float x=C.x-1+36*f;
			if(busy>0) x=lerpf(C.x,C.x+35,busy/0.35f);
			else { float from=x-O.x; bit(cut,R2(from,0,101-from,77),R2(x+o.x,at.y,101-from,77)); bit(flap,R2(from,0,101-from,25),R2(x+o.x,FOLD-24,101-from,25)); }
			put(Name("roll","",busy<=0?(int)(f*8)%3:1),V2(x-15,61)+o);
		}
		else { put(tort,at); filling(o); }
	}
	void parcels(V2 at){ int many=now().size(); for(int i=0;i<many;i++) mid(Name("small_",now()[i].meat),at+(many>1?V2(-6+12*i,-14+20*i):V2(0,-6))); }
	void carried(V2 at)override{parcels(at);}
	void row(int i,float y){ // one wrap of the order, in the upper screen
		const Piece&q=now()[i]; bool made=phase=="thanks"||(phase=="work"&&(i<w||scene=="counter"));
		if(phase=="work"&&i==w&&now().size()>1&&!made) g.draw_rect(R2(288,y-28,214,56),Color("ffe4f0"));
		g.draw_texture_rect(g.picture(Name("s_",q.sauce)),R2(296,y-27,30,54));
		say(name_of(q.sauce),R2(334,y-26,132,26),19,INK,1,'l'); say(name_of(q.meat),R2(334,y,132,26),19,q.meat=="crispy"?Color("c01c24"):Color("1c7c2c"),1,'l');
		if(made) g.draw_polyline({V2(472,y),V2(480,y+9),V2(494,y-11)},PINK,5);
	}
	void ticket()override{
		for(size_t i=0;i<now().size();i++) row(i,132+62*i);
		for(int k=0;k<2;k++){ float x=k==0?292:398,y=258; g.draw_texture_rect(g.picture(Name(BINS[k],"0")),R2(x,y-17,30,34)); say(f_("%d g",(int)PORTION[k]),R2(x+34,y-16,60,32),19,INK,1,'l'); }
	}
	void draw_talk()override{
		Shift::draw_talk(); if(phase!="ask") return;
		g.draw_rect(R2(200,30,286,64),WHITE); say(ask(),R2(190,18,306,28),22,BLACK); // the wraps stand in the balloon, below the words
		int many=now().size(); for(int i=0;i<many;i++){
			float x=343+(i-(many-1)/2.0f)*146; const Piece&q=now()[i]; g.draw_texture_rect(g.picture(Name("s_",q.sauce)),R2(x-68,43,30,54));
			say(name_of(q.sauce),R2(x-36,46,106,24),17,INK,1,'l'); say(name_of(q.meat),R2(x-36,70,106,24),17,INK,1,'l');
		}
	}

	// --- test (on the PC only)
#if defined(PC)||defined(AUTOTEST)
	void tap_(V2 p){g.tap(px(p));}
	void way(const std::vector<V2>&p,bool lift=true,float seconds=0){
		g.press(px(p[0])); for(size_t i=1;i<p.size();i++) for(int k=0;k<6;k++){ g.move_pointer(px(p[i-1].lerp(p[i],(k+1)/6.0f))); if(seconds>0) wait(seconds/6); }
		if(lift) g.release(px(p.back()));
	}
	void pour(int k,float grams){ way({bin(k),C},false); for(int i=0;i<600&&amount[k]<grams;i++) wait(0.01f); g.release(px(C)); } // holds a handful until there is that much
	void play(){ // the step that is on, without a mistake
		if(step=="load") way({PILE,PLATE}); else if(step=="lid") way({V2(180,66),V2(180,110)}); else if(step=="open"){ wait(WARM*0.6f-0.35f); tap_(PLATE); } else if(step=="go") way({PLATE,V2(248,118)});
		else if(step=="sauce") way({STANDS[sauce_no(one().sauce)]-V2(0,24),V2(C.x,80),V2(C.x,140)}); else if(step=="lettuce") pour(0,16); else if(step=="cheese") pour(1,10);
		else if(step=="chicken") way({bin(bin_no(one().meat)),C}); else if(step=="fold") way({V2(C.x,160),V2(C.x,110)}); else if(step=="side") way({V2(90,118),V2(140,118)});
		else if(step=="tuck") way({V2(140,118),V2(106,118)}); else if(step=="roll") way({V2(118,118),V2(204,118)},true,0.6f); else if(step=="paper") way({V2(84,118),V2(140,118)});
		else if(step=="sticker") tap_(STAMPS[meat_no(one().meat)]); else if(step=="carry") way({C,V2(248,118)}); else if(step=="serve") way({place,TRAY-V2(0,8)});
	}
	void make(const char*until=""){ // plays one order, from where it is to the step named
		for(int i=0;i<80;i++){ if(phase!="work"||step==until) return; Step a=step; int b=w,c=loaded; play(); wait(0.4f); if(phase=="work"&&step==a&&w==b&&loaded==c){ printf("stuck at %s f %g  %g %g\n",a.s,f,amount[0],amount[1]); g.problems++; return; } }
	}
	void run(bool late=false){
		g.go("wraps"); wait(0.3f); for(size_t i=0;i<cards().size();i++){ wait(0.3f); g.tap(423,667); }
		for(int k=0;k<ORDERS;k++){
			CHECK(phase=="ask"&&n==k); wait(0.5f); g.tap(256,600); CHECK(phase=="work"&&step=="load"); if(late&&k==2) wait(5.1f); make();
			CHECK(phase=="thanks"&&last()&&loaded==(int)now().size()&&chicken==one().meat); wait(0.2f); if(phase=="thanks"&&time>0.4f) g.tap(256,600);
		}
		CHECK(g.state=="finish");
	}
	bool start_at(const std::vector<Piece>&order,const char*until,int who=1){ g.go("wraps"); g.age=1; n=who; orders[who]=order; phase="ask"; advance(); slide=0; make(until); slide=0; return step==until&&g.faults==0; }
	void test()override{
		g.activity="wraps"; run(); CHECK(g.final_score()==100); run(true); CHECK(g.final_score()==100-HELP);
		for(int i=0;i<40;i++){ deal(); auto&o=orders; CHECK(o.size()==ORDERS&&o[0]==std::vector<Piece>({{"ranch","crispy"}})&&o[1].size()==1&&o[2].size()==2&&o[2][0].sauce!=o[2][1].sauce&&!in(o[1][0],o[2])); } // what is dealt
		for(auto s:SAUCES) for(int m=2;m<4;m++){ CHECK(start_at({{s,BINS[m]}},"serve")); make(); CHECK(phase=="thanks"&&clean&&g.faults==0); } // every sauce and chicken
		CHECK(start_at({{"honey","grilled"}},"open")); tap_(PLATE); CHECK(g.faults==3&&step=="open"); // still cold
		wait(WARM+0.2f); CHECK(g.faults==6&&step=="load"&&loaded==0); make("sauce"); CHECK(g.faults==6&&loaded==1); // dried out: a new one
		tap_(STANDS[0]-V2(0,20)); tap_(STANDS[3]-V2(0,20)); CHECK(g.faults==11&&holding==""); // wrong sauce, twice, counted once
		tap_(bin(2)); CHECK(g.faults==15); // out of turn
		way({STANDS[2]-V2(0,24),V2(C.x,80),V2(C.x,105)}); CHECK(step=="sauce"&&line[0]&&!line[CELLS-1]&&g.faults==15); // half a line stays, and costs nothing
		make("lettuce"); pour(0,6); CHECK(step=="lettuce"&&g.faults==15); // too little: go on
		pour(0,25); CHECK(step=="cheese"&&over()==0&&g.faults==15); pour(1,16); CHECK(step=="chicken"); // too much shows when it is folded
		tap_(bin(2)); CHECK(g.faults==20&&chicken==""); tap_(bin(3)); CHECK(step=="fold"&&chicken=="grilled"); // crispy; a tap is enough
		way({V2(C.x,160),V2(C.x,110)}); CHECK(step=="fold"&&g.faults==25&&known&&help()==tell("less")); for(int i=0;i<4;i++) if(over()>=0) tap_(C); CHECK(over()<0&&g.faults==25);
		way({V2(C.x,160),V2(C.x,140)}); CHECK(step=="fold"&&f==0&&g.faults==25); // half a fold springs back
		make("roll"); way({V2(118,118),V2(204,118)}); CHECK(step=="roll"&&f==0&&g.faults==28); // a flick
		way({V2(118,118),V2(160,118)},true,0.6f); wait(0.3f); CHECK(step=="roll"&&f==0&&g.faults==31); // let go halfway
		make("sticker"); tap_(STAMPS[0]); CHECK(g.faults==36&&step=="sticker"); make(); CHECK(phase=="thanks"&&!clean&&g.faults==36);
		CHECK(start_at({{"ranch","grilled"}},"roll")); way({V2(118,118),V2(204,118)},true,0.3f); wait(0.8f); CHECK(step=="paper"&&g.faults==0); // quick, but not too quick
		CHECK(start_at({{"ranch","crispy"}},"sauce",0)); tap_(STANDS[1]-V2(0,20)); CHECK(g.faults==0&&step=="sauce"); // the lesson is free, and the steamer waits
		CHECK(start_at({{"ranch","crispy"}},"open",0)); wait(20); CHECK(step=="open"&&heat<GREEN[1]);
	}
	// The same pictures as work/b32/wraps/look.gd takes of the PC game.
	void up(){g.release(px(pos));}
	void peek(const char*name,const std::vector<V2>&p,float seconds=0,float more=0){ way(p,false,seconds); if(more>0) wait(more); g.shot(name); up(); }
	void half(const char*s,V2 a,V2 b){ make(s); g.shot(s); peek((Str(s)+"_half").c_str(),{a,b}); }
	void shots()override{
		g.go("wraps"); wait(0.4f); for(int i=0;i<2;i++){ g.shot("card"); wait(0.4f); g.tap(423,667); } wait(0.5f); g.shot("ask"); g.tap(256,600); wait(0.4f);
		half("load",PILE,V2(110,130)); make("lid"); g.shot("lid"); make("open"); wait(1); g.shot("cold"); wait(3); g.shot("green"); make("go"); g.shot("go"); peek("going",{PLATE,V2(215,118)});
		make("sauce"); g.shot("sauce"); peek("line",{STANDS[0]-V2(0,24),V2(128,80),V2(128,112)}); make("lettuce"); g.shot("lettuce"); peek("pouring",{bin(0),C},0,1.3f); make("cheese"); peek("cheese",{bin(1),C},0,1);
		make("chicken"); g.shot("chicken"); peek("chicken_held",{bin(2),V2(150,90)}); make("fold"); peek("fold_start",{V2(128,160),V2(128,146)}); half("fold",V2(128,160),V2(128,132));
		make("side"); peek("side_start",{V2(90,118),V2(102,118)}); half("side",V2(90,118),V2(120,118)); half("tuck",V2(140,118),V2(120,118));
		make("roll"); g.shot("roll"); way({V2(118,118),V2(165,118)},false,0.5f); g.shot("rolling"); g.move_pointer(px(V2(204,118))); wait(0.2f); g.release(px(V2(204,118))); wait(0.15f); g.shot("rolled");
		make("paper"); peek("paper_start",{V2(84,118),V2(98,118)}); half("paper",V2(84,118),V2(118,118)); way({V2(84,118),V2(140,118)}); wait(0.15f); g.shot("paper_under");
		make("sticker"); g.shot("sticker"); tap_(STAMPS[0]); wait(0.15f); g.shot("sticking"); make("carry"); g.shot("carry"); peek("carrying",{C,V2(170,118)}); make("serve"); g.shot("counter"); make(); wait(1.6f); g.shot("thanks");
		std::vector<Piece> two={{"chipotle","grilled"},{"honey","crispy"}}; g.go("wraps"); g.age=1; n=2; orders[2]=two; phase="ask"; time=1; g.shot("ask2");
		start_at(two,"lid",2); g.shot("lid2"); make("open"); wait(5.6f); g.shot("late"); make("go"); g.shot("go2"); start_at(two,"cheese",2); g.shot("cheese2"); pour(1,10); g.shot("chicken2"); make("side"); g.shot("side2"); make("carry"); g.shot("carry2");
		way({C,V2(248,118)}); wait(0.4f); g.shot("next"); make("roll"); g.shot("roll2"); make("serve"); g.shot("serve2"); make(); wait(1.8f); g.shot("thanks2");
		start_at({{"pepper","grilled"}},"open"); tap_(PLATE); g.shot("too_cold"); wait(6.2f); g.shot("dried"); make("sauce"); tap_(STANDS[0]-V2(0,20)); g.shot("wrong_sauce"); tap_(bin(3)); g.shot("wrong_turn");
		make("lettuce"); pour(0,27); pour(1,19); g.shot("heaped"); make("fold"); way({V2(128,160),V2(128,110)}); g.shot("too_full"); tap_(C); wait(6); g.shot("less"); for(int i=0;i<6;i++) if(over()>=0) tap_(C);
		g.shot("fits"); make("roll"); way({V2(118,118),V2(204,118)}); g.shot("too_fast"); make("sticker"); tap_(STAMPS[0]); g.shot("wrong_sticker"); make(); wait(0.3f); g.shot("meh");
		start_at({{"ranch","grilled"}},"sauce"); g.shot("ranch"); start_at({{"pepper","grilled"}},"chicken"); g.shot("pepper"); start_at({{"honey","grilled"}},"chicken"); g.shot("honey");
		for(auto&t:TELL){ g.message(t[1]); g.render(); } for(auto t:OOPS){ g.message(t); g.render(); } g.message(TALK); g.render(); for(auto t:ASKS){ g.message(t); g.render(); } g.ttl=0; // every remark, only measured
	}
#endif
};
}
Activity*make_wraps(){ return new Wraps; }
