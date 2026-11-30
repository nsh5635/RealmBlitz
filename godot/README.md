# RealmBlitz — Godot 4 버전 (v0.8.0)

2026-11-30 LÖVE(Lua) 버전 전체를 고도 엔진으로 전환했습니다.
`RealmBlitz` 폴더 자체가 고도 프로젝트입니다 (`project.godot`).

## 실행
- 고도 4.7 에디터 → **가져오기** → `RealmBlitz\project.godot` → F5
- 처음 열 때 그림 파일 가져오기(import)에 1~2분 걸릴 수 있습니다.

## 폴더 구성
| 경로 | 내용 |
|---|---|
| `project.godot` | 고도 프로젝트 설정 (자동 로드 목록 포함) |
| `godot/gen/App.gd` | 게임 본체 (전투·화면·입력) — 원래 main.lua |
| `godot/gen/HeroInv.gd` | 영웅·장비·상자 — hero_inventory.lua |
| `godot/gen/MetaSys.gd` | 상점·펫·퀘스트·랭킹 — meta_systems.lua |
| `godot/gen/HeroRoster.gd` | 영웅 종족·유닛 능력치 — hero_roster.lua |
| `godot/gen/TeamArt.gd` | 팀 색상 스프라이트·지형 타일 — team_art.lua |
| `godot/gen/StageMaps.gd` | 10개 스테이지 맵 불러오기·검증 — stage_maps.lua (맵 데이터는 `maps/`) |
| `godot/gen/Nav.gd` | A* 길찾기 — pathfinding.lua |
| `godot/gen/SFX.gd` | 효과음 — sfx.lua |
| `godot/gen/SaveSystem.gd` | 저장/불러오기 (LÖVE 판과 같은 형식) |
| `godot/runtime/L.gd` | Lua 동작 호환 도우미 (테이블·문자열·숫자) |
| `godot/runtime/LG.gd` | 그리기 호환 층 (LÖVE 그리기 명령 → 고도 RenderingServer) |
| `godot/runtime/LOV.gd` | 입력·파일·창·소리 호환 층 |
| `godot/tools/` | 변환기(lua2gd.py)와 자동 테스트 — 참고용 |

## 이후 작업 방식
- **이제 `godot/gen/*.gd` 파일이 원본입니다.** 기능 수정은 이 GDScript 파일을 직접 고칩니다.
- LÖVE 판은 2026-11-30 부로 사용 중단 (Lua 소스는 삭제 대상).
- 맵 데이터는 `maps/stage_01..10.lua` (Lua 표 형식 데이터 파일 — 게임이 읽는 데이터이므로 지우지 말 것).
- 저장 파일: `%APPDATA%\Godot\app_userdata\RealmBlitz\account_save.dat`

## 알려진 차이
- 둥근 모서리 안쪽 자르기(스텐실)는 사각형 자르기로 대체 — 영웅 초상화 모서리가 살짝 각질 수 있음
- 맵 에디터(F10 개발자 모드)는 그대로 동작하지만, 앞으로는 고도 에디터로 맵을 만드는 방식을 권장
