# 클로드 올인원 스타터 설치 스크립트 (Windows PowerShell 5.1 이상)
# 보통은 "설치하기.bat" 을 더블클릭하면 설치 창(gui.ps1)이 이 파일을 뒤에서 실행합니다.
#   -SkillsOnly : 프로그램은 건너뛰고 스킬만 설치
#   -DryRun     : 아무것도 바꾸지 않고 할 일만 보여 줌
#   -NoPause    : 시작 확인과 끝의 Enter 대기를 생략
#   -Only       : 쉼표로 적은 것만 설치 (예: git,eli5)
#   -EventFile, -CancelFile : 설치 창이 진행 상황을 받고 중단을 알릴 때 쓰는 파일
# 종료 코드: 0 = 모두 끝남, 10 = 일부 실패(화면에 안내함), 그 밖 = 스크립트가 제대로 시작하지 못함
param([switch]$SkillsOnly, [switch]$DryRun, [switch]$NoPause, [string]$Only, [string]$EventFile, [string]$CancelFile)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch {}

$root      = Split-Path -Parent $PSScriptRoot
$stamp     = Get-Date -Format 'yyyyMMdd-HHmmss'
$skillSrc  = Join-Path $root 'skills'
$skillDst  = Join-Path $env:USERPROFILE '.claude\skills'
$backupDir = Join-Path $env:USERPROFILE ".claude\skills-backup\$stamp"
$logFile   = Join-Path $env:TEMP "claude-starter-$stamp.log"
$problems  = New-Object System.Collections.ArrayList

