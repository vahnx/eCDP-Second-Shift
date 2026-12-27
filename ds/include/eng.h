// The shared base of the DS version. Names follow the Godot project (outputs/source/main.gd), so activities port line by line.
// PLACES: every g.draw_* call takes the PC game's places: 512 x 768, the lower screen begins at y 384. They are halved here.
#pragma once
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <cmath>
#include <string>
#include <string_view>
#include <vector>
#include <array>
#include <functional>
#include <algorithm>
#include <map>
#include <memory>
typedef uint8_t u8_; typedef uint16_t u16_; typedef uint32_t u32_;
typedef std::string Str;
constexpr float PI_ = 3.14159265f, TAU = 6.2831853f;

struct V2 { // Vector2
	float x=0,y=0;
	constexpr V2(){} constexpr V2(float a,float b):x(a),y(b){}
	constexpr V2 operator+(V2 o)const{return {x+o.x,y+o.y};} constexpr V2 operator-(V2 o)const{return {x-o.x,y-o.y};}
	constexpr V2 operator*(float k)const{return {x*k,y*k};} constexpr V2 operator*(V2 o)const{return {x*o.x,y*o.y};}
	constexpr V2 operator/(float k)const{return {x/k,y/k};} constexpr V2 operator-()const{return {-x,-y};}
	V2& operator+=(V2 o){x+=o.x;y+=o.y;return *this;} V2& operator-=(V2 o){x-=o.x;y-=o.y;return *this;} V2& operator*=(float k){x*=k;y*=k;return *this;}
	constexpr bool operator==(const V2&o)const{return x==o.x&&y==o.y;}
	float length()const{return sqrtf(x*x+y*y);} float distance_to(V2 o)const{return (*this-o).length();}
	float length_squared()const{return x*x+y*y;} float dot(V2 o)const{return x*o.x+y*o.y;} float angle()const{return atan2f(y,x);}
	V2 lerp(V2 o,float t)const{return {x+(o.x-x)*t,y+(o.y-y)*t};} V2 round()const{return {roundf(x),roundf(y)};} V2 floor()const{return {floorf(x),floorf(y)};}
	V2 rotated(float a)const{float s=sinf(a),c=cosf(a);return {x*c-y*s,x*s+y*c};} static V2 from_angle(float a){return {cosf(a),sinf(a)};}
	V2 normalized()const{float l=length();return l>0?*this/l:V2();}
	V2 clamp(V2 a,V2 b)const{return {std::min(std::max(x,a.x),b.x),std::min(std::max(y,a.y),b.y)};}
	V2 move_toward(V2 o,float d)const{V2 v=o-*this;float l=v.length();return l<=d||l<1e-5f?o:*this+v*(d/l);}
};
constexpr V2 operator*(float k,V2 v){return v*k;}
struct R2 { // Rect2
	V2 position,size;
	constexpr R2(){} constexpr R2(float x,float y,float w,float h):position(x,y),size(w,h){} constexpr R2(V2 p,V2 s):position(p),size(s){}
	bool has_point(V2 p)const{return p.x>=position.x&&p.y>=position.y&&p.x<position.x+size.x&&p.y<position.y+size.y;}
	constexpr V2 end()const{return position+size;} constexpr V2 get_center()const{return position+size/2;}
	constexpr R2 grow(float k)const{return {position.x-k,position.y-k,size.x+2*k,size.y+2*k};}
};
struct Color { // Color("db2079"), Color("db2079",0.5) or Color(1,1,1,0.5) with parts from 0 to 1
	u8_ r=255,g=255,b=255,a=255;
	constexpr Color(){}
	static constexpr int hx(char c){return c>='a'?c-'a'+10:c>='A'?c-'A'+10:c-'0';}
	static constexpr u8_ u(float v){return v<=0?0:v>=1?255:(u8_)(v*255+0.5f);}
	constexpr Color(const char*s,float al=1):r(hx(s[0])*16+hx(s[1])),g(hx(s[2])*16+hx(s[3])),b(hx(s[4])*16+hx(s[5])),a(s[6]?hx(s[6])*16+hx(s[7]):u(al)){}
	constexpr Color(float R,float G,float B,float A=1):r(u(R)),g(u(G)),b(u(B)),a(u(A)){}
	constexpr Color(Color c,float al):r(c.r),g(c.g),b(c.b),a(u(al)){}
	static constexpr Color raw(int R,int G,int B,int A=255){Color c;c.r=R;c.g=G;c.b=B;c.a=A;return c;}
	Color lerp(Color o,float t)const{int k=(int)(t*256);return mix(o,k);}
	Color mix(Color o,int k)const{return raw(r+((o.r-r)*k>>8),g+((o.g-g)*k>>8),b+((o.b-b)*k>>8),a+((o.a-a)*k>>8));} // k: 0 to 256, without floats
	Color lightened(float t)const{Color w;w.a=a;return lerp(w,t);} Color darkened(float t)const{return lerp(raw(0,0,0,a),t);}
	Color operator*(Color o)const{return raw(r*o.r/255,g*o.g/255,b*o.b/255,a*o.a/255);}
	constexpr bool operator==(const Color&o)const{return r==o.r&&g==o.g&&b==o.b&&a==o.a;}
	constexpr u16_ px()const{return (r>>3)|(g>>3)<<5|(b>>3)<<10|0x8000;} // as the DS keeps it
	static Color of(u16_ p){Color c;c.r=(p&31)*255/31;c.g=((p>>5)&31)*255/31;c.b=((p>>10)&31)*255/31;c.a=p&0x8000?255:0;return c;}
	static const Color WHITE,BLACK,TRANSPARENT;
};
inline constexpr Color Color::WHITE=Color(),Color::BLACK=Color::raw(0,0,0),Color::TRANSPARENT=Color::raw(0,0,0,0);
constexpr Color WHITE=Color(),BLACK=Color::raw(0,0,0),CLEAR=Color::raw(0,0,0,0);

