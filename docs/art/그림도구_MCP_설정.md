# 도트 그림 도구 MCP 설정 (2026-12-10)

API 키는 이 문서·GitHub에 적지 않는다. 노트북 `claude_desktop_config.json`에만 넣는다.
설정 파일 위치: Claude 앱 → 설정 → 개발자 → 설정 편집 (Edit Config).
`"mcpServers": { ... }` 안에 아래 항목을 쉼표로 이어 붙인 뒤, Claude 앱을 **완전히 종료 후 다시 실행**.

## 1. PixelLab (유료, 캐릭터 4/8방향·애니메이션·타일셋)
1. https://www.pixellab.ai/vibe-coding 에서 가입 → API 토큰 복사
2. 설정에 추가:
```json
"pixellab": {
  "command": "npx",
  "args": ["-y", "mcp-remote", "https://api.pixellab.ai/mcp", "--header", "Authorization:${PIXELLAB_AUTH}"],
  "env": { "PIXELLAB_AUTH": "Bearer 여기에_PixelLab_토큰" }
}
```

## 2. Retro Diffusion (유료, 도트 전용 모델·Pixel Fixer·애니메이션)
1. https://www.retrodiffusion.ai 가입 → Developer Tools 탭에서 API 키 생성 (`rdpk-`로 시작)
2. 설정에 추가:
```json
"retrodiffusion": {
  "command": "npx",
  "args": ["-y", "mcp-remote", "https://mcp.retrodiffusion.ai/mcp", "--header", "Authorization:${RD_AUTH}"],
  "env": { "RD_AUTH": "Bearer 여기에_rdpk_키" }
}
```

## 3. Aseprite MCP (무료 코드, Aseprite 프로그램 필요)
- 출처: https://github.com/diivi/aseprite-mcp (MIT)
- 필요: Aseprite 설치(Steam 또는 공식 사이트, 유료), Python 3.13(이미 있음), `uv` (`pip install uv`)
1. 명령 프롬프트에서: `git clone https://github.com/diivi/aseprite-mcp C:\tools\aseprite-mcp`
2. 설정에 추가 (경로는 실제 설치 위치로):
```json
"aseprite": {
  "command": "uv",
  "args": ["--directory", "C:\\tools\\aseprite-mcp", "run", "-m", "aseprite_mcp"],
  "env": { "ASEPRITE_PATH": "C:\\Program Files\\Aseprite\\Aseprite.exe" }
}
```

## 이미 설치된 것 (노트북 ComfyUI)
- 노드 `PixelArtScaler` (unfake 계열, MIT, tauraloke/ComfyUI-Unfake-Pixels)
  - 코드: `tools/comfy_nodes/unfake_pixels.py` (scikit-learn·scipy 없을 때 numpy 대체 코드 추가)
  - 로더: ComfyUI `custom_nodes/eldoria-unfake-loader`
- LoRA: `elusarca-pixel-art.safetensors`, `pixel_art_style_z_image_turbo.safetensors` (Z-Image Turbo 전용)
- 모션용: `flux-2-klein-4b-fp8.safetensors` (다운로드 완료)
