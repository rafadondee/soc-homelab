# INC-003: PowerShell criou um arquivo executável na pasta do Windows

| Campo | Valor |
|---|---|
| **Data** | 25/12/2026 |
| **Analista** | Rafael Dondé |
| **Ativo** | `windows-host` (Windows 11, agente Wazuh 001) |
| **Fonte** | Wazuh 4.14, com registros do Sysmon (evento 11, criação de arquivo) |
| **Regra** | 92205, nível 9 |
| **Classificação** | Positivo benigno: comportamento normal do PowerShell |
| **Status** | Encerrado, com regra ajustada e testada |

## 1. Resumo

Logo após a instalação do Sysmon, o Wazuh gerou 10 alertas de nível 9 em cerca de 20 segundos: o PowerShell havia criado um arquivo executável na pasta do Windows. A investigação de um deles mostrou que era um arquivo temporário do próprio PowerShell.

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

- Abri os detalhes de um dos 10 alertas. Os outros têm a mesma regra e ocorreram na mesma sequência. No teste da seção 6, a repetição do processo gerou de novo 10 eventos, todos com o arquivo temporário.
- O nome do arquivo, sozinho, não garante que ele é inofensivo, porque um invasor poderia imitá-lo. Por isso a conta, o programa e o horário também foram considerados.

## 6. Correção: minha primeira regra

O alerta se repetia sempre que o agente reiniciava. Alarmes que tocam à toa causam **fadiga de alertas**: a equipe se acostuma e pode ignorar um ataque real.

Desligar a regra 92205 inteira esconderia ataques de verdade. Por isso criei a regra **100100**, que reduz a gravidade de 9 para 3 somente quando as duas condições são verdadeiras:

1. Quem criou o arquivo foi o PowerShell do próprio Windows.
2. O arquivo é o `__PSScriptPolicyTest_`, dentro da pasta temporária do sistema.

O registro continua guardado, caso seja necessário investigar depois.

### Teste

| Situação | Antes | Depois |
|---|---|---|
| Arquivo temporário do PowerShell | 10 alertas de nível 9 | 10 registros de nível 3 |
| Outro arquivo criado na mesma pasta (`teste_soc.ps1`) | Nível 9 | **Continua no nível 9** |

O segundo teste é o mais importante: ele mostra que a regra reduziu o ruído sem criar um ponto cego para outros arquivos.

![Depois: registros no nível 3](../evidences/10-regra-100100-depois.png)

![Antes, e o arquivo de teste ainda detectado às 17:08](../evidences/09-regra-92205-antes-e-teste.png)

Regra: [`rules/soc_homelab_rules.xml`](../rules/soc_homelab_rules.xml)

## 7. O que aprendi

Aprendi que o Sysmon enriquece o que o Wazuh consegue enxergar. Ele registra, com muito mais detalhes, o que está acontecendo na máquina, e o agente envia esses logs para o Wazuh.

A diferença em relação aos logs padrão do Windows é grande, porque permite uma análise bem mais aprofundada. Neste caso, foi o Sysmon que mostrou qual arquivo foi criado, por qual programa e com qual conta, e foi isso que permitiu concluir que não era uma ameaça.
