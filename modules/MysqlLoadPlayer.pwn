#include <YSI_Coding\y_hooks>

hook OnGameModeExit()
{
    DOF2_Exit();

	for(new i = 0; i < MAX_PLAYERS; i++) 
	{ 
		SavePlayerConta(i);
		if(SenhaDigitada[i] == true)
		{
			SenhaDigitada[i] = false;
		}
	}

    print("Servidor Desligado!");
    return 1;
}

//Consultar Banco de Dados para ve se o usuario tem uma contra cadrastada
stock ConsultarConta(playerid)
{
    new query[256];
    mysql_format(ConnectSql, query, sizeof(query), "SELECT * FROM players WHERE name = '%e' LIMIT 1", PlayerName(playerid));
    mysql_tquery(ConnectSql, query, "ResultadoConta", "i", playerid);
    return 1;
}

//Função para Espawnar o Usuario caso a Senha tenha Sido Digitada Corretamente
function ResultadoConta(playerid)
{
    for(new i = 0; i < MAX_TEXTDRAW_LOGIN; i++) { PlayerTextDrawHide(playerid, Tela_Login_Registro[playerid][i]); }
    CancelSelectTextDraw(playerid);

    //se a conta existir
    if (!cache_num_rows())
    {
        printf("jogador [%s] Comecou o Registro no Servidor!", PlayerName(playerid));

        new stringmsg[256];
        format(stringmsg, sizeof(stringmsg), "{FFFFFF}[ {5B6592}%s {FFFFFF}] Digite um email valido (ex: nome@email.com)", PlayerName(playerid));
        ShowPlayerDialog(playerid, DIALOG_EMAIL, DIALOG_STYLE_INPUT, "{FFFFFF}[{0F32D1}DIGITE SEU EMAIL{FFFFFF}]", stringmsg, "Continuar", "Cancelar");
   
        PlayerTextDrawShow(playerid, Tela_Login_Registro[playerid][0]);
        return 1;
    }
    
    cache_get_value_int(0, "id", Player[playerid][DB_ID]);
    cache_get_value(0, "name", Player[playerid][DB_Nome], MAX_PLAYER_NAME);
    cache_get_value_int(0, "conta_verficada", Player[playerid][DB_CONTA_VERFICADA]);

    cache_get_value_float(0, "posX", Player[playerid][DB_PosX]);
    cache_get_value_float(0, "posY", Player[playerid][DB_PosY]);
    cache_get_value_float(0, "posZ", Player[playerid][DB_PosZ]);
    cache_get_value_float(0, "posA", Player[playerid][DB_PosA]);
    cache_get_value_int(0, "interior", Player[playerid][DB_Interior]);
    cache_get_value_int(0, "virtual_world", Player[playerid][DB_VirtualWorld]);

    cache_get_value(0, "senha", Player[playerid][DB_SENHA], MAX_PLAYER_SENHA + 1);
    cache_get_value(0, "email", Player[playerid][DB_EMAIL], MAX_EMAIL);
    cache_get_value(0, "UltimoLogin", Player[playerid][DB_UltimoLogin], 25);
    cache_get_value(0, "IP", Player[playerid][DB_IP], 16);

    cache_get_value_int(0, "nivel_administrador", Player[playerid][DB_ADMIN]);
    cache_get_value_int(0, "Dinheiro", Player[playerid][DB_Dinheiro]);
    cache_get_value_int(0, "skin", Player[playerid][DB_SKIN]);
    cache_get_value_int(0, "banimento", Player[playerid][DB_BANIMENTO]);

    cache_get_value_int(0, "nivel", Player[playerid][DB_NIVEL]);
    cache_get_value_int(0, "xp", Player[playerid][DB_XP]);
    cache_get_value_int(0, "xpmax", Player[playerid][DB_XPMAX]);
    cache_get_value_int(0, "emprego", Player[playerid][DB_EMPREGO]);
    

    
    printf("Jogador [%s] ID [%d] carregou o resto dos dados do banco MYSQL", Player[playerid][DB_Nome], Player[playerid][DB_ID]);
    bcrypt_verify(playerid, "OnSenhaVerificada", Player[playerid][SENHA_TEMPORARIA], Player[playerid][DB_SENHA]);
    return 1;
}

