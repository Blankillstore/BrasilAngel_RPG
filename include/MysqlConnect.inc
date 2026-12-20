
#if defined _CONNECT_MYSQL_INC_
    #endinput
#endif
#define _CONNECT_MYSQL_INC_
#include <YSI_Coding\y_hooks>

new host[16], username[MAX_PLAYER_NAME], database[MAX_PLAYER_NAME], pass[16];
new MySQL:ConnectSql;

hook OnGameModeInit()
{
    SetGameModeText("Roleplay");
    bcrypt_set_thread_limit(2);
	LoadDBsettings(DEFINITION_PASTA_MYSQL);

    //Iniciar Conexão ao Banco de Dados
    ConnectSql = mysql_connect(host, username, pass, database);


    if(mysql_errno() == 0)
    {
        print("===================================================================");
		printf("Servidor %s Banco De dados [Mysql]\n", NOME_SERVIDOR);
		printf("| MySQL: | '%s' essa database foi connectada com sucesso!", database);
		print("| MySQL: | Verificando Tabelas");
		print("| MySQL: | Tabela Players Carregada Com Sucesso!");
		print("===================================================================");

        // Tabela Players
		mysql_query(ConnectSql,
			"CREATE TABLE IF NOT EXISTS players (\
				id INT UNSIGNED NOT NULL AUTO_INCREMENT,\
				name VARCHAR(24) NOT NULL,\
				senha VARCHAR(65) NOT NULL,\
				email VARCHAR(255) NOT NULL,\
				UltimoLogin VARCHAR(25) DEFAULT NULL,\
				IP VARCHAR(16) DEFAULT NULL,\
				Dinheiro INT NOT NULL DEFAULT 0,\
				conta_verficada TINYINT NOT NULL DEFAULT 0,\
				nivel_administrador INT NOT NULL DEFAULT 0,\
				skin INT NOT NULL DEFAULT 0,\
				banimento TINYINT NOT NULL DEFAULT 0, \
				nivel TINYINT NOT NULL DEFAULT 0, \
				xp TINYINT NOT NULL DEFAULT 0, \
				xpmax TINYINT NOT NULL DEFAULT 0, \
				emprego TINYINT NOT NULL DEFAULT 0, \
				posX FLOAT NOT NULL DEFAULT 0,\
				posY FLOAT NOT NULL DEFAULT 0,\
				posZ FLOAT NOT NULL DEFAULT 0,\
				posA FLOAT NOT NULL DEFAULT 0,\
				interior INT NOT NULL DEFAULT 0,\
				virtual_world INT NOT NULL DEFAULT 0,\
				PRIMARY KEY (id),\
				UNIQUE KEY uk_name (name),\
				UNIQUE KEY uk_email (email)\
			) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;"
		);

		// Atualiza bancos existentes sem descartar os dados das contas.
		mysql_query(ConnectSql,
			"ALTER TABLE players ADD COLUMN IF NOT EXISTS interior INT NOT NULL DEFAULT 0", false);
		mysql_query(ConnectSql,
			"ALTER TABLE players ADD COLUMN IF NOT EXISTS virtual_world INT NOT NULL DEFAULT 0", false);

		//Tabela Banido IP
		mysql_query(ConnectSql,
			"CREATE TABLE IF NOT EXISTS banido (\
				id INT NOT NULL, \
					nome VARCHAR(25) NOT NULL, \
				IP VARCHAR(16), \
				motivo TEXT, \
				data_ban DATETIME DEFAULT CURRENT_TIMESTAMP, \
					PRIMARY KEY (id)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;", false);

		mysql_query(ConnectSql,
			"CREATE TABLE IF NOT EXISTS player_vehicles_slots (\
				id INT UNSIGNED NOT NULL AUTO_INCREMENT, \
				player_id INT UNSIGNED NOT NULL, \
				player_name VARCHAR(25) NOT NULL, \
				model INT NOT NULL, \
				vehicle_name VARCHAR(32) NOT NULL, \
				posVehicleX DOUBLE DEFAULT 0, \
				posVehicleY DOUBLE DEFAULT 0, \
				posVehicleZ DOUBLE DEFAULT 0, \
				posVehicleA DOUBLE DEFAULT 0, \
				PRIMARY KEY (id), \
				INDEX idx_vehicle_player (player_id), \
				INDEX idx_vehicle_player_name (player_name)\
			) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;", false);

		mysql_query(ConnectSql,
			"CREATE TABLE IF NOT EXISTS organizations (\
				id INT UNSIGNED NOT NULL AUTO_INCREMENT,\
				name VARCHAR(32) NOT NULL,\
				required_level INT NOT NULL DEFAULT 0,\
				treasury DECIMAL(14,2) NOT NULL DEFAULT 0.00,\
				region VARCHAR(32) NOT NULL DEFAULT '',\
				color BIGINT NOT NULL DEFAULT 0,\
				min_x FLOAT NOT NULL DEFAULT 0, min_y FLOAT NOT NULL DEFAULT 0,\
				max_x FLOAT NOT NULL DEFAULT 0, max_y FLOAT NOT NULL DEFAULT 0,\
				area_enabled TINYINT(1) NOT NULL DEFAULT 0,\
				hq_interior INT NOT NULL DEFAULT 0, hq_virtual_world INT NOT NULL DEFAULT 0,\
				entry_interior INT NOT NULL DEFAULT 0, entry_virtual_world INT NOT NULL DEFAULT 0,\
				entry_x FLOAT NOT NULL DEFAULT 0, entry_y FLOAT NOT NULL DEFAULT 0,\
				entry_z FLOAT NOT NULL DEFAULT 0, entry_angle FLOAT NOT NULL DEFAULT 0,\
				exit_x FLOAT NOT NULL DEFAULT 0, exit_y FLOAT NOT NULL DEFAULT 0,\
				exit_z FLOAT NOT NULL DEFAULT 0, exit_angle FLOAT NOT NULL DEFAULT 0,\
				hq_enabled TINYINT(1) NOT NULL DEFAULT 0, coffers_enabled TINYINT(1) NOT NULL DEFAULT 0,\
				created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,\
				updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,\
				PRIMARY KEY (id), UNIQUE KEY uk_organizations_name (name)\
			) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;", false);

		mysql_query(ConnectSql,
			"ALTER TABLE organizations MODIFY COLUMN color BIGINT NOT NULL DEFAULT 0", false);

		mysql_query(ConnectSql,
			"CREATE TABLE IF NOT EXISTS organization_ranks (\
				org_id INT UNSIGNED NOT NULL, rank_id TINYINT UNSIGNED NOT NULL,\
				name VARCHAR(31) NOT NULL, skin SMALLINT UNSIGNED NOT NULL DEFAULT 0,\
				PRIMARY KEY (org_id, rank_id),\
				CONSTRAINT fk_org_rank_org FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE CASCADE\
			) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;", false);

		mysql_query(ConnectSql,
			"CREATE TABLE IF NOT EXISTS organization_members (\
				org_id INT UNSIGNED NOT NULL, player_id INT UNSIGNED NOT NULL,\
				rank_id TINYINT UNSIGNED NOT NULL DEFAULT 0,\
				joined_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,\
				PRIMARY KEY (org_id, player_id), UNIQUE KEY uk_organization_member_player (player_id),\
				KEY idx_organization_members_rank (org_id, rank_id),\
				CONSTRAINT fk_org_member_org FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE CASCADE,\
				CONSTRAINT fk_org_member_player FOREIGN KEY (player_id) REFERENCES players(id) ON DELETE CASCADE\
			) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;", false);

		mysql_query(ConnectSql,
			"CREATE TABLE IF NOT EXISTS organization_pickups (\
				org_id INT UNSIGNED NOT NULL, slot TINYINT UNSIGNED NOT NULL,\
				type TINYINT UNSIGNED NOT NULL, model INT NOT NULL DEFAULT 0,\
				world INT NOT NULL DEFAULT 0, interior INT NOT NULL DEFAULT 0,\
				x FLOAT NOT NULL DEFAULT 0, y FLOAT NOT NULL DEFAULT 0,\
				z FLOAT NOT NULL DEFAULT 0, angle FLOAT NOT NULL DEFAULT 0,\
				PRIMARY KEY (org_id, slot),\
				CONSTRAINT fk_org_pickup_org FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE CASCADE\
			) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;", false);

		mysql_query(ConnectSql,
			"CREATE TABLE IF NOT EXISTS organization_pickup_items (\
				org_id INT UNSIGNED NOT NULL, pickup_slot TINYINT UNSIGNED NOT NULL,\
				item_slot TINYINT UNSIGNED NOT NULL, item_id INT NOT NULL,\
				PRIMARY KEY (org_id, pickup_slot, item_slot),\
				CONSTRAINT fk_org_pickup_item_pickup FOREIGN KEY (org_id, pickup_slot)\
				REFERENCES organization_pickups(org_id, slot) ON DELETE CASCADE\
			) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;", false);

		mysql_query(ConnectSql,
			"CREATE TABLE IF NOT EXISTS organization_coffers (\
				org_id INT UNSIGNED NOT NULL, coffer_id SMALLINT UNSIGNED NOT NULL,\
				name VARCHAR(31) NOT NULL, type TINYINT UNSIGNED NOT NULL,\
				PRIMARY KEY (org_id, coffer_id),\
				CONSTRAINT fk_org_coffer_org FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE CASCADE\
			) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;", false);

		mysql_query(ConnectSql,
			"CREATE TABLE IF NOT EXISTS organization_coffer_permissions (\
				org_id INT UNSIGNED NOT NULL, coffer_id SMALLINT UNSIGNED NOT NULL,\
				player_id INT UNSIGNED NOT NULL, can_access TINYINT(1) NOT NULL DEFAULT 0,\
				PRIMARY KEY (org_id, coffer_id, player_id), KEY idx_org_coffer_permission_player (player_id),\
				CONSTRAINT fk_org_coffer_permission_coffer FOREIGN KEY (org_id, coffer_id)\
				REFERENCES organization_coffers(org_id, coffer_id) ON DELETE CASCADE,\
				CONSTRAINT fk_org_coffer_permission_member FOREIGN KEY (org_id, player_id)\
				REFERENCES organization_members(org_id, player_id) ON DELETE CASCADE\
			) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;", false);

		mysql_query(ConnectSql,
			"CREATE TABLE IF NOT EXISTS org_vault_items (\
				org_id INT UNSIGNED NOT NULL,\
				coffer_id SMALLINT UNSIGNED NOT NULL,\
				slot SMALLINT UNSIGNED NOT NULL,\
				item_id INT UNSIGNED NOT NULL,\
				item_name VARCHAR(32) NOT NULL,\
				quantity INT UNSIGNED NOT NULL DEFAULT 0,\
				updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,\
				PRIMARY KEY (org_id, coffer_id, slot),\
				KEY idx_org_vault_item (org_id, item_id),\
				CONSTRAINT fk_org_vault_coffer FOREIGN KEY (org_id, coffer_id)\
				REFERENCES organization_coffers(org_id, coffer_id) ON DELETE CASCADE,\
				CONSTRAINT chk_org_vault_quantity CHECK (quantity > 0)\
			) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;", false);

    }
    else
    {
        print("===================================================================");
		printf("Servidor %s Banco de Dados [Mysql]\n", NOME_SERVIDOR);
		printf("| MySQL | ERRO: nao foi possivel connectar a database '%s'!", database);
		print("===================================================================");

		SendRconCommand("exit");
    }
    return 1;
}


stock LoadDBsettings(const filename[])
{
	if(DOF2::FileExists(filename))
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
		DOF2::SetString(filename, "user", "root");
		DOF2::SetString(filename, "database", "nomedatabase");
		DOF2::SetString(filename, "password", "senhamysql");
		DOF2::SaveFile();

		format(host, sizeof(host), "127.0.0.1");
		format(username, sizeof(username), "root");
		format(database, sizeof(database), "gm");
		format(pass, sizeof(pass), "rossine88");
	}
}
