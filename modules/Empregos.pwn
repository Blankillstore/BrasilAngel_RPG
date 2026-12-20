#include <YSI_Coding\y_hooks>

new PescadorPeixes[MAX_PLAYERS][DEFINE_MAX_PEIXE];
new PescadorPeixeCount[MAX_PLAYERS];
new bool:PescadorBusy[MAX_PLAYERS];
new PescadorTimer[MAX_PLAYERS];

stock FormatPescadorRaridade(raridade, texto[], tamanho)
{
    switch(raridade)
    {
        case PEIXE_COMUM: format(texto, tamanho, "{B0B0B0}Comum");
        case PEIXE_INCOMUM: format(texto, tamanho, "{00CC66}Incomum");
        case PEIXE_RARO: format(texto, tamanho, "{3399FF}Raro");
        case PEIXE_LENDARIO: format(texto, tamanho, "{FFB000}Lendario");
        default: format(texto, tamanho, "{FFFFFF}Desconhecido");
    }
    return 1;
}

stock GetPescadorPeixeAleatorio(raridade)
{
    new quantidade = 0;
    for(new i = 0; i < sizeof(DADOS_EMP_PESCADOR); i++)
    {
        if(DADOS_EMP_PESCADOR[i][PEIXE_RARIDADE] == raridade)
            quantidade++;
    }

    if(quantidade == 0)
        return -1;

    new escolhido = random(quantidade);
    for(new i = 0; i < sizeof(DADOS_EMP_PESCADOR); i++)
    {
        if(DADOS_EMP_PESCADOR[i][PEIXE_RARIDADE] != raridade)
            continue;

        if(escolhido == 0)
            return i;
        escolhido--;
    }
    return -1;
}

stock IniciarPescaria(playerid)
{
    if(Player[playerid][DB_EMPREGO] != 3)
        return SendClientMessage(playerid, -1, "{FF0000}| PESCADOR | {FFFFFF}Voce precisa estar empregado como Pescador para pescar.");

    if(PescadorBusy[playerid])
        return SendClientMessage(playerid, -1, "{FFFF00}| PESCADOR | {FFFFFF}Voce ja esta pescando. Aguarde terminar.");

    if(PescadorPeixeCount[playerid] >= DEFINE_MAX_PEIXE)
        return SendClientMessage(playerid, -1, "{FFFF00}| PESCADOR | {FFFFFF}Voce ja atingiu o limite de peixes. Venda sua pescaria.");

    PescadorBusy[playerid] = true;
    TogglePlayerControllable(playerid, false);
    ApplyAnimation(playerid, "SAMP", "FishingIdle", 4.1, true, false, false, false, TEMPO_PESCARIA, SYNC_ALL);
    SendClientMessage(playerid, -1, "{00CCFF}| PESCADOR | {FFFFFF}Voce lancou a isca. Aguarde para ver se algum peixe mordeu.");

    PescadorTimer[playerid] = SetTimerEx("FinalizarPescaria", TEMPO_PESCARIA, false, "i", playerid);
    if(PescadorTimer[playerid] <= 0)
    {
        PescadorTimer[playerid] = -1;
        PescadorBusy[playerid] = false;
        ClearAnimations(playerid, SYNC_ALL);
        TogglePlayerControllable(playerid, true);
        return SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF}Nao foi possivel iniciar a pescaria. Tente novamente.");
    }
    return 1;
}

function FinalizarPescaria(playerid)
{
    PescadorTimer[playerid] = -1;
    PescadorBusy[playerid] = false;

    if(!IsPlayerConnected(playerid) || IsPlayerNPC(playerid))
        return 1;

    ClearAnimations(playerid, SYNC_ALL);
    TogglePlayerControllable(playerid, true);

    if(Player[playerid][DB_EMPREGO] != 3)
        return SendClientMessage(playerid, -1, "{FF0000}| PESCADOR | {FFFFFF}A pescaria foi cancelada porque voce nao e mais Pescador.");

    if(PescadorPeixeCount[playerid] >= DEFINE_MAX_PEIXE)
        return SendClientMessage(playerid, -1, "{FFFF00}| PESCADOR | {FFFFFF}Sua bolsa ja esta cheia. Va ate o ponto de venda.");

    if(random(100) >= CHANCE_PESCAR_PEIXE)
        return SendClientMessage(playerid, -1, "{FFCC00}| PESCADOR | {FFFFFF}Nenhum peixe mordeu a isca desta vez. Tente novamente.");

    new raridadeRoll = random(100);
    new raridade;
    if(raridadeRoll < CHANCE_RARIDADE_COMUM)
        raridade = PEIXE_COMUM;
    else if(raridadeRoll < CHANCE_RARIDADE_INCOMUM)
        raridade = PEIXE_INCOMUM;
    else if(raridadeRoll < CHANCE_RARIDADE_RARA)
        raridade = PEIXE_RARO;
    else
        raridade = PEIXE_LENDARIO;

    new peixe = GetPescadorPeixeAleatorio(raridade);
    if(peixe == -1)
        return SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF}Nao ha peixes configurados para essa raridade.");

    PescadorPeixes[playerid][PescadorPeixeCount[playerid]++] = peixe;

    new raridadeTexto[32], mensagem[192];
    FormatPescadorRaridade(raridade, raridadeTexto, sizeof(raridadeTexto));
    format(mensagem, sizeof(mensagem), "{00CCFF}| PESCADOR | {FFFFFF}Voce pescou {FFFF00}%s {FFFFFF}(%s). Bonus: {00FF00}$%d {FFFFFF}| Peixes: %d/%d",
        DADOS_EMP_PESCADOR[peixe][PEIXE_NAME], raridadeTexto,
        DADOS_EMP_PESCADOR[peixe][Bonus], PescadorPeixeCount[playerid], DEFINE_MAX_PEIXE);
    SendClientMessage(playerid, -1, mensagem);
    return 1;
}

stock VenderPeixesPescador(playerid)
{
    if(Player[playerid][DB_EMPREGO] != 3)
        return SendClientMessage(playerid, -1, "{FF0000}| PESCADOR | {FFFFFF}Somente um Pescador pode vender esses peixes.");

    if(PescadorBusy[playerid])
        return SendClientMessage(playerid, -1, "{FFFF00}| PESCADOR | {FFFFFF}Aguarde a pescaria terminar antes de vender.");

    if(PescadorPeixeCount[playerid] == 0)
        return SendClientMessage(playerid, -1, "{FFFF00}| PESCADOR | {FFFFFF}Voce nao tem peixes para vender.");

    new bonusTotal = 0;
    for(new i = 0; i < PescadorPeixeCount[playerid]; i++)
    {
        new peixe = PescadorPeixes[playerid][i];
        if(peixe < 0 || peixe >= sizeof(DADOS_EMP_PESCADOR))
            return SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF}Sua lista de peixes esta invalida. A venda foi cancelada.");
        bonusTotal += DADOS_EMP_PESCADOR[peixe][Bonus];
    }

    new salario = Jobs[3][JOB_SALARY];
    new total = salario + bonusTotal;
    new quantidade = PescadorPeixeCount[playerid];

    PescadorPeixeCount[playerid] = 0;
    Player[playerid][DB_Dinheiro] += total;
    ResetPlayerMoney(playerid);
    GivePlayerMoney(playerid, Player[playerid][DB_Dinheiro]);
    SavePlayerConta(playerid);

    new mensagem[192];
    format(mensagem, sizeof(mensagem), "{00CCFF}| PESCADOR | {FFFFFF}Voce vendeu %d peixe(s). Salario: {00FF00}$%d {FFFFFF}+ bonus: {00FF00}$%d {FFFFFF}= total: {00FF00}$%d.",
        quantidade, salario, bonusTotal, total);
    SendClientMessage(playerid, -1, mensagem);
    return 1;
}

stock MostrarInventarioPescador(playerid)
{
    if(Player[playerid][DB_EMPREGO] != 3)
        return SendClientMessage(playerid, -1, "{FF0000}| PESCADOR | {FFFFFF}Este comando esta disponivel apenas para Pescadores.");

    new bonusTotal = 0;
    new dialog[2048], linha[192], raridadeTexto[32];
    for(new i = 0; i < PescadorPeixeCount[playerid]; i++)
    {
        new peixe = PescadorPeixes[playerid][i];
        if(peixe < 0 || peixe >= sizeof(DADOS_EMP_PESCADOR))
            return SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF}Sua lista de peixes esta invalida.");

        bonusTotal += DADOS_EMP_PESCADOR[peixe][Bonus];
    }

    new salarioVenda = 0;
    new totalVenda = 0;
    if(PescadorPeixeCount[playerid] > 0)
    {
        salarioVenda = Jobs[3][JOB_SALARY];
        totalVenda = salarioVenda + bonusTotal;
    }

    format(dialog, sizeof(dialog),
        "{00CCFF}PEIXES NA BOLSA: {FFFFFF}%d/%d\n{00CCFF}Bonus dos peixes: {00FF00}$%d\n{00CCFF}Salario da venda: {00FF00}$%d\n{00CCFF}Total ao vender: {00FF00}$%d\n\n{FFFFFF}Saldo atual: {FFFF00}$%d\n{FFFFFF}Saldo apos a venda: {00FF00}$%d\n\n{AAAAAA}PEIXES%s",
        PescadorPeixeCount[playerid], DEFINE_MAX_PEIXE, bonusTotal, salarioVenda,
        totalVenda, Player[playerid][DB_Dinheiro],
        Player[playerid][DB_Dinheiro] + totalVenda,
        PescadorPeixeCount[playerid] == 0 ? "\n\n{AAAAAA}Nenhum peixe pescado." : "");

    for(new i = 0; i < PescadorPeixeCount[playerid]; i++)
    {
        new peixe = PescadorPeixes[playerid][i];
        FormatPescadorRaridade(DADOS_EMP_PESCADOR[peixe][PEIXE_RARIDADE], raridadeTexto, sizeof(raridadeTexto));
        format(linha, sizeof(linha), "\n{FFFFFF}%d. {FFFF00}%s {FFFFFF}| %s {FFFFFF}| Bonus: {00FF00}$%d",
            i + 1, DADOS_EMP_PESCADOR[peixe][PEIXE_NAME], raridadeTexto, DADOS_EMP_PESCADOR[peixe][Bonus]);
        strcat(dialog, linha, sizeof(dialog));
    }

    ShowPlayerDialog(playerid, PESCADOR_DIALOG_INFO, DIALOG_STYLE_MSGBOX,
        "{00CCFF}Inventario do Pescador", dialog, "Fechar", "");
    return 1;
}

stock DestroyMineradorLabel(playerid)
{
    if(IsValidPlayer3DTextLabel(playerid, LabelMinerio[playerid]))
        DeletePlayer3DTextLabel(playerid, LabelMinerio[playerid]);

    LabelMinerio[playerid] = INVALID_PLAYER_3DTEXT_ID;
    return 1;
}

stock ResetMinerador(playerid)
{
    if(MinerioExtractionTimer[playerid] != -1)
    {
        KillTimer(MinerioExtractionTimer[playerid]);
        MinerioExtractionTimer[playerid] = -1;
    }

    if(MinerioDeliveryTimer[playerid] != -1)
    {
        KillTimer(MinerioDeliveryTimer[playerid]);
        MinerioDeliveryTimer[playerid] = -1;
    }
    ResetPlayerWeapons(playerid);
    DisablePlayerCheckpoint(playerid);
    JobsCheckpoint[playerid] = -1;
    DestroyMineradorLabel(playerid);
    ClearAnimations(playerid, SYNC_ALL);
    TogglePlayerControllable(playerid, true);

    MinerioIndex[playerid] = -1;
    CheckMinerador[playerid] = false;
    MineradorDialogAberta[playerid] = false;
    EstadoMinerador[playerid] = MINERADOR_PARADO;
    MineriosEntregues[playerid] = 0;
    TempoRestanteMinerio[playerid] = 0;
    return 1;
}

stock DestroyGariNPC(playerid)
{
    if(NPC_JOB_GARI_LABEL[playerid] != INVALID_3DTEXT_ID && IsValid3DTextLabel(NPC_JOB_GARI_LABEL[playerid]))
        Delete3DTextLabel(NPC_JOB_GARI_LABEL[playerid]);

    NPC_JOB_GARI_LABEL[playerid] = INVALID_3DTEXT_ID;

    if(NPC_JOB_GARI[playerid] != INVALID_PLAYER_ID && FCNPC_IsValid(NPC_JOB_GARI[playerid]))
        FCNPC_Destroy(NPC_JOB_GARI[playerid]);

    NPC_JOB_GARI[playerid] = INVALID_PLAYER_ID;
    return 1;
}