//Função para Verificar se a Senha Foi Digitada Corretamente
function OnSenhaVerificada(playerid, bool:success)
{
    if (!success)
    {
        TentativaSenha[playerid]++;

        if (TentativaSenha[playerid] >= 3)
            Kick(playerid);
        else
        {
            new str[128];
            format(str, sizeof str, "{FF0000}Tentativa %d/3\n{FFFFFF}Senha incorreta.", TentativaSenha[playerid]);
            ShowPlayerDialog(playerid, DIALOG_TENTATIVA, DIALOG_STYLE_PASSWORD, "Senha incorreta", str, "Tentar", "Cancelar");
        }
        return 1;
    }

    SetSpawnInfo(playerid, 0, Player[playerid][DB_SKIN], Player[playerid][DB_PosX], Player[playerid][DB_PosY], Player[playerid][DB_PosZ], Player[playerid][DB_PosA], WEAPON_FIST, 0, WEAPON_FIST, 0, WEAPON_FIST, 0);

    Player[playerid][Autenticado] = true;
    Player[playerid][Logado] = true;
    TogglePlayerSpectating(playerid, false);
    SpawnPlayer(playerid);
    SetPlayerInterior(playerid, 0);
    SetPlayerVirtualWorld(playerid, 0);
    SetPlayerPos(playerid, Player[playerid][DB_PosX], Player[playerid][DB_PosY],
        Player[playerid][DB_PosZ]);
    SetPlayerFacingAngle(playerid, Player[playerid][DB_PosA]);

    ResetPlayerMoney(playerid);
    GivePlayerMoney(playerid, Player[playerid][DB_Dinheiro]);

    Player[playerid][SENHA_TEMPORARIA][0] = '\0';
    TentativaSenha[playerid] = 0;
    OrgVaultLoadPlayerMembership(playerid);
    OrgShowLoginSpawnChoice(playerid);

    // O ID MySQL ja foi carregado em ResultadoConta. Carregue os veiculos
    // agora para que /garagem fique disponivel somente apos o cache terminar.
    LoadPlayerVehicles(playerid);
    LoadPlayerAgricultor(playerid);

    printf("Login concluído para %s", PlayerName(playerid));
    return 1;
}

