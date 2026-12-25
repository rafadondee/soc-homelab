# INC-003: PowerShell criou um arquivo executável na pasta do Windows

| Campo | Valor |
|---|---|
| **Data** | 25/12/2026 |
| **Analista** | Rafael Dondé |
| **Ativo** | `windows-host` (Windows 11, agente Wazuh 001) |
| **Fonte** | Wazuh 4.14, com registros do Sysmon (evento 11, criação de arquivo) |
| **Regra** | 92205, nível 9 |
| **Classificação** | Positivo benigno: comportamento normal do PowerShell |
| **Status** | Encerrado, com recomendação de ajuste da regra |

## 1. Resumo

Logo após a instalação do Sysmon, o Wazuh gerou três alertas de nível 9: o PowerShell havia criado um arquivo executável na pasta do Windows. A investigação de um deles mostrou que era um arquivo temporário do próprio PowerShell.

## 2. Por que isso merece atenção

Invasores usam o PowerShell para criar arquivos maliciosos em pastas do sistema, onde eles chamam menos atenção.

![Lista de alertas](../evidences/07-INC-003-lista-alertas.png)

## 3. Investigação

| Pergunta | Resposta | Campo |
|---|---|---|
| Qual arquivo foi criado? | `C:\Windows\SystemTemp\__PSScriptPolicyTest_qwafzi2e.rga.ps1` | `targetFilename` |
| Qual programa criou? | O PowerShell do próprio Windows (versão de 32 bits) | `image` |
| Com qual conta? | A conta interna do sistema | `user` |
| O que acontecia na hora? | O agente do Wazuh tinha acabado de ser reiniciado | Instalação do Sysmon |

![Detalhe do arquivo criado](../evidences/08-INC-003-arquivo-criado.png)

## 4. Conclusão

O PowerShell cria arquivos com o nome `__PSScriptPolicyTest_` para testar se as regras de segurança permitem executar scripts. Eles são temporários e fazem parte do funcionamento normal.

A origem mais provável é o agente do Wazuh, que usa o PowerShell para auditar o sistema quando é iniciado. O horário, a conta do sistema e a versão de 32 bits combinam com essa explicação.

## 5. Limitações

- Abri os detalhes de um dos três alertas. Os outros dois têm a mesma regra e ocorreram em um intervalo de cerca de 5 segundos.
- O nome do arquivo, sozinho, não garante que ele é inofensivo, porque um invasor poderia imitá-lo. Por isso a conta, o programa e o horário também foram considerados.

## 6. Recomendação

Criar uma regra própria que reduza a gravidade **somente** desse arquivo temporário. Desligar a regra 92205 inteira esconderia ataques reais.

## 7. O que aprendi

Aprendi que o Sysmon enriquece o que o Wazuh consegue enxergar. Ele registra, com muito mais detalhes, o que está acontecendo na máquina, e o agente envia esses logs para o Wazuh.

A diferença em relação aos logs padrão do Windows é grande, porque permite uma análise bem mais aprofundada. Neste caso, foi o Sysmon que mostrou qual arquivo foi criado, por qual programa e com qual conta, e foi isso que permitiu concluir que não era uma ameaça.
