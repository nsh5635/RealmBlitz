-- Realm Blitz 스테이지 맵 15: 유령 묘지 (graveyard) — v0.19 힉스필드 배경 그림 맵
-- bgImage = 맵 전체 바닥 그림 (1400x720), blocks = 통과 불가 사각형 (그림 속 위치를 재서 맞춤)
-- v0.20 배치: 방어 타워는 본성 위 빈터 (130,170), 옛 타워 자리 (500,355)는 앞줄 가운데 건물 자리
return {
  id = 15,
  name = "유령 묘지",
  difficulty = "normal",
  style = "graveyard",
  desc = "무덤과 납골당 사이로 싸우는 묘지 맵",
  tileColor = 3,
  clouds = 1,
  playerGoldBonus = 0,
  enemyGoldBonus = 0,
  enemyBaseHpMult = 1.0,
  bgImage = "art/maps/graveyard.png",
  blocks = { { x = 432, y = 64, w = 112, h = 16 }, { x = 800, y = 64, w = 96, h = 16 }, { x = 432, y = 80, w = 128, h = 16 }, { x = 784, y = 80, w = 128, h = 16 }, { x = 432, y = 96, w = 112, h = 16 }, { x = 800, y = 96, w = 96, h = 16 }, { x = 480, y = 128, w = 432, h = 16 }, { x = 480, y = 144, w = 432, h = 16 }, { x = 480, y = 160, w = 432, h = 16 }, { x = 480, y = 176, w = 432, h = 16 }, { x = 480, y = 192, w = 432, h = 16 }, { x = 480, y = 208, w = 432, h = 16 }, { x = 480, y = 464, w = 432, h = 16 }, { x = 480, y = 480, w = 432, h = 16 }, { x = 480, y = 496, w = 432, h = 16 }, { x = 480, y = 512, w = 432, h = 16 }, { x = 480, y = 528, w = 432, h = 16 }, { x = 480, y = 544, w = 432, h = 16 } },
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