stock LoadAgricultorPlantObject(playerid, slot)
{
    new Float:objectX = PlayerPlant[playerid][slot][PlantEndX];
    new Float:objectY = PlayerPlant[playerid][slot][PlantEndY];
    new Float:objectZ = PlayerPlant[playerid][slot][PlantEndZ];
    new Float:objectRX = PlayerPlant[playerid][slot][PlantEndRX];
    new Float:objectRY = PlayerPlant[playerid][slot][PlantEndRY];
    new Float:objectRZ = PlayerPlant[playerid][slot][PlantEndRZ];
    new now = gettime();

    if(PlayerPlant[playerid][slot][PlantStage] == PLANT_STAGE_GROWING)
    {
        new remaining = PlayerPlant[playerid][slot][PlantGrowthEnd] - now;

        if(remaining <= 0)
        {
            PlayerPlant[playerid][slot][PlantStage] = PLANT_STAGE_READY;
            PlayerPlant[playerid][slot][PlantRemainingTime] = 0;
        }
        else
        {
            new duration = PlayerPlant[playerid][slot][PlantGrowthEnd] - PlayerPlant[playerid][slot][PlantGrowthStart];
            new Float:progress = 0.0;

            if(duration > 0)
                progress = float(now - PlayerPlant[playerid][slot][PlantGrowthStart]) / float(duration);

            if(progress < 0.0)
                progress = 0.0;
            if(progress > 1.0)
                progress = 1.0;

            objectX = PlayerPlant[playerid][slot][PlantX] + ((PlayerPlant[playerid][slot][PlantEndX] - PlayerPlant[playerid][slot][PlantX]) * progress);
            objectY = PlayerPlant[playerid][slot][PlantY] + ((PlayerPlant[playerid][slot][PlantEndY] - PlayerPlant[playerid][slot][PlantY]) * progress);
            objectZ = PlayerPlant[playerid][slot][PlantZ] + ((PlayerPlant[playerid][slot][PlantEndZ] - PlayerPlant[playerid][slot][PlantZ]) * progress);
            objectRX = PlayerPlant[playerid][slot][PlantRX] + ((PlayerPlant[playerid][slot][PlantEndRX] - PlayerPlant[playerid][slot][PlantRX]) * progress);
            objectRY = PlayerPlant[playerid][slot][PlantRY] + ((PlayerPlant[playerid][slot][PlantEndRY] - PlayerPlant[playerid][slot][PlantRY]) * progress);
            objectRZ = PlayerPlant[playerid][slot][PlantRZ] + ((PlayerPlant[playerid][slot][PlantEndRZ] - PlayerPlant[playerid][slot][PlantRZ]) * progress);
            PlayerPlant[playerid][slot][PlantRemainingTime] = remaining;
        }
    }

    PlayerPlant[playerid][slot][PlantObject] = CreateDynamicObject(700, objectX, objectY, objectZ, objectRX, objectRY, objectRZ,
        PlayerPlant[playerid][slot][PlantWorld], PlayerPlant[playerid][slot][PlantInterior], -1, STREAMER_OBJECT_SD, 300.0, -1);
    PlayerPlant[playerid][slot][PlantLabel] = CreateDynamic3DTextLabel("", -1,
        PlayerPlant[playerid][slot][PlantEndX], PlayerPlant[playerid][slot][PlantEndY], PlayerPlant[playerid][slot][PlantEndZ] + 0.50,
        20.0, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 0, PlayerPlant[playerid][slot][PlantWorld], PlayerPlant[playerid][slot][PlantInterior], -1, 30.0);

    if(PlayerPlant[playerid][slot][PlantStage] == PLANT_STAGE_GROWING)
    {
        new Float:diffX = PlayerPlant[playerid][slot][PlantEndX] - objectX;
        new Float:diffY = PlayerPlant[playerid][slot][PlantEndY] - objectY;
        new Float:diffZ = PlayerPlant[playerid][slot][PlantEndZ] - objectZ;
        new Float:distance = floatsqroot((diffX * diffX) + (diffY * diffY) + (diffZ * diffZ));
        new Float:speed = distance / float(PlayerPlant[playerid][slot][PlantRemainingTime]);

        if(speed < 0.01)
            speed = 0.01;

        UpdatePlantGrowthLabel(playerid, slot);
        MoveDynamicObject(PlayerPlant[playerid][slot][PlantObject],
            PlayerPlant[playerid][slot][PlantEndX], PlayerPlant[playerid][slot][PlantEndY], PlayerPlant[playerid][slot][PlantEndZ], speed,
            PlayerPlant[playerid][slot][PlantEndRX], PlayerPlant[playerid][slot][PlantEndRY], PlayerPlant[playerid][slot][PlantEndRZ]);
        PlayerPlant[playerid][slot][PlantTime] = SetTimerEx("TimerPlantGrow", 1000, true, "ii", playerid, slot);
    }
    else
    {
        new label[192];
        format(label, sizeof(label), "{8B4513}Cafe\n{FFFFFF}Dono: {FFFF00}%s\n{FFFFFF}Status: {00FF00}Pronto para colher\n{FFFFFF}Aperte {00FF00}Y {FFFFFF}para colher",
            PlayerPlant[playerid][slot][PlantOwner]);
        UpdateDynamic3DTextLabelText(PlayerPlant[playerid][slot][PlantLabel], -1, label);
    }
    return 1;
}

