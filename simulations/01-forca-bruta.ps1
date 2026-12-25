# Simulacao 01 - Forca bruta (MITRE ATT&CK T1110)
# Faz 12 tentativas de login com um usuario que NAO existe.
# Usar somente no proprio computador, em ambiente de estudo.
# Executar no PowerShell do Windows, como administrador.

# Garante que o Windows registre as falhas de login (evento 4625)
auditpol /set /subcategory:"{0CCE9215-69AE-11D9-BED3-505054503030}" /failure:enable

1..12 | ForEach-Object {
  $n = $_
  $senha = ConvertTo-SecureString "SenhaErrada$n" -AsPlainText -Force
  $cred = New-Object System.Management.Automation.PSCredential("invasor_teste", $senha)
  try { Start-Process cmd.exe "/c exit" -Credential $cred -WorkingDirectory C:\Windows -ErrorAction Stop }
  catch { "Tentativa $n - acesso negado" }
}

# Conta as falhas registradas nos ultimos 5 minutos
(Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4625; StartTime=(Get-Date).AddMinutes(-5)}).Count
