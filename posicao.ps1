# Posicao do notch: qual borda, qual monitor e onde ao longo da borda. Arrastar encaixa na borda mais proxima.
Add-Type -AssemblyName System.Windows.Forms
$script:Lado = 'Direita'; $script:TelaNome = $null; $script:Pos = 0.5; $script:Eixo = 'X'; $script:Fora = 70
$script:Arrastando = $false; $script:Tam = 340
$script:Cfg = Join-Path $env:APPDATA 'NotchUsoLLM\posicao.json'

function Carrega-Pos {
  try {
    $c = Get-Content $script:Cfg -Raw -Encoding UTF8 | ConvertFrom-Json
    if ($c.lado -in 'Direita', 'Esquerda', 'Topo', 'Base') { $script:Lado = $c.lado }
    $script:TelaNome = $c.tela
    if ($c.pos -ge 0 -and $c.pos -le 1) { $script:Pos = [double]$c.pos }
  } catch { }   # sem arquivo = padrao (direita, centro)
}
function Salva-Pos {
  $d = Split-Path $script:Cfg
  if (-not (Test-Path $d)) { [void](New-Item $d -ItemType Directory) }
  @{ lado = $script:Lado; tela = $script:TelaNome; pos = $script:Pos } | ConvertTo-Json | Set-Content $script:Cfg -Encoding UTF8
}

function EhVertical { $script:Lado -in 'Direita', 'Esquerda' }
function Tela-Atual {
  $t = [Windows.Forms.Screen]::AllScreens | Where-Object { $_.DeviceName -eq $script:TelaNome } | Select-Object -First 1
  if ($t) { $t } else { [Windows.Forms.Screen]::PrimaryScreen }
}
function Escala { $s = [Windows.PresentationSource]::FromVisual($w); if ($s) { $s.CompositionTarget.TransformToDevice.M11 } else { 1 } }

function Dimensiona {   # tamanho de cada linha de aneis conforme a borda
  $v = EhVertical
  foreach ($g in $linhas.Children) { $g.Width = if ($v) { 56 } else { 64 }; $g.Height = if ($v) { 64 } else { 56 } }
}

function Estado-Visual {   # aberto/recolhido, sem animar (usado ao trocar de borda)
  $desl.BeginAnimation([Windows.Media.TranslateTransform]::XProperty, $null)
  $desl.BeginAnimation([Windows.Media.TranslateTransform]::YProperty, $null)
  $desl.X = 0; $desl.Y = 0
  if (-not $script:Aberto) { if ($script:Eixo -eq 'X') { $desl.X = $script:Fora } else { $desl.Y = $script:Fora } }
  $painel.BeginAnimation([Windows.UIElement]::OpacityProperty, $null)
  $painel.Opacity = if ($script:Aberto) { 1 } else { 0 }
}

