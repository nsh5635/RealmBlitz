-- 엘도리아 연대기 · 뼈대(컷아웃) 애니메이션 유닛 그리기 (cutout_rig.lua)
-- v0.27.0: 카툰 일러스트 한 장을 부위(다리·몸·머리·방패·칼)로 나눠, 관절을 돌려 걷기·공격·대기 동작을 만듦.
--   그림: art/rigs/<종류>/<팀색>/<부위>.png (tools/style_compare/export_rig.py 로 만듦)
--   하는 일은 "뼈대 유닛 그리기" 하나뿐. 어떤 유닛을 뼈대로 그릴지는 KIND_RIG 표만 고치면 됨 (그리기 코드는 그대로).
--   그림이 없으면 nil 을 돌려줘 기존 프레임 그림(TeamArt.drawAnim)으로 그려짐.

local CutoutRig = {}

-- 유닛 그림 종류(TeamArt.unitKind) → 뼈대 이름
CutoutRig.KIND_RIG = { warrior = "knight" }

-- 뼈대 정의: 부위별 관절 위치(px, py = 부위 그림 안), 발 기준 관절 자리(ox, oy). 아래 숫자는 export_rig.py 가 출력한 값.
CutoutRig.RIGS = {
    knight = {
        dir = "art/rigs/knight/",
        height = 114,
        order = { "leg_b", "leg_f", "base", "head", "shield", "sword" },
        parts = {
            leg_b = { px = 14.0, py = 3.5, ox = -12.0, oy = -23.0 },
            leg_f = { px = 11.5, py = 3.5, ox = 12.5, oy = -23.0 },
            base = { px = 54.0, py = 72.5, ox = 0.0, oy = 0.0 },
            head = { px = 34.0, py = 54.0, ox = 6.0, oy = -63.5 },
            shield = { px = 7.0, py = 8.0, ox = 21.0, oy = -56.5 },
            sword = { px = 38.0, py = 48.5, ox = -19.0, oy = -51.0 }
        }
    }
}

-- 화면 크기: 뼈대 그림 128px 캔버스 → 기존 유닛과 비슷한 키가 되게
CutoutRig.SCALE = 0.6
CutoutRig.cache = {}

-- 뼈대 그림 (팀 색별로 한 번만 읽음). 하나라도 없으면 false → 기존 그림 사용
function CutoutRig.get(kind, team)
    local name = CutoutRig.KIND_RIG[kind]
    if not name then return nil end
    local key = name .. "/" .. tostring(team)
    local c = CutoutRig.cache[key]
    if c == nil then
        c = false
        local def = CutoutRig.RIGS[name]
        if def then
            local imgs = {}
            local ok = true
            for _, p in ipairs(def.order) do
                local path = def.dir .. tostring(team) .. "/" .. p .. ".png"
                if love.filesystem.getInfo(path) then
                    imgs[p] = love.graphics.newImage(path)
                else
                    ok = false
                end
            end
            if ok then c = { def = def, imgs = imgs } end
        end
        CutoutRig.cache[key] = c
    end
    if c then return c end
    return nil
end

local RAD = math.pi / 180

-- 동작별 관절 각도(도) · 몸 흔들림. state = "walk" | "attack" | "idle", t = 시간(초), prog = 공격 진행(0~1)
function CutoutRig.pose(state, t, prog)
    local A = { leg_b = 0, leg_f = 0, base = 0, head = 0, shield = 0, sword = 0 }
    local bob = 0
    local lean = 0
    if state == "walk" then
        local ph = (t * 1.6) % 1
        local s = math.sin(ph * 2 * math.pi)
        A.leg_b = s * 16
        A.leg_f = -s * 16
        A.sword = -s * 6
        A.shield = s * 5
        A.head = s * 2.5
        bob = -math.abs(math.cos(ph * 2 * math.pi)) * 1.6
    elseif state == "attack" then
        local p = math.max(0, math.min(1, prog or 0))
        local a = 0
        if p < 0.35 then
            a = -28 * (p / 0.35)
        elseif p < 0.55 then
            a = -28 + 128 * ((p - 0.35) / 0.2)
        else
            a = 100 * (1 - (p - 0.55) / 0.45)
        end
        A.sword = a
        if p > 0.35 and p < 0.7 then
            A.shield = -6
            A.head = 4
            lean = 2.2
        end
        A.leg_b = 6
        A.leg_f = -8
    else
        local s = math.sin(t * 2.2)
        bob = s * 0.6
        A.head = s * 1.5
        A.sword = s * 2
    end
    return A, bob, lean
end

-- 발 위치(x, y)에 그림. facing = 1(오른쪽) / -1(왼쪽), scale = 유닛 배율, ymul = 세로 배율(솟아오르기 등)
function CutoutRig.draw(rig, state, x, y, facing, scale, t, prog, ymul)
    local def = rig.def
    local A, bob, lean = CutoutRig.pose(state, t, prog)
    local s = scale * CutoutRig.SCALE
    love.graphics.push()
    love.graphics.translate(x, y)
    love.graphics.scale((facing or 1) * s, s * (ymul or 1))
    for _, name in ipairs(def.order) do
        local p = def.parts[name]
        local img = rig.imgs[name]
        local dx = lean
        local dy = bob
        if name == "leg_b" or name == "leg_f" then
            dx = lean * 0.3
            dy = 0
        end
        love.graphics.draw(img, p.ox + dx, p.oy + dy, A[name] * RAD, 1, 1, p.px, p.py)
    end
    love.graphics.pop()
    return true
end

return CutoutRig
