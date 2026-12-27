// The menu (modern.gd) and Pickup (pickup.gd, with its rules from main.gd).
#include "shift.h"
static void words(const Str&s,R2 b,int size,Color c,int rows=1,char al='c',Font*f=nullptr){ // Shift::say without a shift
	if(s.empty()) return; if(!f) f=g.pixel; const Fit&k=g.fit(s,b.size.x,rows,b.size.y/rows,size,12,f);
	g.write(k,b.position.x,b.position.y+b.size.y/2-((int)k.lines.size()-1)*k.gap/2+k.size*0.36f,b.size.x,al,f,c); }
struct Menu : Activity {
	static constexpr int ROWS=4; int on=-1; static int sheet; R2 PREV=R2(196,694,72,66),NEXT=R2(420,694,72,66);
	int sheets(){return (LIST.size()+ROWS-1)/ROWS;} R2 row(int i){return R2(130,396+74*(i%ROWS),362,60);}
	int from(){return sheet*ROWS;} int upto(){return mini(LIST.size(),(sheet+1)*ROWS);}
	int at(V2 p){ for(int i=from();i<upto();i++) if(R2(20,390+74*(i%ROWS),476,72).has_point(p)) return i; return -1; }
	void turn(int d){ if(sheet+d>=0&&sheet+d<sheets()){ sheet+=d; g.bell(1); } }
	void right_key()override{turn(1);} void left_key()override{turn(-1);}
	void press(V2 p)override{on=at(p);} void move(V2 p)override{if(on!=at(p)) on=-1;}
	void release(V2 p)override{ int i=on; on=-1; if(PREV.has_point(p)) turn(-1); else if(NEXT.has_point(p)) turn(1); else if(i>=0&&i==at(p)){ g.bell(1); g.go(LIST[i].id); } }
	void draw()override{
		g.draw_texture_rect_region(g.plain("study"),R2(0,0,512,384),R2(0,0,512,384)); words("Choose what to make",R2(40,174,432,38),24,WHITE); words("Modern",R2(168,318,332,52),44,WHITE,1,'r',g.rounded);
		g.draw_texture(g.picture("x_floor"),V2(0,384));
		for(int i=from();i<upto();i++){ R2 r=row(i); g.draw_texture(g.picture(on==i?"r_row_on":"r_row"),on==i?r.position-V2(13,9):r.position); char b[32]; snprintf(b,32,"r_small_%s",LIST[i].id); g.draw_texture(g.picture(b),V2(34,r.position.y-6));
			words(LIST[i].title,R2(r.position+V2(20,8),V2(210,44)),24,INK,1,'l'); if(on==i) continue; snprintf(b,32,"%s.best",LIST[i].id); int best=g.get_value(b,-1);
			words(best<0?"New!":f_(!strcmp(LIST[i].id,"pickup")?"%d / 5":"Best  %d",best),R2(r.position+V2(236,8),V2(112,44)),20,PINK); }
		for(int d:{-1,1}) if(sheet+d>=0&&sheet+d<sheets()){ V2 c=(d<0?PREV:NEXT).get_center(); g.draw_circle(c,28,WHITE); g.draw_circle(c,25,PINK); g.draw_colored_polygon({c+V2(13*d,0),c+V2(-7*d,-13),c+V2(-7*d,13)},WHITE); }
		words(f_("%d / %d",sheet+1,sheets()),R2(280,704,128,46),24,WHITE); }
};
int Menu::sheet=0; Activity*make_menu(){return new Menu;}