# 창을 켜 둔 채 직접 설치한 프로그램도 찾을 수 있게 지금의 PATH 를 덧붙인다.
$env:Path += ';' + [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')

function Say([string]$text, [string]$color = 'Gray') { Write-Host $text -ForegroundColor $color }

# 설치 창에 진행 상황을 한 줄짜리 JSON 으로 알린다. 창 없이 실행하면 아무 일도 하지 않는다.
function Emit([string]$type, [string]$id = '', [string]$state = '', [string]$msg = '') {
    if (-not $EventFile) { return }
    $line = @{ type = $type; id = $id; state = $state; msg = $msg } | ConvertTo-Json -Compress
    [IO.File]::AppendAllText($EventFile, $line + "`n", (New-Object Text.UTF8Encoding($false)))
}
function Test-Cancel { return [bool]($CancelFile -and (Test-Path -LiteralPath $CancelFile)) }

function Get-WingetPath {
    $cmd = Get-Command winget.exe -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    return $null
}

# 이미 깔려 있는지 확인. winget 기록을 먼저 보고, 없으면 실제 실행 파일을 찾는다.
function Test-Program($p, $winget) {
    if ($winget) {
        & $winget list --id $p.id -e --source winget --accept-source-agreements --disable-interactivity *> $null
        if ($LASTEXITCODE -eq 0) { return $true }
    }
    switch ($p.key) {
        'claude' {
            return [bool](Get-AppxPackage -Name '*Claude*' -ErrorAction SilentlyContinue |
                Where-Object { $_.Publisher -match 'Anthropic' })
        }
        'python' {
            # WindowsApps 의 python.exe 는 스토어로 보내는 껍데기일 수 있어 py 실행기로 버전을 확인한다.
            $py = Get-Command py.exe -ErrorAction SilentlyContinue
            if (-not $py) { return $false }
            & $py.Source -3.14 -c 'pass' *> $null
            return ($LASTEXITCODE -eq 0)
        }
        default { return [bool](Get-Command "$($p.key).exe" -ErrorAction SilentlyContinue) }
    }
}

function Install-Programs($programs) {
    Say ''
    Say "[1/2] 프로그램 $(@($programs).Count)개" 'Cyan'
    $winget = Get-WingetPath
    foreach ($p in $programs) {
        if (Test-Cancel) { return }
        $ErrorActionPreference = 'Continue'   # 외부 프로그램의 경고 출력에 멈추지 않게
        if (Test-Program $p $winget) { Say "  [있음] $($p.name)" 'DarkGray'; Emit item $p.key have; continue }
        if ($DryRun) { Say "  [예정] $($p.name) 설치" 'Yellow'; Emit item $p.key plan; continue }
        if (-not $winget) {
            Say "  [직접] $($p.name) : $($p.url)" 'Yellow'
            [void]$problems.Add("$($p.name) - 이 PC에 winget 이 없습니다. 직접 받기: $($p.url)")
            Emit item $p.key manual '이 PC에는 자동 설치 도구(winget)가 없어요. 목록의 [직접 받기]를 눌러 설치해 주세요.'
            continue
        }
        Say "  [설치] $($p.name) ... 몇 분 동안 화면이 멈춘 것처럼 보여도 창을 닫지 마세요. 허용할지 묻는 창이 뜨면 [예]를 누르세요." 'White'
        Emit item $p.key working
        & $winget install --id $p.id -e --source winget --silent --accept-package-agreements --accept-source-agreements --disable-interactivity | Out-Host
        $code = $LASTEXITCODE
        if ($code -eq 0 -or (Test-Program $p $winget)) { Say "  [완료] $($p.name)" 'Green'; Emit item $p.key done }
        else {
            Say "  [실패] $($p.name) (코드 $code)" 'Red'
            [void]$problems.Add("$($p.name) - 설치 실패(코드 $code). 직접 받기: $($p.url)")
            Emit item $p.key fail "$($p.name) 설치에 실패했어요(코드 $code). 목록의 [직접 받기]를 눌러 설치해 주세요."
        }
    }
}

# 폴더 안의 모든 파일을 "상대경로|해시" 목록으로 바꿔 두 폴더가 같은지 비교한다.
function Get-Fingerprint([string]$dir) {
    $base = (Get-Item -LiteralPath $dir -Force).FullName.TrimEnd('\').Length + 1
    $lines = Get-ChildItem -LiteralPath $dir -Recurse -File -Force | ForEach-Object {
        $_.FullName.Substring($base) + '|' + (Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash
    }
    return (($lines | Sort-Object) -join "`n")
}

function Install-Skills($skills) {
    Say ''
    Say "[2/2] 스킬 $($skills.Count)개" 'Cyan'
    $count = @{ new = 0; same = 0; replaced = 0; failed = 0 }
    $group = ''
    foreach ($s in $skills) {
        if (Test-Cancel) { break }
        if ($s.group -ne $group) { $group = $s.group; Say "  - $group" 'White' }
        $src = Join-Path $skillSrc $s.name
        $dst = Join-Path $skillDst $s.name
        $old = Join-Path $backupDir $s.name
        $movedOld = $false
        $started  = $false
        try {
            if (-not (Test-Path -LiteralPath (Join-Path $src 'SKILL.md'))) { throw '설치 파일 안에 이 스킬이 없습니다. 압축을 다시 풀어 주세요.' }
            $want   = Get-Fingerprint $src
            $exists = Test-Path -LiteralPath $dst
            if ($exists -and (Get-Fingerprint $dst) -eq $want) {
                Say "    [있음] $($s.name)" 'DarkGray'; $count.same++; Emit item $s.name have; continue
            }
            if ($DryRun) {
                if ($exists) { Say "    [예정] $($s.name) (기존 것은 백업)" 'Yellow'; $count.replaced++; Emit item $s.name replace }
                else { Say "    [예정] $($s.name)" 'Yellow'; $count.new++; Emit item $s.name plan }
                continue
            }
            Emit item $s.name working
            if ($exists) {
                New-Item -ItemType Directory -Force -Path $backupDir | Out-Null
                # 폴더째 이름만 바꾼다. 쓰는 중인 파일이 있으면 일부만 옮겨지지 않고 통째로 실패한다.
                [IO.Directory]::Move($dst, $old)
                $movedOld = $true
            }
            New-Item -ItemType Directory -Force -Path $skillDst | Out-Null
            $started = $true
            Copy-Item -LiteralPath $src -Destination $dst -Recurse -Force
            if ((Get-Fingerprint $dst) -ne $want) { throw '복사한 파일이 원본과 다릅니다.' }
            if ($movedOld) { Say "    [교체] $($s.name) (기존 것은 백업)" 'Green'; $count.replaced++; Emit item $s.name replaced }
            else { Say "    [완료] $($s.name)" 'Green'; $count.new++; Emit item $s.name done }
        } catch {
            $err = $_.Exception.GetBaseException()
            $why = $err.Message
            if ($err -is [IO.IOException]) { $why = "다른 프로그램이 파일을 쓰고 있습니다. Claude 앱을 완전히 끄고 다시 실행해 주세요. ($why)" }
            # 우리가 만들다 만 폴더만 치우고, 옮겨 둔 기존 스킬을 제자리로 돌린다.
            try {
                if ($started -and (Test-Path -LiteralPath $dst)) { Remove-Item -LiteralPath $dst -Recurse -Force }
                if ($movedOld) { [IO.Directory]::Move($old, $dst) }
            } catch { $why += " / 되돌리기 실패, 기존 스킬 위치: $old" }
            Say "    [실패] $($s.name) : $why" 'Red'
            $count.failed++
            [void]$problems.Add("스킬 $($s.name) - $why")
            Emit item $s.name fail $why
        }
    }
    return $count
}

$exitCode = 0
$logging = $false
if (-not ($DryRun -and $EventFile)) {   # 설치 창이 켜질 때의 확인 작업은 기록 파일을 남기지 않는다
    try { Start-Transcript -Path $logFile | Out-Null; $logging = $true; Emit log $logFile } catch {}
}
try {
    $list = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'packages.json') -Raw -Encoding UTF8 | ConvertFrom-Json
    $programs = @($list.programs); $skills = @($list.skills)
    if ($Only) {
        $want = $Only -split ',' | ForEach-Object { $_.Trim() }
        $programs = @($programs | Where-Object { $_.key -in $want }); $skills = @($skills | Where-Object { $_.name -in $want })
    }

    Say ''
    Say '=== 클로드 올인원 스타터 ===' 'Cyan'
    if ($DryRun) { Say '미리보기입니다. 아무것도 바꾸지 않습니다.' 'Yellow' }
    if (-not $SkillsOnly) { Say '프로그램 : Claude 데스크톱 앱, Git, Node.js LTS, Python 3.14 (이미 있으면 건너뜀)' }
    Say "스킬     : $($skills.Count)개를 $skillDst 에 설치"
    Say '           이름이 겹치는 기존 스킬은 지우지 않고 skills-backup 폴더로 옮깁니다.'
    if (-not $SkillsOnly) { Say '계속하면 각 프로그램의 사용 약관에 동의하는 것으로 처리됩니다.' }
    if (-not $NoPause -and -not $DryRun) {
        [void](Read-Host "`n계속하려면 Enter, 그만두려면 창을 닫으세요")
    }

    if (-not $SkillsOnly -and $programs.Count) { Install-Programs $programs }
    $c = Install-Skills $skills

    Say ''
    Say '=== 결과 ===' 'Cyan'
    Say "스킬: 새로 설치 $($c.new), 교체 $($c.replaced), 이미 있음 $($c.same), 실패 $($c.failed)"
    if ((Test-Path -LiteralPath $backupDir) -and (Get-ChildItem -LiteralPath $backupDir -Force)) { Say "기존 스킬 백업: $backupDir" }
    if ($problems.Count) {
        $exitCode = 10
        Say ''
        Say '아래 항목은 끝나지 않았습니다. 해결한 뒤 설치하기.bat 을 다시 실행해도 됩니다.' 'Yellow'
        foreach ($x in $problems) { Say "  - $x" 'Yellow' }
    } elseif (-not $DryRun) {
        Say ''
        Say '모두 끝났습니다. Claude 앱이 켜져 있으면 완전히 껐다가 다시 켜고, Code 탭에서 시작하세요.' 'Green'
    }
} catch {
    $exitCode = 10
    Say "설치가 중단됐습니다: $($_.Exception.Message)" 'Red'
} finally {
    if ($logging) { try { Stop-Transcript | Out-Null } catch {} ; Say "설치 기록: $logFile" 'DarkGray' }
    Emit end
}
if (-not $NoPause) { [void](Read-Host "`nEnter 를 누르면 창이 닫힙니다") }
exit $exitCode
