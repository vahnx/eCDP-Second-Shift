// Drawing in software, text, and the flow between the screens. See include/eng.h.
#include "eng.h"
#include <cstdarg>
#include <cstdlib>
#ifdef PC
#define FAST
#else
#include <nds/ndstypes.h>
#define FAST ITCM_CODE ARM_CODE __attribute__((optimize("O3")))
#endif
Game g;
static u32_ seed=2463534242u; u32_ randi(){ seed^=seed<<13; seed^=seed>>17; seed^=seed<<5; return seed; }
void mix_seed(u32_ v){ seed^=v*2654435761u; if(!seed) seed=1; }
Str f_(const char*fmt,...){ char b[256]; va_list a; va_start(a,fmt); vsnprintf(b,sizeof b,fmt,a); va_end(a); return b; }

// The two screens are one picture of 256 x 384. It is drawn in two passes: the lower half always, the upper half only when
// something in it has changed, which the lower pass finds out by adding up everything that reaches into it (hash).
static u16_*out; static int clip0,clip1; static u32_ hash; static bool counting;
static bool turned=false; static V2 T0; static float Ta=1,Tb=0,Tc=0,Td=1; // x' = Ta x + Tc y + T0.x ; y' = Tb x + Td y + T0.y
static V2 tr(V2 p){ return turned?V2(p.x*Ta+p.y*Tc+T0.x,p.x*Tb+p.y*Td+T0.y):V2(p.x+T0.x,p.y+T0.y); }
static inline void add(u32_ v){ hash=(hash^v)*16777619u; hash^=hash>>15; }
static void addf(float v){ u32_ u; memcpy(&u,&v,4); add(u); }
static void addc(Color c){ add(c.r|c.g<<8|c.b<<16|(u32_)c.a<<24); }
void Game::draw_set_transform(V2 at,float turn,V2 s){ T0=at; turned=turn!=0||s.x!=1||s.y!=1; float c=turn?cosf(turn):1,k=turn?sinf(turn):0; Ta=c*s.x; Tb=k*s.x; Tc=-k*s.y; Td=c*s.y; }
static inline int half(float v){ return (int)floorf(v*0.5f+0.5f); }

static inline u16_ blend(u16_ a,u16_ b,int k){ // b over a, k: 0 to 32
	u32_ A=(a|(u32_)a<<16)&0x03e07c1f,B=(b|(u32_)b<<16)&0x03e07c1f; A=(A+(((B-A)*k)>>5))&0x03e07c1f; return A|A>>16|0x8000;
}
FAST static void row_fill(u16_*d,int n,u16_ c){ while(n--) *d++=c; }
FAST static void row_blend(u16_*d,int n,u16_ c,int k){ while(n--){ *d=blend(*d,c,k); d++; } }
typedef u32_ __attribute__((may_alias)) two; // two pixels in one write
FAST static void row_copy(u16_*d,const u8_*s,int n,const u16_*pal){
	if(((uintptr_t)d&2)&&n){ *d++=pal[*s++]; n--; } two*w=(two*)d; for(;n>=8;n-=8,s+=8,w+=4){ w[0]=pal[s[0]]|(u32_)pal[s[1]]<<16; w[1]=pal[s[2]]|(u32_)pal[s[3]]<<16; w[2]=pal[s[4]]|(u32_)pal[s[5]]<<16; w[3]=pal[s[6]]|(u32_)pal[s[7]]<<16; }
	d=(u16_*)w; while(n-->0) *d++=pal[*s++]; }
FAST static void row_keyed(u16_*d,const u8_*s,int n,const u16_*pal){
	if(((uintptr_t)d&2)&&n){ if(*s) *d=pal[*s]; d++; s++; n--; }
	for(;n>=2;n-=2,s+=2,d+=2){ int a=s[0],b=s[1]; if(a&&b) *(two*)d=pal[a]|(u32_)pal[b]<<16; else if(a) d[0]=pal[a]; else if(b) d[1]=pal[b]; } if(n>0&&*s) *d=pal[*s]; }
