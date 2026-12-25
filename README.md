# SOC Home Lab

Um pequeno centro de monitoramento de segurança montado no meu próprio computador, para aprender na prática como se detecta e se investiga uma ameaça.

**Status:** em andamento

## A ideia

Empresas precisam saber quando algo estranho acontece nos seus computadores: um login suspeito, um programa desconhecido, um arquivo importante alterado. Quem cuida disso é o **SOC**, a equipe que vigia o ambiente e investiga os alertas.

Eu quis entender esse trabalho fazendo, e não só lendo. Por isso montei uma versão pequena de um SOC em casa.

## Como funciona

Pense em um prédio com câmeras e uma sala de segurança:

| No prédio | No projeto | O que faz |
|---|---|---|
| As câmeras | **Agente**, instalado no Windows | Observa o que acontece e avisa |
| A sala de segurança | **Wazuh**, rodando em Linux | Recebe os avisos, compara com regras e gera alertas |
| O vigilante | **Eu** | Olho o alerta, investigo e decido se é um problema |

O caminho de cada alerta é este:

```
Algo acontece no Windows
        ↓
O agente percebe e envia
        ↓
O Wazuh compara com as regras
        ↓
Um alerta aparece no painel
        ↓
Eu investigo e documento
```

![Painel do Wazuh logo após a instalação](evidences/01-dashboard-wazuh.png)

## O primeiro caso

Poucos minutos depois de conectar o Windows, o painel mostrou: **"Windows malware detected"**.

1. **O alerta.** O Wazuh encontrou endereços de um antivírus em um arquivo chamado `hosts`, que funciona como uma agenda de contatos do computador. Um malware pode mexer nele para impedir o antivírus de se atualizar.
2. **A investigação.** Li o arquivo, rodei uma verificação com o Microsoft Defender e conferi se ele estava atualizado.
3. **A conclusão.** Não era uma ameaça. Tudo indica que as entradas foram criadas por um programa da própria McAfee, instalado no computador.

O que ficou para mim: **um alerta é uma pergunta, não uma resposta.** O trabalho do analista é buscar as evidências e explicar o porquê.

[Leia o relatório completo](incidents/INC-001-hosts-mcafee.md)

## O primeiro ataque simulado

Depois, eu mesmo fiz o papel do invasor. Simulei uma **força bruta**, que é testar uma senha atrás da outra até acertar: 12 tentativas, com um usuário que não existe.

O Wazuh registrou todas as tentativas. Cada senha errada gerou um alerta leve, porque errar a senha é comum. Mas, ao ver tantas falhas em menos de um segundo, ele juntou os pontos e disparou um alerta mais grave.

Na investigação, confirmei que ninguém entrou, qual conta foi atacada e que a origem era o meu próprio computador.

[Leia o relatório completo](incidents/INC-002-forca-bruta.md)

## A primeira regra que criei

Um alerta grave aparecia várias vezes, sempre que o monitoramento reiniciava. Investiguei e vi que era só um arquivo temporário do próprio Windows.

Alarme que toca à toa é perigoso, porque a gente se acostuma e ignora o verdadeiro. Então criei uma regra que diminui a gravidade **só desse caso**. É como avisar o porteiro: "se for o carteiro, só anote; qualquer outra pessoa, me chame".

Depois testei os dois lados: o arquivo inofensivo parou de incomodar, e um arquivo diferente, na mesma pasta, continuou disparando o alarme.

[Leia o relatório completo](incidents/INC-003-powershell-arquivo-temporario.md)

## O invasor que queria voltar

No segundo ataque simulado, criei uma conta com nome inocente, `suporte_teste`, e dei a ela poder total de administrador. É o que um invasor faz para garantir a volta, como quem tira uma cópia da chave.

O Wazuh registrou cada passo e deu o nível mais grave, 12, ao momento em que a conta virou administradora. Como havia mais de 2 mil alertas no painel, usei um filtro para achar os seis que contavam a história.

[Leia o relatório completo](incidents/INC-004-conta-administradora.md)

## O maior desafio até agora

Comecei com uma máquina virtual no VirtualBox, mas ela ficou lenta demais: chegou a levar mais de 14 minutos para ligar.

Em vez de reinstalar tudo, procurei a causa. Encontrei duas: faltava memória no computador, e uma proteção do Windows atrapalhava o VirtualBox. Eu poderia desligar a proteção, mas preferi **mudar de ferramenta e manter o computador seguro**. Migrei para o WSL, que roda o Linux dentro do próprio Windows, e o problema acabou.

[Veja os detalhes da montagem](docs/setup.md)

## Perguntas e respostas

### Por que troquei o VirtualBox pelo WSL?

Porque meu computador não dava conta. No VirtualBox, a máquina virtual reserva para ela uma fatia grande de memória, e uma proteção do Windows ainda a deixava mais lenta. O WSL roda o Linux de um jeito mais leve, usa a memória conforme precisa e funciona junto com essa proteção, sem que eu tivesse que desligá-la.

### Como concluí que o alerta não era malware?

Não confiei em uma fonte só. Cruzei quatro evidências:

1. **O alerta do Rootcheck**, a parte do Wazuh que procura rastros de malware. Ele mostrou qual arquivo eu deveria olhar.
2. **O conteúdo do arquivo**, que li pelo PowerShell. Havia só dois endereços, os dois da McAfee.
3. **Os programas instalados.** Eu tinha produtos da McAfee no computador, o que explica as entradas.
4. **O Microsoft Defender.** A verificação não encontrou ameaças, e ele tinha se atualizado naquele mesmo dia, ou seja, não estava bloqueado.

### O que cada parte do Wazuh faz?

| Parte | Comparação | O que faz |
|---|---|---|
| **Agente** | A câmera | Fica no computador monitorado e envia o que acontece |
| **Server** | A central de alarme | Analisa o que chega e decide o que vira alerta |
| **Indexer** | O arquivo de gravações | Guarda tudo e permite pesquisar depois |
| **Dashboard** | A tela da sala de segurança | Mostra os alertas para eu investigar |

No caso do `hosts`: o **agente** encontrou os endereços no arquivo, o **server** reconheceu o padrão e gerou o alerta, o **indexer** guardou o registro, e eu vi tudo no **dashboard**.

## O que já foi feito

- [x] Servidor Linux configurado
- [x] Wazuh instalado e funcionando
- [x] Windows conectado e enviando informações
- [x] Primeiro alerta investigado e documentado
- [x] Primeiro ataque simulado, detectado e documentado
- [x] Sysmon instalado, para saber qual programa fez cada ação
- [x] Primeira regra criada e testada, para reduzir um alerta repetitivo e inofensivo
- [x] Segundo ataque simulado: conta suspeita transformada em administradora
- [x] Casos relacionados ao [MITRE ATT&CK](docs/mitre-attack.md), um catálogo de técnicas usadas por invasores

## Próximos passos

- [ ] Vigiar alterações em arquivos importantes, como o `hosts`
- [ ] Levar o servidor para a nuvem, para não depender do meu computador
- [ ] Montar um ambiente de empresa, com Windows Server e Active Directory

## Ferramentas

Wazuh, Sysmon, Ubuntu 24.04, WSL2, Windows 11 e Microsoft Defender.

## Aviso

Todo o projeto roda no meu próprio computador, em ambiente de estudo. Nenhum teste é feito em redes ou equipamentos de outras pessoas.

## Autor

**Rafael Dondé**, estudante de Segurança da Informação.
[GitHub](https://github.com/rafadondee) | [LinkedIn](https://www.linkedin.com/in/rafael-cardoso-dondé)
