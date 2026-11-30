# Realm Blitz (Godot 4.7.2)

모바일 1:1 실시간 전략 게임입니다. Lua 원본(`lua_src/`)을 GDScript(`godot/gen/`)로 변환해서 실행합니다.

## 실행
1. Godot 4.7.2를 설치하고 이 폴더의 `project.godot`를 엽니다.
2. 처음 열 때 그림 가져오기(import)에 1~2분 걸립니다. 그다음 ▶ 실행.

## 코드 수정 흐름
1. `lua_src/*.lua` 수정
2. `python3 tools/lua2gd/lua2gd.py tools/lua2gd/cfg.json` 실행 (cfg.json 안의 경로는 각 PC에 맞게 수정)
3. Godot에서 실행해서 확인

## 작업 이어가기
`docs/작업현황_인수인계.md`에 진행 상황, 결정 사항, 다음 작업이 정리되어 있습니다.

## 안드로이드 빌드
서명 키(keystore)는 저장소에 넣지 않았습니다. 회사 PC의 `Claude outputs/android_key`에 따로 보관하세요.
