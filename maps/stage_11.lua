-- Realm Blitz 스테이지 맵 11: 불타는 화산 (test, volcano) — v0.17 힉스필드 배경 그림 맵
-- bgImage = 맵 전체 바닥 그림 (1400x720), blocks = 통과 불가 사각형 (그림 속 용암 위치에서 자동 추출)
-- 금광은 아래쪽 끝 줄에 따로 두어 건물 자리를 넉넉하게
-- v0.20 배치: 방어 타워는 본성 위 빈터 (130,170), 옛 타워 자리 (500,355)는 앞줄 가운데 건물 자리
return {
  id = 11,
  name = "불타는 화산",
  difficulty = "normal",
  style = "volcano",
  desc = "용암 웅덩이 사이로 싸우는 화산 맵 (힉스필드 테스트)",
  tileColor = 4,
  clouds = 1,
  playerGoldBonus = 0,
  enemyGoldBonus = 0,
  enemyBaseHpMult = 1.0,
  bgImage = "art/maps/volcano.png",
  blocks = { { x = 640, y = 48, w = 112, h = 16 }, { x = 592, y = 64, w = 208, h = 16 }, { x = 576, y = 80, w = 240, h = 16 }, { x = 576, y = 96, w = 224, h = 16 }, { x = 608, y = 112, w = 176, h = 16 }, { x = 688, y = 128, w = 32, h = 16 }, { x = 448, y = 64, w = 64, h = 16 }, { x = 432, y = 80, w = 80, h = 16 }, { x = 448, y = 96, w = 48, h = 16 }, { x = 640, y = 512, w = 32, h = 16 }, { x = 608, y = 528, w = 144, h = 16 }, { x = 576, y = 544, w = 208, h = 16 }, { x = 560, y = 560, w = 224, h = 16 }, { x = 576, y = 576, w = 176, h = 16 }, { x = 608, y = 592, w = 112, h = 16 }, { x = 848, y = 544, w = 32, h = 16 }, { x = 832, y = 560, w = 80, h = 32 } },
  blueBasePos = { x = 110, y = 370 },
  redBasePos = { x = 1290, y = 370 },
  blueMinePos = { x = 140, y = 600 },
  redMinePos = { x = 1260, y = 600 },
  blueDefenseSpot = { x = 130, y = 170 },
  redDefenseSpot = { x = 1270, y = 170 },
  blueSlots = { { x = 250, y = 180 }, { x = 500, y = 355 }, { x = 250, y = 520 }, { x = 390, y = 265 }, { x = 390, y = 440 } },
  redSlots = { { x = 1150, y = 180 }, { x = 900, y = 355 }, { x = 1150, y = 520 }, { x = 1010, y = 265 }, { x = 1010, y = 440 } },
  trees = { },
  rocks = { },
  bushes = { },
  rivers = { },
  ponds = { },
  sheep = { },
  decos = { }
}