hook OnGameModeInit()
{
    CreateJobInfoGari();

    new strjob[252], strEMP2[128], strEMP3[128], strEMP4[128];
    format(strEMP2, sizeof(strEMP2), "{0072F5}Agricultor\n{FFFFFF}Aperte: '{0072F5}Y{FFFFFF}' para Pegar um veiculo");
    format(strEMP3, sizeof(strEMP3), "{0072F5}Gari\n{FFFFFF}Aperte: '{0072F5}Y{FFFFFF}' para Pegar um veiculo");
    format(strEMP4, sizeof(strEMP4), "{0072F5}Eletricista\n{FFFFFF}Aperte: '{0072F5}Y{FFFFFF}' para Pegar um veiculo");
    for(new i = 0; i < sizeof(Jobs); i++)
    {
        format(strjob, sizeof(strjob), "{FFFFFF}Empregos\n{FF6A2A}%s\n{FFFFFF}Nivel necessario: %d\nPressione {FF6A2A}'Y' {FFFFFF}para trabalhar", Jobs[i][JOB_NAME], Jobs[i][JOB_LEVEL]);
        CreateDynamic3DTextLabel(strjob, -1, Jobs[i][JOB_X], Jobs[i][JOB_Y], Jobs[i][JOB_Z], 20.0, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 0, 0, -1, -1, 30.0, STREAMER_TAG_AREA, -1);
        CreateDynamicPickup(1239, 1, Jobs[i][JOB_X], Jobs[i][JOB_Y], Jobs[i][JOB_Z], -1, -1, -1, 30.0, -1);
        CreateDynamicMapIcon(Jobs[i][JOB_X], Jobs[i][JOB_Y], Jobs[i][JOB_Z], 11, -1, -1, -1, -1, STREAMER_MAP_ICON_SD, MAPICON_LOCAL, -1);
    }
    
    CreatePickup(1239, 1, PICKUP_VEHICLE_AGRICULTOR, -1);
    CreatePickup(1239, 1, PICKUP_VEHICLE_GARI, -1);
    CreatePickup(1239, 1, PICKUP_VEHICLE_ELETRICISTA, -1);
    Create3DTextLabel(strEMP2, -1, PICKUP_VEHICLE_AGRICULTOR, 30.0, -1);
    Create3DTextLabel(strEMP3, -1, PICKUP_VEHICLE_GARI, 30.0, -1);
    Create3DTextLabel(strEMP4, -1, PICKUP_VEHICLE_ELETRICISTA, 30.0, -1);
    
    CreateDynamicPickup(1239, 1, CAFE_ENSACAMENTO_X, CAFE_ENSACAMENTO_Y, CAFE_ENSACAMENTO_Z, -1, -1, -1, 30.0, -1);
    CreateDynamic3DTextLabel("{8B4513}Ensacamento de Cafe\n{FFFFFF}Aperte {00FF00}Y {FFFFFF}para ensacar 5 colheitas", -1, CAFE_ENSACAMENTO_X, CAFE_ENSACAMENTO_Y, CAFE_ENSACAMENTO_Z, 20.0, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 0, -1, -1, -1, 30.0);

    CreateDynamicPickup(1239, 1, PONTO_PESCA_X, PONTO_PESCA_Y, PONTO_PESCA_Z, -1, -1, -1, 30.0, -1);
    CreateDynamic3DTextLabel("{00CCFF}Pescaria\n{FFFFFF}Aperte {00FF00}Y {FFFFFF}para pescar\nUse {00FF00}/ipx {FFFFFF}para consultar sua bolsa",
        -1, PONTO_PESCA_X, PONTO_PESCA_Y, PONTO_PESCA_Z, 20.0, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 0, -1, -1, -1, 30.0);
    CreateDynamicPickup(1239, 1, PONTO_VENDA_PEIXE_X, PONTO_VENDA_PEIXE_Y, PONTO_VENDA_PEIXE_Z, -1, -1, -1, 30.0, -1);
    CreateDynamic3DTextLabel("{00CCFF}Venda de Peixes\n{FFFFFF}Aperte {FF9900}N {FFFFFF}para vender sua bolsa",
        -1, PONTO_VENDA_PEIXE_X, PONTO_VENDA_PEIXE_Y, PONTO_VENDA_PEIXE_Z, 20.0, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 0, -1, -1, -1, 30.0);
    return 1;
}

hook OnPlayerConnect(playerid)
{
    if(IsPlayerNPC(playerid)) return 1;

    PlayerJobsPage[playerid] = 0;
    PlayerCurrentJob[playerid] = -1;
    PlayerJobsMenuOpen[playerid] = false;
    JobsCheckpoint[playerid] = -1;
    VehicleID_Jobs[playerid] = INVALID_VEHICLE_ID;
    NPC_JOB_GARI[playerid] = INVALID_PLAYER_ID;
    NPC_JOB_GARI_LABEL[playerid] = INVALID_3DTEXT_ID;
    TimerVehicleJobs[playerid] = -1;
    ObjectAgricultor[playerid] = INVALID_STREAMER_ID;
    ObjectPlantAtived[playerid] = false;
    PlantEditingSlot[playerid] = -1;
    PlantEditingStage[playerid] = PLANT_EDIT_START;
    PlayerPlantBusy[playerid] = false;
    PlayerPlantActionSlot[playerid] = -1;
    PlayerPlantAction[playerid] = PLANT_ACTION_NONE;
    PlayerPlantActionTimer[playerid] = 0;
    PlayerPlantTotal[playerid] = 0;
    PlayerPlantHarvests[playerid] = 0;
    PlayerPlantCoffeeStock[playerid] = 0;
    PlayerPlantPackedBatches[playerid] = 0;
    PlayerAgricultorLoaded[playerid] = false;
    PescadorPeixeCount[playerid] = 0;
    PescadorBusy[playerid] = false;
    PescadorTimer[playerid] = -1;
    MinerioIndex[playerid] = -1;
    LabelMinerio[playerid] = INVALID_PLAYER_3DTEXT_ID;
    CheckMinerador[playerid] = false;
    MineradorDialogAberta[playerid] = false;
    EstadoMinerador[playerid] = MINERADOR_PARADO;
    MineriosEntregues[playerid] = 0;
    TempoRestanteMinerio[playerid] = 0;
    MinerioExtractionTimer[playerid] = -1;
    MinerioDeliveryTimer[playerid] = -1;

    for(new slot = 0; slot < MAX_PLANTACAO; slot++)
    {
        PlayerPlant[playerid][slot][PlantObject] = INVALID_STREAMER_ID;
        PlayerPlant[playerid][slot][PlantLabel] = Text3D:INVALID_STREAMER_ID;
        PlayerPlant[playerid][slot][PlantStage] = PLANT_STAGE_EMPTY;
        PlayerPlant[playerid][slot][PlantTime] = 0;
        PlayerPlant[playerid][slot][PlantRemainingTime] = 0;
        PlayerPlant[playerid][slot][PlantGrowthStart] = 0;
        PlayerPlant[playerid][slot][PlantGrowthEnd] = 0;
    }
    AgricultorArea[playerid] = CreatePlayerGangZone(playerid, -335.2330,-1435.2775, -158.1461,-1274.0319);
    PlayerGangZoneShow(playerid, AgricultorArea[playerid], COLOR_ZONE_PLANTIO);
    LoadTextDrawEmpregoos(playerid);
    return 1;
}

hook OnPlayerDisconnect(playerid, reason)
{
    if(IsPlayerNPC(playerid)) return 1;

    // Persiste os slots antes que objetos e timers temporarios sejam limpos.
    SavePlayerAgricultor(playerid);

    if(PescadorTimer[playerid] != -1)
    {
        KillTimer(PescadorTimer[playerid]);
        PescadorTimer[playerid] = -1;
    }
    PescadorBusy[playerid] = false;
    PescadorPeixeCount[playerid] = 0;

    ResetMinerador(playerid);

    if(PlayerPlantActionTimer[playerid] != 0)
        KillTimer(PlayerPlantActionTimer[playerid]);

    if(ObjectPlantAtived[playerid] && IsValidDynamicObject(ObjectAgricultor[playerid]))
        DestroyDynamicObject(ObjectAgricultor[playerid]);

    for(new slot = 0; slot < MAX_PLANTACAO; slot++)
        DestroyPlayerPlant(playerid, slot);

    ObjectAgricultor[playerid] = INVALID_STREAMER_ID;
    ObjectPlantAtived[playerid] = false;
    PlantEditingSlot[playerid] = -1;
    PlantEditingStage[playerid] = PLANT_EDIT_START;
    PlayerPlantBusy[playerid] = false;
    PlayerPlantActionSlot[playerid] = -1;
    PlayerPlantAction[playerid] = PLANT_ACTION_NONE;
    PlayerPlantActionTimer[playerid] = 0;
    PlayerAgricultorLoaded[playerid] = false;
    JobCheckPointGari[playerid] = false;
    PlayerGangZoneDestroy(playerid, AgricultorArea[playerid]);
    AgricultorArea[playerid] = -1;
    FinishGari[playerid] = false;
    
    if(TimerVehicleJobs[playerid] != -1)
    {
        KillTimer(TimerVehicleJobs[playerid]);
        TimerVehicleJobs[playerid] = -1;
    }

    DestroyGariNPC(playerid);
    return 1;
}

