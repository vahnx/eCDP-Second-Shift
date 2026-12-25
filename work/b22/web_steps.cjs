module.exports=async({tap,snap,load,wait})=>{
 await tap(245,444);await tap(380,650);await tap(380,650);await wait(3000);await snap('1_choose');await tap(140,560);await snap('2_dialog');await tap(166,632);await wait(1300);await snap('3_count')
 await wait(4300);await snap('4_ask');await tap(256,490,150);await snap('5_sign');await wait(1700);await snap('6_next')
 for(let i=0;i<9;i++){await tap(256,490+100*(i%3),1750)}
 await wait(4500);await snap('7_result');await tap(260,580);await wait(2500);await snap('8_retry');await wait(3500);await tap(50,60);await wait(1500);await snap('9_left')}