FAST static void row_soft(u16_*d,const u8_*s,int n,const u16_*pal,const u8_*al){ while(n--){ int i=*s++; if(i){ int k=al[i]; *d=k>=32?pal[i]:blend(*d,pal[i],k); } d++; } }
FAST static void row_direct(u16_*d,const u16_*s,int n){ while(n--){ if(*s) *d=*s; s++; d++; } }
struct Walk { int u,v,du,dv; };
FAST static void row_walk(u16_*d,int n,Walk w,const Tex*t,const u16_*pal,const u8_*al,int u0,int v0,int u1,int v1,int all){
	const u8_*px=t->px; const u16_*di=t->direct; int W=t->w;
	for(;n--;d++,w.u+=w.du,w.v+=w.dv){
		int x=w.u>>16,y=w.v>>16; if(x<u0||y<v0||x>=u1||y>=v1) continue;
		u16_ c; int k=all; if(di){ c=di[y*W+x]; if(!c) continue; } else { int i=px[y*W+x]; if(!i) continue; c=pal[i]; if(al) k=al[i]*all>>5; }
		*d=k>=32?c:blend(*d,c,k);
	}
}
static u16_ tint16(u16_ p,Color c){ int r=(p&31)*c.r/255,gr=((p>>5)&31)*c.g/255,b=((p>>10)&31)*c.b/255; return r|gr<<5|b<<10|0x8000; }