inline float lerpf(float a,float b,float t){return a+(b-a)*t;} inline float clampf(float v,float a,float b){return v<a?a:v>b?b:v;}
inline int clampi(int v,int a,int b){return v<a?a:v>b?b:v;} inline int mini(int a,int b){return a<b?a:b;} inline int maxi(int a,int b){return a>b?a:b;}
inline float minf(float a,float b){return a<b?a:b;} inline float maxf(float a,float b){return a>b?a:b;}
inline float smoothstep(float a,float b,float x){x=clampf((x-a)/(b-a),0,1);return x*x*(3-2*x);}
inline float inverse_lerp(float a,float b,float x){return (x-a)/(b-a);} inline float remap(float v,float a,float b,float c,float d){return c+(d-c)*(v-a)/(b-a);}
inline float fposmod(float a,float b){float m=fmodf(a,b);return m<0?m+b:m;} inline int posmod(int a,int b){int m=a%b;return m<0?m+b:m;}
inline float move_toward(float a,float b,float d){return fabsf(b-a)<=d?b:a+(b>a?d:-d);} inline float snappedf(float v,float s){return floorf(v/s+0.5f)*s;}
inline float signf(float v){return v>0?1:v<0?-1:0;}
u32_ randi(); inline int randi_range(int a,int b){return a+randi()%(u32_)(b-a+1);} inline float randf(){return (randi()&0xffffff)/16777216.0f;}
inline float randf_range(float a,float b){return a+(b-a)*randf();}
template<class T> void shuffle(std::vector<T>&v){for(int i=(int)v.size()-1;i>0;i--)std::swap(v[i],v[randi_range(0,i)]);}
template<class C,class T> bool in(const T&x,const C&list){for(auto&e:list)if(e==x)return true;return false;}
template<class T> bool in(const T&x,std::initializer_list<T> list){for(auto&e:list)if(e==x)return true;return false;}
struct Step { // a short word that is compared with ==. Give it string literals only.
	const char*s=""; constexpr Step(){} constexpr Step(const char*p):s(p){}
	bool operator==(const char*o)const{return s==o||!strcmp(s,o);} bool operator!=(const char*o)const{return !(*this==o);}
	bool operator==(const Step&o)const{return *this==o.s;} bool operator!=(const Step&o)const{return !(*this==o.s);}
	bool operator<(const Step&o)const{return strcmp(s,o.s)<0;} bool is(std::initializer_list<const char*> l)const{for(auto e:l)if(*this==e)return true;return false;}
	operator const char*()const{return s;}
};
Str f_(const char*fmt,...) __attribute__((format(printf,1,2))); // "Order %d / 3" % [n]

struct Tex { // a picture. ow, oh: its size in the PC game (get_size); w, h: on the DS
	int ow=0,oh=0,w=0,h=0; int flag=0; // 1: some pixels are see-through in part, 2: some are empty
	const u16_*pal=nullptr; const u8_*al=nullptr; const u8_*px=nullptr; u16_*direct=nullptr; u32_ version=0;
	V2 get_size()const{return V2(ow,oh);} int get_width()const{return ow;} int get_height()const{return oh;}
	u16_ at(int x,int y)const{ if(x<0||y<0||x>=w||y>=h)return 0; if(direct)return direct[y*w+x]; int i=px[y*w+x]; return i?pal[i]:0; } // 0 where empty
};
struct Image : Tex { // a picture painted by the game, in DS pixels. Works as a texture right away; no ImageTexture needed.
	std::vector<u16_> data;
	Image(){} Image(int W,int H){create(W,H);} Image(const Image&)=delete; Image&operator=(const Image&)=delete;
	void create(int W,int H){w=W;h=H;ow=W*2;oh=H*2;flag=2;data.assign(W*H,0);direct=data.data();version++;}
	void set_pixel(int x,int y,Color c){if(x>=0&&y>=0&&x<w&&y<h){direct[y*w+x]=c.a<128?0:c.px();version++;}}
	void put(int x,int y,u16_ p){direct[y*w+x]=p;} // fast: no check; call touch() when done
	void touch(){version++;} void fill(Color c){std::fill(data.begin(),data.end(),c.a<128?0:c.px());version++;}
	void blend(const Tex*t,int x,int y); // blend_rect: puts t over this with its corner at x, y
	void copy(const Tex*t){create(t->w,t->h);for(int y=0;y<h;y++)for(int x=0;x<w;x++)direct[y*w+x]=t->at(x,y);}
};
struct Font; // two letterings: g.pixel for text, round_font() for headings
struct Fit { std::vector<Str> lines; int size=0; float gap=0; };

