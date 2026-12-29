# AI팀 오피스 도구 — 파이썬 없이 Word·Excel·PowerPoint 를 읽고 만든다.
#   office.ps1 text <docx|doc|rtf|html|pptx|ppt>  <출력.txt>
#   office.ps1 csv  <xlsx|xls|xlsm>                <출력 폴더>      (시트마다 <파일명>__<시트>.csv)
#   office.ps1 pdf  <docx|html|xlsx|csv|pptx ...>   <출력.pdf> [쪽 범위 예: 1-10]   (화면 확인용 — Read 도구로 연다)
#   office.ps1 docx <html|htm|txt>                  <출력.docx>
#   office.ps1 xlsx <html|htm|csv | 폴더>           <출력.xlsx>      (폴더면 안의 html · csv 를 이름 순서대로 시트마다 하나씩)
#   office.ps1 info <xlsx|docx>                     <출력.md>        (서식 요약 — 글꼴 · 색 · 열 너비 · 표시 형식 · 쪽 설정)
#   office.ps1 png  <svg|html>                      <출력.png>       (엣지로 그림 만들기 — 한글 MCP 의 render_hwp_page SVG 를 눈으로 볼 때)
# 한글(hwp · hwpx)은 이 도구가 아니라 한글 MCP(도구 이름 mcp__hwp__…)로 읽고 채운다.
# 원칙: 입력은 항상 읽기 전용으로 연다. 사용자가 이미 켜 둔 PowerPoint 는 절대 종료하지 않는다.
param(
  [Parameter(Mandatory = $true, Position = 0)][ValidateSet('text', 'csv', 'pdf', 'docx', 'xlsx', 'info', 'png')][string]$Action,
  [Parameter(Mandatory = $true, Position = 1)][string]$In,
  [Parameter(Mandatory = $true, Position = 2)][string]$Out,
  [Parameter(Position = 3)][string]$Pages
)
$ErrorActionPreference = 'Stop'
try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch {}
$M = [Type]::Missing
$NOPW = '__ai_team_no_password__'   # 암호 걸린 파일이면 입력 창 대신 오류가 나게 한다

function Resolve-Full([string]$p) { $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($p) }
function Fail([string]$msg) { Write-Output "ERROR: $msg"; exit 1 }

$In = Resolve-Full $In
$Out = Resolve-Full $Out
$ext = [IO.Path]::GetExtension($In).ToLower()
if ($ext -in '.hwp', '.hwpx') { Fail '한글 파일은 한글 MCP 도구로 다루세요: 읽기 mcp__hwp__read_hwp · convert_hwp_markdown, 화면 mcp__hwp__render_hwp_page → 이 도구의 png. 한글 MCP 가 없으면 한글에서 docx · pdf 로 저장한 파일을 받으세요.' }
if (-not (Test-Path -LiteralPath $In)) { Fail "입력 파일이 없습니다: $In" }
if ($Action -ne 'csv') { $dir = Split-Path $Out -Parent; if ($dir) { New-Item -ItemType Directory -Force $dir | Out-Null } }

$wordExt = '.docx', '.doc', '.docm', '.rtf', '.odt', '.html', '.htm', '.txt', '.md'
$excelExt = '.xlsx', '.xls', '.xlsm', '.csv'
$pptExt = '.pptx', '.ppt', '.pptm'

