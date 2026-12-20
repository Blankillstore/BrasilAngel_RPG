# Gamemode Brasil Angel RPG

<a id="apresentacao"></a>
## Apresentação

Olá! Meu nome é Erick Rossine, sou desenvolvedor Pawn desde os meus 12 anos e, em 19/12/2026, tenho 21 anos.

Este gamemode foi originalmente criado para venda. Depois, pensei em utilizá-lo em um projeto antigo chamado **Brasil Angel RPG**, pois o meu sonho era ter um servidor RPG de SA-MP ativo, com muitas pessoas jogando e construindo uma comunidade.

A partir desse sonho, criei várias gamemodes. Porém, em todas as tentativas, não consegui fazer um servidor crescer de maneira sustentável. Esses fracassos tiveram muita relação com cansaço, falta de dinheiro e falta de disciplina.

Foram nove anos desenvolvendo para SA-MP, período em que o projeto chegou ao cenário atual do open.mp. Hoje, decidi disponibilizar esta gamemode para que outras pessoas possam usá-la como base e criar seus próprios servidores.

Eu realizei testes e, aparentemente, a gamemode está funcionando corretamente. Espero que ela ajude você a realizar seus sonhos. Este é o meu legado.

Base de gamemode para **open.mp**, desenvolvida em **Pawn** para servir como ponto de partida na criação de servidores SA-MP/open.mp.

> O projeto inclui sistemas de login, veículos, organizações, empregos, HUD CEF e persistência em MySQL.

## Atalhos

