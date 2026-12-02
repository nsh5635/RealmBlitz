-- Realm Blitz 스테이지 맵 13: 바위 산맥 (mountain) — v0.19 힉스필드 배경 그림 맵
-- bgImage = 맵 전체 바닥 그림 (1400x720), blocks = 통과 불가 사각형 (그림 속 위치를 재서 맞춤)
-- v0.20 배치: 방어 타워는 본성 위 빈터 (130,170), 옛 타워 자리 (500,355)는 앞줄 가운데 건물 자리
return {
  id = 13,
  name = "바위 산맥",
  difficulty = "normal",
  style = "mountain",
  desc = "험한 바위 절벽 사이 산길에서 싸우는 맵",
  tileColor = 2,
  clouds = 1,
  playerGoldBonus = 0,
  enemyGoldBonus = 0,
  enemyBaseHpMult = 1.0,
  bgImage = "art/maps/mountain.png",
  blocks = { { x = 608, y = 32, w = 176, h = 16 }, { x = 576, y = 48, w = 256, h = 16 }, { x = 432, y = 64, w = 80, h = 16 }, { x = 544, y = 64, w = 304, h = 16 }, { x = 416, y = 80, w = 96, h = 16 }, { x = 544, y = 80, w = 320, h = 16 }, { x = 432, y = 96, w = 80, h = 16 }, { x = 544, y = 96, w = 304, h = 16 }, { x = 560, y = 112, w = 272, h = 16 }, { x = 592, y = 128, w = 208, h = 16 }, { x = 560, y = 144, w = 32, h = 16 }, { x = 800, y = 144, w = 32, h = 16 }, { x = 528, y = 160, w = 80, h = 16 }, { x = 784, y = 160, w = 80, h = 16 }, { x = 528, y = 176, w = 96, h = 16 }, { x = 784, y = 176, w = 80, h = 16 }, { x = 528, y = 192, w = 80, h = 16 }, { x = 784, y = 192, w = 80, h = 16 }, { x = 576, y = 448, w = 192, h = 16 }, { x = 544, y = 464, w = 256, h = 16 }, { x = 528, y = 480, w = 288, h = 16 }, { x = 528, y = 496, w = 288, h = 16 }, { x = 832, y = 496, w = 80, h = 16 }, { x = 528, y = 512, w = 400, h = 16 }, { x = 528, y = 528, w = 400, h = 16 }, { x = 544, y = 544, w = 256, h = 16 }, { x = 832, y = 544, w = 80, h = 16 }, { x = 592, y = 560, w = 160, h = 16 } },
  blueBasePos = { x = 110, y = 370 },
  redBasePos = { x = 1290, y = 370 },
  blueMinePos = { x = 140, y = 545 },
  redMinePos = { x = 1260, y = 545 },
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