hook OnPlayerKeyStateChange(playerid, KEY:newkeys, KEY:oldkeys)
{
    if((newkeys & KEY_YES) && !(oldkeys & KEY_YES) &&
        IsPlayerInRangeOfPoint(playerid, 3.0, PONTO_PESCA_X, PONTO_PESCA_Y, PONTO_PESCA_Z))
        return IniciarPescaria(playerid);

    if((newkeys & KEY_NO) && !(oldkeys & KEY_NO) &&
        IsPlayerInRangeOfPoint(playerid, 3.0, PONTO_VENDA_PEIXE_X, PONTO_VENDA_PEIXE_Y, PONTO_VENDA_PEIXE_Z))
        return VenderPeixesPescador(playerid);

    if((newkeys & KEY_NO) && !(oldkeys & KEY_NO))
    {
        if(IsPlayerInRangeOfPoint(playerid, 1.0, Job_Eletricista[SaveCheckEletri[playerid]][ConPosX], Job_Eletricista[SaveCheckEletri[playerid]][ConPosY], Job_Eletricista[SaveCheckEletri[playerid]][ConPosZ]))
        {
            if(Player[playerid][DB_EMPREGO] == -1)
                return SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF}Voce nao possui um emprego.");

            if(Player[playerid][DB_EMPREGO] != 2)
                return SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF} Voce nao e um funcionario da Prefeitura como Eletricista!");

            if(!Trabalhando[playerid])
                return SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF} Voce nao esta em servico nem com o uniforme da Eletricista!");
        
            if(!AtivarConcerto[playerid])
                return SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF} Voce nao posicionou a escada para concertar esse poste!");
            
            for(new i = 0; i < MAX_TEXT_DRAWS_CONELETRI; i ++) { PlayerTextDrawShow(playerid, POST_CONCERTO_ELETRI[playerid][i]); }
            SelectTextDraw(playerid, COLOR_SELECT_TEXT_JOBS);

            if(TimerConcertoEletri[playerid] != -1)
            {
                KillTimer(TimerConcertoEletri[playerid]);
                TimerPorcetagemEletri[playerid] = 0;
            }
            new strf[128];
            format(strf, sizeof(strf), "%d", TimerPorcetagemEletri[playerid]);
            PlayerTextDrawSetString(playerid, POST_CONCERTO_ELETRI[playerid][TEXT_ATT_PORCETAGEM_ELETRI], strf);

            AtivarConcerto[playerid] = false;
            TogglePlayerControllable(playerid, false);
            TimerPorcetagemEletri[playerid] = 0;
            TimerConcertoEletri[playerid] = SetTimerEx("ConcertandoPoste", 500, true, "i", playerid);
        }
    }
    if((newkeys & KEY_NO) && !(oldkeys & KEY_NO))
    {
        if(IsPlayerNearVehicle(playerid,  VehicleID_Jobs[playerid], 2.0))
        {
            if(Player[playerid][DB_EMPREGO] == -1)
                return SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF}Voce nao possui um emprego.");

            if(Player[playerid][DB_EMPREGO] != 2)
                return SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF} Voce nao e um funcionario da Prefeitura como Eletricista!");

            if(!Trabalhando[playerid])
                return SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF} Voce nao esta em servico nem com o uniforme da Eletricista!");

            if(!JobCheckPointEletri[playerid])
                return SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF} Pegue um Veiculo de Eletricista para marcar o checkpoint");
            
            if(IsPlayerInVehicle(playerid, VehicleID_Jobs[playerid]))
                return SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF} Saia do Veiculo Primeiro Pegar a Escada");

            LoadEscada[playerid] = true;
            SetPlayerAttachedObject(playerid, BONNIE_ESCADA_ELETRI, 1437, 6, -0.4079, -0.4159, 1.3819, -149.0999, 7.7999, -2.8000, 1.0000, 1.0000, 1.0000);
        }
       
    }   
    if((newkeys & KEY_YES) && !(oldkeys & KEY_YES))
    {
        if(IsPlayerInRangeOfPoint(playerid, 1.0, PICKUP_VEHICLE_ELETRICISTA))
        {
            if(Player[playerid][DB_EMPREGO] == -1)
                return SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF}Voce nao possui um emprego.");

            if(Player[playerid][DB_EMPREGO] != 2)
                return SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF} Voce nao e um funcionario da Prefeitura como Eletricista!");

            if(!Trabalhando[playerid])
                return SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF} Voce nao esta em servico nem com o uniforme da Eletricista!");

            if(IsValidVehicle(VehicleID_Jobs[playerid]))
                return SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF} O Veiculo de Trabalho ja existe no mapa!");
            
            
            if(VehicleID_Jobs[playerid] != INVALID_VEHICLE_ID)
                return SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF}Nao foi possivel criar o caminhao de trabalho.");
            
            VehicleID_Jobs[playerid] = CreateVehicle(552, VEHICLE_ELETRICISTA_SPAWN, -1, -1, -1);

            PutPlayerInVehicle(playerid, VehicleID_Jobs[playerid], 0);
            SetCheckPointEletricista(playerid, true);
        }
    }
    if((newkeys & KEY_YES) && !(oldkeys & KEY_YES))
    {
        if(IsPlayerInRangeOfPoint(playerid, 1.0, PICKUP_VEHICLE_GARI))
        {
            if(Player[playerid][DB_EMPREGO] == -1)
                return SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF}Voce nao possui um emprego.");

            if(Player[playerid][DB_EMPREGO] != JOB_GARI_ID)
                return SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF} Voce nao e um funcionario da Prefeitura como Gari!");

            if(!Trabalhando[playerid])
                return SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF} Voce nao esta em servico nem com o uniforme da Gari!");

            if(IsValidVehicle(VehicleID_Jobs[playerid]))
                return SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF} O Veiculo de Trabalho ja existe no mapa!");
            
            if(TimerVehicleJobs[playerid] != -1)
            {
                KillTimer(TimerVehicleJobs[playerid]);
            }

            VehicleID_Jobs[playerid] = CreateVehicle(408, SPAWN_VEHICLE_GARI, -1, -1, -1);
            if(VehicleID_Jobs[playerid] == INVALID_VEHICLE_ID)
                return SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF}Nao foi possivel criar o caminhao de trabalho.");

            new npcName[MAX_PLAYER_NAME + 1];
            format(npcName, sizeof(npcName), "%s_%d", NOME_NPC_EMP_GARI, playerid);

            // Garante que cada jogador tenha seu proprio NPC e evita reutilizar um ID antigo.
            DestroyGariNPC(playerid);
            NPC_JOB_GARI[playerid] = FCNPC_Create(npcName);

            if(NPC_JOB_GARI[playerid] == INVALID_PLAYER_ID)
            {
                DestroyVehicle(VehicleID_Jobs[playerid]);
                VehicleID_Jobs[playerid] = INVALID_VEHICLE_ID;
                return SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF}Nao foi possivel criar o NPC do gari.");
            }

            // A skin do NPC e a mesma configurada para o emprego Gari.
            new gariSkin = Jobs[JOB_GARI_ID][JOB_SKIN_ID];
            FCNPC_Spawn(NPC_JOB_GARI[playerid], gariSkin, PICKUP_VEHICLE_GARI);
            FCNPC_PutInVehicle(NPC_JOB_GARI[playerid], VehicleID_Jobs[playerid], 1);

            // O FCNPC para open.mp e uma camada de compatibilidade. Reaplicamos
            // pela API nativa apos entrar no veiculo para sincronizar a skin
            // corretamente com todos os clientes.
            NPC_SetSkin(NPC_JOB_GARI[playerid], gariSkin);

            new npcLabel[64];
            format(npcLabel, sizeof(npcLabel), "{FFD700}NPC\n{FFFFFF}%s", NOME_NPC_EMP_GARI);
            NPC_JOB_GARI_LABEL[playerid] = Create3DTextLabel(npcLabel, 0xFFFFFFFF, 0.0, 0.0, 0.0, 20.0, -1, false);
            Attach3DTextLabelToPlayer(NPC_JOB_GARI_LABEL[playerid], NPC_JOB_GARI[playerid], 0.0, 0.0, 0.8);

            PutPlayerInVehicle(playerid, VehicleID_Jobs[playerid], 0);
            SetCheckPointGari(playerid, true);
            TimerVehicleJobs[playerid] = SetTimerEx("TimerVehJobs", 60000 * 5, true, "i", playerid);
        }
    }
    if((newkeys & KEY_YES) && !(oldkeys & KEY_YES))
    {
        if(PlayerPlantBusy[playerid])
            return 1;

        new plantSlot = GetNearbyReadyPlant(playerid);
        if(plantSlot != -1)
        {
            PlayerPlant[playerid][plantSlot][PlantStage] = PLANT_STAGE_HARVESTING;
            new label[192];
            format(label, sizeof(label), "{8B4513}Cafe\n{FFFFFF}Dono: {FFFF00}%s\n{FFFFFF}Status: {FFFF00}Colhendo...",
                PlayerPlant[playerid][plantSlot][PlantOwner]);
            UpdateDynamic3DTextLabelText(PlayerPlant[playerid][plantSlot][PlantLabel], -1, label);
            StartPlantAction(playerid, plantSlot, PLANT_ACTION_HARVEST);
            return 1;
        }

        if(IsPlayerInRangeOfPoint(playerid, 2.0, CAFE_ENSACAMENTO_X, CAFE_ENSACAMENTO_Y, CAFE_ENSACAMENTO_Z))
        {
            if(Player[playerid][DB_EMPREGO] != 0 || !Trabalhando[playerid])
                return SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF}Voce precisa estar em servico como Agricultor.");

            if(PlayerPlantCoffeeStock[playerid] < COLHEITAS_POR_PAGAMENTO)
                return SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF}Voce precisa colher pelo menos 5 cafes para ensacar.");

            StartPlantAction(playerid, -1, PLANT_ACTION_PACK);
            SendClientMessage(playerid, -1, "{FFFF00}| CAFE | {FFFFFF}Voce esta ensacando 5 colheitas. Aguarde 10 segundos.");
            return 1;
        }

        if(IsPlayerInRangeOfPoint(playerid, 1.0, PICKUP_VEHICLE_AGRICULTOR))
        {
            if(Player[playerid][DB_EMPREGO] == -1)
                return SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF}Voce nao possui um emprego.");

            if(Player[playerid][DB_EMPREGO] != 0)
                return SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF} Voce nao e um funcionario da Agricultura!");

            if(!Trabalhando[playerid])
                return SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF} Voce nao esta em servico nem com o uniforme da Agricultura!");

            if(IsValidVehicle(VehicleID_Jobs[playerid]))
                return SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF} O Veiculo de Trabalho ja existe no mapa!");
            
            if(TimerVehicleJobs[playerid] != -1)
            {
                KillTimer(TimerVehicleJobs[playerid]);
            }

            VehicleID_Jobs[playerid] = CreateVehicle(531, SPAWN_VEHICLE_AGRICULTOR, -1, -1, -1);
            PutPlayerInVehicle(playerid, VehicleID_Jobs[playerid], 0);

            SendClientMessage(playerid, -1, "{0072F5} Agricultor : {FFFFFF} Voce pegou um Veiculo de trabalho Agricultor Ele Sera recolhido em 5 minutos!");          
            TimerVehicleJobs[playerid] = SetTimerEx("TimerVehJobs", 60000 * 5, true, "i", playerid);
        }
    }
    // Executa apenas no momento em que a tecla Y e pressionada.
    if((newkeys & KEY_YES) && !(oldkeys & KEY_YES))
    {
        new jobid = Player[playerid][DB_EMPREGO];

        // O jogador possui somente um emprego: consulte apenas esse indice.
        if(IsPlayerInRangeOfPoint(playerid, 3.0, Jobs[jobid][JOB_X], Jobs[jobid][JOB_Y], Jobs[jobid][JOB_Z]))
        {
            // O emprego salvo e o indice do array Jobs. Sem um indice valido,
            // nao ha skin de trabalho para aplicar.
            if(jobid < 0 || jobid >= sizeof(Jobs))
                return SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF}Voce nao possui um emprego.");

            // O pickup pode ser alcançado um pouco antes do centro exato;
            // 3.0 acompanha o raio usado no checkpoint do emprego.
            if(!Trabalhando[playerid])
            {
                SetPlayerSkin(playerid, Jobs[jobid][JOB_SKIN_ID]);
                Trabalhando[playerid] = true;

                new strEMP[128];
                format(strEMP, sizeof(strEMP), "{0072F5}%s :\n{FFFFFF}Voce {00FF15}entrou {FFFFFF}em Servico!", Jobs[jobid][JOB_NAME]);
                return SendClientMessage(playerid, -1, strEMP);
            }
            else
            {
                if(jobid == 4 && CheckMinerador[playerid])
                    ResetMinerador(playerid);

                Trabalhando[playerid] = false;
                SetPlayerSkin(playerid, Player[playerid][DB_SKIN]);

                new strEMP[128];
                format(strEMP, sizeof(strEMP), "{0072F5}%s :\n{FFFFFF}Voce {FF0000}saiu {FFFFFF}de servico!", Jobs[jobid][JOB_NAME]);
                return SendClientMessage(playerid, -1, strEMP);
            }
        }
    }
    return 1;
}

//Stock do checkpoint do minerador
stock SetMinerioAleatorio(playerid)
{
    new strmsgm2[252];

    new minerio = random(sizeof(DADOS_MINERADOR));
    format(strmsgm2, sizeof(strmsgm2), "{FFEE00}| EMPREGO MINERADOR | {FFFFFF}\nMinerio: %s", DADOS_MINERADOR[minerio][MINERIO_NAME]);

    DestroyMineradorLabel(playerid);
    DisablePlayerCheckpoint(playerid);
    MinerioIndex[playerid] = minerio;
    EstadoMinerador[playerid] = MINERADOR_BUSCANDO;
    SetPlayerCheckpoint(playerid, DADOS_MINERADOR[minerio][MINERIO_X], DADOS_MINERADOR[minerio][MINERIO_Y], DADOS_MINERADOR[minerio][MINERIO_Z], 1.0);
    LabelMinerio[playerid] = CreatePlayer3DTextLabel(playerid, strmsgm2, -1, DADOS_MINERADOR[minerio][MINERIO_X], DADOS_MINERADOR[minerio][MINERIO_Y], DADOS_MINERADOR[minerio][MINERIO_Z], 20.0, INVALID_PLAYER_ID, INVALID_VEHICLE_ID);
    Player_Weapon[playerid][player_weapons] = 6;
    Player_Weapon[playerid][player_ammons] = 1;
    GivePlayerWeapon(playerid, t_WEAPON:Player_Weapon[playerid][player_weapons], Player_Weapon[playerid][player_ammons]);
    printf("Voce recebeu a pa de trabalho id: %d ", Player_Weapon[playerid][player_weapons]);
    if(!IsValidPlayer3DTextLabel(playerid, LabelMinerio[playerid]))
    {
        ResetMinerador(playerid);
        return 0;
    }
    return 1;
}

function TimerExtracaoMinerio(playerid)
{
    if(!IsPlayerConnected(playerid) || !CheckMinerador[playerid] || EstadoMinerador[playerid] != MINERADOR_EXTRAINDO)
        return 1;

    if(Player[playerid][DB_EMPREGO] != 4 || !Trabalhando[playerid])
    {
        ResetMinerador(playerid);
        return 1;
    }

    if(!IsValidPlayer3DTextLabel(playerid, LabelMinerio[playerid]))
    {
        ResetMinerador(playerid);
        SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF}O indicador da extracao foi perdido. A mineracao foi cancelada.");
        return 1;
    }

    TempoRestanteMinerio[playerid]--;
    if(TempoRestanteMinerio[playerid] > 0)
    {
        new label[128];
        format(label, sizeof(label), "{FFEE00}| Emprego Minerador |\n{FFFFFF}Extraindo minerio...\nTempo restante: %d s", TempoRestanteMinerio[playerid]);
        UpdatePlayer3DTextLabelText(playerid, LabelMinerio[playerid], -1, label);
        return 1;
    }

    KillTimer(MinerioExtractionTimer[playerid]);
    MinerioExtractionTimer[playerid] = -1;
    DisablePlayerCheckpoint(playerid);
    DestroyMineradorLabel(playerid);
    ClearAnimations(playerid, SYNC_ALL);
    TogglePlayerControllable(playerid, true);
    EstadoMinerador[playerid] = MINERADOR_ENTREGANDO;

    new minerio = MinerioIndex[playerid];
    SetPlayerCheckpoint(playerid,
        DADOS_MINERADOR[minerio][Entregar_M_X],
        DADOS_MINERADOR[minerio][Entregar_M_Y],
        DADOS_MINERADOR[minerio][Entregar_M_Z], 2.0);
    SendClientMessage(playerid, -1, "{00FF00}| EMPREGO MINERADOR | {FFFFFF}Extracao concluida! Entregue o minerio no container indicado.");
    return 1;
}