function Aplica-Lado {
  $l = $script:Lado; $v = EhVertical
  $ha = @{ Direita = 'Right'; Esquerda = 'Left'; Topo = 'Center'; Base = 'Center' }[$l]
  $va = @{ Direita = 'Center'; Esquerda = 'Center'; Topo = 'Top'; Base = 'Bottom' }[$l]
  foreach ($e in $painel, $mini) { $e.HorizontalAlignment = $ha; $e.VerticalAlignment = $va }
  $minib.HorizontalAlignment = @{ Direita = 'Right'; Esquerda = 'Left'; Topo = 'Center'; Base = 'Center' }[$l]
  $minib.VerticalAlignment = @{ Direita = 'Center'; Esquerda = 'Center'; Topo = 'Top'; Base = 'Bottom' }[$l]
  $r = @{ Direita = 20, 0, 0, 20; Esquerda = 0, 20, 20, 0; Topo = 0, 0, 20, 20; Base = 20, 20, 0, 0 }[$l]
  $painel.CornerRadius = [Windows.CornerRadius]::new($r[0], $r[1], $r[2], $r[3])
  $m = @{ Direita = 3, 0, 0, 3; Esquerda = 0, 3, 3, 0; Topo = 0, 0, 3, 3; Base = 3, 3, 0, 0 }[$l]
  $minib.CornerRadius = [Windows.CornerRadius]::new($m[0], $m[1], $m[2], $m[3])
  $bt = @{ Direita = 1, 1, 0, 1; Esquerda = 0, 1, 1, 1; Topo = 1, 0, 1, 1; Base = 1, 1, 1, 0 }[$l]
  $minib.BorderThickness = [Windows.Thickness]::new($bt[0], $bt[1], $bt[2], $bt[3])
  $painel.Width = if ($v) { 56 } else { [double]::NaN }; $painel.Height = if ($v) { [double]::NaN } else { 56 }
  $painel.Padding = if ($v) { [Windows.Thickness]::new(0, 10, 0, 4) } else { [Windows.Thickness]::new(10, 0, 4, 0) }
  $o = if ($v) { 'Vertical' } else { 'Horizontal' }; $caixa.Orientation = $o; $linhas.Orientation = $o
  $mini.Width = if ($v) { 16 } else { 64 }; $mini.Height = if ($v) { 64 } else { 16 }
  $minib.Width = if ($v) { 5 } else { 44 }; $minib.Height = if ($v) { 44 } else { 5 }
  $recolher.Text = @{ Direita = [string][char]0x203A; Esquerda = [string][char]0x2039; Topo = [string][char]0x02C4; Base = [string][char]0x02C5 }[$l]
  $script:Eixo = if ($v) { 'X' } else { 'Y' }
  $script:Fora = @{ Direita = 70; Esquerda = -70; Topo = -70; Base = 70 }[$l]
  Dimensiona; Estado-Visual
}

function Posiciona {
  $b = (Tela-Atual).WorkingArea; $s = Escala; $t = $script:Tam * $s; $p = $script:Pos
  switch ($script:Lado) {
    'Direita'  { $x = $b.Right - $t; $y = $b.Top + $p * $b.Height - $t / 2 }
    'Esquerda' { $x = $b.Left; $y = $b.Top + $p * $b.Height - $t / 2 }
    'Topo'     { $y = $b.Top; $x = $b.Left + $p * $b.Width - $t / 2 }
    'Base'     { $y = $b.Bottom - $t; $x = $b.Left + $p * $b.Width - $t / 2 }
  }
  $w.Left = [Math]::Max($b.Left, [Math]::Min($x, $b.Right - $t)) / $s
  $w.Top = [Math]::Max($b.Top, [Math]::Min($y, $b.Bottom - $t)) / $s
}

function Encaixa($p) {   # solta em qualquer lugar: vai para a borda mais proxima do monitor onde o mouse esta
  $t = [Windows.Forms.Screen]::FromPoint($p); $b = $t.WorkingArea
  $d = @{ Esquerda = $p.X - $b.Left; Direita = $b.Right - $p.X; Topo = $p.Y - $b.Top; Base = $b.Bottom - $p.Y }
  $script:Lado = ($d.GetEnumerator() | Sort-Object Value | Select-Object -First 1).Key
  $script:TelaNome = $t.DeviceName
  $f = if (EhVertical) { ($p.Y - $b.Top) / $b.Height } else { ($p.X - $b.Left) / $b.Width }
  $script:Pos = [Math]::Max(0.05, [Math]::Min(0.95, $f))
  Aplica-Lado; Posiciona; Salva-Pos
}

function Arrasta {   # true = foi arrasto (e ja encaixou); false = foi so um clique
  $ini = [Windows.Forms.Cursor]::Position
  $script:Arrastando = $true; HideCard
  try { $w.DragMove() } catch { $script:Arrastando = $false; return $false }
  $script:Arrastando = $false; $script:Ultimo = Get-Date
  $fim = [Windows.Forms.Cursor]::Position
  if ([Math]::Abs($fim.X - $ini.X) + [Math]::Abs($fim.Y - $ini.Y) -lt 8) { return $false }
  Encaixa $fim; $true
}
