stock SavePlayerConta(playerid) //Salvar Usuario que ja Existe no Banco de Dados
{
    if(!Player[playerid][Logado] || Player[playerid][DB_ID] <= 0) return 0;

    // Atualiza posição atual
    GetPlayerPos(playerid, Player[playerid][DB_PosX], Player[playerid][DB_PosY], Player[playerid][DB_PosZ]);
    GetPlayerFacingAngle(playerid, Player[playerid][DB_PosA]);
    Player[playerid][DB_Interior] = GetPlayerInterior(playerid);
    Player[playerid][DB_VirtualWorld] = GetPlayerVirtualWorld(playerid);

    new query[512];
    mysql_format(ConnectSql, query, sizeof(query),
        "UPDATE players SET \
            UltimoLogin = NOW(), \
            IP = '%e', \
            Dinheiro = %d, \
            conta_verficada = %d, \
            nivel_administrador = %d, \
            skin = %d, \
            banimento = %d, \
            nivel = %d, \
            xp = %d, \
            xpmax = %d, \
            emprego = %d, \
            posX = %.2f, \
            posY = %.2f, \
            posZ = %.2f, \
            posA = %.2f, \
            interior = %d, \
            virtual_world = %d \
        WHERE id = %d LIMIT 1",
        Player[playerid][DB_IP],
        Player[playerid][DB_Dinheiro],
        Player[playerid][DB_CONTA_VERFICADA],
        Player[playerid][DB_ADMIN],
        Player[playerid][DB_SKIN],
        Player[playerid][DB_BANIMENTO],
        Player[playerid][DB_NIVEL],
        Player[playerid][DB_XP],
        Player[playerid][DB_XPMAX],
        Player[playerid][DB_EMPREGO],
        Player[playerid][DB_PosX],
        Player[playerid][DB_PosY],
        Player[playerid][DB_PosZ],
        Player[playerid][DB_PosA],
        Player[playerid][DB_Interior],
        Player[playerid][DB_VirtualWorld],
        Player[playerid][DB_ID]
    );


    mysql_tquery(ConnectSql, query);
    SavePlayerAgricultor(playerid);
    printf("| Mysql | Salvando Conta %s", PlayerName(playerid));
    return 1;
}

