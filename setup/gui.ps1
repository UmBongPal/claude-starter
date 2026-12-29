# 클로드 올인원 스타터 설치 창 (Windows PowerShell 5.1, WPF)
# 실제 설치는 같은 폴더의 install.ps1 을 숨은 창으로 실행해서 하고, 이 파일은 화면만 맡는다.
# 종료 코드: 0 = 창을 정상으로 닫음, 20 = 창을 열지 못함(설치하기.bat 이 글자 화면으로 이어서 진행)
#   -TestDir : 개발용. 자동으로 설치를 누르고 화면을 PNG 로 저장한 뒤 닫는다.
param([string]$TestDir)

$ErrorActionPreference = 'Stop'
$script:shown = $false
$work = Join-Path $env:TEMP ('claude-starter-ui-' + [guid]::NewGuid().ToString('N'))

try {
    Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase
    Add-Type -Namespace Starter -Name Native -MemberDefinition @'
[DllImport("kernel32.dll")] public static extern IntPtr GetConsoleWindow();
[DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int cmd);
'@
    New-Item -ItemType Directory -Force -Path $work | Out-Null
    $engine = Join-Path $PSScriptRoot 'install.ps1'
    $list   = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'packages.json') -Raw -Encoding UTF8 | ConvertFrom-Json
    $skillDst = Join-Path $env:USERPROFILE '.claude\skills'

    [xml]$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="클로드 올인원 스타터" Width="840" Height="790" MinWidth="700" MinHeight="460" WindowStartupLocation="CenterScreen"
        Background="#FAF9F5" Foreground="#23221F" FontFamily="Malgun Gothic, Segoe UI" FontSize="14" UseLayoutRounding="True">
  <Window.Resources>
    <Style TargetType="CheckBox"><Setter Property="Foreground" Value="#23221F"/></Style>
    <Style TargetType="Button">
      <Setter Property="Background" Value="#FFFFFF"/><Setter Property="Foreground" Value="#23221F"/>
      <Setter Property="BorderBrush" Value="#B9B5A9"/><Setter Property="Padding" Value="16,9"/><Setter Property="Margin" Value="8,0,0,0"/>
      <Setter Property="Template"><Setter.Value>
        <ControlTemplate TargetType="Button">
          <Border x:Name="b" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="1" CornerRadius="6" Padding="{TemplateBinding Padding}">
            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
          </Border>
          <ControlTemplate.Triggers>
            <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="Opacity" Value="0.85"/></Trigger>
            <Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="b" Property="BorderBrush" Value="#23221F"/><Setter TargetName="b" Property="BorderThickness" Value="2"/></Trigger>
            <Trigger Property="IsEnabled" Value="False"><Setter TargetName="b" Property="Opacity" Value="0.45"/></Trigger>
          </ControlTemplate.Triggers>
        </ControlTemplate>
      </Setter.Value></Setter>
    </Style>
  </Window.Resources>
  <DockPanel>
    <Border DockPanel.Dock="Top" Background="#23221F" Padding="28,18,28,20">
      <StackPanel>
        <TextBlock Text="클로드 올인원 스타터" Foreground="White" FontSize="24" FontWeight="Bold"/>
        <TextBlock x:Name="Sub" Foreground="#DAD6CB" Margin="0,6,0,0" TextWrapping="Wrap"
                   Text="Claude 앱과 쓸 만한 스킬을 한 번에 설치해요. 전부 골라 두었으니 오른쪽 아래 설치 버튼만 누르면 돼요."/>
      </StackPanel>
    </Border>
    <Border DockPanel.Dock="Bottom" Background="White" BorderBrush="#E3E0D6" BorderThickness="0,1,0,0" Padding="28,16,28,18">
      <StackPanel>
        <TextBlock x:Name="Status" FontWeight="Bold" FontSize="15" TextWrapping="Wrap" AutomationProperties.LiveSetting="Polite" Text="이 PC에 무엇이 있는지 확인하고 있어요..."/>
        <TextBlock x:Name="Hint" Foreground="#5F5C53" FontSize="13" Margin="0,4,0,0" TextWrapping="Wrap" Text="잠시만 기다려 주세요. 아직 아무것도 설치하지 않아요."/>
        <ProgressBar x:Name="Bar" Height="8" Margin="0,12,0,14" Foreground="#B4532F" Background="#ECE9DF" BorderThickness="0" Maximum="1" IsIndeterminate="True" AutomationProperties.Name="진행률"/>
        <DockPanel LastChildFill="False">
          <Button x:Name="BtnLog" DockPanel.Dock="Left" Margin="0" Content="설치 기록 보기" Visibility="Collapsed"/>
          <Button x:Name="BtnInstall" DockPanel.Dock="Right" Content="설치" FontWeight="Bold" MinWidth="120" Background="#B4532F" BorderBrush="#B4532F" Foreground="White" IsEnabled="False"/>
          <Button x:Name="BtnClaude" DockPanel.Dock="Right" Content="Claude 열기" FontWeight="Bold" MinWidth="120" Background="#B4532F" BorderBrush="#B4532F" Foreground="White" Visibility="Collapsed"/>
          <Button x:Name="BtnClose" DockPanel.Dock="Right" Content="닫기"/>
          <Button x:Name="BtnFolder" DockPanel.Dock="Right" Content="스킬 폴더 열기" Visibility="Collapsed"/>
        </DockPanel>
      </StackPanel>
    </Border>
    <ScrollViewer x:Name="Scroll" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled" Focusable="False">
      <StackPanel x:Name="Body" Margin="28,18,28,18"/>
    </ScrollViewer>
  </DockPanel>