function TimerEntregaMinerio(playerid)
{
    if(!IsPlayerConnected(playerid) || !CheckMinerador[playerid] || EstadoMinerador[playerid] != MINERADOR_ENTREGANDO)
        return 1;

    if(Player[playerid][DB_EMPREGO] != 4 || !Trabalhando[playerid])
    {
        ResetMinerador(playerid);
        return 1;
    }

    TempoRestanteMinerio[playerid]--;
    if(TempoRestanteMinerio[playerid] > 0)
    {
        new label[128];
        format(label, sizeof(label), "{FFEE00}| Emprego Minerador |\n{FFFFFF}Entregando minerio...\nTempo restante: %d s", TempoRestanteMinerio[playerid]);
        if(IsValidPlayer3DTextLabel(playerid, LabelMinerio[playerid]))
            UpdatePlayer3DTextLabelText(playerid, LabelMinerio[playerid], -1, label);
        return 1;
    }

    KillTimer(MinerioDeliveryTimer[playerid]);
    MinerioDeliveryTimer[playerid] = -1;
    EstadoMinerador[playerid] = MINERADOR_PAGANDO;

    if(MinerioIndex[playerid] < 0 || MinerioIndex[playerid] >= sizeof(DADOS_MINERADOR))
    {
        ResetMinerador(playerid);
        SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF}O minerio atual e invalido. O turno foi cancelado.");
        return 1;
    }

    new minerio = MinerioIndex[playerid];
    new bonus = DADOS_MINERADOR[minerio][Bonus];
    new salario = Jobs[4][JOB_SALARY];
    new total = salario + bonus;
    new mensagem[256];

    DestroyMineradorLabel(playerid);
    ClearAnimations(playerid, SYNC_ALL);
    TogglePlayerControllable(playerid, true);

    Player[playerid][DB_Dinheiro] += total;
    ResetPlayerMoney(playerid);
    GivePlayerMoney(playerid, Player[playerid][DB_Dinheiro]);
    SavePlayerConta(playerid);
    MineriosEntregues[playerid]++;
    new entregasRestantes = MAX_MINERIOS_POR_ROTA - MineriosEntregues[playerid];

    format(mensagem, sizeof(mensagem), "{00FF00}| EMPREGO MINERADOR | {FFFFFF}Voce entregou minerio: %s. Bonus: %d Salario: %d Total: %d | Entregas restantes: %d",
        DADOS_MINERADOR[minerio][MINERIO_NAME], bonus, salario, total, entregasRestantes);
    SendClientMessage(playerid, -1, mensagem);

    if(MineriosEntregues[playerid] >= MAX_MINERIOS_POR_ROTA)
    {
        CheckMinerador[playerid] = false;
        MineradorDialogAberta[playerid] = true;
        EstadoMinerador[playerid] = MINERADOR_PARADO;
        MinerioIndex[playerid] = -1;
        TempoRestanteMinerio[playerid] = 0;
        Trabalhando[playerid] = false;
        SetPlayerSkin(playerid, Player[playerid][DB_SKIN]);
        ShowPlayerDialog(playerid, DIALOG_MINERADOR_CONTINUAR, DIALOG_STYLE_MSGBOX,
            "{FFEE00}Emprego Minerador",
            "Voce concluiu todas as entregas deste ciclo.\nDeseja continuar trabalhando?",
            "Continuar", "Terminar");
        return 1;
    }

    if(!SetMinerioAleatorio(playerid))
    {
        Trabalhando[playerid] = false;
        SetPlayerSkin(playerid, Player[playerid][DB_SKIN]);
        SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF}Nao foi possivel marcar o proximo minerio. Seu turno foi encerrado.");
    }
    return 1;
}

// Define somente o modelo. A pagina atualiza todos os previews em lote para
// evitar que o cliente deixe os previews de skin invisiveis.
stock SetJobPreviewModel(playerid, slot, modelid)
{
    new PlayerText:preview = TEXT_JOBS[playerid][JOBS_SLOT_PREVIEW_START + slot];
    PlayerTextDrawSetPreviewModel(playerid, preview, modelid);
    return 1;
}

// Status da Plantacao
stock GetStatusPlantacao(value)
{
    new str[128];
    if(value == 0) str = "{FF0000}Offline{FFFFFF}";
    else if(value == 1) str = "{00FA60}Em Producao{FFFFFF}";
    return str;
}

// Limpa um card que nao possui emprego nesta pagina.
stock SetEmptyJobSlot(playerid, slot)
{
    SetJobPreviewModel(playerid, slot, JOBS_EMPTY_PREVIEW_MODEL);
    PlayerTextDrawSetString(playerid, TEXT_JOBS[playerid][JOBS_SLOT_NAME_START + slot], "Vazio");
    PlayerTextDrawSetString(playerid, TEXT_JOBS[playerid][JOBS_SLOT_LEVEL_START + slot], "0");
    PlayerTextDrawSetString(playerid, TEXT_JOBS[playerid][JOBS_SLOT_SALARY_START + slot], "0");
    return 1;
}

// Preenche um card com os dados definidos em EmpregosConfig.inc.
stock SetJobSlot(playerid, slot, jobid)
{
    if (jobid < 0 || jobid >= sizeof(Jobs))
        return SetEmptyJobSlot(playerid, slot);

    new value[16];
    SetJobPreviewModel(playerid, slot, Jobs[jobid][JOB_SKIN_ID]);
    PlayerTextDrawSetString(playerid, TEXT_JOBS[playerid][JOBS_SLOT_NAME_START + slot], Jobs[jobid][JOB_NAME]);

    format(value, sizeof(value), "%d", Jobs[jobid][JOB_LEVEL]);
    PlayerTextDrawSetString(playerid, TEXT_JOBS[playerid][JOBS_SLOT_LEVEL_START + slot], value);

    format(value, sizeof(value), "%d", Jobs[jobid][JOB_SALARY]);
    PlayerTextDrawSetString(playerid, TEXT_JOBS[playerid][JOBS_SLOT_SALARY_START + slot], value);
    return 1;
}

// Atualiza os cinco cards, contador da pagina, emprego e skin atuais.
stock UpdateJobsPage(playerid)
{
    new maxPage = (sizeof(Jobs) - 1) / JOBS_PER_PAGE;

    if (PlayerJobsPage[playerid] < 0)
        PlayerJobsPage[playerid] = 0;
    if (PlayerJobsPage[playerid] > maxPage)
        PlayerJobsPage[playerid] = maxPage;

    // Ao trocar de pagina, primeiro retire os cinco previews antigos. Isto
    // garante que uma skin anterior nao permaneca no card vazio.
    if (PlayerJobsMenuOpen[playerid])
    {
        for (new slot = 0; slot < JOBS_PER_PAGE; slot++)
            PlayerTextDrawHide(playerid, TEXT_JOBS[playerid][JOBS_SLOT_PREVIEW_START + slot]);
    }

    new firstJob = PlayerJobsPage[playerid] * JOBS_PER_PAGE;
    for (new slot = 0; slot < JOBS_PER_PAGE; slot++)
        SetJobSlot(playerid, slot, firstJob + slot);

    // Mostra novamente somente depois de todos os modelos terem sido trocados:
    // JOB_SKIN_ID para empregos existentes e 1239 para slots vazios.
    if (PlayerJobsMenuOpen[playerid])
    {
        for (new slot = 0; slot < JOBS_PER_PAGE; slot++)
            PlayerTextDrawShow(playerid, TEXT_JOBS[playerid][JOBS_SLOT_PREVIEW_START + slot]);
    }

    new pageText[16];
    format(pageText, sizeof(pageText), "%d/%d", PlayerJobsPage[playerid] + 1, maxPage + 1);
    PlayerTextDrawSetString(playerid, TEXT_JOBS[playerid][TEXT_JOBS_PAGE_COUNTER], pageText);

    if (PlayerCurrentJob[playerid] >= 0 && PlayerCurrentJob[playerid] < sizeof(Jobs))
        PlayerTextDrawSetString(playerid, TEXT_JOBS[playerid][TEXT_JOBS_CURRENT_JOB], Jobs[PlayerCurrentJob[playerid]][JOB_NAME]);
    else
        PlayerTextDrawSetString(playerid, TEXT_JOBS[playerid][TEXT_JOBS_CURRENT_JOB], "0");

    PlayerTextDrawSetPreviewModel(playerid, TEXT_JOBS[playerid][TEXT_JOBS_CURRENT_SKIN], GetPlayerSkin(playerid));
    return 1;
}

function ReabrirSelecaoEmpregos(playerid)
{
    if (!IsPlayerConnected(playerid) || !PlayerJobsMenuOpen[playerid])
        return 0;

    SelectTextDraw(playerid, COLOR_SELECT_TEXT_JOBS);
    return 1;
}

stock AgendarSelecaoEmpregos(playerid)
{
    if (PlayerJobsMenuOpen[playerid])
        SetTimerEx("ReabrirSelecaoEmpregos", 100, false, "i", playerid);
    return 1;
}

stock GetJobsOnPage(pagina)
{
    new firstJob = pagina * JOBS_PER_PAGE;
    new jobsOnPage = sizeof(Jobs) - firstJob;

    if (jobsOnPage < 0)
        return 0;
    if (jobsOnPage > JOBS_PER_PAGE)
        jobsOnPage = JOBS_PER_PAGE;

    return jobsOnPage;
}

stock CloseJobsMenu(playerid)
{
    for (new i = 0; i < MAX_TEXT_DRAWS_JOBS; i++)
        PlayerTextDrawHide(playerid, TEXT_JOBS[playerid][i]);

    PlayerJobsMenuOpen[playerid] = false;
    CancelSelectTextDraw(playerid);
    return 1;
}



hook OnClickDynamicPlayerTextDraw(playerid, PlayerText:textid)
{
    if(POST_CONCERTO_ELETRI[playerid][CANCELAR_CONCERTO])
    {
        if(TimerConcertoEletri[playerid] != -1)
        {
            KillTimer(TimerConcertoEletri[playerid]);
            TimerPorcetagemEletri[playerid] = 0;
        }
        AtivarConcerto[playerid] = true;
        TogglePlayerControllable(playerid, true);
        for(new i = 0; i < MAX_TEXT_DRAWS_CONELETRI; i ++) { PlayerTextDrawHide(playerid, POST_CONCERTO_ELETRI[playerid][i]); }
        CancelSelectTextDraw(playerid);
        ClearAnimations(playerid, t_FORCE_SYNC:0);
    }
    if (!PlayerJobsMenuOpen[playerid])
        return 1;

    // Fecha o menu sem afetar camera, posicao ou controle do jogador.
    if (textid == TEXT_JOBS[playerid][INPUT_CLOSE_JOBS])
        return CloseJobsMenu(playerid);

    // O clique desativa a selecao; reativa-a apos terminar o callback.
    AgendarSelecaoEmpregos(playerid);

    // Navegacao entre as paginas de cinco empregos.
    if (textid == TEXT_JOBS[playerid][INPUT_PREVIOUS_JOBS])
    {
        new targetPage = PlayerJobsPage[playerid] - 1;
        if (targetPage < 0)
            return SendClientMessage(playerid, -1, "{FFFFFF}| INFO | {FF0000}Nao ha empregos em outras paginas.");

        if (!GetJobsOnPage(targetPage))
        {
            new message[96];
            format(message, sizeof(message), "{FFFFFF}| INFO | {FF0000}Nao ha empregos na pagina ID: %d.", targetPage + 1);
            return SendClientMessage(playerid, -1, message);
        }

        PlayerJobsPage[playerid] = targetPage;
        UpdateJobsPage(playerid);
        return 1;
    }

    if (textid == TEXT_JOBS[playerid][INPUT_NEXT_JOBS])
    {
        new maxPage = (sizeof(Jobs) - 1) / JOBS_PER_PAGE;
        new targetPage = PlayerJobsPage[playerid] + 1;

        if (targetPage > maxPage)
            return SendClientMessage(playerid, -1, "{FFFFFF}| INFO | {FF0000}Nao ha empregos em outras paginas.");

        if (!GetJobsOnPage(targetPage))
        {
            new message[96];
            format(message, sizeof(message), "{FFFFFF}| INFO | {FF0000}Nao ha empregos na pagina ID: %d.", targetPage + 1);
            return SendClientMessage(playerid, -1, message);
        }

        PlayerJobsPage[playerid] = targetPage;
        UpdateJobsPage(playerid);
        return 1;
    }

    // Os previews representam os empregos da pagina atual.
    for (new slot = 0; slot < JOBS_PER_PAGE; slot++)
    {
        if (textid == TEXT_JOBS[playerid][JOBS_SLOT_PREVIEW_START + slot])
        {
            new jobid = PlayerJobsPage[playerid] * JOBS_PER_PAGE + slot;
            if (jobid < sizeof(Jobs))
            {
                new str[128], str2[252];
                format(str, sizeof(str), "{FC0000}| ERRO | {FFFFFF}Voce ja possui um emprego: {356AFC}%s", Jobs[Player[playerid][DB_EMPREGO]][JOB_NAME]);
                format(str2, sizeof(str2), "{FCC100}| AVISO | {FFFFFF}Voce escolheu o emprego: {356AFC}%s {FFFFFF} Siga o Checkpoint", Jobs[jobid][JOB_NAME]);

                if(Player[playerid][DB_EMPREGO] >= 0)
                    return SendClientMessage(playerid, -1, str);
                
                Player[playerid][DB_EMPREGO] = jobid;
                JobsCheckpoint[playerid] = jobid;
                SetPlayerCheckpoint(playerid, Jobs[jobid][JOB_X], Jobs[jobid][JOB_Y], Jobs[jobid][JOB_Z], 3.0);
                SendClientMessage(playerid, -1, str2);
                SavePlayerConta(playerid);
            }
            return 1;
        }
    }
    return 1;
}