//Chamar a função de criar conta
// Salva os contadores do Agricultor e todos os slots de plantacao.
stock SavePlayerAgricultor(playerid)
{
    if(!PlayerAgricultorLoaded[playerid] || Player[playerid][DB_ID] <= 0)
        return 0;

    new query[2048];
    new mudas = Player[playerid][DB_MUDA];

    // A muda e descontada ao abrir o editor. Ela volta ao inventario se o
    // jogador desconectar antes de confirmar a posicao.
    if(ObjectPlantAtived[playerid])
        mudas++;

    mysql_format(ConnectSql, query, sizeof(query),
        "INSERT INTO player_agricultor (player_id, mudas, mudas_plantadas, colheitas, cafe_estoque, lotes_ensacados) VALUES (%d, %d, %d, %d, %d, %d) ON DUPLICATE KEY UPDATE mudas = VALUES(mudas), mudas_plantadas = VALUES(mudas_plantadas), colheitas = VALUES(colheitas), cafe_estoque = VALUES(cafe_estoque), lotes_ensacados = VALUES(lotes_ensacados)",
        Player[playerid][DB_ID], mudas, PlayerPlantTotal[playerid],
        PlayerPlantHarvests[playerid], PlayerPlantCoffeeStock[playerid], PlayerPlantPackedBatches[playerid]);
    mysql_tquery(ConnectSql, query);

    for(new slot = 0; slot < MAX_PLANTACAO; slot++)
    {
        new E_PLANT_STAGE:stage = PlayerPlant[playerid][slot][PlantStage];
        new growthStart = PlayerPlant[playerid][slot][PlantGrowthStart];
        new growthEnd = PlayerPlant[playerid][slot][PlantGrowthEnd];

        // Acoes de 10 segundos nao podem sobreviver ao logout. A planta que
        // estava sendo plantada continua crescendo e a que estava sendo
        // colhida volta a ficar pronta ao retornar.
        if(stage == PLANT_STAGE_PLANTING)
        {
            stage = PLANT_STAGE_GROWING;
            growthStart = gettime();
            growthEnd = growthStart + TEMPO_CRESCIMENTO;
        }
        else if(stage == PLANT_STAGE_HARVESTING)
        {
            stage = PLANT_STAGE_READY;
            growthStart = 0;
            growthEnd = 0;
        }

        if(stage == PLANT_STAGE_EMPTY)
        {
            mysql_format(ConnectSql, query, sizeof(query),
                "INSERT INTO player_agricultor_plants (player_id, slot, stage) VALUES (%d, %d, 0) ON DUPLICATE KEY UPDATE stage = 0, growth_start = 0, growth_end = 0",
                Player[playerid][DB_ID], slot);
        }
        else
        {
            mysql_format(ConnectSql, query, sizeof(query),
                "INSERT INTO player_agricultor_plants (player_id, slot, owner_name, start_x, start_y, start_z, start_rx, start_ry, start_rz, end_x, end_y, end_z, end_rx, end_ry, end_rz, world, interior, stage, growth_start, growth_end) VALUES (%d, %d, '%e', %.4f, %.4f, %.4f, %.4f, %.4f, %.4f, %.4f, %.4f, %.4f, %.4f, %.4f, %.4f, %d, %d, %d, %d, %d) ON DUPLICATE KEY UPDATE owner_name = VALUES(owner_name), start_x = VALUES(start_x), start_y = VALUES(start_y), start_z = VALUES(start_z), start_rx = VALUES(start_rx), start_ry = VALUES(start_ry), start_rz = VALUES(start_rz), end_x = VALUES(end_x), end_y = VALUES(end_y), end_z = VALUES(end_z), end_rx = VALUES(end_rx), end_ry = VALUES(end_ry), end_rz = VALUES(end_rz), world = VALUES(world), interior = VALUES(interior), stage = VALUES(stage), growth_start = VALUES(growth_start), growth_end = VALUES(growth_end)",
                Player[playerid][DB_ID], slot, PlayerPlant[playerid][slot][PlantOwner],
                PlayerPlant[playerid][slot][PlantX], PlayerPlant[playerid][slot][PlantY], PlayerPlant[playerid][slot][PlantZ],
                PlayerPlant[playerid][slot][PlantRX], PlayerPlant[playerid][slot][PlantRY], PlayerPlant[playerid][slot][PlantRZ],
                PlayerPlant[playerid][slot][PlantEndX], PlayerPlant[playerid][slot][PlantEndY], PlayerPlant[playerid][slot][PlantEndZ],
                PlayerPlant[playerid][slot][PlantEndRX], PlayerPlant[playerid][slot][PlantEndRY], PlayerPlant[playerid][slot][PlantEndRZ],
                PlayerPlant[playerid][slot][PlantWorld], PlayerPlant[playerid][slot][PlantInterior], _:stage, growthStart, growthEnd);
        }
        mysql_tquery(ConnectSql, query);
    }
    return 1;
}

stock CriarConta(playerid)
{
    new query[256];
    mysql_format(ConnectSql, query, sizeof(query), "INSERT INTO players (name, senha, email, IP) VALUES ('%e','%e','%e','%e')", Player[playerid][DB_Nome], Player[playerid][DB_SENHA], Player[playerid][DB_EMAIL], Player[playerid][DB_IP]);
    mysql_tquery(ConnectSql, query, "OnContaCriada", "d", playerid);

    printf("| Mysql | %s Chamou a Funcao de Criar Conta Com Sucesso!", PlayerName(playerid));
    return 1;
}