# ───────── 프로그램 열고 닫기 ─────────
function Open-App([string]$prog) {
  $proc = @{ Word = 'WINWORD'; Excel = 'EXCEL'; PowerPoint = 'POWERPNT' }[$prog]
  $was = [bool](Get-Process $proc -ErrorAction SilentlyContinue)
  $app = New-Object -ComObject "$prog.Application"
  $alerts = $null
  try { $alerts = $app.DisplayAlerts; $app.DisplayAlerts = $(if ($prog -eq 'Excel') { $false } else { 0 }) } catch {}
  if ($prog -eq 'Excel') { try { $app.ScreenUpdating = $false; $app.AskToUpdateLinks = $false } catch {} }
  return @{ app = $app; prog = $prog; was = $was; alerts = $alerts }
}
function Close-App($o) {
  $app = $o.app
  try {
    if ($null -ne $o.alerts) { $app.DisplayAlerts = $o.alerts }
    $count = switch ($o.prog) { 'Word' { $app.Documents.Count } 'Excel' { $app.Workbooks.Count } 'PowerPoint' { $app.Presentations.Count } }
    # 우리가 연 문서만 닫는다. 프로그램 종료는 남은 문서가 없을 때만,
    # PowerPoint 는 한 프로세스를 같이 쓰므로 원래 켜져 있었으면 절대 종료하지 않는다.
    if ($count -eq 0 -and ($o.prog -ne 'PowerPoint' -or -not $o.was)) { $app.Quit() }
  } catch {}
  try { [void][Runtime.InteropServices.Marshal]::ReleaseComObject($app) } catch {}
  [GC]::Collect(); [GC]::WaitForPendingFinalizers()
}

function Open-WordDoc($app, [string]$path) {
  # Open(FileName, ConfirmConversions, ReadOnly, AddToRecent, PasswordDocument, PasswordTemplate, Revert,
  #      WritePasswordDocument, WritePasswordTemplate, Format, Encoding)
  $enc = if ([IO.Path]::GetExtension($path).ToLower() -in '.html', '.htm', '.txt', '.md') { 65001 } else { $M }
  return $app.Documents.Open($path, $false, $true, $false, $NOPW, $M, $M, $M, $M, $M, $enc)
}
function Open-ExcelBook($app, [string]$path) {
  if ([IO.Path]::GetExtension($path).ToLower() -eq '.csv') {
    # OpenText(FileName, Origin=UTF-8, StartRow, DataType=구분, TextQualifier=큰따옴표, Consecutive, Tab, Semicolon, Comma)
    $app.Workbooks.OpenText($path, 65001, 1, 1, 1, $false, $false, $false, $true)
    return $app.ActiveWorkbook
  }
  # Open(FileName, UpdateLinks=0, ReadOnly, Format, Password)
  return $app.Workbooks.Open($path, 0, $true, $M, $NOPW)
}
function Open-Pres($app, [string]$path) {
  # Open(FileName, ReadOnly, Untitled, WithWindow)
  return $app.Presentations.Open($path, -1, 0, 0)
}

# ───────── 동작 ─────────
function Do-Text {
  if ($ext -in $pptExt) {
    $o = Open-App 'PowerPoint'
    try {
      $p = Open-Pres $o.app $In
      $sb = New-Object Text.StringBuilder
      foreach ($s in $p.Slides) {
        [void]$sb.AppendLine("=== 슬라이드 $($s.SlideIndex) ===")
        foreach ($sh in $s.Shapes) {
          if ($sh.HasTextFrame -and $sh.TextFrame.HasText) { [void]$sb.AppendLine(($sh.TextFrame.TextRange.Text -replace "`r", "`r`n")) }
          if ($sh.HasTable) {
            $t = $sh.Table
            for ($r = 1; $r -le $t.Rows.Count; $r++) {
              $cells = for ($c = 1; $c -le $t.Columns.Count; $c++) { $t.Cell($r, $c).Shape.TextFrame.TextRange.Text }
              [void]$sb.AppendLine('| ' + ($cells -join ' | ') + ' |')
            }
          }
        }
      }
      $p.Close()
      [IO.File]::WriteAllText($Out, $sb.ToString(), (New-Object Text.UTF8Encoding $false))
    } finally { Close-App $o }
    return
  }
  if ($ext -in $excelExt) { Fail 'Excel 파일은 text 대신 csv 동작을 쓰세요.' }
  if ($ext -eq '.pdf') { Fail 'pdf 는 Read 도구로 직접 여세요(페이지 지정 가능).' }
  if ($ext -notin $wordExt) { Fail "지원하지 않는 형식입니다: $ext" }
  $o = Open-App 'Word'
  try {
    $d = Open-WordDoc $o.app $In
    $t = $d.Content.Text
    $d.Close(0)
    $t = $t -replace "`r`a", "`t"            # 표 칸 끝 → 탭
    $t = $t -replace [char]11, "`n"          # 줄바꿈(Shift+Enter)
    $t = $t -replace [char]12, "`n--- 쪽 나눔 ---`n"
    $t = $t -replace "`r", "`r`n"
    [IO.File]::WriteAllText($Out, $t, (New-Object Text.UTF8Encoding $false))
  } finally { Close-App $o }
}