struct Pickup : Activity {
	const char*items[6]={"Double Stack","Spicy Wrap","Veggie Melt","Curly Fries","Lemon Soda","Berry Shake"}; Color STEEL=Color("6188a2"),EDGE=Color("243e60"),PAPER=Color("fff7e6");
	std::vector<int> want,packed; int round_no=0,score=0; bool over=false;
	void start()override{round_no=score=0;over=false;ticket();} void ticket(){want={randi_range(0,2),randi_range(0,3),randi_range(4,5)};packed.clear();}
	void food(int i,R2 r){ float s=minf(r.size.x,r.size.y); g.draw_texture_rect_region(g.picture("r_pickup_food"),R2(r.get_center()-V2(s/2,s/2),V2(s,s)),R2(32*i,0,32,32)); }
	void panel(R2 r,Color fill,Color edge){ g.box(r.position.x,r.position.y+4,r.size.x,r.size.y,Color("182a46",.6f),8); g.box(r.position.x,r.position.y,r.size.x,r.size.y,edge,8); g.box(r.position.x+2,r.position.y+2,r.size.x-4,r.size.y-4,fill,7); }
	void head(const Str&s,R2 r,int size,Color c){words(s,r,size,c,1,'c',g.rounded);}
	void action(const char*s,R2 r,bool on=true,bool first=false){ bool a=first&&on; panel(r,a?Color("ffe3a1"):on?PAPER:Color("d0dce2"),a?PINK:EDGE); head(s,r.grow(-4),24,on?EDGE:Color("4a6075")); }
	void receipt(R2 r,const Str&s){ panel(r,PAPER,Color("9b866d")); g.draw_rect(R2(r.position+V2(3,3),V2(r.size.x-6,49)),Color("ebd5bb")); head(s,R2(r.position+V2(9,4),V2(r.size.x-18,45)),25,EDGE); }
	R2 card(int i){return R2(16+244*(i%2),390+90*(i/2),236,78);} R2 BACK=R2(18,695,136,56),CLR=R2(166,695,162,56),SERVE=R2(342,695,150,56),HOME=R2(235,695,253,56);
	void release(V2 p)override{
		if(BACK.has_point(p)){ g.back(); return; } if(over){ if(HOME.has_point(p)){ g.bell(1); g.go("modern"); } return; }
		for(int i=0;i<6;i++) if(card(i).has_point(p)&&card(i).has_point(g.origin)&&packed.size()<3){ packed.push_back(i); g.bell(1); return; }
		if(CLR.has_point(p)&&!packed.empty()){ packed.clear(); g.bell(3); }
		else if(SERVE.has_point(p)&&packed.size()==3){ auto a=want,b=packed; std::sort(a.begin(),a.end()); std::sort(b.begin(),b.end()); bool ok=a==b; score+=ok; g.bell(ok?8:3); round_no++;
			if(round_no==5){ over=true; g.set_value("pickup.best",maxi(score,g.get_value("pickup.best",0))); g.save(); } else ticket(); } }
	void draw()override{
		g.draw_texture_rect(g.picture("r_rush_front"),R2(0,54,512,330)); g.draw_texture(g.picture("x_floor"),V2(0,384)); g.draw_rect(R2(0,0,512,54),EDGE); g.draw_rect(R2(0,52,512,4),STEEL); head("Pickup",R2(72,2,368,49),32,PAPER); g.draw_texture_rect(g.picture("r_small_pickup"),R2(16,3,48,48));
		g.draw_rect(R2(0,318,512,49),Color("a0bbcc")); g.draw_rect(R2(0,318,512,5),Color("d7e9ed")); g.draw_rect(R2(0,348,512,19),STEEL); g.draw_rect(R2(0,367,512,17),EDGE);
		if(over){ receipt(R2(38,74,436,239),"Pickup complete"); head(f_("%d / 5",score),R2(52,145,408,92),66,EDGE); for(int i=0;i<5;i++){ V2 at(162+i*47,271); g.draw_circle(at,15,i<score?Color("4c8b66"):Color("ded0bd")); if(i<score) g.draw_polyline({at+V2(-7,0),at+V2(-2,5),at+V2(7,-6)},WHITE,3); else g.draw_line(at+V2(-5,0),at+V2(5,0),EDGE,2); }
			panel(R2(64,537,384,108),Color("bd4160"),Color("752839")); g.draw_rect(R2(73,546,366,90),Color("df6b80")); g.draw_rect(R2(79,552,354,78),Color("c65370")); g.draw_texture_rect(g.picture("r_bag_shut"),R2(183,398,146,247)); action("Back",BACK); action("Home",HOME,true,true); return; }
		receipt(R2(16,74,280,239),f_("Order %d   /   5",round_no+1)); for(int i=0;i<3;i++){ float y=132+i*55; food(want[i],R2(31,y+1,42,42)); words(items[want[i]],R2(84,y,194,44),23,INK,2,'l'); if(i<2) g.draw_line(V2(33,y+49),V2(280,y+49),Color("dbcbb5"),1); }
		panel(R2(312,74,184,239),Color("dce8ed"),STEEL); g.draw_texture_rect(g.picture("r_rush_bag"),R2(350,95,108,100)); head("In the bag",R2(317,200,174,38),21,EDGE); for(int i=0;i<3;i++){ R2 s(322+i*56,245,52,48); panel(s,Color("f8fbfc"),STEEL); if(i<(int)packed.size()) food(packed[i],s.grow(-4)); }
		for(int i=0;i<6;i++){ R2 c=card(i); bool on=g.held&&c.has_point(g.origin)&&c.has_point(g.pos)&&packed.size()<3; panel(c,on?Color("f5cce0"):PAPER,on?PINK:EDGE); food(i,R2(c.position+V2(8,10),V2(58,58))); words(items[i],R2(c.position+V2(70,6),V2(156,66)),23,INK,2,'l'); }
		action("Back",BACK); action("Clear",CLR,!packed.empty()); action("Serve",SERVE,packed.size()==3,true); }
	void test()override{ g.go("pickup"); for(int k=0;k<5;k++){ auto w=want; for(int i:w) g.tap(card(i).get_center()); if(k==1){ g.tap(CLR.get_center()); CHECK(packed.empty()); for(int i=0;i<3;i++) g.tap(card(5).get_center()); } CHECK(packed.size()==3); g.tap(SERVE.get_center()); } CHECK(over&&score==4); g.tap(HOME.get_center()); CHECK(g.state=="modern"); }
	void shots()override{ g.go("pickup"); g.tap(card(want[0]).get_center()); g.shot("order"); over=true; score=4; g.shot("end"); }
};
Activity*make_pickup(){return new Pickup;}