//Função para Criar a Conta do Usuario
function OnContaCriada(playerid)
{
    // Se deu erro no INSERT
    if(cache_affected_rows() == 0)
    {
        new err[128];
        mysql_error(err, sizeof(err));
        printf("[MYSQL] Erro ao criar conta: %s", err);
        return 0;
    }

    //Apagar Textdraw Branca do Registro
    PlayerTextDrawHide(playerid, Tela_Login_Registro[playerid][0]);
    
    // ID gerado pelo AUTO_INCREMENT
    Player[playerid][DB_ID] = cache_insert_id();
    // Uma conta nova tambem precisa concluir o carregamento (vazio) da
    // garagem, para liberar os comandos que dependem desse estado.
    LoadPlayerVehicles(playerid);
    //Informar usuario Logado
    Player[playerid][Logado] = true;
    //Informar usuario autenticado com sucesso
    Player[playerid][Autenticado] = true;
    //Informat Conta Criada com Sucesso no Banco de Dados
    Player[playerid][DB_CONTA_VERFICADA] = 1;
    //Setar Skin Padrao
    Player[playerid][DB_SKIN] = SKIN_MASCULINA_PADRAO;
    //Setar Dinheiro Inicial
    Player[playerid][DB_Dinheiro] = DINHEIRO_INICIAL;
    //Setar Desbanimento
    Player[playerid][DB_BANIMENTO] = 0;
    //Setar Nivel e XP
    Player[playerid][DB_NIVEL] = 0;
    Player[playerid][DB_XP] = 0;
    Player[playerid][DB_XPMAX] = 0;
    Player[playerid][DB_EMPREGO] = -1;
    Player[playerid][DB_MUDA] = 0;
    PlayerAgricultorLoaded[playerid] = true;
   
    //Setar Posicoes Padrao
    Player[playerid][DB_PosX] = SPAWN_PADRAO_X;
    Player[playerid][DB_PosY] = SPAWN_PADRAO_Y;
    Player[playerid][DB_PosZ] = SPAWN_PADRAO_Z;
    Player[playerid][DB_PosA] = SPAWN_PADRAO_R;
   
    //Limpar senha 
    Player[playerid][SENHA_TEMPORARIA][0] = '\0';
   
    SetSpawnInfo(playerid, 0, Player[playerid][DB_SKIN], Player[playerid][DB_PosX], Player[playerid][DB_PosY], Player[playerid][DB_PosZ], Player[playerid][DB_PosA], WEAPON_FIST, 0, WEAPON_FIST, 0, WEAPON_FIST, 0);

    // Configure the spawn before leaving spectate, matching the normal login flow.
    TogglePlayerSpectating(playerid, false);

    //Espawnar o Player
    SpawnPlayer(playerid);
    SetPlayerInterior(playerid, 0);
    SetPlayerVirtualWorld(playerid, 0);
    SetPlayerPos(playerid, Player[playerid][DB_PosX], Player[playerid][DB_PosY],
        Player[playerid][DB_PosZ]);
    SetPlayerFacingAngle(playerid, Player[playerid][DB_PosA]);
    SetCameraBehindPlayer(playerid);
    TogglePlayerControllable(playerid, true);
    CancelSelectTextDraw(playerid);
    SavePlayerConta(playerid);
    printf("| Mysql |Conta criada com sucesso! ID [ %d ] Jogador [ %s ]", Player[playerid][DB_ID], Player[playerid][DB_Nome]);
    printf("| Mysql | Posicao de Spawn %d, %d, %d, %d | Dinheiro Inicial: %d | Conta Status [ 1 Autenticada | 0 Nao Autenticada ]: %d | Skin: %d", Player[playerid][DB_PosX], Player[playerid][DB_PosY], Player[playerid][DB_PosZ], Player[playerid][DB_PosA], Player[playerid][DB_Dinheiro],  Player[playerid][DB_CONTA_VERFICADA], Player[playerid][DB_SKIN]);
    return 1;
}

