# RealmBlitz - 이 컴퓨터 작업 환경 자동 설치
# 설치/설정 항목: Node.js LTS, Git, Godot 4.7.2, Claude 데스크톱 앱의 godot · ollama(로컬 AI) MCP 설정, 프로젝트 가져오기(import)
# 이미 있는 것은 건너뜁니다. 기존 Claude 설정 파일은 바꾸기 전에 백업합니다.

$ErrorActionPreference = 'Continue'
$proj = Split-Path -Parent $MyInvocation.MyCommand.Path
$GodotVer = '4.7.2-stable'
$log = @()
function Say($m) { Write-Host $m; $script:log += $m }
function Have($c) { return [bool](Get-Command $c -ErrorAction SilentlyContinue) }
function RefreshPath {
    $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')
}
function WingetInstall($id, $name) {
    if (-not (Have 'winget')) { Say "  ! winget이 없어 $name 을(를) 자동 설치할 수 없습니다. 직접 설치해 주세요."; return }
    Say "  - $name 설치 중... (Windows 확인 창이 뜨면 '예'를 눌러 주세요)"
    winget install --id $id -e --silent --accept-package-agreements --accept-source-agreements | Out-Host
    RefreshPath
}

Write-Host ''
Write-Host '=== RealmBlitz 작업 환경 설치 시작 ===' -ForegroundColor Cyan
Say "프로젝트 폴더: $proj"

# 1) Node.js (godot MCP 실행에 필요)
Say '[1/5] Node.js 확인'
if (Have 'node') { Say ("  = 이미 설치됨 " + (node -v)) } else { WingetInstall 'OpenJS.NodeJS.LTS' 'Node.js LTS' }
if (Have 'node') { Say ("  = Node.js " + (node -v)) } else { Say '  ! Node.js 설치를 확인하지 못했습니다. 설치 후 이 파일을 다시 실행해 주세요.' }

# 2) Git (깃허브에서 프로젝트 받기용)
Say '[2/5] Git 확인'
if (Have 'git') { Say '  = 이미 설치됨' } else { WingetInstall 'Git.Git' 'Git' }

# 2-1) 프로젝트 폴더가 없으면 깃허브에서 받기 (설치 파일을 다른 곳에서 실행한 경우)
if (-not (Test-Path (Join-Path $proj 'project.godot'))) {
    $desk = [Environment]::GetFolderPath('Desktop')
    $target = Join-Path $desk 'RealmBlitz'
    if (Test-Path (Join-Path $target 'project.godot')) {
        Say "  = 프로젝트 폴더가 이미 있음: $target"
        $proj = $target
    } elseif (Have 'git') {
        Say "  - 깃허브에서 프로젝트 받는 중 → $target (깃허브 로그인 창이 뜨면 로그인해 주세요)"
        git clone https://github.com/nsh5635/realmblitz.git "$target" 2>&1 | Out-Host
        if (Test-Path (Join-Path $target 'project.godot')) { $proj = $target; Say '  = 프로젝트 받기 완료' }
        else { Say '  ! 프로젝트를 받지 못했습니다. 깃허브 로그인을 확인해 주세요.' }
    } else {
        Say '  ! Git이 없어 프로젝트를 받지 못했습니다.'
    }
}

# 3) Godot 4.7.2
Say "[3/5] Godot $GodotVer 확인"
$cfgCandidates = @("$env:APPDATA\Claude\claude_desktop_config.json")
Get-ChildItem "$env:LOCALAPPDATA\Packages" -Directory -Filter 'Claude_*' -ErrorAction SilentlyContinue | ForEach-Object {
    $p = Join-Path $_.FullName 'LocalCache\Roaming\Claude\claude_desktop_config.json'
    if (Test-Path (Split-Path $p)) { $cfgCandidates += $p }
}
$godotExe = $null
foreach ($c in $cfgCandidates) {
    if (Test-Path $c) {
        try {
            $j = Get-Content $c -Raw -Encoding UTF8 | ConvertFrom-Json
            $gp = $j.mcpServers.godot.env.GODOT_PATH
            if ($gp -and (Test-Path $gp)) { $godotExe = $gp }
        } catch {}
    }
}
$godotDir = Join-Path $env:LOCALAPPDATA 'Programs\Godot'
if (-not $godotExe) {
    $searchDirs = @($godotDir, 'C:\Tools\Godot', 'C:\Godot', "$env:USERPROFILE\Desktop", "$env:USERPROFILE\Downloads", "$env:USERPROFILE\OneDrive\Desktop", "$env:USERPROFILE\Documents")
    foreach ($d in $searchDirs) {
        if (Test-Path $d) {
            $f = Get-ChildItem $d -Recurse -Depth 2 -Filter "Godot_v$GodotVer*_win64.exe" -ErrorAction SilentlyContinue | Where-Object { $_.Name -notmatch 'console' } | Select-Object -First 1
            if ($f) { $godotExe = $f.FullName; break }
        }
    }
}
if ($godotExe) {
    Say "  = 이미 있음: $godotExe"
} else {
    New-Item -ItemType Directory -Force -Path $godotDir | Out-Null
    $zip = Join-Path $env:TEMP "Godot_v$GodotVer`_win64.exe.zip"
    $url = "https://github.com/godotengine/godot/releases/download/$GodotVer/Godot_v$GodotVer`_win64.exe.zip"
    Say "  - 내려받는 중: $url"
    try {
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        $ProgressPreference = 'SilentlyContinue'
        Invoke-WebRequest -Uri $url -OutFile $zip -UseBasicParsing
        Expand-Archive -Path $zip -DestinationPath $godotDir -Force
        Remove-Item $zip -ErrorAction SilentlyContinue
        $f = Get-ChildItem $godotDir -Filter "Godot_v$GodotVer*_win64.exe" | Where-Object { $_.Name -notmatch 'console' } | Select-Object -First 1
        if ($f) { $godotExe = $f.FullName; Say "  = 설치됨: $godotExe" }
    } catch {
        Say "  ! Godot 내려받기 실패: $($_.Exception.Message)"
    }
}

