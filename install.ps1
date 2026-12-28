# Cortex 2.3 - Yure Digital. Instala so as skills, pelo terminal. Para a instalacao completa, use INSTALAR-CORTEX.bat.
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$installer = Join-Path $root "scripts/install.py"

function Test-Python($command, $prefix) {
    # No PowerShell 5.1, o aviso do atalho da Microsoft Store (stderr) vira erro fatal com "Stop".
    # Por isso a sondagem roda com "Continue" e decide so pelo codigo de saida.
    $ErrorActionPreference = "Continue"
    try {
        $global:LASTEXITCODE = 1
        & $command @prefix -c "import sys; sys.exit(0 if sys.version_info >= (3,10) else 1)" *> $null
        return ($LASTEXITCODE -eq 0)
    } catch {
        return $false
    }
}

$pythonCommand = $null
$pythonArguments = @()
foreach ($candidate in @("py", "python", "python3")) {
    if (-not (Get-Command $candidate -ErrorAction SilentlyContinue)) { continue }
    $prefix = @()
    if ($candidate -eq "py") { $prefix = @("-3") }
    if (Test-Python $candidate $prefix) {
        $pythonCommand = $candidate
        $pythonArguments = $prefix
        break
    }
}

# Python instalado sem "Add python.exe to PATH": procurar nas pastas padrao.
if (-not $pythonCommand) {
    foreach ($pattern in @("$env:LOCALAPPDATA\Programs\Python\Python3*\python.exe", "$env:ProgramFiles\Python3*\python.exe")) {
        foreach ($found in @(Get-Item -Path $pattern -ErrorAction SilentlyContinue)) {
            if (Test-Python $found.FullName @()) { $pythonCommand = $found.FullName; break }
        }
        if ($pythonCommand) { break }
    }
}

if (-not $pythonCommand) {
    Write-Host "FALTA O PYTHON 3.10 OU SUPERIOR NESTE COMPUTADOR." -ForegroundColor Yellow
    Write-Host ""
    Write-Host "1. Baixe por este link direto:"
    Write-Host "   https://www.python.org/ftp/python/3.12.10/python-3.12.10-amd64.exe"
    Write-Host "2. Abra o arquivo, marque 'Add python.exe to PATH' e clique em Install Now."
    Write-Host "3. Feche esta janela e rode a instalacao novamente."
    Write-Host ""
    Write-Host "Nada foi alterado no seu computador."
    exit 1
}

& $pythonCommand @pythonArguments $installer @args
$result = $LASTEXITCODE

if ($result -eq 0 -and -not (Get-Command claude -ErrorAction SilentlyContinue)) {
    Write-Host ""
    Write-Host "O CORTEX FOI COPIADO, MAS FALTA UM PASSO NO CLAUDE CODE. Abra o PowerShell e cole:" -ForegroundColor Yellow
    if (-not (Test-Path "$env:USERPROFILE\.local\bin\claude.exe")) {
        Write-Host '   irm https://claude.ai/install.ps1 | iex'
        Write-Host "Quando terminar, cole tambem:"
    }
    Write-Host '   [Environment]::SetEnvironmentVariable(''PATH'', [Environment]::GetEnvironmentVariable(''PATH'',''User'') + ";$env:USERPROFILE\.local\bin", ''User'')'
    Write-Host "Feche o PowerShell, abra de novo e digite: claude"
}
exit $result
