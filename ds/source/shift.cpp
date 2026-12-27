#include "shift.h"
void Shift::start(){ g.points=100; phase="card"; page=0; n=0; busy=0; slide=0; held=false; done=nullptr; deal(); prepare(); }
void Shift::to(const char*next,const char*station,int side){
	step=next; time=0; quiet=0; helped=false; charged.clear(); held=false;
	if(*station&&scene!=station){ from_scene=scene; scene=station; way=side; slide=SLIDE; }
}
void Shift::good(){ g.bell(noises::OK); }
void Shift::slip(int cost,const Str&words){
	g.bell(3); g.message(words); quiet=0;
	if(!lesson()&&!in(words,charged)){ charged.push_back(words); clean=false; g.fault(cost); }
}
void Shift::animate(float s,std::function<void()> then){ busy=s; done=then; held=false; }
void Shift::serve(){ good(); phase="thanks"; time=0; held=false; }
void Shift::advance(){
	if(phase=="card"){ if(page<(int)cards().size()-1) page++; else phase="ask"; time=0; }
	else if(phase=="ask"){ phase="work"; clean=true; g.ttl=0; begin(); }
	else if(phase=="thanks"){ if(n==ORDERS-1){ g.go("finish"); return; } n++; phase="ask"; time=0; scene=""; }
}
void Shift::right_key(){ if(phase.is({"ask","thanks"})&&time>0.4f) advance(); }
void Shift::process(float dt){
	clock+=dt; time+=dt; if(slide>0) slide=maxf(0,slide-dt);
	if((phase=="ask"&&time>5)||(phase=="thanks"&&time>2.6f)){ advance(); return; }
	if(phase!="work") return;
	if(busy>0){ busy-=dt; if(busy<=0){ busy=0; auto f=done; done=nullptr; quiet=0; if(f) f(); } return; }
	quiet=working(dt)?0:quiet+dt;
	if(quiet>g.HINT_AFTER&&!helped){ helped=true; if(!lesson()){ clean=false; g.fault(HELP); } }
}
void Shift::press(V2 p){
	pos=ds(p); old=pos;
	if(g.age<0.2f||(p.x<85&&g.on_back(p.y))) return;
	if(phase=="card") card_press(p);
	else if(phase.is({"ask","thanks"})){ if(time>0.4f){ g.bell(1); advance(); } }
	else if(busy<=0&&slide<=0) touch(pos);
}
void Shift::card_press(V2 p){ if(time>0.25f&&R2(384,626,80,80).has_point(p)){ g.bell(1); advance(); } }
void Shift::move(V2 p){
	old=pos; pos=ds(p);
	if(phase!="work"||busy>0||slide>0||!held) return;
	V2 a=old,b=pos; int parts=maxi(1,(int)(a.distance_to(b)/6));
	for(int i=0;i<parts;i++){ old=a.lerp(b,i/(float)parts); pos=a.lerp(b,(i+1.0f)/parts); drag(); if(!held) break; }
	old=b; pos=b;
}
void Shift::release(V2 p){ if(phase=="work"&&busy<=0&&held){ move(p); if(held){ held=false; let_go(); } } held=false; }
bool Shift::take(V2 at,float w,float h,float feet){
	if(fabsf(pos.x-at.x)>w/2||pos.y>at.y+feet||pos.y<at.y-h){ quiet+=1; return false; }
	held=true; grip=at-pos; item=at; return true;
}
void Shift::pic(const char*name,float x,float y,Color tint,float scale){ Tex*t=g.picture(name); g.draw_texture_rect(t,R2(x*2,384+y*2,t->ow*scale,t->oh*scale),tint); }
void Shift::say(const Str&s,R2 b,int size,Color c,int rows,char align,Font*f){
	if(s.empty()) return; if(!f) f=g.pixel; Str one=s; for(auto&ch:one) if(ch=='\n') ch=' ';
	const Fit&k=g.fit(one,b.size.x,rows,b.size.y/rows,size,12,f);
	g.write(k,b.position.x,b.position.y+b.size.y/2-((int)k.lines.size()-1)*k.gap/2+k.size*0.36f,b.size.x,align,f,c);
}
void Shift::trainer(const Str&words,const Str&header){
	g.draw_texture_rect_region(plain("k_card0"),R2(0,0,512,384),R2(0,0,512,384)); g.draw_rect(R2(284,97,222,186),Color("fbfbfb"));
	say(words,R2(16,30,240,68),22,BLACK,3); say(header,R2(290,38,212,54),26,PINK,1,'c',round_font());
}
void Shift::bar(const Str&s){ say(s,R2(16,320,480,38),23,Color("ff92fb")); }
void Shift::draw(){ if(phase=="card") draw_card(); else if(phase.is({"ask","thanks"})) draw_talk(); else draw_work(); }
void Shift::draw_card(){
	g.draw_texture(plain("k_card0"),V2()); g.draw_rect(R2(284,97,222,186),Color("fbfbfb"));
	say("The first order is a lesson.\nMistakes are free!",R2(16,30,240,68),22,BLACK,3); say(title(),R2(290,38,212,54),26,PINK,1,'c',round_font());
	icon(V2(347,142)); say("Tap the check box to proceed.",R2(16,320,480,38),23,Color("ffa4cb")); say("Back",R2(11,733,56,26),20,Color("717171"));
	say(cards()[page][0],R2(166,474,280,42),24,BLACK,1,'l'); draw_page(); if(time>3) g.pulse(V2(423,667));
}
void Shift::draw_page(){ for(int i=0;i<3;i++) say(cards()[page][i+1],R2(170,522+40*i,i<2?276:216,36),22,BLACK,1,'l'); }
void Shift::draw_talk(){
	bool man=n%2==1; g.draw_texture(g.picture("v_talk"),V2()); if(man) g.put("man");
	g.shaded("You",154,12,88); g.shaded("Customer",154,410,98); bool mine=phase=="thanks"&&time<1; g.put(mine?"left":"right");
	say(phase=="ask"?ask():mine?"Here you are. Enjoy!":clean?"Thank you! That looks great.":"Thanks... close enough.",R2(mine?22:190,26,304,72),22,BLACK,2);
	bar(order_name()); g.draw_texture(g.picture(man?"v_counter_b":"v_counter_a"),V2(0,384));
	if(phase=="thanks") carried(TRAY-V2(0,6*smoothstep(1.2f,1.8f,time)));
}
void Shift::draw_work(){
	if(slide>0){ float x=256*(slide/SLIDE)*way; room(from_scene,x-256*way); room(scene,x); g.draw_set_transform(V2(roundf(x)*2,0)); props(x); g.draw_set_transform(); }
	else { room(scene,0); props(0); }
	g.draw_set_transform(); bool show=lesson()||quiet>g.HINT_AFTER;
	trainer(g.ttl>0?g.note:show?help():ask(),order_name()); ticket(); Str s=status(); if(!s.empty()) bar(s);
	V2 at; if(show&&busy<=0&&slide<=0&&!held&&goal(at)) g.pulse((at*2+V2(0,384)).clamp(V2(30,414),V2(482,738)));
}
void Shift::room(const char*station,float x){
	if(!*station) return;
	if(!strcmp(station,"counter")) g.draw_texture(g.picture(n%2==1?"v_counter_b":"v_counter_a"),V2(roundf(x)*2,384)); else ground(station,roundf(x));
}
void Shift::way_(const std::vector<V2>&p,bool lift){
	g.press(px(p[0])); for(size_t i=1;i<p.size();i++) for(int k=0;k<5;k++) g.move_pointer(px(p[i-1].lerp(p[i],(k+1)/5.0f)));
	if(lift) g.release(px(p.back()));
}