struct Activity { virtual ~Activity(){} virtual void start(){} virtual void press(V2){} virtual void move(V2){} virtual void release(V2){}
	virtual void process(float){} virtual void draw(){} virtual void right_key(){} virtual void left_key(){}
	virtual void test(){} virtual void shots(){} }; // test and shots only run on the PC (see README)

struct Game {
	// --- state
	Str state="modern",activity=""; int points=0,faults=0; float age=0,ttl=0; Str note; bool held=false; V2 pos,origin; float quiet=0;
	static constexpr float HINT_AFTER=5; bool testing=false; Activity*act=nullptr;
	void go(const Str&next); void back(); void fault(int n){faults+=n;} int final_score(){return clampi(points-faults,40,100);}
	void message(const Str&s){note=s;ttl=1.8f;}
	bool on_back(float y){return y>140&&y<246;} // the Back sign of an activity
	int get_value(const char*key,int otherwise); void set_value(const char*key,int v); void save(); // kept records and settings
	// --- sound: numbers as in the PC game (noises.gd)
	void bell(int n,int frames=0); void hush(); void music(int n);
	// --- drawing (places of the PC game, 512 x 768)
	Tex*picture(const char*name); Tex*plain(const char*name); // plain: the version without words
	void draw_texture(const Tex*t,V2 at,Color tint=WHITE); void draw_texture_rect(const Tex*t,R2 r,Color tint=WHITE);
	void draw_texture_rect_region(const Tex*t,R2 r,R2 from,Color tint=WHITE);
	void draw_set_transform(V2 at=V2(),float turn=0,V2 scale=V2(1,1));
	void draw_rect(R2 r,Color c,bool filled=true,float width=2); void draw_line(V2 a,V2 b,Color c,float width=2);
	void draw_circle(V2 at,float r,Color c); void draw_arc(V2 at,float r,float from,float to,int parts,Color c,float width=2);
	void draw_polyline(const std::vector<V2>&p,Color c,float width=2); void draw_colored_polygon(const std::vector<V2>&p,Color c);
	void box(float x,float y,float w,float h,Color c,float corner=14); // rounded
	void pulse(V2 p); void finish_word(float time);
	void put(const char*name); void shaded(const Str&s,float y,float x,float w,int size=22); // people and names at the counter (service.gd)
	// --- text
	Font*pixel=nullptr,*rounded=nullptr; float width(const Str&s,int size,Font*f);
	const Fit&fit(const Str&s,float w,int rows,float gap,int size,int least,Font*f);
	void write(const Fit&found,float x,float y,float w,char align,Font*f,Color c);
	// --- run by the platform
	void init(); void frame(float dt); void render(); void press(V2 p); void move_pointer(V2 p); void release(V2 p); void _process(float dt);
	void tap(float x,float y){press(V2(x,y));release(V2(x,y));} void tap(V2 p){tap(p.x,p.y);}
	void key_right(){if(act)act->right_key();} void key_left(){if(act)act->left_key();}
	void shot(const char*name); // PC only: saves both screens as a picture
	int problems=0; std::vector<Activity*> gone; bool top_changed=false;
};
extern Game g;
Activity*make_activity(const Str&name); // activities.cpp
struct Named { const char*id,*title; }; extern const std::vector<Named> LIST;

// --- what platform_ds.cpp and platform_pc.cpp provide
extern u16_*screen_top,*screen_low; // 256 x 192 each, to draw into
bool load_file(const char*path,std::vector<u8_>&out); void*load_block(const char*path,u32_&size); // malloc'd, or nullptr
void platform_sound(int id,const u8_*adpcm,u32_ bytes,int rate,int volume,bool loop); void platform_stop(int id); // id -1: music, 0 to 7: effects
void platform_save(const Str&text); Str platform_load(); void platform_shot(const char*name); void platform_text(const char*s);
#if defined(PC)||defined(AUTOTEST)
#define CHECK(c) do{ if(!(c)){ platform_text(f_("CHECK FAILED %s:%d  %s",__FILE__,__LINE__,#c).c_str()); g.problems++; } }while(0)
#else
#define CHECK(c) do{}while(0)
#endif