static void blit(const Tex*t,R2 r,R2 from,Color tint){ // r in PC places, from in PC pixels of the picture
	if(!t||tint.a<4) return;
	V2 a=tr(r.position),b=tr(V2(r.end().x,r.position.y)),c=tr(V2(r.position.x,r.end().y)),d=b+c-a;
	float ty=minf(minf(a.y,b.y),minf(c.y,d.y)),by=maxf(maxf(a.y,b.y),maxf(c.y,d.y));
	if(counting&&ty<383){ add((u32_)(uintptr_t)t); add(t->version); addf(a.x);addf(a.y);addf(d.x);addf(d.y);addf(b.x);addf(from.position.x);addf(from.position.y);addf(from.size.x);addc(tint); }
	if(by<=clip0*2||ty>=clip1*2) return;
	static u16_ tp[256]; const u16_*pal=t->pal; bool plain=tint.r==255&&tint.g==255&&tint.b==255; 
	if(!plain&&pal){ for(int i=1;i<256;i++) tp[i]=tint16(pal[i],tint); pal=tp; }
	int all=(tint.a*32+127)/255; float kx=t->w/(float)t->ow,ky=t->h/(float)t->oh;
	int u0=maxi(0,(int)floorf(from.position.x*kx+.5f)),v0=maxi(0,(int)floorf(from.position.y*ky+.5f)),u1=mini(t->w,(int)floorf(from.end().x*kx+.5f)),v1=mini(t->h,(int)floorf(from.end().y*ky+.5f));
	if(u1<=u0||v1<=v0) return;
	bool same=!turned&&fabsf(r.size.x-from.size.x)<1.01f&&fabsf(r.size.y-from.size.y)<1.01f;
	if(same&&all>=32&&(pal||plain)){
		int x=half(a.x),y=half(a.y),w=u1-u0,h=v1-v0,su=u0,sv=v0;
		if(x<0){ su-=x; w+=x; x=0; } if(x+w>256) w=256-x; if(y<clip0){ sv+=clip0-y; h-=clip0-y; y=clip0; } if(y+h>clip1) h=clip1-y;
		if(w<=0) return;
		for(int j=0;j<h;j++){ u16_*o=out+(y+j-clip0)*256+x; int s=(sv+j)*t->w+su;
			if(t->direct) row_direct(o,t->direct+s,w); else if(t->flag&1) row_soft(o,t->px+s,w,pal,t->al); else if(t->flag&2) row_keyed(o,t->px+s,w,pal); else row_copy(o,t->px+s,w,pal); }
		return;
	}
	// Any other size or angle: walk back from the screen into the picture.
	V2 ex=(b-a)*0.5f,ey=(c-a)*0.5f,o=a*0.5f; float det=ex.x*ey.y-ex.y*ey.x; if(fabsf(det)<1e-3f) return;
	float U=(u1-u0)/det,V=(v1-v0)/det; float ux=ey.y*U,uy=-ey.x*U,vx=-ex.y*V,vy=ex.x*V;
	if(!turned){ // whole pixels at the edges
		int x0=maxi(0,half(minf(a.x,b.x))),x1=mini(256,maxi(half(maxf(a.x,b.x)),half(minf(a.x,b.x))+1)); int y0=maxi(clip0,half(ty)),y1=mini(clip1,maxi(half(by),half(ty)+1));
		if(x1<=x0) return; float X0=half(minf(a.x,b.x)),X1=maxf(half(maxf(a.x,b.x)),X0+1),Y0=half(ty),Y1=maxf(half(by),Y0+1); bool fx=b.x<a.x,fy=c.y<a.y;
		float su=(u1-u0)/(X1-X0),sv=(v1-v0)/(Y1-Y0); Walk w; w.du=(int)(su*65536)*(fx?-1:1); w.dv=0;
		int ub=(int)(((x0-X0+.5f)*su)*65536); ub=fx?(u1<<16)-1-ub:(u0<<16)+ub;
		for(int y=y0;y<y1;y++){ int vb=(int)((y-Y0+.5f)*sv*65536); w.v=fy?(v1<<16)-1-vb:(v0<<16)+vb; w.u=ub;
			row_walk(out+(y-clip0)*256+x0,x1-x0,w,t,pal,t->flag&1?t->al:nullptr,u0,v0,u1,v1,all); }
	} else {
		float lx=minf(minf(a.x,b.x),minf(c.x,d.x))*.5f,rx=maxf(maxf(a.x,b.x),maxf(c.x,d.x))*.5f;
		int x0=maxi(0,(int)floorf(lx)),x1=mini(256,(int)ceilf(rx)),y0=maxi(clip0,(int)floorf(ty*.5f)),y1=mini(clip1,(int)ceilf(by*.5f)); if(x1<=x0) return;
		Walk w; w.du=(int)(ux*65536); w.dv=(int)(vx*65536);
		for(int y=y0;y<y1;y++){ float X=x0+.5f-o.x,Y=y+.5f-o.y; w.u=(int)((u0+X*ux+Y*uy)*65536); w.v=(int)((v0+X*vx+Y*vy)*65536);
			row_walk(out+(y-clip0)*256+x0,x1-x0,w,t,pal,t->flag&1?t->al:nullptr,u0,v0,u1,v1,all); }
	}
}
void Game::draw_texture(const Tex*t,V2 at,Color c){ if(t) blit(t,R2(at,t->get_size()),R2(V2(),t->get_size()),c); }
void Game::draw_texture_rect(const Tex*t,R2 r,Color c){ if(t) blit(t,r,R2(V2(),t->get_size()),c); }
void Game::draw_texture_rect_region(const Tex*t,R2 r,R2 f,Color c){ blit(t,r,f,c); }
void Image::blend(const Tex*t,int x,int y){
	for(int j=0;j<t->h;j++) for(int i=0;i<t->w;i++){ int X=x+i,Y=y+j; if(X<0||Y<0||X>=w||Y>=h) continue; u16_ c=t->at(i,j); if(!c) continue;
		int k=t->direct||!(t->flag&1)?32:t->al[t->px[j*t->w+i]]; u16_&d=direct[Y*w+X]; d=k>=32||!d?c:(::blend(d,c,k)); } version++;
}
static void span(int y,int x0,int x1,u16_ c,int k){ if(x0<0)x0=0; if(x1>256)x1=256; if(x1<=x0||y<clip0||y>=clip1) return; u16_*d=out+(y-clip0)*256+x0; if(k>=32) row_fill(d,x1-x0,c); else row_blend(d,x1-x0,c,k); }
static void poly(const V2*p,int n,Color c){ // PC places
	if(n<3||c.a<4) return; V2 q[96]; if(n>96) n=96; float t=1e9,b=-1e9;
	for(int i=0;i<n;i++){ q[i]=tr(p[i])*0.5f; t=minf(t,q[i].y); b=maxf(b,q[i].y); }
	if(counting&&t<192){ add(n); addc(c); for(int i=0;i<n;i++){ addf(q[i].x); addf(q[i].y); } }
	int k=(c.a*32+127)/255; u16_ v=c.px();
	for(int y=maxi(clip0,(int)floorf(t));y<mini(clip1,(int)ceilf(b)+1);y++){
		float x[16],Y=y+.5f; int m=0;
		for(int i=0;i<n&&m<16;i++){ V2 A=q[i],B=q[i+1<n?i+1:0]; if((A.y<=Y)!=(B.y<=Y)) x[m++]=A.x+(Y-A.y)*(B.x-A.x)/(B.y-A.y); }
		for(int i=1;i<m;i++) for(int j=i;j>0&&x[j]<x[j-1];j--) std::swap(x[j],x[j-1]);
		for(int i=0;i+1<m;i+=2) span(y,half(x[i]*2),half(x[i+1]*2),v,k);
	}
}
void Game::draw_colored_polygon(const std::vector<V2>&p,Color c){ poly(p.data(),p.size(),c); }
void Game::draw_rect(R2 r,Color c,bool filled,float w){
	if(c.a<4) return;
	if(!filled){ float h=w/2; draw_rect(R2(r.position.x-h,r.position.y-h,r.size.x+w,w),c); draw_rect(R2(r.position.x-h,r.end().y-h,r.size.x+w,w),c); draw_rect(R2(r.position.x-h,r.position.y+h,w,r.size.y-w),c); draw_rect(R2(r.end().x-h,r.position.y+h,w,r.size.y-w),c); return; }
	if(turned&&(Tb!=0||Tc!=0)){ V2 p[4]={r.position,V2(r.end().x,r.position.y),r.end(),V2(r.position.x,r.end().y)}; poly(p,4,c); return; }
	V2 a=tr(r.position),b=tr(r.end()); if(b.x<a.x)std::swap(a.x,b.x); if(b.y<a.y)std::swap(a.y,b.y); if(b.x<=a.x||b.y<=a.y) return;
	if(counting&&a.y<383){ addf(a.x);addf(a.y);addf(b.x);addf(b.y);addc(c); }
	int x0=half(a.x),x1=maxi(half(b.x),x0+1),y0=half(a.y),y1=maxi(half(b.y),y0+1),k=(c.a*32+127)/255; u16_ v=c.px();
	for(int y=maxi(y0,clip0);y<mini(y1,clip1);y++) span(y,x0,x1,v,k);
}
void Game::draw_line(V2 a,V2 b,Color c,float w){ w=maxf(w,2); V2 d=b-a; float l=d.length(); if(l<0.01f) return; V2 n=V2(-d.y,d.x)*(w/2/l);
	if(fabsf(d.x)<.5f){ draw_rect(R2(a.x-w/2,minf(a.y,b.y),w,l),c); return; } if(fabsf(d.y)<.5f){ draw_rect(R2(minf(a.x,b.x),a.y-w/2,l,w),c); return; }
	V2 p[4]={a+n,b+n,b-n,a-n}; poly(p,4,c); }
