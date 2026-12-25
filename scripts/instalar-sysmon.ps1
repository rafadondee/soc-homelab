# Instala o Sysmon e liga os registros dele ao agente Wazuh.
# Executar no PowerShell do Windows, como administrador.
# Para remover o Sysmon depois: C:\Tools\Sysmon\Sysmon64.exe -u
$ErrorActionPreference = 'Stop'

$admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $admin) { throw 'Abra o Terminal como administrador e rode de novo.' }

$pasta  = 'C:\Tools\Sysmon'
$exe    = "$pasta\Sysmon64.exe"
$config = "$pasta\sysmonconfig.xml"
$ossec  = 'C:\Program Files (x86)\ossec-agent\ossec.conf'
if (-not (Test-Path $ossec)) { throw 'Agente Wazuh nao encontrado.' }
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$ProgressPreference = 'SilentlyContinue'

'1/4 Baixando o Sysmon (Microsoft) e a configuracao da comunidade...'
New-Item -ItemType Directory -Force $pasta | Out-Null
Invoke-WebRequest https://download.sysinternals.com/files/Sysmon.zip -OutFile "$pasta\Sysmon.zip" -UseBasicParsing
Expand-Archive "$pasta\Sysmon.zip" $pasta -Force
Invoke-WebRequest https://raw.githubusercontent.com/SwiftOnSecurity/sysmon-config/master/sysmonconfig-export.xml -OutFile $config -UseBasicParsing

'2/4 Conferindo a assinatura digital da Microsoft...'
$ass = Get-AuthenticodeSignature $exe
if ($ass.Status -ne 'Valid' -or $ass.SignerCertificate.Subject -notmatch 'O=Microsoft Corporation') { throw 'Assinatura invalida. Instalacao cancelada.' }

'3/4 Instalando o Sysmon...'
$ErrorActionPreference = 'Continue'
if (Get-Service Sysmon64 -ErrorAction SilentlyContinue) { & $exe -c $config 2>&1 | Out-Null }
else { & $exe -accepteula -i $config 2>&1 | Out-Null }
$ErrorActionPreference = 'Stop'
if ((Get-Service Sysmon64).Status -ne 'Running') { throw 'O Sysmon nao iniciou.' }

'4/4 Ligando o Sysmon ao Wazuh...'
$canal = 'Microsoft-Windows-Sysmon/Operational'
if (-not (Select-String -Path $ossec -Pattern $canal -SimpleMatch -Quiet)) {
  Copy-Item $ossec "$ossec.antes-do-sysmon"
  $bloco = @(
    ''
    '<ossec_config>'
    '  <localfile>'
    "    <location>$canal</location>"
    '    <log_format>eventchannel</log_format>'
    '  </localfile>'
    '</ossec_config>'
  )
  Add-Content -Path $ossec -Value $bloco -Encoding ascii
}
Restart-Service WazuhSvc
Start-Sleep 5

''
'RESULTADO'
Get-Service Sysmon64, WazuhSvc | Select-Object Name, Status | Format-Table -AutoSize | Out-String
"Eventos do Sysmon ja registrados: " + @(Get-WinEvent -LogName $canal -MaxEvents 50 -ErrorAction SilentlyContinue).Count
