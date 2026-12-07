# Dados do notch: uso de Claude, Codex e Gemini.
# Fonte principal: servidor local do Habblaud (127.0.0.1). Sem credenciais, sem internet.
# Sem o servidor: so o Claude, lido dos arquivos que o mod do Habblaud grava; Codex e Gemini ficam "sem dados".
$script:Base = 'http://127.0.0.1:' + $(if ($env:HABBLAUD_PORT) { $env:HABBLAUD_PORT } else { 4747 })
$script:Online = $false
$script:StaleMs = 30 * 60 * 1000   # mesma regra do Habblaud: mais de 30 min = desatualizado

function Test-Habblaud {
  try { $null = Invoke-WebRequest "$script:Base/api/health" -UseBasicParsing -TimeoutSec 2; $true } catch { $false }
}

# O servidor nao sobe sozinho com o Windows; sem ele nao ha Codex nem Gemini. Sobe so se estiver fora do ar.
# Pasta do Habblaud: HABBLAUD_DIR, ou %USERPROFILE%\Tools\habblaud. NOTCH_NO_START=1 desliga o inicio automatico.
function Start-Habblaud {
  if ($env:NOTCH_NO_START) { return }
  $dir = if ($env:HABBLAUD_DIR) { $env:HABBLAUD_DIR } else { Join-Path $env:USERPROFILE 'Tools\habblaud' }
  $node = (Get-Command node -ErrorAction SilentlyContinue).Source
  if (-not $node -or -not (Test-Path (Join-Path $dir 'dist\server\index.js'))) { return }
  Start-Process -FilePath $node -ArgumentList 'dist/server/index.js' -WorkingDirectory $dir -NoNewWindow `
    -RedirectStandardOutput (Join-Path $dir 'server.stdout.log') -RedirectStandardError (Join-Path $dir 'server.stderr.log')
}

function Janela($pct, $resetMs, $tokens) {
  if ($null -eq $pct -or $null -eq $resetMs) { return $null }
  [pscustomobject]@{ Pct = [Math]::Max(0, [Math]::Min(100, [double]$pct)); Reset = [double]$resetMs; Tokens = $tokens }
}

# Gemini: % = tokens usados / limite, a mesma conta do Habblaud (limite padrao dele quando a conta nao informa)
function JanelaGemini($g, $limitePadrao) {
  if (-not $g) { return $null }
  $lim = if ($g.limitTokens -gt 0) { [double]$g.limitTokens } else { $limitePadrao }
  $tok = [double]$g.tokensIn + [double]$g.tokensOut
  Janela ($tok / $lim * 100) $g.resetsAt $tok
}

function Entrada($a) {
  $u = $a.usage
  $prov = if ($a.provider) { $a.provider } else { 'claude' }
  if ($prov -eq 'gemini') {
    $five = JanelaGemini $u.geminiFiveHour 100000000; $week = JanelaGemini $u.geminiSevenDay 430000000
  } else {
    $five = if ($u.fiveHour) { Janela $u.fiveHour.utilization $u.fiveHour.resetsAt $null }
    $week = if ($u.sevenDay) { Janela $u.sevenDay.utilization $u.sevenDay.resetsAt $null }
  }
  [pscustomobject]@{ Id = $a.id; Prov = $prov; Nome = $a.name; Plano = $a.plan; Five = $five; Week = $week
    Fetched = $u.fetchedAt; Stale = ($a.usageStatus -ne 'ok'); Estimado = ($prov -eq 'gemini') }
}

function Vazio($id, $prov, $nome) {
  [pscustomobject]@{ Id = $id; Prov = $prov; Nome = $nome; Plano = $null; Five = $null; Week = $null; Fetched = $null; Stale = $true; Estimado = $false }
}

function De-Arquivos {
  $best = $null
  $usage = if ($env:HABBLAUD_USAGE_DIR) { $env:HABBLAUD_USAGE_DIR } else { Join-Path $env:USERPROFILE '.habblaud\usage' }
  foreach ($f in Get-ChildItem $usage -Filter '*.json' -Force -ErrorAction SilentlyContinue) {
    try { $j = Get-Content $f.FullName -Raw -Encoding UTF8 | ConvertFrom-Json } catch { continue }   # arquivo em escrita: ignora
    if ($j.fetchedAt -and (-not $best -or [double]$j.fetchedAt -gt [double]$best.fetchedAt)) { $best = $j }
  }
  $c = Vazio '.claude' 'claude' 'Claude'
  if ($best) {
    if ($best.five_hour) { $c.Five = Janela $best.five_hour.utilization ([double]$best.five_hour.resets_at * 1000) $null }
    if ($best.seven_day) { $c.Week = Janela $best.seven_day.utilization ([double]$best.seven_day.resets_at * 1000) $null }
    $c.Fetched = $best.fetchedAt
    $c.Stale = ([DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds() - [double]$best.fetchedAt) -gt $script:StaleMs
  }
  @($c, (Vazio '.codex' 'codex' 'Codex'), (Vazio '.gemini' 'gemini' 'Gemini'))
}

function Get-Uso {
  try {
    $o = (Invoke-WebRequest "$script:Base/api/snapshot" -UseBasicParsing -TimeoutSec 3).Content | ConvertFrom-Json
    $script:Online = $true
    $ordem = @{ claude = 0; codex = 1; gemini = 2 }
    return @($o.accounts | ForEach-Object { Entrada $_ } | Sort-Object { $ordem[$_.Prov] }, Id)
  } catch {
    $script:Online = $false
    return De-Arquivos
  }
}
