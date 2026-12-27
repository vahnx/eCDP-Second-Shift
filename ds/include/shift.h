// A short shift: three customers, the first a free lesson. Port of outputs/source/shift.gd, with the same names.
#pragma once
#include "eng.h"
namespace noises { constexpr int OK=8,FINISH=12,DRIP=0x1b; }
constexpr Color INK=Color("282828"),PINK=Color("db2079");
struct Shift : Activity {
	static constexpr int ORDERS=3,HELP=2; static constexpr float SLIDE=0.28f; static constexpr V2 TRAY=V2(74,128);
	Step phase="card",step="",scene="",from_scene=""; // phase: card, ask, work, thanks
	int page=0,n=0,way=1; float slide=0,time=0,quiet=0; bool helped=false; std::vector<Str> charged; bool clean=true;
	float busy=0; std::function<void()> done; bool held=false; V2 pos,old,item,grip; float clock=0;
	static V2 ds(V2 p){return V2(p.x/2,(p.y-384)/2);} static V2 px(V2 p){return V2(p.x*2,p.y*2+384);}
	bool lesson(){return n==0;}
	void start()override; void to(const char*next,const char*station="",int side=1); virtual void good(); void slip(int cost,const Str&words);
	void animate(float seconds,std::function<void()> then); void serve(); void advance(); void right_key()override;
	void process(float dt)override; void press(V2 p)override; void move(V2 p)override; void release(V2 p)override; void draw()override;
	bool take(V2 at,float w,float h,float feet=0); void follow(float low=300){item=V2(pos.x+grip.x,minf(pos.y+grip.y,low));} bool out(bool right){return right?pos.x>234:pos.x<22;}
	// --- what the activities fill in
	virtual void deal()=0; // makes the three orders (keep them in your own std::vector; now() is orders[n])
	virtual void prepare(){} virtual const std::vector<std::vector<const char*>>&cards()=0; // each: heading and three lines
	virtual Str ask()=0; virtual void begin()=0; virtual void touch(V2 p)=0; virtual void drag(){} virtual void let_go(){}
	virtual bool working(float){return false;} virtual Str help(){return "";} virtual bool goal(V2&at){return false;} // false: nothing to point at
	virtual void ground(const char*station,float x){} virtual void props(float x){} virtual void ticket(){} virtual Str status(){return "";}
	virtual void carried(V2 at){} virtual Str title()=0; virtual void icon(V2 at){} virtual Str order_name(){return f_("Order %d / 3",n+1);}
	// --- drawing
	void pic(const char*name,float x,float y,Color tint=WHITE,float scale=1); // corner, in the lower screen's own pixels
	void dot(float x,float y,float w,float h,Color c){g.draw_rect(R2(roundf(x)*2,384+roundf(y)*2,w*2,h*2),c);}
	Font*round_font(){return g.rounded;} Tex*plain(const char*n){return g.plain(n);}
	void say(const Str&s,R2 box,int size=22,Color c=INK,int rows=1,char align='c',Font*f=nullptr);
	void trainer(const Str&words,const Str&header); void bar(const Str&s); virtual void draw_card(); virtual void draw_page(); virtual void draw_talk(); virtual void draw_work(); void room(const char*station,float x);
	virtual void card_press(V2 p);
	// --- for test() and shots(): fingers on the lower screen
	void way_(const std::vector<V2>&p,bool lift=true); void wait(float s){for(int i=0,k=ceilf(s*60);i<k;i++)g._process(1/60.0f);}
};
