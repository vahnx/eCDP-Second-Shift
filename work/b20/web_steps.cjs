module.exports=async({tap,snap,drag,load,wait})=>{
 const soc=async()=>{await tap(245,444);await tap(380,480);await tap(380,480);await tap(140,520);await snap('1_tile');await tap(140,520);await snap('2_cats')}
 await soc();await tap(260,460);await snap('3_on');await tap(260,460);await snap('4_items')
 await tap(260,460);await tap(260,460);await snap('5_page');await tap(400,560);await snap('6_next');await tap(470,732);await snap('7_advice');await tap(470,732)
 await tap(30,730);await snap('8_back');await tap(30,730);await tap(30,730);await tap(30,730);await tap(130,470);await tap(130,470);await snap('9_after')
 await load();await soc()}
