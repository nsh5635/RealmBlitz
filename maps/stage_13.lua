-- Realm Blitz 스테이지 맵 13: 바위 산맥 (mountain) — v0.19 힉스필드 배경 그림 맵
-- bgImage = 맵 전체 바닥 그림 (1400x720), blocks = 통과 불가 사각형 (그림 속 위치를 재서 맞춤)
-- v0.20.2 배치: 방어 타워는 맨 앞 (515,365) · 건물 5칸 = 본성 위 1 + 뒷줄 위/아래 2 + 앞줄 위/아래 2 (가운데 길은 비움)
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
  blueDefenseSpot = { x = 515, y = 365 },
  redDefenseSpot = { x = 885, y = 365 },
  blueSlots = { { x = 155, y = 195 }, { x = 305, y = 215 }, { x = 305, y = 530 }, { x = 385, y = 268 }, { x = 385, y = 470 } },
  redSlots = { { x = 1245, y = 195 }, { x = 1095, y = 215 }, { x = 1095, y = 530 }, { x = 1015, y = 268 }, { x = 1015, y = 470 } },
  trees = { },
  rocks = { },
  bushes = { },
  rivers = { },
  ponds = { },
  sheep = { },
  decos = { }
}
