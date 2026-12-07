# Visual do notch: aneis (interno = sessao 5h, externo = semana), cartao de resumo e cores.
$inv = [Globalization.CultureInfo]::InvariantCulture
$ns = 'xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"'
$script:Conv = New-Object Windows.Media.BrushConverter
$script:Glifo = @{ claude = [string][char]0x2731; codex = [string][char]0x25CE; gemini = [string][char]0x2726 }
$script:CorMarca = @{ claude = '#F08A3C'; codex = '#4AA8E8'; gemini = '#5CC97B' }
$script:BarW = 186

function Pincel($hex) { $script:Conv.ConvertFromString($hex) }
function Nivel($p) { if ($p -ge 85) { '#F87171' } elseif ($p -ge 60) { '#FBBF24' } else { '#4ADE80' } }

function Arco($c, $r, $pct) {
  if ($pct -le 0) { return $null }
  $a = [Math]::Min($pct * 3.6, 359.9) * [Math]::PI / 180
  $x = ($c + $r * [Math]::Sin($a)).ToString('0.###', $inv); $y = ($c - $r * [Math]::Cos($a)).ToString('0.###', $inv)
  $grande = if ($a -gt [Math]::PI) { 1 } else { 0 }
  [Windows.Media.Geometry]::Parse("M $c,$($c - $r) A $r,$r 0 $grande,1 $x,$y")
}

function Ate($resetMs, $agoraMs) {
  $s = [long](($resetMs - $agoraMs) / 1000)
  $d = [Math]::Floor($s / 86400); $h = [Math]::Floor(($s % 86400) / 3600); $m = [Math]::Floor(($s % 3600) / 60)
  if ($d -ge 1) { "${d}d ${h}h" } elseif ($h -ge 1) { "${h}h ${m}m" } else { "${m}m" }
}

function Linha($e) {
  $cor = $script:CorMarca[$e.Prov]
  $x = @"
<Grid $ns Width="56" Height="64" Background="#01000000" Cursor="Hand">
  <Ellipse Width="48" Height="48" Stroke="#26FFFFFF" StrokeThickness="4"/>
  <Ellipse Width="34" Height="34" Stroke="#26FFFFFF" StrokeThickness="4"/>
  <Path x:Name="wk" Width="48" Height="48" StrokeThickness="4" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/>
  <Path x:Name="ss" Width="48" Height="48" StrokeThickness="4" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/>
  <TextBlock Text="$($script:Glifo[$e.Prov])" FontFamily="Segoe UI Symbol" FontSize="13" Foreground="$cor" HorizontalAlignment="Center" VerticalAlignment="Center"/>
</Grid>
"@
  $g = [Windows.Markup.XamlReader]::Parse($x); $g.Tag = $e.Id; $g
}

function AtualizaLinha($g, $e, $agoraMs) {
  $g.Opacity = if ($e.Stale) { 0.45 } else { 1 }
  foreach ($par in @(@('wk', $e.Week, 22), @('ss', $e.Five, 15))) {
    $arco = $g.FindName($par[0]); $j = $par[1]
    if ($j -and $j.Reset -gt $agoraMs) {   # janela virou = sem arco (nao mostra numero velho)
      $arco.Data = Arco 24 $par[2] $j.Pct; $arco.Stroke = Pincel (Nivel $j.Pct)
    } else { $arco.Data = $null }
  }
}

function Bloco($n, $titulo) {
@"
<StackPanel Margin="0,10,0,0">
  <Grid><TextBlock Text="$titulo" Foreground="White" FontSize="12"/><TextBlock x:Name="r$n" Foreground="#9AA4B2" FontSize="11" HorizontalAlignment="Right"/></Grid>
  <Grid Width="$($script:BarW)" Height="6" Margin="0,4,0,3" HorizontalAlignment="Left">
    <Border CornerRadius="3" Background="#33FFFFFF"/><Border x:Name="b$n" CornerRadius="3" HorizontalAlignment="Left" Width="0"/>
  </Grid>
  <TextBlock x:Name="t$n" Foreground="#C9D1D9" FontSize="11" TextWrapping="Wrap" Width="$($script:BarW)" HorizontalAlignment="Left"/>
</StackPanel>
"@
}

function Cartao {
  $x = @"
<Border $ns CornerRadius="14" Background="#F2000000" Padding="14,12,14,12" Width="214" Opacity="0" IsHitTestVisible="False"
        HorizontalAlignment="Right" VerticalAlignment="Top" Margin="0,0,64,0">
  <StackPanel>
    <StackPanel Orientation="Horizontal"><TextBlock x:Name="cg" FontFamily="Segoe UI Symbol" FontSize="16" Margin="0,0,8,0"/><TextBlock x:Name="cn" Foreground="White" FontSize="14" FontWeight="SemiBold"/></StackPanel>
$(Bloco 1 'Sessão 5h')
$(Bloco 2 'Semana')
    <TextBlock x:Name="nota" FontSize="10" Foreground="#9AA4B2" TextWrapping="Wrap" Margin="0,10,0,0"/>
  </StackPanel>
</Border>
"@
  [Windows.Markup.XamlReader]::Parse($x)
}

function AtualizaBloco($c, $n, $j, $e, $agoraMs) {
  $barra = $c.FindName("b$n"); $info = $c.FindName("t$n"); $reset = $c.FindName("r$n")
  if (-not $j) { $barra.Width = 0; $reset.Text = ''; $info.Text = 'sem dados'; return }
  if ($j.Reset -le $agoraMs) { $barra.Width = 0; $reset.Text = ''; $info.Text = 'renovou, aguardando nova leitura'; return }
  $barra.Width = $script:BarW * $j.Pct / 100; $barra.Background = Pincel (Nivel $j.Pct)
  $reset.Text = 'renova em ' + (Ate $j.Reset $agoraMs)
  $txt = ('{0}% usado' -f [Math]::Round($j.Pct))
  if ($e.Estimado) { $txt = '~' + $txt + ' (estimado)' }
  if ($j.Tokens) { $txt += ' · ' + ('{0:N1} mi tokens' -f ($j.Tokens / 1e6)) }
  $info.Text = $txt
}

function AtualizaCartao($c, $e, $agoraMs, $online) {
  $c.FindName('cg').Text = $script:Glifo[$e.Prov]; $c.FindName('cg').Foreground = Pincel $script:CorMarca[$e.Prov]
  $c.FindName('cn').Text = $e.Nome + $(if ($e.Plano) { ' · ' + $e.Plano } else { '' })
  AtualizaBloco $c 1 $e.Five $e $agoraMs
  AtualizaBloco $c 2 $e.Week $e $agoraMs
  $nota = ''
  if (-not $online -and $e.Prov -ne 'claude') { $nota = 'Habblaud desligado: sem leitura de ' + $e.Nome + '.' }
  elseif (-not $e.Five -and -not $e.Week) { $nota = 'Sem leitura recente. Aparece quando uma sessão de ' + $e.Nome + ' rodar.' }
  elseif ($e.Stale -and $e.Fetched) { $nota = 'Desatualizado há ' + [Math]::Floor(($agoraMs - [double]$e.Fetched) / 60000) + ' min.' }
  $c.FindName('nota').Text = $nota
  $c.FindName('nota').Visibility = if ($nota) { 'Visible' } else { 'Collapsed' }   # sem nota, sem espaco sobrando
}
