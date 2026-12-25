# INC-002: Tentativa de força bruta no Windows (simulação)

| Campo | Valor |
|---|---|
| **Data** | 25/12/2026 |
| **Analista** | Rafael Dondé |
| **Ativo** | `windows-host` (Windows 11, agente Wazuh 001) |
| **Fonte** | Wazuh 4.14, log de Segurança do Windows (evento 4625) |
| **Regra** | 60204, nível 10 |
| **MITRE ATT&CK** | T1110, *Brute Force* |
| **Classificação** | Verdadeiro positivo, gerado por uma simulação autorizada |
| **Impacto** | Nenhum: não houve acesso |
| **Status** | Encerrado |

> Este ataque foi simulado por mim, no meu próprio computador, para testar se o laboratório conseguiria detectá-lo.

## 1. Resumo

Foram feitas 12 tentativas de login em menos de um segundo, com senhas diferentes e um usuário que não existe. O Wazuh registrou todas e, ao perceber a repetição, gerou um alerta mais grave. Nenhuma tentativa teve sucesso.

## 2. O que é força bruta

É testar uma senha atrás da outra até acertar, como alguém experimentando várias chaves na mesma porta. Normalmente é feito por um programa.

## 3. O que o Wazuh mostrou

| Alerta | Nível | Quantidade | Significado |
|---|---|---|---|
| Logon Failure (regra 60122) | 5 | 11 | Uma senha errada. Sozinha, é comum |
| Multiple Windows Logon Failures (regra 60204) | 10 | 1 | Muitas falhas em pouco tempo. Suspeito |

A regra 60204 trabalha com **correlação**: ela junta vários eventos pequenos (o alerta mostra frequência 8) e entende que, juntos, eles indicam um ataque.

![Lista de alertas no Wazuh](../evidences/04-INC-002-forca-bruta.png)

## 4. Investigação

| Pergunta | Resposta | Onde estava |
|---|---|---|
| Alguém entrou? | Não. A lista não mostra login com sucesso depois das falhas | Lista de alertas |
| Qual conta foi atacada? | `invasor_teste` | `targetUserName` |
| A conta existe? | Não | `subStatus: 0xc0000064` |
| De onde veio? | Do próprio computador | `ipAddress: ::1` |
| Quem executou? | A conta de usuário do próprio computador | `subjectUserName` |
| Foi uma pessoa digitando? | Não. Foram 12 tentativas em menos de 1 segundo | Horários dos alertas |

![Origem da tentativa](../evidences/05-INC-002-origem.png)

![Regra e técnica do MITRE ATT&CK](../evidences/06-INC-002-regra-mitre.png)

## 5. Conclusão

O laboratório detectou corretamente a força bruta. A origem local e a conta usada confirmam que a atividade foi a simulação planejada.

## 6. Se fosse um ataque real

1. **Verificar o impacto:** confirmar se houve login com sucesso depois das falhas.
2. **Investigar:** identificar a origem e a conta atacada. Como a origem aqui é o próprio computador, seria preciso descobrir qual programa fez as tentativas, porque o invasor já poderia estar dentro.
3. **Conter:** bloquear a origem e isolar o computador, se necessário.
4. **Remediar:** trocar a senha da conta, ativar a confirmação em duas etapas e limitar o número de tentativas.
5. **Documentar** o que aconteceu.

## 7. Limitações

- O alerta mostra o `svchost.exe`, um processo do Windows que atendeu ao pedido de login. Ele não revela qual programa fez as tentativas. O Sysmon deve ajudar a responder isso.
- A simulação foi local. Um ataque pela rede deixaria outro endereço de origem.

## 8. Como reproduzir

Script usado: [`simulations/01-forca-bruta.ps1`](../simulations/01-forca-bruta.ps1)

## 9. O que aprendi

Aprendi que o MITRE ATT&CK é um catálogo de técnicas de ataque que o pessoal de cibersegurança usa como referência, e que cada técnica tem um código. O meu alerta retornou o T1110, *Brute Force*, que é justamente o que testei: alguém tentando forçar a entrada em um sistema com várias tentativas em poucos segundos.

Também aprendi a olhar o nível dos alertas. No Wazuh, os de nível 7 para cima já merecem mais atenção, e a gravidade aumenta a partir do 12. E, mais uma vez, vi que é bom conferir por mais de uma via: a lista mostrou que houve um ataque, mas foi nos detalhes do alerta que encontrei a conta e a origem.

Neste teste, a origem era o meu próprio computador. Se o ataque viesse de outra máquina, seria ainda mais preocupante para mim, porque significaria alguém de fora tentando entrar.