hook OnPlayerEnterCheckpoint(playerid)
{
    if(CheckMinerador[playerid] && Player[playerid][DB_EMPREGO] == 4)
    {
        if(EstadoMinerador[playerid] == MINERADOR_BUSCANDO)
        {
            DisablePlayerCheckpoint(playerid);
            DestroyMineradorLabel(playerid);
            EstadoMinerador[playerid] = MINERADOR_EXTRAINDO;
            TempoRestanteMinerio[playerid] = TEMPO_EXTRACAO_MINERIO;

            new Float:x, Float:y, Float:z, label[128];
            GetPlayerPos(playerid, x, y, z);
            format(label, sizeof(label), "{FFEE00}| Emprego Minerador |\n{FFFFFF}Extraindo minerio...\nTempo restante: %d s", TempoRestanteMinerio[playerid]);
            LabelMinerio[playerid] = CreatePlayer3DTextLabel(playerid, label, -1, x, y, z, 20.0);
            if(!IsValidPlayer3DTextLabel(playerid, LabelMinerio[playerid]))
            {
                ResetMinerador(playerid);
                return SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF}Nao foi possivel criar o indicador da extracao.");
            }

            TogglePlayerControllable(playerid, false);
            ApplyAnimation(playerid, "BASEBALL", "Bat_4", 4.1, true, false, false, false, -1, SYNC_ALL);
            MinerioExtractionTimer[playerid] = SetTimerEx("TimerExtracaoMinerio", 1000, true, "i", playerid);
            if(MinerioExtractionTimer[playerid] <= 0)
            {
                ResetMinerador(playerid);
                return SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF}Nao foi possivel iniciar o temporizador da extracao.");
            }
            return 1;
        }

        if(EstadoMinerador[playerid] == MINERADOR_ENTREGANDO)
        {
            DisablePlayerCheckpoint(playerid);
            DestroyMineradorLabel(playerid);

            new Float:x, Float:y, Float:z;
            GetPlayerPos(playerid, x, y, z);
            LabelMinerio[playerid] = CreatePlayer3DTextLabel(playerid, "{FFEE00}| Emprego Minerador |\n{FFFFFF}Entregando minerio...", -1, x, y, z, 20.0);
            if(!IsValidPlayer3DTextLabel(playerid, LabelMinerio[playerid]))
            {
                ResetMinerador(playerid);
                return SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF}Nao foi possivel criar o indicador da entrega.");
            }

            EstadoMinerador[playerid] = MINERADOR_ENTREGANDO;
            TempoRestanteMinerio[playerid] = TEMPO_ENTREGA_MINERIO;
            TogglePlayerControllable(playerid, false);
            ApplyAnimation(playerid, "BOX", "catch_box", 4.1, true, false, false, false, -1, SYNC_ALL);
            MinerioDeliveryTimer[playerid] = SetTimerEx("TimerEntregaMinerio", 1000, true, "i", playerid);
            if(MinerioDeliveryTimer[playerid] <= 0)
            {
                ResetMinerador(playerid);
                return SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF}Nao foi possivel iniciar o temporizador da entrega.");
            }
            return 1;
        }
    }
    if(FinishEletricista[playerid])
    {
        FinishEletricista[playerid] = false;
        DestroyVehicle(VehicleID_Jobs[playerid]);
        VehicleID_Jobs[playerid] = INVALID_VEHICLE_ID;
        Player[playerid][DB_Dinheiro] += Jobs[Player[playerid][DB_EMPREGO]][JOB_SALARY];
        new strmsgeletri[252];
        format(strmsgeletri, sizeof(strmsgeletri), "{0072F5}| Eletricista | {FFFFFF} Voce Recebeu : %d como salario Pos Espediente!", Jobs[Player[playerid][DB_EMPREGO]][JOB_SALARY]);
        SendClientMessage(playerid, -1, strmsgeletri);
    }
    if(JobCheckPointEletri[playerid])
    {   
        if(!LoadEscada[playerid])
            return SendClientMessage(playerid, -1, "{FCC100}| AVISO | {FFFFFF} Voce nao esta com a escada em maos");
        
        JobCheckPointEletri[playerid] = false;
        RemovePlayerAttachedObject(playerid, BONNIE_ESCADA_ELETRI);
        {
            ApplyAnimation(playerid, "BAR", "Barcustom_get", 4.1, false, false, false, false, SYNC_ALL);
            
        }
        TogglePlayerControllable(playerid, false);
        SetTimerEx("ColocandoEscada", 5000, false, "i");
        SendClientMessage(playerid, -1, "{0072F5}| Eletricista | {FFFFFF} Colocando Escada");
    }
    if(FinishGari[playerid])
    {
        FinishGari[playerid] = false;
        DisablePlayerCheckpoint(playerid);
        SendClientMessage(playerid, -1, "{FCC100}| AVISO | {FFFFFF} Seu Veiculo de Gari Foi Recolhido e o NPC Dispensado!");
        DestroyVehicle(VehicleID_Jobs[playerid]);
        DestroyGariNPC(playerid);
        VehicleID_Jobs[playerid] = INVALID_VEHICLE_ID;
    }
    if(JobCheckPointGari[playerid])
    {
        if(Player[playerid][DB_EMPREGO] != JOB_GARI_ID)
        return 1;

        if(!Trabalhando[playerid])
            return 1;

        if(!IsValidVehicle(VehicleID_Jobs[playerid]))
            return 1;

        if(NPC_JOB_GARI[playerid] == INVALID_PLAYER_ID)
            return 1;

        JobCheckPointGari[playerid] = false;
        DisablePlayerCheckpoint(playerid);
        SetGariPlayerLocked(playerid, true);
        GariState[playerid] = GARI_GOING_TO_LIXO;
        FCNPC_ExitVehicle(NPC_JOB_GARI[playerid]);
        FCNPC_GoTo(NPC_JOB_GARI[playerid], Job_Gari_CheckPosition[SaveCheckGari[playerid]][NPC_X], Job_Gari_CheckPosition[SaveCheckGari[playerid]][NPC_Y], Job_Gari_CheckPosition[SaveCheckGari[playerid]][NPC_Z]);

        if(GariCheckTimer[playerid] != -1)
        {
            KillTimer(GariCheckTimer[playerid]);
            GariCheckTimer[playerid] = -1;
        }
        GariCheckTimer[playerid] = SetTimerEx("CheckGariNPC", 250, true, "i", playerid);
    }

    new jobid = JobsCheckpoint[playerid];

    if(jobid == -1)
        return 1;
   
    if(Player[playerid][DB_EMPREGO] != jobid)
        return 1;

    new str[252];
    format(str, sizeof(str), "{FCC100}| AVISO | {FFFFFF}Voce chegou ate o emprego: {356AFC}%s {FFFFFF}CheckPoint Desabilitado!", Jobs[Player[playerid][DB_EMPREGO]][JOB_NAME]);
    SendClientMessage(playerid, -1, str);
    JobsCheckpoint[playerid] = -1;
    DisablePlayerCheckpoint(playerid);
    return 1;
}

hook OnDialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
    if(dialogid != DIALOG_MINERADOR_CONTINUAR || !MineradorDialogAberta[playerid])
        return 1;

    MineradorDialogAberta[playerid] = false;
    if(!response)
    {
        SendClientMessage(playerid, -1, "{FFEE00}| EMPREGO MINERADOR | {FFFFFF}Voce saiu de servico.");
        return 1;
    }

    Trabalhando[playerid] = true;
    SetPlayerSkin(playerid, Jobs[4][JOB_SKIN_ID]);
    CheckMinerador[playerid] = true;
    MineriosEntregues[playerid] = 0;

    if(!SetMinerioAleatorio(playerid))
    {
        ResetMinerador(playerid);
        Trabalhando[playerid] = false;
        SetPlayerSkin(playerid, Player[playerid][DB_SKIN]);
        SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF}Nao foi possivel iniciar um novo ciclo de mineracao.");
        return 1;
    }

    new mensagem[192];
    format(mensagem, sizeof(mensagem), "{FFEE00}| EMPREGO MINERADOR | {FFFFFF}Novo ciclo iniciado. Minerio marcado: %s. Entregas restantes: %d",
        DADOS_MINERADOR[MinerioIndex[playerid]][MINERIO_NAME], MAX_MINERIOS_POR_ROTA);
    SendClientMessage(playerid, -1, mensagem);
    return 1;
}

stock SetCheckPointGari(playerid, bool:first = false)
{
    if(first)
        SaveCheckGari[playerid] = random(sizeof(Job_Gari_CheckPosition));

    SetPlayerCheckpoint(playerid, Job_Gari_CheckPosition[SaveCheckGari[playerid]][ESTACIONAMENTO_X], Job_Gari_CheckPosition[SaveCheckGari[playerid]][ESTACIONAMENTO_Y], Job_Gari_CheckPosition[SaveCheckGari[playerid]][ESTACIONAMENTO_Z], 2.0);
    JobCheckPointGari[playerid] = true;
    return 1;
}

stock SetCheckPointEletricista(playerid,  bool:first = false)
{
    if(first)
        SaveCheckEletri[playerid] = random(sizeof(Job_Eletricista));
    
    new strmsgel[252];
    format(strmsgel, sizeof(strmsgel), "%s\n%s", Job_Eletricista[SaveCheckEletri[playerid]][ESCADA_NAME], Job_Eletricista[SaveCheckEletri[playerid]][TEXT_ESCADA]);
    LabelCheckPoint[playerid] = CreateDynamic3DTextLabel(strmsgel, -1, Job_Eletricista[SaveCheckEletri[playerid]][EsPosX], Job_Eletricista[SaveCheckEletri[playerid]][EsPosY], Job_Eletricista[SaveCheckEletri[playerid]][EsPosZ], 30.0, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 0, -1, -1, playerid, STREAMER_3D_TEXT_LABEL_SD, STREAMER_TAG_AREA:-1, 0);
    SetPlayerCheckpoint(playerid, Job_Eletricista[SaveCheckEletri[playerid]][EsPosX], Job_Eletricista[SaveCheckEletri[playerid]][EsPosY], Job_Eletricista[SaveCheckEletri[playerid]][EsPosZ], 1.0);
    JobCheckPointEletri[playerid] = true;
    return 1;
}


stock SetLabelConcertoEletri(playerid)
{
    DestroyDynamic3DTextLabel(LabelCheckPoint[playerid]);
    DisablePlayerCheckpoint(playerid);
    
    new strmsgel[128];
    format(strmsgel, sizeof(strmsgel), "{356AFC}| Eletricista |\n{FFFFFF}Precione {356AFC}'N' {FFFFFF}Para Concertar");
    LabelCheckPoint[playerid] = CreateDynamic3DTextLabel(strmsgel, -1, Job_Eletricista[SaveCheckEletri[playerid]][ConPosX], Job_Eletricista[SaveCheckEletri[playerid]][ConPosY], Job_Eletricista[SaveCheckEletri[playerid]][ConPosZ], 30.0, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 0, -1, -1, playerid, STREAMER_3D_TEXT_LABEL_SD, STREAMER_TAG_AREA:-1, 0);
    AtivarConcerto[playerid] = true; 
    return 1;
}

