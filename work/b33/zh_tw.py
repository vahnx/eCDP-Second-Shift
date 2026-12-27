# Makes the Traditional Chinese (Taiwan) SOC Guide texts from the Simplified ones:
# Windows converts the characters, the lists below fix words. python work/b33/zh_tw.py
import ctypes,re,os
T='work/b26/text/'
def trad(s):
    f=ctypes.windll.kernel32.LCMapStringEx; n=len(s)
    b=ctypes.create_unicode_buffer(n+1)
    r=f('zh-CN',0x04000000,s,n,b,n+1,None,None,0)
    assert r==n,(r,n)
    return b.value
W='''汉堡包 漢堡
吉士蛋麦满分 滿福堡加蛋
双层吉士汉堡 雙層吉事漢堡
吉士汉堡 吉事漢堡
麦香饼 鬆餅堡
热香饼 鬆餅
巨无霸 大麥克
足尊牛堡 四盎司牛肉堡
足尊 四盎司
照烧汉堡 照燒漢堡
松饼 瑪芬
肉饼 肉排
加拿大烟肉 加拿大培根
烟肉 培根
芝士 起司
圆筒冰淇淋 蛋捲冰淇淋
蛋筒 甜筒
开心乐园餐 快樂兒童餐
麦乐鸡 麥克雞塊
麦旋风 冰炫風
新地 聖代
芥末酱 黃芥末醬
屏幕 螢幕
塑料 塑膠
纸币 紙鈔
日元 日圓
堂食 內用
圆珠笔 原子筆
一次性 拋棄式
高峰 尖峰
面包 麵包
里面 裡面
铲勺 鏟杓
搅拌勺 攪拌匙
勺子 湯匙
勺柄 匙柄
拿勺 拿湯匙
头发 頭髮
长发 長髮
标志 標誌
制作 製作
手柄 把手
优惠券 優惠券
出料口 出料口
干净 乾淨
干布 乾布
擦干 擦乾
变干 變乾
干燥 乾燥
干洋葱 乾洋蔥
干劲 幹勁
烤面 烤面
番茄酱 番茄醬
冲洗 沖洗
冲 沖
松开 鬆開
松动 鬆動
铁丝 鐵絲
酸黄瓜 酸黃瓜
对讲机 對講機
小便池 小便斗
垃圾箱 垃圾箱
同事 同事
袋里 袋裡
里 裡
后 後
只 只
准 準
杆 桿
咸 鹹
采 採
尽快 盡快
于 於
须 須
几 幾
签 籤
台 台
保质期 保存期限
么 麼
柜 櫃
并 並
一只手 一隻手
那只手 那隻手
另一只 另一隻
其余 其餘
重复 重複
备注 備註
脏 髒
清闲 清閒
症状 症狀'''
W=sorted([l.split() for l in W.split('\n')],key=lambda w:-len(w[0]))
def tw(s):
    out={}
    for i,(a,b) in enumerate(W):
        if a in s: s=s.replace(a,chr(0xE000+i)); out[chr(0xE000+i)]=b
    s=re.sub(r'(?<=\d)列',chr(0xF700),s); s=re.sub(r'(?<=\d)行',chr(0xF701),s) # column and row are the other way round in Taiwan
    s=trad(s).replace(chr(0xF700),'欄').replace(chr(0xF701),'列')
    for k,b in out.items(): s=s.replace(k,b)
    return s.replace('“','「').replace('”','」')
for f in ('zh1.txt','zh2.txt','titles/zh.txt'):
    s=tw(open(T+f,encoding='utf-8').read())
    open(T+f.replace('zh','zh-TW'),'w',encoding='utf-8',newline='\n').write(s)