void Game::draw_polyline(const std::vector<V2>&p,Color c,float w){ for(size_t i=1;i<p.size();i++) draw_line(p[i-1],p[i],c,w); }
static void ring(V2 at,float R,float r,Color c){ // PC places
	if(turned&&(fabsf(Ta-Td)>.001f||fabsf(Tb+Tc)>.001f)){ V2 p[32]; for(int i=0;i<32;i++) p[i]=at+V2::from_angle(i*TAU/32)*R; poly(p,32,c); return; }
	float s=turned?sqrtf(Ta*Ta+Tb*Tb):1; V2 m=tr(at)*.5f; R*=.5f*s; r*=.5f*s; if(c.a<4||R<=0) return;
	if(counting&&m.y-R<192){ addf(m.x);addf(m.y);addf(R);addf(r);addc(c); }
	int k=(c.a*32+127)/255; u16_ v=c.px();
	for(int y=maxi(clip0,(int)floorf(m.y-R));y<mini(clip1,(int)ceilf(m.y+R));y++){ float d=y+.5f-m.y,o=R*R-d*d; if(o<=0) continue; o=sqrtf(o); float i=r*r-d*d;
		if(i<=0||r<=0) span(y,half((m.x-o)*2),half((m.x+o)*2),v,k); else { i=sqrtf(i); int a=half((m.x-o)*2),b=half((m.x-i)*2),e=half((m.x+i)*2),f=half((m.x+o)*2); span(y,a,maxi(b,a+1),v,k); span(y,mini(e,f-1),f,v,k); } }
}
void Game::draw_circle(V2 at,float r,Color c){ ring(at,r,0,c); }
void Game::draw_arc(V2 at,float r,float a,float b,int n,Color c,float w){ w=maxf(w,2);
	if(fabsf(b-a)>TAU-.01f&&!turned){ ring(at,r+w/2,r-w/2,c); return; }
	n=mini(n,24); V2 p=at+V2::from_angle(a)*r; for(int i=1;i<=n;i++){ V2 q=at+V2::from_angle(a+(b-a)*i/n)*r; draw_line(p,q,c,w); p=q; } }
