# Cortex 2.3 - Yure Digital. Configura o escritório primeiro e depois instala tudo. Não exige administrador.
param(
    [string]$Respostas = '',            # JSON pronto, para instalação sem janela
    [string]$Claude = '',               # outra pasta .claude
    [string]$Escritorio = '',           # outra pasta para o Cortex Escritório
    [switch]$SemAtalhos,
    [switch]$SemBaixar,
    [switch]$SemClaudeCode
)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$aqui = Split-Path -Parent $MyInvocation.MyCommand.Path
$raiz = Split-Path -Parent $aqui
$pasta = $(if ($env:CORTEX_PASTA) { $env:CORTEX_PASTA } else { Join-Path $env:USERPROFILE 'Cortex' })
$env:CORTEX_PASTA = $pasta
$env:PYTHONUTF8 = '1'
if (-not $Claude) { $Claude = Join-Path $env:USERPROFILE '.claude' }
if (-not $Escritorio) { $Escritorio = Join-Path $env:USERPROFILE 'CortexEscritorio' }
$rascunho = Join-Path $pasta 'respostas-instalacao.json'
$config = Join-Path $pasta 'escritorio.json'
$programaLocal = Join-Path $raiz 'escritorio\instalar.py'
$temLocal = Test-Path -LiteralPath $programaLocal
$PYTHON_URL = 'https://www.python.org/ftp/python/3.13.12/python-3.13.12-amd64.exe'
$python = $null; $pythonArgs = @()

function Titulo($t) { Write-Host ''; Write-Host $t -ForegroundColor Cyan }
function Parar($t) { Write-Host ''; Write-Host $t -ForegroundColor Yellow; exit 1 }
function Ler-Json($caminho) { return [IO.File]::ReadAllText($caminho, [Text.Encoding]::UTF8) | ConvertFrom-Json }
function Gravar-Json($objeto, $caminho) {
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $caminho) | Out-Null
    [IO.File]::WriteAllText($caminho, ($objeto | ConvertTo-Json -Depth 6), (New-Object Text.UTF8Encoding $false))
}
function Perguntar($texto, $botoes, $icone) {
    Add-Type -AssemblyName System.Windows.Forms
    return [string][Windows.Forms.MessageBox]::Show($texto, 'Cortex 2.3', $botoes, $icone)
}

function Test-Python($comando, $prefixo) {
    # O aviso do atalho da Microsoft Store sai no stderr. A sondagem decide só pelo código de saída.
    $ErrorActionPreference = 'Continue'
    try {
        $global:LASTEXITCODE = 1
        & $comando @prefixo -c "import sys, sqlite3; sys.exit(0 if sys.version_info >= (3,10) else 1)" *> $null
        return ($LASTEXITCODE -eq 0)
    } catch { return $false }
}
function Achar-Python {
    foreach ($nome in 'py', 'python', 'python3') {
        if (-not (Get-Command $nome -ErrorAction SilentlyContinue)) { continue }
        $prefixo = @(); if ($nome -eq 'py') { $prefixo = @('-3') }
        if (Test-Python $nome $prefixo) { $script:python = $nome; $script:pythonArgs = $prefixo; return $true }
    }
    foreach ($padrao in "$env:LOCALAPPDATA\Programs\Python\Python3*\python.exe", "$env:ProgramFiles\Python3*\python.exe") {
        foreach ($achado in @(Get-Item -Path $padrao -ErrorAction SilentlyContinue | Sort-Object FullName -Descending)) {
            if (Test-Python $achado.FullName @()) { $script:python = $achado.FullName; $script:pythonArgs = @(); return $true }
        }
    }
    return $false
}
function Rodar-Python {
    # Junta saída e erro como texto. No PowerShell 5.1, redirecionar stderr com "Stop" derrubaria o instalador.
    param([string[]]$Lista)
    $ErrorActionPreference = 'Continue'
    $antes = [Console]::OutputEncoding
    try {
        [Console]::OutputEncoding = New-Object Text.UTF8Encoding $false
        $saida = & $script:python @($script:pythonArgs + $Lista) 2>&1 | ForEach-Object { [string]$_ }
        $codigo = $LASTEXITCODE
    } finally { [Console]::OutputEncoding = $antes }
    return [pscustomobject]@{ Codigo = $codigo; Texto = (($saida | Where-Object { $_ -notmatch '^\s*usage:' }) -join "`n") }
}
function Escrit([string[]]$Lista) { return Rodar-Python (@((Join-Path $raiz 'core\escritorio.py')) + $Lista) }
function Limpar-Erro($t) { return (($t -split "`n" | Where-Object { $_ -match '\[CONFERIR\]' } | Select-Object -First 1) -replace '^.*?\[CONFERIR\]\s*', '') }

