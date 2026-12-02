-- Realm Blitz 스테이지 맵 15: 유령 묘지 (graveyard) — v0.19 힉스필드 배경 그림 맵
-- bgImage = 맵 전체 바닥 그림 (1400x720), blocks = 통과 불가 사각형 (그림 속 위치를 재서 맞춤)
-- v0.20.2 배치: 방어 타워는 맨 앞 (515,365) · 건물 5칸 = 본성 위 1 + 뒷줄 위/아래 2 + 앞줄 위/아래 2 (가운데 길은 비움)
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
