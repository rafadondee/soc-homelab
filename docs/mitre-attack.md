# Mapa do MITRE ATT&CK

O **MITRE ATT&CK** é um catálogo mundial de técnicas usadas por invasores. Cada técnica tem um código, e assim analistas do mundo todo falam a mesma língua.

## Técnicas simuladas e detectadas

| Objetivo do invasor | Técnica | Em palavras simples | Onde |
|---|---|---|---|
| Descobrir senhas (*Credential Access*) | [T1110](https://attack.mitre.org/techniques/T1110/) Brute Force | Testar senhas até acertar | [INC-002](../incidents/INC-002-forca-bruta.md) |
| Garantir a volta (*Persistence*) | [T1136.001](https://attack.mitre.org/techniques/T1136/001/) Create Account: Local Account | Criar uma conta própria | [INC-004](../incidents/INC-004-conta-administradora.md) |
| Garantir a volta e ganhar poder (*Persistence, Privilege Escalation*) | [T1098](https://attack.mitre.org/techniques/T1098/) Account Manipulation | Tornar a conta administradora | [INC-004](../incidents/INC-004-conta-administradora.md) |
| Conhecer o ambiente (*Discovery*) | [T1033](https://attack.mitre.org/techniques/T1033/) System Owner/User Discovery | "Quem sou eu aqui?" (`whoami`) | [Teste do Sysmon](setup.md#5-sysmon-no-windows) |
| Conhecer o ambiente (*Discovery*) | [T1087.001](https://attack.mitre.org/techniques/T1087/001/) Account Discovery: Local Account | "Que contas existem?" (`net user`) | [Teste do Sysmon](setup.md#5-sysmon-no-windows) |
| Conhecer o ambiente (*Discovery*) | [T1069.001](https://attack.mitre.org/techniques/T1069/001/) Permission Groups Discovery: Local Groups | "Que grupos existem?" (`net localgroup`) | [Teste do Sysmon](setup.md#5-sysmon-no-windows) |

## Hipóteses investigadas e descartadas

Alertas reais do laboratório que poderiam indicar estas técnicas, mas eram inofensivos.

| Técnica | Suspeita | O que era | Onde |
|---|---|---|---|
| [T1562.001](https://attack.mitre.org/techniques/T1562/001/) Impair Defenses | Malware bloqueando o antivírus | Provavelmente entradas de um programa da McAfee | [INC-001](../incidents/INC-001-hosts-mcafee.md) |
| [T1059.001](https://attack.mitre.org/techniques/T1059/001/) PowerShell | PowerShell criando arquivo malicioso | Arquivo temporário do próprio PowerShell | [INC-003](../incidents/INC-003-powershell-arquivo-temporario.md) |
| [T1546.011](https://attack.mitre.org/techniques/T1546/011/) Application Shimming | Invasor se escondendo no banco de compatibilidade | Serviço do próprio Windows | [INC-004](../incidents/INC-004-conta-administradora.md) |

O código T1110 foi informado pelo próprio alerta do Wazuh. Os demais foram atribuídos na análise, comparando o comportamento com a descrição de cada técnica.
