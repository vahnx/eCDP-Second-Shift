await load('fries_salt')
await path([[414,726],[48,679],[83,636],[100,617],[111,621],[102,670],[122,633],[136,617],[153,626],[160,673],[162,627],[178,618],[222,680]],1700,{gap:200,hold:220});await shot('r_f7')
await path([[237,721],[179,661],...rep([[150,690],[150,610]],8)],2300,{gap:190});await save('fries_bag');await shot('r_f8')
for(let i=1;i<=3;i++){
 await path([[252+i*34,726],[144,649],...rep([[109,636],[154,636]],13)],1700,{gap:190});await shot('r_c'+i)
 if(i==3){await save('fries_last');break}
 await path([[155,634],[417,632]],3000,{gap:190})
}
