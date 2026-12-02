-- Realm Blitz 스테이지 맵 12: 얼어붙은 설원 (test, snow) — v0.17 힉스필드 배경 그림 맵
-- bgImage = 맵 전체 바닥 그림 (1400x720), blocks = 통과 불가 사각형 (그림 속 얼음 호수 위치에서 자동 추출)
-- 금광은 아래쪽 끝 줄에 따로 두어 건물 자리를 넉넉하게
-- v0.20.2 배치: 방어 타워는 맨 앞 (515,365) · 건물 5칸 = 본성 위 1 + 뒷줄 위/아래 2 + 앞줄 위/아래 2 (가운데 길은 비움)
return {
  id = 12,
  name = "얼어붙은 설원",
  difficulty = "normal",
  style = "snow",
  desc = "얼음 호수가 있는 눈 덮인 맵 (힉스필드 테스트)",
  tileColor = 1,
  clouds = 1,
  playerGoldBonus = 0,
  enemyGoldBonus = 0,
  enemyBaseHpMult = 1.0,
  bgImage = "art/maps/snow.png",
  blocks = { { x = 624, y = 48, w = 144, h = 16 }, { x = 592, y = 64, w = 208, h = 16 }, { x = 576, y = 80, w = 224, h = 32 }, { x = 592, y = 112, w = 208, h = 16 }, { x = 592, y = 128, w = 176, h = 16 }, { x = 640, y = 144, w = 112, h = 16 }, { x = 432, y = 64, w = 80, h = 16 }, { x = 432, y = 80, w = 96, h = 16 }, { x = 432, y = 96, w = 80, h = 16 }, { x = 624, y = 512, w = 96, h = 16 }, { x = 592, y = 528, w = 160, h = 16 }, { x = 576, y = 544, w = 208, h = 16 }, { x = 560, y = 560, w = 224, h = 32 }, { x = 576, y = 592, w = 192, h = 16 }, { x = 608, y = 608, w = 128, h = 16 }, { x = 864, y = 544, w = 32, h = 16 }, { x = 832, y = 560, w = 80, h = 32 }, { x = 848, y = 592, w = 48, h = 16 } },
  blueBasePos = { x = 110, y = 370 },
  redBasePos = { x = 1290, y = 370 },
  blueMinePos = { x = 140, y = 600 },
  redMinePos = { x = 1260, y = 600 },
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