function ColocandoEscada(playerid)
{
    SetLabelConcertoEletri(playerid);
    TogglePlayerControllable(playerid, true);
    PlayerPlaySound(playerid, 1052, 0.0, 0.0, 10.0);
    for(new i = 0; i < 3; i++)
    {
        ObjectEscadaCreate[playerid][i] = CreateDynamicObject(1437, Job_Eletricista[SaveCheckEletri[playerid]][ObjEsPosX][i], Job_Eletricista[SaveCheckEletri[playerid]][ObjEsPosY][i], Job_Eletricista[SaveCheckEletri[playerid]][ObjEsPosZ][i], -15.2, 0.0, Job_Eletricista[SaveCheckEletri[playerid]][ObjEsPosRZ], -1, -1, -1, 300.0, 300.0);
    }
    return 1;
}

function ConcertandoPoste(playerid)
{
    TimerPorcetagemEletri[playerid]++;
    AtualizarBarra(playerid, TimerPorcetagemEletri[playerid], POST_CONCERTO_ELETRI[playerid][TEXT_BARRA_ATT_ELETRI], POST_CONCERTO_ELETRI[playerid][TEXT_ATT_PORCETAGEM_ELETRI], TEXT_BARRA_MAX_POSITION, TEXT_BARRA_ALTURA_MAX);

    if(TimerPorcetagemEletri[playerid] < 100)
    {
        ApplyAnimation(playerid, "BOMBER", "BOM_Plant", 4.1, true, false, false, false, -1, SYNC_ALL);
        PlayerPlaySound(playerid, 6402, 0.0, 0.0, 10.0);
        return 1;
    }

    if(TimerConcertoEletri[playerid] != -1)
    {
        KillTimer(TimerConcertoEletri[playerid]);
        TimerConcertoEletri[playerid] = -1;
    }

    TimerPorcetagemEletri[playerid] = 0;
    TogglePlayerControllable(playerid, true);

    for(new i = 0; i < MAX_TEXT_DRAWS_CONELETRI; i++) PlayerTextDrawHide(playerid, POST_CONCERTO_ELETRI[playerid][i]);

    CancelSelectTextDraw(playerid);
    ClearAnimations(playerid, t_FORCE_SYNC:0);
    for(new d = 0; d < 3; d++)
    {
        if(IsValidDynamicObject(ObjectEscadaCreate[playerid][d]))
        {
            DestroyDynamicObject(ObjectEscadaCreate[playerid][d]);
            ObjectEscadaCreate[playerid][d] = INVALID_STREAMER_ID;
        }
    }
    DestroyDynamic3DTextLabel(LabelCheckPoint[playerid]);
    RotasEletri[playerid]++;

    new strmsgeletri[252];

    if(RotasEletri[playerid] != MAX_ROTAS_ELETRI)
    {
        SetCheckPointEletricista(playerid, true);

        if(RotasEletri[playerid] < 10) format(strmsgeletri, sizeof(strmsgeletri), "{356AFC}| Eletricista |\n{FFFFFF}Voce Compriu: 0%d/0%d", RotasEletri[playerid], MAX_ROTAS_ELETRI);
        else format(strmsgeletri, sizeof(strmsgeletri), "{356AFC}| Eletricista |\n{FFFFFF}Voce Compriu: %d/%d", RotasEletri[playerid], MAX_ROTAS_ELETRI);

        SendClientMessage(playerid, -1, strmsgeletri);
    }
    else
    {
        format(strmsgeletri, sizeof(strmsgeletri), "{356AFC}| Eletricista |\n{FFFFFF}Voce Compriu Com Todas Suas Obrigacoes Volte ao HQ Eletricista!");
        SendClientMessage(playerid, -1, strmsgeletri);
        FinishEletricista[playerid] = true;
        SetPlayerCheckpoint(playerid, PICKUP_VEHICLE_ELETRICISTA, 2.0);
    }

    return 1;
}

function GariColetarLixo(playerid)
{
    GariActionTimer[playerid] = -1;

    if(GariState[playerid] != GARI_COLETANDO)
        return 1;

    ApplyAnimation(NPC_JOB_GARI[playerid], "BAR", "Barcustom_get", 4.1, false, false, false, false, SYNC_ALL);
    SetPlayerAttachedObject(NPC_JOB_GARI[playerid], SLOT_TEMP_JOB_1,1264,6,0.270000, 0.069999, 0.049999,-3.000000, -102.000000, 0.000000, 0.500000, 0.500000, 0.500000);

    GariState[playerid] = GARI_RETURNING;

    new Float:xVehicle, Float:yVehicle, Float:zVehicle;
    GetVehiclePos(VehicleID_Jobs[playerid], xVehicle, yVehicle, zVehicle);

    FCNPC_GoTo(NPC_JOB_GARI[playerid], xVehicle, yVehicle, zVehicle);

    GariCheckTimer[playerid] = SetTimerEx("CheckGariNPC", 250, true, "i", playerid);

    return 1;
}

function CheckGariNPC(playerid)
{
    if(NPC_JOB_GARI[playerid] == INVALID_PLAYER_ID)
        return 1;

    new Float:xNPC, Float:yNPC, Float:zNPC;
    FCNPC_GetPosition(NPC_JOB_GARI[playerid], xNPC, yNPC, zNPC);

    if(GariState[playerid] == GARI_GOING_TO_LIXO)
    {
        if(GetDistance3D(xNPC, yNPC, zNPC, Job_Gari_CheckPosition[SaveCheckGari[playerid]][NPC_X], Job_Gari_CheckPosition[SaveCheckGari[playerid]][NPC_Y], Job_Gari_CheckPosition[SaveCheckGari[playerid]][NPC_Z]) <= 1.5)
        {
            KillTimer(GariCheckTimer[playerid]);
            GariCheckTimer[playerid] = -1;

            GariState[playerid] = GARI_COLETANDO;

            FCNPC_Stop(NPC_JOB_GARI[playerid]);

            GariActionTimer[playerid] = SetTimerEx("GariColetarLixo", 3000, false, "i", playerid);
        }
    }
    else if(GariState[playerid] == GARI_RETURNING)
    {
        if(GetDistance3D(xNPC, yNPC, zNPC, Job_Gari_CheckPosition[SaveCheckGari[playerid]][ESTACIONAMENTO_X], Job_Gari_CheckPosition[SaveCheckGari[playerid]][ESTACIONAMENTO_Y], Job_Gari_CheckPosition[SaveCheckGari[playerid]][ESTACIONAMENTO_Z]) <= 3.0)
        {
            if(GariCheckTimer[playerid] != -1)
            {
                KillTimer(GariCheckTimer[playerid]);
                GariCheckTimer[playerid] = -1;
            }
            RotaGari[playerid]++;

            new strmsg[128];
            if(RotaGari[playerid] < MAX_ROTA_GARI)
            {
                format(strmsg, sizeof(strmsg), "{0072F5}| Gari | {FFFFFF} Voce chegou no Lixo 0%d/%d", RotaGari[playerid], MAX_ROTA_GARI);
            }
            else
            {
                format(strmsg, sizeof(strmsg), "{0072F5}| Gari | {FFFFFF} Voce chegou no Lixo %d/%d", RotaGari[playerid], MAX_ROTA_GARI);
            }

            if(RotaGari[playerid] >= MAX_ROTA_GARI)
            {
                
                Player[playerid][DB_Dinheiro] += Jobs[Player[playerid][DB_EMPREGO]][JOB_SALARY];
                new strmsg2[128];
                format(strmsg2, sizeof(strmsg2), "{0072F5}| Gari | {FFFFFF}Voce concluiu todas as rotas e recebeu {00F521}R$: {FFFFFF}%d Reais", Jobs[Player[playerid][DB_EMPREGO]][JOB_SALARY]);
                SendClientMessage(playerid, -1, strmsg2);
                SendClientMessage(playerid, -1, "{0072F5}| Gari | {FFFFFF}HQ do Emprego Gari foi Marcado no Mapa Siga o CheckPoint!");
                DisablePlayerCheckpoint(playerid);
                JobCheckPointGari[playerid] = false;
                SetGariPlayerLocked(playerid, false);

                FCNPC_PutInVehicle(NPC_JOB_GARI[playerid], VehicleID_Jobs[playerid], 1);
                GariState[playerid] = GARI_IDLE;

                SetPlayerCheckpoint(playerid, RETURN_HQ_GARI, 2.0);
                RemovePlayerAttachedObject(NPC_JOB_GARI[playerid], SLOT_TEMP_JOB_1);
                FinishGari[playerid] = true; 
                return 1;
            }
            RemovePlayerAttachedObject(NPC_JOB_GARI[playerid], SLOT_TEMP_JOB_1);
            FCNPC_PutInVehicle(NPC_JOB_GARI[playerid], VehicleID_Jobs[playerid], 1);

            GariState[playerid] = GARI_IDLE;

            SetGariPlayerLocked(playerid, false);
            SendClientMessage(playerid, -1, strmsg);
            SetCheckPointGari(playerid, true);
        }
    }

    return 1;
}
stock SetGariPlayerLocked(playerid, bool:locked)
{
    GariPlayerLocked[playerid] = locked;

    TogglePlayerControllable(playerid, !locked);

    if(locked)
    {
        SendClientMessage(playerid, -1, "{0072F5}| Gari | {FFFFFF}Aguarde o funcionario recolher o lixo.");
    }

    return 1;
}

stock GetFreePlantSlot(playerid)
{
    for(new slot = 0; slot < MAX_PLANTACAO; slot++)
    {
        if(PlayerPlant[playerid][slot][PlantStage] == PLANT_STAGE_EMPTY)
            return slot;
    }
    return -1;
}

stock GetPlantCount(playerid)
{
    new count;

    for(new slot = 0; slot < MAX_PLANTACAO; slot++)
    {
        if(PlayerPlant[playerid][slot][PlantStage] != PLANT_STAGE_EMPTY)
            count++;
    }
    return count;
}

stock bool:IsPlantPositionOccupied(playerid, Float:x, Float:y, Float:z)
{
    for(new owner = 0; owner < MAX_PLAYERS; owner++)
    {
        if(!IsPlayerConnected(owner))
            continue;

        for(new slot = 0; slot < MAX_PLANTACAO; slot++)
        {
            if(PlayerPlant[owner][slot][PlantStage] == PLANT_STAGE_EMPTY)
                continue;

            if(GetPlayerVirtualWorld(playerid) != PlayerPlant[owner][slot][PlantWorld])
                continue;

            if(GetPlayerInterior(playerid) != PlayerPlant[owner][slot][PlantInterior])
                continue;

            new Float:diffX = x - PlayerPlant[owner][slot][PlantX];
            new Float:diffY = y - PlayerPlant[owner][slot][PlantY];
            new Float:diffZ = z - PlayerPlant[owner][slot][PlantZ];
            if((diffX * diffX) + (diffY * diffY) + (diffZ * diffZ) <= DISTANCIA_MINIMA_PLANTACAO * DISTANCIA_MINIMA_PLANTACAO)
                return true;

            diffX = x - PlayerPlant[owner][slot][PlantEndX];
            diffY = y - PlayerPlant[owner][slot][PlantEndY];
            diffZ = z - PlayerPlant[owner][slot][PlantEndZ];
            if((diffX * diffX) + (diffY * diffY) + (diffZ * diffZ) <= DISTANCIA_MINIMA_PLANTACAO * DISTANCIA_MINIMA_PLANTACAO)
                return true;
        }
    }
    return false;
}

stock GetNearbyReadyPlant(playerid)
{
    for(new slot = 0; slot < MAX_PLANTACAO; slot++)
    {
        if(PlayerPlant[playerid][slot][PlantStage] != PLANT_STAGE_READY)
            continue;

        if(GetPlayerVirtualWorld(playerid) != PlayerPlant[playerid][slot][PlantWorld])
            continue;

        if(GetPlayerInterior(playerid) != PlayerPlant[playerid][slot][PlantInterior])
            continue;

        if(IsPlayerInRangeOfPoint(playerid, 2.0,
            PlayerPlant[playerid][slot][PlantEndX],
            PlayerPlant[playerid][slot][PlantEndY],
            PlayerPlant[playerid][slot][PlantEndZ]))
            return slot;
    }
    return -1;
}