</Window>
'@
    $win = [Windows.Markup.XamlReader]::Load((New-Object Xml.XmlNodeReader $xaml))
    $ui = @{}
    foreach ($n in 'Sub','Status','Hint','Bar','BtnLog','BtnInstall','BtnClaude','BtnClose','BtnFolder','Scroll','Body') { $ui[$n] = $win.FindName($n) }
    $area = [Windows.SystemParameters]::WorkArea
    $win.Height = [Math]::Min($win.Height, $area.Height); $win.Width = [Math]::Min($win.Width, $area.Width)

    function Brush([string]$hex) { return (New-Object Windows.Media.BrushConverter).ConvertFromString($hex) }
    $colors = @{ ok = (Brush '#2F6B3C'); warn = (Brush '#8A5A00'); bad = (Brush '#A6261D'); mute = (Brush '#5F5C53'); work = (Brush '#A04524'); line = (Brush '#E3E0D6') }

    function New-Text([string]$text, [double]$size = 14, [bool]$bold = $false) {
        $t = New-Object Windows.Controls.TextBlock
        $t.Text = $text; $t.FontSize = $size; $t.TextWrapping = 'Wrap'
        if ($bold) { $t.FontWeight = 'Bold' }
        return $t
    }

    # 한 줄: [체크상자 이름] [설명] [상태]
    $rows   = [ordered]@{}
    $groups = New-Object System.Collections.ArrayList
    function New-Row([string]$id, [string]$label, [string]$desc, [double]$nameWidth, $url) {
        $g = New-Object Windows.Controls.Grid
        $g.Margin = '0,5,0,5'
        foreach ($w in @($nameWidth, 0, 170)) {
            $c = New-Object Windows.Controls.ColumnDefinition
            if ($w -eq 0) { $c.Width = New-Object Windows.GridLength(1, 'Star') } else { $c.Width = New-Object Windows.GridLength($w) }
            $g.ColumnDefinitions.Add($c)
        }
        $cb = New-Object Windows.Controls.CheckBox
        $lab = New-Text $label; $cb.Content = $lab; $cb.IsChecked = $true; $cb.VerticalContentAlignment = 'Top'; $cb.Margin = '0,0,10,0'
        [Windows.Automation.AutomationProperties]::SetName($cb, $label)
        $cb.Add_Click({ Update-Selection })
        $d = New-Text $desc 13; $d.Foreground = $colors.mute
        $s = New-Text '' 13; $s.TextAlignment = 'Right'; $s.Margin = '12,0,0,0'; $s.Foreground = $colors.mute
        [Windows.Controls.Grid]::SetColumn($d, 1); [Windows.Controls.Grid]::SetColumn($s, 2)
        [void]$g.Children.Add($cb); [void]$g.Children.Add($d); [void]$g.Children.Add($s)
        $rows[$id] = @{ id = $id; name = $label; box = $cb; state = $s; code = ''; url = $url; msg = '' }
        return $g
    }

    # ---- 목록 만들기 ----
    $progDesc = @{
        claude = 'Claude와 대화하고 일을 맡기는 앱'
        git    = 'Claude Code가 파일의 바뀐 기록을 다룰 때 써요'
        node   = '웹페이지와 스킬 검색 같은 도구를 돌릴 때 써요'
        python = '자료 정리와 자동화에 써요'
    }
    [void]$ui.Body.Children.Add((New-Text '프로그램' 17 $true))
    foreach ($p in $list.programs) { [void]$ui.Body.Children.Add((New-Row $p.key $p.name $progDesc[$p.key] 200 $p.url)) }

    $head = New-Text "스킬 $($list.skills.Count)개" 17 $true; $head.Margin = '0,20,0,0'
    [void]$ui.Body.Children.Add($head)
    $note = New-Text '스킬은 Claude에게 일하는 방법을 알려 주는 설명서예요. 이름이 같은 기존 스킬은 지우지 않고 따로 백업해요.' 13
    $note.Foreground = $colors.mute; $note.Margin = '0,3,0,8'
    [void]$ui.Body.Children.Add($note)

    foreach ($grp in ($list.skills | Group-Object group)) {
        $wrap = New-Object Windows.Controls.Border
        $wrap.BorderBrush = $colors.line; $wrap.BorderThickness = '0,1,0,0'; $wrap.Padding = '0,7,0,7'
        $stack = New-Object Windows.Controls.StackPanel
        $bar = New-Object Windows.Controls.DockPanel
        $toggle = New-Object Windows.Controls.Button
        $toggle.Content = '목록 보기'; $toggle.FontSize = 13; $toggle.Padding = '10,4'
        [Windows.Automation.AutomationProperties]::SetName($toggle, "$($grp.Name) 목록 보기")
        [Windows.Controls.DockPanel]::SetDock($toggle, 'Right')
        $gs = New-Text '' 13; $gs.Foreground = $colors.mute; $gs.VerticalAlignment = 'Center'
        [Windows.Controls.DockPanel]::SetDock($gs, 'Right')
        $gb = New-Object Windows.Controls.CheckBox
        $gb.Content = (New-Text "$($grp.Name)  ($($grp.Count)개)" 14 $true); $gb.IsChecked = $true; $gb.VerticalAlignment = 'Center'
        [Windows.Automation.AutomationProperties]::SetName($gb, "$($grp.Name) 전체 $($grp.Count)개")
        [void]$bar.Children.Add($toggle); [void]$bar.Children.Add($gs); [void]$bar.Children.Add($gb)
        $inner = New-Object Windows.Controls.StackPanel
        $inner.Margin = '24,6,0,2'; $inner.Visibility = 'Collapsed'
        foreach ($s in $grp.Group) { [void]$inner.Children.Add((New-Row $s.name $s.name $s.desc 230 $null)) }
        [void]$stack.Children.Add($bar); [void]$stack.Children.Add($inner)
        $wrap.Child = $stack
        [void]$ui.Body.Children.Add($wrap)
        $info = @{ name = $grp.Name; box = $gb; state = $gs; ids = @($grp.Group | ForEach-Object { $_.name }); inner = $inner; toggle = $toggle }
        $toggle.Tag = $info; $gb.Tag = $info
        $toggle.Add_Click({ Set-Expanded $this.Tag ($this.Tag.inner.Visibility -ne 'Visible') })
        $gb.Add_Click({
            $open = @($this.Tag.ids | ForEach-Object { $rows[$_] } | Where-Object { $_.box.IsEnabled })
            $want = @($open | Where-Object { -not $_.box.IsChecked }).Count -gt 0
            foreach ($r in $open) { $r.box.IsChecked = $want }
            Update-Selection
        })
        [void]$groups.Add($info)
    }

    function Set-Expanded($info, [bool]$open) {
        if ($open) { $info.inner.Visibility = 'Visible'; $info.toggle.Content = '접기' } else { $info.inner.Visibility = 'Collapsed'; $info.toggle.Content = '목록 보기' }
        [Windows.Automation.AutomationProperties]::SetName($info.toggle, "$($info.name) $($info.toggle.Content)")
    }

    # ---- 상태 표시 ----
    $labels = @{
        have     = @('이미 있음', 'ok');            plan     = @('설치할 거예요', 'mute')
        replace  = @('다름. 백업 후 교체', 'warn'); working = @('설치 중...', 'work')
        done     = @('설치 완료', 'ok');            replaced = @('설치 완료 (기존 것 백업)', 'ok')
        fail     = @('설치 실패', 'bad');           manual   = @('직접 받아야 해요', 'warn')
    }
    $script:phase = 'scan'      # scan -> ready -> run -> end

    function Set-RowState([string]$id, [string]$code, [string]$msg) {
        $r = $rows[$id]; if (-not $r) { return }
        $r.code = $code; $r.msg = $msg
        $r.state.Text = $labels[$code][0]; $r.state.Foreground = $colors[$labels[$code][1]]
        if ($msg) { $r.state.ToolTip = $msg }
        if ($code -in 'have', 'done', 'replaced') { $r.box.IsEnabled = $false; $r.box.IsChecked = $true }
        if ($code -in 'fail', 'manual' -and $r.url -and $script:phase -ne 'scan') {
            $r.state.Inlines.Clear()
            $link = New-Object Windows.Documents.Hyperlink(New-Object Windows.Documents.Run("$($labels[$code][0]). 직접 받기"))
            $link.Tag = $r.url; $link.Foreground = $colors[$labels[$code][1]]
            $link.Add_Click({ Start-Process $this.Tag })
            $r.state.Inlines.Add($link)
        }
    }

    function Get-Selected { return @($rows.Values | Where-Object { $_.box.IsEnabled -and $_.box.IsChecked }) }

    function Update-Selection {
        foreach ($g in $groups) {
            $all  = @($g.ids | ForEach-Object { $rows[$_] })
            $open = @($all | Where-Object { $_.box.IsEnabled })
            $on   = @($open | Where-Object { $_.box.IsChecked })
            $ok   = @($all | Where-Object { $_.code -in 'have', 'done', 'replaced' }).Count
            $bad  = @($all | Where-Object { $_.code -eq 'fail' }).Count
            $diff = @($all | Where-Object { $_.code -eq 'replace' }).Count
            if ($script:phase -ne 'run') {
                $g.box.IsEnabled = $open.Count -gt 0
                if ($open.Count -eq 0) { $g.box.IsChecked = $true } elseif ($on.Count -eq 0) { $g.box.IsChecked = $false } elseif ($on.Count -eq $open.Count) { $g.box.IsChecked = $true } else { $g.box.IsChecked = $null }
            }
            if ($script:phase -in 'run', 'end') {
                $g.state.Text = "$ok/$($all.Count) 완료"; $g.state.Foreground = $colors.mute
                if ($ok -eq $all.Count) { $g.state.Foreground = $colors.ok }
                if ($bad) { $g.state.Text += ", 실패 $bad"; $g.state.Foreground = $colors.bad }
            } else {
                $g.state.Foreground = $colors.mute
                if ($script:phase -eq 'scan') { $g.state.Text = '' }
                elseif ($ok -eq $all.Count) { $g.state.Text = '모두 있음'; $g.state.Foreground = $colors.ok }
                else {
                    $g.state.Text = "$($on.Count)개 선택"
                    if ($ok) { $g.state.Text += ", $ok`개 있음" }
                    if ($diff) { $g.state.Text += ", $diff`개 교체" }
                }
            }
        }
        if ($script:phase -eq 'end') { $ui.BtnInstall.IsEnabled = @(Get-Selected).Count -gt 0 }
        if ($script:phase -eq 'ready') {
            $n = @(Get-Selected).Count
            $ui.BtnInstall.IsEnabled = $n -gt 0
            if ($n) {
                $ui.BtnInstall.Content = "$n`개 설치"
                $ui.Status.Text = "$n`개를 설치할 준비가 됐어요."
                $ui.Hint.Text = '인터넷 속도에 따라 몇 분에서 수십 분 걸려요. 설치를 누르면 각 프로그램의 사용 약관에 동의하는 것으로 처리돼요.'
            } elseif (@($rows.Values | Where-Object { $_.code -ne 'have' }).Count -eq 0) {
                $ui.BtnInstall.Visibility = 'Collapsed'; $ui.BtnFolder.Visibility = 'Visible'; $ui.BtnClaude.Visibility = 'Visible'
                $ui.Status.Text = '이미 모두 설치돼 있어요.'; $ui.Status.Foreground = $colors.ok
                $ui.Hint.Text = 'Claude를 열고 Code 탭에서 시작하세요.'
            } else {
                $ui.BtnInstall.Content = '설치'
                $ui.Status.Text = '설치할 항목을 골라 주세요.'; $ui.Hint.Text = '왼쪽 네모를 누르면 고르거나 뺄 수 있어요.'
            }
        }
    }

    # ---- 설치 엔진 실행 ----
    $script:job = $null
    function Start-Engine([string]$name, [string]$extra) {
        $ev = Join-Path $work "$name.jsonl"
        $psi = New-Object Diagnostics.ProcessStartInfo
        $psi.FileName  = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
        $psi.Arguments = "-NoProfile -ExecutionPolicy Bypass -File `"$engine`" -NoPause -EventFile `"$ev`" -CancelFile `"$(Join-Path $work 'cancel')`" $extra"
        $psi.UseShellExecute = $false; $psi.CreateNoWindow = $true
        $script:job = @{ proc = [Diagnostics.Process]::Start($psi); file = $ev; pos = [long]0; rest = ''; ended = $false; now = ''; since = (Get-Date) }
    }

    function Read-Events {
        $j = $script:job
        if (-not (Test-Path -LiteralPath $j.file)) { return }
        $fs = New-Object IO.FileStream($j.file, 'Open', 'Read', 'ReadWrite')
        try {
            [void]$fs.Seek($j.pos, 'Begin')
            $buf = New-Object byte[] ([int]($fs.Length - $j.pos))
            $n = $fs.Read($buf, 0, $buf.Length)
        } finally { $fs.Dispose() }
        # 줄이 끝난 데까지만 읽어 글자가 중간에 잘리지 않게 한다.
        $last = [Array]::LastIndexOf($buf, [byte]10, [Math]::Max($n - 1, 0))
        if ($n -eq 0 -or $last -lt 0) { return }
        $j.pos += $last + 1
        foreach ($line in [Text.Encoding]::UTF8.GetString($buf, 0, $last).Split("`n")) {
            if (-not $line.Trim()) { continue }
            $e = $line | ConvertFrom-Json
            switch ($e.type) {
                'log'  { $script:logFile = $e.id }
                'item' {
                    Set-RowState $e.id $e.state $e.msg
                    if ($script:phase -eq 'run') {
                        if ($e.state -eq 'working') { $j.now = $rows[$e.id].name; $j.since = Get-Date }
                        else { $script:finished++; $ui.Bar.Value = $script:finished }
                    }
                }
                'end'  { $j.ended = $true }
            }
        }
        Update-Selection
    }

    function Stop-Run {
        $script:phase = 'end'
        Update-Selection
        $bad  = @($rows.Values | Where-Object { $_.code -in 'fail', 'manual' })
        $left = @($script:picked | Where-Object { $rows[$_].code -notin 'have', 'done', 'replaced', 'fail', 'manual' })
        $ui.Bar.IsIndeterminate = $false
        foreach ($p in 'Background', 'BorderBrush', 'Foreground') { $ui.BtnClaude.$p = $ui.BtnInstall.$p }
        $ui.BtnFolder.Visibility = 'Visible'
        if ($script:logFile) { $ui.BtnLog.Visibility = 'Visible' }
        if ($rows['claude'].code -in 'have', 'done', 'replaced') { $ui.BtnClaude.Visibility = 'Visible' }
        if ($bad.Count -eq 0 -and $left.Count -eq 0) {
            $ui.Bar.Value = $ui.Bar.Maximum
            $ui.BtnInstall.Visibility = 'Collapsed'
            $ui.Sub.Text = '설치가 끝났어요.'
            $ui.Status.Text = '다 됐어요!'; $ui.Status.Foreground = $colors.ok
            $ui.Hint.Text = "Claude가 이미 켜져 있었다면 완전히 껐다가 다시 켜세요. Code 탭(유료 요금제 필요)에서 이렇게 말해 보세요:  /eli5 인터넷은 어떻게 연결돼?"
            return
        }
        $ui.BtnClaude.Background = $ui.BtnClose.Background; $ui.BtnClaude.BorderBrush = $ui.BtnClose.BorderBrush; $ui.BtnClaude.Foreground = $ui.BtnClose.Foreground
        # 못 끝낸 것만 다시 고를 수 있게 돌려놓는다.
        foreach ($r in $rows.Values) {
            if ($r.code -in 'have', 'done', 'replaced') { continue }
            $r.box.IsEnabled = $true
            if ($r.code -eq 'working') { $r.code = ''; $r.state.Text = '설치하지 않음'; $r.state.Foreground = $colors.mute }
        }
        foreach ($g in $groups) { if (@($g.ids | Where-Object { $rows[$_].code -eq 'fail' }).Count) { Set-Expanded $g $true } }
        $ui.BtnInstall.Content = '남은 것 다시 설치'; $ui.Sub.Text = '몇 가지가 남았어요. 아래 안내를 봐 주세요.'
        Update-Selection
        if ($bad.Count) {
            $ui.Status.Text = "$($bad.Count)개를 설치하지 못했어요: " + (($bad | Select-Object -First 3 | ForEach-Object { $_.name }) -join ', ') + $(if ($bad.Count -gt 3) { ' 등' })
            $ui.Status.Foreground = $colors.bad
            $why = @($bad | Where-Object { $_.msg } | Select-Object -First 1)
            $ui.Hint.Text = '나머지는 그대로 쓸 수 있어요. ' + $(if ($why.Count) { $why[0].msg } else { '' })
        } else {
            $ui.Status.Text = "설치가 중간에 멈췄어요. 남은 항목 $($left.Count)개"
            $ui.Status.Foreground = $colors.warn
            $ui.Hint.Text = '[남은 것 다시 설치]를 누르면 이어서 해요.'
        }
    }

    $timer = New-Object Windows.Threading.DispatcherTimer
    $timer.Interval = [TimeSpan]::FromMilliseconds(250)
    $timer.Add_Tick({
        $j = $script:job; if (-not $j) { return }
        $gone = $j.proc.HasExited      # 먼저 확인하고 읽어야 마지막 줄을 놓치지 않는다
        Read-Events
        if ($script:phase -eq 'run' -and $j.now -and -not $script:closing) {
            $sec = [int]((Get-Date) - $j.since).TotalSeconds
            $took = if ($sec -ge 60) { "$([Math]::Floor($sec / 60))분 $($sec % 60)초째" } elseif ($sec -ge 3) { "$sec`초째" } else { '' }
            $ui.Status.Text = "$($j.now) 설치 중이에요 ($([Math]::Min($script:finished + 1, $script:picked.Count))/$($script:picked.Count)) $took"
        }
        if (-not $gone) { return }
        $script:job = $null
        if ($script:phase -eq 'scan') {
            $script:phase = 'ready'; $ui.Bar.IsIndeterminate = $false; $ui.Bar.Value = 0
            foreach ($r in $rows.Values) { $r.box.IsEnabled = ($r.code -ne 'have') }
            Update-Selection
            [void]$ui.BtnInstall.Focus()
        } else { Stop-Run }
        if ($script:closing) { $win.Close() }
    })

    $ui.BtnInstall.Add_Click({
        $script:picked = @(Get-Selected | ForEach-Object { $_.id })
        if (-not $script:picked.Count) { return }
        $script:phase = 'run'; $script:finished = 0; $script:logFile = $null
        foreach ($r in $rows.Values) {
            $r.box.IsEnabled = $false
            if ($r.id -in $script:picked) { $r.code = 'plan'; $r.msg = ''; $r.state.ToolTip = $null; $r.state.Text = '기다리는 중'; $r.state.Foreground = $colors.mute }
        }
        foreach ($g in $groups) { $g.box.IsEnabled = $false }
        $ui.BtnInstall.IsEnabled = $false; $ui.BtnInstall.Content = '설치 중...'
        foreach ($b in 'BtnFolder', 'BtnClaude', 'BtnLog') { $ui[$b].Visibility = 'Collapsed' }
        $ui.Sub.Text = '설치하고 있어요. 끝날 때까지 이 창을 켜 두세요. 다른 일을 해도 괜찮아요.'
        $ui.Status.Foreground = $win.Foreground; $ui.Status.Text = '설치를 시작했어요.'
        $ui.Hint.Text = '"변경하도록 허용하시겠어요?" 창이 뜨면 [예]를 누르세요. 창이 안 보이면 화면 아래 작업 표시줄에서 깜빡이는 방패 아이콘을 누르세요.'
        $ui.Bar.Maximum = $script:picked.Count; $ui.Bar.Value = 0
        Update-Selection
        $script:runNo++
        Start-Engine "run$($script:runNo)" "-Only `"$($script:picked -join ',')`""
    })
    $ui.BtnClose.Add_Click({ $win.Close() })
    $ui.BtnFolder.Add_Click({ if (Test-Path -LiteralPath $skillDst) { Start-Process explorer.exe "`"$skillDst`"" } })
    $ui.BtnLog.Add_Click({ if ($script:logFile -and (Test-Path -LiteralPath $script:logFile)) { Start-Process notepad.exe "`"$($script:logFile)`"" } })
    $ui.BtnClaude.Add_Click({
        try { Start-Process 'claude://' } catch {
            [void][Windows.MessageBox]::Show($win, '시작 메뉴에서 "Claude"를 찾아 열어 주세요.', '클로드 올인원 스타터')
        }
    })

    # 설치 중에 닫으면 하던 것 하나는 마치고 멈춘다. 파일이 반쯤 복사된 채 끝나지 않게 하기 위해서다.
    $script:closing = $false
    $win.Add_Closing({
        param($sender, $e)
        if (-not $script:job) { return }
        if ($script:phase -eq 'scan') { New-Item -ItemType File -Force -Path (Join-Path $work 'cancel') | Out-Null; return }
        $e.Cancel = $true
        if ($script:closing) { return }
        $a = [Windows.MessageBox]::Show($win, "아직 설치하고 있어요. 멈출까요?`n지금 하던 것 하나만 마치고 창이 닫혀요.", '클로드 올인원 스타터', 'YesNo', 'Question', 'No')
        if ($a -ne 'Yes' -or -not $script:job) { return }
        $script:closing = $true
        New-Item -ItemType File -Force -Path (Join-Path $work 'cancel') | Out-Null
        $ui.Status.Text = '하던 것만 마치고 닫을게요...'; $ui.BtnClose.IsEnabled = $false
    })

    $win.Add_ContentRendered({
        if ($script:shown) { return }
        $script:shown = $true
        [void][Starter.Native]::ShowWindow([Starter.Native]::GetConsoleWindow(), 0)   # 검은 창은 숨긴다
        [void]$win.Activate()
        Start-Engine 'scan' '-DryRun'
        $timer.Start()
    })

    if ($TestDir) {
        $script:shots = @{}
        function Save-Shot([string]$name) {
            if ($script:shots[$name]) { return }
            $script:shots[$name] = $true
            $win.UpdateLayout(); $c = $win.Content
            $bmp = New-Object Windows.Media.Imaging.RenderTargetBitmap([int]$c.ActualWidth, [int]$c.ActualHeight, 96, 96, [Windows.Media.PixelFormats]::Pbgra32)
            $bmp.Render($c)
            $enc = New-Object Windows.Media.Imaging.PngBitmapEncoder
            $enc.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($bmp))
            $o = [IO.File]::Create((Join-Path $TestDir "$name.png")); try { $enc.Save($o) } finally { $o.Dispose() }
        }
        $click = New-Object Windows.RoutedEventArgs([Windows.Controls.Primitives.ButtonBase]::ClickEvent)
        $script:step = 0
        $tt = New-Object Windows.Threading.DispatcherTimer; $tt.Interval = [TimeSpan]::FromMilliseconds(400)
        $tt.Add_Tick({
            if ($script:phase -eq 'scan') { Save-Shot '1-scan' }
            elseif ($script:phase -eq 'ready') {
                if ($script:step -eq 0) { Save-Shot '2-ready'; $groups[0].toggle.RaiseEvent($click); $ui.Scroll.ScrollToVerticalOffset(150); $script:step = 1 }
                elseif ($script:step -eq 1) { Save-Shot '3-list'; $groups[0].toggle.RaiseEvent($click); $ui.Scroll.ScrollToTop(); $script:step = 2
                    if ($ui.BtnInstall.IsEnabled) { $ui.BtnInstall.RaiseEvent($click) } else { $win.Close() } }
            }
            elseif ($script:phase -eq 'run' -and $script:finished -ge 1) { Save-Shot '4-run' }
            elseif ($script:phase -eq 'end') { if ($script:shots['5-end']) { $win.Close() } else { Save-Shot '5-end' } }
        })
        $tt.Start()
    }

    [void]$win.ShowDialog()
    $code = 0
} catch {
    $code = 20
    try {
        [void][Starter.Native]::ShowWindow([Starter.Native]::GetConsoleWindow(), 5)
        New-Item -ItemType File -Force -Path (Join-Path $work 'cancel') | Out-Null
        if ($script:job -and -not $script:job.proc.HasExited) { $script:job.proc.WaitForExit() }
    } catch {}
    Write-Host "설치 창 오류: $($_.Exception.Message)" -ForegroundColor Yellow
}
# 닫을 때 확인 작업이 남아 있으면 끝나기를 잠깐 기다렸다가 임시 폴더를 치운다.
try {
    if ($script:job -and -not $script:job.proc.HasExited) { [void]$script:job.proc.WaitForExit(15000) }
    if (Test-Path -LiteralPath $work) { Remove-Item -LiteralPath $work -Recurse -Force }
} catch {}
exit $code