// Carrega os dados e as plantacoes persistentes do emprego Agricultor.
stock LoadPlayerAgricultor(playerid)
{
    if(Player[playerid][DB_ID] <= 0)
        return 0;

    PlayerAgricultorLoaded[playerid] = false;

    new query[1024];
    mysql_format(ConnectSql, query, sizeof(query),
        "SELECT a.mudas, a.mudas_plantadas, a.colheitas, a.cafe_estoque, a.lotes_ensacados, p.slot, p.owner_name, p.start_x, p.start_y, p.start_z, p.start_rx, p.start_ry, p.start_rz, p.end_x, p.end_y, p.end_z, p.end_rx, p.end_ry, p.end_rz, p.world, p.interior, p.stage, p.growth_start, p.growth_end FROM player_agricultor a LEFT JOIN player_agricultor_plants p ON p.player_id = a.player_id WHERE a.player_id = %d ORDER BY p.slot ASC",
        Player[playerid][DB_ID]);
    mysql_tquery(ConnectSql, query, "OnPlayerAgricultorLoaded", "ii", playerid, Player[playerid][DB_ID]);
    return 1;
}

function OnPlayerAgricultorLoaded(playerid, accountid)
{
    if(!IsPlayerConnected(playerid) || Player[playerid][DB_ID] != accountid)
        return 0;

    if(cache_num_rows() > 0)
    {
        cache_get_value_int(0, "mudas", Player[playerid][DB_MUDA]);
        cache_get_value_int(0, "mudas_plantadas", PlayerPlantTotal[playerid]);
        cache_get_value_int(0, "colheitas", PlayerPlantHarvests[playerid]);
        cache_get_value_int(0, "cafe_estoque", PlayerPlantCoffeeStock[playerid]);
        cache_get_value_int(0, "lotes_ensacados", PlayerPlantPackedBatches[playerid]);

        for(new row = 0; row < cache_num_rows(); row++)
        {
            new slot, stageValue;
            cache_get_value_int(row, "slot", slot);
            cache_get_value_int(row, "stage", stageValue);

            if(slot < 0 || slot >= MAX_PLANTACAO || stageValue == _:PLANT_STAGE_EMPTY)
                continue;

            if(stageValue == _:PLANT_STAGE_PLANTING)
                stageValue = _:PLANT_STAGE_GROWING;
            else if(stageValue == _:PLANT_STAGE_HARVESTING)
                stageValue = _:PLANT_STAGE_READY;

            if(stageValue != _:PLANT_STAGE_GROWING && stageValue != _:PLANT_STAGE_READY)
                continue;

            PlayerPlant[playerid][slot][PlantStage] = E_PLANT_STAGE:stageValue;
            cache_get_value(row, "owner_name", PlayerPlant[playerid][slot][PlantOwner], MAX_PLAYER_NAME + 1);
            cache_get_value_float(row, "start_x", PlayerPlant[playerid][slot][PlantX]);
            cache_get_value_float(row, "start_y", PlayerPlant[playerid][slot][PlantY]);
            cache_get_value_float(row, "start_z", PlayerPlant[playerid][slot][PlantZ]);
            cache_get_value_float(row, "start_rx", PlayerPlant[playerid][slot][PlantRX]);
            cache_get_value_float(row, "start_ry", PlayerPlant[playerid][slot][PlantRY]);
            cache_get_value_float(row, "start_rz", PlayerPlant[playerid][slot][PlantRZ]);
            cache_get_value_float(row, "end_x", PlayerPlant[playerid][slot][PlantEndX]);
            cache_get_value_float(row, "end_y", PlayerPlant[playerid][slot][PlantEndY]);
            cache_get_value_float(row, "end_z", PlayerPlant[playerid][slot][PlantEndZ]);
            cache_get_value_float(row, "end_rx", PlayerPlant[playerid][slot][PlantEndRX]);
            cache_get_value_float(row, "end_ry", PlayerPlant[playerid][slot][PlantEndRY]);
            cache_get_value_float(row, "end_rz", PlayerPlant[playerid][slot][PlantEndRZ]);
            cache_get_value_int(row, "world", PlayerPlant[playerid][slot][PlantWorld]);
            cache_get_value_int(row, "interior", PlayerPlant[playerid][slot][PlantInterior]);
            cache_get_value_int(row, "growth_start", PlayerPlant[playerid][slot][PlantGrowthStart]);
            cache_get_value_int(row, "growth_end", PlayerPlant[playerid][slot][PlantGrowthEnd]);

            if(PlayerPlant[playerid][slot][PlantOwner][0] == EOS)
                GetPlayerName(playerid, PlayerPlant[playerid][slot][PlantOwner], MAX_PLAYER_NAME + 1);

            LoadAgricultorPlantObject(playerid, slot);
        }
    }

    PlayerAgricultorLoaded[playerid] = true;
    return 1;
}