stock ShowPlantStatusDialog(playerid)
{
    new message[1024], line[160], status[96];
    new active = GetPlantCount(playerid);
    new growing, ready, planting, harvesting;

    for(new slot = 0; slot < MAX_PLANTACAO; slot++)
    {
        switch(PlayerPlant[playerid][slot][PlantStage])
        {
            case PLANT_STAGE_EMPTY: { }
            case PLANT_STAGE_PLANTING: planting++;
            case PLANT_STAGE_GROWING: growing++;
            case PLANT_STAGE_READY: ready++;
            case PLANT_STAGE_HARVESTING: harvesting++;
        }
    }

    format(message, sizeof(message),
        "{8B4513}============== PLANTACAO DE CAFE ==============\n\n{FFFFFF}Mudas plantadas: {00FF00}%d\n{FFFFFF}Mudas no inventario: {FFFF00}%d\n{FFFFFF}Colheitas realizadas: {00FF00}%d\n{FFFFFF}Cafe para ensacar: {FFFF00}%d{FFFFFF}/{FFFF00}%d\n{FFFFFF}Lotes ensacados: {00FF00}%d\n{FFFFFF}Plantacoes ativas: {FFFF00}%d{FFFFFF}/{FFFF00}%d\n\n{8B4513}----------------- RESUMO ATUAL -----------------\n{FFFFFF}Plantando: {FFFF00}%d  {FFFFFF}| Crescendo: {FFFF00}%d\n{FFFFFF}Prontas: {00FF00}%d  {FFFFFF}| Colhendo: {FFFF00}%d\n{8B4513}-------------------------------------------------\n\n{FFFFFF}STATUS DOS SLOTS:\n",
        PlayerPlantTotal[playerid], Player[playerid][DB_MUDA], PlayerPlantHarvests[playerid],
        PlayerPlantCoffeeStock[playerid], COLHEITAS_POR_PAGAMENTO, PlayerPlantPackedBatches[playerid],
        active, MAX_PLANTACAO, planting, growing, ready, harvesting);

    if(active == 0)
        strcat(message, "{B0B0B0}Nenhuma plantacao ativa no momento.\n", sizeof(message));
    else
    {
        for(new slot = 0; slot < MAX_PLANTACAO; slot++)
        {
            if(PlayerPlant[playerid][slot][PlantStage] == PLANT_STAGE_EMPTY)
                continue;

            GetPlantStageText(playerid, slot, status, sizeof(status));
            format(line, sizeof(line), "{FFFFFF}Slot {8B4513}#%d {FFFFFF}(%s): %s\n", slot + 1,
                PlayerPlant[playerid][slot][PlantOwner], status);
            strcat(message, line, sizeof(message));
        }
    }

    format(line, sizeof(line), "\n{8B4513}Slots livres: {FFFFFF}%d", MAX_PLANTACAO - active);
    strcat(message, line, sizeof(message));
    ShowPlayerDialog(playerid, DIALOG_PLANTACAO_STATUS, DIALOG_STYLE_MSGBOX,
        "{8B4513}Plantacao de Cafe", message, "Fechar", "");
    return 1;
}

stock FormatPlantTime(seconds, output[], size)
{
    new minutes = seconds / 60;
    seconds %= 60;

    if(minutes > 0)
        format(output, size, "%d:%02d minutos", minutes, seconds);
    else
        format(output, size, "0:%02d segundos", seconds);
    return 1;
}

stock GetPlantStageText(playerid, slot, output[], size)
{
    new time[32];

    switch(PlayerPlant[playerid][slot][PlantStage])
    {
        case PLANT_STAGE_PLANTING:
            format(output, size, "{FFFF00}Plantando...");
        case PLANT_STAGE_GROWING:
        {
            FormatPlantTime(PlayerPlant[playerid][slot][PlantRemainingTime], time, sizeof(time));
            format(output, size, "{FFFF00}Crescendo {FFFFFF}(%s)", time);
        }
        case PLANT_STAGE_READY:
            format(output, size, "{00FF00}Pronto para colher {FFFFFF}(aperte Y)");
        case PLANT_STAGE_HARVESTING:
            format(output, size, "{FFFF00}Colhendo...");
        default:
            format(output, size, "{B0B0B0}Livre");
    }
    return 1;
}

stock UpdatePlantGrowthLabel(playerid, slot)
{
    new label[192], time[32];
    FormatPlantTime(PlayerPlant[playerid][slot][PlantRemainingTime], time, sizeof(time));
    format(label, sizeof(label), "{8B4513}Cafe\n{FFFFFF}Dono: {FFFF00}%s\n{FFFFFF}Status: {FFFF00}Crescendo\n{FFFFFF}Tempo: {FFFF00}%s",
        PlayerPlant[playerid][slot][PlantOwner], time);

    if(IsValidDynamic3DTextLabel(PlayerPlant[playerid][slot][PlantLabel]))
        UpdateDynamic3DTextLabelText(PlayerPlant[playerid][slot][PlantLabel], -1, label);
    return 1;
}

stock StartPlantGrowth(playerid, slot)
{
    new Float:diffX = PlayerPlant[playerid][slot][PlantEndX] - PlayerPlant[playerid][slot][PlantX];
    new Float:diffY = PlayerPlant[playerid][slot][PlantEndY] - PlayerPlant[playerid][slot][PlantY];
    new Float:diffZ = PlayerPlant[playerid][slot][PlantEndZ] - PlayerPlant[playerid][slot][PlantZ];
    new Float:distance = floatsqroot((diffX * diffX) + (diffY * diffY) + (diffZ * diffZ));
    new Float:speed = distance / float(TEMPO_CRESCIMENTO);

    if(speed < 0.01)
        speed = 0.01;

    PlayerPlant[playerid][slot][PlantStage] = PLANT_STAGE_GROWING;
    PlayerPlant[playerid][slot][PlantRemainingTime] = TEMPO_CRESCIMENTO;
    UpdatePlantGrowthLabel(playerid, slot);
    MoveDynamicObject(PlayerPlant[playerid][slot][PlantObject],
        PlayerPlant[playerid][slot][PlantEndX],
        PlayerPlant[playerid][slot][PlantEndY],
        PlayerPlant[playerid][slot][PlantEndZ], speed,
        PlayerPlant[playerid][slot][PlantEndRX],
        PlayerPlant[playerid][slot][PlantEndRY],
        PlayerPlant[playerid][slot][PlantEndRZ]);
    PlayerPlant[playerid][slot][PlantTime] = SetTimerEx("TimerPlantGrow", 1000, true, "ii", playerid, slot);
    PlayerPlant[playerid][slot][PlantGrowthStart] = gettime();
    PlayerPlant[playerid][slot][PlantGrowthEnd] = PlayerPlant[playerid][slot][PlantGrowthStart] + TEMPO_CRESCIMENTO;
    return 1;
}

stock StartPlantAction(playerid, slot, E_PLANT_ACTION:action)
{
    PlayerPlantBusy[playerid] = true;
    PlayerPlantActionSlot[playerid] = slot;
    PlayerPlantAction[playerid] = action;
    TogglePlayerControllable(playerid, false);
    ApplyAnimation(playerid, "BOMBER", "BOM_Plant", 4.1, true, false, false, false, -1, SYNC_ALL);
    PlayerPlantActionTimer[playerid] = SetTimerEx("TimerPlantAction", TEMPO_ACAO_PLANTACAO * 1000, false, "i", playerid);
    return 1;
}

stock DestroyPlayerPlant(playerid, slot)
{
    if(PlayerPlant[playerid][slot][PlantTime] != 0)
        KillTimer(PlayerPlant[playerid][slot][PlantTime]);

    if(IsValidDynamic3DTextLabel(PlayerPlant[playerid][slot][PlantLabel]))
        DestroyDynamic3DTextLabel(PlayerPlant[playerid][slot][PlantLabel]);

    if(IsValidDynamicObject(PlayerPlant[playerid][slot][PlantObject]))
        DestroyDynamicObject(PlayerPlant[playerid][slot][PlantObject]);

    PlayerPlant[playerid][slot][PlantObject] = INVALID_STREAMER_ID;
    PlayerPlant[playerid][slot][PlantLabel] = Text3D:INVALID_STREAMER_ID;
    PlayerPlant[playerid][slot][PlantStage] = PLANT_STAGE_EMPTY;
    PlayerPlant[playerid][slot][PlantTime] = 0;
    PlayerPlant[playerid][slot][PlantRemainingTime] = 0;
    PlayerPlant[playerid][slot][PlantGrowthStart] = 0;
    PlayerPlant[playerid][slot][PlantGrowthEnd] = 0;
    PlayerPlant[playerid][slot][PlantOwner][0] = EOS;
    return 1;
}

function TimerPlantGrow(playerid, slot)
{
    if(PlayerPlant[playerid][slot][PlantStage] != PLANT_STAGE_GROWING)
        return 1;

    if(!IsValidDynamicObject(PlayerPlant[playerid][slot][PlantObject]))
    {
        DestroyPlayerPlant(playerid, slot);
        return 1;
    }

    PlayerPlant[playerid][slot][PlantRemainingTime]--;
    if(PlayerPlant[playerid][slot][PlantRemainingTime] > 0)
        return UpdatePlantGrowthLabel(playerid, slot);

    KillTimer(PlayerPlant[playerid][slot][PlantTime]);
    PlayerPlant[playerid][slot][PlantTime] = 0;
    PlayerPlant[playerid][slot][PlantRemainingTime] = 0;
    PlayerPlant[playerid][slot][PlantGrowthEnd] = gettime();
    SetDynamicObjectPos(PlayerPlant[playerid][slot][PlantObject],
        PlayerPlant[playerid][slot][PlantEndX],
        PlayerPlant[playerid][slot][PlantEndY],
        PlayerPlant[playerid][slot][PlantEndZ]);
    SetDynamicObjectRot(PlayerPlant[playerid][slot][PlantObject],
        PlayerPlant[playerid][slot][PlantEndRX],
        PlayerPlant[playerid][slot][PlantEndRY],
        PlayerPlant[playerid][slot][PlantEndRZ]);
    PlayerPlant[playerid][slot][PlantStage] = PLANT_STAGE_READY;
    if(IsValidDynamic3DTextLabel(PlayerPlant[playerid][slot][PlantLabel]))
    {
        new label[192];
        format(label, sizeof(label), "{8B4513}Cafe\n{FFFFFF}Dono: {FFFF00}%s\n{FFFFFF}Status: {00FF00}Pronto para colher\n{FFFFFF}Aperte {00FF00}Y {FFFFFF}para colher",
            PlayerPlant[playerid][slot][PlantOwner]);
        UpdateDynamic3DTextLabelText(PlayerPlant[playerid][slot][PlantLabel], -1, label);
    }

    SendClientMessage(playerid, -1, "{00FF00}| PLANTIO | {FFFFFF}Uma plantacao de cafe ficou pronta para colher.");
    SavePlayerAgricultor(playerid);
    return 1;
}

function TimerPlantAction(playerid)
{
    new slot = PlayerPlantActionSlot[playerid];
    new E_PLANT_ACTION:action = PlayerPlantAction[playerid];

    PlayerPlantActionTimer[playerid] = 0;
    PlayerPlantActionSlot[playerid] = -1;
    PlayerPlantAction[playerid] = PLANT_ACTION_NONE;
    PlayerPlantBusy[playerid] = false;
    ClearAnimations(playerid, SYNC_ALL);
    TogglePlayerControllable(playerid, true);

    if(action == PLANT_ACTION_PACK)
    {
        if(PlayerPlantCoffeeStock[playerid] < COLHEITAS_POR_PAGAMENTO)
            return 1;

        new payment = Jobs[0][JOB_SALARY];
        PlayerPlantCoffeeStock[playerid] -= COLHEITAS_POR_PAGAMENTO;
        PlayerPlantPackedBatches[playerid]++;
        Player[playerid][DB_Dinheiro] += payment;

        new message[144];
        format(message, sizeof(message), "{00FF00}| CAFE | {FFFFFF}Voce ensacou %d colheitas e recebeu R$%d.", COLHEITAS_POR_PAGAMENTO, payment);
        SendClientMessage(playerid, -1, message);
        SavePlayerConta(playerid);
        return ShowPlantStatusDialog(playerid);
    }

    if(slot < 0 || slot >= MAX_PLANTACAO)
        return 1;

    if(action == PLANT_ACTION_PLANT && PlayerPlant[playerid][slot][PlantStage] == PLANT_STAGE_PLANTING)
    {
        PlayerPlantTotal[playerid]++;
        StartPlantGrowth(playerid, slot);
        SendClientMessage(playerid, -1, "{00FF00}| PLANTIO | {FFFFFF}A muda foi plantada e iniciou o crescimento.");
        SavePlayerAgricultor(playerid);
        return ShowPlantStatusDialog(playerid);
    }

    if(action == PLANT_ACTION_HARVEST && PlayerPlant[playerid][slot][PlantStage] == PLANT_STAGE_HARVESTING)
    {
        DestroyPlayerPlant(playerid, slot);
        PlayerPlantHarvests[playerid]++;
        PlayerPlantCoffeeStock[playerid]++;
        SendClientMessage(playerid, -1, "{00FF00}| PLANTIO | {FFFFFF}Voce colheu um cafe. Leve 5 colheitas para o ensacamento.");
        SavePlayerAgricultor(playerid);
        return ShowPlantStatusDialog(playerid);
    }
    return 1;
}