- [Apresentação](#apresentacao)
- [Preview do projeto](#preview-do-projeto)
- [Sistemas disponíveis](#sistemas-disponiveis)
  - [Contas e segurança](#contas-e-seguranca)
  - [Administração](#administracao)
  - [Concessionária](#concessionaria)
  - [Garagem](#garagem)
  - [Organizações](#organizacoes)
  - [HUD com CEF](#hud-com-cef)
    - [Como a implementação funciona](#como-a-implementacao-funciona)
    - [Ciclo de vida do HUD](#ciclo-de-vida-do-hud)
    - [Dados atualizados](#dados-atualizados)
    - [Arquivos e constantes](#arquivos-e-constantes)
  - [Empregos](#empregos)
  - [Câmeras e mapas](#cameras-e-mapas)
- [Comandos administrativos](#comandos-administrativos)
- [Estrutura de pastas](#estrutura-de-pastas)
- [Requisitos](#requisitos)
- [Instalação](#instalacao)
- [Banco de dados](#banco-de-dados)
- [Configuração do MySQL](#configuracao-do-mysql)
- [Configuração do CEF](#configuracao-do-cef)
- [Observações importantes](#observacoes-importantes)
- [Autor](#autor)

<a id="preview-do-projeto"></a>
## Preview do projeto

As imagens abaixo apresentam algumas telas e sistemas encontrados no projeto.

| | |
|---|---|
| ![Preview 1](images/image1.png) | ![Preview 2](images/image2.png) |
| ![Preview 3](images/image3.png) | ![Preview 4](images/image4.png) |
| ![Preview 5](images/image5.png) | ![Preview 6](images/image6.png) |

<p align="center">
  <img src="images/image7.png" alt="Preview 7" width="100%">
</p>

<a id="sistemas-disponiveis"></a>
## Sistemas disponíveis

<a id="contas-e-seguranca"></a>
### Contas e segurança

- Registro e login com MySQL.
- Senhas protegidas com **samp_bcrypt**.
- Banimento por IP.
- Identificação por IDF.
- Sistema básico de níveis administrativos.
- Sistema anti-money.
- Salvamento da posição atual do jogador.

<a id="administracao"></a>
### Administração

- Login de administrador protegido por senha.
- Criação e remoção de veículos.
- Controle de dinheiro por jogador.
- Expulsão e banimento de jogadores.
- Desbanimento por IDF.
- Limpeza do chat.
- Congelar e descongelar jogadores.
- Ativação e desativação do jetpack.

<a id="concessionaria"></a>
### Concessionária

Sistema completo e modular de concessionária:

- Definição dos preços dos veículos pelo proprietário do servidor.
- Configuração dos veículos disponíveis.
- Configuração das posições de spawn.
- Ajustes centralizados no início dos scripts.

<a id="garagem"></a>
### Garagem

A garagem está aproximadamente **80% completa**.

- Usar veículo.
- Guardar veículo.
- Fechar o menu da garagem.

Uma páginação ainda não foi implementada. Atualmente, a garagem suporta até cinco veículos por tipo de garagem.

<a id="organizacoes"></a>
### Organizações

Sistema in-game completo para organizações e grupos:

- Criar e editar organizações.
- Criar gangzones para definir áreas de influência.
- Configurar sede, entradas e saídas.
- Configurar cofres e tesouraria.
- Definir permissões de acesso aos cofres.
- Distinguir cofres gerais, lideranças e membros.
- Configurar cargos.
- Configurar skins, pickups e outros elementos da organização.
- Persistência dos dados em MySQL.

O sistema exige estudo dos arquivos do projeto, pois existem diversas opções configuráveis em código.

<a id="hud-com-cef"></a>
### HUD com CEF

O projeto utiliza o [omp-cef](https://github.com/aurora-mp/omp-cef), o plugin oficial da Aurora para integrar o Chromium Embedded Framework ao open.mp e ao SA-MP.

O omp-cef permite criar browsers sobrepostos em 2D, posicionar interfaces no mundo ou substituir texturas de objetos. O navegador pode trocar eventos com Pawn e C#, permitindo interfaces HTML/CSS/JavaScript no cliente.

Documentação oficial:

- [Repositório oficial](https://github.com/aurora-mp/omp-cef)
- [Wiki e documentação](https://github.com/aurora-mp/omp-cef/wiki)
- [Instalação do servidor](https://github.com/aurora-mp/omp-cef/wiki/Installation-Server-side)
- [Instalação do cliente](https://github.com/aurora-mp/omp-cef/wiki/Installation-Client-side)
- [Início rápido](https://github.com/aurora-mp/omp-cef/wiki/Quick-Start)
- [Natives Pawn](https://github.com/aurora-mp/omp-cef/wiki/Natives)
- [Callbacks Pawn](https://github.com/aurora-mp/omp-cef/wiki/Callbacks)
- [API JavaScript](https://github.com/aurora-mp/omp-cef/wiki/JS-API)
- [Amostras e demonstrações](https://github.com/aurora-mp/omp-cef/wiki/Samples-Overview)

<a id="como-a-implementacao-funciona"></a>
#### Como a implementação funciona nesta gamemode

- `gamemodes/gm.pwn` importa a API CEF e registra o recurso `HungerThirst` na inicialização.
- `include/CefConfig.inc` contém o ID do browser, a URL, os timers e os dados armazenados por jogador.
- `modules/CefHudSystem.pwn` cria, mostra, atualiza e destrói o browser.
- `scriptfiles/cef/HungerThirst/` contém o HTML, CSS, JavaScript, fontes e SVGs das armas.
- `scriptfiles/cef/HungerThirst.pak` é o pacote distribuído pelo servidor.
- `components/Cef.dll` é o componente servidor CEF usado no Windows.
- `components/Cef.so` é o componente servidor CEF usado no Linux.

O recurso é registrado com `CEF_AddResource("HungerThirst")` e o navegador carrega `http://cef/HungerThirst/index.html`.

<a id="ciclo-de-vida-do-hud"></a>
#### Ciclo de vida do HUD

1. `CefHudInit()` registra o recurso CEF.
2. `OnCefReady()` confirma que o cliente terminou de preparar o CEF.
3. `CefHudCriarNavegador()` cria o browser com o ID `14000`.
4. `OnCefBrowserCreated()` confirma a criação e controla a visibilidade.
5. `CefHudHandlePlayerSpawn()` mostra o HUD após o spawn.
6. `CefHudHandlePlayerDeath()` oculta o browser na morte.
7. `CefHudHandlePlayerDisconnect()` para os timers e destrói o browser.

<a id="dados-atualizados"></a>
#### Dados atualizados na interface

- Vida e colete.
- Fome e sede.
- Oxigênio.
- Estrelas de procurado.
- Dinheiro.
- Arma e munição.
- Velocidade e direção.
- Skin da organização durante o spawn.

Os componentes nativos substituídos pelo HUD são desativados com `CEF_ToggleHudComponent`. Radar e mira são mantidos ativos.

<a id="arquivos-e-constantes"></a>
#### Arquivos e constantes principais

| Configuração | Valor atual | Função |
|---|---:|---|
| `CEF_HUD_BROWSER_ID` | `14000` | Identificador do browser do HUD |
| `CEF_HUD_RESOURCE` | `HungerThirst` | Nome do recurso CEF |
| `CEF_HUD_RESOURCE_URL` | `http://cef/HungerThirst/index.html` | Página carregada pelo browser |
| `CEF_HUD_REFRESH_INTERVAL` | `250 ms` | Atualização rápida de status |
| `CEF_HUD_METABOLISM_INTERVAL` | `60.000 ms` | Atualização periódica de fome e sede |

A integração atual usa o evento `hud:atualizarStatus`, emitido pelo servidor com `CEF_EmitEvent`.

Para desenvolver novas interfaces, consulte a wiki oficial para natives, callbacks, tipos de browser, recursos empacotados e troca de eventos.

> Não edite diretamente o arquivo `.pak`. Modifique os arquivos-fonte em `scriptfiles/cef/HungerThirst/` e gere novamente o pacote CEF.

<a id="empregos"></a>
### Empregos

O projeto possui um sistema configurável de empregos. Os dados principais podem ser definidos no array `Jobs`, localizado em `include/EmpregosConfig.inc`.

Empregos incluídos:

- Agricultor.
- Gari.
- Eletricista.
- Pescador.
- Minerador.

Cada emprego pode possuir nome, nível necessário, localização, skin e salário base:

```pawn
new Jobs[][E_JOBS_DATA] =
{
    {"Agricultor", 1, -382.4166, -1429.7533, 25.7266, 34, 1000},
    {"Gari",       1, 2298.6194, -2120.0144, 13.6351, 16, 1000},
    {"Eletricista",1, 2822.6736, 891.3387, 10.7500, 260, 1000},
    {"Pescador",   1, 379.0897, -2061.4814, 7.8359, 154, 50},
    {"Minerador",  1, 816.7095, 856.7546, 12.7891, 260, 250}
};
```

As mecânicas específicas de cada trabalho devem ser ajustadas nos módulos Pawn.

<a id="cameras-e-mapas"></a>
### Câmeras e mapas

- Sistema de câmeras testado e funcionando.
- Mapas auxiliares separados na pasta `maps/`.
- Filterscripts disponíveis na pasta `filterscripts/`.

<a id="comandos-administrativos"></a>
## Comandos administrativos

Todos os comandos devem ser digitados no chat.

| Comando | Parâmetros | Descrição |
|---|---|---|
| `/logaradmin` | `[senha]` | Entra no painel administrativo. |
| `/carro` | `[ID veículo] [cor 1] [cor 2]` | Cria um veículo nas posições próximas ao jogador. |
| `/jetpack` | — | Ativa ou desativa o jetpack. |
| `/darmoney` | `[ID] [quantidade]` | Adiciona dinheiro ao jogador. |
| `/removermoney` | `[ID] [quantidade]` | Remove dinheiro do jogador. |
| `/kick` | `[ID]` | Expulsa um jogador do servidor. |
| `/ban` | `[ID] [motivo]` | Bana um jogador. |
| `/desbanir` | `[IDF]` | Remove o banimento usando o IDF. |
| `/limparchat` | — | Limpa o chat para todos os jogadores. |
| `/congelar` | `[ID]` | Congela um jogador. |
| `/descongelar` | `[ID]` | Descongela um jogador. |

Os níveis necessários para alguns comandos são definidos no próprio módulo administrativo.

<a id="estrutura-de-pastas"></a>
## Estrutura de pastas

```text
gamemodes/
  gm.pwn              # Entrada principal da gamemode

include/
  CefConfig.inc       # Configuração da interface CEF
  Data.inc            # Dados compartilhados
  Defines.inc         # Constantes e configurações gerais
  EmpregosConfig.inc  # Empregos, enums e configurações
  MysqlConnect.inc    # Conexão e criação das tabelas
  OrgDefine.inc       # Definições de organizações
  OrgVaultItems.inc   # Itens dos cofres
  OrgVaultMembers.inc # Membros e permissões
  OrgVaultStorage.inc # Armazenamento dos cofres
  stocks.inc          # Funções auxiliares

modules/
  Admin.pwn           # Comandos administrativos
  CefHudSystem.pwn    # HUD CEF
  Concessionaria.pwn  # Concessionária
  Empregos.pwn        # Empregos e mecânicas
  Login.pwn           # Login e registro
  MysqlLoadPlayer.pwn # Carregamento do jogador
  MysqlSavePlayer.pwn # Salvamento do jogador
  OrgPersistence.pwn  # Persistência das organizações
  OrgSystem.pwn       # Sistema de organizações
  Timers.pwn          # Timers gerais

maps/
  Concessionaria.pwn  # Objetos da concessionária
  Minerador.pwn       # Objetos da área de mineração
  PostesLV.pwn        # Objetos de decoração

images/               # Capturas de tela do projeto
components/           # Componentes do open.mp
plugins/              # Plugins DLL/SO
scriptfiles/          # Arquivos usados pelo servidor
models/               # Recursos de modelos
filterscripts/        # Scripts adicionais
Banco_De_Dados.sql    # Estrutura completa do banco
config.json           # Configuração do servidor open.mp
```

<a id="requisitos"></a>
## Requisitos

- Windows para a execução documentada neste repositório.
- open.mp server.
- MySQL ou MariaDB.
- Plugins incluídos na pasta `plugins/`.
- Dependências do CEF para usar o HUD.
- Cliente compatível com o plugin CEF, caso a interface seja utilizada.

<a id="instalacao"></a>
## Instalação

1. Clone ou baixe este repositório.
2. Instale o MySQL ou o MariaDB.
3. Importe o arquivo `Banco_De_Dados.sql`.
4. Ajuste a conexão em `scriptfiles/Pasta_Mysql/DBconfig.ini`.
5. Mantenha os componentes e plugins nas pastas correspondentes.
6. Configure `config.json` conforme o IP, porta e ambiente do servidor.
7. Execute `omp-server.exe`.

Exemplo de configuração do banco:

```ini
address = 127.0.0.1
user = SEU_USUARIO
database = gm
password = SUA_SENHA
```

Não use a mesma senha padrão em produção. Não registre credenciais reais em commits, issues ou capturas de tela.

<a id="banco-de-dados"></a>
## Banco de dados

O script `Banco_De_Dados.sql` cria o banco `gm` e as tabelas usadas pelos sistemas da gamemode.

Principais tabelas:

| Tabela | Finalidade |
|---|---|
| `players` | Contas, dinheiro, nível, skin e posição |
| `banido` | Jogadores e IPs banidos |
| `player_vehicles_slots` | Veículos armazenados pelos jogadores |
| `player_agricultor` | Dados do emprego de agricultor |
| `player_agricultor_plants` | Plantações e crescimento |
| `organizations` | Dados principais das organizações |
| `organization_ranks` | Cargos das organizações |
| `organization_members` | Vínculos entre jogadores e organizações |
| `organization_pickups` | Pickups configurados pelas organizações |
| `organization_coffers` | Cofres das organizações |
| `organization_coffer_permissions` | Permissões de acesso aos cofres |
| `org_vault_items` | Itens e quantidades armazenados nos cofres |

Para criar o banco manualmente:

```sql
SOURCE Banco_De_Dados.sql;
```

Você também pode importar o arquivo pelo MySQL Workbench, phpMyAdmin ou pela linha de comando do seu banco.

<a id="configuracao-do-mysql"></a>
## Configuração do MySQL

O banco padrão utilizado pela gamemode é chamado `gm`.

Você pode criar as tabelas de duas formas:

1. Importar diretamente o arquivo `Banco_De_Dados.sql`.
2. Iniciar o servidor e permitir que `MysqlConnect.inc` crie as principais tabelas automaticamente.

Depois da configuração, a conexão é criada em `include/MysqlConnect.inc` utilizando `a_mysql`.

<a id="configuracao-do-cef"></a>
## Configuração do CEF

Esta versão utiliza o componente CEF do open.mp.

- O componente servidor está em `components/Cef.dll` no Windows e `components/Cef.so` no Linux.
- Os arquivos do HUD ficam em `scriptfiles/cef/HungerThirst/`.
- O pacote distribuído fica em `scriptfiles/cef/HungerThirst.pak`.
- As constantes estão em `include/CefConfig.inc`.
- A implementação Pawn está em `modules/CefHudSystem.pwn`.
- O recurso principal é registrado como `HungerThirst`.

O projeto precisa do plugin e das dependências CEF configurados tanto no servidor quanto no cliente. Consulte a documentação oficial antes de atualizar o omp-cef:

- [Aurora omp-cef](https://github.com/aurora-mp/omp-cef)
- [Wiki Aurora omp-cef](https://github.com/aurora-mp/omp-cef/wiki)

O arquivo `.pak` não deve ser editado manualmente. Para modificar o HUD, edite os arquivos-fonte da interface e gere novamente o pacote CEF.

<a id="observacoes-importantes"></a>
## Observações importantes

- O projeto é uma base em desenvolvimento. Nem todos os sistemas estão igualmente completos.
- Teste todas as mecânicas em um servidor local antes de publicar.
- A garagem não possui paginação atualmente.
- Os scripts podem exigir ajustes conforme a versão do open.mp e dos plugins utilizados.
- As credenciais administrativas e de banco devem ser alteradas antes da publicação.
- Revise as permissões, limites e validações antes de usar o projeto em produção.

<a id="autor"></a>
## Autor

Desenvolvido por **Erick Rossine**.

Este projeto é destinado ao aprendizado, à criação de novas bases e ao desenvolvimento de servidores SA-MP/open.mp.
