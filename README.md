<h1 align="center">Gamemode Open.MP / SA-MP</h1>

<p align="center">
  Base de gamemode com persistência MySQL, criada para servir como ponto de partida para servidores.
</p>

## Atalhos

- [Sobre o projeto](#sobre-o-projeto)
- [Banco de dados](#banco-de-dados)
- [Configuração MySQL](#configuracao-mysql)
- [Créditos](#creditos)

<a id="sobre-o-projeto"></a>
## Sobre o projeto

Esta gamemode foi desenvolvida do zero para Open.MP/SA-MP e pode ser usada como base para a criação de servidores. O MySQL é utilizado como sistema principal de persistência. O modelo de disponibilização informado pelo criador é de venda única.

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