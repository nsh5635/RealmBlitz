import random
random.seed(20261130)
def uniq(gen,n):
    out=[];seen=set()
    while len(out)<n:
        v=gen()
        if v not in seen: seen.add(v); out.append(v)
    return out
ko_a=["불꽃","검은","푸른","황금","전설의","무적","빛의","폭풍","철벽","작은","용감한","새벽","달빛","은빛","붉은","하늘","바람","전장의","겨울","초보"]
ko_b=["기사","용사","궁수","마법사","왕자","전사","늑대","호랑이","드래곤","창술사","수호자","사냥꾼","방랑자","공주","군주","대장","장군","도적","곰돌이","고양이"]
ko_c=["","","","123","77","99","킹","짱","_KR","1004","GG","2026","07","님",""]
ko=uniq(lambda: random.choice(ko_a)+random.choice(ko_b)+random.choice(ko_c),100)
en_a=["Shadow","Iron","Dark","Storm","Fire","Frost","Silver","Golden","Wild","Lucky","Brave","Silent","Crimson","Night","Rogue","Sky","Thunder","Swift","Mighty","Lone"]
en_b=["Knight","Blade","Wolf","Hunter","King","Archer","Dragon","Slayer","Mage","Lancer","Fox","Bear","Titan","Rider","Sword","Hawk","Lord","Ranger","Viking","Paladin"]
en_c=["","","_x","99","07","123","_GG","2k","88","Pro","TV","_Z","42","XD",""]
en=uniq(lambda: random.choice(en_a)+random.choice(en_b)+random.choice(en_c),100)
zh_a=["龍","天","雪","風","雲","火","月","星","戰","神","金","鐵","虎","鳳","劍","夜","雄","無","聖","黑"]
zh_b=["王","帝","魂","影","刃","騎士","將軍","英雄","少年","之心","無敵","戰神","天下","大俠","君","狼","皇","尊","客","主"]
zh_c=["","","","88","666","168","520",""]
zh=uniq(lambda: random.choice(zh_a)+random.choice(zh_b)+random.choice(zh_c),100)
ja_a=["さくら","ゆうき","ひかり","たける","みかん","ねこ","くま","カゲ","リュウ","ソラ","ハヤテ","レン","ミコト","アキラ","ユキ","ホムラ","シロ","クロ","ツバサ","ルナ"]
ja_b=["","","","丸","君","王","侍","劍士","ちゃん","くん","さん","です","の騎士","の勇者","大王"]
ja_c=["","","","77","01","☆","★","_JP","99",""]
ja=uniq(lambda: random.choice(ja_a)+random.choice(ja_b)+random.choice(ja_c),100)
def lua(lst): return "{ "+", ".join('"%s"'%x for x in lst)+" }"
open('/home/claude/rb/match_names.lua','w',encoding='utf-8').write(
"-- Realm Blitz 매칭 상대 아이디 (match_names.lua)\n-- 한국어·영어·중국어·일본어 각 100개. 매칭될 때 무작위로 하나를 골라 상대 이름으로 표시합니다.\n-- 중국어는 기본 글꼴(나눔고딕)에 있는 번체자만 사용합니다.\n\nreturn {\n  ko = "+lua(ko)+",\n  en = "+lua(en)+",\n  zh = "+lua(zh)+",\n  ja = "+lua(ja)+",\n}\n")
allchars=set("".join(ko+en+zh+ja))
from fontTools.ttLib import TTFont
f=TTFont('/home/claude/gproj/NanumGothic.ttf'); cmap=f.getBestCmap()
miss=sorted(c for c in allchars if ord(c) not in cmap)
print("missing glyphs:",miss)
print(ko[:5],en[:5],zh[:5],ja[:5])
