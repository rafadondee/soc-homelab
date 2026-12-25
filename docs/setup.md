# Montagem do ambiente

Registro de como o laboratório foi montado, dos problemas encontrados e das decisões tomadas.

## Ambiente atual

| Item | Configuração |
|---|---|
| Computador | Dell Inspiron 15 5510, 16 GB de RAM, 4 núcleos, Windows 11 |
| Servidor | Ubuntu 24.04.5 LTS no WSL2, com limite de 5 GB de RAM |
| SIEM | Wazuh 4.14, com indexer, server e dashboard na mesma máquina |
| Máquina monitorada | O próprio Windows, com o agente Wazuh 4.14.12 (`windows-host`) |

```
Windows 11 (windows-host)
├── Agente Wazuh ──── 127.0.0.1 ────┐
├── Navegador ── https://localhost ─┤
│                                   ↓
└── WSL2: Ubuntu 24.04 (wazuh-server)
    ├── Wazuh server      analisa os eventos e gera alertas
    ├── Wazuh indexer     guarda e pesquisa os dados
    └── Wazuh dashboard   mostra tudo no navegador
```

## 1. Primeira tentativa: VirtualBox

Criei uma VM com Ubuntu Server 24.04.5, 2 processadores, 50 GB de disco e rede em modo NAT. Antes de instalar, conferi o hash SHA-256 da ISO com o valor publicado no site do Ubuntu, para garantir que o arquivo era autêntico e estava completo.

A instalação terminou, mas a VM ficou muito lenta. O primeiro boot levou **865 segundos**.

### Investigação

| Evidência | O que indicou |
|---|---|
| Log do VirtualBox: cerca de 3,5 GB de RAM livres para uma VM de 8 GB | Faltava memória no computador |
| Log do VirtualBox: `VT-x is not available`, com uso do modo alternativo (NEM) | O VirtualBox estava rodando por cima do Hyper-V |
| Log do VirtualBox: `Core Isolation (Memory Integrity): ENABLED` | Uma proteção do Windows mantinha o Hyper-V ativo |

### O que foi feito

1. Mudei para início manual 7 serviços da Dell e da McAfee que ligavam junto com o Windows. Com a reinicialização, a memória disponível foi de 4,5 GB para 7,1 GB.
2. Reduzi a memória da VM para 5 GB.
3. A VM melhorou, mas continuou lenta demais para receber o Wazuh.

### Decisão

| Opção | Vantagem | Desvantagem |
|---|---|---|
| Desativar a Integridade da Memória e o Hyper-V | Manteria o VirtualBox | Deixaria o Windows menos protegido e pararia o Docker e o WSL |
| **Migrar para o WSL2** | Usa o Hyper-V a favor e mantém as proteções | Menos prática com máquinas virtuais |

Escolhi o **WSL2**, para não enfraquecer a segurança do computador por causa do laboratório.

## 2. Servidor no WSL2

Limite de recursos, no arquivo `.wslconfig` da pasta do usuário:

```ini
[wsl2]
memory=5GB
processors=4
```

Criação de um Ubuntu separado, só para o Wazuh (PowerShell):

```powershell
wsl --update
wsl --shutdown
wsl --install -d Ubuntu-24.04 --name wazuh-server
```

Verificação (Linux):

```bash
head -1 /etc/os-release; systemctl is-system-running; free -h
```

Resultado: Ubuntu 24.04.5 LTS, systemd em `running` e 4,8 GB de memória.

## 3. Instalação do Wazuh

Escolhi a versão **4.14** porque a 5.0 tinha sido lançada havia apenas 8 dias.

```bash
cd ~
curl -sO https://packages.wazuh.com/4.14/wazuh-install.sh
sudo bash ./wazuh-install.sh -a
```

O `-a` instala os três componentes na mesma máquina. O painel fica em `https://localhost`. O aviso de certificado no navegador é esperado, porque o certificado é criado pelo próprio servidor.

## 4. Agente no Windows

No PowerShell, como administrador:

```powershell
$msi = "$env:TEMP\wazuh-agent.msi"
Invoke-WebRequest https://packages.wazuh.com/4.x/windows/wazuh-agent-4.14.12-1.msi -OutFile $msi
Start-Process msiexec.exe -Wait -ArgumentList "/i $msi /q WAZUH_MANAGER=127.0.0.1 WAZUH_AGENT_NAME=windows-host"
Start-Service WazuhSvc
Get-Service WazuhSvc
```

- **`127.0.0.1`:** o servidor está no mesmo computador, e o IP interno do WSL pode mudar a cada reinício.
- **`windows-host`:** o servidor já usa o nome do computador, então o agente recebeu um nome próprio.

![Alertas do Windows chegando ao Wazuh](../evidences/02-agente-windows-alertas.png)

## 5. Sysmon no Windows

O log padrão do Windows mostrou a tentativa de força bruta do INC-002, mas não qual programa a fez. O **Sysmon** registra isso: qual programa abriu qual, que arquivos criou e que conexões fez.

No PowerShell, como administrador, dentro da pasta do projeto:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\instalar-sysmon.ps1
```

O script baixa o Sysmon da Microsoft, confere a assinatura digital, instala com a configuração da comunidade [SwiftOnSecurity](https://github.com/SwiftOnSecurity/sysmon-config) e adiciona o canal do Sysmon ao agente do Wazuh.

Teste, com comandos que só listam informações:

```powershell
cmd /c "whoami /all & net user & net localgroup"
```

Resultado: o Wazuh mostrou a sequência completa, do PowerShell ao `cmd` e do `cmd` ao `net.exe`.

## Como ligar o laboratório

1. No PowerShell: `wsl -d wazuh-server`
2. Deixar essa janela aberta e esperar alguns minutos.
3. Abrir `https://localhost` no navegador.

## Limitações conhecidas

- O servidor tem menos memória do que os 8 GB recomendados pelo Wazuh.
- Servidor e máquina monitorada estão no mesmo computador. Em uma empresa, ficariam separados.
