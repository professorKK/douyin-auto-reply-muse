$script:logDir = $env:DOUYIN_DIR; if (-not $script:logDir) { $script:logDir = $PSScriptRoot }; if (-not $script:logDir) { $script:logDir = $env:USERPROFILE }
trap { try { $line = (Get-Date -Format "yyyy-MM-dd HH:mm:ss") + " " + $_.Exception.Message; Add-Content -LiteralPath (Join-Path $script:logDir 'error.log') -Value $line -Encoding UTF8 } catch {}; continue }
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
$sig = "[DllImport(`"user32.dll`")]public static extern void mouse_event(int f,int x,int y,int d,int e); [DllImport(`"user32.dll`")] public static extern short GetAsyncKeyState(int v); [DllImport(`"user32.dll`")] public static extern void keybd_event(byte vk, byte scan, int flags, int extra); [DllImport(\"kernel32.dll\")] public static extern uint SetThreadExecutionState(uint esFlags);"
if (-not ([System.Management.Automation.PSTypeName]"M").Type) { Add-Type -MemberDefinition $sig -Name M -Namespace W }
$script:inp = $null
$script:btn = $null
$script:idle = 0
$script:running = $false
$script:pausedRemain = 0
$script:busy = $false
$script:wait = 0
$script:nextAt = [DateTime]::Now
$script:cal = ""
$script:calT = 0
function RegionHash($cx, $cy) {
  $bmp = New-Object System.Drawing.Bitmap -ArgumentList 48,48
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $size = New-Object System.Drawing.Size -ArgumentList 48,48
  $g.CopyFromScreen(($cx-24), ($cy-24), 0, 0, $size)
  $sum = 0
  for ($i=0; $i -lt 48; $i+=4) { for ($j=0; $j -lt 48; $j+=4) { $c = $bmp.GetPixel($i,$j); $sum += $c.R*3 + $c.G*5 + $c.B*7 } }
  $g.Dispose(); $bmp.Dispose(); return $sum
}

function WriteErr($msg) {
  try {
    $line = (Get-Date -Format "yyyy-MM-dd HH:mm:ss") + " " + $msg
    Add-Content -LiteralPath (Join-Path $script:logDir 'error.log') -Value $line -Encoding UTF8
  } catch {}
}
function KeepAwake($on) {
  try {
    if ($on) { [void][W.M]::SetThreadExecutionState([uint32]2147483648 -bor [uint32]1 -bor [uint32]2) }
    else { [void][W.M]::SetThreadExecutionState([uint32]2147483648) }
  } catch { WriteErr ("KeepAwake failed: " + $_.Exception.Message) }
}
function PressKey($vk) {
  [W.M]::keybd_event([byte]$vk, 0, 0, 0)
  Start-Sleep -Milliseconds 60
  [W.M]::keybd_event([byte]$vk, 0, 2, 0)
}
function PressCtrl($vk) {
  [W.M]::keybd_event([byte]0x11, 0, 0, 0)
  Start-Sleep -Milliseconds 60
  [W.M]::keybd_event([byte]$vk, 0, 0, 0)
  Start-Sleep -Milliseconds 60
  [W.M]::keybd_event([byte]$vk, 0, 2, 0)
  Start-Sleep -Milliseconds 60
  [W.M]::keybd_event([byte]0x11, 0, 2, 0)
}
function TrySendOnce {
  [System.Windows.Forms.Cursor]::Position = New-Object System.Drawing.Point -ArgumentList $script:inp.X, $script:inp.Y
  Start-Sleep -Milliseconds 300
  [W.M]::mouse_event(2,0,0,0,0); [W.M]::mouse_event(4,0,0,0,0)
  Start-Sleep -Milliseconds 500
  try {
    PressCtrl 0x41
    Start-Sleep -Milliseconds 200
    PressKey 0x2E
    Set-Clipboard $txt.Text
    Start-Sleep -Milliseconds 200
    PressCtrl 0x56
    Start-Sleep -Milliseconds 500
    PressKey 0x0D
  } catch {
    WriteErr ("keybd_event failed, fallback SendKeys: " + $_.Exception.Message)
    [System.Windows.Forms.SendKeys]::SendWait("^a")
    Start-Sleep -Milliseconds 200
    [System.Windows.Forms.SendKeys]::SendWait("{DELETE}")
    Set-Clipboard $txt.Text
    Start-Sleep -Milliseconds 200
    [System.Windows.Forms.SendKeys]::SendWait("^v")
    Start-Sleep -Milliseconds 500
    [System.Windows.Forms.SendKeys]::SendWait("{ENTER}")
  }
}

$cfgDir = $env:DOUYIN_DIR; if (-not $cfgDir) { $cfgDir = $env:USERPROFILE }; $script:cfg = Join-Path $cfgDir ([char]0x8BBE+[char]0x7F6E+".ini")
function SaveCfg {
  $x = 0; $y = 0
  if ($null -ne $script:inp) { $x = $script:inp.X; $y = $script:inp.Y }
  $lines = @()
  $lines += ([char]0x95F4+[char]0x9694+[char]0x79D2+[char]0x6570 + "=" + $num.Value.ToString())
  $lines += ([char]0x53D1+[char]0x9001+[char]0x6587+[char]0x5B57 + "=" + $txt.Text)
  $lines += ([char]0x8F93+[char]0x5165+[char]0x6846 + "X=" + $x)
  $lines += ([char]0x8F93+[char]0x5165+[char]0x6846 + "Y=" + $y)
  Set-Content -LiteralPath $script:cfg -Value $lines -Encoding UTF8
}
$form = New-Object System.Windows.Forms.Form
$form.Text = [char]0x6296+[char]0x97F3+[char]0x56DE+[char]0x590D+[char]0x89E6+[char]0x53D1+[char]0x5668 + " v9"
$form.Size = New-Object System.Drawing.Size -ArgumentList 360,450
$form.TopMost = $true
$lbl1 = New-Object System.Windows.Forms.Label; $lbl1.Text = [char]0x95F4+[char]0x9694+[char]0xFF08+[char]0x79D2+[char]0xFF09+[char]0xFF1A; $lbl1.Location = New-Object System.Drawing.Point -ArgumentList 20,20; $lbl1.AutoSize = $true; $form.Controls.Add($lbl1)
$num = New-Object System.Windows.Forms.NumericUpDown; $num.Minimum = 30; $num.Maximum = 3600; $num.Value = 180; $num.Location = New-Object System.Drawing.Point -ArgumentList 140,18; $form.Controls.Add($num)
$lbl2 = New-Object System.Windows.Forms.Label; $lbl2.Text = [char]0x53D1+[char]0x9001+[char]0x6587+[char]0x5B57+[char]0xFF1A; $lbl2.Location = New-Object System.Drawing.Point -ArgumentList 20,55; $lbl2.AutoSize = $true; $form.Controls.Add($lbl2)
$txt = New-Object System.Windows.Forms.TextBox; $txt.Text = [char]0x6296 + [char]0x97F3 + [char]0x56DE + [char]0x590D; $txt.Location = New-Object System.Drawing.Point -ArgumentList 140,53; $txt.Width = 160; $form.Controls.Add($txt)
$b1 = New-Object System.Windows.Forms.Button; $b1.Text = [char]0x6821+[char]0x51C6+[char]0x8F93+[char]0x5165+[char]0x6846; $b1.Location = New-Object System.Drawing.Point -ArgumentList 20,90; $b1.Width = 320; $form.Controls.Add($b1)
$b3 = New-Object System.Windows.Forms.Button; $b3.Text = [char]0x5F00+[char]0x59CB; $b3.Location = New-Object System.Drawing.Point -ArgumentList 20,130; $b3.Width = 150; $form.Controls.Add($b3)
$b4 = New-Object System.Windows.Forms.Button; $b4.Text = [char]0x505C+[char]0x6B62; $b4.Location = New-Object System.Drawing.Point -ArgumentList 180,130; $b4.Width = 150; $form.Controls.Add($b4)
$status = New-Object System.Windows.Forms.Label; $status.Text = [char]0x5148+[char]0x6821+[char]0x51C6+[char]0x8F93+[char]0x5165+[char]0x6846; $status.Location = New-Object System.Drawing.Point -ArgumentList 20,175; $status.Width = 320; $status.Height = 60; $form.Controls.Add($status)
$hint = New-Object System.Windows.Forms.Label; $hint.Text = [char]0x63D0+[char]0x793A+[char]0xFF1A+[char]0x8BF7+[char]0x4E0E+[char]0x6D4F+[char]0x89C8+[char]0x5668+[char]0x540C+[char]0x6743+[char]0x9650+[char]0x8FD0+[char]0x884C+[char]0xFF08+[char]0x90FD+[char]0x666E+[char]0x901A+[char]0x6216+[char]0x90FD+[char]0x7BA1+[char]0x7406+[char]0x5458+[char]0xFF09+[char]0xFF0C+[char]0x53D1+[char]0x9001+[char]0x524D+[char]0x7126+[char]0x70B9+[char]0x8981+[char]0x5728+[char]0x8F93+[char]0x5165+[char]0x6846+[char]0x3002; $hint.Location = New-Object System.Drawing.Point -ArgumentList 20,295; $hint.Width = 320; $hint.Height = 55; $form.Controls.Add($hint)
$chkAwake = New-Object System.Windows.Forms.CheckBox; $chkAwake.Text = [char]0x7981+[char]0x6B62+[char]0x4F11+[char]0x7720+[char]0xFF08+[char]0x8FD0+[char]0x884C+[char]0x4E2D+[char]0x9632+[char]0x7535+[char]0x8111+[char]0x7761+[char]0x7720+[char]0x002F+[char]0x9501+[char]0x5C4F+[char]0xFF09; $chkAwake.Location = New-Object System.Drawing.Point -ArgumentList 20,360; $chkAwake.Width = 320; $chkAwake.Checked = $true; $form.Controls.Add($chkAwake)
$chkAwake.Add_CheckedChanged({ if ($chkAwake.Checked -and $script:running) { KeepAwake $true } elseif (-not $chkAwake.Checked) { KeepAwake $false } })
$form.Add_FormClosing({ KeepAwake $false })

if (Test-Path -LiteralPath $script:cfg) {
  try {
    $raw = (Get-Content -LiteralPath $script:cfg -Raw -Encoding UTF8).Trim()
    $cfgX = 0; $cfgY = 0
    if ($raw.Contains("|")) {
      $parts = $raw.Split("|")
      if ($parts.Count -ge 2) { $num.Value = [Math]::Max(30,[Math]::Min(3600,[int]$parts[0])); $txt.Text = $parts[1] }
      if ($parts.Count -ge 4) { $cfgX = [int]$parts[2]; $cfgY = [int]$parts[3] }
    } else {
      foreach ($line in ($raw -split "`r?`n")) {
        $idx = $line.IndexOf("=")
        if ($idx -lt 1) { continue }
        $key = $line.Substring(0, $idx).Trim(); $val = $line.Substring($idx + 1)
        if ($key -eq ([char]0x95F4+[char]0x9694+[char]0x79D2+[char]0x6570)) { $num.Value = [Math]::Max(30,[Math]::Min(3600,[int]$val)) }
        elseif ($key -eq ([char]0x53D1+[char]0x9001+[char]0x6587+[char]0x5B57)) { $txt.Text = $val }
        elseif ($key -eq ([char]0x8F93+[char]0x5165+[char]0x6846 + "X")) { $cfgX = [int]$val }
        elseif ($key -eq ([char]0x8F93+[char]0x5165+[char]0x6846 + "Y")) { $cfgY = [int]$val }
      }
    }
    if ($cfgX -gt 0) { $script:inp = New-Object System.Drawing.Point -ArgumentList $cfgX, $cfgY; $status.Text = [char]0x8F93+[char]0x5165+[char]0x6846+[char]0x5DF2+[char]0x4FDD+[char]0x5B58+" " + $cfgX + "," + $cfgY }
  } catch {}
}
$num.Add_ValueChanged({ SaveCfg })
$txt.Add_TextChanged({ SaveCfg })
$b1.Add_Click({ $script:cal = "inp"; $script:calT = 25; $status.Text = [char]0x628A+[char]0x9F20+[char]0x6807+[char]0x653E+[char]0x5230+[char]0x8F93+[char]0x5165+[char]0x6846+[char]0x4E0A+[char]0x2026+[char]0x0035 })
$b3.Add_Click({
  $timer.Start()
  if ($null -eq $script:inp) { $status.Text = [char]0x5148+[char]0x6821+[char]0x51C6; return }
  SaveCfg; $script:running = $true; if ($chkAwake.Checked) { KeepAwake $true }; $b3.Text = [char]0x5F00+[char]0x59CB; if ($script:pausedRemain -gt 0) { $script:nextAt = [DateTime]::Now.AddSeconds($script:pausedRemain); $script:pausedRemain = 0 } else { $script:nextAt = [DateTime]::Now }; $status.Text = [char]0x8FD0+[char]0x884C+[char]0x4E2D
})
$b4.Add_Click({ KeepAwake $false; $script:running = $false; $script:pausedRemain = 0; $b3.Text = [char]0x5F00+[char]0x59CB
$script:pausedRemain = 0
$script:busy = $false; $status.Text = [char]0x5DF2+[char]0x505C+[char]0x6B62 })
$bar = New-Object System.Windows.Forms.ProgressBar; $bar.Location = New-Object System.Drawing.Point -ArgumentList 20,250; $bar.Width = 320; $bar.Height = 30; $bar.Minimum = 0; $bar.Maximum = 100; $form.Controls.Add($bar)
$timer = New-Object System.Windows.Forms.Timer; $timer.Interval = 200
$timer.Add_Tick({
  if ([W.M]::GetAsyncKeyState(0x1B) -lt 0) { KeepAwake $false; if ($script:running) { $script:pausedRemain = [Math]::Max(1,[int][Math]::Ceiling(($script:nextAt - [DateTime]::Now).TotalSeconds)); $b3.Text = [char]0x7EE7+[char]0x7EED }; $script:running = $false; $script:busy = $false; $script:cal = ""; $status.Text = [char]0x5DF2+[char]0x6682+[char]0x505C; return }
  if ($script:cal -ne "") {
    $script:calT--
    if ($script:calT -gt 0) { $status.Text = [char]0x79FB+[char]0x52A8+[char]0x9F20+[char]0x6807+[char]0x2026 + [Math]::Ceiling($script:calT/5); return }
    $p = [System.Windows.Forms.Cursor]::Position
    if ($script:cal -eq "inp") { $script:inp = $p; $status.Text = [char]0x8F93+[char]0x5165+[char]0x6846+[char]0x5DF2+[char]0x4FDD+[char]0x5B58+[char]0x0020 + $p.X + "," + $p.Y }
    else { $script:btn = $p; $script:idle = RegionHash $p.X $p.Y; $status.Text = [char]0x53D1+[char]0x9001+[char]0x6309+[char]0x94AE+[char]0x5DF2+[char]0x4FDD+[char]0x5B58+[char]0x0020 + $p.X + "," + $p.Y }
    SaveCfg; $script:cal = ""; return
  }
  if (-not $script:running -or $script:busy) { return }
  if ($chkAwake.Checked) { KeepAwake $true }
  $remain = [int][Math]::Ceiling(($script:nextAt - [DateTime]::Now).TotalSeconds)
  if ($remain -gt 0) { $status.Text = [char]0x4E0B+[char]0x6B21+[char]0x89E6+[char]0x53D1+[char]0x8FD8+[char]0x6709 + $remain + [char]0x79D2; $bar.Value = [Math]::Max(0,[Math]::Min(100,[int](100*(1-$remain/[Math]::Max(1,[int]$num.Value))))); return }
  $script:busy = $true; $script:nextAt = [DateTime]::Now.AddSeconds([Math]::Max(30,[int]$num.Value))
  try {
    try {
      TrySendOnce
    } catch {
      WriteErr ("send attempt 1 failed: " + $_.Exception.Message)
      Start-Sleep -Milliseconds 500
      TrySendOnce
    }
    $bar.Value = 0
    $status.Text = [char]0x5DF2+[char]0x53D1+[char]0x9001+[char]0x0020 + (Get-Date -Format HH:mm:ss)
  } catch {
    WriteErr ("send failed, round skipped: " + $_.Exception.Message)
    $bar.Value = 0
    $status.Text = [char]0x53D1+[char]0x9001+[char]0x5931+[char]0x8D25+[char]0xFF0C+[char]0x5DF2+[char]0x8DF3+[char]0x8FC7+[char]0x672C+[char]0x8F6E+[char]0x3002+[char]0x8BF7+[char]0x68C0+[char]0x67E5+[char]0x4E0E+[char]0x6D4F+[char]0x89C8+[char]0x5668+[char]0x540C+[char]0x6743+[char]0x9650+[char]0x8FD0+[char]0x884C+[char]0x3001+[char]0x7126+[char]0x70B9+[char]0x5728+[char]0x8F93+[char]0x5165+[char]0x6846+[char]0x3002+[char]0x8BE6+[char]0x89C1+" "+"e"+"r"+"r"+"o"+"r"+"."+"l"+"o"+"g"
  } finally {
    $script:busy = $false
  }
})
$timer.Start()
[void]$form.ShowDialog()