# 4) Claude 데스크톱 앱에 godot MCP 등록 (기존 설정은 백업 후 godot 항목만 추가/수정)
Say '[4/5] Claude 앱 godot MCP 설정'
$stamp = Get-Date -Format 'yyyyMMdd_HHmmss'
$wrote = $false
foreach ($c in $cfgCandidates) {
    $dir = Split-Path $c
    if (-not (Test-Path $dir)) { continue }
    $j = $null
    if (Test-Path $c) {
        Copy-Item $c "$c.backup_$stamp" -ErrorAction SilentlyContinue
        try { $j = Get-Content $c -Raw -Encoding UTF8 | ConvertFrom-Json } catch { Say "  ! 설정 파일을 읽지 못해 건너뜀: $c"; continue }
    }
    if (-not $j) { $j = [pscustomobject]@{} }
    if (-not ($j.PSObject.Properties.Name -contains 'mcpServers')) { $j | Add-Member -NotePropertyName mcpServers -NotePropertyValue ([pscustomobject]@{}) }
    $existing = $j.mcpServers.PSObject.Properties['godot']
    if ($existing) {
        $g = $existing.Value
        if (-not ($g.PSObject.Properties.Name -contains 'env')) { $g | Add-Member -NotePropertyName env -NotePropertyValue ([pscustomobject]@{}) }
        if ($godotExe) {
            if ($g.env.PSObject.Properties.Name -contains 'GODOT_PATH') { $g.env.GODOT_PATH = $godotExe }
            else { $g.env | Add-Member -NotePropertyName GODOT_PATH -NotePropertyValue $godotExe }
        }
        Say "  = 기존 godot 설정 유지, Godot 경로만 맞춤"
    } else {
        $envObj = [pscustomobject]@{}
        if ($godotExe) { $envObj | Add-Member -NotePropertyName GODOT_PATH -NotePropertyValue $godotExe }
        $g = [pscustomobject]@{ command = 'cmd'; args = @('/c', 'npx', '-y', '@coding-solo/godot-mcp'); env = $envObj }
        $j.mcpServers | Add-Member -NotePropertyName godot -NotePropertyValue $g
        Say "  = godot MCP 새로 등록"
    }
    # 로컬 AI(Ollama, 예: Qwen3 8B) MCP — 이미 있으면 그대로 둠
    if (-not $j.mcpServers.PSObject.Properties['ollama']) {
        $oEnv = [pscustomobject]@{ OLLAMA_HOST = 'http://127.0.0.1:11434' }
        $o = [pscustomobject]@{ command = 'cmd'; args = @('/c', 'npx', '-y', 'ollama-mcp'); env = $oEnv }
        $j.mcpServers | Add-Member -NotePropertyName ollama -NotePropertyValue $o
        Say "  = ollama MCP 새로 등록 (로컬 AI)"
    } else { Say "  = 기존 ollama 설정 유지" }
    $json = $j | ConvertTo-Json -Depth 30
    [IO.File]::WriteAllText($c, $json, (New-Object System.Text.UTF8Encoding($false)))
    Say "  = 저장: $c"
    $wrote = $true
}
if (-not $wrote) { Say '  ! Claude 데스크톱 앱 설정 폴더를 찾지 못했습니다. Claude 데스크톱 앱을 먼저 설치·로그인해 주세요.' }
if (Have 'npm') {
    Say '  - godot MCP 미리 받아두는 중...'
    npm cache add '@coding-solo/godot-mcp' 2>&1 | Out-Null
    Say '  - ollama MCP 미리 받아두는 중...'
    npm cache add 'ollama-mcp' 2>&1 | Out-Null
}

# 5) 프로젝트 가져오기 (이미지·소리 캐시를 이 컴퓨터에 맞게 새로 만듦 → 실행 시 경고 줄어듦)
Say '[5/5] 프로젝트 가져오기(import)'
if ($godotExe -and (Test-Path (Join-Path $proj 'project.godot'))) {
    Say '  - 몇 분 걸릴 수 있어요...'
    & $godotExe --headless --path $proj --import 2>&1 | Out-Null
    Say '  = 완료'
} else {
    Say '  ! Godot 또는 project.godot 을 찾지 못해 건너뜀'
}

$logPath = Join-Path $proj 'setup_this_pc_결과.txt'
if (-not (Test-Path $proj)) { $logPath = Join-Path $env:TEMP 'setup_this_pc_결과.txt' }
[IO.File]::WriteAllLines($logPath, $log, (New-Object System.Text.UTF8Encoding($true)))
Write-Host ''
Write-Host '=== 끝났습니다 ===' -ForegroundColor Green
Write-Host 'Claude 데스크톱 앱을 완전히 종료(트레이 아이콘에서 Quit)했다가 다시 켜 주세요.'
Write-Host "그다음 Claude 앱 대화창의 + 버튼 → '폴더 추가'에서 이 폴더를 연결해 주세요: $proj" -ForegroundColor Yellow
Write-Host "결과 기록: $logPath"
