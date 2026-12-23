# INC-001: Alerta "Windows malware detected" no arquivo hosts

| Campo | Valor |
|---|---|
| **Data** | 23/12/2026 |
| **Analista** | Rafael Dondé |
| **Ativo** | `windows-host` (Windows 11, agente Wazuh 001) |
| **Fonte** | Wazuh 4.14, módulo Rootcheck |
| **Regra** | 513, nível 9 |
| **Classificação** | Positivo benigno: a condição existe, mas não há indício de malware |
| **Confiança** | Alta |
| **Status** | Encerrado, sem necessidade de contenção |

## 1. Resumo

Logo após a instalação do agente Wazuh, o Rootcheck gerou um alerta de possível malware, porque encontrou endereços de um site de antivírus no arquivo `hosts` do Windows. A investigação encontrou duas entradas de subdomínios da McAfee. O computador tem produtos da McAfee instalados, e as demais evidências não indicam comprometimento.

## 2. O alerta

```
Windows Malware: Anti-virus site on the hosts file.
File: C:\WINDOWS\System32\Drivers\etc\HOSTS
```

![Detalhes do alerta no Wazuh](../evidences/03-INC-001-detalhe-alerta.png)

**Por que isso merece atenção:** o Windows consulta o `hosts` antes do DNS. Um malware pode usar esse arquivo para apontar sites de antivírus para um endereço inválido e impedir que a proteção se atualize.

## 3. Linha do tempo (horário de Brasília)

| Horário | Evento |
|---|---|
| 17/12, 18:11 | Última modificação do arquivo `hosts` |
| 23/12, 08:15 | Última atualização do Microsoft Defender |
| 23/12, 14:39 | Alerta gerado pelo Wazuh |
| 23/12, 14:56 | Verificação rápida do Defender: 0 ameaças em 24.619 arquivos |
| 23/12, 15:11 | Análise do conteúdo do `hosts` |

## 4. Evidências

Linhas ativas no arquivo `hosts` (sem os comentários):

```
0.0.0.1        scinstallcheck.mcafee.com
<IP interno>   host.docker.internal
<IP interno>   gateway.docker.internal
127.0.0.1      kubernetes.docker.internal
0.0.0.1        mssplus.mcafee.com
```

## 5. Análise

**Hipótese investigada:** malware bloqueando a atualização do antivírus (MITRE ATT&CK T1562.001, *Impair Defenses: Disable or Modify Tools*).

| Evidência | O que indica |
|---|---|
| Só dois subdomínios específicos da McAfee aparecem | Um bloqueio malicioso tenderia a atingir vários antivírus e os sites principais |
| Nenhum endereço da Microsoft aparece | O antivírus em uso, o Defender, não foi bloqueado |
| O Defender foi atualizado no mesmo dia | A proteção funciona normalmente |
| A verificação rápida não encontrou ameaças | Sem indício adicional de infecção |
| Há produtos da McAfee instalados no computador | Origem legítima provável para as entradas |
| As linhas `docker.internal` estão identificadas como do Docker Desktop | Comportamento normal |

**Causa provável:** entradas criadas por um produto da própria McAfee. O nome `mssplus` é compatível com o McAfee Security Scan Plus.

## 6. Conclusão

A regra funcionou como deveria, porque havia mesmo sites de antivírus no `hosts`. O contexto, porém, não sustenta a hipótese de malware.

## 7. Limitações

- Não foi identificado qual processo gravou as linhas da McAfee, porque o monitoramento ainda não existia em 17/12.
- A verificação do Defender foi rápida, não completa.

## 8. Recomendações

- Instalar o Sysmon, para registrar quais processos alteram arquivos importantes.
- Monitorar o `hosts` com o File Integrity Monitoring do Wazuh.
- Desinstalar os produtos da McAfee que não são usados.
- Não silenciar a regra 513, porque ela pode detectar uma alteração maliciosa no futuro.

## 9. O que aprendi

Com este primeiro exercício, percebi que um SOC bem feito depende de várias etapas e de cruzar diferentes fontes na busca por ameaças. Neste caso, usei o Rootcheck do Wazuh e a verificação rápida do Microsoft Defender.

Também entendi, na prática, que um malware pode apontar os sites do antivírus para endereços IP inválidos no arquivo `hosts`. Assim, ele impede a proteção de se atualizar e consegue passar despercebido.

Foi muito bacana ter esse primeiro contato com o Wazuh e trabalhar com um SIEM real em laboratório. Além disso, aprendi a usar o terminal como administrador e entendi a diferença de privilégios que isso proporciona.
