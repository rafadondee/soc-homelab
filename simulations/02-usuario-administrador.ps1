# Simulacao 02 - Conta criada e promovida a administrador
# MITRE ATT&CK: T1136.001 (criar conta local) e T1098 (manipular conta)
# Usar somente no proprio computador, em ambiente de estudo.
# Executar no PowerShell do Windows, como administrador. A conta e apagada no final.

$admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $admin) { 'Abra o Terminal como administrador e rode de novo.'; return }

$conta = 'suporte_teste'
if (Get-LocalUser $conta -ErrorAction SilentlyContinue) { "A conta $conta ja existe. Nada foi feito."; return }

# Senha aleatoria, que nao e mostrada nem guardada
$senha = 'Aa1-' + ([guid]::NewGuid().ToString('N').Substring(0, 10))
# Descobre o nome do grupo de administradores em qualquer idioma do Windows
$grupo = (Get-LocalGroup -SID 'S-1-5-32-544').Name

try {
  '1/3 Criando a conta...'
  net user $conta $senha /add
  Start-Sleep 5
  '2/3 Transformando em administrador...'
  net localgroup $grupo $conta /add
  Start-Sleep 20
}
finally {
  '3/3 Apagando a conta...'
  net user $conta /delete
}

if (Get-LocalUser $conta -ErrorAction SilentlyContinue) { "ATENCAO: a conta $conta ainda existe. Apague com: net user $conta /delete" }
else { 'PRONTO. A conta foi apagada.' }
