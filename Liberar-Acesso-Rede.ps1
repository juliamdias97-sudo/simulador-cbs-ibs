# Liberar-Acesso-Rede.ps1
# Permite que outros computadores da MESMA REDE (rede privada do escritorio/casa)
# usem o Simulador CBS/IBS que roda neste computador.
# Rode UMA VEZ. Ele pede permissao de Administrador sozinho.
# Para desfazer: rode de novo com -Remover   (ex.: botao direito > Executar com PowerShell
# nao aceita parametros; use:  powershell -File .\Liberar-Acesso-Rede.ps1 -Remover)

param([switch]$Remover)

$nomeRegra = "Calculadora RTC (porta 8080)"
$porta = 8080

# Pede elevacao (Administrador) se necessario
$admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $admin) {
    $argumentos = "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`""
    if ($Remover) { $argumentos += " -Remover" }
    Start-Process powershell -Verb RunAs -ArgumentList $argumentos
    exit 0
}

if ($Remover) {
    Remove-NetFirewallRule -DisplayName $nomeRegra -ErrorAction SilentlyContinue
    Write-Host "Acesso pela rede REMOVIDO. So este computador usa a calculadora." -ForegroundColor Yellow
    Read-Host "Pressione Enter para fechar"
    exit 0
}

if (Get-NetFirewallRule -DisplayName $nomeRegra -ErrorAction SilentlyContinue) {
    Write-Host "O acesso pela rede ja estava liberado." -ForegroundColor Green
} else {
    # Somente perfil "Privado": NAO libera em redes publicas (cafe, aeroporto, hotel)
    New-NetFirewallRule -DisplayName $nomeRegra -Direction Inbound -Protocol TCP `
        -LocalPort $porta -Action Allow -Profile Private | Out-Null
    Write-Host "Acesso pela rede LIBERADO (somente redes privadas)." -ForegroundColor Green
}

# Mostra os enderecos que a equipe deve usar
$ips = @(Get-NetIPAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue |
    Where-Object { $_.IPAddress -notlike "127.*" -and $_.IPAddress -notlike "169.254.*" } |
    Select-Object -ExpandProperty IPAddress)

Write-Host ""
Write-Host "Com a calculadora ligada, a equipe acessa pelo navegador:" -ForegroundColor Cyan
foreach ($ip in $ips) { Write-Host "   http://${ip}:$porta/api/simulador.html" -ForegroundColor Cyan }
Write-Host ""
Write-Host "Dicas:" -ForegroundColor DarkGray
Write-Host " - A rede do Windows precisa estar como 'Privada' (Configuracoes > Rede > propriedades)." -ForegroundColor DarkGray
Write-Host " - Este computador precisa ficar ligado com a janela da calculadora aberta." -ForegroundColor DarkGray
Write-Host " - A calculadora nao tem senha: so libere em redes de confianca." -ForegroundColor DarkGray
Read-Host "Pressione Enter para fechar"