void Game::box(float x,float y,float w,float h,Color c,float r){
	r=minf(r,minf(w,h)/2); V2 a=tr(V2(x,y)); if(counting&&a.y<383){ addf(a.x);addf(a.y);addf(w);addf(h);addf(r);addc(c); }
	if(turned){ draw_rect(R2(x,y,w,h),c); return; }
	int x0=half(a.x),x1=half(a.x+w),y0=half(a.y),y1=half(a.y+h),k=(c.a*32+127)/255; u16_ v=c.px(); float R=r/2;
	for(int y=maxi(y0,clip0);y<mini(y1,clip1);y++){ float d=0; float e=y+.5f; if(e<y0+R) d=y0+R-e; else if(e>y1-R) d=e-(y1-R); int in_=d>0?(int)(R-sqrtf(maxf(0,R*R-d*d))+.5f):0; span(y,x0+in_,x1-in_,v,k); }
}
void Game::pulse(V2 p){ float r=25+5*sinf(age*6); draw_arc(p,r,0,TAU,40,Color("e81b76"),4); for(int i=0;i<8;i++){ V2 d=V2::from_angle(i*PI_/4); draw_line(p+d*(r+5),p+d*(r+13),Color("e81b76"),4); } }
void Game::finish_word(float t){ float h=80*smoothstep(0,.35f,t); if(h>1) draw_texture_rect(picture("finish_word"),R2(130,574-h/2,300,h)); }
void Game::put(const char*n){ V2 at=!strcmp(n,"man")?V2(304,108):!strcmp(n,"left")?V2(2,0):V2(158,0); char b[16]; snprintf(b,16,"v_%s",n); draw_texture(picture(b),at); }

// --- pictures: read from the card when first used, forgotten when an activity ends or memory runs low
struct Kept { Tex t; void*block=nullptr; u32_ bytes=0,used=0; }; static std::map<Str,Kept,std::less<>> kept; static u32_ now_=0,total_=0;
#ifndef BUDGET
#define BUDGET 1400000
#endif
static void drop(u32_ limit){ while(total_>limit){ auto old=kept.end(); for(auto i=kept.begin();i!=kept.end();++i) if(i->second.block&&i->second.used+2<now_&&(old==kept.end()||i->second.used<old->second.used)) old=i; if(old==kept.end()) return; free(old->second.block); total_-=old->second.bytes; old->second.block=nullptr; } }
Tex*Game::picture(const char*name){ // the pointer stays good; the pixels are read again if they were let go
	auto i=kept.find(name); if(i==kept.end()) i=kept.emplace(name,Kept()).first; Kept&k=i->second; k.used=now_; if(k.block) return &k.t;
	char path[64]; snprintf(path,64,"t/%s",name); u32_ size=0; drop(BUDGET-60000); void*b=load_block(path,size); if(!b){ drop(total_/2); b=load_block(path,size); }
	if(!b){ if(testing){ printf("NO PICTURE %s\n",name); problems++; } static u8_ none[1]; k.t.px=none; k.t.w=k.t.h=0; k.t.ow=k.t.oh=1; return &k.t; }
	const u16_*h=(const u16_*)b; k.block=b; k.bytes=size; total_+=size; Tex&t=k.t; t.ow=h[0];t.oh=h[1];t.w=h[2];t.h=h[3];t.flag=h[4]; t.pal=h+6; t.al=(const u8_*)(h+262); t.px=t.al+256; return &t;
}
Tex*Game::plain(const char*n){ char b[48]; snprintf(b,48,"b_%s",n); return picture(b); }