function Do-Csv {
  if ($ext -notin $excelExt) { Fail "csv 동작은 Excel 파일만 됩니다: $ext" }
  New-Item -ItemType Directory -Force $Out | Out-Null
  $base = [IO.Path]::GetFileNameWithoutExtension($In)
  $o = Open-App 'Excel'
  try {
    $wb = Open-ExcelBook $o.app $In
    $made = @()
    foreach ($ws in @($wb.Worksheets)) {
      $safe = ($ws.Name -replace '[\\/:*?"<>|]', '_')
      # [string] 필수 — Join-Path 결과(PSObject)를 그대로 넘기면 CSV UTF-8 저장에서 Excel 호출이 멈춘다
      $path = [string](Join-Path $Out "${base}__${safe}.csv")
      $ws.Copy()                              # 시트 하나짜리 새 통합 문서
      $nb = $o.app.ActiveWorkbook
      $nb.SaveAs($path, 62)                   # xlCSVUTF8 — 화면에 보이는 값 그대로
      $nb.Close($false)
      $used = $ws.UsedRange
      $made += "$path  ($($used.Rows.Count)행 × $($used.Columns.Count)열)"
    }
    $wb.Close($false)
    $made | ForEach-Object { Write-Output $_ }
  } finally { Close-App $o }
}

function Do-Pdf {
  # 쪽 범위: Read 도구가 한 번에 여는 pdf 는 10쪽 이하가 안전하다. 긴 문서는 1-10, 11-20 … 으로 나눠 만든다.
  $from = $null; $to = $null
  if ($Pages) {
    if ($Pages -notmatch '^\s*(\d+)\s*-\s*(\d+)\s*$') { Fail "쪽 범위는 1-10 형식으로 주세요: $Pages" }
    $from = [int]$Matches[1]; $to = [int]$Matches[2]
  }
  if ($ext -in $wordExt) {
    $o = Open-App 'Word'
    try {
      $d = Open-WordDoc $o.app $In
      $total = $d.ComputeStatistics(2)
      if ($from) { $d.ExportAsFixedFormat($Out, 17, $false, 0, 3, $from, [Math]::Min($to, $total)) }   # wdExportFromTo
      else { $d.ExportAsFixedFormat($Out, 17) }
      $d.Close(0)
      Write-Output "문서 전체 $($total)쪽$(if ($total -gt 10 -and -not $from) { ' — 10쪽이 넘습니다. Read 로 열려면 쪽 범위를 나눠 다시 만드세요' })"
    } finally { Close-App $o }
  } elseif ($ext -in $excelExt) {
    $o = Open-App 'Excel'
    try {
      $wb = Open-ExcelBook $o.app $In
      try { $o.app.PrintCommunication = $false } catch {}
      foreach ($ws in @($wb.Worksheets)) {     # 화면 확인용: 시트 폭을 한 쪽에 맞춘다 (저장하지 않음)
        try { $ws.PageSetup.Zoom = $false; $ws.PageSetup.FitToPagesWide = 1; $ws.PageSetup.FitToPagesTall = $false } catch {}
      }
      try { $o.app.PrintCommunication = $true } catch {}
      if ($from) { $wb.ExportAsFixedFormat(0, $Out, 0, $true, $false, $from, $to) } else { $wb.ExportAsFixedFormat(0, $Out) }
      $wb.Close($false)
    } finally { Close-App $o }
  } elseif ($ext -in $pptExt) {
    $o = Open-App 'PowerPoint'
    try { $p = Open-Pres $o.app $In; $p.SaveAs($Out, 32); $p.Close() } finally { Close-App $o }
  } else { Fail "지원하지 않는 형식입니다: $ext" }
}

