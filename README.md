<h1 align="center">Gamemode Open.MP / SA-MP</h1>

<p align="center">
  Base de gamemode com persistência MySQL, criada para servir como ponto de partida para servidores.
</p>

## Atalhos

- [Sobre o projeto](#sobre-o-projeto)
- [Estrutura CEF](#estrutura-cef)
- [Estrutura do projeto](#estrutura-do-projeto)
- [Banco de dados](#banco-de-dados)
- [Configuração MySQL](#configuracao-mysql)
- [Créditos](#creditos)

<a id="sobre-o-projeto"></a>
## Sobre o projeto

Esta gamemode foi desenvolvida do zero para Open.MP/SA-MP e pode ser usada como base para a criação de servidores. O MySQL é utilizado como sistema principal de persistência. O modelo de disponibilização informado pelo criador é de venda única.

<a id="estrutura-cef"></a>
## Estrutura CEF

O projeto utiliza o [omp-cef](https://github.com/aurora-mp/omp-cef), um plugin cliente/servidor que incorpora o Chromium Embedded Framework (CEF) ao Open.MP e ao SA-MP. Ele permite renderizar interfaces HTML/CSS/JavaScript no cliente por meio de browsers em overlay 2D, no mundo ou substituindo texturas de objetos. Os browsers podem trocar eventos com Pawn e C#.

Na documentação oficial do omp-cef:

- **Repositório:** <https://github.com/aurora-mp/omp-cef>
- **Wiki completa:** <https://github.com/aurora-mp/omp-cef/wiki>
- **Amostras:** HUD Overlay2D, World2D, WorldObject3D, eventos JavaScript <-> Pawn e ciclo de vida do browser.

No repositório oficial, o código-fonte fica organizado em:

```text
src/
  client/          # Plugin do cliente: CEF off-screen, DX9 e hooks do SA-MP
  server/
    common/        # Rede, sessões, recursos, protocolo e utilitários comuns
    omp/           # Componente Open.MP, natives e lifecycle
    samp/          # Plugin SA-MP, natives e lifecycle
  shared/          # Protocolo compartilhado, tipos e serialização
deps/              # Dependências usadas na compilação
vcpkg.json         # Dependências do projeto
CMakeLists.txt     # Compilação CMake
CMakePresets.json  # Presets de configuração CMake
```

As definições Pawn usadas pela gamemode são fornecidas pelo cabeçalho externo `cef`, importado em `gamemodes/gm.pwn` por `#include <cef>`. Os cabeçalhos próprios de configuração ficam em `include/`; o omp-cef não fica implementado dentro das pastas de Pawn desta gamemode.

### Componentes CEF desta gamemode

- `components/Cef.dll` e `components/Cef.so`: componente servidor CEF do Open.MP para Windows e Linux.
- `Cef-head.dll`: biblioteca principal do componente CEF distribuída para o lado Windows.
- `scriptfiles/cef/HungerThirst.pak`: pacote empacotado da interface HTML/CSS/JavaScript do HUD.
- `scriptfiles/cef/HungerThirst.pak.manifest`: manifesto do pacote, com arquivos, tamanho, hash e metadados.
- `include/CefConfig.inc`: IDs, URL do recurso, intervalos e estado por jogador.
- `modules/CefHudSystem.pwn`: implementação Pawn do HUD CEF, callbacks, timers, eventos e integração com a API de CEF.
- `gamemodes/gm.pwn`: importa a configuração e o módulo CEF, inicializa o recurso e encaminha os callbacks de conexão, spawn e morte.

O recurso é registrado no `OnGameModeInit()` com `CEF_AddResource("HungerThirst")` e servido pelo CEF em `http://cef/HungerThirst/index.html`. No pacote atual existem `index.html`, `style.css`, `hud.js`, uma fonte e os SVGs das armas. O arquivo `.pak` não deve ser editado diretamente; alterações devem ser feitas nos arquivos-fonte da interface e o pacote deve ser gerado novamente.

### Sistemas que usam CEF

Atualmente a integração CEF está implementada principalmente no sistema de HUD:

- **HUD sobre a tela:** substitui vida, colete, fome, sede, oxigênio, procurado, dinheiro, arma, munição e direção.
- **Componentes nativos do GTA:** os elementos substituídos são ocultados com `CEF_ToggleHudComponent`; radar e mira permanecem ativos.
- **Spawn, morte e desconexão:** o browser é criado apenas após `OnCefReady`, ocultado na morte e destruído na desconexão.
- **Fome e sede:** são atualizadas a cada 60 segundos pelo módulo CEF e enviadas ao browser.
- **Vida e colete:** são enviados ao browser a cada 250 ms; oxigênio, velocidade e outros dados são gerenciados pelo fluxo atual do módulo.
- **Eventos JavaScript <-> Pawn:** o servidor envia o evento `hud:atualizarStatus` com `CEF_EmitEvent`.
- **Skin de organização:** o spawn CEF reaplica a skin de patente ou a skin padrão do personagem.

Sistemas como login, empregos, organizações, concessionária e persistência MySQL não possuem implementação CEF própria neste momento. Eles podem ser integrados adicionando recursos CEF, browsers e callbacks em novos módulos Pawn.

### Configuração do CEF no projeto

As principais constantes estão em `include/CefConfig.inc`:

| Configuração | Valor atual | Função |
|---|---:|---|
| `CEF_HUD_BROWSER_ID` | `14000` | Identificador único do browser do HUD |
| `CEF_HUD_RESOURCE` | `HungerThirst` | Nome do recurso empacotado registrado no servidor |
| `CEF_HUD_RESOURCE_URL` | `http://cef/HungerThirst/index.html` | Página carregada pelo browser |
| `CEF_HUD_REFRESH_INTERVAL` | `250 ms` | Atualização rápida de status no HUD |
| `CEF_HUD_METABOLISM_INTERVAL` | `60.000 ms` | Redução periódica de fome e sede |
| `CEF_HUD_CHAT_KEY` | `0x54` (`T`) | Tecla reservada pelo projeto para integração futura do chat |

O estado individual de cada jogador é armazenado em `InformacoesHudJogador[MAX_PLAYERS][E_HUD_DATA]`. Os dados são inicializados na conexão/spawn e os timers são interrompidos na morte ou desconexão. No `config.json`, o gamemode principal é definido em `pawn.main_scripts` como `gm 1`; o componente CEF deve estar presente em `components/` junto ao servidor Open.MP.

<a id="estrutura-do-projeto"></a>
## Estrutura do projeto

```text
gamemodes/
  gm.pwn             # Entrypoint, include dos módulos e callbacks principais
include/
  *.inc              # Cabeçalhos Pawn compartilhados, configurações e enums
modules/
  *.pwn              # Implementações dos sistemas separados em módulos
maps/
  *.pwn              # Construção e posição de objetos dos mapas
scriptfiles/
  cef/               # Pacotes .pak e manifests das interfaces CEF
components/
  Cef.dll/Cef.so     # Componente CEF do servidor
  *.dll/*.so         # Demais componentes Open.MP
plugins/
  *.dll/*.so         # Plugins legados, como MySQL, streamer e crashdetect
qawno/
  *.dll              # Recursos do editor/compilador Qawno no Windows
models/
  # Recursos de modelos utilizados pelo servidor
config.json          # Configuração principal do servidor Open.MP
Banco_De_Dados.sql   # Estrutura completa das tabelas MySQL
```

Separação prática do código Pawn:

- **Cabeçalhos/configuração:** arquivos `.inc` em `include/` (`CefConfig.inc`, `Data.inc`, `Defines.inc`, `MysqlConnect.inc`, entre outros).
- **Implementações:** módulos `.pwn` em `modules/`.
- **Entrypoint:** `gamemodes/gm.pwn` centraliza os includes, inicialização e callbacks públicos.
- **Mapas:** arquivos `.pwn` em `maps/`.
- **Scripts auxiliares:** filtroscripts em `filterscripts/`.
- **Interfaces externas:** recursos CEF empacotados em `scriptfiles/cef/`.

<a id="banco-de-dados"></a>
## Banco de dados

Execute o script abaixo no MySQL para criar o banco e as tabelas utilizadas pela gamemode:

```sql

DROP TABLE IF EXISTS player_vehicles_slots;
DROP TABLE IF EXISTS banido;
DROP TABLE IF EXISTS org_vault_items;
DROP TABLE IF EXISTS organization_coffer_permissions;
DROP TABLE IF EXISTS organization_coffers;
DROP TABLE IF EXISTS organization_pickup_items;
DROP TABLE IF EXISTS organization_pickups;
DROP TABLE IF EXISTS organization_members;
DROP TABLE IF EXISTS organization_ranks;
DROP TABLE IF EXISTS organizations;
DROP TABLE IF EXISTS player_agricultor_plants;
DROP TABLE IF EXISTS player_agricultor;
DROP TABLE IF EXISTS players;

CREATE DATABASE gm;
USE gm;

-- Tabela Principal
CREATE TABLE `players` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(24) NOT NULL,
  `senha` VARCHAR(65) NOT NULL,
  `email` VARCHAR(255) NOT NULL,
  `UltimoLogin` VARCHAR(25) DEFAULT NULL,
  `IP` VARCHAR(16) DEFAULT NULL,
  `Dinheiro` INT NOT NULL DEFAULT 0,
  `conta_verficada` TINYINT NOT NULL DEFAULT 0,
  `nivel_administrador` INT NOT NULL DEFAULT 0,
  `skin` INT NOT NULL DEFAULT 0,
  `banimento` TINYINT NOT NULL DEFAULT 0,
  `nivel` TINYINT NOT NULL DEFAULT 0,
  `xp` TINYINT NOT NULL DEFAULT 0,
  `xpmax` TINYINT NOT NULL DEFAULT 0,
  `emprego` TINYINT NOT NULL DEFAULT 0,
  `posX` FLOAT NOT NULL DEFAULT 0,
  `posY` FLOAT NOT NULL DEFAULT 0,
  `posZ` FLOAT NOT NULL DEFAULT 0,
  `posA` FLOAT NOT NULL DEFAULT 0,
  `interior` INT NOT NULL DEFAULT 0,
  `virtual_world` INT NOT NULL DEFAULT 0,

  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_name` (`name`),
  UNIQUE KEY `uk_email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Tabela que controla todos os Banidos do Servidor

CREATE TABLE `banido` (
  `id` INT UNSIGNED NOT NULL,
  `nome` VARCHAR(24) NOT NULL,
  `ip` VARCHAR(16) NOT NULL,
  `motivo` TEXT,
  `data_ban` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

  PRIMARY KEY (`id`),
  KEY `idx_ban_ip` (`ip`),

  CONSTRAINT `fk_ban_player`
    FOREIGN KEY (`id`)
    REFERENCES `players`(`id`)
    ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Tabela que armazena os veiculos dos jogadores.
CREATE TABLE `player_vehicles_slots` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `player_id` INT UNSIGNED NOT NULL,
  `player_name` VARCHAR(24) NOT NULL,
    `model` INT NOT NULL,
    `vehicle_name` VARCHAR(32) DEFAULT NULL,
    `buy_date` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    `posVehicleX` FLOAT NOT NULL,
    `posVehicleY` FLOAT NOT NULL,
    `posVehicleZ` FLOAT NOT NULL,
    `posVehicleA` FLOAT NOT NULL,

    `interior` INT NOT NULL DEFAULT 0,
    `virtual_world` INT NOT NULL DEFAULT 0,

    PRIMARY KEY (`id`),
    KEY `idx_player_vehicles` (`player_id`),
    KEY `idx_player_vehicle_name` (`player_name`),

    CONSTRAINT `fk_slots_player`
        FOREIGN KEY (`player_id`)
        REFERENCES `players`(`id`)
        ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Dados do emprego de Agricultor e o estado de cada plantacao.
CREATE TABLE `player_agricultor` (
    `player_id` INT UNSIGNED NOT NULL,
    `mudas` INT NOT NULL DEFAULT 0,
    `mudas_plantadas` INT NOT NULL DEFAULT 0,
    `colheitas` INT NOT NULL DEFAULT 0,
    `cafe_estoque` INT NOT NULL DEFAULT 0,
    `lotes_ensacados` INT NOT NULL DEFAULT 0,

    PRIMARY KEY (`player_id`),
    CONSTRAINT `fk_agricultor_player`
        FOREIGN KEY (`player_id`) REFERENCES `players`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `player_agricultor_plants` (
    `player_id` INT UNSIGNED NOT NULL,
    `slot` TINYINT UNSIGNED NOT NULL,
    `owner_name` VARCHAR(25) NOT NULL DEFAULT '',
    `start_x` DOUBLE NOT NULL DEFAULT 0,
    `start_y` DOUBLE NOT NULL DEFAULT 0,
    `start_z` DOUBLE NOT NULL DEFAULT 0,
    `start_rx` DOUBLE NOT NULL DEFAULT 0,
    `start_ry` DOUBLE NOT NULL DEFAULT 0,
    `start_rz` DOUBLE NOT NULL DEFAULT 0,
    `end_x` DOUBLE NOT NULL DEFAULT 0,
    `end_y` DOUBLE NOT NULL DEFAULT 0,
    `end_z` DOUBLE NOT NULL DEFAULT 0,
    `end_rx` DOUBLE NOT NULL DEFAULT 0,
    `end_ry` DOUBLE NOT NULL DEFAULT 0,
    `end_rz` DOUBLE NOT NULL DEFAULT 0,
    `world` INT NOT NULL DEFAULT 0,
    `interior` INT NOT NULL DEFAULT 0,
    `stage` TINYINT NOT NULL DEFAULT 0,
    `growth_start` INT NOT NULL DEFAULT 0,
    `growth_end` INT NOT NULL DEFAULT 0,

    PRIMARY KEY (`player_id`, `slot`),
    CONSTRAINT `fk_agricultor_plant_player`
        FOREIGN KEY (`player_id`) REFERENCES `players`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Dados principais das organizacoes. O id do banco e a identificacao publica.
CREATE TABLE `organizations` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `name` VARCHAR(32) NOT NULL,
    `required_level` INT NOT NULL DEFAULT 0,
    `treasury` DECIMAL(14,2) NOT NULL DEFAULT 0.00,
    `region` VARCHAR(32) NOT NULL DEFAULT '',
    `color` INT UNSIGNED NOT NULL DEFAULT 0,
    `min_x` FLOAT NOT NULL DEFAULT 0,
    `min_y` FLOAT NOT NULL DEFAULT 0,
    `max_x` FLOAT NOT NULL DEFAULT 0,
    `max_y` FLOAT NOT NULL DEFAULT 0,
    `area_enabled` TINYINT(1) NOT NULL DEFAULT 0,
    `hq_interior` INT NOT NULL DEFAULT 0,
    `hq_virtual_world` INT NOT NULL DEFAULT 0,
    `entry_interior` INT NOT NULL DEFAULT 0,
    `entry_virtual_world` INT NOT NULL DEFAULT 0,
    `entry_x` FLOAT NOT NULL DEFAULT 0,
    `entry_y` FLOAT NOT NULL DEFAULT 0,
    `entry_z` FLOAT NOT NULL DEFAULT 0,
    `entry_angle` FLOAT NOT NULL DEFAULT 0,
    `exit_x` FLOAT NOT NULL DEFAULT 0,
    `exit_y` FLOAT NOT NULL DEFAULT 0,
    `exit_z` FLOAT NOT NULL DEFAULT 0,
    `exit_angle` FLOAT NOT NULL DEFAULT 0,
    `hq_enabled` TINYINT(1) NOT NULL DEFAULT 0,
    `coffers_enabled` TINYINT(1) NOT NULL DEFAULT 0,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_organizations_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `organization_ranks` (
    `org_id` INT UNSIGNED NOT NULL,
    `rank_id` TINYINT UNSIGNED NOT NULL,
    `name` VARCHAR(31) NOT NULL,
    `skin` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`org_id`, `rank_id`),
    CONSTRAINT `fk_org_rank_org` FOREIGN KEY (`org_id`) REFERENCES `organizations` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `organization_members` (
    `org_id` INT UNSIGNED NOT NULL,
    `player_id` INT UNSIGNED NOT NULL,
    `rank_id` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `joined_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`org_id`, `player_id`),
    UNIQUE KEY `uk_organization_member_player` (`player_id`),
    KEY `idx_organization_members_rank` (`org_id`, `rank_id`),
    CONSTRAINT `fk_org_member_org` FOREIGN KEY (`org_id`) REFERENCES `organizations` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_org_member_player` FOREIGN KEY (`player_id`) REFERENCES `players` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `organization_pickups` (
    `org_id` INT UNSIGNED NOT NULL,
    `slot` TINYINT UNSIGNED NOT NULL,
    `type` TINYINT UNSIGNED NOT NULL,
    `model` INT NOT NULL DEFAULT 0,
    `world` INT NOT NULL DEFAULT 0,
    `interior` INT NOT NULL DEFAULT 0,
    `x` FLOAT NOT NULL DEFAULT 0,
    `y` FLOAT NOT NULL DEFAULT 0,
    `z` FLOAT NOT NULL DEFAULT 0,
    `angle` FLOAT NOT NULL DEFAULT 0,
    PRIMARY KEY (`org_id`, `slot`),
    CONSTRAINT `fk_org_pickup_org` FOREIGN KEY (`org_id`) REFERENCES `organizations` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `organization_pickup_items` (
    `org_id` INT UNSIGNED NOT NULL,
    `pickup_slot` TINYINT UNSIGNED NOT NULL,
    `item_slot` TINYINT UNSIGNED NOT NULL,
    `item_id` INT NOT NULL,
    PRIMARY KEY (`org_id`, `pickup_slot`, `item_slot`),
    CONSTRAINT `fk_org_pickup_item_pickup` FOREIGN KEY (`org_id`, `pickup_slot`) REFERENCES `organization_pickups` (`org_id`, `slot`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `organization_coffers` (
    `org_id` INT UNSIGNED NOT NULL,
    `coffer_id` SMALLINT UNSIGNED NOT NULL,
    `name` VARCHAR(31) NOT NULL,
    `type` TINYINT UNSIGNED NOT NULL,
    PRIMARY KEY (`org_id`, `coffer_id`),
    CONSTRAINT `fk_org_coffer_org` FOREIGN KEY (`org_id`) REFERENCES `organizations` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `organization_coffer_permissions` (
    `org_id` INT UNSIGNED NOT NULL,
    `coffer_id` SMALLINT UNSIGNED NOT NULL,
    `player_id` INT UNSIGNED NOT NULL,
    `can_access` TINYINT(1) NOT NULL DEFAULT 0,
    PRIMARY KEY (`org_id`, `coffer_id`, `player_id`),
    KEY `idx_org_coffer_permission_player` (`player_id`),
    CONSTRAINT `fk_org_coffer_permission_coffer` FOREIGN KEY (`org_id`, `coffer_id`) REFERENCES `organization_coffers` (`org_id`, `coffer_id`) ON DELETE CASCADE,
    CONSTRAINT `fk_org_coffer_permission_member` FOREIGN KEY (`org_id`, `player_id`) REFERENCES `organization_members` (`org_id`, `player_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Uma linha por item/slot: ID, nome persistido e quantidade, em qualquer cofre.
CREATE TABLE `org_vault_items` (
    `org_id` INT UNSIGNED NOT NULL,
    `coffer_id` SMALLINT UNSIGNED NOT NULL,
    `slot` SMALLINT UNSIGNED NOT NULL,
    `item_id` INT UNSIGNED NOT NULL,
    `item_name` VARCHAR(32) NOT NULL,
    `quantity` INT UNSIGNED NOT NULL,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`org_id`, `coffer_id`, `slot`),
    KEY `idx_org_vault_item` (`org_id`, `item_id`),
    CONSTRAINT `fk_org_vault_coffer` FOREIGN KEY (`org_id`, `coffer_id`) REFERENCES `organization_coffers` (`org_id`, `coffer_id`) ON DELETE CASCADE,
    CONSTRAINT `chk_org_vault_quantity` CHECK (`quantity` > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

```

<a id="configuracao-mysql"></a>
## Configuração MySQL

A gamemode carrega endereço, usuário, banco e senha de um arquivo DOF2. Configure esses valores de acordo com seu ambiente. Use uma senha própria e não compartilhe nem registre credenciais em logs.

Exemplo da rotina de carregamento (a senha foi omitida dos logs):

```cpp
stock LoadDBsettings(const filename[])
{
    if (DOF2::FileExists(filename))
    {
        format(host, sizeof(host), "%s", DOF2::GetString(filename, "address"));
        format(username, sizeof(username), "%s", DOF2::GetString(filename, "user"));
        format(database, sizeof(database), "%s", DOF2::GetString(filename, "database"));
        format(pass, sizeof(pass), "%s", DOF2::GetString(filename, "password"));
    }
    else
    {
        DOF2::CreateFile(filename);
        DOF2::SetString(filename, "address", "127.0.0.1");
        DOF2::SetString(filename, "user", "SEU_USUARIO");
        DOF2::SetString(filename, "database", "gm");
        DOF2::SetString(filename, "password", "SUA_SENHA");
        DOF2::SaveFile();

        format(host, sizeof(host), "127.0.0.1");
        format(username, sizeof(username), "SEU_USUARIO");
        format(database, sizeof(database), "gm");
        format(pass, sizeof(pass), "SUA_SENHA");
    }
}
```

<a id="creditos"></a>
## Créditos

- **Criador e desenvolvedor:** Blankillthedev
- **Experiência informada:** 8 anos de programação em Pawn