hook OnPlayerEditDynamicObject(playerid, objectid, EDIT_RESPONSE:response, Float:x, Float:y, Float:z, Float:rx, Float:ry, Float:rz)
{
    if(objectid == ObjectAgricultor[playerid] && ObjectPlantAtived[playerid])
    {
        if(response == EDIT_RESPONSE_CANCEL)
        {
            ObjectPlantAtived[playerid] = false;
            PlantEditingSlot[playerid] = -1;
            PlantEditingStage[playerid] = PLANT_EDIT_START;
            DestroyDynamicObject(ObjectAgricultor[playerid]);
            ObjectAgricultor[playerid] = INVALID_STREAMER_ID;
            Player[playerid][DB_MUDA]++;
            SavePlayerAgricultor(playerid);
            SendClientMessage(playerid, -1, "{FF0000}| PLANTIO | {FFFFFF}Voce cancelou o plantio; a muda foi devolvida.");
        }
        else if(response == EDIT_RESPONSE_FINAL)
        {
            new slot = PlantEditingSlot[playerid];

            if(slot < 0 || slot >= MAX_PLANTACAO)
            {
                ObjectPlantAtived[playerid] = false;
                PlantEditingSlot[playerid] = -1;
                PlantEditingStage[playerid] = PLANT_EDIT_START;
                DestroyDynamicObject(objectid);
                ObjectAgricultor[playerid] = INVALID_STREAMER_ID;
                Player[playerid][DB_MUDA]++;
                return 1;
            }

            if(PlantEditingStage[playerid] == PLANT_EDIT_START)
            {
                if(IsPlantPositionOccupied(playerid, x, y, z))
                {
                    SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF}Ja existe uma plantacao muito proxima desse local.");
                    EditDynamicObject(playerid, objectid);
                    return 1;
                }

                PlayerPlant[playerid][slot][PlantX] = x;
                PlayerPlant[playerid][slot][PlantY] = y;
                PlayerPlant[playerid][slot][PlantZ] = z;
                PlayerPlant[playerid][slot][PlantRX] = rx;
                PlayerPlant[playerid][slot][PlantRY] = ry;
                PlayerPlant[playerid][slot][PlantRZ] = rz;
                SetDynamicObjectPos(objectid, x, y, z);
                SetDynamicObjectRot(objectid, rx, ry, rz);

                PlantEditingStage[playerid] = PLANT_EDIT_END;
                EditDynamicObject(playerid, objectid);
                SendClientMessage(playerid, -1, "{FFFF00}| PLANTIO | {FFFFFF}Agora posicione o fim do crescimento da planta.");
                return 1;
            }

            if(IsPlantPositionOccupied(playerid, x, y, z))
            {
                SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF}O fim do crescimento esta muito proximo de outra plantacao.");
                EditDynamicObject(playerid, objectid);
                return 1;
            }

            PlayerPlant[playerid][slot][PlantObject] = objectid;
            PlayerPlant[playerid][slot][PlantEndX] = x;
            PlayerPlant[playerid][slot][PlantEndY] = y;
            PlayerPlant[playerid][slot][PlantEndZ] = z;
            PlayerPlant[playerid][slot][PlantEndRX] = rx;
            PlayerPlant[playerid][slot][PlantEndRY] = ry;
            PlayerPlant[playerid][slot][PlantEndRZ] = rz;
            PlayerPlant[playerid][slot][PlantWorld] = GetPlayerVirtualWorld(playerid);
            PlayerPlant[playerid][slot][PlantInterior] = GetPlayerInterior(playerid);
            GetPlayerName(playerid, PlayerPlant[playerid][slot][PlantOwner], MAX_PLAYER_NAME + 1);
            PlayerPlant[playerid][slot][PlantStage] = PLANT_STAGE_PLANTING;

            new label[192];
            format(label, sizeof(label), "{8B4513}Cafe\n{FFFFFF}Dono: {FFFF00}%s\n{FFFFFF}Status: {FFFF00}Plantando...",
                PlayerPlant[playerid][slot][PlantOwner]);
            PlayerPlant[playerid][slot][PlantLabel] = CreateDynamic3DTextLabel(
                label,
                -1, x, y, z + 0.50, 20.0, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 0,
                GetPlayerVirtualWorld(playerid), GetPlayerInterior(playerid), -1, 30.0);
            SetDynamicObjectPos(objectid,
                PlayerPlant[playerid][slot][PlantX],
                PlayerPlant[playerid][slot][PlantY],
                PlayerPlant[playerid][slot][PlantZ]);
            SetDynamicObjectRot(objectid,
                PlayerPlant[playerid][slot][PlantRX],
                PlayerPlant[playerid][slot][PlantRY],
                PlayerPlant[playerid][slot][PlantRZ]);
            ObjectPlantAtived[playerid] = false;
            ObjectAgricultor[playerid] = INVALID_STREAMER_ID;
            PlantEditingSlot[playerid] = -1;
            PlantEditingStage[playerid] = PLANT_EDIT_START;
            StartPlantAction(playerid, slot, PLANT_ACTION_PLANT);
            SendClientMessage(playerid, -1, "{FFFF00}| PLANTIO | {FFFFFF}Voce esta plantando. Aguarde 10 segundos.");
        }
    }
    return 1;
}



function TimerVehJobs(playerid)
{
    if(IsValidVehicle(VehicleID_Jobs[playerid]))
    {
        if(!IsPlayerInVehicle(playerid, VehicleID_Jobs[playerid]))
        {
            if(TimerVehicleJobs[playerid] != -1)
            {
                KillTimer(TimerVehicleJobs[playerid]);
                TimerVehicleJobs[playerid] = -1;
            }
            DestroyVehicle(VehicleID_Jobs[playerid]);
            VehicleID_Jobs[playerid] = -1;
            DestroyGariNPC(playerid);
            new strjobs[128];
            format(strjobs, sizeof(strjobs), "{0072F5} %s : {FFFFFF}Seu Veiculo foi Recolhido!", Jobs[Player[playerid][DB_EMPREGO]][JOB_NAME]);
            SendClientMessage(playerid, -1, strjobs);
        }
    }
    return 1;
}

//Stock que Cria os Pickups, Objetos, TextLabeis 
stock CreateJobInfoGari()
{
    new strgariInfo[252];
    for(new i = 0; i < MAX_GARI_INFO; i++)
    {
        format(strgariInfo, sizeof(strgariInfo), "%s\n%s", Job_Gari_CheckPosition[i][JOB_GARI_NAME], Job_Gari_CheckPosition[i][JOB_GARI_TEXT]);
        CreateDynamicObject(910, Job_Gari_CheckPosition[i][LIXO_X], Job_Gari_CheckPosition[i][LIXO_Y], Job_Gari_CheckPosition[i][LIXO_Z], 0.0, 0.0, Job_Gari_CheckPosition[i][LIXO_RZ]);
        CreateDynamic3DTextLabel(strgariInfo, -1, Job_Gari_CheckPosition[i][LIXO_X], Job_Gari_CheckPosition[i][LIXO_Y], Job_Gari_CheckPosition[i][LIXO_Z] + 0.5, 30.0, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 0, -1, -1, -1, 30.0);
    }
    return 1;
    
}




CMD:empregos(playerid)
{
    PlayerJobsPage[playerid] = 0;
    // Definir os modelos antes de exibir o painel evita ocultar previews que
    // ainda nao foram enviados ao cliente.
    PlayerJobsMenuOpen[playerid] = false;
    UpdateJobsPage(playerid);

    PlayerJobsMenuOpen[playerid] = true;
    SelectTextDraw(playerid, COLOR_SELECT_TEXT_JOBS);

    for (new i = 0; i < MAX_TEXT_DRAWS_JOBS; i++)
        PlayerTextDrawShow(playerid, TEXT_JOBS[playerid][i]);

    return 1;
}

CMD:ipx(playerid)
{
    return MostrarInventarioPescador(playerid);
}



CMD:plant(playerid)
{
    if(Player[playerid][DB_EMPREGO] == -1) return SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF}Voce nao possui um emprego.");
    if(Player[playerid][DB_EMPREGO] != 0) return SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF}Voce nao e um funcionario da Agricultura!");
    if(!Trabalhando[playerid]) return SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF}Voce nao esta em servico nem com o uniforme da Agricultura!");
    if(Player[playerid][DB_MUDA] < 1) return SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF}Voce nao tem mudas o suficiente");
    if(!PlayerAgricultorLoaded[playerid]) return SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF}Os dados do Agricultor ainda estao carregando.");
    if(ObjectPlantAtived[playerid]) return SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF}Finalize ou cancele o plantio que esta posicionando.");
    if(PlayerPlantBusy[playerid]) return SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF}Aguarde terminar sua acao de plantio ou colheita.");

    new slot = GetFreePlantSlot(playerid);
    if(slot == -1)
        return SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF}Voce ja atingiu o limite de plantacoes.");

    if(Player[playerid][DB_PLATAFORMA] == 1)
    {
        if(!DentroGangZone(playerid, CAFE_ZONE))
            return SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF}Voce so consegue plantar na zona de plantio!");
            
        new Float:pos[3], Float:angle;
        GetPlayerPos(playerid, pos[0], pos[1], pos[2]);
        GetPlayerFacingAngle(playerid, angle);

        pos[0] += floatsin(-angle, degrees);
        pos[1] += floatcos(-angle, degrees);
        ObjectPlantAtived[playerid] = true;
        PlantEditingSlot[playerid] = slot;
        PlantEditingStage[playerid] = PLANT_EDIT_START;
        Player[playerid][DB_MUDA] --;

        ObjectAgricultor[playerid] = CreateDynamicObject(700, pos[0], pos[1], pos[2], 0.0, 0.0, angle, GetPlayerVirtualWorld(playerid), GetPlayerInterior(playerid), -1, STREAMER_OBJECT_SD, 300.0, -1);
        EditDynamicObject(playerid,  ObjectAgricultor[playerid]);
    }
    else SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF}Versao Mobile em Desenvolvimento!");

    return 1;
}

CMD:plantstatus(playerid)
{
    if(!PlayerAgricultorLoaded[playerid])
        return SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF}Os dados do Agricultor ainda estao carregando.");

    ShowPlantStatusDialog(playerid);
    return 1;
}

CMD:pm(playerid)
{
    Player[playerid][DB_MUDA] += 1;
    SendClientMessage(playerid, -1, "Voce pegou +1 muda de cafe");
    return 1;
}

CMD:sedemitir(playerid)
{
    if(Player[playerid][DB_EMPREGO] < 0)
        return SendClientMessage(playerid, -1, "{FCC100}| AVISO | {FFFFFF}Voce e Desempregado: {FF0000}Voce nao pode se demitir sendo um Vadio!");
    
    new str[252];
    format(str, sizeof(str), "{FCC100}| AVISO | {FFFFFF} Voce se Demitiu do Emprego: %s Player: %s", Jobs[Player[playerid][DB_EMPREGO]][JOB_NAME], PlayerName(playerid));
    SendClientMessage(playerid, -1, str);
    Player[playerid][DB_EMPREGO] = -1;
    JobsCheckpoint[playerid] = -1;
    DisablePlayerCheckpoint(playerid);
    SavePlayerConta(playerid);
    return 1;
}

CMD:minerar(playerid)
{
    if(Player[playerid][DB_EMPREGO] != 4)
        return SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF}Voce nao e minerador e nao pode usar este comando!");

    if(MineradorDialogAberta[playerid])
        return SendClientMessage(playerid, -1, "{FFEE00}| EMPREGO MINERADOR | {FFFFFF}Responda primeiro se deseja continuar trabalhando.");

    if(!CheckMinerador[playerid])
    {
        if(!Trabalhando[playerid])
            return SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF}Voce precisa entrar em servico no local de trabalho antes de iniciar a mineracao.");

        CheckMinerador[playerid] = true;
        MineriosEntregues[playerid] = 0;
        if(!SetMinerioAleatorio(playerid))
        {
            return SendClientMessage(playerid, -1, "{FF0000}| ERRO | {FFFFFF}Nao foi possivel criar o indicador do minerio. Seu turno foi encerrado.");
        }

        new strmsgm[256];
        format(strmsgm, sizeof(strmsgm), "{FFEE00}| EMPREGO MINERADOR | {FFFFFF}Voce iniciou a mineracao. Minerio marcado: %s. Entregas restantes: %d",
            DADOS_MINERADOR[MinerioIndex[playerid]][MINERIO_NAME], MAX_MINERIOS_POR_ROTA - MineriosEntregues[playerid]);
        SendClientMessage(playerid, -1, strmsgm);
    }
    else
    {
        ResetMinerador(playerid);
        Trabalhando[playerid] = false;
        SetPlayerSkin(playerid, Player[playerid][DB_SKIN]);
        SendClientMessage(playerid, -1, "{FF0000}| EMPREGO MINERADOR | {FFFFFF}Voce cancelou seu turno como minerador.");
    }
    return 1;
}