//Verificar se o Usuario Foi Banido do Servidor ou se pode Logar Normalmente como Usuario

function OnIPVerificado(playerid)
{
    if(cache_num_rows())
    {
        printf("| Mysql | %s Teve sua Conta Banida no IP do Usuario", PlayerName(playerid));

        new motivo[128], nome[24], ip[32], str[512];
        GetPlayerIp(playerid, ip, sizeof ip);

        cache_get_value_name(0, "motivo", motivo);
        cache_get_value_name(0, "nome", nome);

        format(str, sizeof str, "{FF0000}@%s\n\n{D8D8D8}Voce foi banido do servidor.\n\n{FF0000}Conta: {FFFFFF}%s\n{FF0000}IP: {FFFFFF}%s\n{FF0000}Motivo: {FFFFFF}%s", NOME_SERVIDOR, nome, ip, motivo);
        ShowPlayerDialog(playerid, DIALOG_BANIMENTO, DIALOG_STYLE_MSGBOX,"{FF0000}BANIMENTO", str, "Ok", "");
        return 1;
    }

    printf("| Mysql | %s Nao esta com conta banida e foi Carregado o Textdraw do Login", PlayerName(playerid));
    

    PlayerTextDrawShow(playerid, Tela_Login_Registro[playerid][0]);
    VerificarConta(playerid);
    return 1;
}

stock VerificarConta(playerid)
{
    new query1[256];
    mysql_format(ConnectSql, query1, sizeof(query1), "SELECT id, senha FROM players WHERE name='%e' LIMIT 1", PlayerName(playerid));
    mysql_tquery(ConnectSql, query1, "ContaVerificada", "i", playerid);
    return 1;
}


function ContaVerificada(playerid)
{
    if(!IsPlayerConnected(playerid))
        return 0;

    printf("[MYSQL] ContaVerificada executada para %s | Linhas: %d", PlayerName(playerid), cache_num_rows());
    new strplat[252];

    if(cache_num_rows() > 0)
    {
        cache_get_value_name(0, "id", Player[playerid][DB_ID]);
        cache_get_value_name(0, "senha", Player[playerid][DB_SENHA], MAX_PLAYER_SENHA + 1);

        format(strplat, sizeof(strplat), "{FFFFFF}| {FF0000}%s {FFFFFF}|\n\n[{3CFF00}REGISTRADO{FFFFFF}]\n\nSelecione a Plataforma que ira jogar!\n{FFD900}PC ou {099146}Android {FFFFFF}e aperte em {008CFF}PC {FFFFFF}ou {008CFF}Android", NOME_SERVIDOR);
        ShowPlayerDialog(playerid, DIALOG_PLATAFORMA, DIALOG_STYLE_MSGBOX, "Plataforma", strplat, "{FFD900}PC", "{099146}ANDROID");
    }
    else
    {
        format(strplat, sizeof(strplat), "{FFFFFF}| {FF0000}%s {FFFFFF}|\n\n[{FF0000}NAO CADRASTADO{FFFFFF}]\n\nSelecione a Plataforma que ira jogar!\n{FFD900}PC ou {099146}Android {FFFFFF}e aperte em {008CFF}PC {FFFFFF}ou {008CFF}Android", NOME_SERVIDOR);
        ShowPlayerDialog(playerid, DIALOG_PLATAFORMA, DIALOG_STYLE_MSGBOX, "Plataforma", strplat, "{FFD900}PC", "{099146}ANDROID");
    }
    return 1;
}


