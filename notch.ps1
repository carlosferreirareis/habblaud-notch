# Notch de uso (Claude, Codex, Gemini): fica na borda da tela.
# Clique na mini barra para abrir; recolhe sozinho em ~4 s ou no botao de recolher. Passe o mouse num anel para o resumo.
# Arraste para outra borda ou outro monitor (encaixa na mais proxima). Botao direito = Fechar.
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase
$mutex = New-Object System.Threading.Mutex($false, 'Local\NotchUsoLLM')
if (-not $mutex.WaitOne(0)) { exit }
. (Join-Path $PSScriptRoot 'dados.ps1')
. (Join-Path $PSScriptRoot 'visual.ps1')
. (Join-Path $PSScriptRoot 'posicao.ps1')
Add-Type -Namespace Win -Name Api -MemberDefinition '[DllImport("user32.dll")] public static extern int GetWindowLong(IntPtr h, int i); [DllImport("user32.dll")] public static extern int SetWindowLong(IntPtr h, int i, int v);'
if (-not (Test-Habblaud)) { Start-Habblaud }

$w = [Windows.Markup.XamlReader]::Parse(@"
<Window $ns WindowStyle="None" AllowsTransparency="True" Background="{x:Null}" Topmost="True" ShowInTaskbar="False"
        ShowActivated="False" ResizeMode="NoResize" Width="340" Height="340" Title="Notch de uso" FontFamily="Segoe UI">
  <Grid x:Name="raiz">
    <Border x:Name="painel" HorizontalAlignment="Right" VerticalAlignment="Center" Width="56" CornerRadius="20,0,0,20"
            Background="#F2000000" Padding="0,10,0,4" Opacity="0" IsHitTestVisible="False">
      <Border.RenderTransform><TranslateTransform x:Name="desl" X="70"/></Border.RenderTransform>
      <StackPanel x:Name="caixa">
        <StackPanel x:Name="linhas"/>
        <TextBlock x:Name="recolher" Text="›" ToolTip="Recolher" Foreground="#8B94A3" FontSize="16" HorizontalAlignment="Center"
                   VerticalAlignment="Center" Background="#01000000" Padding="12,0,12,2" Cursor="Hand"/>
      </StackPanel>
    </Border>
    <Border x:Name="mini" HorizontalAlignment="Right" VerticalAlignment="Center" Width="16" Height="64" Background="#01000000" Cursor="Hand">
      <Border x:Name="minib" Width="5" Height="44" HorizontalAlignment="Right" CornerRadius="3,0,0,3" Background="#E6000000" BorderBrush="#40FFFFFF" BorderThickness="1,1,0,1"/>
    </Border>
  </Grid>
</Window>
"@)
foreach ($n in 'raiz', 'painel', 'desl', 'caixa', 'linhas', 'recolher', 'mini', 'minib') { Set-Variable $n ($w.FindName($n)) }
$card = Cartao
$raiz.Children.Insert(0, $card)
$script:Aberto = $false; $script:Hover = $null; $script:Ids = ''; $script:Dados = @(); $script:Ultimo = Get-Date

function Anima($el, $prop, $para, $ms) {
  $a = New-Object Windows.Media.Animation.DoubleAnimation
  $a.To = $para; $a.Duration = [TimeSpan]::FromMilliseconds($ms)
  $el.BeginAnimation($prop, $a)
}
function Agora { [DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds() }
function PropSlide { if ($script:Eixo -eq 'X') { [Windows.Media.TranslateTransform]::XProperty } else { [Windows.Media.TranslateTransform]::YProperty } }

function HideCard { $script:Hover = $null; Anima $card ([Windows.UIElement]::OpacityProperty) 0 100 }
function ShowCard($g) {
  $e = $script:Dados | Where-Object { $_.Id -eq $g.Tag } | Select-Object -First 1
  if (-not $e) { return }
  AtualizaCartao $card $e (Agora) $script:Online
  $card.Measure([Windows.Size]::new($script:Tam, [double]::PositiveInfinity))
  $c = $g.TranslatePoint([Windows.Point]::new($g.ActualWidth / 2, $g.ActualHeight / 2), $raiz)
  $cw = $card.DesiredSize.Width; $ch = $card.DesiredSize.Height
  $topo = [Math]::Max(0, [Math]::Min($c.Y - $ch / 2, $script:Tam - $ch)); $esq = [Math]::Max(0, [Math]::Min($c.X - $cw / 2, $script:Tam - $cw))
  switch ($script:Lado) {
    'Direita'  { $card.HorizontalAlignment = 'Right'; $card.VerticalAlignment = 'Top'; $card.Margin = [Windows.Thickness]::new(0, $topo, 64, 0) }
    'Esquerda' { $card.HorizontalAlignment = 'Left'; $card.VerticalAlignment = 'Top'; $card.Margin = [Windows.Thickness]::new(64, $topo, 0, 0) }
    'Topo'     { $card.HorizontalAlignment = 'Left'; $card.VerticalAlignment = 'Top'; $card.Margin = [Windows.Thickness]::new($esq, 64, 0, 0) }
    'Base'     { $card.HorizontalAlignment = 'Left'; $card.VerticalAlignment = 'Bottom'; $card.Margin = [Windows.Thickness]::new($esq, 0, 0, 64) }
  }
  Anima $card ([Windows.UIElement]::OpacityProperty) 1 120
}

function Refresh {
  $script:Dados = @(Get-Uso); $agora = Agora
  $ids = ($script:Dados | ForEach-Object { $_.Id }) -join '|'
  if ($ids -ne $script:Ids) {
    $linhas.Children.Clear()
    foreach ($e in $script:Dados) { [void]$linhas.Children.Add((Linha $e)) }
    $script:Ids = $ids; Dimensiona
  }
  foreach ($g in $linhas.Children) { AtualizaLinha $g ($script:Dados | Where-Object { $_.Id -eq $g.Tag } | Select-Object -First 1) $agora }
}
function Expande {
  $script:Aberto = $true; $script:Ultimo = Get-Date
  $mini.Visibility = 'Collapsed'; $painel.IsHitTestVisible = $true
  Anima $painel ([Windows.UIElement]::OpacityProperty) 1 180
  Anima $desl (PropSlide) 0 180
  Refresh
}
function Recolhe {
  $script:Aberto = $false; HideCard
  $painel.IsHitTestVisible = $false; $mini.Visibility = 'Visible'
  Anima $painel ([Windows.UIElement]::OpacityProperty) 0 160
  Anima $desl (PropSlide) $script:Fora 160
}
function Novo-Menu {
  $m = New-Object Windows.Controls.ContextMenu; $i = New-Object Windows.Controls.MenuItem
  $i.Header = 'Fechar o notch'; $i.Add_Click({ $w.Close() }); [void]$m.Items.Add($i); $m
}

$mini.Add_MouseLeftButtonDown({ if (-not (Arrasta)) { Expande } })   # clique abre; arrastar muda de borda/monitor
$painel.Add_MouseLeftButtonDown({ [void](Arrasta) })
$recolher.Add_MouseLeftButtonDown({ param($s, $ev) $ev.Handled = $true; Recolhe })
$mini.ContextMenu = Novo-Menu; $painel.ContextMenu = Novo-Menu
$linhas.Add_MouseMove({
  $g = $linhas.Children | Where-Object { $_.IsMouseOver } | Select-Object -First 1
  if (-not $g) { HideCard } elseif ($script:Hover -ne $g.Tag) { $script:Hover = $g.Tag; ShowCard $g }
})
$linhas.Add_MouseLeave({ HideCard })

$w.Add_SourceInitialized({   # nao rouba o foco do VS Code ao clicar, e fica fora do Alt+Tab
  $h = (New-Object Windows.Interop.WindowInteropHelper $w).Handle
  $est = [Win.Api]::GetWindowLong($h, -20)
  [void][Win.Api]::SetWindowLong($h, -20, ($est -bor 0x08000000 -bor 0x80))
})
$w.Add_Loaded({
  Carrega-Pos; Aplica-Lado; Posiciona; Expande
  if ($env:NOTCH_DEBUG) { $script:Hover = $script:Dados[0].Id; ShowCard $linhas.Children[0] }
})

$script:Tick = 0
$timer = New-Object Windows.Threading.DispatcherTimer
$timer.Interval = [TimeSpan]::FromMilliseconds(500)
$timer.Add_Tick({
  $script:Tick++
  if ($script:Tick % 20 -eq 0 -and -not $script:Arrastando) { Refresh }
  if ($script:Aberto -and -not $script:Arrastando -and -not $env:NOTCH_DEBUG) {
    if ($painel.IsMouseOver -or $painel.ContextMenu.IsOpen) { $script:Ultimo = Get-Date }
    elseif (((Get-Date) - $script:Ultimo).TotalSeconds -ge 4) { Recolhe }
  }
})
$timer.Start()
[void]$w.ShowDialog()
