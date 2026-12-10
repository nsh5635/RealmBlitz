# 뼈대(컷아웃) 기사 시제품 — 게임에 아직 넣지 않음 (2026-12-10)

그림 방식 ②(카툰 일러스트 + 뼈대)로 정한 뒤 만든 시제품. 감독님 지시로 게임에는 연결하지 않고 보관.

- `cutout_rig.lua` : 뼈대 유닛 그리기 모듈(CutoutRig). 넣을 때: `lua_src/`로 옮기고 변환기 3곳(REQUIRE_MAP · cfg.json · project.godot autoload) 등록, `main.lua` drawUnit 의 `TeamArt.drawAnim` 두 곳을 `CutoutRig.get/draw` 로 분기.
- `rigs/knight/<팀색>/*.png` : 부위 그림 6개 × 팀 색 5가지 (넣을 때 `art/rigs/`로 옮김)
- `export_rig.py` : 일러스트에서 부위 그림·관절 값 뽑기 (`tools/style_compare/cutout.py` 사용)
- `at_v270.gd` : 전장 가운데 양 팀 기사 세워 확인하는 테스트
- 시험 결과: 변환·실행·팀 색 정상, 기존 테스트 통과 확인함