function Do-Docx {
  if ($ext -notin '.html', '.htm', '.txt', '.md') { Fail 'docx 동작은 html · txt 를 Word 문서로 바꿉니다.' }
  $o = Open-App 'Word'
  try {
    $d = Open-WordDoc $o.app $In
    $ownPage = ($ext -in '.html', '.htm') -and ([IO.File]::ReadAllText($In) -match '@page')
    if (-not $ownPage) { try { $d.PageSetup.PaperSize = 7 } catch {} }   # 쪽 크기를 따로 주지 않았으면 A4
    try {                                                       # "제1조"가 "제 1 조"로 벌어져 보이지 않게
      $d.Content.ParagraphFormat.AddSpaceBetweenFarEastAndDigit = 0
      $d.Content.ParagraphFormat.AddSpaceBetweenFarEastAndAlpha = 0
    } catch {}
    try { $d.ActiveWindow.View.Type = 3 } catch {}              # 인쇄 모양으로 저장
    $d.SaveAs2($Out, 16)                                        # wdFormatXMLDocument
    $d.Close(0)
  } finally { Close-App $o }
}

function Convert-CsvToHtml([string]$csv, [string]$html) {
  # Excel 이 csv 를 직접 열면 004120 → 4120 처럼 앞자리 0 이 사라진다.
  # html 표로 바꾸면서 0 으로 시작하는 값(ID · 제조번호 · 전화)은 텍스트 서식으로 고정한다.
  Add-Type -AssemblyName Microsoft.VisualBasic
  $p = New-Object Microsoft.VisualBasic.FileIO.TextFieldParser($csv, [Text.Encoding]::UTF8)
  $p.TextFieldType = 'Delimited'; $p.SetDelimiters(','); $p.HasFieldsEnclosedInQuotes = $true
  $sb = New-Object Text.StringBuilder
  [void]$sb.Append('<html><head><meta charset="utf-8"><style>td,th{font-family:"맑은 고딕";font-size:10pt;border:.5pt solid #BFBFBF}th{background:#DCE6F1;font-weight:bold}</style></head><body><table>')
  $first = $true
  while (-not $p.EndOfData) {
    $cells = $p.ReadFields()
    [void]$sb.Append('<tr>')
    foreach ($c in $cells) {
      $v = [Net.WebUtility]::HtmlEncode($c)
      if ($first) { [void]$sb.Append("<th>$v</th>") }
      elseif ($c -match '^0\d') { [void]$sb.Append("<td style=`"mso-number-format:'\@'`">$v</td>") }
      else { [void]$sb.Append("<td>$v</td>") }
    }
    [void]$sb.Append('</tr>'); $first = $false
  }
  $p.Close()
  [void]$sb.Append('</table></body></html>')
  [IO.File]::WriteAllText($html, $sb.ToString(), (New-Object Text.UTF8Encoding $false))
}

function Sheet-Name([string]$base) {
  # 파일 이름 → 시트 이름. 앞의 순서 번호(1_ · 01- · 2.)는 뗀다: 1_요약.html → 요약
  $n = ($base -replace '^\d+[_\-. ]+', '') -replace '[\\/:*?\[\]]', '_'
  if (-not $n) { $n = $base }
  return $n.Substring(0, [Math]::Min(31, $n.Length))
}

function Open-SheetSource($app, [System.IO.FileInfo]$f, [ref]$tmp) {
  # html 은 그대로, csv 는 앞자리 0 을 지키는 html 로 바꿔서 연다. 열 너비(<col>)를 준 html 은 자동 맞춤하지 않는다.
  $src = [string]$f.FullName
  if ($f.Extension -eq '.csv') {
    $src = [string](Join-Path $env:TEMP ("ai_team_" + [guid]::NewGuid().ToString('N') + '.html'))
    Convert-CsvToHtml $f.FullName $src
    $tmp.Value += $src
  }
  $keepWidth = ([IO.File]::ReadAllText($src) -match '<col[\s>]')
  $wb = Open-ExcelBook $app $src
  $ws = $wb.Worksheets.Item(1)
  if (-not $keepWidth) { try { [void]$ws.UsedRange.Columns.AutoFit() } catch {} }
  return $wb
}

function Do-Xlsx {
  $isDir = Test-Path -LiteralPath $In -PathType Container
  if ($isDir) {
    $files = @(Get-ChildItem -LiteralPath $In -File | Where-Object { $_.Extension.ToLower() -in '.html', '.htm', '.csv' } | Sort-Object Name)
    if (-not $files) { Fail "폴더에 html · csv 파일이 없습니다: $In" }
  } else {
    if ($ext -notin '.html', '.htm', '.csv') { Fail 'xlsx 동작은 html · csv(또는 그 파일들이 든 폴더)를 Excel 문서로 바꿉니다.' }
    $files = @(Get-Item -LiteralPath $In)
  }
  $tmp = @()
  $o = Open-App 'Excel'
  try {
    $target = $null
    foreach ($f in $files) {
      $wb = Open-SheetSource $o.app $f ([ref]$tmp)
      $ws = $wb.Worksheets.Item(1)
      if ($null -eq $target) { $ws.Copy(); $target = $o.app.ActiveWorkbook }
      else { $ws.Copy($M, $target.Worksheets.Item($target.Worksheets.Count)) }
      $target.Worksheets.Item($target.Worksheets.Count).Name = (Sheet-Name $f.BaseName)
      $wb.Close($false)
    }
    try { $target.Worksheets.Item(1).Activate() } catch {}
    $target.SaveAs($Out, 51)                                    # xlOpenXMLWorkbook
    $target.Close($false)
    Write-Output ("시트 {0}개: {1}" -f $files.Count, (($files | ForEach-Object { Sheet-Name $_.BaseName }) -join ', '))
  } finally {
    Close-App $o
    foreach ($t in $tmp) { Remove-Item -LiteralPath $t -ErrorAction SilentlyContinue }
  }
}

function Color-Hex($c) {
  # Excel · Word 의 BGR 정수 색 → #RRGGBB (자동 · 없음은 빈 문자열)
  if ($null -eq $c) { return '' }
  $c = [int64]$c
  if ($c -lt 0 -or $c -gt 16777215) { return '' }
  return ('#{0:X2}{1:X2}{2:X2}' -f ($c -band 0xFF), (($c -shr 8) -band 0xFF), (($c -shr 16) -band 0xFF))
}

function Do-Info {
  # 서식 요약 — "같은 양식으로" 만들 때 필요한 것만 (글꼴 · 색 · 열 너비 · 표시 형식 · 쪽 설정)
  # 서식이 같은 행이 이어지면 접어서 한 줄로 적는다.
  $sb = New-Object Text.StringBuilder
  if ($ext -in '.xlsx', '.xls', '.xlsm') {
    $o = Open-App 'Excel'
    try {
      $wb = Open-ExcelBook $o.app $In
      [void]$sb.AppendLine("# 서식 요약 — $([IO.Path]::GetFileName($In))")
      foreach ($ws in @($wb.Worksheets)) {
        $ur = $ws.UsedRange
        $r0 = [int]$ur.Row; $c0 = [int]$ur.Column; $nr = [int]$ur.Rows.Count; $nc = [int]$ur.Columns.Count
        [void]$sb.AppendLine("`n## 시트: $($ws.Name)  (사용 범위 $($ur.Address($false, $false)), $($nr)행 × $($nc)열)")
        $widths = for ($c = $c0; $c -lt $c0 + $nc; $c++) { '{0}={1:0.#}' -f ($ws.Cells(1, $c).Address($false, $false) -replace '\d', ''), $ws.Columns($c).ColumnWidth }
        [void]$sb.AppendLine("- 열 너비: " + ($widths -join ', '))
        try { if ($ur.MergeCells -ne $false) { [void]$sb.AppendLine("- 병합 셀 있음") } } catch {}
        [void]$sb.AppendLine("- 셀 서식 (값이 있는 셀만, 최대 30행):")
        $lastSig = $null; $runFrom = 0; $runTo = 0
        $flush = { if ($runTo -gt $runFrom) { [void]$sb.AppendLine("  - $($runFrom)~$($runTo)행: 위 행과 같은 서식") } elseif ($runTo -eq $runFrom -and $runTo -gt 0) { [void]$sb.AppendLine("  - $($runTo)행: 위 행과 같은 서식") } }
        for ($r = $r0; $r -lt $r0 + [Math]::Min($nr, 30); $r++) {
          $cells = @(); $sigs = @()
          for ($c = $c0; $c -lt $c0 + $nc; $c++) {
            $cell = $ws.Cells($r, $c)
            if ([string]::IsNullOrEmpty([string]$cell.Text)) { continue }
            $f = $cell.Font
            $bits = @("$($f.Name) $($f.Size)pt")
            if ($f.Bold) { $bits += '굵게' }
            $fc = Color-Hex $f.Color; if ($fc -and $fc -ne '#000000') { $bits += "글자 $fc" }
            if ($cell.Interior.ColorIndex -ne -4142) { $bits += "배경 $(Color-Hex $cell.Interior.Color)" }
            if ([string]$cell.NumberFormat -notmatch '^(General|G/표준)$') { $bits += "형식 '$($cell.NumberFormat)'" }
            if ($null -ne $cell.Borders.LineStyle -and $cell.Borders.LineStyle -ne -4142) { $bits += '테두리' }
            $col = $cell.Address($false, $false) -replace '\d', ''
            $txt = [string]$cell.Text; if ($txt.Length -gt 18) { $txt = $txt.Substring(0, 18) + '…' }
            $cells += "$col「$txt」 " + ($bits -join ' · ')
            $sigs += "$col " + ($bits -join ' · ')
          }
          if (-not $cells) { continue }
          $sig = $sigs -join '|'
          if ($sig -eq $lastSig) { if ($runTo -eq 0) { $runFrom = $r } ; $runTo = $r; continue }
          & $flush; $runFrom = 0; $runTo = 0
          [void]$sb.AppendLine("  - $($r)행: " + ($cells -join ' | '))
          $lastSig = $sig
        }
        & $flush
        if ($nr -gt 30) { [void]$sb.AppendLine("  - (이하 $($nr - 30)행 생략)") }
      }
      $wb.Close($false)
    } finally { Close-App $o }
  } elseif ($ext -in $wordExt) {
    $o = Open-App 'Word'
    try {
      $d = Open-WordDoc $o.app $In
      $ps = $d.PageSetup
      [void]$sb.AppendLine("# 서식 요약 — $([IO.Path]::GetFileName($In))")
      [void]$sb.AppendLine(('- 쪽: {0:0}×{1:0}mm, 여백 위{2:0} 아래{3:0} 왼{4:0} 오른{5:0}mm, {6}쪽' -f ($ps.PageWidth / 2.835), ($ps.PageHeight / 2.835), ($ps.TopMargin / 2.835), ($ps.BottomMargin / 2.835), ($ps.LeftMargin / 2.835), ($ps.RightMargin / 2.835), $d.ComputeStatistics(2)))
      [void]$sb.AppendLine("- 표 $($d.Tables.Count)개, 문단 $($d.Paragraphs.Count)개")
      $seen = [ordered]@{}
      $i = 0
      foreach ($p in $d.Paragraphs) {
        if ($i++ -ge 150) { break }
        $t = $p.Range.Text.Trim(); if (-not $t) { continue }
        $f = $p.Range.Font
        $fname = @($f.NameFarEast, $f.Name) | Where-Object { $_ } | Select-Object -Unique
        $key = "$($p.Style.NameLocal) | $($fname -join '/') $($f.Size)pt$(if ($f.Bold -eq -1) { ' 굵게' }) | 정렬 $($p.Alignment) | 줄간격 $($p.LineSpacing)pt"
        if (-not $seen.Contains($key)) { $seen[$key] = $(if ($t.Length -gt 24) { $t.Substring(0, 24) + '…' } else { $t }) }
      }
      [void]$sb.AppendLine("- 문단 서식 종류 (스타일 | 글꼴 | 정렬 0왼 1가운데 2오른 3양쪽 | 줄간격 — 첫 예시):")
      foreach ($k in $seen.Keys) { [void]$sb.AppendLine("  - $k — 「$($seen[$k])」") }
      $h = $d.Sections(1).Headers(1).Range.Text.Trim(); $ft = $d.Sections(1).Footers(1).Range.Text.Trim()
      if ($h) { [void]$sb.AppendLine("- 머리글: $h") }
      if ($ft) { [void]$sb.AppendLine("- 바닥글: $ft") }
      $d.Close(0)
    } finally { Close-App $o }
  } else { Fail "info 동작은 xlsx · docx 만 됩니다: $ext" }
  [IO.File]::WriteAllText($Out, $sb.ToString(), (New-Object Text.UTF8Encoding $false))
}

function Do-Png {
  # svg · html → png. 사용자의 엣지 프로필과 섞이지 않게 임시 프로필로 띄운다.
  if ($ext -notin '.svg', '.html', '.htm') { Fail "png 동작은 svg · html 만 됩니다: $ext" }
  $edge = @("${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe", "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe") |
    Where-Object { Test-Path $_ } | Select-Object -First 1
  if (-not $edge) { Fail '엣지(msedge.exe)를 찾지 못했습니다.' }
  $prof = [string](Join-Path $env:TEMP 'ai_team_edge_profile')
  if (Test-Path -LiteralPath $Out) { Remove-Item -LiteralPath $Out -Force }
  $url = 'file:///' + ($In -replace '\\', '/')
  $edgeArgs = "--headless=new --disable-gpu --hide-scrollbars --no-first-run --user-data-dir=`"$prof`" --window-size=820,1160 --screenshot=`"$Out`" `"$url`""
  $p = Start-Process $edge -ArgumentList $edgeArgs -PassThru -WindowStyle Hidden
  if (-not $p.WaitForExit(45000)) { try { Stop-Process -Id $p.Id -Force } catch {}; Fail '엣지 그림 만들기가 45초 안에 끝나지 않았습니다.' }
  if (-not (Test-Path -LiteralPath $Out)) { Fail '그림 파일이 만들어지지 않았습니다.' }
}

try {
  switch ($Action) { 'text' { Do-Text } 'csv' { Do-Csv } 'pdf' { Do-Pdf } 'docx' { Do-Docx } 'xlsx' { Do-Xlsx } 'info' { Do-Info } 'png' { Do-Png } }
  Write-Output "OK $Action → $Out"
} catch {
  $m = $_.Exception.Message
  if ($m -match 'password|암호') { Fail "암호가 걸린 파일입니다: $In" }
  Fail $m
}
