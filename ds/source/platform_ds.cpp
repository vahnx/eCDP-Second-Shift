// The Nintendo DS side: screens, touch, sound, files.
#ifndef PC
#include <nds.h>
#include <fat.h>
#include <filesystem.h>
#include <cstdlib>
#include "eng.h"
void again(); void mix_seed(u32_ v);
static u16_ top_[256*192] ALIGN(32); u16_*screen_top=top_,*screen_low; static bool card=false,files=false; static volatile u32 ticks=0; static int back_=0,bg;
static int voice[9]={-1,-1,-1,-1,-1,-1,-1,-1,-1};
bool load_file(const char*p,std::vector<u8_>&o){ char q[80]; snprintf(q,80,"nitro:/%s",p); FILE*f=fopen(q,"rb"); if(!f) return false; fseek(f,0,SEEK_END); long n=ftell(f); rewind(f); o.resize(n); bool ok=(long)fread(o.data(),1,n,f)==n; fclose(f); return ok; }
void*load_block(const char*p,u32_&n){ char q[80]; snprintf(q,80,"nitro:/%s",p); FILE*f=fopen(q,"rb"); if(!f) return nullptr; setvbuf(f,nullptr,_IONBF,0); fseek(f,0,SEEK_END); n=ftell(f); rewind(f); void*b=malloc(n); if(b&&fread(b,1,n,f)!=n){ free(b); b=nullptr; } fclose(f); return b; }
void platform_stop(int id){ int&v=voice[id<0?8:id]; if(v>=0) soundKill(v); v=-1; }
void platform_sound(int id,const u8_*d,u32_ n,int rate,int vol,bool loop){ platform_stop(id); DC_FlushRange(d,n); int ch=id<0?15:id; voice[id<0?8:id]=soundPlaySampleChannel(ch,d,SoundFormat_ADPCM,loop?n-4:n,rate,vol,64,loop,loop?1:0); }
static const char*SAVE="fat:/eCDP-Second-Shift-DS.sav";
void platform_save(const Str&s){ if(!card) return; FILE*f=fopen(SAVE,"wb"); if(f){ fwrite(s.data(),1,s.size(),f); fclose(f); } }
Str platform_load(){ Str s; if(!card) return s; FILE*f=fopen(SAVE,"rb"); if(!f) return s; char b[2048]; size_t n=fread(b,1,sizeof b,f); fclose(f); s.assign(b,n); return s; }
#ifdef AUTOTEST
#include <malloc.h>
#include <unistd.h>
static std::vector<Str> said; static int pictures=0; static u32 most=0,slowest=0,sum=0; extern "C" char*fake_heap_end;
void platform_text(const char*s){ if(said.size()<8) said.push_back(s); }
static void use(){ u32 m=mallinfo().uordblks; if(m>most) most=m; }
void platform_shot(const char*){ use(); u32 a=ticks; for(int i=0;i<6;i++) g.render(); u32 d=ticks-a; sum+=d; if(d>slowest) slowest=d; pictures++; }
// Touch a place at start: x / 18 is the activity, the upper half draws every step, the lower half runs the tests.
static void autotest(){
	consoleDemoInit(); printf("ready\n"); touchPosition t; do{ swiWaitForVBlank(); scanKeys(); }while(!(keysHeld()&KEY_TOUCH)); touchRead(&t); size_t n=t.px/18; bool tests=t.py>96; if(n>=LIST.size()) n=0; g.testing=true; g.go(LIST[n].id); printf("%s %s\n",LIST[n].id,tests?"test":"shots");
	if(tests) g.act->test(); else g.act->shots(); use(); printf("DONE problems %d\npictures %d, 6 took %d mean, %d most (1/60 s)\nmemory used at most %d KB\nheap %d KB of %d\n",g.problems,pictures,(int)(pictures?sum/pictures:0),(int)slowest,(int)(most/1024),(int)(mallinfo().arena/1024),(int)((getHeapLimit()-getHeapStart())/1024)); for(auto&s:said) printf("%s\n",s.c_str()); while(1) swiWaitForVBlank();
}
#else
void platform_text(const char*s){ (void)s; } void platform_shot(const char*){}
#endif
static void tick(){ ticks=ticks+1; }
int main(){
	defaultExceptionHandler(); powerOn(POWER_ALL_2D); lcdMainOnBottom(); soundEnable();
	card=fatInitDefault(); if(card&&isDSiMode()&&access("fat:/",F_OK)) SAVE="sd:/eCDP-Second-Shift-DS.sav"; files=nitroFSInit(nullptr);
	if(!files){ consoleDemoInit(); printf("\n\n The game's files were not found.\n\n Start the .nds from a menu that\n supports NitroFS (TWiLight Menu++\n or nds-bootstrap).\n"); while(1) swiWaitForVBlank(); }
	videoSetMode(MODE_5_2D); vramSetBankA(VRAM_A_MAIN_BG_0x06000000); vramSetBankB(VRAM_B_MAIN_BG_0x06020000); videoSetModeSub(MODE_5_2D); vramSetBankC(VRAM_C_SUB_BG_0x06200000);
	bg=bgInit(3,BgType_Bmp16,BgSize_B16_256x256,0,0); int sub=bgInitSub(3,BgType_Bmp16,BgSize_B16_256x256,0,0); u16*subp=bgGetGfxPtr(sub); dmaFillHalfWords(0x8000,(void*)0x06000000,0x40000); dmaFillHalfWords(0x8000,subp,0x18000);
	irqSet(IRQ_VBLANK,tick); irqEnable(IRQ_VBLANK); g.init(); 
#ifdef AUTOTEST
	screen_low=(u16*)0x06020000; autotest();
#endif
	u32 last=ticks; touchPosition t={}; bool down=false;
	while(1){
		scanKeys(); u32 k=keysDown(),h=keysHeld(); if(h&KEY_TOUCH){ touchPosition q; touchRead(&q); if(q.px||q.py){ t=q; V2 p(t.px*2,t.py*2+384); if(!down){ down=true; mix_seed(ticks); g.press(p); } else g.move_pointer(p); } } else if(down){ down=false; g.release(V2(t.px*2,t.py*2+384)); }
		if(k&KEY_RIGHT) g.key_right(); if(k&KEY_LEFT) g.key_left(); if(k&KEY_B) g.back();
		u32 now=ticks; float dt=(now-last)/60.0f; last=now; if(dt>0.1f) dt=0.1f; g._process(dt);
		back_^=1; screen_low=(u16*)(0x06000000+back_*0x20000); g.render();
		swiWaitForVBlank(); bgSetMapBase(bg,back_*8); if(g.top_changed){ g.top_changed=false; DC_FlushRange(top_,sizeof top_); dmaCopyWords(3,top_,subp,256*192*2); }
	}
}
#endif
