// Which activities there are. Each lives in its own file, source/NAME.cpp, with NAME(...) as the last line's maker:
//   Activity*make_pizza(){ return new Pizza; }
#include "eng.h"
#define ALL X(flurry) X(shaker) X(pizza) X(mcrib) X(hotcakes) X(happy) X(rush) X(nuggets) X(drinks) X(donuts) X(wraps) X(pies)
#define X(n) Activity*make_##n() __attribute__((weak));
ALL
#undef X
const std::vector<Named> LIST={{"flurry","McFlurry"},{"shaker","Shaker Fries"},{"pizza","Personal Pizza"},{"mcrib","McRib"},{"hotcakes","Hotcakes"},{"happy","Happy Meal"},{"rush","Drive-Thru Rush"},{"nuggets","Chicken McNuggets"},{"drinks","Drinks & Coffee"},{"donuts","Li'L Donuts"},{"wraps","Snack Wraps"},{"pies","Apple Pies"},{"pickup","Pickup"}};
struct Missing : Activity { void draw()override{ g.draw_rect(R2(0,0,512,768),Color("152743")); Fit f; f.lines={"Not here yet"}; f.size=24; g.write(f,0,560,512,'c',g.pixel,WHITE); } };
Activity*make_activity(const Str&s){
#define X(n) if(s==#n&&make_##n) return make_##n();
	ALL
#undef X
	return new Missing;
}
