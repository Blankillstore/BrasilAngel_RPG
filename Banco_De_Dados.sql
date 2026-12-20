
CREATE DATABASE IF NOT EXISTS gm;
USE gm;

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
    `color` BIGINT NOT NULL DEFAULT 0,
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

-- Inserir Players Padrães
INSERT INTO `players` (`id`, `name`, `senha`, `email`, `UltimoLogin`, `IP`, `Dinheiro`, `conta_verficada`, `nivel_administrador`, `skin`, `banimento`, `nivel`, `xp`, `xpmax`, `emprego`, `posX`, `posY`, `posZ`, `posA`, `interior`, `virtual_world`) VALUES
	(1, 'KickButtowski', '$2b$12$kzN1HcM3xhklgxnxUPCiFuaWjDfdZGXe6auC1EppJOF.lUiQ0GRqC', 'kickbuttowski@example.com', '2026-12-19 23:42:00', '127.0.0.1', 1000, 1, 5, 97, 0, 0, 0, 0, -1, 1212.24, -1240.17, 15.75, 267.8, 0, 0),
	(2, 'Erick', '$2b$12$nBANv0vd6IefuSymOGirkOStGCMpBUkC9a6ojAFHy1MZj4spS0p8i', 'erick@example.com', '2026-12-19 19:59:06', '127.0.0.1', 500, 1, 0, 97, 0, 0, 0, 0, -1, 2477.19, -1665.69, 13.33, 333.59, 0, 0);


-- Organizacao inicial restaurada do backup.
INSERT INTO `organizations` (`id`, `name`, `required_level`, `treasury`, `region`, `color`, `min_x`, `min_y`, `max_x`, `max_y`, `area_enabled`, `hq_interior`, `hq_virtual_world`, `entry_interior`, `entry_virtual_world`, `entry_x`, `entry_y`, `entry_z`, `entry_angle`, `exit_x`, `exit_y`, `exit_z`, `exit_angle`, `hq_enabled`, `coffers_enabled`, `created_at`, `updated_at`) VALUES
    (1, 'GROOVE_STREET', 1, 100.00, 'Ganton', 8405247, 2205.03, -1911.2, 2633.35, -1479.96, 1, 3, 1001, 0, 0, 2495.42, -1691.14, 14.7656, 180.883, 2496, -1692.08, 1014.74, 177.816, 1, 1, '2026-12-19 17:45:48', '2026-12-19 21:06:55'),
    (2, 'BALLAS', 1, 100.00, 'Market', -520035841, 1064.39, -1443.9, 1417.05, -1147.92, 1, 8, 1002, 0, 0, 1179.81, -1254.72, 18.8908, 99.515, 2365.25, -1135.58, 1050.88, 359.037, 1, 1, '2026-12-20 00:04:12', '2026-12-20 00:10:16');

INSERT INTO `organization_ranks` (`org_id`, `rank_id`, `name`, `skin`) VALUES
    (1, 0, 'Lider', 269),
    (2, 0, 'Lider', 104);

INSERT INTO `organization_pickups` (`org_id`, `slot`, `type`, `model`, `world`, `interior`, `x`, `y`, `z`, `angle`) VALUES
    (1, 0, 3, 1272, 0, 0, 2495.42, -1691.14, 14.7656, 180.883),
    (1, 1, 5, 62, 0, 0, 2493.38, -1667.52, 13.3438, 87.1953),
    (1, 2, 2, 0, 0, 0, 2473.61, -1697, 13.5166, 1.65446),
    (1, 3, 4, 1239, 1001, 3, 2495.74, -1708.73, 1014.74, 176.16),
    (1, 4, 1, 0, 1001, 3, 2492.53, -1702.33, 1018.34, 147.019),
    (2, 0, 3, 1272, 0, 0, 1179.81, -1254.72, 18.8908, 99.515),
    (2, 1, 1, 0, 1002, 8, 2373.25, -1126.01, 1050.88, 263.198),
    (2, 2, 4, 1239, 1002, 8, 2361.33, -1133.5, 1050.88, 148.349),
    (2, 3, 5, 59, 0, 0, 1183.82, -1256.14, 15.1797, 177.826),
    (2, 4, 2, 0, 0, 0, 1183.82, -1256.14, 15.1797, 177.826);

INSERT INTO `organization_pickup_items` (`org_id`, `pickup_slot`, `item_slot`, `item_id`) VALUES
    (1, 2, 0, 411),
    (1, 2, 1, 412),
    (1, 2, 2, 560),
    (1, 2, 3, 506),
    (1, 2, 4, 522),
    (1, 2, 5, 521),
    (1, 2, 6, 468),
    (1, 4, 0, 4),
    (1, 4, 1, 25),
    (1, 4, 2, 30),
    (1, 4, 3, 34),
    (1, 4, 4, 32),
    (1, 4, 5, 41),
    (1, 4, 6, 1000),
    (1, 4, 7, 35),
    (2, 1, 0, 4),
    (2, 1, 1, 24),
    (2, 1, 2, 30),
    (2, 1, 3, 34),
    (2, 1, 4, 1000),
    (2, 1, 5, 32),
    (2, 1, 6, 35),
    (2, 4, 0, 411),
    (2, 4, 1, 506);

INSERT INTO `organization_coffers` (`org_id`, `coffer_id`, `name`, `type`) VALUES
    (1, 1, 'membros', 2),
    (2, 1, 'Lideranca', 1),
    (2, 2, 'BabaOvos', 3),
    (2, 3, 'MinhaQuenga', 4);

INSERT INTO `organization_members` (`org_id`, `player_id`, `rank_id`, `joined_at`) VALUES
    (2, 1, 0, '2026-12-20 00:09:29');

INSERT INTO `organization_coffer_permissions` (`org_id`, `coffer_id`, `player_id`, `can_access`) VALUES
    (2, 1, 1, 1),
    (2, 2, 1, 1),
    (2, 3, 1, 1);
