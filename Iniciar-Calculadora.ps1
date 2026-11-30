# Iniciar-Calculadora.ps1
# Liga a Calculadora RTC (Receita Federal) e abre o Simulador CBS/IBS no navegador.
# O arquivo simulador.html deve ficar na mesma pasta deste script.

$swagger = "http://localhost:8080/api/swagger-ui.html"
$app     = "http://localhost:8080/api/simulador.html"

# 1. Localiza a pasta do projeto
#    (usa a pasta deste script, se ele estiver dentro do projeto; senao, Documentos)
if (Test-Path (Join-Path $PSScriptRoot "mvnw.cmd")) {
    $projeto = $PSScriptRoot
} else {
    $projeto = Join-Path $env:USERPROFILE "Documents\calculadora-rtc-regime-regular"
}

if (-not (Test-Path (Join-Path $projeto "mvnw.cmd"))) {
    Write-Host "Nao encontrei a calculadora em: $projeto" -ForegroundColor Red
    Write-Host "Coloque este arquivo dentro da pasta do projeto ou ajuste o caminho no script."
    Read-Host "Pressione Enter para sair"
    exit 1
}

Set-Location $projeto
$host.UI.RawUI.WindowTitle = "Calculadora RTC - NAO FECHE esta janela"

# 2. Instala/atualiza o simulador dentro da calculadora
#    - src\main\resources\static  -> vale nas proximas vezes que ligar
#    - target\classes\static      -> vale na hora, mesmo com a calculadora ja ligada
$origem = Join-Path $PSScriptRoot "simulador.html"
$temSimulador = $false
if (Test-Path $origem) {
    $hashOrigem = (Get-FileHash $origem).Hash
    # ?v=... faz o navegador baixar a versao nova (evita ficar com a copia antiga em cache)
    $app = "$app" + "?v=" + $hashOrigem.Substring(0, 8)
    foreach ($pasta in @("src\main\resources\static", "target\classes\static")) {
        if ($pasta -like "target*" -and -not (Test-Path ".\target\classes")) { continue }
        $destino = Join-Path (Join-Path $projeto $pasta) "simulador.html"
        if (-not (Test-Path $destino) -or (Get-FileHash $destino).Hash -ne $hashOrigem) {
            New-Item -ItemType Directory -Force (Split-Path $destino) | Out-Null
            Copy-Item $origem $destino -Force
            Write-Host "Simulador atualizado em $pasta" -ForegroundColor DarkGray
        }
    }
    $temSimulador = $true
} else {
    Write-Host "Aviso: simulador.html nao esta ao lado deste script. Vou abrir o Swagger." -ForegroundColor Yellow
}
if ($temSimulador) {
    Write-Host "Simulador versao: $((Select-String -Path $origem -Pattern 'vers.o [^<]+' -Encoding UTF8 | Select-Object -First 1).Matches.Value)" -ForegroundColor DarkGray
}

# 3. Se a calculadora ja estiver ligada, so abre o navegador
try {
    Invoke-WebRequest $swagger -UseBasicParsing -TimeoutSec 2 | Out-Null
    Write-Host "A calculadora ja esta ligada. Abrindo o navegador..." -ForegroundColor Green
    $abrir = $swagger
    if ($temSimulador) {
        try { Invoke-WebRequest $app -UseBasicParsing -TimeoutSec 2 | Out-Null; $abrir = $app } catch { }
    }
    Start-Process $abrir
    Start-Sleep 3
    exit 0
} catch { }

# 4. Confere se o banco de dados existe
if (-not (Test-Path ".\calculadora\db\calculadora-pro.db")) {
    Write-Host "Banco de dados nao encontrado. Gerando agora (pode levar alguns minutos)..." -ForegroundColor Yellow
    New-Item -ItemType Directory -Force ".\calculadora\db" | Out-Null
    & .\mvnw.cmd flyway:migrate "-Dflyway.configFiles=flyway\flyway-pro.conf" --batch-mode --errors
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Falha ao gerar o banco de dados." -ForegroundColor Red
        Read-Host "Pressione Enter para sair"
        exit 1
    }
}

# 5. Em segundo plano: espera a calculadora responder e abre o navegador
#    (abre o simulador; se por algum motivo ele nao estiver disponivel, abre o Swagger)
Start-Job -ArgumentList $swagger, $app, $temSimulador -ScriptBlock {
    param($sw, $ap, $temApp)
    for ($i = 0; $i -lt 150; $i++) {
        try {
            Invoke-WebRequest $sw -UseBasicParsing -TimeoutSec 2 | Out-Null
            $abrir = $sw
            if ($temApp) {
                try { Invoke-WebRequest $ap -UseBasicParsing -TimeoutSec 2 | Out-Null; $abrir = $ap } catch { }
            }
            Start-Process $abrir
            break
        } catch {
            Start-Sleep -Seconds 2
        }
    }
} | Out-Null

# 6. Liga a calculadora
Write-Host ""
Write-Host "Ligando a calculadora... o navegador abre sozinho quando estiver pronta." -ForegroundColor Cyan
Write-Host "Simulador: $app" -ForegroundColor Cyan
Write-Host "Swagger:   $swagger" -ForegroundColor DarkGray
if (Get-NetFirewallRule -DisplayName "Calculadora RTC (porta 8080)" -ErrorAction SilentlyContinue) {
    $ips = @(Get-NetIPAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue |
        Where-Object { $_.IPAddress -notlike "127.*" -and $_.IPAddress -notlike "169.254.*" } |
        Select-Object -ExpandProperty IPAddress)
    foreach ($ip in $ips) { Write-Host "Pela rede: http://${ip}:8080/api/simulador.html" -ForegroundColor Green }
}
Write-Host "Para DESLIGAR: clique nesta janela e aperte Ctrl + C." -ForegroundColor Cyan
Write-Host ""

& .\mvnw.cmd spring-boot:run "-Dspring-boot.run.profiles=offline"

Write-Host ""
Write-Host "Calculadora desligada." -ForegroundColor Yellow
Read-Host "Pressione Enter para fechar"
