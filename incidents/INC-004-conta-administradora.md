# INC-004: Conta criada e transformada em administradora (simulação)

| Campo | Valor |
|---|---|
| **Data** | 25/12/2026 |
| **Analista** | Rafael Dondé |
| **Ativo** | `windows-host` (Windows 11, agente Wazuh 001) |
| **Fonte** | Wazuh 4.14, log de Segurança do Windows |
| **Regras** | 60109 (nível 8), 60154 (nível 12) e 60111 (nível 8) |
| **MITRE ATT&CK** | T1136.001, *Create Account: Local Account*, e T1098, *Account Manipulation* |
| **Classificação** | Verdadeiro positivo, gerado por uma simulação autorizada |
| **Impacto** | Nenhum: a conta de teste foi apagada |
| **Status** | Encerrado |

> Este ataque foi simulado por mim, no meu próprio computador, para testar se o laboratório conseguiria detectá-lo.

## 1. Resumo

Uma conta chamada `suporte_teste` foi criada, virou administradora 5 segundos depois e foi apagada após 20 segundos. O Wazuh registrou cada passo e deu a gravidade mais alta, nível 12, à mudança no grupo de administradores.

## 2. Por que isso é perigoso

Um invasor que consegue entrar uma vez sabe que a porta pode ser trancada. Por isso, ele cria uma conta própria, com um nome que não chama atenção, e dá a ela poder total. É como fazer uma cópia da chave. Essa estratégia se chama **persistência**.

## 3. Linha do tempo (horário de Brasília)

| Horário | O que aconteceu | Nível |
|---|---|---|
| 17:19:49 | Conta criada | 8 |
| 17:19:49 | Conta entra no grupo de usuários comuns | 5 |
| **17:19:55** | **Conta entra no grupo de administradores** | **12** |
| 17:20:15 | Conta sai do grupo de usuários comuns | 5 |
| 17:20:15 | Conta sai do grupo de administradores | 12 |
| 17:20:15 | Conta apagada | 8 |

![Alertas da conta suspeita](../evidences/11-INC-004-conta-administradora.png)

## 4. Investigação

Naquele momento havia mais de 2 mil alertas no painel. Para achar os que importavam, filtrei pelos códigos de evento do Windows:

```
data.win.system.eventID: (4720 or 4732 or 4733 or 4726)
```

| Código | Significado |
|---|---|
| 4720 | Conta criada |
| 4732 | Conta adicionada a um grupo |
| 4733 | Conta removida de um grupo |
| 4726 | Conta apagada |

**O que torna a sequência suspeita:** criar uma conta é comum. Criar, dar poder total em 5 segundos e apagar logo depois não é.

## 5. Um alerta paralelo de nível 12

Durante a análise, apareceu outro alerta grave que não fazia parte do teste: *Application Compatibility Database launched* (regra 92058). Invasores já usaram esse recurso do Windows para se esconder (T1546.011).

| Pergunta | Resposta |
|---|---|
| Qual programa rodou? | `C:\Windows\System32\sdbinst.exe`, do próprio Windows |
| Quem o abriu? | O serviço `PcaSvc`, o Assistente de Compatibilidade de Programas do Windows |

**Conclusão:** positivo benigno. É o serviço do Windows responsável por essa tarefa fazendo o trabalho dele.

![Detalhe do alerta paralelo](../evidences/12-INC-004-alerta-paralelo.png)

## 6. Se fosse um ataque real

1. **Verificar o impacto:** descobrir se a conta foi usada para entrar e o que ela fez.
2. **Investigar:** identificar quem criou a conta e a partir de qual programa.
3. **Conter:** desativar a conta e isolar o computador.
4. **Remediar:** apagar a conta, trocar a senha de quem a criou e procurar outras contas desconhecidas.
5. **Documentar** o caso e revisar quem tem permissão de administrador.

## 7. Limitações

- O nome da conta e a autoria vêm do script da simulação. Neste caso, não abri os detalhes de cada alerta para confirmá-los no Wazuh.
- No alerta paralelo, não registrei o comando completo executado, só o programa e quem o abriu.

## 8. Como reproduzir

Script usado: [`simulations/02-usuario-administrador.ps1`](../simulations/02-usuario-administrador.ps1)

## 9. O que aprendi

Neste caso, dois alertas tinham o mesmo nível de gravidade, 12, mas significados bem diferentes. Um mostrava uma conta sendo transformada em administradora, que era o ataque simulado. O outro era o próprio Windows fazendo uma tarefa de rotina.

Aprendi que o nível do alerta mostra o que olhar primeiro, mas é a investigação que diz se é um ataque ou não.