// --- text
struct Glyph { u32_ at; u16_ code; int8_t l,t; u8_ w,h; u16_ adv; };
struct Size { std::vector<u8_> d; const Glyph*gl; const u8_*bits; int n,asc,desc; u8_ find[128]; };
struct Font { char id; Size*s[40]={}; Size*get(int k){ k=clampi(k,5,36); if(!s[k]){ char p[16]; snprintf(p,16,"f/%c%d",id,k); auto z=new Size; if(!load_file(p,z->d)){ printf("no font %s\n",p); abort(); } const int16_t*h=(const int16_t*)z->d.data(); z->n=h[0]; z->asc=h[2]; z->desc=h[3]; z->gl=(const Glyph*)(h+4); z->bits=(const u8_*)(z->gl+z->n); memset(z->find,0,128); for(int i=0;i<z->n;i++) if(z->gl[i].code<128) z->find[z->gl[i].code]=i; s[k]=z; } return s[k]; }
	const Glyph&glyph(Size*z,int c){ if(c<128) return z->gl[z->find[c]]; for(int i=0;i<z->n;i++) if(z->gl[i].code==c) return z->gl[i]; if(g.testing){ printf("no letter U+%04x\n",c); g.problems++; } return z->gl[0]; } };
static int next(const char*&s){ int c=(u8_)*s++; if(c<128) return c; if(c<0xe0){ c=(c&31)<<6|(*s++&63); return c; } c=(c&15)<<12|(s[0]&63)<<6|(s[1]&63); s+=2; return c; }
static int real(int size){ return (size+1)/2; }
static int wide(const char*s,int k,Font*f){ Size*z=f->get(k); int w=0; while(*s) w+=f->glyph(z,next(s)).adv; return w; } // sixteenths of a DS pixel
float Game::width(const Str&s,int size,Font*f){ return wide(s.c_str(),real(size),f)/8.0f; }
static bool wrap(const Str&s,float w,int size,Font*f,std::vector<Str>&o){
	o.clear(); size_t a=0; while(a<=s.size()){ size_t e=s.find('\n',a); if(e==Str::npos) e=s.size(); Str line=s.substr(a,e-a); a=e+1;
		if(g.width(line,size,f)<=w){ o.push_back(line); continue; } Str cur; size_t i=0;
		while(i<line.size()){ size_t j=line.find(' ',i); if(j==Str::npos) j=line.size(); Str word=line.substr(i,j-i); i=j+1; if(word.empty()) continue; if(g.width(word,size,f)>w) return false;
			Str both=cur.empty()?word:cur+" "+word; if(!cur.empty()&&g.width(both,size,f)>w){ o.push_back(cur); cur=word; } else cur=both; } o.push_back(cur); } return true;
}
static std::map<u32_,Fit> fits;
static u32_ key(const Str&s){ u32_ h=2166136261u; for(char c:s) h=(h^(u8_)c)*16777619u; return h; }
const Fit&Game::fit(const Str&s,float w,int rows,float gap,int size,int least,Font*f){
	u32_ id=key(s); id=(id^(u32_)(w*4))*16777619u; id=(id^rows)*16777619u; id=(id^(u32_)(gap*16))*16777619u; id=(id^(size*2+(f==rounded)))*16777619u; auto i=fits.find(id); if(i!=fits.end()) return i->second;
	if(fits.size()>90) fits.clear(); Fit r; bool ok=false; for(int n=size;n>7&&!ok;n--) if(wrap(s,w,n,f,r.lines)&&((int)r.lines.size()<=rows||r.lines.size()*n*1.25f<=rows*gap)){ r.size=n; r.gap=minf(gap,rows*gap/r.lines.size()); ok=true; }
	if(testing&&(!ok||r.size<least)){ printf("TEXT TOO SMALL (%d): %s\n",ok?r.size:0,s.c_str()); problems++; } if(!ok){ r.lines={s}; r.size=8; r.gap=gap; } return fits[id]=r;
}
FAST static void row_text(u16_*d,const u8_*s,int n,u16_ c,int all){ while(n--){ int k=*s++; if(k){ k=k*all>>5; *d=k>=32?c:blend(*d,c,k); } d++; } }
void Game::write(const Fit&q,float x,float y,float w,char align,Font*f,Color c){
	int k=real(q.size); Size*z=nullptr; u16_ col=c.px(); int all=(c.a*32+127)/255;
	for(size_t i=0;i<q.lines.size();i++){ const char*s=q.lines[i].c_str(); V2 at=tr(V2(x,y+i*q.gap)); int base=half(at.y);
		if(counting&&base-k<192){ add(key(q.lines[i])); addf(at.x);addf(at.y);addf(w);add(k*2+(f==rounded));addc(c); add(align); }
		if(base+k<clip0||base-k*2>clip1) continue; if(!z) z=f->get(k); float spare=wide(s,k,f)/8.0f,left=align=='c'?at.x+(w-spare)/2:align=='r'?at.x+w-spare:at.x; int X=(int)(left*8);
		while(*s){ const Glyph&G=f->glyph(z,next(s)); int px=((X+8)>>4)+G.l,py=base+G.t,x0=maxi(0,-px),x1=mini(G.w,256-px); if(x1>x0) for(int j=maxi(0,clip0-py);j<G.h&&py+j<clip1;j++) row_text(out+(py+j-clip0)*256+px+x0,z->bits+G.at+j*G.w+x0,x1-x0,col,all); X+=G.adv; } }
}
void Game::shaded(const Str&s,float y,float x,float w,int size){ while(size>12&&width(s,size,pixel)>w-10) size--; Fit q; q.lines={s}; q.size=size; q.gap=0; for(V2 d:{V2(2,2),V2(2,0),V2(0,2),V2()}) write(q,x+d.x,y+d.y,w,'c',pixel,d==V2()?WHITE:Color("a00050")); }

