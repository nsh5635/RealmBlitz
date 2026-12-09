# ComfyUI 노드 (노트북 그림팀용)

| 파일 | 설치 위치(노트북) | 내용 |
|---|---|---|
| `unfake_pixels.py` (+LICENSE, MIT) | `custom_nodes/eldoria-unfake-loader`가 이 파일을 직접 불러옴 | `PixelArtScaler`: 가짜 도트 → 진짜 격자·색 줄이기. Eldoria 패치 3개(scikit-learn·scipy 없을 때 numpy 대체, k-means 속도, 정리 단계가 팔레트 밖 색 만들던 버그) |
| `eldoria-sprite-tools/src/palette_lock.py` | `custom_nodes/eldoria-sprite-tools/src/` | `EldoriaPaletteLock`: 모든 픽셀을 `art/palette/eldoria_master.hex`(48색)로 맞춤 |

표준 제작 라인: Z-Image Turbo + `elusarca-pixel-art` LoRA 0.8 → `PixelArtScaler`(64색) → `EldoriaPaletteLock`.