//Chamar a Função de Verificação do Banimento
stock VerificarIPBanido(playerid)
{
    new query[128], ip[32];
    GetPlayerIp(playerid, ip, sizeof ip);

    mysql_format(ConnectSql, query, sizeof(query), "SELECT nome, motivo FROM banido WHERE IP = '%e' LIMIT 1", ip);
    mysql_tquery(ConnectSql, query, "OnIPVerificado", "d", playerid);

    printf("| Mysql | Verificando ban de %s | IP %s", PlayerName(playerid), ip);
}


function OnPlayerBanSaved(playerid)
{
    if(mysql_errno(ConnectSql) != 0)
    {
        printf("[MYSQL ERROR] Falha ao banir %s | Erro %d", PlayerName(playerid), mysql_errno(ConnectSql));
        return 0;
    }

    printf("[BAN] %s banido com sucesso e salvo no banco", PlayerName(playerid));

    Player[playerid][DB_BANIMENTO] = 1;

    // atualiza players
    new query[128];
    mysql_format(ConnectSql, query, sizeof query, "UPDATE players SET banimento = 1 WHERE id = %d", Player[playerid][DB_ID]);
    mysql_tquery(ConnectSql, query);

    Kick(playerid);
    return 1;
}

//Setar o Banimento o Individo
stock SetPlayerBan(playerid, const motivo[])
{
    if(Player[playerid][DB_ID] == 0)
    {
        printf("[BAN] DB_ID = 0, cancelado");
        return 0;
    }

    new query[256], ip[32];
    GetPlayerIp(playerid, ip, sizeof ip);
    mysql_format(ConnectSql, query, sizeof query, "INSERT INTO banido (id, nome, IP, motivo) VALUES (%d, '%e', '%e', '%e')", Player[playerid][DB_ID], PlayerName(playerid), ip, motivo);
    mysql_tquery(ConnectSql, query, "OnPlayerBanSaved", "d", playerid);
    return 1;
}

//Remover o Banimento
stock RemoveBan(playerid)
{
    if(Player[playerid][DB_ID] == 0) return 0;

    new query[128];

    // Remove da tabela banido
    mysql_format(ConnectSql, query, sizeof query,
        "DELETE FROM banido WHERE id = %d LIMIT 1",
        Player[playerid][DB_ID]
    );
    mysql_tquery(ConnectSql, query);

    // Atualiza players
    mysql_format(ConnectSql, query, sizeof query,
        "UPDATE players SET banimento = 0 WHERE id = %d LIMIT 1",
        Player[playerid][DB_ID]
    );
    mysql_tquery(ConnectSql, query);

    Player[playerid][DB_BANIMENTO] = 0;

    printf("| MYSQL | %s foi DESBANIDO (Conta ID %d)", PlayerName(playerid), Player[playerid][DB_ID]
    );
    return 1;
}

stock ResetPlayerData(playerid)
{
    Player[playerid][Logado] = false;
    Player[playerid][Count] = 0;
    Player[playerid][Autenticado] = false;
    Player[playerid][DB_ID] = 0;
    Player[playerid][DB_Dinheiro] = 0;
    Player[playerid][DB_SKIN] = 0;
    Player[playerid][DB_ADMIN] = 0;
    Player[playerid][DB_CONTA_VERFICADA] = 0;
    Player[playerid][DB_BANIMENTO] = 0;
    Player[playerid][DB_MUDA] = 0;
    Player[playerid][DB_PosX] = 0.0;
    Player[playerid][DB_PosY] = 0.0;
    Player[playerid][DB_PosZ] = 0.0;
    Player[playerid][DB_PosA] = 0.0;
    Player[playerid][DB_Interior] = 0;
    Player[playerid][DB_VirtualWorld] = 0;
    Player[playerid][DB_SENHA][0] = '\0';
    Player[playerid][DB_EMAIL][0] = '\0';
    Player[playerid][DB_Nome][0] = '\0';
    Player[playerid][DB_UltimoLogin][0] = '\0';
    Player[playerid][DB_IP][0] = '\0';
    Player[playerid][SENHA_TEMPORARIA][0] = '\0';
    SenhaDigitada[playerid] = false;
    TentativaSenha[playerid] = 0;
}
