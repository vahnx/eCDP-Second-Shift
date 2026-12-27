// Runs the game on the PC without a window: tests and pictures. pc NAME test|shots FOLDER
#ifdef PC
#include "eng.h"
#include <cstdlib>
#include <sys/stat.h>
static u16_ A[256*192],B[256*192]; u16_*screen_top=A,*screen_low=B; static Str folder="shots",prefix; static int number=0; static Str nitro="nitro/";
bool load_file(const char*p,std::vector<u8_>&o){ FILE*f=fopen((nitro+p).c_str(),"rb"); if(!f) return false; fseek(f,0,2); o.resize(ftell(f)); rewind(f); size_t n=fread(o.data(),1,o.size(),f); fclose(f); return n==o.size(); }
void*load_block(const char*p,u32_&n){ std::vector<u8_> v; if(!load_file(p,v)) return nullptr; n=v.size(); void*b=malloc(n); memcpy(b,v.data(),n); return b; }
void platform_sound(int,const u8_*,u32_,int,int,bool){} void platform_stop(int){} void platform_save(const Str&){} Str platform_load(){return "";} void platform_text(const char*s){puts(s);}
void platform_shot(const char*n){ char p[256]; snprintf(p,256,"%s/%s_%02d_%s.ppm",folder.c_str(),prefix.c_str(),number++,n); FILE*f=fopen(p,"wb"); if(!f) return; fprintf(f,"P6 256 384 255\n"); for(auto s:{A,B}) for(int i=0;i<256*192;i++){ Color c=Color::of(s[i]); fputc(c.r,f); fputc(c.g,f); fputc(c.b,f); } fclose(f); }
int main(int n,char**v){ if(n<3) return 1; prefix=v[1]; if(n>3) folder=v[3]; mkdir(folder.c_str(),0755); g.testing=true; g.init();
	if(prefix=="menu"){ for(int i=0;i<4;i++){ g.frame(1/60.0f); g.shot("menu"); g.key_right(); } g.activity="menu"; g.points=100; g.go("done"); g.age=1; g.shot("score"); return 0; }
	g.go(prefix); if(!strcmp(v[2],"test")){ g.act->test(); printf("%s: %s, %d problems\n",v[1],g.problems?"FAILED":"passed",g.problems); } else { g.act->shots(); printf("%d pictures, %d problems\n",number,g.problems); } return g.problems>0; }
#endif
