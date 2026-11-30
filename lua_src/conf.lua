-- LÖVE 설정 파일 (conf.lua) — main.lua보다 먼저 실행됩니다.
function love.conf(t)
    t.identity = "RealmBlitz"          -- 저장 폴더 이름 (계정 저장 · 맵 파일 위치 고정)
    t.window.title = "Realm Blitz"
    t.window.width = 520
    t.window.height = 924
    t.window.highdpi = true            -- 고해상도 모바일 화면 대응
    t.window.usedpiscale = true
    t.window.vsync = 1
    t.accelerometerjoystick = false    -- 모바일 가속도계를 조이스틱으로 인식하지 않음
    t.externalstorage = false
    t.modules.joystick = false
    t.modules.physics = false          -- 사용하지 않는 모듈 비활성화 (시작 속도·메모리 절약)
    t.modules.video = false
end
