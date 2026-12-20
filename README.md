# Gamemode Brasil Angel RPG

Base de gamemode para **open.mp**, desenvolvida em **Pawn** para servir como ponto de partida na criação de servidores SA-MP/open.mp.

> O projeto inclui sistemas de login, veículos, organizações, empregos, HUD CEF e persistência em MySQL.

## Sumário

- [Apresentação](#apresentacao)
- [Preview do projeto](#preview-do-projeto)
- [Sistemas disponíveis](#sistemas-disponiveis)
- [Comandos administrativos](#comandos-administrativos)
- [Empregos](#empregos)
- [Estrutura de pastas](#estrutura-de-pastas)
- [Requisitos](#requisitos)
- [Instalação](#instalacao)
- [Configuração do MySQL](#configuracao-do-mysql)
- [Configuração do CEF](#configuracao-do-cef)
- [Observações importantes](#observacoes-importantes)
- [Autor](#autor)

## Apresentação

Olá! Meu nome é Erick Rossine, sou desenvolvedor Pawn desde os meus 12 anos e, em 19/12/2026, tenho 21 anos.

Este gamemode foi originalmente criado para venda. Depois, pensei em utilizá-lo em um projeto antigo chamado **Brasil Angel RPG**, pois o meu sonho era ter um servidor RPG de SA-MP ativo, com muitas pessoas jogando e construindo uma comunidade.

A partir desse sonho, criei várias gamemodes. Porém, em todas as tentativas, não consegui fazer um servidor crescer de maneira sustentável. Esses fracassos tiveram muita relação com cansaço, falta de dinheiro e falta de disciplina.

Foram nove anos desenvolvendo para SA-MP, período em que o projeto chegou ao cenário atual do open.mp. Hoje, decidi disponibilizar esta gamemode para que outras pessoas possam usá-la como base e criar seus próprios servidores.

Eu realizei testes e, aparentemente, a gamemode está funcionando corretamente. Espero que ela ajude você a realizar seus sonhos. Este é o meu legado.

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

## Sistemas disponíveis

### Contas e segurança

- Registro e login com MySQL.
- Senhas protegidas com **samp_bcrypt**.
- Banimento por IP.
- Identificação por IDF.
- Sistema básico de níveis administrativos.
- Sistema anti-money.
- Salvamento da posição atual do jogador.

### Administração

- Login de administrador protegido por senha.
- Criação e remoção de veículos.
- Controle de dinheiro por jogador.
- Expulsão e banimento de jogadores.
- Desbanimento por IDF.
- Limpeza do chat.
- Congelar e descongelar jogadores.
- Ativação e desativação do jetpack.

### Concessionária

Sistema completo e modular de concessionária:

- Definição dos preços dos veículos pelo proprietário do servidor.
- Configuração dos veículos disponíveis.
- Configuração das posições de spawn.
- Ajustes centralizados no início dos scripts.

### Garagem

A garagem está aproximadamente **80% completa**.

- Usar veículo.
- Guardar veículo.
- Fechar o menu da garagem.

Uma páginação ainda não foi implementada. Atualmente, a garagem suporta até cinco veículos por tipo de garagem.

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

### HUD com CEF

Interface visual construída com CEF:

- HUD sobreposto à tela.
- Interface empacotada em `.pak`.
- Suporte a vida, colete, fome, sede, oxigênio, procurado, dinheiro e informações de arma.
- Configuração feita principalmente para uso no Windows.
- É necessário instalar o plugin CEF e suas dependências no servidor e no cliente.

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

### Câmeras e mapas

- Sistema de câmeras testado e funcionando.
- Mapas auxiliares separados na pasta `maps/`.
- Filterscripts disponíveis na pasta `filterscripts/`.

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

## Requisitos

- Windows para a execução documentada neste repositório.
- open.mp server.
- MySQL ou MariaDB.
- Plugins incluídos na pasta `plugins/`.
- Dependências do CEF para usar o HUD.
- Cliente compatível com o plugin CEF, caso a interface seja utilizada.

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

## Configuração do MySQL

O banco padrão utilizado pela gamemode é chamado `gm`.

Você pode criar as tabelas de duas formas:

1. Importar diretamente o arquivo `Banco_De_Dados.sql`.
2. Iniciar o servidor e permitir que `MysqlConnect.inc` crie as principais tabelas automaticamente.

Depois da configuração, a conexão é criada em `include/MysqlConnect.inc` utilizando `a_mysql`.

## Configuração do CEF

Esta versão utiliza o componente CEF do open.mp.

- O componente servidor está em `components/Cef.dll`.
- Os arquivos do HUD ficam em `scriptfiles/cef/`.
- As constantes estão em `include/CefConfig.inc`.
- A implementação Pawn está em `modules/CefHudSystem.pwn`.
- O recurso principal é registrado como `HungerThirst`.

O arquivo `.pak` não deve ser editado manualmente. Para modificar o HUD, edite os arquivos-fonte da interface e gere novamente o pacote CEF.

## Observações importantes

- O projeto é uma base em desenvolvimento. Nem todos os sistemas estão igualmente completos.
- Teste todas as mecânicas em um servidor local antes de publicar.
- A garagem não possui paginação atualmente.
- Os scripts podem exigir ajustes conforme a versão do open.mp e dos plugins utilizados.
- As credenciais administrativas e de banco devem ser alteradas antes da publicação.
- Revise as permissões, limites e validações antes de usar o projeto em produção.

## Autor

Desenvolvido por **Erick Rossine**.

Este projeto é destinado ao aprendizado, à criação de novas bases e ao desenvolvimento de servidores SA-MP/open.mp.
