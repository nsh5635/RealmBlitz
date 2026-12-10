-- 엘도리아 연대기 · 별 스튜디오(BYEOL STUDIO) 로고 인트로 (studio_splash.lua)
-- v0.26.0: 게임을 켜면 인트로 시네마틱보다 먼저 회사 로고 영상을 한 번 보여줌.
--   영상: video/studio_logo.ogv (세로 720x1280 · 5.6초 · 은하수 → 별이 피어남 → 글자 → 테두리 → 반짝임)
--   소리: music/studio_logo.ogg (SFX 음악 이름 "studio_logo" · 반복 없음, main.lua 배경음악 고르기에서 켬)
--   화면을 누르면 0.3초 뒤부터 건너뛰기. 영상 파일이 없으면 바로 끝나고 인트로 시네마틱으로 넘어감.
-- 하는 일은 "로고 영상 한 번 보여주기" 하나뿐 (인트로 시네마틱·로비는 LobbyUI 담당).

local StudioSplash = {}

StudioSplash.VIDEO = "video/studio_logo.ogv"
StudioSplash.LEN = 5.6        -- 영상 길이(초)
StudioSplash.FADE = 0.4       -- 끝날 때 검게 어두워지는 시간
StudioSplash.SKIP_FADE = 0.35
StudioSplash.MAX_WAIT = 3.0   -- 느린 기기에서 재생이 늦게 시작돼도 이 시간 넘게 기다리지 않음
StudioSplash.state = "wait"   -- wait → play → done
StudioSplash.video = nil
StudioSplash.started = false
StudioSplash.createdAt = 0
StudioSplash.startAt = 0
StudioSplash.endAt = 0

function StudioSplash.active()
    return StudioSplash.state ~= "done"
end

function StudioSplash.finish()
    StudioSplash.state = "done"
    if StudioSplash.video then StudioSplash.video:pause() end
end

local function begin(now)
    StudioSplash.video = false
    if love.filesystem.getInfo(StudioSplash.VIDEO) then
        local v = love.graphics.newVideo(StudioSplash.VIDEO)   -- 한 번만 만듦 (or 식은 변환 뒤 두 번 불림)
        if v then StudioSplash.video = v end
    end
    if not StudioSplash.video then
        StudioSplash.finish()
        return
    end
    StudioSplash.video:setLooping(false)
    StudioSplash.video:play()
    StudioSplash.createdAt = now
    StudioSplash.startAt = now
    StudioSplash.endAt = now + StudioSplash.LEN
    StudioSplash.state = "play"
end

-- 화면을 누르면 짧게 어두워지며 넘어감
function StudioSplash.trySkip()
    if StudioSplash.state ~= "play" then return end
    local now = love.timer.getTime()
    if now - StudioSplash.startAt < 0.3 then return end
    if StudioSplash.endAt - now > StudioSplash.SKIP_FADE then
        StudioSplash.endAt = now + StudioSplash.SKIP_FADE
    end
end

function StudioSplash.draw(W, H)
    if StudioSplash.state == "done" then return end
    local now = love.timer.getTime()
    if StudioSplash.state == "wait" then
        begin(now)
        if StudioSplash.state == "done" then return end
    end
    local vid = StudioSplash.video
    -- 첫 프레임에는 아직 재생 준비가 안 될 수 있어 시작될 때까지 확인하고, 시작된 순간부터 시간을 셈
    if not StudioSplash.started then
        vid:play()
        if vid:isPlaying() then
            StudioSplash.started = true
            StudioSplash.startAt = now
            StudioSplash.endAt = now + StudioSplash.LEN
        elseif now - StudioSplash.createdAt > StudioSplash.MAX_WAIT then
            StudioSplash.finish()
            return
        end
    end
    local left = StudioSplash.endAt - now
    if left <= 0 then
        StudioSplash.finish()
        return
    end
    local a = math.min(1, left / StudioSplash.FADE)
    -- 바탕은 영상 첫 화면과 같은 남색 (#14214a) · 끝날 때 검게 어두워짐
    love.graphics.setColor(0.078 * a, 0.129 * a, 0.290 * a, 1)
    love.graphics.rectangle("fill", 0, 0, W, H)
    if StudioSplash.started then
        local vw, vh = vid:getWidth(), vid:getHeight()
        local sc = math.max(W / vw, H / vh)   -- 화면을 꽉 채움
        love.graphics.setColor(a, a, a, 1)
        love.graphics.draw(vid, (W - vw * sc) / 2, (H - vh * sc) / 2, 0, sc, sc)
    end
    love.graphics.setColor(1, 1, 1, 1)
end

return StudioSplash