function Achar-Claude {
    $c = Get-Command claude -ErrorAction SilentlyContinue
    if ($c) { return $c.Source }
    $p = Join-Path $env:USERPROFILE '.local\bin\claude.exe'
    if (Test-Path -LiteralPath $p) { return $p }
    return $null
}
function Incluir-NoPath($dir) {
    # Mantém variáveis como %USERPROFILE% do PATH do usuário, em vez de gravá-las expandidas.
    $k = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey('Environment', $true)
    try {
        $v = [string]$k.GetValue('Path', '', 'DoNotExpandEnvironmentNames')
        $tem = $v.Split(';') | Where-Object { $_ -and ([Environment]::ExpandEnvironmentVariables($_).TrimEnd('\') -eq $dir.TrimEnd('\')) }
        if (-not $tem) {
            $k.SetValue('Path', (($v.TrimEnd(';') + ';' + $dir).TrimStart(';')), 'ExpandString')
            # Uma alteração por esta via avisa o Windows de que o PATH mudou.
            [Environment]::SetEnvironmentVariable('CORTEX_AVISO', '1', 'User'); [Environment]::SetEnvironmentVariable('CORTEX_AVISO', $null, 'User')
        }
    } finally { $k.Close() }
    if (-not ($env:Path.Split(';') -contains $dir)) { $env:Path += ";$dir" }
}
function Criar-Atalho($claudeExe) {
    $s = New-Object -ComObject WScript.Shell
    $icone = Join-Path $pasta 'cortex.ico'
    Copy-Item -LiteralPath (Join-Path $aqui 'cortex.ico') -Destination $icone -Force
    foreach ($local in [Environment]::GetFolderPath('Desktop'), [Environment]::GetFolderPath('Programs')) {
        $a = $s.CreateShortcut((Join-Path $local 'Cortex.lnk'))
        $a.TargetPath = $env:ComSpec
        $a.Arguments = '/k ""' + $claudeExe + '""'
        $a.WorkingDirectory = $pasta
        $a.IconLocation = $icone
        $a.Description = 'Cortex no Claude Code'
        $a.Save()
    }
}

# ------------------------------------------------------------------ 1. escritório
Titulo '1 de 5  Configuração do escritório'
$r = $null; $manter = $false
if ($Respostas) {
    $r = Ler-Json $Respostas
} else {
    $inicial = $null
    if (Test-Path -LiteralPath $rascunho) {
        try { $inicial = Ler-Json $rascunho; Write-Host 'Recuperei as respostas da tentativa anterior.' } catch { $inicial = $null }
    } elseif (Test-Path -LiteralPath $config) {
        $d = $null
        try { $d = Ler-Json $config } catch { $d = $null }
        if ($d) {
            $q = Perguntar "O escritório de $($d.nome) já está configurado neste computador.`n`nQuer revisar os dados agora?`n`nSim: abre a configuração.`nNão: mantém tudo e só atualiza o Cortex." 'YesNoCancel' 'Question'
            if ($q -eq 'Cancel') { Parar 'Instalação cancelada. Nada foi alterado.' }
            if ($q -eq 'No') { $manter = $true }
            $modo = $(if ($d.timbrado -eq 'sem') { 'sem' } elseif (Test-Path -LiteralPath (Join-Path $pasta 'papel-timbrado.docx')) { 'manter' } else { 'arquivo' })
            $inicial = [pscustomobject]@{ dados = $d; timbrado = [pscustomobject]@{ modo = $modo }; modelos = @() }
        }
    }
    if ($manter) {
        $r = [pscustomobject]@{ dados = $null; timbrado = $null; modelos = @(); baixar = $true; local = (Test-Path -LiteralPath (Join-Path $Escritorio 'programa')) }
    } else {
        Write-Host 'Preencha a janela que abriu. A instalação começa depois dela.'
        $r = & (Join-Path $aqui 'janela.ps1') -Inicial $inicial -TemEscritorio $temLocal -Icone (Join-Path $aqui 'cortex.ico')
    }
}
if (-not $r) { Parar 'Configuração cancelada. Nada foi instalado. Abra o INSTALAR-CORTEX quando quiser continuar.' }
if (-not $manter) { Gravar-Json $r $rascunho }

# ------------------------------------------------------------------ 2. Python e gravação dos dados
Titulo '2 de 5  Preparação do computador'
if (Achar-Python) {
    Write-Host 'Python encontrado.'
} else {
    if ($SemBaixar -or -not $r.baixar) {
        Parar "Falta o Python 3.10 ou superior. Baixe em:`n$PYTHON_URL`nMarque 'Add python.exe to PATH', instale e abra o INSTALAR-CORTEX de novo.`nSuas respostas ficaram salvas."
    }
    Write-Host 'Baixando o Python do site oficial. Pode levar alguns minutos.'
    $exe = Join-Path ([IO.Path]::GetTempPath()) ('cortex-python-' + [guid]::NewGuid().ToString('N') + '.exe')
    try {
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
        Invoke-WebRequest -UseBasicParsing -Uri $PYTHON_URL -OutFile $exe
        $ass = Get-AuthenticodeSignature -LiteralPath $exe
        if ($ass.Status -ne 'Valid' -or $ass.SignerCertificate.Subject -notmatch 'Python Software Foundation') { throw 'a assinatura do arquivo baixado não confere' }
        $p = Start-Process -FilePath $exe -ArgumentList '/quiet InstallAllUsers=0 PrependPath=1 Include_launcher=1 InstallLauncherAllUsers=0 Include_test=0' -Wait -PassThru
        if ($p.ExitCode -ne 0 -and $p.ExitCode -ne 3010) { throw "o instalador do Python terminou com o código $($p.ExitCode)" }
    } catch {
        Parar "Não consegui instalar o Python: $($_.Exception.Message)`nBaixe em $PYTHON_URL , instale e abra o INSTALAR-CORTEX de novo.`nSuas respostas ficaram salvas."
    } finally { Remove-Item -LiteralPath $exe -Force -ErrorAction SilentlyContinue }
    if (-not (Achar-Python)) { Parar 'O Python foi instalado, mas ainda não responde. Reinicie o computador e abra o INSTALAR-CORTEX de novo. Suas respostas ficaram salvas.' }
    Write-Host 'Python instalado.'
}

$pendencias = @()
if (-not $manter) {
    $tmp = Join-Path ([IO.Path]::GetTempPath()) ('cortex-' + [guid]::NewGuid().ToString('N') + '.json')
    try {
        Gravar-Json $r.dados $tmp
        $x = Escrit @('salvar', '--dados', $tmp)
    } finally { Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue }
    if ($x.Codigo -ne 0) { Parar "Não consegui salvar os dados do escritório: $(Limpar-Erro $x.Texto)`nAbra o INSTALAR-CORTEX de novo para corrigir. Suas respostas ficaram salvas." }
    Write-Host 'Dados do escritório salvos.'

    $modo = [string]$r.timbrado.modo; $arquivo = [string]$r.timbrado.arquivo; $logo = [string]$r.timbrado.logo
    while ($modo -and $modo -ne 'manter') {
        $lista = switch ($modo) {
            'arquivo' { @('timbrado', $arquivo) }
            'gerar' { if ($logo) { @('timbrado', '--gerar', '--logo', $logo) } else { @('timbrado', '--gerar') } }
            default { @('timbrado', '--sem') }
        }
        $x = Escrit $lista
        if ($x.Codigo -eq 0) {
            Write-Host 'Papel timbrado definido.'
            foreach ($a in @(($x.Texto | ConvertFrom-Json).avisos)) { if ($a) { Write-Host "Aviso: $a" -ForegroundColor Yellow } }
            break
        }
        $motivo = Limpar-Erro $x.Texto
        if ($Respostas) { $pendencias += "Papel timbrado: $motivo"; break }
        $q = Perguntar "O papel timbrado não pôde ser usado: $motivo.`n`nSim: escolher outro arquivo.`nNão: montar um papel simples com os seus dados.`nCancelar: decidir depois, no primeiro acesso." 'YesNoCancel' 'Warning'
        if ($q -eq 'Yes') {
            $f = New-Object Windows.Forms.OpenFileDialog
            $f.Filter = 'Documento do Word (*.docx;*.dotx)|*.docx;*.dotx'; $f.Title = 'Papel timbrado em Word'
            if ($f.ShowDialog() -eq 'OK') { $modo = 'arquivo'; $arquivo = $f.FileName }
        } elseif ($q -eq 'No') { $modo = 'gerar'; $logo = '' }
        else { $pendencias += 'Papel timbrado: decidir no primeiro acesso, com /configurar.'; break }
    }
    foreach ($m in @($r.modelos)) {
        if (-not $m) { continue }
        $x = Escrit @('modelo', [string]$m)
        if ($x.Codigo -ne 0) { $pendencias += "Peça de referência $(Split-Path $m -Leaf): $(Limpar-Erro $x.Texto)" }
    }
    $x = Escrit @('teste')
    if ($x.Codigo -eq 0) { $folha = ($x.Texto | ConvertFrom-Json).arquivo } else { $folha = $null; $pendencias += "Folha de teste: $(Limpar-Erro $x.Texto)" }
    Remove-Item -LiteralPath $rascunho -Force -ErrorAction SilentlyContinue
}

# ------------------------------------------------------------------ 3. Cortex
Titulo '3 de 5  Cortex'
$x = Rodar-Python @((Join-Path $raiz 'scripts\install.py'), '--dest', $Claude)
if ($x.Codigo -ne 0) { Write-Host $x.Texto; Parar 'O Cortex não foi instalado. Feche o Claude e abra o INSTALAR-CORTEX de novo. Os dados do escritório ficaram salvos.' }
Write-Host 'Coordenador /prev, /configurar e as treze especialistas instalados.'
$volta = $x.Texto -split "`n" | Where-Object { $_ -match '^Backup pronto' } | Select-Object -First 1
if ($volta) { Write-Host $volta }

# ------------------------------------------------------------------ 4. Cortex Escritório
Titulo '4 de 5  Cortex Escritório'
if ($temLocal -and $r.local) {
    $lista = @($programaLocal, '--destino', $Escritorio, '--claude', $Claude, '--perfil', $config)
    if ($SemAtalhos) { $lista += '--sem-atalhos' }
    $x = Rodar-Python $lista
    if ($x.Codigo -eq 0) { Write-Host 'Cortex Escritório instalado. A senha é criada por você, na primeira abertura.' }
    else { $pendencias += 'Cortex Escritório: ' + (($x.Texto -split "`n" | Where-Object { $_ }) | Select-Object -Last 1) }
} else { Write-Host 'Não foi escolhido. Dá para instalar depois, abrindo este instalador de novo.' }

# ------------------------------------------------------------------ 5. Claude Code
Titulo '5 de 5  Claude Code'
$claudeExe = Achar-Claude
if ($claudeExe) { Write-Host 'Claude Code encontrado.' }
elseif ($SemClaudeCode) { Write-Host 'Etapa pulada.' }
elseif ($SemBaixar -or -not $r.baixar) { $pendencias += 'Claude Code: instalar pela página https://code.claude.com/docs/en/setup e entrar na sua conta.' }
else {
    Write-Host 'Instalando o Claude Code pelo instalador oficial. Pode levar alguns minutos.'
    $ErrorActionPreference = 'Continue'
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -Command '[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12; irm https://claude.ai/install.ps1 | iex'
    $ErrorActionPreference = 'Stop'
    $claudeExe = Achar-Claude
    if (-not $claudeExe) { $pendencias += 'Claude Code: a instalação automática falhou. Siga https://code.claude.com/docs/en/setup e abra este instalador de novo para criar o atalho.' }
}
if ($claudeExe) {
    if ($claudeExe -like (Join-Path $env:USERPROFILE '.local\bin\*')) { Incluir-NoPath (Join-Path $env:USERPROFILE '.local\bin') }
    if (-not $SemAtalhos) { try { Criar-Atalho $claudeExe } catch { $pendencias += "Atalho: $($_.Exception.Message)" } }
}

# ------------------------------------------------------------------ fim
Write-Host ''
Write-Host 'PRONTO.' -ForegroundColor Green
if ($folha) { Write-Host "1. Abra no Word e confira a folha de teste: $folha" } else { Write-Host '1. Os dados do escritório foram mantidos.' }
if ($claudeExe) {
    Write-Host '2. Abra o atalho Cortex na área de trabalho e entre na sua conta do Claude, se ele pedir.'
    Write-Host '3. Digite /prev e conte o caso. Para mudar vara, OAB ou papel timbrado, digite /configurar.'
}
if ($pendencias.Count) {
    Write-Host ''
    Write-Host 'FICOU PENDENTE:' -ForegroundColor Yellow
    foreach ($p in $pendencias) { Write-Host "- $p" }
}
if ($folha -and -not $Respostas) {
    if ((Perguntar 'O Cortex foi instalado. Abrir agora a folha de teste?' 'YesNo' 'Information') -eq 'Yes') {
        try { Start-Process -FilePath $folha } catch { Write-Host "Abra pelo Explorador: $folha" }
    }
}
exit 0
