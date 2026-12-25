module.exports=async({tap,snap,load,wait})=>{
 const K='0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ',key=async c=>{const i=K.indexOf(c);await tap(2*(40+i%10*20),384+2*(30+(i/10|0)*24),130)},done=()=>tap(252,700)
 const mgr=async()=>{await tap(245,444);await tap(130,640);await tap(130,640)}
 await mgr();await snap('1_menu');await tap(194,670);await tap(194,670);await snap('2_entry');await tap(256,488)
 for(const c of 'AB12C3')await key(c);await snap('3_id');await done();await tap(128,664);for(const c of 'NICK')await key(c);await snap('4_name');await done()
 await tap(166,714);await tap(200,600);await snap('5_face');await tap(390,714);for(const c of '21')await key(c);await done();for(const c of '160700')await key(c);await done();await snap('6_card')
 await tap(256,576);await tap(256,528,1600);await snap('7_two')
 await tap(30,730);await tap(192,482);await tap(192,482);await tap(306,432);await tap(306,432);await tap(296,734);await tap(198,660);await snap('8_takeoff')
 await tap(30,730);await tap(384,482);await tap(384,482);await tap(256,512);await tap(256,512);await tap(256,512);await tap(256,512);await wait(3000);await snap('9_wifi')
 await load();await tap(245,444);await tap(130,470);await tap(130,470);await snap('a_kept')}