// --- sound: effects are read once and kept while there is room
static std::map<int,std::vector<u8_>> waves; static u32_ heard=0; static int turn_=0; static int song=-1; static std::vector<u8_> tune; struct Due{float t;int n;}; static std::vector<Due> due; 
void Game::bell(int n,int frames){ if(frames>0){ due.push_back({frames/60.0f,n}); return; } if(n<0||n>122) return;
	auto i=waves.find(n); if(i==waves.end()){ if(heard>260000){ for(int k=0;k<8;k++) platform_stop(k); waves.clear(); heard=0; } char p[16]; snprintf(p,16,"s/e%d",n); i=waves.emplace(n,std::vector<u8_>()).first; if(!load_file(p,i->second)) return; heard+=i->second.size(); }
	auto&w=i->second; if(w.size()<16) return; u32_*h=(u32_*)w.data(); turn_=(turn_+1)&7; platform_sound(turn_,w.data()+8,h[1],h[0],110,false); }
void Game::hush(){ due.clear(); for(int k=0;k<8;k++) platform_stop(k); }
void Game::music(int n){ if(n==song) return; platform_stop(-1); song=n; std::vector<u8_>().swap(tune); if(n<0) return; char p[16]; snprintf(p,16,"s/m%d",n); if(!load_file(p,tune)) return; u32_*h=(u32_*)tune.data(); platform_sound(-1,tune.data()+8,h[1],h[0],60,true); }

// --- kept records: lines of "name value"
static std::map<Str,int> records;
int Game::get_value(const char*k,int o){ auto i=records.find(k); return i==records.end()?o:i->second; }
void Game::set_value(const char*k,int v){ records[k]=v; }
void Game::save(){ if(testing) return; Str s; for(auto&r:records) s+=r.first+" "+f_("%d",r.second)+"\n"; platform_save(s); }

// --- the flow. Screens: modern (the menu), an activity, finish, done (the score), pickup.
Activity*make_menu(); Activity*make_pickup(); static Activity*menu=nullptr; static Activity*back_of=nullptr;
static int song_of(const Str&s){ if(s=="modern") return 9; if(s=="pickup") return -1; for(auto n:{"flurry","hotcakes","happy","drinks","donuts","pies"}) if(s==n) return 3; return 10; }
void Game::init(){ pixel=new Font; pixel->id='p'; rounded=new Font; rounded->id='r'; Str s=platform_load(); size_t a=0; while(a<s.size()){ size_t e=s.find('\n',a); if(e==Str::npos) e=s.size(); size_t b=s.rfind(' ',e-1); if(b!=Str::npos&&b>a) records[s.substr(a,b-a)]=atoi(s.c_str()+b+1); a=e+1; } menu=make_menu(); go("modern"); }
void Game::go(const Str&to){
	bool plays=to!="modern"&&to!="finish"&&to!="done";
	if(to=="finish") bell(12); else if(to=="done"){ Str k=activity+".best"; set_value(k.c_str(),maxi(final_score(),get_value(k.c_str(),0))); k=activity+".runs"; set_value(k.c_str(),get_value(k.c_str(),0)+1); save(); } else { hush(); if(!testing) music(song_of(to)); }
	state=to; age=0; ttl=0; held=false; quiet=0;
	if(testing&&plays&&act&&activity==to&&state!="modern"){ points=0; faults=0; state=to; act->start(); return; }
	if(plays||to=="modern"){ points=0; faults=0; Activity*old=back_of; back_of=nullptr; // the old one is deleted before the next frame, as it may be running now
		if(plays){ activity=to; act=to=="pickup"?make_pickup():make_activity(to); } else act=menu; if(old&&old!=act&&old!=menu) gone.push_back(old); back_of=act==menu?nullptr:act; act->start(); }
}
void Game::back(){ bell(3); if(state!="modern") go("modern"); }
void Game::press(V2 p){ origin=pos=p; held=true; if(act&&state!="finish"&&state!="done") act->press(p); }
void Game::move_pointer(V2 p){ pos=p; if(act&&state!="finish"&&state!="done") act->move(p); }
void Game::release(V2 p){ move_pointer(p); if(!held) return; held=false;
	if(state=="done"){ if(age>.5f&&R2(80,514,376,68).has_point(p)){ bell(1); go(activity); } else if(age>.5f&&R2(80,594,376,68).has_point(p)){ bell(1); go("modern"); } return; }
	if(state=="finish") return; if(state!="modern"&&state!="pickup"&&p.x<85&&on_back(p.y)&&on_back(origin.y)){ back(); return; } act->release(p); }
void Game::_process(float dt){ for(int i=(int)due.size()-1;i>=0;i--){ due[i].t-=dt; if(due[i].t<=0){ int n=due[i].n; due.erase(due.begin()+i); bell(n); } }
	age+=dt; if(ttl>0) ttl-=dt; if(state=="finish"){ if(age>=3) go("done"); } else if(state!="done"&&act) act->process(dt); }
static void line(const Str&s,float y,Color c,float x=60,float w=376,int size=24){ const Fit&q=g.fit(s,w,1,size,size,11,g.pixel); g.write(q,x,y,w,'c',g.pixel,c); }
static void draw_done(){ g.draw_texture(g.picture("result"),V2()); g.draw_texture(g.picture("x_floor"),V2(0,384)); if(g.age<.4f) return; int n=g.final_score(); bool good=n>=90;
	for(int i=0;i<2;i++){ g.draw_texture_rect_region(g.picture("x_sheet"),R2(88,508+80*i,368,64),R2(0,716,368,64)); line(i?"Finish":"Try Again",550+80*i,Color("626262"),96,336); }
	const char*t[2]={good?"Here we go!":"Hmmm, sorry...",good?"Let's challenge the next stage!":"Review the eCDP and try again!"}; for(int i=0;i<2;i++){ line(t[i],93+26*i,BLACK,8,480); line(t[i],91+26*i,WHITE,6,480); }
	Str d=f_("%d",n); for(size_t i=0;i<d.size();i++) g.draw_texture_rect_region(g.picture("digits"),R2(276-36*(int)(d.size()-i),172,36,72),R2(36*(d[i]-'0'),good?0:72,36,72)); g.draw_texture(g.picture(good?"pass":"fail"),V2(170,172)); }
static void draw_all(){ g.draw_set_transform(); if(g.state=="done"){ draw_done(); return; } g.act->draw(); g.draw_set_transform(); if(g.state=="finish") g.finish_word(g.age); }
static u32_ shown=0,drawn=0;
void again(){ shown=0; } // the upper screen is drawn anew next time
void Game::render(){ for(auto a:gone) delete a; gone.clear(); now_++; out=screen_low; clip0=192; clip1=384; counting=true; hash=2166136261u; draw_all(); counting=false; if(hash!=shown&&(!shown||now_-drawn>=3)){ shown=hash; drawn=now_; // at most every third time, so that something moving up there does not halve the speed
		 out=screen_top; clip0=0; clip1=192; g.draw_set_transform(); g.draw_rect(R2(0,0,512,384),Color(0.3f,0.3f,0.3f)); draw_all(); // see-through pictures show this, as on the PC
		 top_changed=true; } }
void Game::frame(float dt){ _process(dt); render(); }
void Game::shot(const char*n){ again(); render(); platform_shot(n); }
