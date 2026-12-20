#include <YSI_Coding\y_hooks>
#include "../include/OrgVaultItems.inc"

static OrgOrganizationListBuffer[MAX_ORGS * 96 + 64];
static OrgWeaponPickupCooldownUntil[MAX_PLAYERS];
static OrgWeaponPickupCooldownTimer[MAX_PLAYERS];

static const OrgSpecialVehicles[] =
{
    407, 416, 428, 432, 433, 455, 456, 470,
    425, 427, 497, 508, 528, 525, 548, 563,
    596, 597, 598, 599, 601, 609
};

static const OrgVehicleColorPalette[][2] =
{
    {0x000000, 0},
    {0xF5F5F5, 1},
    {0x2A77A1, 2},
    {0x840410, 3},
    {0x86446E, 5},
    {0xD78E10, 6},
    {0x4C75B7, 7},
    {0xBDBEC6, 8},
    {0x5E7072, 9},
    {0x335F3F, 16},
    {0x730E1A, 17},
    {0x3B4E78, 20},
    {0xA5A9A7, 26},
    {0x8494AB, 32},
    {0x252527, 36},
    {0x2D3A35, 37},
    {0x193826, 44},
    {0x9D9872, 46},
    {0x162248, 53},
    {0x9EA4AB, 56},
    {0x9C9C98, 60},
    {0x8E8C46, 65}
};

enum E_ORG_MAP_ICON_OPTION
{
    org_map_icon_id,
    org_map_icon_name[32]
};

static const OrgMapIconOptions[][E_ORG_MAP_ICON_OPTION] =
{
    {19, "Ataque inimigo"},
    {23, "Loco"},
    {37, "Misterio"},
    {43, "Triades"},
    {58, "Varrios Los Aztecas"},
    {59, "Ballas"},
    {60, "Los Santos Vagos"},
    {61, "San Fierro Rifa"},
    {62, "Grove Street Families"}
};

stock OrgGangZoneDisplayColor(color)
{
    return (color & 0xFFFFFF00) | 0x66;
}

#define ORG_PICKUP_ITEM_HEALTH_ARMOUR (1000)

enum E_ORG_COLOR_OPTION
{
    org_color_name[32],
    org_color_value
};

static const OrgColorOptions[][E_ORG_COLOR_OPTION] =
{
    {"Vermelho", VERMELHO},
    {"Vermelho escuro", VERMELHO_ESCURO},
    {"Vermelho claro", VERMELHO_CLARO},
    {"Vermelho coral", COR_LIGHTRED},
    {"Laranja", LARANJA},
    {"Laranja claro", COR_NEWS},
    {"Amarelo", AMARELO},
    {"Amarelo claro", COR_AMARELO2},
    {"Verde", VERDE},
    {"Verde claro", VERDE_CLARO},
    {"Verde escuro", VERDE_ESCURO},
    {"Verde agua", VERDE_AGUA},
    {"Verde lima", COR_VERDE},
    {"Verde menta", COR_GA},
    {"Verde oliva", COR_LIGHTGREEN},
    {"Azul", AZUL},
    {"Azul claro", AZUL_CLARO},
    {"Azul escuro", COR_DBLUE},
    {"Azul royal", COLOR_BLUE},
    {"Azul puro", COR_AZUL},
    {"Azul bebe", COLOR_LIGHTBLUE},
    {"Azul lavanda", TEAM_BLUE_COR},
    {"Ciano", COR_DIAMANTE},
    {"Turquesa", Azul_Claro},
    {"Roxo", ROXO},
    {"Roxo escuro", COR_ROXO},
    {"Lilas", COR_PURPLE},
    {"Rosa", ROSA},
    {"Rosa choque", ROSA_CHOQUE},
    {"Rosa profundo", COR_ROSAPINK},
    {"Magenta", Cor_Chatadm},
    {"Marrom", COR_DEPARTAMENTO},
    {"Bege", MSG_USER},
    {"Dourado", TEAM_VAGOS_COR},
    {"Cinza", CINZA},
    {"Cinza escuro", CINZA_ESCURO},
    {"Cinza claro", COR_GRAD6},
    {"Cinza medio", COR_GREY},
    {"Prata", COR_GRAD1},
    {"Branco", BRANCO},
    {"Preto", PRETO}
};

stock OrgDestroyDraftGangZone(playerid)
{
    if(OrgDraftGangZone[playerid] == -1)
        return 1;

    GangZoneHideForPlayer(playerid, OrgDraftGangZone[playerid]);
    GangZoneDestroy(OrgDraftGangZone[playerid]);
    OrgDraftGangZone[playerid] = -1;
    return 1;
}

stock OrgHideDraftGangZone(playerid)
{
    OrgDestroyDraftGangZone(playerid);
    if(OrgDraftOriginalGangZone[playerid] != -1)
    {
        new org = OrgSelected[playerid];
        if(IsPlayerConnected(playerid) && org >= 0 && org < TotalOrgs &&
           OrgData[org][gangzoneid] == OrgDraftOriginalGangZone[playerid])
            GangZoneShowForPlayer(playerid, OrgDraftOriginalGangZone[playerid],
                OrgGangZoneDisplayColor(OrgData[org][orgcolor]));
        OrgDraftOriginalGangZone[playerid] = -1;
    }
    return 1;
}

stock OrgResetDraft(playerid)
{
    OrgHideDraftGangZone(playerid);
    if(!OrgEditing[playerid] && TotalOrgs >= 0 && TotalOrgs < MAX_ORGS)
    {
        for(new i = 0; i < OrgPickupCount[TotalOrgs]; i++)
        {
            if(OrgPickup[TotalOrgs][i][org_pickup_id] != -1)
                DestroyDynamicPickup(OrgPickup[TotalOrgs][i][org_pickup_id]);
            if(OrgPickup[TotalOrgs][i][org_pickup_label_id] != -1)
                DestroyDynamic3DTextLabel(
                    STREAMER_TAG_3D_TEXT_LABEL:
                        OrgPickup[TotalOrgs][i][org_pickup_label_id]);
            OrgPickup[TotalOrgs][i][pickupactive] = false;
        }
        OrgPickupCount[TotalOrgs] = 0;
        OrgVehicleCount[TotalOrgs] = 0;
    }
    OrgDraftActive[playerid] = false;
    OrgEditing[playerid] = false;
    OrgHPosition[playerid] = false;
    OrgHAction[playerid] = 0;
    OrgSelected[playerid] = -1;
    OrgSelectedPickupModel[playerid] = 0;
    OrgSelectedInterior[playerid] = -1;
    OrgRankEditing[playerid] = -1;
    OrgDraftRankCount[playerid] = 1;
    for(new i = 0; i < MAX_ORG_RANKS; i++)
    {
        OrgDraftRankName[playerid][i][0] = '\0';
        OrgDraftRankSkin[playerid][i] = 0;
    }
    format(OrgDraftRankName[playerid][0], 32, "Lider");
    OrgDraftRankSkin[playerid][0] = Player[playerid][DB_SKIN];
    OrgDraftAreaPointSet[playerid][ORG_AREA_POINT_FIRST] = false;
    OrgDraftAreaPointSet[playerid][ORG_AREA_POINT_SECOND] = false;
    OrgDraftAreaPoint[playerid][ORG_AREA_POINT_FIRST][0] = 0.0;
    OrgDraftAreaPoint[playerid][ORG_AREA_POINT_FIRST][1] = 0.0;
    OrgDraftAreaPoint[playerid][ORG_AREA_POINT_SECOND][0] = 0.0;
    OrgDraftAreaPoint[playerid][ORG_AREA_POINT_SECOND][1] = 0.0;
    OrgCofferPage[playerid] = 0;
    OrgCofferSelected[playerid] = -1;
    OrgCofferSlotSelected[playerid] = -1;
    OrgCofferAction[playerid] = 0;
    OrgCofferActionItem[playerid] = 0;
    OrgCofferPendingQuantity[playerid] = 0;
    OrgCofferPendingItem[playerid] = 0;
    OrgCofferPendingType[playerid] = 0;
    OrgCofferMemberPage[playerid] = 0;
    OrgMemberListPage[playerid] = 0;
    OrgDraft[playerid][nameorg][0] = '\0';
    OrgDraft[playerid][nivelorg] = 0;
    OrgDraft[playerid][safeorg] = 0.0;
    OrgDraft[playerid][minx] = 0.0;
    OrgDraft[playerid][miny] = 0.0;
    OrgDraft[playerid][maxx] = 0.0;
    OrgDraft[playerid][maxy] = 0.0;
    OrgDraft[playerid][minx_set] = false;
    OrgDraft[playerid][miny_set] = false;
    OrgDraft[playerid][maxx_set] = false;
    OrgDraft[playerid][maxy_set] = false;
    OrgDraft[playerid][areaok] = false;
    OrgDraft[playerid][hq_interior] = 0;
    OrgDraft[playerid][hq_virtualworld] = 0;
    OrgDraft[playerid][hq_entry_interior] = 0;
    OrgDraft[playerid][hq_entry_virtualworld] = 0;
    OrgDraft[playerid][hq_entryx] = 0.0;
    OrgDraft[playerid][hq_entryy] = 0.0;
    OrgDraft[playerid][hq_entryz] = 0.0;
    OrgDraft[playerid][hq_entrya] = 0.0;
    OrgDraft[playerid][hq_exitx] = 0.0;
    OrgDraft[playerid][hq_exity] = 0.0;
    OrgDraft[playerid][hq_exitz] = 0.0;
    OrgDraft[playerid][hq_exita] = 0.0;
    OrgDraft[playerid][hqok] = false;
    OrgPendingPickupWorld[playerid] = 0;
    OrgPendingPickupInterior[playerid] = 0;
    OrgPendingPickupType[playerid] = 0;
    OrgPendingPickupSlot[playerid] = -1;
    OrgVehicleMenuPickupSlot[playerid] = -1;
    for(new i = 0; i < 4; i++)
        OrgPendingPickupPos[playerid][i] = 0.0;
    OrgDraft[playerid][orgcolor] = AZUL;
    OrgDraft[playerid][gangzoneid] = -1;
    OrgDraft[playerid][regiaoorg][0] = '\0';
    return 1;
}

stock OrgGetColorName(color, output[], len)
{
    for(new i = 0; i < sizeof(OrgColorOptions); i++)
    {
        if(OrgColorOptions[i][org_color_value] == color)
        {
            format(output, len, "%s", OrgColorOptions[i][org_color_name]);
            return 1;
        }
    }
    format(output, len, "Personalizada");
    return 0;
}

stock OrgFindRegion(const Float:x, const Float:y)
{
    for(new i = 0; i < sizeof(gSAZones); i++)
    {
        if(x >= gSAZones[i][SAZONE_AREA][0] && x <= gSAZones[i][SAZONE_AREA][3] &&
           y >= gSAZones[i][SAZONE_AREA][1] && y <= gSAZones[i][SAZONE_AREA][4])
            return i;
    }
    return -1;
}

stock OrgShowConfig(playerid)
{
    new string[1600], title[64];
    new point1value[48], point2value[48], colorvalue[32];
    new interiorvalue[32], rankvalue[64];
    new draftOrg = OrgEditing[playerid] ? OrgSelected[playerid] : TotalOrgs;
    new pickupCount = 0;
    if(draftOrg >= 0 && draftOrg < MAX_ORGS)
        pickupCount = OrgPickupCount[draftOrg];

    if(OrgDraftAreaPointSet[playerid][ORG_AREA_POINT_FIRST])
        format(point1value, sizeof(point1value), "{FFFFFF}%.2f, %.2f",
            OrgDraftAreaPoint[playerid][ORG_AREA_POINT_FIRST][0],
            OrgDraftAreaPoint[playerid][ORG_AREA_POINT_FIRST][1]);
    else
        format(point1value, sizeof(point1value), "{777777}Aguardando captura");

    if(OrgDraftAreaPointSet[playerid][ORG_AREA_POINT_SECOND])
        format(point2value, sizeof(point2value), "{FFFFFF}%.2f, %.2f%s",
            OrgDraftAreaPoint[playerid][ORG_AREA_POINT_SECOND][0],
            OrgDraftAreaPoint[playerid][ORG_AREA_POINT_SECOND][1],
            OrgDraft[playerid][areaok] ? ("") : (" {FF0000}(invalido)"));
    else
        format(point2value, sizeof(point2value), "{777777}Aguardando captura");

    if(OrgSelectedInterior[playerid] >= 0 &&
       OrgSelectedInterior[playerid] < sizeof(OrgInteriors))
        format(interiorvalue, sizeof(interiorvalue),
            "%sInterior %d%s",
            OrgDraft[playerid][hqok] ? ("{38FF06}") : ("{FFD900}"),
            OrgInteriors[OrgSelectedInterior[playerid]][org_interior_id],
            OrgDraft[playerid][hqok] ? (" configurado") :
                ("; entrada precisa ser capturada com H"));
    else
        format(interiorvalue, sizeof(interiorvalue),
            "{777777}Selecione o interior");

    OrgGetColorName(OrgDraft[playerid][orgcolor], colorvalue, sizeof(colorvalue));
    format(rankvalue, sizeof(rankvalue), "%d cargo(s) | 1 = Lider",
        OrgDraftRankCount[playerid]);

    if(OrgEditing[playerid])
        format(title, sizeof(title),
            "{F97804}ORGANIZACAO | {FFFFFF}ATUALIZACAO");
    else
        format(title, sizeof(title),
            "{F97804}ORGANIZACAO | {FFFFFF}CRIACAO");
    format(string, sizeof(string),
        "{F97804}Etapa\t{F97804}Estado / Valor\n\
{FFD900}Nome\t{FFFFFF}%s\n\
{FFD900}Nivel necessario\t{FFFFFF}%d\n\
{FFD900}Valor do cofre\t{FFFFFF}R$ %.0f\n\
{00C2EC}GangZone: ponto 1\t%s\n\
{00C2EC}GangZone: ponto 2\t%s\n\
{FFD900}Cor da GangZone\t%s\n\
{FFD900}Interior do HQ\t%s\n\
{FFD900}Cargos\t%s\n\
{FFD900}Pickups\t{FFFFFF}%d pontos\n\
{00C2EC}Estado\t%s\n\
{38FF06}Finalizar\t{FFFFFF}%s",
        OrgDraft[playerid][nameorg],
        OrgDraft[playerid][nivelorg],
        OrgDraft[playerid][safeorg],
        point1value,
        point2value,
        colorvalue,
        interiorvalue,
        rankvalue,
        pickupCount,
        OrgEditing[playerid] ?
            ("{38FF06}Organizacao criada") :
            ("{FFD900}Aguardando criacao"),
        OrgEditing[playerid] ?
            ("Atualizar organizacao") : ("Criar organizacao"));
    ShowPlayerDialog(playerid, DIALOG_ORG_CONFIG, DIALOG_STYLE_TABLIST_HEADERS,
        title, string, "Selecionar", "Cancelar");
    return 1;
}

stock OrgShowMain(playerid)
{
    new string[512];
    format(string, sizeof(string),
        "{38FF06}Criar Organizacao\n{00C2EC}Visualizar Organizacoes\n{FFD900}Editar Organizacao\n{FF0000}Fechar");
    ShowPlayerDialog(playerid, DIALOG_CREATE_ORG, DIALOG_STYLE_LIST,
        "{F97804}GERENCIAR ORGANIZACOES", string, "{38FF06}Selecionar", "{FF0000}Cancelar");
    return 1;
}

stock OrgShowOrgList(playerid)
{
    if(TotalOrgs <= 0)
    {
        SendClientMessage(playerid, 0xFFCC00FF,
            "Ainda nao existem organizacoes criadas.");
        return 0;
    }

    OrgOrganizationListBuffer[0] = '\0';
    format(OrgOrganizationListBuffer, sizeof(OrgOrganizationListBuffer),
        "{F97804}ID\t{F97804}NOME DA ORG\t{F97804}REGIAO\n");
    for(new i = 0; i < TotalOrgs; i++)
    {
        new row[128], colorhex[7];
        OrgColorToHex((OrgData[i][orgcolor] >>> 8) & 0xFFFFFF,
            colorhex, sizeof(colorhex), 6);
        format(row, sizeof(row), "{FFFFFF}%d\t{%s}%s\t{FFFFFF}%s\n",
            OrgData[i][idorg], colorhex, OrgData[i][nameorg],
            OrgData[i][regiaoorg]);
        strcat(OrgOrganizationListBuffer, row,
            sizeof(OrgOrganizationListBuffer));
    }
    ShowPlayerDialog(playerid, DIALOG_ORG_VIEW, DIALOG_STYLE_TABLIST_HEADERS,
        "{F97804}ORGANIZACOES CRIADAS", OrgOrganizationListBuffer,
        "Fechar", "Fechar");
    return 1;
}

stock OrgShowEditList(playerid)
{
    if(TotalOrgs <= 0)
        return SendClientMessage(playerid, 0xFF0000FF,
            "Ainda nao existem organizacoes criadas para editar.");

    OrgOrganizationListBuffer[0] = '\0';
    for(new i = 0; i < TotalOrgs; i++)
    {
        new row[96], colorhex[7];
        OrgColorToHex((OrgData[i][orgcolor] >>> 8) & 0xFFFFFF,
            colorhex, sizeof(colorhex), 6);
        format(row, sizeof(row), "{%s}%s (ID %d)\n",
            colorhex, OrgData[i][nameorg], OrgData[i][idorg]);
        strcat(OrgOrganizationListBuffer, row,
            sizeof(OrgOrganizationListBuffer));
    }
    ShowPlayerDialog(playerid, DIALOG_ORG_EDIT, DIALOG_STYLE_LIST,
        "{F97804}EDITAR ORGANIZACAO", OrgOrganizationListBuffer,
        "Editar", "Voltar");
    return 1;
}

stock OrgIsValidOrg(org)
{
    return OrgDatabaseReady && org >= 0 && org < TotalOrgs;
}

stock OrgIsMember(playerid, org)
{
    if(!IsPlayerConnected(playerid) || !OrgIsValidOrg(org))
        return 0;
    return PlayerOrgID[playerid] == org;
}

stock OrgIsAdmin(playerid)
{
    return playerid >= 0 && playerid < MAX_PLAYERS &&
        IsPlayerConnected(playerid) && Player[playerid][DB_ADMIN] > 0;
}

stock OrgIsHighAdmin(playerid)
{
    return playerid >= 0 && playerid < MAX_PLAYERS &&
        IsPlayerConnected(playerid) &&
        (Player[playerid][DB_ADMIN] == NIVEL_MAXIMO_ADMIN ||
         Player[playerid][DB_ADMIN] == NIVEL_ALTO_ADMIN);
}

stock OrgGetMapIconName(iconid, output[], len)
{
    for(new i = 0; i < sizeof(OrgMapIconOptions); i++)
    {
        if(OrgMapIconOptions[i][org_map_icon_id] == iconid)
        {
            format(output, len, "%s", OrgMapIconOptions[i][org_map_icon_name]);
            return 1;
        }
    }
    format(output, len, "Icone desconhecido");
    return 0;
}

stock OrgClearPlayerMapIcons(playerid)
{
    if(!IsPlayerConnected(playerid))
        return 0;
    for(new slot = 0; slot < MAX_ORG_MAP_ICONS; slot++)
        RemovePlayerMapIcon(playerid, ORG_MAP_ICON_BASE_ID + slot);
    return 1;
}

stock OrgRefreshPlayerMapIcons(playerid)
{
    OrgClearPlayerMapIcons(playerid);
    if(!IsPlayerConnected(playerid) || !OrgDatabaseReady)
        return 0;

    // SA-MP/open.mp provides one hundred player map icon slots.
    new iconSlot = 0;
    for(new orgIndex = 0; orgIndex < TotalOrgs &&
        iconSlot < MAX_ORG_MAP_ICONS; orgIndex++)
    {
        for(new slot = 0; slot < OrgPickupCount[orgIndex] &&
            iconSlot < MAX_ORG_MAP_ICONS; slot++)
        {
            if(!OrgPickup[orgIndex][slot][pickupactive] ||
               OrgPickup[orgIndex][slot][pickuptype] != ORG_PICKUP_ICON)
                continue;
            SetPlayerMapIcon(playerid, ORG_MAP_ICON_BASE_ID + iconSlot,
                OrgPickup[orgIndex][slot][pickuppos][0],
                OrgPickup[orgIndex][slot][pickuppos][1],
                OrgPickup[orgIndex][slot][pickuppos][2],
                OrgPickup[orgIndex][slot][pickupmodel], 0, MAPICON_GLOBAL);
            iconSlot++;
        }
    }
    return 1;
}

stock OrgRefreshOrgMapIcons(org)
{
    if(!OrgIsValidOrg(org))
        return 0;

    foreach(new playerid : Player)
    OrgRefreshPlayerMapIcons(playerid);
    return 1;
}

#include "../include/OrgVaultMembers.inc"

stock OrgIsLeader(playerid, org)
{
    return OrgIsMember(playerid, org) &&
           PlayerOrgRank[playerid] == 0 &&
           OrgLeaderAccount[org] == Player[playerid][DB_ID];
}

stock OrgCanManageCoffers(playerid, org)
{
    return OrgIsValidOrg(org) &&
        (OrgIsLeader(playerid, org) || OrgIsAdmin(playerid));
}

stock OrgCanManageMember(playerid, org)
{
    if(!OrgIsMember(playerid, org))
        return 0;
    return OrgIsLeader(playerid, org) || PlayerOrgRank[playerid] == 1;
}

stock OrgGetRankName(org, rank, output[], len = sizeof(output))
{
    if(!OrgIsValidOrg(org) || rank < 0 || rank >= OrgRankCount[org])
    {
        format(output, len, "Sem cargo");
        return 0;
    }
    format(output, len, "%s", OrgRankName[org][rank]);
    return 1;
}

stock OrgApplyRankSkin(playerid, org, rank)
{
    if(!OrgIsMember(playerid, org) || rank < 0 || rank >= OrgRankCount[org])
        return 0;
    new memberSlot = OrgVaultFindMemberSlot(org, Player[playerid][DB_ID]);
    if(memberSlot == -1)
        return 0;
    if(OrgMemberRank[org][memberSlot] != rank)
    {
        new query[192];
        mysql_format(ConnectSql, query, sizeof(query),
            "UPDATE organization_members SET rank_id = %d WHERE org_id = %d AND player_id = %d LIMIT 1",
            rank, OrgData[org][idorg], Player[playerid][DB_ID]);
        if(!OrgDatabaseExec(query))
            return 0;
    }
    PlayerOrgRank[playerid] = rank;
    OrgMemberRank[org][memberSlot] = rank;
    SetPlayerSkin(playerid, OrgRankSkin[org][rank]);
    return 1;
}

stock OrgFindVehicleOwner(vehicleid)
{
    for(new org = 0; org < TotalOrgs; org++)
    {
        for(new slot = 0; slot < OrgVehicleCount[org]; slot++)
        {
            if(OrgVehicle[org][slot][org_vehicle_id] == vehicleid)
                return org;
        }
    }
    return -1;
}

stock OrgEnforceVehicleAccess(playerid, PLAYER_STATE:newstate)
{
    if(newstate != PLAYER_STATE_DRIVER &&
       newstate != PLAYER_STATE_PASSENGER)
        return 1;

    new vehicleid = GetPlayerVehicleID(playerid);
    new org = OrgFindVehicleOwner(vehicleid);
    if(org != -1 && PlayerOrgID[playerid] != org)
    {
        RemovePlayerFromVehicle(playerid);
        SendClientMessage(playerid, 0xFF0000FF,
            "Voce nao pertence a esta organizacao e foi retirado do veiculo.");
    }
    return 1;
}

stock OrgTeleportToHQEntry(playerid, org)
{
    if(!IsPlayerConnected(playerid) || !OrgIsValidOrg(org) ||
       !OrgData[org][hqok])
        return 0;

    if(IsPlayerInAnyVehicle(playerid))
        RemovePlayerFromVehicle(playerid);
    SetPlayerInterior(playerid, OrgData[org][hq_entry_interior]);
    SetPlayerVirtualWorld(playerid, OrgData[org][hq_entry_virtualworld]);
    SetPlayerPos(playerid, OrgData[org][hq_entryx],
        OrgData[org][hq_entryy], OrgData[org][hq_entryz]);
    SetPlayerFacingAngle(playerid, OrgData[org][hq_entrya]);
    return 1;
}

stock OrgRestoreSavedPlayerLocation(playerid)
{
    if(!IsPlayerConnected(playerid)) return 0;
    SetPlayerInterior(playerid, Player[playerid][DB_Interior]);
    SetPlayerVirtualWorld(playerid, Player[playerid][DB_VirtualWorld]);
    SetPlayerPos(playerid, Player[playerid][DB_PosX], Player[playerid][DB_PosY],
        Player[playerid][DB_PosZ]);
    SetPlayerFacingAngle(playerid, Player[playerid][DB_PosA]);
    SetCameraBehindPlayer(playerid);
    return 1;
}

stock OrgShowLoginSpawnChoice(playerid)
{
    if(!IsPlayerConnected(playerid) || !Player[playerid][Logado])
        return 0;
    if(!OrgDatabaseReady)
    {
        OrgSpawnChoicePending[playerid] = true;
        return 1;
    }

    if(!OrgIsMember(playerid, PlayerOrgID[playerid]))
    {
        OrgSpawnChoicePending[playerid] = false;
        return 1;
    }

    OrgSpawnChoicePending[playerid] = false;
    ShowPlayerDialog(playerid, DIALOG_ORG_SPAWN_CHOICE, DIALOG_STYLE_LIST,
        "{F97804}LOCAL DE ENTRADA",
        "{FFFFFF}1 - Ir para o interior da HQ\n{FFFFFF}2 - Manter-se no local atual\n{FFFFFF}3 - Ir para o centro da GangZone da organizacao",
        "Selecionar", "Manter");
    return 1;
}

stock OrgApplyLoginSpawnChoice(playerid, choice)
{
    if(!IsPlayerConnected(playerid) || !Player[playerid][Logado]) return 0;
    new org = PlayerOrgID[playerid];
    if(!OrgIsMember(playerid, org))
        return OrgRestoreSavedPlayerLocation(playerid);

    switch(choice)
    {
        case 0:
        {
            if(!OrgData[org][hqok])
            {
                SendClientMessage(playerid, 0xFFCC00FF,
                    "O interior da HQ ainda nao esta configurado; sua posicao salva foi mantida.");
                return OrgRestoreSavedPlayerLocation(playerid);
            }
            SetPlayerInterior(playerid, OrgData[org][hq_interior]);
            SetPlayerVirtualWorld(playerid, OrgData[org][hq_virtualworld]);
            SetPlayerPos(playerid, OrgData[org][hq_exitx],
                OrgData[org][hq_exity], OrgData[org][hq_exitz]);
            SetPlayerFacingAngle(playerid, OrgData[org][hq_exita]);
            SetCameraBehindPlayer(playerid);
            return 1;
        }
        case 1:
            return OrgRestoreSavedPlayerLocation(playerid);
        case 2:
        {
            if(!OrgData[org][areaok])
            {
                SendClientMessage(playerid, 0xFFCC00FF,
                    "A GangZone desta organizacao nao esta configurada; sua posicao salva foi mantida.");
                return OrgRestoreSavedPlayerLocation(playerid);
            }
            new Float:x = (OrgData[org][minx] + OrgData[org][maxx]) / 2.0;
            new Float:y = (OrgData[org][miny] + OrgData[org][maxy]) / 2.0;
            SetPlayerInterior(playerid, 0);
            SetPlayerVirtualWorld(playerid, 0);
            if(!SetPlayerPosFindZ(playerid, x, y, 300.0))
                SetPlayerPos(playerid, x, y, 15.0);
            SetPlayerFacingAngle(playerid, 0.0);
            SetCameraBehindPlayer(playerid);
            return 1;
        }
    }
    return OrgRestoreSavedPlayerLocation(playerid);
}

stock OrgRemoveMember(playerid)
{
    if(!IsPlayerConnected(playerid) || PlayerOrgID[playerid] == -1)
        return 0;
    new org = PlayerOrgID[playerid];
    if(!OrgVaultRemoveMember(playerid, org))
        return 0;
    if(OrgLeaderAccount[org] == Player[playerid][DB_ID])
    {
        OrgLeader[org] = -1;
        OrgLeaderAccount[org] = -1;
    }
    OrgClearPlayerMapIcons(playerid);
    if(IsPlayerInAnyVehicle(playerid) &&
       OrgFindVehicleOwner(GetPlayerVehicleID(playerid)) == org)
        RemovePlayerFromVehicle(playerid);
    PlayerOrgID[playerid] = -1;
    PlayerOrgRank[playerid] = -1;
    ResetPlayerWeapons(playerid);
    SetPlayerSkin(playerid, ORG_CIVIL_SKIN);
    Player[playerid][DB_SKIN] = ORG_CIVIL_SKIN;
    PlayerOriginalSkin[playerid] = -1;
    OrgInvite[playerid] = -1;
    OrgInviteFrom[playerid] = -1;
    return 1;
}

stock OrgShowInfo(playerid, org)
{
    if(!OrgIsValidOrg(org) ||
       (!OrgIsMember(playerid, org) && !OrgIsAdmin(playerid)))
        return 0;
    new string[1024];
    new line[128];
    new rankname[32];
    new colorname[32];
    if(OrgIsMember(playerid, org))
        OrgGetRankName(org, PlayerOrgRank[playerid], rankname, sizeof(rankname));
    else
        format(rankname, sizeof(rankname), "Administrador");
    OrgGetColorName(OrgData[org][orgcolor], colorname, sizeof(colorname));

    format(string, sizeof(string), "{F97804}Campo\t{F97804}Informacao\n");
    format(line, sizeof(line), "{FFFFFF}Nome\t%s\n",
        OrgData[org][nameorg]);
    strcat(string, line, sizeof(string));
    format(line, sizeof(line), "{FFFFFF}ID\t%d\n", OrgData[org][idorg]);
    strcat(string, line, sizeof(string));
    format(line, sizeof(line), "{FFFFFF}Nivel necessario\t%d\n",
        OrgData[org][nivelorg]);
    strcat(string, line, sizeof(string));
    format(line, sizeof(line), "{FFFFFF}Cofre\tR$ %.0f\n",
        OrgData[org][safeorg]);
    strcat(string, line, sizeof(string));
    format(line, sizeof(line), "{FFFFFF}Cor\t%s\n", colorname);
    strcat(string, line, sizeof(string));
    format(line, sizeof(line), "{FFFFFF}Regiao\t%s\n",
        OrgData[org][regiaoorg]);
    strcat(string, line, sizeof(string));
    format(line, sizeof(line), "{FFFFFF}Seu cargo\t%s", rankname);
    strcat(string, line, sizeof(string));
    ShowPlayerDialog(playerid, DIALOG_ORG_INFO, DIALOG_STYLE_TABLIST_HEADERS,
        "{F97804}INFORMACOES DA ORGANIZACAO", string, "Fechar", "Voltar");
    OrgSelected[playerid] = org;
    return 1;
}

stock OrgPlayerWeaponAmmo(playerid, itemid, &ammo)
{
    for(new slot = 0; slot < 13; slot++)
    {
        new t_WEAPON:weaponid, currentammo;
        GetPlayerWeaponData(playerid, t_WEAPON_SLOT:slot, weaponid, currentammo);
        if(weaponid == t_WEAPON:itemid)
        {
            ammo = currentammo;
            return 1;
        }
    }
    ammo = 0;
    return 0;
}

#include "../include/OrgVaultStorage.inc"

stock OrgShowCofferList(playerid, org)
{
    if(!OrgIsValidOrg(org) ||
       (!OrgIsMember(playerid, org) && !OrgIsAdmin(playerid)) ||
       !OrgCofferEnabled[org])
        return 0;
    new string[2048] = "{F97804}Cofre\t{F97804}Tipo\n";
    new count = 0;
    for(new i = 0; i < OrgCofferCount[org]; i++)
    {
        if(OrgCofferHasPermission(playerid, org, i))
        {
            new type[24];
            OrgCofferGetTypeName(OrgCofferType[org][i], type,
                sizeof(type));
            format(string, sizeof(string), "%s%s\t%s\n", string,
                OrgCofferName[org][i], type);
            count++;
        }
    }
    if(count == 0)
        format(string, sizeof(string), "Voce nao possui acesso a nenhum cofre.");
    OrgSelected[playerid] = org;
    OrgCofferPage[playerid] = 0;
    ShowPlayerDialog(playerid, DIALOG_ORG_COFFER_LIST, DIALOG_STYLE_TABLIST_HEADERS,
        "{F97804}COFRES DA ORGANIZACAO", string, "Abrir", "Fechar");
    return 1;
}

stock OrgCofferGetTypeName(type, output[], len)
{
    switch(type)
    {
        case ORG_COFFER_LEADERS: format(output, len, "Lideres");
        case ORG_COFFER_MEMBERS: format(output, len, "Membros");
        case ORG_COFFER_MANAGERS: format(output, len, "Gerentes");
        case ORG_COFFER_PRIVATE: format(output, len, "Particular");
        default: format(output, len, "Personalizado");
    }
    return 1;
}

stock OrgShowCofferConfig(playerid)
{
    new org = OrgSelected[playerid];
    if(!OrgIsValidOrg(org) || !OrgCanManageCoffers(playerid, org))
        return SendClientMessage(playerid, 0xFF0000FF,
            "Somente o lider ou um administrador pode configurar os cofres.");
    new string[192];
    format(string, sizeof(string),
        "{FFFFFF}Cofres: %s\n{FFFFFF}Criar novo cofre\n{FFFFFF}Editar cofres",
        OrgCofferEnabled[org] ? ("Ativados") : ("Desativados"));
    ShowPlayerDialog(playerid, DIALOG_ORG_COFFER_CONFIG, DIALOG_STYLE_LIST,
        "{F97804}CONFIGURAR COFRES", string, "Selecionar", "Fechar");
    return 1;
}

stock OrgShowCofferOrgList(playerid)
{
    if(!OrgIsAdmin(playerid))
        return SendClientMessage(playerid, 0xFF0000FF,
            "Somente administradores podem selecionar cofres de outras organizacoes.");
    if(TotalOrgs <= 0)
        return SendClientMessage(playerid, 0xFFCC00FF,
            "Ainda nao existem organizacoes configuradas.");

    new string[2048] = "{F97804}ID\t{F97804}Organizacao\n";
    for(new org = 0; org < TotalOrgs; org++)
    {
        format(string, sizeof(string), "%s%d\t%s\n", string,
            OrgData[org][idorg], OrgData[org][nameorg]);
    }
    ShowPlayerDialog(playerid, DIALOG_ORG_COFFER_ORG_LIST,
        DIALOG_STYLE_TABLIST_HEADERS, "{F97804}SELECIONAR ORGANIZACAO",
        string, "Abrir", "Cancelar");
    return 1;
}

stock OrgShowCofferEditList(playerid, org)
{
    if(!OrgCanManageCoffers(playerid, org))
        return SendClientMessage(playerid, 0xFF0000FF,
            "Somente o lider ou um administrador pode configurar os cofres.");
    if(OrgCofferCount[org] == 0)
    {
        SendClientMessage(playerid, 0xFFCC00FF,
            "Esta organizacao ainda nao possui cofres.");
        return OrgShowCofferConfig(playerid);
    }

    new string[2048] = "{F97804}Cofre\t{F97804}Categoria\n";
    for(new coffer = 0; coffer < OrgCofferCount[org]; coffer++)
    {
        new type[24];
        OrgCofferGetTypeName(OrgCofferType[org][coffer], type,
            sizeof(type));
        format(string, sizeof(string), "%s%s\t%s\n", string,
            OrgCofferName[org][coffer], type);
    }
    OrgSelected[playerid] = org;
    ShowPlayerDialog(playerid, DIALOG_ORG_COFFER_EDIT_LIST,
        DIALOG_STYLE_TABLIST_HEADERS, "{F97804}EDITAR COFRES",
        string, "Editar", "Voltar");
    return 1;
}

stock OrgShowCofferEditMenu(playerid, org, coffer)
{
    if(!OrgCanManageCoffers(playerid, org) || coffer < 0 ||
       coffer >= OrgCofferCount[org])
        return SendClientMessage(playerid, 0xFF0000FF,
            "Cofre invalido ou sem permissao.");
    OrgSelected[playerid] = org;
    OrgCofferSelected[playerid] = coffer;
    OrgCofferSelectionRevision[playerid] = OrgCofferRevision[org];
    ShowPlayerDialog(playerid, DIALOG_ORG_COFFER_EDIT, DIALOG_STYLE_LIST,
        "{F97804}EDITAR COFRE",
        "{FFFFFF}Editar nome\n{FFFFFF}Editar categoria\n{FFFFFF}Editar acessos\n{FF3333}Excluir cofre",
        "Selecionar", "Voltar");
    return 1;
}

stock OrgDeleteCoffer(org, coffer)
{
    if(org < 0 || org >= TotalOrgs || coffer < 0 ||
       coffer >= OrgCofferCount[org])
        return 0;
    if(!OrgPersistCofferDeletion(org, coffer))
        return 0;

    for(new destination = coffer; destination < OrgCofferCount[org] - 1;
        destination++)
    {
        new source = destination + 1;
        OrgCofferType[org][destination] = OrgCofferType[org][source];
        format(OrgCofferName[org][destination], 32, "%s",
            OrgCofferName[org][source]);
        for(new slot = 0; slot < MAX_COFFER_SLOTS; slot++)
        {
            OrgCofferSlotItem[org][destination][slot] =
                OrgCofferSlotItem[org][source][slot];
            OrgCofferSlotQuantity[org][destination][slot] =
                OrgCofferSlotQuantity[org][source][slot];
        }
        for(new member = 0; member < MAX_ORG_MEMBERS; member++)
            OrgCofferPermission[org][destination][member] =
                OrgCofferPermission[org][source][member];
    }

    new last = OrgCofferCount[org] - 1;
    OrgCofferType[org][last] = 0;
    OrgCofferName[org][last][0] = '\0';
    for(new slot = 0; slot < MAX_COFFER_SLOTS; slot++)
    {
        OrgCofferSlotItem[org][last][slot] = 0;
        OrgCofferSlotQuantity[org][last][slot] = 0;
    }
    for(new member = 0; member < MAX_ORG_MEMBERS; member++)
        OrgCofferPermission[org][last][member] = false;
    OrgCofferCount[org]--;
    OrgCofferRevision[org]++;
    return 1;
}

stock OrgShowCofferPermissions(playerid, org, coffer)
{
    if(!OrgCanManageCoffers(playerid, org) || coffer < 0 ||
       coffer >= OrgCofferCount[org])
        return SendClientMessage(playerid, 0xFF0000FF,
            "Cofre invalido ou sem permissao.");

    new totalPages = (OrgMemberCount[org] + MAX_COFFER_PAGE_SIZE - 1) /
        MAX_COFFER_PAGE_SIZE;
    if(totalPages < 1)
        totalPages = 1;
    if(OrgCofferMemberPage[playerid] < 0)
        OrgCofferMemberPage[playerid] = 0;
    if(OrgCofferMemberPage[playerid] >= totalPages)
        OrgCofferMemberPage[playerid] = totalPages - 1;

    new string[4096], colorhex[7];
    OrgColorToHex((OrgData[org][orgcolor] >>> 8) & 0xFFFFFF,
        colorhex, sizeof(colorhex), 6);
    format(string, sizeof(string),
        "{F97804}ID\t{F97804}NOME_MEMBRO\t{F97804}ACESSO\n");
    new start = OrgCofferMemberPage[playerid] * MAX_COFFER_PAGE_SIZE;
    new finish = start + MAX_COFFER_PAGE_SIZE;
    if(finish > OrgMemberCount[org])
        finish = OrgMemberCount[org];

    if(OrgCofferMemberPage[playerid] > 0)
        strcat(string, "{FFFFFF}<<< Anterior\t\t\n",
            sizeof(string));
    for(new ordinal = start; ordinal < finish; ordinal++)
    {
        new memberSlot = OrgVaultMemberSlotByOrdinal(org, ordinal);
        if(memberSlot == -1)
            continue;
        format(string, sizeof(string), "%s{%s}%02d\t{FFFFFF}%s\t%s%s\n",
            string, colorhex, OrgMemberAccount[org][memberSlot],
            OrgMemberName[org][memberSlot],
            OrgCofferPermission[org][coffer][memberSlot] ?
                ("{66FF66}") : ("{FF3333}"),
            OrgCofferPermission[org][coffer][memberSlot] ?
                ("Acesso") : ("Acesso Negado"));
    }
    if(finish < OrgMemberCount[org])
        strcat(string, "{FFFFFF}Proxima >>>\t\t\n",
            sizeof(string));

    OrgSelected[playerid] = org;
    OrgCofferSelected[playerid] = coffer;
    ShowPlayerDialog(playerid, DIALOG_ORG_COFFER_PERMISSIONS,
        DIALOG_STYLE_TABLIST_HEADERS, "{F97804}ACESSOS DO COFRE",
        string, "Alternar", "Voltar");
    return 1;
}

stock OrgShowCofferSlots(playerid, org, coffer)
{
    if(!OrgCofferSelectionIsCurrent(playerid, org) ||
       !OrgCofferHasPermission(playerid, org, coffer))
        return SendClientMessage(playerid, 0xFF0000FF, "Voce nao possui permissao para acessar este cofre.");
    if(OrgCofferPage[playerid] < 0) OrgCofferPage[playerid] = 0;
    if(OrgCofferPage[playerid] >= MAX_ORG_COFFER_PAGES)
        OrgCofferPage[playerid] = MAX_ORG_COFFER_PAGES - 1;

    new string[4096];
    format(string, sizeof(string),
        "{F97804}Slot\t{F97804}Item\t{F97804}Quantidade\n<<<\n>>>\n");
    new start = OrgCofferPage[playerid] * MAX_COFFER_PAGE_SIZE;
    for(new i = 0; i < MAX_COFFER_PAGE_SIZE; i++)
    {
        new slot = start + i;
        new item = OrgCofferSlotItem[org][coffer][slot];
        new quantity = OrgCofferSlotQuantity[org][coffer][slot];
        if(item > 0 && quantity > 0)
        {
            new name[32], itemName[16], bool:isStackable;
            new bool:isTransferable, maxQuantity;
            if(!OrgVaultGetItemConfig(item, itemName, sizeof(itemName),
                name, sizeof(name), maxQuantity, isStackable,
                isTransferable))
                format(name, sizeof(name), "Item invalido");
            format(string, sizeof(string), "%sSlot %d\t%s\t%d\n",
                string, i + 1, name, quantity);
        }
        else
            format(string, sizeof(string), "%sSlot %d\tVazio\t0\n", string, i + 1);
    }
    OrgSelected[playerid] = org;
    OrgCofferSelected[playerid] = coffer;
    ShowPlayerDialog(playerid, DIALOG_ORG_COFFER_SLOT, DIALOG_STYLE_TABLIST_HEADERS,
        "{F97804}COFRE DA ORGANIZACAO", string, "Selecionar", "Fechar");
    return 1;
}

stock OrgShowRankList(playerid)
{
    new string[2048];
    format(string, sizeof(string), "{F97804}Cargo\t{F97804}Nome\t{F97804}Skin\n");
    for(new i = 0; i < OrgDraftRankCount[playerid]; i++)
    {
        new ranklabel[24];
        if(i == 0)
            format(ranklabel, sizeof(ranklabel), "%d - Lider", i + 1);
        else
            format(ranklabel, sizeof(ranklabel), "%d", i + 1);
        format(string, sizeof(string), "%s%s\t%s\t%d\n", string, ranklabel,
            strlen(OrgDraftRankName[playerid][i]) ? OrgDraftRankName[playerid][i] : "Nao definido",
            OrgDraftRankSkin[playerid][i]);
    }
    ShowPlayerDialog(playerid, DIALOG_ORG_RANK_LIST, DIALOG_STYLE_TABLIST_HEADERS,
        "{F97804}CARGOS (1 = LIDER)", string, "Editar", "Voltar");
    return 1;
}

stock OrgUpdateDraftGangZone(playerid)
{
    OrgDestroyDraftGangZone(playerid);
    if(!OrgDraft[playerid][areaok])
        return 0;

    OrgDraftGangZone[playerid] =
        GangZoneCreate(OrgDraft[playerid][minx], OrgDraft[playerid][miny],
                       OrgDraft[playerid][maxx], OrgDraft[playerid][maxy]);
    if(OrgDraftGangZone[playerid] == -1)
        return 0;

    GangZoneShowForPlayer(playerid, OrgDraftGangZone[playerid],
        OrgGangZoneDisplayColor(OrgDraft[playerid][orgcolor]));
    return 1;
}

stock OrgCommitDraftGangZone(playerid, orgindex)
{
    if(orgindex < 0 || orgindex >= MAX_ORGS)
        return 0;

    if(!OrgDraft[playerid][areaok])
    {
        OrgDestroyDraftGangZone(playerid);
        if(OrgData[orgindex][gangzoneid] != -1)
        {
            GangZoneHideForAll(OrgData[orgindex][gangzoneid]);
            GangZoneDestroy(OrgData[orgindex][gangzoneid]);
            OrgData[orgindex][gangzoneid] = -1;
        }
        return 1;
    }
    if(OrgDraftGangZone[playerid] == -1 &&
       !OrgUpdateDraftGangZone(playerid))
        return 0;

    if(OrgData[orgindex][gangzoneid] != -1 &&
       OrgData[orgindex][gangzoneid] != OrgDraftGangZone[playerid])
        GangZoneDestroy(OrgData[orgindex][gangzoneid]);

    OrgData[orgindex][gangzoneid] = OrgDraftGangZone[playerid];
    OrgDraftGangZone[playerid] = -1;
    GangZoneShowForAll(OrgData[orgindex][gangzoneid],
        OrgGangZoneDisplayColor(OrgDraft[playerid][orgcolor]));
    return 1;
}

static stock OrgColorToHex(value, output[], len, digits)
{
    if(len < digits + 1)
        return 0;

    static const hexchars[] = "0123456789ABCDEF";
    for(new i = digits - 1; i >= 0; i--)
    {
        output[i] = hexchars[value & 0xF];
        value >>>= 4;
    }
    output[digits] = '\0';
    return 1;
}

stock OrgShowColorOptions(playerid)
{
    new string[4096] = "{F97804}Cor\tCodigo\n";
    for(new i = 0; i < sizeof(OrgColorOptions); i++)
    {
        new color = OrgColorOptions[i][org_color_value];
        new rgbhex[7], colorhex[11], line[96];
        OrgColorToHex((color >>> 8) & 0xFFFFFF, rgbhex, sizeof(rgbhex), 6);
        OrgColorToHex(color, colorhex, sizeof(colorhex), 8);

        line[0] = '\0';
        strcat(line, "{", sizeof(line));
        strcat(line, rgbhex, sizeof(line));
        strcat(line, "} ", sizeof(line));
        strcat(line, OrgColorOptions[i][org_color_name], sizeof(line));
        strcat(line, "\t0x", sizeof(line));
        strcat(line, colorhex, sizeof(line));
        strcat(line, "\n", sizeof(line));
        strcat(string, line, sizeof(string));
    }

    ShowPlayerDialog(playerid, DIALOG_ORG_COLORS, DIALOG_STYLE_TABLIST_HEADERS,
        "{F97804}COR DA GANGZONE", string, "Selecionar", "Voltar");
    return 1;
}

stock OrgAddPickup(orgindex, type, model)
{
    if(orgindex < 0 || orgindex >= MAX_ORGS || OrgPickupCount[orgindex] >= MAX_ORG_PICKUPS)
        return -1;

    new slot = OrgPickupCount[orgindex]++;
    OrgPickup[orgindex][slot][pickupactive] = true;
    OrgPickup[orgindex][slot][pickuptype] = type;
    OrgPickup[orgindex][slot][pickupmodel] = model;
    OrgPickup[orgindex][slot][org_pickup_id] = -1;
    OrgPickup[orgindex][slot][org_pickup_label_id] = -1;
    OrgPickup[orgindex][slot][pickup_world] = 0;
    OrgPickup[orgindex][slot][pickup_interior] = 0;
    OrgPickup[orgindex][slot][pickup_item_count] = 0;
    if((type == ORG_PICKUP_WEAPON || type == ORG_PICKUP_VEHICLE) && model > 0)
    {
        OrgPickup[orgindex][slot][pickup_items][0] = model;
        OrgPickup[orgindex][slot][pickup_item_count] = 1;
    }
    return slot;
}

stock OrgSetPickupPosition(orgindex, slot, Float:x, Float:y, Float:z, Float:a,
    world, interior)
{
    if(orgindex < 0 || orgindex >= MAX_ORGS ||
       slot < 0 || slot >= OrgPickupCount[orgindex])
        return 0;

    OrgPickup[orgindex][slot][pickuppos][0] = x;
    OrgPickup[orgindex][slot][pickuppos][1] = y;
    OrgPickup[orgindex][slot][pickuppos][2] = z;
    OrgPickup[orgindex][slot][pickuppos][3] = a;
    OrgPickup[orgindex][slot][pickup_world] = world;
    OrgPickup[orgindex][slot][pickup_interior] = interior;
    return 1;
}

stock OrgAddPickupAt(orgindex, type, model, Float:x, Float:y, Float:z, Float:a,
    world, interior)
{
    new slot = OrgAddPickup(orgindex, type, model);
    if(slot == -1)
        return -1;

    OrgSetPickupPosition(orgindex, slot, x, y, z, a, world, interior);
    return slot;
}

stock OrgFindVehicleModel(orgindex, model)
{
    for(new i = 0; i < OrgVehicleCount[orgindex]; i++)
    {
        if(OrgVehicle[orgindex][i][org_vehicle_model] == model)
            return i;
    }
    return -1;
}

stock OrgGetVehicleColorId(orgColor)
{
    new rgb = (orgColor >>> 8) & 0xFFFFFF;
    new red = (rgb >>> 16) & 0xFF;
    new green = (rgb >>> 8) & 0xFF;
    new blue = rgb & 0xFF;
    new closestColor = OrgVehicleColorPalette[0][1];
    new closestDistance = 0x7FFFFFFF;

    for(new i = 0; i < sizeof(OrgVehicleColorPalette); i++)
    {
        new candidate = OrgVehicleColorPalette[i][0];
        new redDifference = red - ((candidate >>> 16) & 0xFF);
        new greenDifference = green - ((candidate >>> 8) & 0xFF);
        new blueDifference = blue - (candidate & 0xFF);
        new distance = redDifference * redDifference +
            greenDifference * greenDifference +
            blueDifference * blueDifference;
        if(distance < closestDistance)
        {
            closestDistance = distance;
            closestColor = OrgVehicleColorPalette[i][1];
        }
    }
    return closestColor;
}

function OrgWeaponPickupCooldownExpire(playerid)
{
    if(playerid < 0 || playerid >= MAX_PLAYERS)
        return 1;
    OrgWeaponPickupCooldownUntil[playerid] = 0;
    OrgWeaponPickupCooldownTimer[playerid] = 0;
    return 1;
}

stock OrgAddPendingPickupItem(playerid, itemid)
{
    new org = OrgEditing[playerid] ? OrgSelected[playerid] : TotalOrgs;
    new type = OrgPendingPickupType[playerid];
    if(org < 0 || org >= MAX_ORGS ||
       (type != ORG_PICKUP_WEAPON && type != ORG_PICKUP_VEHICLE))
        return 0;

    new slot = OrgPendingPickupSlot[playerid];
    if(slot < -1 || slot >= OrgPickupCount[org])
    {
        SendClientMessage(playerid, 0xFF0000FF,
            "O local pendente de pickup nao e mais valido.");
        return 0;
    }
    new itemCount = slot == -1 ? 0 :
        OrgPickup[org][slot][pickup_item_count];
    if(itemCount >= MAX_ORG_PICKUP_ITEMS)
    {
        SendClientMessage(playerid, 0xFF0000FF,
            "Este pickup atingiu o limite de itens configurados.");
        return 0;
    }

    if(slot != -1)
    {
        for(new i = 0; i < itemCount; i++)
        {
            if(OrgPickup[org][slot][pickup_items][i] == itemid)
            {
                SendClientMessage(playerid, 0xFFCC00FF,
                    "Este item ja esta configurado neste pickup.");
                return 0;
            }
        }
    }

    new vehicleIndex = -1;
    if(type == ORG_PICKUP_VEHICLE)
    {
        vehicleIndex = OrgFindVehicleModel(org, itemid);
        if(vehicleIndex == -1 && OrgVehicleCount[org] >= MAX_ORG_VEHICLES)
        {
            SendClientMessage(playerid, 0xFF0000FF,
                "Limite de veiculos da organizacao atingido.");
            return 0;
        }
    }

    if(slot == -1)
    {
        slot = OrgAddPickup(org, type, 0);
        if(slot == -1)
        {
            SendClientMessage(playerid, 0xFF0000FF,
                "Limite de locais de pickup da organizacao atingido.");
            return 0;
        }
        OrgSetPickupPosition(org, slot,
            OrgPendingPickupPos[playerid][0],
            OrgPendingPickupPos[playerid][1],
            OrgPendingPickupPos[playerid][2],
            OrgPendingPickupPos[playerid][3],
            OrgPendingPickupWorld[playerid],
            OrgPendingPickupInterior[playerid]);
        OrgPendingPickupSlot[playerid] = slot;
    }

    if(type == ORG_PICKUP_VEHICLE && vehicleIndex == -1)
    {
        vehicleIndex = OrgVehicleCount[org]++;
        OrgVehicle[org][vehicleIndex][org_vehicle_model] = itemid;
        OrgVehicle[org][vehicleIndex][org_vehicle_id] = INVALID_VEHICLE_ID;
        OrgVehicle[org][vehicleIndex][org_vehicle_active] = true;
        OrgVehicle[org][vehicleIndex][org_vehicle_in_use] = false;
    }

    OrgPickup[org][slot][pickup_items][itemCount] = itemid;
    OrgPickup[org][slot][pickup_item_count] = itemCount + 1;
    return 1;
}

stock OrgShowPickupItemConfig(playerid)
{
    new org = OrgEditing[playerid] ? OrgSelected[playerid] : TotalOrgs;
    new slot = OrgPendingPickupSlot[playerid];
    new string[2048];
    if(OrgPendingPickupType[playerid] == ORG_PICKUP_WEAPON)
        format(string, sizeof(string), "{F97804}Armas configuradas:\n");
    else
        format(string, sizeof(string), "{F97804}Veiculos configurados:\n");

    if(slot >= 0 && org >= 0 && org < MAX_ORGS &&
       slot < OrgPickupCount[org])
    {
        for(new i = 0; i < OrgPickup[org][slot][pickup_item_count]; i++)
        {
            new itemname[32];
            new itemid = OrgPickup[org][slot][pickup_items][i];
            if(OrgPendingPickupType[playerid] == ORG_PICKUP_WEAPON)
            {
                if(itemid == ORG_PICKUP_ITEM_HEALTH_ARMOUR)
                    format(itemname, sizeof(itemname), "Colete e vida");
                else
                    GetWeaponName(t_WEAPON:itemid, itemname, sizeof(itemname));
            }
            else
                GetVehicleName(itemid, itemname, sizeof(itemname));
            format(string, sizeof(string), "%s- %s\n", string, itemname);
        }
    }
    else
        strcat(string, "Nenhum item adicionado.\n", sizeof(string));

    strcat(string, "\nAdicione mais itens ou conclua este local.", sizeof(string));
    ShowPlayerDialog(playerid, DIALOG_ORG_PICKUP_ITEMS, DIALOG_STYLE_MSGBOX,
        "{F97804}ITENS DO PICKUP", string, "Adicionar", "Concluir");
    return 1;
}

stock OrgStartHQSetup(playerid)
{
    new org = OrgEditing[playerid] ? OrgSelected[playerid] : TotalOrgs;
    if(org < 0 || org >= MAX_ORGS)
        return SendClientMessage(playerid, 0xFF0000FF,
            "Organizacao invalida para configurar o HQ.");
    if(OrgSelectedInterior[playerid] < 0 ||
       OrgSelectedInterior[playerid] >= sizeof(OrgInteriors))
        return SendClientMessage(playerid, 0xFF0000FF,
            "Selecione primeiro o interior do HQ na configuracao.");

    new hasHQPickup = false;
    for(new i = 0; i < OrgPickupCount[org]; i++)
    {
        if(OrgPickup[org][i][pickupactive] &&
           OrgPickup[org][i][pickuptype] == ORG_PICKUP_HQ)
        {
            hasHQPickup = true;
            break;
        }
    }
    if(!hasHQPickup && OrgPickupCount[org] >= MAX_ORG_PICKUPS)
        return SendClientMessage(playerid, 0xFF0000FF,
            "Limite de pickups atingido. Remova um pickup antes de configurar o HQ.");

    OrgHPosition[playerid] = true;
    OrgHAction[playerid] = ORG_ACTION_HQ_ENTRY;
    SendClientMessage(playerid, 0xFFCC00FF,
        "Posicione-se na entrada externa do HQ e pressione H. O destino sera o interior selecionado.");
    return 1;
}

stock OrgGetPickupLabel(orgindex, slot, output[], len)
{
    if(orgindex < 0 || orgindex >= MAX_ORGS ||
       slot < 0 || slot >= OrgPickupCount[orgindex])
        return 0;

    new description[64];
    switch(OrgPickup[orgindex][slot][pickuptype])
    {
        case ORG_PICKUP_WEAPON:
            format(description, sizeof(description), "Armas: %d | Passe por cima",
                OrgPickup[orgindex][slot][pickup_item_count]);
        case ORG_PICKUP_VEHICLE:
            format(description, sizeof(description),
                "Veiculos: %d | Y: retirar / H: guardar",
                OrgPickup[orgindex][slot][pickup_item_count]);
        case ORG_PICKUP_HQ:
            format(description, sizeof(description), "Entrar/sair do HQ | Use F");
        case ORG_PICKUP_INFO:
            format(description, sizeof(description), "Informacoes da organizacao | Use Y");
        case ORG_PICKUP_ICON:
        {
            new iconName[32];
            OrgGetMapIconName(OrgPickup[orgindex][slot][pickupmodel],
                iconName, sizeof(iconName));
            format(description, sizeof(description), "Icone ID %d | %s",
                OrgPickup[orgindex][slot][pickupmodel], iconName);
        }
        default:
            format(description, sizeof(description), "Pickup da organizacao | Use Y");
    }

    new colorhex[7];
    OrgColorToHex((OrgData[orgindex][orgcolor] >>> 8) & 0xFFFFFF,
        colorhex, sizeof(colorhex), 6);
    format(output, len, "{FFFFFF}| {%s}%s{FFFFFF} |\n{FFD900}%s",
        colorhex, OrgData[orgindex][nameorg], description);
    return 1;
}

stock OrgShowMapIconOptions(playerid)
{
    new string[1024] = "{F97804}ID\t{F97804}Nome do icone\n";
    for(new i = 0; i < sizeof(OrgMapIconOptions); i++)
    {
        format(string, sizeof(string), "%s%d\t%s\n", string,
            OrgMapIconOptions[i][org_map_icon_id],
            OrgMapIconOptions[i][org_map_icon_name]);
    }
    ShowPlayerDialog(playerid, DIALOG_ORG_MAP_ICONS,
        DIALOG_STYLE_TABLIST_HEADERS, "{F97804}ICONE DO MAPA",
        string, "Selecionar", "Voltar");
    return 1;
}

stock OrgShowPickupManager(playerid)
{
    new org = OrgEditing[playerid] ? OrgSelected[playerid] : TotalOrgs;
    if(org < 0 || org >= MAX_ORGS)
        return 0;
    if(OrgEditing[playerid])
    {
        for(new member = 0; member < MAX_ORG_MEMBERS; member++)
        {
            if(OrgMemberAccount[org][member] > 0 &&
               OrgMemberRank[org][member] >= OrgDraftRankCount[playerid])
                return SendClientMessage(playerid, 0xFF0000FF,
                    "Reduza o cargo dos membros afetados antes de remover cargos da organizacao.");
        }
    }

    new string[1024];
    new pickupCounts[ORG_PICKUP_ICON + 1];
    for(new type = ORG_PICKUP_WEAPON; type <= ORG_PICKUP_ICON; type++)
        pickupCounts[type] = 0;

    for(new slot = 0; slot < OrgPickupCount[org]; slot++)
    {
        if(!OrgPickup[org][slot][pickupactive])
            continue;

        new type = OrgPickup[org][slot][pickuptype];
        if(type >= ORG_PICKUP_WEAPON && type <= ORG_PICKUP_ICON)
            pickupCounts[type]++;
    }

    format(string, sizeof(string),
        "{F97804}Acao\t{F97804}Estado\n\
{00C2EC}Adicionar pickup de arma\t%d configurados\n\
{FFD900}Adicionar pickup de veiculo\t%d configurados\n\
{FFD900}Definir entrada do HQ\t%s\n\
{B360FD}Definir INFO ORG\t%d configurados\n\
{00C2EC}Adicionar Icone de mapa\t%d configurados\n\
{F97804}Pontos configurados\tCoordenadas, interior e mundo",
        pickupCounts[ORG_PICKUP_WEAPON],
        pickupCounts[ORG_PICKUP_VEHICLE],
        OrgDraft[playerid][hqok] ?
            ("Configurado; pressione para alterar") :
            ("Selecione o interior; entrada pendente"),
        pickupCounts[ORG_PICKUP_INFO],
        pickupCounts[ORG_PICKUP_ICON]);

    ShowPlayerDialog(playerid, DIALOG_ORG_PICKUPS,
        DIALOG_STYLE_TABLIST_HEADERS, "{F97804}TIPO DE PICKUP", string,
        "{38FF06}Selecionar", "{FF0000}Voltar");
    return 1;
}

stock OrgCreatePickup(orgindex, slot)
{
    if(orgindex < 0 || orgindex >= MAX_ORGS ||
       slot < 0 || slot >= OrgPickupCount[orgindex] ||
       !OrgPickup[orgindex][slot][pickupactive])
        return 0;

    if(OrgPickup[orgindex][slot][org_pickup_id] != -1)
        DestroyDynamicPickup(OrgPickup[orgindex][slot][org_pickup_id]);
    if(OrgPickup[orgindex][slot][org_pickup_label_id] != -1)
        DestroyDynamic3DTextLabel(
            STREAMER_TAG_3D_TEXT_LABEL:OrgPickup[orgindex][slot][org_pickup_label_id]);

    if(OrgPickup[orgindex][slot][pickuptype] == ORG_PICKUP_ICON)
    {
        OrgPickup[orgindex][slot][org_pickup_id] = -1;
        OrgPickup[orgindex][slot][org_pickup_label_id] = -1;
        OrgRefreshOrgMapIcons(orgindex);
        return 1;
    }

    new model = OrgPickup[orgindex][slot][pickupmodel];
    if(OrgPickup[orgindex][slot][pickuptype] == ORG_PICKUP_WEAPON)
        model = 1575;
    else if(OrgPickup[orgindex][slot][pickuptype] == ORG_PICKUP_HQ)
        model = 1272;
    else if(OrgPickup[orgindex][slot][pickuptype] == ORG_PICKUP_VEHICLE)
        model = 1239;
    else if(OrgPickup[orgindex][slot][pickuptype] == ORG_PICKUP_INFO)
        model = 1239;

    OrgPickup[orgindex][slot][org_pickup_id] =
        CreateDynamicPickup(model, 1,
            OrgPickup[orgindex][slot][pickuppos][0],
            OrgPickup[orgindex][slot][pickuppos][1],
            OrgPickup[orgindex][slot][pickuppos][2],
            OrgPickup[orgindex][slot][pickup_world],
            OrgPickup[orgindex][slot][pickup_interior], -1, 30.0, -1);

    new label[160];
    OrgGetPickupLabel(orgindex, slot, label, sizeof(label));
    OrgPickup[orgindex][slot][org_pickup_label_id] =
        _:CreateDynamic3DTextLabel(label, 0xFFFFFFFF,
            OrgPickup[orgindex][slot][pickuppos][0],
            OrgPickup[orgindex][slot][pickuppos][1],
            OrgPickup[orgindex][slot][pickuppos][2] + 0.6,
            15.0, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 0,
            OrgPickup[orgindex][slot][pickup_world],
            OrgPickup[orgindex][slot][pickup_interior], -1);
    new bool:created = OrgPickup[orgindex][slot][org_pickup_id] != -1 &&
        OrgPickup[orgindex][slot][org_pickup_label_id] != -1;
    OrgRefreshOrgMapIcons(orgindex);
    return created;
}

stock OrgFreeVehicle(vehicleid)
{
    for(new org = 0; org < TotalOrgs; org++)
    {
        for(new slot = 0; slot < OrgVehicleCount[org]; slot++)
        {
            if(OrgVehicle[org][slot][org_vehicle_id] == vehicleid)
            {
                if(IsValidVehicle(vehicleid))
                    DestroyVehicle(vehicleid);
                OrgVehicle[org][slot][org_vehicle_id] = INVALID_VEHICLE_ID;
                OrgVehicle[org][slot][org_vehicle_in_use] = false;
                return org;
            }
        }
    }
    return -1;
}

stock OrgShowVehicleMenu(playerid, orgindex, pickupslot)
{
    if(orgindex < 0 || orgindex >= TotalOrgs ||
       pickupslot < 0 || pickupslot >= OrgPickupCount[orgindex] ||
       OrgPickup[orgindex][pickupslot][pickuptype] != ORG_PICKUP_VEHICLE)
        return 0;

    new string[2048];
    format(string, sizeof(string), "{F97804}Veiculo\t{F97804}Status\n");
    for(new i = 0; i < OrgPickup[orgindex][pickupslot][pickup_item_count]; i++)
    {
        new vehicleName[32], status[32];
        new model = OrgPickup[orgindex][pickupslot][pickup_items][i];
        GetVehicleName(model, vehicleName, sizeof(vehicleName));
        new vehicleindex = OrgFindVehicleModel(orgindex, model);
        if(vehicleindex == -1)
            format(status, sizeof(status), "{FF0000}Indisponivel");
        else if(OrgVehicle[orgindex][vehicleindex][org_vehicle_in_use])
            format(status, sizeof(status), "{FF0000}Em uso");
        else
            format(status, sizeof(status), "{38FF06}Disponivel");
        format(string, sizeof(string), "%s%s\t%s\n", string, vehicleName,
            status);
    }
    ShowPlayerDialog(playerid, DIALOG_ORG_VEHICLE_MENU, DIALOG_STYLE_TABLIST_HEADERS,
        "{F97804}VEICULOS DESTE PICKUP", string, "Usar", "Fechar");
    OrgSelected[playerid] = orgindex;
    OrgVehicleMenuPickupSlot[playerid] = pickupslot;
    return 1;
}

function OrgRetryEnterOrganizationVehicle(playerid, vehicleid, attempt)
{
    if(playerid < 0 || playerid >= MAX_PLAYERS ||
       !IsPlayerConnected(playerid) || !IsValidVehicle(vehicleid))
        return 1;
    if(GetPlayerVehicleID(playerid) == vehicleid)
    {
        SetCameraBehindPlayer(playerid);
        return 1;
    }

    new Float:x, Float:y, Float:z;
    GetVehiclePos(vehicleid, x, y, z);
    if(GetPlayerState(playerid) != PLAYER_STATE_ONFOOT ||
       !IsPlayerInRangeOfPoint(playerid, 10.0, x, y, z))
    {
        OrgFreeVehicle(vehicleid);
        return 1;
    }

    if(PutPlayerInVehicle(playerid, vehicleid, 0))
    {
        SetCameraBehindPlayer(playerid);
        return 1;
    }

    if(attempt < 5)
    {
        SetTimerEx("OrgRetryEnterOrganizationVehicle", 250, false, "iii",
            playerid, vehicleid, attempt + 1);
        return 1;
    }

    OrgFreeVehicle(vehicleid);
    SendClientMessage(playerid, 0xFF0000FF,
        "Nao foi possivel coloca-lo no banco do motorista. O veiculo foi liberado.");
    return 1;
}

stock OrgTryStoreVehicleAtPickup(playerid)
{
    if(!IsPlayerConnected(playerid) ||
       GetPlayerState(playerid) != PLAYER_STATE_DRIVER)
        return 0;

    new org = PlayerOrgID[playerid];
    if(!OrgIsValidOrg(org) || !OrgIsMember(playerid, org))
        return 0;

    new vehicleid = GetPlayerVehicleID(playerid);
    if(!IsValidVehicle(vehicleid))
        return 0;

    new bool:isOrganizationVehicle = false;
    for(new i = 0; i < OrgVehicleCount[org]; i++)
    {
        if(OrgVehicle[org][i][org_vehicle_id] == vehicleid)
        {
            isOrganizationVehicle = true;
            break;
        }
    }
    if(!isOrganizationVehicle)
        return 0;

    for(new slot = 0; slot < OrgPickupCount[org]; slot++)
    {
        if(!OrgPickup[org][slot][pickupactive] ||
           OrgPickup[org][slot][pickuptype] != ORG_PICKUP_VEHICLE ||
           GetPlayerVirtualWorld(playerid) !=
               OrgPickup[org][slot][pickup_world] ||
           GetPlayerInterior(playerid) !=
               OrgPickup[org][slot][pickup_interior] ||
           !IsPlayerInRangeOfPoint(playerid, 5.0,
               OrgPickup[org][slot][pickuppos][0],
               OrgPickup[org][slot][pickuppos][1],
               OrgPickup[org][slot][pickuppos][2]))
            continue;

        RemovePlayerFromVehicle(playerid);
        if(OrgFreeVehicle(vehicleid) == org)
        {
            SendClientMessage(playerid, 0x33AA33FF,
                "Veiculo guardado. Ele esta disponivel para os membros da organizacao.");
            return 1;
        }
        return 0;
    }
    return 0;
}

hook OnPlayerPickUpDynamicPickup(playerid, STREAMER_TAG_PICKUP:pickupid)
{
    for(new org = 0; org < TotalOrgs; org++)
    {
        for(new slot = 0; slot < OrgPickupCount[org]; slot++)
        {
            if(!OrgPickup[org][slot][pickupactive] ||
               OrgPickup[org][slot][org_pickup_id] != _:pickupid)
                continue;

            if(OrgPickup[org][slot][pickuptype] == ORG_PICKUP_WEAPON)
            {
                if(!OrgIsMember(playerid, org))
                    return SendClientMessage(playerid, 0xFF0000FF,
                        "Somente membros desta organizacao podem usar este pickup.");
                new remaining = OrgWeaponPickupCooldownUntil[playerid] -
                    gettime();
                if(remaining > 0)
                {
                    new minutes = remaining / 60;
                    new seconds = remaining % 60;
                    new minutesText[12], secondsText[12];
                    new message[96] = "Aguarde ";
                    valstr(minutesText, minutes);
                    valstr(secondsText, seconds);
                    strcat(message, minutesText, sizeof(message));
                    strcat(message, ":", sizeof(message));
                    if(seconds < 10)
                        strcat(message, "0", sizeof(message));
                    strcat(message, secondsText, sizeof(message));
                    strcat(message, " para pegar armas novamente.",
                        sizeof(message));
                    return SendClientMessage(playerid, 0xFFCC00FF, message);
                }

                if(OrgWeaponPickupCooldownTimer[playerid] != 0)
                    KillTimer(OrgWeaponPickupCooldownTimer[playerid]);
                OrgWeaponPickupCooldownUntil[playerid] = gettime() + 120;
                OrgWeaponPickupCooldownTimer[playerid] =
                    SetTimerEx("OrgWeaponPickupCooldownExpire", 120000,
                        false, "i", playerid);

                for(new i = 0;
                    i < OrgPickup[org][slot][pickup_item_count]; i++)
                {
                    new itemid = OrgPickup[org][slot][pickup_items][i];
                    if(itemid == ORG_PICKUP_ITEM_HEALTH_ARMOUR)
                    {
                        SetPlayerHealth(playerid, 100.0);
                        SetPlayerArmour(playerid, 100.0);
                    }
                    else
                    {
                        GivePlayerWeapon(playerid, t_WEAPON:itemid, 1000);
                    }
                }
                SendClientMessage(playerid, 0x33AA33FF,
                    "Voce recebeu os itens configurados neste pickup.");
                return 1;
            }

            if(OrgPickup[org][slot][pickuptype] == ORG_PICKUP_VEHICLE)
            {
                return 1;
            }
            return 1;
        }
    }
    return 1;
}

hook OnDialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
    if(dialogid == DIALOG_ORG_SPAWN_CHOICE)
    {
        if(!Player[playerid][Logado] || !OrgDatabaseReady)
            return 1;
        return OrgApplyLoginSpawnChoice(playerid,
            response ? listitem : 1);
    }
    if(dialogid >= DIALOG_CREATE_ORG &&
       dialogid <= DIALOG_ORG_COFFER_ORG_LIST && !OrgDatabaseReady)
    {
        if(!response)
        {
            OrgResetDraft(playerid);
            return 1;
        }
        return SendClientMessage(playerid, 0xFF0000FF,
            "Operacao bloqueada: os dados das organizacoes nao estao confirmados no MySQL.");
    }
    if(dialogid == DIALOG_CREATE_ORG)
    {
        if(!response) return 1;

        if(listitem == 0)
        {
            if(TotalOrgs >= MAX_ORGS)
                return SendClientMessage(playerid, 0xFF0000FF, "Limite de organizacoes atingido.");
            OrgResetDraft(playerid);
            OrgDraftActive[playerid] = true;
            ShowPlayerDialog(playerid, DIALOG_CREATE_NAME_ORG, DIALOG_STYLE_INPUT,
                "{F97804}CRIAR ORGANIZACAO", "{FFFFFF}Digite o nome da organizacao:", "Continuar", "Voltar");
        }
        else if(listitem == 1)
        {
            OrgShowOrgList(playerid);
        }
        else if(listitem == 2)
            return OrgShowEditList(playerid);
        return 1;
    }

    if(dialogid == DIALOG_CREATE_NAME_ORG)
    {
        if(!response)
            return OrgShowMain(playerid);

        new name[MAX_NAME_ORG + 1];
        format(name, sizeof(name), "%s", inputtext);
        while(name[0] == ' ') strdel(name, 0, 1);
        new len = strlen(name);
        while(len > 0 && name[len - 1] == ' ') name[--len] = '\0';
        if(len < 2)
        {
            SendClientMessage(playerid, 0xFF0000FF, "Nome invalido.");
            ShowPlayerDialog(playerid, DIALOG_CREATE_NAME_ORG, DIALOG_STYLE_INPUT,
                "{F97804}CRIAR ORGANIZACAO", "{FFFFFF}Digite o nome da organizacao:", "Continuar", "Voltar");
            return 1;
        }

        for(new i = 0; i < TotalOrgs; i++)
            if((!OrgEditing[playerid] || i != OrgSelected[playerid]) &&
               !strcmp(OrgData[i][nameorg], name, true))
                return SendClientMessage(playerid, 0xFF0000FF, "Ja existe uma organizacao com esse nome.");

        format(OrgDraft[playerid][nameorg], MAX_NAME_ORG + 1, "%s", name);
        OrgShowConfig(playerid);
        return 1;
    }

    if(dialogid == DIALOG_ORG_CONFIG)
    {
        if(!response)
            return OrgResetDraft(playerid), OrgShowMain(playerid);

        switch(listitem)
        {
            case 0:
                ShowPlayerDialog(playerid, DIALOG_CREATE_NAME_ORG, DIALOG_STYLE_INPUT,
                    "{F97804}NOME DA ORGANIZACAO", "{FFFFFF}Digite o novo nome:", "Salvar", "Cancelar");
            case 1:
                ShowPlayerDialog(playerid, DIALOG_ORG_LEVEL, DIALOG_STYLE_INPUT,
                    "{F97804}NIVEL NECESSARIO", "{FFFFFF}Digite o nivel necessario:", "Salvar", "Cancelar");
            case 2:
                ShowPlayerDialog(playerid, DIALOG_ORG_SAFE, DIALOG_STYLE_INPUT,
                    "{F97804}VALOR DO COFRE", "{FFFFFF}Digite o valor inicial:", "Salvar", "Cancelar");
            case 3:
            {
                OrgHPosition[playerid] = true;
                OrgHAction[playerid] = ORG_ACTION_AREA_POINT_FIRST;
                SendClientMessage(playerid, 0xFFCC00FF, "Posicione-se em um canto da GangZone e pressione H para definir o ponto 1 (X e Y).");
            }
            case 4:
            {
                if(!OrgDraftAreaPointSet[playerid][ORG_AREA_POINT_FIRST])
                {
                    SendClientMessage(playerid, 0xFF0000FF, "Defina primeiro o ponto 1 da GangZone.");
                    return OrgShowConfig(playerid);
                }
                OrgHPosition[playerid] = true;
                OrgHAction[playerid] = ORG_ACTION_AREA_POINT_SECOND;
                SendClientMessage(playerid, 0xFFCC00FF, "Posicione-se no canto oposto e pressione H para definir o ponto 2 (X e Y).");
            }
            case 5:
            {
                OrgShowColorOptions(playerid);
            }
            case 6:
            {
                new string[1024] = "{F97804}Interior\t{F97804}ID\n";
                for(new i = 0; i < sizeof(OrgInteriors); i++)
                    format(string, sizeof(string), "%sInterior %d\t%d\n",
                        string, i + 1, OrgInteriors[i][org_interior_id]);
                ShowPlayerDialog(playerid, DIALOG_ORG_INTERIORS,
                    DIALOG_STYLE_TABLIST_HEADERS, "{F97804}SELECIONE O INTERIOR DO HQ",
                    string, "Selecionar", "Voltar");
            }
            case 7:
                ShowPlayerDialog(playerid, DIALOG_ORG_RANK_COUNT, DIALOG_STYLE_INPUT,
                    "{F97804}QUANTIDADE DE CARGOS",
                    "{FFFFFF}Digite o total de cargos (1 a 10). O cargo 1 e o Lider.",
                    "Salvar", "Cancelar");
            case 8:
                OrgShowPickupManager(playerid);
            case 9:
                return OrgShowConfig(playerid);
            case 10:
                OrgFinalizeCreation(playerid);
        }
        return 1;
    }

    if(dialogid == DIALOG_ORG_LEVEL)
    {
        if(response)
        {
            new level = strval(inputtext);
            if(level < 0) level = 0;
            OrgDraft[playerid][nivelorg] = level;
        }
        OrgShowConfig(playerid);
        return 1;
    }

    if(dialogid == DIALOG_ORG_SAFE)
    {
        if(response)
        {
            new Float:value = floatstr(inputtext);
            if(value < 0.0) value = 0.0;
            OrgDraft[playerid][safeorg] = value;
        }
        OrgShowConfig(playerid);
        return 1;
    }

    if(dialogid == DIALOG_ORG_COLORS)
    {
        if(response && listitem >= 0 && listitem < sizeof(OrgColorOptions))
        {
            OrgDraft[playerid][orgcolor] = OrgColorOptions[listitem][org_color_value];
            if(OrgDraft[playerid][areaok] && !OrgUpdateDraftGangZone(playerid))
                SendClientMessage(playerid, 0xFF0000FF, "A cor foi salva, mas nao foi possivel atualizar a GangZone de visualizacao.");
            else
                SendClientMessage(playerid, 0x33AA33FF,
                    "Cor alterada na configuracao. Sera gravada ao concluir a organizacao.");
        }
        OrgShowConfig(playerid);
        return 1;
    }

    if(dialogid == DIALOG_ORG_PICKUPS)
    {
        if(!response) return OrgShowConfig(playerid);
        if(listitem == 0)
        {
            new org = OrgEditing[playerid] ? OrgSelected[playerid] : TotalOrgs;
            if(org < 0 || org >= MAX_ORGS ||
               OrgPickupCount[org] >= MAX_ORG_PICKUPS)
                return SendClientMessage(playerid, 0xFF0000FF,
                    "Limite de pickups da organizacao atingido.");
            OrgPendingPickupType[playerid] = ORG_PICKUP_WEAPON;
            OrgPendingPickupSlot[playerid] = -1;
            OrgHPosition[playerid] = true;
            OrgHAction[playerid] = ORG_ACTION_WEAPON_PICKUP;
            SendClientMessage(playerid, 0xFFCC00FF,
                "Escolha o local do pickup de armas e pressione H. Depois selecione a arma.");
        }
        else if(listitem == 1)
        {
            new org = OrgEditing[playerid] ? OrgSelected[playerid] : TotalOrgs;
            if(org < 0 || org >= MAX_ORGS ||
               OrgPickupCount[org] >= MAX_ORG_PICKUPS)
                return SendClientMessage(playerid, 0xFF0000FF,
                    "Limite de locais de pickup da organizacao atingido.");
            OrgPendingPickupType[playerid] = ORG_PICKUP_VEHICLE;
            OrgPendingPickupSlot[playerid] = -1;
            OrgHPosition[playerid] = true;
            OrgHAction[playerid] = ORG_ACTION_VEHICLE_PICKUP;
            SendClientMessage(playerid, 0xFFCC00FF,
                "Escolha o local do pickup de veiculos e pressione H. Depois selecione os veiculos.");
        }
        else if(listitem == 2)
            OrgStartHQSetup(playerid);
        else if(listitem == 3)
        {
            OrgHPosition[playerid] = true;
            OrgHAction[playerid] = ORG_ACTION_INFO_PICKUP;
            SendClientMessage(playerid, 0xFFCC00FF,
                "Escolha o local do pickup de informacoes e pressione H.");
        }
        else if(listitem == 4)
        {
            new org = OrgEditing[playerid] ? OrgSelected[playerid] : TotalOrgs;
            if(org < 0 || org >= MAX_ORGS ||
               OrgPickupCount[org] >= MAX_ORG_PICKUPS)
                return SendClientMessage(playerid, 0xFF0000FF,
                    "Limite de pickups da organizacao atingido.");
            return OrgShowMapIconOptions(playerid);
        }
        else
            return OrgShowPickupManager(playerid);
        return 1;
    }

    if(dialogid == DIALOG_ORG_MAP_ICONS)
    {
        if(!response)
            return OrgShowPickupManager(playerid);
        if(listitem < 0 || listitem >= sizeof(OrgMapIconOptions))
            return OrgShowMapIconOptions(playerid);

        new org = OrgEditing[playerid] ? OrgSelected[playerid] : TotalOrgs;
        if(org < 0 || org >= MAX_ORGS ||
           OrgPickupCount[org] >= MAX_ORG_PICKUPS)
            return SendClientMessage(playerid, 0xFF0000FF,
                "Limite de pickups da organizacao atingido.");

        OrgPendingPickupType[playerid] = ORG_PICKUP_ICON;
        OrgPendingPickupSlot[playerid] = -1;
        OrgSelectedPickupModel[playerid] =
            OrgMapIconOptions[listitem][org_map_icon_id];
        OrgHPosition[playerid] = true;
        OrgHAction[playerid] = ORG_ACTION_ICON_PICKUP;
        new iconName[32], message[128];
        OrgGetMapIconName(OrgSelectedPickupModel[playerid], iconName,
            sizeof(iconName));
        format(message, sizeof(message),
            "Icone selecionado: ID %d - %s. Escolha o local no mapa e pressione H.",
            OrgSelectedPickupModel[playerid], iconName);
        SendClientMessage(playerid, 0xFFCC00FF, message);
        return 1;
    }

    if(dialogid == DIALOG_ORG_PICKUP_ITEMS)
    {
        if(!response)
        {
            if(OrgPendingPickupSlot[playerid] == -1)
                SendClientMessage(playerid, 0xFFCC00FF,
                    "Local descartado porque nenhum item foi configurado.");
            else
                SendClientMessage(playerid, 0x33AA33FF,
                    "Pickup configurado. Sera gravado ao concluir a organizacao.");
            OrgPendingPickupType[playerid] = 0;
            OrgPendingPickupSlot[playerid] = -1;
            return OrgShowPickupManager(playerid);
        }

        if(OrgPendingPickupType[playerid] == ORG_PICKUP_WEAPON)
        {
            new string[2048] = "{F97804}Item\t{F97804}ID\n";
            for(new i = 0; i < sizeof(OrgWeaponIDs); i++)
            {
                new weaponname[32];
                GetWeaponName(t_WEAPON:OrgWeaponIDs[i], weaponname,
                    sizeof(weaponname));
                format(string, sizeof(string), "%s%s\t%d\n",
                    string, weaponname, OrgWeaponIDs[i]);
            }
            strcat(string, "{38FF06}Colete e vida\t-\n", sizeof(string));
            ShowPlayerDialog(playerid, DIALOG_ORG_WEAPONS,
                DIALOG_STYLE_TABLIST_HEADERS, "{F97804}SELECIONAR ARMA",
                string, "Selecionar", "Voltar");
            return 1;
        }

        if(OrgPendingPickupType[playerid] == ORG_PICKUP_VEHICLE)
        {
            ShowPlayerDialog(playerid, DIALOG_ORG_VEHICLES, DIALOG_STYLE_LIST,
                "{F97804}TIPO DE VEICULO", "{FFFFFF}Veiculos Comuns\nVeiculos Especiais",
                "Selecionar", "Voltar");
            return 1;
        }
        return OrgShowPickupManager(playerid);
    }

    if(dialogid == DIALOG_ORG_WEAPONS)
    {
        if(!response) return OrgShowPickupItemConfig(playerid);
        if(listitem >= 0 && listitem < sizeof(OrgWeaponIDs))
        {
            OrgAddPendingPickupItem(playerid, OrgWeaponIDs[listitem]);
            return OrgShowPickupItemConfig(playerid);
        }
        if(listitem == sizeof(OrgWeaponIDs))
        {
            OrgAddPendingPickupItem(playerid, ORG_PICKUP_ITEM_HEALTH_ARMOUR);
            return OrgShowPickupItemConfig(playerid);
        }
        return OrgShowPickupItemConfig(playerid);
    }

    if(dialogid == DIALOG_ORG_VEHICLES)
    {
        if(!response) return OrgShowPickupItemConfig(playerid);
        if(listitem == 0)
        {
            new string[4096] = "{F97804}Modelo\t{F97804}ID\n";
            for(new i = 0; i < sizeof(VehicleShowroomList); i++)
            {
                new name[32];
                GetVehicleName(VehicleShowroomList[i], name, sizeof(name));
                format(string, sizeof(string), "%s%s\t%d\n", string, name, VehicleShowroomList[i]);
            }
            OrgSelectedPickupModel[playerid] = -1;
            ShowPlayerDialog(playerid, DIALOG_ORG_SPECIAL_VEHICLES, DIALOG_STYLE_TABLIST_HEADERS,
                "{F97804}VEICULOS COMUNS", string, "Selecionar", "Voltar");
        }
        else
        {
            new string[2048] = "{F97804}Modelo\t{F97804}ID\n";
            for(new i = 0; i < sizeof(OrgSpecialVehicles); i++)
            {
                new name[32];
                GetVehicleName(OrgSpecialVehicles[i], name, sizeof(name));
                format(string, sizeof(string), "%s%s\t%d\n", string, name, OrgSpecialVehicles[i]);
            }
            OrgSelectedPickupModel[playerid] = -2;
            ShowPlayerDialog(playerid, DIALOG_ORG_SPECIAL_VEHICLES, DIALOG_STYLE_TABLIST_HEADERS,
                "{F97804}VEICULOS ESPECIAIS", string, "Selecionar", "Voltar");
        }
        return 1;
    }

    if(dialogid == DIALOG_ORG_SPECIAL_VEHICLES)
    {
        if(!response) return OrgShowPickupItemConfig(playerid);
        new model = -1;
        if(OrgSelectedPickupModel[playerid] == -1)
        {
            if(listitem >= 0 && listitem < sizeof(VehicleShowroomList))
                model = VehicleShowroomList[listitem];
        }
        else if(OrgSelectedPickupModel[playerid] == -2)
        {
            if(listitem >= 0 && listitem < sizeof(OrgSpecialVehicles))
                model = OrgSpecialVehicles[listitem];
        }
        if(model < 0)
            return OrgShowPickupItemConfig(playerid);

        OrgAddPendingPickupItem(playerid, model);
        return OrgShowPickupItemConfig(playerid);
    }

    if(dialogid == DIALOG_ORG_INTERIORS)
    {
        if(!response) return OrgShowConfig(playerid);
        if(listitem >= 0 && listitem < sizeof(OrgInteriors))
        {
            new org = OrgEditing[playerid] ? OrgSelected[playerid] : TotalOrgs;
            new interiorid = OrgInteriors[listitem][org_interior_id];
            OrgSelectedInterior[playerid] = listitem;
            OrgDraft[playerid][hq_interior] = interiorid;
            OrgDraft[playerid][hq_virtualworld] =
                ORG_HQ_VIRTUALWORLD_BASE + org + 1;
            OrgDraft[playerid][hq_exitx] =
                OrgInteriors[listitem][interiorpos][0];
            OrgDraft[playerid][hq_exity] =
                OrgInteriors[listitem][interiorpos][1];
            OrgDraft[playerid][hq_exitz] =
                OrgInteriors[listitem][interiorpos][2];
            OrgDraft[playerid][hq_exita] =
                OrgInteriors[listitem][interiorpos][3];
            SendClientMessage(playerid, 0x33AA33FF,
                "Interior selecionado. A entrada externa atual sera mantida; pressione H apenas para altera-la.");
        }
        return OrgShowConfig(playerid);
    }

    if(dialogid == DIALOG_ORG_VEHICLE_MENU)
    {
        if(!response) return 1;
        new org = OrgSelected[playerid];
        new pickupslot = OrgVehicleMenuPickupSlot[playerid];
        if(org < 0 || org >= TotalOrgs ||
           pickupslot < 0 || pickupslot >= OrgPickupCount[org] ||
           listitem < 0 ||
           listitem >= OrgPickup[org][pickupslot][pickup_item_count])
            return 1;

        if(!OrgIsMember(playerid, org))
        {
            SendClientMessage(playerid, 0xFF0000FF, "Somente membros desta organizacao podem usar estes veiculos.");
            return 1;
        }

        new model = OrgPickup[org][pickupslot][pickup_items][listitem];
        new vehicleSlot = OrgFindVehicleModel(org, model);
        if(vehicleSlot == -1)
            return SendClientMessage(playerid, 0xFF0000FF,
                "Este modelo nao esta disponivel para a organizacao.");
        if(OrgVehicle[org][vehicleSlot][org_vehicle_in_use])
        {
            SendClientMessage(playerid, 0xFF0000FF, "Este veiculo ja esta em uso.");
            return 1;
        }

        new Float:x = OrgPickup[org][pickupslot][pickuppos][0];
        new Float:y = OrgPickup[org][pickupslot][pickuppos][1];
        new Float:z = OrgPickup[org][pickupslot][pickuppos][2];
        new Float:a = OrgPickup[org][pickupslot][pickuppos][3];
        new vehicleColor = OrgGetVehicleColorId(OrgData[org][orgcolor]);
        new vehicleid = CreateVehicle(model,
            x, y, z, a, vehicleColor, vehicleColor, 300);
        if(vehicleid == INVALID_VEHICLE_ID)
            return SendClientMessage(playerid, 0xFF0000FF, "Nao foi possivel criar o veiculo.");

        OrgVehicle[org][vehicleSlot][org_vehicle_id] = vehicleid;
        OrgVehicle[org][vehicleSlot][org_vehicle_in_use] = true;
        LinkVehicleToInterior(vehicleid,
            OrgPickup[org][pickupslot][pickup_interior]);
        SetVehicleVirtualWorld(vehicleid,
            OrgPickup[org][pickupslot][pickup_world]);
        if(!PutPlayerInVehicle(playerid, vehicleid, 0))
        {
            SetTimerEx("OrgRetryEnterOrganizationVehicle", 250, false, "iii",
                playerid, vehicleid, 0);
            SendClientMessage(playerid, 0x33AA33FF,
                "Veiculo criado. Preparando o banco do motorista...");
        }
        else
        {
            SetCameraBehindPlayer(playerid);
            SendClientMessage(playerid, 0x33AA33FF,
                "Veiculo retirado. Status: Em Uso.");
        }
        return 1;
    }

    if(dialogid == DIALOG_ORG_EDIT)
    {
        if(!response) return OrgShowMain(playerid);
        if(listitem >= 0 && listitem < TotalOrgs)
        {
            OrgSelected[playerid] = listitem;
            OrgResetDraft(playerid);
            OrgDraftActive[playerid] = true;
            OrgEditing[playerid] = true;
            OrgSelected[playerid] = listitem;
            OrgDraftOriginalGangZone[playerid] = OrgData[listitem][gangzoneid];
            if(OrgDraftOriginalGangZone[playerid] != -1)
                GangZoneHideForPlayer(playerid, OrgDraftOriginalGangZone[playerid]);
            format(OrgDraft[playerid][nameorg], MAX_NAME_ORG + 1, "%s", OrgData[listitem][nameorg]);
            format(OrgDraft[playerid][regiaoorg], MAX_REGION_ORG + 1, "%s", OrgData[listitem][regiaoorg]);
            OrgDraft[playerid][nivelorg] = OrgData[listitem][nivelorg];
            OrgDraft[playerid][safeorg] = OrgData[listitem][safeorg];
            OrgDraft[playerid][orgcolor] = OrgData[listitem][orgcolor];
            OrgDraft[playerid][minx] = OrgData[listitem][minx];
            OrgDraft[playerid][miny] = OrgData[listitem][miny];
            OrgDraft[playerid][maxx] = OrgData[listitem][maxx];
            OrgDraft[playerid][maxy] = OrgData[listitem][maxy];
            OrgDraft[playerid][minx_set] = OrgData[listitem][minx_set];
            OrgDraft[playerid][miny_set] = OrgData[listitem][miny_set];
            OrgDraft[playerid][maxx_set] = OrgData[listitem][maxx_set];
            OrgDraft[playerid][maxy_set] = OrgData[listitem][maxy_set];
            OrgDraft[playerid][areaok] = OrgData[listitem][areaok];
            OrgDraftAreaPoint[playerid][ORG_AREA_POINT_FIRST][0] = OrgData[listitem][minx];
            OrgDraftAreaPoint[playerid][ORG_AREA_POINT_FIRST][1] = OrgData[listitem][miny];
            OrgDraftAreaPoint[playerid][ORG_AREA_POINT_SECOND][0] = OrgData[listitem][maxx];
            OrgDraftAreaPoint[playerid][ORG_AREA_POINT_SECOND][1] = OrgData[listitem][maxy];
            OrgDraftAreaPointSet[playerid][ORG_AREA_POINT_FIRST] =
                OrgData[listitem][minx_set] && OrgData[listitem][miny_set];
            OrgDraftAreaPointSet[playerid][ORG_AREA_POINT_SECOND] =
                OrgData[listitem][maxx_set] && OrgData[listitem][maxy_set];
            OrgDraft[playerid][hq_interior] = OrgData[listitem][hq_interior];
            OrgDraft[playerid][hq_virtualworld] = OrgData[listitem][hq_virtualworld];
            OrgDraft[playerid][hq_entry_interior] = OrgData[listitem][hq_entry_interior];
            OrgDraft[playerid][hq_entry_virtualworld] = OrgData[listitem][hq_entry_virtualworld];
            OrgDraft[playerid][hq_entryx] = OrgData[listitem][hq_entryx];
            OrgDraft[playerid][hq_entryy] = OrgData[listitem][hq_entryy];
            OrgDraft[playerid][hq_entryz] = OrgData[listitem][hq_entryz];
            OrgDraft[playerid][hq_entrya] = OrgData[listitem][hq_entrya];
            OrgDraft[playerid][hq_exitx] = OrgData[listitem][hq_exitx];
            OrgDraft[playerid][hq_exity] = OrgData[listitem][hq_exity];
            OrgDraft[playerid][hq_exitz] = OrgData[listitem][hq_exitz];
            OrgDraft[playerid][hq_exita] = OrgData[listitem][hq_exita];
            OrgDraft[playerid][hqok] = OrgData[listitem][hqok];
            for(new i = 0; i < sizeof(OrgInteriors); i++)
            {
                if(OrgInteriors[i][org_interior_id] ==
                       OrgData[listitem][hq_interior] &&
                   OrgInteriors[i][interiorpos][0] ==
                       OrgData[listitem][hq_exitx] &&
                   OrgInteriors[i][interiorpos][1] ==
                       OrgData[listitem][hq_exity] &&
                   OrgInteriors[i][interiorpos][2] ==
                       OrgData[listitem][hq_exitz])
                {
                    OrgSelectedInterior[playerid] = i;
                    break;
                }
            }
            OrgDraftRankCount[playerid] = OrgRankCount[listitem];
            for(new r = 0; r < OrgDraftRankCount[playerid]; r++)
            {
                format(OrgDraftRankName[playerid][r], 32, "%s", OrgRankName[listitem][r]);
                OrgDraftRankSkin[playerid][r] = OrgRankSkin[listitem][r];
            }
            if(OrgDraft[playerid][areaok])
                OrgUpdateDraftGangZone(playerid);
            OrgShowConfig(playerid);
        }
        return 1;
    }
    if(dialogid == DIALOG_ORG_INVITE)
    {
        new org = OrgInvite[playerid];
        if(!response)
        {
            OrgInvite[playerid] = -1;
            OrgInviteFrom[playerid] = -1;
            return SendClientMessage(playerid, 0xFF0000FF, "Convite recusado.");
        }
        if(org < 0 || org >= TotalOrgs)
        {
            OrgInvite[playerid] = -1;
            OrgInviteFrom[playerid] = -1;
            return SendClientMessage(playerid, 0xFF0000FF, "Convite invalido ou expirado.");
        }
        if(PlayerOrgID[playerid] != -1)
        {
            OrgInvite[playerid] = -1;
            OrgInviteFrom[playerid] = -1;
            return SendClientMessage(playerid, 0xFF0000FF, "Voce ja pertence a uma organizacao.");
        }
        if(OrgRankCount[org] < 1)
        {
            OrgInvite[playerid] = -1;
            OrgInviteFrom[playerid] = -1;
            return SendClientMessage(playerid, 0xFF0000FF,
                "A organizacao ainda nao possui cargos. Peca para um administrador configura-los antes de enviar um convite.");
        }
        if(PlayerOriginalSkin[playerid] < 0)
            PlayerOriginalSkin[playerid] = Player[playerid][DB_SKIN];
        PlayerOrgID[playerid] = org;
        new rank = OrgRankCount[org] - 1;
        if(OrgVaultAddMember(playerid, org, rank) == -1)
        {
            PlayerOrgID[playerid] = -1;
            OrgInvite[playerid] = -1;
            OrgInviteFrom[playerid] = -1;
            return SendClientMessage(playerid, 0xFF0000FF,
                "Nao foi possivel registrar sua entrada na organizacao.");
        }
        OrgApplyRankSkin(playerid, org, rank);
        OrgRefreshPlayerMapIcons(playerid);
        OrgInvite[playerid] = -1;
        OrgInviteFrom[playerid] = -1;
        if(!OrgTeleportToHQEntry(playerid, org))
            SendClientMessage(playerid, 0xFFCC00FF,
                "Voce entrou na organizacao, mas a entrada do HQ ainda nao foi configurada.");
        else
            SendClientMessage(playerid, 0x33AA33FF,
                "Voce foi levado para a entrada do HQ da organizacao.");
        SendClientMessage(playerid, 0x33AA33FF, "Convite aceito. Voce entrou na organizacao.");
        return 1;
    }

    if(dialogid == DIALOG_ORG_INFO_MENU)
    {
        new org = OrgSelected[playerid];
        if(!response || !OrgIsValidOrg(org) ||
           (!OrgIsMember(playerid, org) && !OrgIsAdmin(playerid)))
            return 1;
        if(listitem == 0)
            OrgShowInfo(playerid, org);
        else if(listitem == 1)
        {
            OrgMemberListPage[playerid] = 0;
            OrgShowMembers(playerid, org);
        }
        else if(listitem == 2)
        {
            if(!OrgCofferEnabled[org])
                return SendClientMessage(playerid, 0xFF0000FF, "O sistema de cofres desta organizacao esta desativado.");
            OrgShowCofferList(playerid, org);
        }
        return 1;
    }

    if(dialogid == DIALOG_ORG_INFO)
        return 1;

    if(dialogid == DIALOG_ORG_MEMBERS)
    {
        new org = OrgSelected[playerid];
        if(!OrgIsValidOrg(org) ||
           (!OrgIsMember(playerid, org) && !OrgIsAdmin(playerid)))
            return 1;
        new totalPages = (OrgMemberCount[org] + MAX_COFFER_PAGE_SIZE - 1) /
            MAX_COFFER_PAGE_SIZE;
        if(totalPages < 1)
            totalPages = 1;
        if(response)
        {
            if(OrgMemberListPage[playerid] > 0)
            {
                OrgMemberListPage[playerid]--;
                return OrgShowMembers(playerid, org);
            }
            return OrgShowInfo(playerid, org);
        }
        if(OrgMemberListPage[playerid] + 1 < totalPages)
        {
            OrgMemberListPage[playerid]++;
            return OrgShowMembers(playerid, org);
        }
        return OrgShowInfo(playerid, org);
    }

    if(dialogid == DIALOG_ORG_COFFER_ORG_LIST)
    {
        if(!response)
            return 1;
        if(!OrgIsAdmin(playerid) || listitem < 0 ||
           listitem >= TotalOrgs)
            return SendClientMessage(playerid, 0xFF0000FF,
                "Selecao de organizacao invalida ou sem permissao.");
        OrgSelected[playerid] = listitem;
        return OrgShowCofferConfig(playerid);
    }

    if(dialogid == DIALOG_ORG_COFFER_CONFIG)
    {
        if(!response) return 1;
        new org = OrgSelected[playerid];
        if(!OrgCanManageCoffers(playerid, org))
            return SendClientMessage(playerid, 0xFF0000FF,
                "Somente o lider ou um administrador pode configurar os cofres.");
        if(listitem == 0)
        {
            OrgCofferEnabled[org] = !OrgCofferEnabled[org];
            if(!OrgPersistCofferEnabled(org))
            {
                OrgCofferEnabled[org] = !OrgCofferEnabled[org];
                return SendClientMessage(playerid, 0xFF0000FF,
                    "Falha ao salvar a configuracao dos cofres no MySQL.");
            }
            SendClientMessage(playerid, 0x33AA33FF, OrgCofferEnabled[org] ?
                ("Sistema de cofres ativado.") :
                ("Sistema de cofres desativado."));
        }
        else if(listitem == 1)
        {
            if(OrgCofferCount[org] >= MAX_ORG_COFFER)
                return SendClientMessage(playerid, 0xFF0000FF,
                    "Limite de cofres desta organizacao atingido.");
            ShowPlayerDialog(playerid, DIALOG_ORG_COFFER_TYPES,
                DIALOG_STYLE_LIST, "{F97804}CATEGORIA DO COFRE",
                "{FFFFFF}Cofre de Lideres\n{FFFFFF}Cofre de Membros\n{FFFFFF}Cofre de Gerentes\n{FFFFFF}Cofre Particular\n{FFFFFF}Categoria personalizada",
                "Selecionar", "Voltar");
            return 1;
        }
        else if(listitem == 2)
            return OrgShowCofferEditList(playerid, org);
        else
            return 1;
        return OrgShowCofferConfig(playerid);
    }
    if(dialogid == DIALOG_ORG_COFFER_TYPES)
    {
        if(!response) return 1;
        new org = OrgSelected[playerid];
        if(!OrgCanManageCoffers(playerid, org))
            return SendClientMessage(playerid, 0xFF0000FF,
                "Somente o lider ou um administrador pode configurar os cofres.");
        if(OrgCofferCount[org] >= MAX_ORG_COFFER)
            return SendClientMessage(playerid, 0xFF0000FF,
                "Limite de cofres desta organizacao atingido.");
        if(listitem < 0 || listitem > ORG_COFFER_CUSTOM - 1)
            return 1;
        OrgCofferPendingType[playerid] = listitem + 1;
        ShowPlayerDialog(playerid, DIALOG_ORG_COFFER_CREATE_NAME,
            DIALOG_STYLE_INPUT, "{F97804}NOME DO COFRE",
            "{FFFFFF}Digite um nome para identificar este cofre:",
            "Criar", "Cancelar");
        return 1;
    }
    if(dialogid == DIALOG_ORG_COFFER_CREATE_NAME)
    {
        if(!response) return OrgShowCofferConfig(playerid);
        new org = OrgSelected[playerid];
        if(!OrgCanManageCoffers(playerid, org) ||
           OrgCofferCount[org] >= MAX_ORG_COFFER)
            return SendClientMessage(playerid, 0xFF0000FF,
                "Sem permissao ou limite de cofres atingido.");
        new nameLength = strlen(inputtext);
        if(nameLength < 2 || nameLength >= 32)
        {
            SendClientMessage(playerid, 0xFF0000FF,
                "O nome do cofre deve ter de 2 a 31 caracteres.");
            return ShowPlayerDialog(playerid, DIALOG_ORG_COFFER_CREATE_NAME,
                DIALOG_STYLE_INPUT, "{F97804}NOME DO COFRE",
                "{FFFFFF}Digite um nome de 2 a 31 caracteres:",
                "Criar", "Cancelar");
        }

        new coffer = OrgCofferCount[org];
        OrgCofferType[org][coffer] = OrgCofferPendingType[playerid];
        format(OrgCofferName[org][coffer], 32, "%s", inputtext);
        for(new slot = 0; slot < MAX_COFFER_SLOTS; slot++)
        {
            OrgCofferSlotItem[org][coffer][slot] = 0;
            OrgCofferSlotQuantity[org][coffer][slot] = 0;
        }
        for(new member = 0; member < MAX_ORG_MEMBERS; member++)
        {
            if(OrgMemberAccount[org][member] <= 0)
            {
                OrgCofferPermission[org][coffer][member] = false;
                continue;
            }
            switch(OrgCofferType[org][coffer])
            {
                case ORG_COFFER_LEADERS:
                    OrgCofferPermission[org][coffer][member] =
                        OrgMemberAccount[org][member] ==
                            OrgLeaderAccount[org];
                case ORG_COFFER_MEMBERS:
                    OrgCofferPermission[org][coffer][member] = true;
                case ORG_COFFER_MANAGERS:
                    OrgCofferPermission[org][coffer][member] =
                        OrgMemberAccount[org][member] ==
                            OrgLeaderAccount[org] ||
                        OrgMemberRank[org][member] == 1;
                default:
                    OrgCofferPermission[org][coffer][member] =
                        OrgMemberAccount[org][member] ==
                            OrgLeaderAccount[org];
            }
        }
        OrgCofferCount[org]++;
        if(!OrgPersistNewCoffer(org, coffer))
        {
            OrgCofferCount[org]--;
            OrgCofferName[org][coffer][0] = '\0';
            OrgCofferType[org][coffer] = 0;
            for(new member = 0; member < MAX_ORG_MEMBERS; member++)
                OrgCofferPermission[org][coffer][member] = false;
            return SendClientMessage(playerid, 0xFF0000FF,
                "Falha ao salvar o cofre no MySQL; ele nao foi criado.");
        }
        SendClientMessage(playerid, 0x33AA33FF, "Cofre criado.");
        return OrgShowCofferConfig(playerid);
    }
    if(dialogid == DIALOG_ORG_COFFER_PERMISSIONS)
    {
        new org = OrgSelected[playerid];
        new coffer = OrgCofferSelected[playerid];
        if(!OrgCofferSelectionIsCurrent(playerid, org) ||
           !OrgCanManageCoffers(playerid, org) || coffer < 0 ||
           coffer >= OrgCofferCount[org])
            return SendClientMessage(playerid, 0xFF0000FF,
                "Sem permissao para editar os acessos deste cofre.");
        new start = OrgCofferMemberPage[playerid] * MAX_COFFER_PAGE_SIZE;
        new finish = start + MAX_COFFER_PAGE_SIZE;
        if(finish > OrgMemberCount[org])
            finish = OrgMemberCount[org];
        new pageRows = finish - start;
        if(!response)
            return OrgShowCofferEditMenu(playerid, org, coffer);
        if(OrgCofferMemberPage[playerid] > 0 && listitem == 0)
        {
            OrgCofferMemberPage[playerid]--;
            return OrgShowCofferPermissions(playerid, org, coffer);
        }
        new firstMemberRow = OrgCofferMemberPage[playerid] > 0 ? 1 : 0;
        if(listitem >= firstMemberRow + pageRows)
        {
            if(finish < OrgMemberCount[org])
                OrgCofferMemberPage[playerid]++;
            return OrgShowCofferPermissions(playerid, org, coffer);
        }
        new ordinal = start + listitem - firstMemberRow;
        new memberSlot = OrgVaultMemberSlotByOrdinal(org, ordinal);
        if(memberSlot == -1)
            return OrgShowCofferPermissions(playerid, org, coffer);
        OrgCofferPermission[org][coffer][memberSlot] =
            !OrgCofferPermission[org][coffer][memberSlot];
        if(!OrgPersistCofferPermission(org, coffer, memberSlot))
        {
            OrgCofferPermission[org][coffer][memberSlot] =
                !OrgCofferPermission[org][coffer][memberSlot];
            return SendClientMessage(playerid, 0xFF0000FF,
                "Falha ao salvar a permissao no MySQL.");
        }
        return OrgShowCofferPermissions(playerid, org, coffer);
    }
    if(dialogid == DIALOG_ORG_COFFER_EDIT_LIST)
    {
        if(!response) return OrgShowCofferConfig(playerid);
        new org = OrgSelected[playerid];
        if(!OrgCanManageCoffers(playerid, org) || listitem < 0 ||
           listitem >= OrgCofferCount[org])
            return 1;
        return OrgShowCofferEditMenu(playerid, org, listitem);
    }
    if(dialogid == DIALOG_ORG_COFFER_EDIT)
    {
        new org = OrgSelected[playerid];
        new coffer = OrgCofferSelected[playerid];
        if(!OrgCofferSelectionIsCurrent(playerid, org) ||
           !OrgCanManageCoffers(playerid, org) || coffer < 0 ||
           coffer >= OrgCofferCount[org])
            return SendClientMessage(playerid, 0xFF0000FF,
                "Cofre invalido ou sem permissao.");
        if(!response)
            return OrgShowCofferEditList(playerid, org);
        switch(listitem)
        {
            case 0:
                ShowPlayerDialog(playerid, DIALOG_ORG_COFFER_RENAME,
                    DIALOG_STYLE_INPUT, "{F97804}RENOMEAR COFRE",
                    "{FFFFFF}Digite o novo nome para este cofre:",
                    "Salvar", "Cancelar");
            case 1:
                ShowPlayerDialog(playerid, DIALOG_ORG_COFFER_CATEGORY,
                    DIALOG_STYLE_LIST, "{F97804}CATEGORIA DO COFRE",
                    "{FFFFFF}Cofre de Lideres\n{FFFFFF}Cofre de Membros\n{FFFFFF}Cofre de Gerentes\n{FFFFFF}Cofre Particular\n{FFFFFF}Categoria personalizada",
                    "Selecionar", "Voltar");
            case 2:
            {
                OrgCofferMemberPage[playerid] = 0;
                OrgShowCofferPermissions(playerid, org, coffer);
            }
            case 3:
                ShowPlayerDialog(playerid, DIALOG_ORG_COFFER_DELETE_CONFIRM,
                    DIALOG_STYLE_MSGBOX, "{F97804}EXCLUIR COFRE",
                    "{FFFFFF}Excluir este cofre e todo o seu conteudo?",
                    "Excluir", "Cancelar");
        }
        return 1;
    }
    if(dialogid == DIALOG_ORG_COFFER_RENAME)
    {
        new org = OrgSelected[playerid];
        new coffer = OrgCofferSelected[playerid];
        if(!response) return OrgShowCofferEditMenu(playerid, org, coffer);
        if(!OrgCofferSelectionIsCurrent(playerid, org) ||
           !OrgCanManageCoffers(playerid, org) || coffer < 0 ||
           coffer >= OrgCofferCount[org])
            return SendClientMessage(playerid, 0xFF0000FF,
                "Cofre invalido ou sem permissao.");
        new nameLength = strlen(inputtext);
        if(nameLength < 2 || nameLength >= 32)
            return ShowPlayerDialog(playerid, DIALOG_ORG_COFFER_RENAME,
                DIALOG_STYLE_INPUT, "{F97804}RENOMEAR COFRE",
                "{FFFFFF}O nome deve ter de 2 a 31 caracteres:",
                "Salvar", "Cancelar");
        new previousName[32];
        format(previousName, sizeof(previousName), "%s",
            OrgCofferName[org][coffer]);
        format(OrgCofferName[org][coffer], 32, "%s", inputtext);
        if(!OrgPersistCoffer(org, coffer))
        {
            format(OrgCofferName[org][coffer], 32, "%s", previousName);
            return SendClientMessage(playerid, 0xFF0000FF,
                "Falha ao renomear o cofre no MySQL.");
        }
        SendClientMessage(playerid, 0x33AA33FF, "Cofre renomeado.");
        return OrgShowCofferEditMenu(playerid, org, coffer);
    }
    if(dialogid == DIALOG_ORG_COFFER_CATEGORY)
    {
        new org = OrgSelected[playerid];
        new coffer = OrgCofferSelected[playerid];
        if(!response) return OrgShowCofferEditMenu(playerid, org, coffer);
        if(!OrgCofferSelectionIsCurrent(playerid, org) ||
           !OrgCanManageCoffers(playerid, org) || coffer < 0 ||
           coffer >= OrgCofferCount[org] || listitem < 0 || listitem >= 5)
            return SendClientMessage(playerid, 0xFF0000FF,
                "Cofre invalido ou sem permissao.");
        new previousType = OrgCofferType[org][coffer];
        OrgCofferType[org][coffer] = listitem + 1;
        if(!OrgPersistCoffer(org, coffer))
        {
            OrgCofferType[org][coffer] = previousType;
            return SendClientMessage(playerid, 0xFF0000FF,
                "Falha ao salvar a categoria do cofre no MySQL.");
        }
        SendClientMessage(playerid, 0x33AA33FF,
            "Categoria alterada. As permissoes individuais foram mantidas.");
        return OrgShowCofferEditMenu(playerid, org, coffer);
    }
    if(dialogid == DIALOG_ORG_COFFER_DELETE_CONFIRM)
    {
        new org = OrgSelected[playerid];
        new coffer = OrgCofferSelected[playerid];
        if(!response) return OrgShowCofferEditMenu(playerid, org, coffer);
        if(!OrgCofferSelectionIsCurrent(playerid, org) ||
           !OrgCanManageCoffers(playerid, org) || coffer < 0 ||
           coffer >= OrgCofferCount[org])
            return SendClientMessage(playerid, 0xFF0000FF,
                "Cofre invalido ou sem permissao.");
        if(!OrgDeleteCoffer(org, coffer))
            return SendClientMessage(playerid, 0xFF0000FF,
                "Falha ao excluir o cofre no MySQL. Nenhuma alteracao foi confirmada.");
        SendClientMessage(playerid, 0x33AA33FF,
            "Cofre e conteudo excluidos.");
        return OrgShowCofferEditList(playerid, org);
    }
    if(dialogid == DIALOG_ORG_COFFER_LIST)
    {
        if(!response) return 1;
        new org = OrgSelected[playerid];
        if(!OrgIsValidOrg(org))
            return 1;
        new count = 0;
        for(new i = 0; i < OrgCofferCount[org]; i++)
        {
            if(OrgCofferHasPermission(playerid, org, i))
            {
                if(count == listitem)
                {
                    OrgCofferSelected[playerid] = i;
                    OrgCofferSelectionRevision[playerid] =
                        OrgCofferRevision[org];
                    OrgCofferPage[playerid] = 0;
                    OrgShowCofferSlots(playerid, org, i);
                    return 1;
                }
                count++;
            }
        }
        return 1;
    }
    if(dialogid == DIALOG_ORG_COFFER_SLOT)
    {
        if(!response) return 1;
        new org = OrgSelected[playerid];
        new coffer = OrgCofferSelected[playerid];
        if(!OrgCofferSelectionIsCurrent(playerid, org) ||
           !OrgCofferHasPermission(playerid, org, coffer))
            return 1;
        if(listitem == 0)
        {
            if(OrgCofferPage[playerid] > 0)
                OrgCofferPage[playerid]--;
            OrgShowCofferSlots(playerid, org, coffer);
            return 1;
        }
        if(listitem == 1)
        {
            if(OrgCofferPage[playerid] < MAX_ORG_COFFER_PAGES - 1)
                OrgCofferPage[playerid]++;
            OrgShowCofferSlots(playerid, org, coffer);
            return 1;
        }
        new slot = OrgCofferPage[playerid] * MAX_COFFER_PAGE_SIZE + (listitem - 2);
        if(slot < 0 || slot >= MAX_COFFER_SLOTS)
            return 1;
        OrgCofferSlotSelected[playerid] = slot;
        OrgCofferActionItem[playerid] =
            OrgCofferSlotItem[org][coffer][slot];
        ShowPlayerDialog(playerid, DIALOG_ORG_COFFER_ACTION, DIALOG_STYLE_LIST,
            "{F97804}ITEM DO COFRE",
            "{FFFFFF}Usar\n{FFFFFF}Guardar\n{FFFFFF}Transferir\n{FF3333}Destruir",
            "Selecionar", "Voltar");
        return 1;
    }
    if(dialogid == DIALOG_ORG_COFFER_ACTION)
    {
        if(!response) return OrgShowCofferSlots(playerid, OrgSelected[playerid],
            OrgCofferSelected[playerid]);
        new org = OrgSelected[playerid];
        new coffer = OrgCofferSelected[playerid];
        if(!OrgCofferSelectionIsCurrent(playerid, org) ||
           !OrgCofferHasPermission(playerid, org, coffer))
            return SendClientMessage(playerid, 0xFF0000FF,
                "Voce nao possui permissao para acessar este cofre.");
        new selectedSlot = OrgCofferSlotSelected[playerid];
        if(selectedSlot < 0 || selectedSlot >= MAX_COFFER_SLOTS)
             return OrgShowCofferSlots(playerid, org, coffer);
        if(listitem < 0 || listitem > 3)
            return OrgShowCofferSlots(playerid, org, coffer);
        if(listitem == 0 &&
           (OrgCofferActionItem[playerid] <= 0 ||
            OrgCofferActionItem[playerid] != OrgCofferSlotItem[org][coffer]
                 [selectedSlot]))
            return SendClientMessage(playerid, 0xFF0000FF,
                "Este slot nao contem mais o item selecionado.");
        OrgCofferAction[playerid] = listitem + 1;
        if(listitem == 0)
            ShowPlayerDialog(playerid, DIALOG_ORG_COFFER_QUANTITY, DIALOG_STYLE_INPUT,
                "{F97804}USAR ITEM", "{FFFFFF}Digite a quantidade:",
                "Usar", "Cancelar");
        else if(listitem == 1)
            ShowPlayerDialog(playerid, DIALOG_ORG_COFFER_QUANTITY, DIALOG_STYLE_INPUT,
                "{F97804}GUARDAR ITEM",
                "{FFFFFF}Digite: ItemID Quantidade",
                "Guardar", "Cancelar");
        else if(listitem == 2)
        {
            SendClientMessage(playerid, 0xFFCC00FF,
                "A transferencia sera disponibilizada quando o inventario estiver implementado.");
            return OrgShowCofferSlots(playerid, org, coffer);
        }
        else
        {
            ShowPlayerDialog(playerid, DIALOG_ORG_COFFER_QUANTITY, DIALOG_STYLE_INPUT,
                "{F97804}DESTRUIR ITEM",
                "{FFFFFF}Digite a quantidade que deseja destruir:",
                "Continuar", "Cancelar");
        }
        return 1;
    }
    if(dialogid == DIALOG_ORG_COFFER_QUANTITY)
    {
        if(!response) return OrgShowCofferSlots(playerid, OrgSelected[playerid],
            OrgCofferSelected[playerid]);
        new org = OrgSelected[playerid];
        new coffer = OrgCofferSelected[playerid];
        new slot = OrgCofferSlotSelected[playerid];
        if(!OrgCofferSelectionIsCurrent(playerid, org) ||
           !OrgCofferHasPermission(playerid, org, coffer) ||
           slot < 0 || slot >= MAX_COFFER_SLOTS)
            return 1;
        new action = OrgCofferAction[playerid];
        new itemid = OrgCofferSlotItem[org][coffer][slot];
        new quantity;
        if(action == 2)
        {
            if(sscanf(inputtext, "ii", itemid, quantity))
                return SendClientMessage(playerid, 0xFF0000FF,
                    "Use o formato: ItemID Quantidade");
            new result = OrgVaultStorePlayerItem(playerid, org, coffer,
                slot, itemid, quantity);
            if(result == ORG_VAULT_RESULT_INVALID)
                return SendClientMessage(playerid, 0xFF0000FF,
                    "Este item nao esta autorizado para armazenamento.");
            if(result == ORG_VAULT_RESULT_QUANTITY)
                return SendClientMessage(playerid, 0xFF0000FF,
                    "Quantidade invalida para este item.");
            if(result == ORG_VAULT_RESULT_MISSING_ITEM)
                return SendClientMessage(playerid, 0xFF0000FF,
                    "Voce nao possui quantidade suficiente deste item.");
            if(result == ORG_VAULT_RESULT_FULL)
                return SendClientMessage(playerid, 0xFF0000FF,
                    "O limite deste item neste cofre foi atingido.");
            if(result == ORG_VAULT_RESULT_SLOT)
                return SendClientMessage(playerid, 0xFF0000FF,
                    "O slot selecionado esta ocupado.");
            if(result == ORG_VAULT_RESULT_DATABASE)
                return SendClientMessage(playerid, 0xFF0000FF,
                    "Falha ao salvar o item no MySQL. Seus itens nao foram alterados.");
        }
        else if(action == 1)
        {
            if(itemid <= 0 || itemid != OrgCofferActionItem[playerid])
                return SendClientMessage(playerid, 0xFF0000FF,
                    "O item do slot foi alterado; selecione-o novamente.");
            quantity = strval(inputtext);
            new itemName[16], itemLabel[32], maxQuantity;
            new bool:isStackable, bool:isTransferable;
            if(!OrgVaultGetItemConfig(itemid, itemName, sizeof(itemName),
                itemLabel, sizeof(itemLabel), maxQuantity, isStackable,
                isTransferable))
                return SendClientMessage(playerid, 0xFF0000FF,
                    "Este item nao pode ser usado.");
            if(quantity <= 0 ||
               quantity > OrgCofferSlotQuantity[org][coffer][slot] ||
               (!isStackable && quantity != 1))
                return SendClientMessage(playerid, 0xFF0000FF,
                    "Quantidade invalida.");
            if(!OrgVaultRemoveStoredItem(org, coffer, slot, quantity))
                return SendClientMessage(playerid, 0xFF0000FF,
                    "Nao foi possivel retirar o item do cofre.");
            GivePlayerWeapon(playerid, t_WEAPON:itemid, quantity);
        }
        else if(action == 4)
        {
            if(itemid <= 0 || itemid != OrgCofferActionItem[playerid])
                return SendClientMessage(playerid, 0xFF0000FF,
                    "O item do slot foi alterado; selecione-o novamente.");
            quantity = strval(inputtext);
            if(quantity <= 0 ||
               quantity > OrgCofferSlotQuantity[org][coffer][slot])
                return SendClientMessage(playerid, 0xFF0000FF, "Quantidade invalida.");
            OrgCofferPendingQuantity[playerid] = quantity;
            OrgCofferPendingItem[playerid] = itemid;
            ShowPlayerDialog(playerid, DIALOG_ORG_COFFER_CONFIRM, DIALOG_STYLE_MSGBOX,
                "{F97804}DESCARTAR ITEM", "{FFFFFF}Deseja descartar definitivamente esta quantidade?",
                "Confirmar", "Cancelar");
            return 1;
        }
        OrgShowCofferSlots(playerid, org, coffer);
        return 1;
    }
    if(dialogid == DIALOG_ORG_COFFER_CONFIRM)
    {
        new org = OrgSelected[playerid];
        new coffer = OrgCofferSelected[playerid];
        new slot = OrgCofferSlotSelected[playerid];
        if(!OrgCofferSelectionIsCurrent(playerid, org) ||
           !OrgCofferHasPermission(playerid, org, coffer) ||
           slot < 0 || slot >= MAX_COFFER_SLOTS)
            return 1;
        if(!response)
        {
            OrgCofferPendingQuantity[playerid] = 0;
            OrgCofferPendingItem[playerid] = 0;
            return OrgShowCofferSlots(playerid, org, coffer);
        }
        new quantity = OrgCofferPendingQuantity[playerid];
        if(quantity <= 0 ||
           OrgCofferSlotItem[org][coffer][slot] !=
               OrgCofferPendingItem[playerid] ||
           quantity > OrgCofferSlotQuantity[org][coffer][slot])
            return 1;
        if(!OrgVaultRemoveStoredItem(org, coffer, slot, quantity))
            return SendClientMessage(playerid, 0xFF0000FF,
                "Nao foi possivel destruir os itens selecionados.");
        OrgCofferPendingQuantity[playerid] = 0;
        OrgCofferPendingItem[playerid] = 0;
        OrgShowCofferSlots(playerid, org, coffer);
        return 1;
    }

    if(dialogid == DIALOG_ORG_RANK_COUNT)
    {
        if(!response) return OrgShowConfig(playerid);
        new count = strval(inputtext);
        if(count < 1 || count > MAX_ORG_RANKS)
        {
            SendClientMessage(playerid, 0xFF0000FF, "Informe uma quantidade entre 1 e 10.");
            return ShowPlayerDialog(playerid, DIALOG_ORG_RANK_COUNT, DIALOG_STYLE_INPUT,
                "{F97804}QUANTIDADE DE CARGOS",
                "{FFFFFF}Digite o total de cargos (1 a 10). O cargo 1 e o Lider.",
                "Salvar", "Cancelar");
        }
        OrgDraftRankCount[playerid] = count;
        for(new i = count; i < MAX_ORG_RANKS; i++)
        {
            OrgDraftRankName[playerid][i][0] = '\0';
            OrgDraftRankSkin[playerid][i] = 0;
        }
        OrgShowRankList(playerid);
        return 1;
    }
    if(dialogid == DIALOG_ORG_RANK_LIST)
    {
        if(!response) return OrgShowConfig(playerid);
        if(listitem >= 0 && listitem < OrgDraftRankCount[playerid])
        {
            OrgRankEditing[playerid] = listitem;
            ShowPlayerDialog(playerid, DIALOG_ORG_RANK_NAME, DIALOG_STYLE_INPUT,
                "{F97804}NOME DO CARGO", "{FFFFFF}Digite o nome deste cargo:", "Salvar", "Cancelar");
        }
        return 1;
    }
    if(dialogid == DIALOG_ORG_RANK_NAME)
    {
        if(!response) return OrgShowRankList(playerid);
        new rank = OrgRankEditing[playerid];
        if(rank < 0 || rank >= OrgDraftRankCount[playerid])
            return OrgShowRankList(playerid);
        new len = strlen(inputtext);
        if(len < 2)
        {
            SendClientMessage(playerid, 0xFF0000FF, "O nome do cargo deve ter pelo menos 2 caracteres.");
            return ShowPlayerDialog(playerid, DIALOG_ORG_RANK_NAME, DIALOG_STYLE_INPUT,
                "{F97804}NOME DO CARGO", "{FFFFFF}Digite o nome deste cargo:", "Salvar", "Cancelar");
        }
        format(OrgDraftRankName[playerid][rank], 32, "%s", inputtext);
        ShowPlayerDialog(playerid, DIALOG_ORG_RANK_SKIN, DIALOG_STYLE_INPUT,
            "{F97804}SKIN DO CARGO", "{FFFFFF}Digite o ID da skin:", "Salvar", "Cancelar");
        return 1;
    }
    if(dialogid == DIALOG_ORG_RANK_SKIN)
    {
        if(!response) return OrgShowRankList(playerid);
        new rank = OrgRankEditing[playerid];
        new skin = strval(inputtext);
        if(skin < 0 || skin > 311)
        {
            SendClientMessage(playerid, 0xFF0000FF, "Skin invalida.");
            return ShowPlayerDialog(playerid, DIALOG_ORG_RANK_SKIN, DIALOG_STYLE_INPUT,
                "{F97804}SKIN DO CARGO", "{FFFFFF}Digite o ID da skin:", "Salvar", "Cancelar");
        }
        if(rank >= 0 && rank < OrgDraftRankCount[playerid])
            OrgDraftRankSkin[playerid][rank] = skin;
        OrgShowRankList(playerid);
        return 1;
    }
    return 1;
}

stock OrgMoveMembersToUpdatedHQ(org, oldInterior, oldVirtualWorld)
{
    if(org < 0 || org >= TotalOrgs || !OrgData[org][hqok])
        return 0;

    for(new member = 0; member < MAX_PLAYERS; member++)
    {
        if(!IsPlayerConnected(member) || PlayerOrgID[member] != org ||
           GetPlayerInterior(member) != oldInterior ||
           GetPlayerVirtualWorld(member) != oldVirtualWorld)
            continue;

        if(IsPlayerInAnyVehicle(member))
            RemovePlayerFromVehicle(member);
        SetPlayerInterior(member, OrgData[org][hq_interior]);
        SetPlayerVirtualWorld(member, OrgData[org][hq_virtualworld]);
        SetPlayerPos(member, OrgData[org][hq_exitx],
            OrgData[org][hq_exity], OrgData[org][hq_exitz]);
        SetPlayerFacingAngle(member, OrgData[org][hq_exita]);
        SetCameraBehindPlayer(member);
        SendClientMessage(member, 0x33AA33FF,
            "O interior do HQ foi atualizado e voce foi movido para o novo local.");
    }
    return 1;
}

stock OrgFinalizeCreation(playerid)
{
    if(!OrgEditing[playerid] && !OrgDraft[playerid][areaok])
        return SendClientMessage(playerid, 0xFF0000FF, "Defina os dois cantos opostos da GangZone usando H.");
    if(OrgDraft[playerid][areaok] && OrgDraftGangZone[playerid] == -1 &&
       !OrgUpdateDraftGangZone(playerid))
        return SendClientMessage(playerid, 0xFF0000FF, "Nao foi possivel criar a GangZone. Confira os pontos e tente novamente.");
    if(!OrgEditing[playerid] && OrgDraftRankCount[playerid] < 1)
        return SendClientMessage(playerid, 0xFF0000FF, "Configure os cargos da organizacao.");
    for(new r = 0; r < OrgDraftRankCount[playerid]; r++)
    {
        if(strlen(OrgDraftRankName[playerid][r]) < 2)
            return SendClientMessage(playerid, 0xFF0000FF, "Todos os cargos precisam ter um nome.");
        if(OrgDraftRankSkin[playerid][r] < 0)
            return SendClientMessage(playerid, 0xFF0000FF, "Todos os cargos precisam ter uma skin valida.");
    }
    if(!OrgEditing[playerid] && TotalOrgs >= MAX_ORGS)
        return SendClientMessage(playerid, 0xFF0000FF, "Limite de organizacoes atingido.");

    new org = OrgEditing[playerid] ? OrgSelected[playerid] : TotalOrgs;
    if(org < 0 || org >= MAX_ORGS)
        return 0;
    new bool:migrateHQMembers = false;
    new oldHQInterior = 0;
    new oldHQVirtualWorld = 0;
    if(OrgEditing[playerid] && OrgData[org][hqok] &&
       OrgDraft[playerid][hqok])
    {
        oldHQInterior = OrgData[org][hq_interior];
        oldHQVirtualWorld = OrgData[org][hq_virtualworld];
        migrateHQMembers =
            OrgData[org][hq_interior] != OrgDraft[playerid][hq_interior] ||
            OrgData[org][hq_exitx] != OrgDraft[playerid][hq_exitx] ||
            OrgData[org][hq_exity] != OrgDraft[playerid][hq_exity] ||
            OrgData[org][hq_exitz] != OrgDraft[playerid][hq_exitz];
    }
    if(!OrgEditing[playerid])
    {
        OrgData[org][idorg] = OrgDatabaseNextID;
        OrgData[org][gangzoneid] = -1;
    }
    if(!OrgCommitDraftGangZone(playerid, org))
        return SendClientMessage(playerid, 0xFF0000FF, "Nao foi possivel concluir a GangZone da organizacao.");

    OrgRankCount[org] = OrgDraftRankCount[playerid];
    for(new r = 0; r < OrgRankCount[org]; r++)
    {
        format(OrgRankName[org][r], 32, "%s", OrgDraftRankName[playerid][r]);
        OrgRankSkin[org][r] = OrgDraftRankSkin[playerid][r];
    }
    format(OrgData[org][nameorg], MAX_NAME_ORG + 1, "%s", OrgDraft[playerid][nameorg]);
    OrgData[org][nivelorg] = OrgDraft[playerid][nivelorg];
    OrgData[org][safeorg] = OrgDraft[playerid][safeorg];
    OrgData[org][orgcolor] = OrgDraft[playerid][orgcolor];
    OrgData[org][minx] = OrgDraft[playerid][minx];
    OrgData[org][miny] = OrgDraft[playerid][miny];
    OrgData[org][maxx] = OrgDraft[playerid][maxx];
    OrgData[org][maxy] = OrgDraft[playerid][maxy];
    OrgData[org][minx_set] = OrgDraft[playerid][minx_set];
    OrgData[org][miny_set] = OrgDraft[playerid][miny_set];
    OrgData[org][maxx_set] = OrgDraft[playerid][maxx_set];
    OrgData[org][maxy_set] = OrgDraft[playerid][maxy_set];
    OrgData[org][areaok] = OrgDraft[playerid][areaok];
    OrgData[org][hq_interior] = OrgDraft[playerid][hq_interior];
    OrgData[org][hq_virtualworld] =
        ORG_HQ_VIRTUALWORLD_BASE + OrgData[org][idorg];
    OrgData[org][hq_entry_interior] = OrgDraft[playerid][hq_entry_interior];
    OrgData[org][hq_entry_virtualworld] =
        OrgDraft[playerid][hq_entry_virtualworld];
    OrgData[org][hq_entryx] = OrgDraft[playerid][hq_entryx];
    OrgData[org][hq_entryy] = OrgDraft[playerid][hq_entryy];
    OrgData[org][hq_entryz] = OrgDraft[playerid][hq_entryz];
    OrgData[org][hq_entrya] = OrgDraft[playerid][hq_entrya];
    OrgData[org][hq_exitx] = OrgDraft[playerid][hq_exitx];
    OrgData[org][hq_exity] = OrgDraft[playerid][hq_exity];
    OrgData[org][hq_exitz] = OrgDraft[playerid][hq_exitz];
    OrgData[org][hq_exita] = OrgDraft[playerid][hq_exita];
    OrgData[org][hqok] = OrgDraft[playerid][hqok];
    if(migrateHQMembers)
        OrgMoveMembersToUpdatedHQ(org, oldHQInterior, oldHQVirtualWorld);

    new region = OrgFindRegion((OrgData[org][minx] + OrgData[org][maxx]) / 2.0,
                               (OrgData[org][miny] + OrgData[org][maxy]) / 2.0);
    if(OrgData[org][areaok] && region != -1)
        format(OrgData[org][regiaoorg], MAX_REGION_ORG + 1, "%s", gSAZones[region][SAZONE_NAME]);
    else if(!OrgEditing[playerid])
        format(OrgData[org][regiaoorg], MAX_REGION_ORG + 1, "Desconhecida");

    new bool:wasEditing = OrgEditing[playerid];
    if(!OrgPersistOrganizationConfig(org, !wasEditing))
    {
        if(OrgData[org][gangzoneid] != -1)
        {
            GangZoneHideForAll(OrgData[org][gangzoneid]);
            GangZoneDestroy(OrgData[org][gangzoneid]);
            OrgData[org][gangzoneid] = -1;
        }
        OrgDatabaseReady = false;
        SendClientMessage(playerid, 0xFF0000FF,
            "Falha ao salvar a organizacao no MySQL. Operacoes de organizacao foram bloqueadas; confira o banco antes de tentar novamente.");
        return 0;
    }

    if(!OrgEditing[playerid])
    {
        TotalOrgs++;
        OrgDatabaseNextID = OrgData[org][idorg] + 1;
    }
    for(new i = 0; i < OrgPickupCount[org]; i++)
        OrgCreatePickup(org, i);

    OrgResetDraft(playerid);
    if(wasEditing)
        SendClientMessage(playerid, 0x33AA33FF,
            "Organizacao atualizada com sucesso.");
    else
        SendClientMessage(playerid, 0x33AA33FF,
            "Organizacao criada com sucesso.");
    OrgShowMain(playerid);
    return 1;
}

hook OnPlayerKeyStateChange(playerid, KEY:newkeys, KEY:oldkeys)
{
    if((newkeys & KEY_CTRL_BACK) && !(oldkeys & KEY_CTRL_BACK) &&
       OrgHPosition[playerid])
    {
        new Float:x, Float:y, Float:z, Float:a;
        GetPlayerPos(playerid, x, y, z);
        GetPlayerFacingAngle(playerid, a);

        if(OrgHAction[playerid] == ORG_ACTION_AREA_POINT_FIRST ||
           OrgHAction[playerid] == ORG_ACTION_AREA_POINT_SECOND)
        {
            new capturedAction = OrgHAction[playerid];
            new point = capturedAction == ORG_ACTION_AREA_POINT_FIRST ?
                ORG_AREA_POINT_FIRST : ORG_AREA_POINT_SECOND;
            if(point == ORG_AREA_POINT_SECOND &&
               !OrgDraftAreaPointSet[playerid][ORG_AREA_POINT_FIRST])
            {
                OrgHPosition[playerid] = false;
                OrgHAction[playerid] = 0;
                return SendClientMessage(playerid, 0xFF0000FF, "Defina primeiro o ponto 1 da GangZone.");
            }

            OrgDraftAreaPoint[playerid][point][0] = x;
            OrgDraftAreaPoint[playerid][point][1] = y;
            OrgDraftAreaPointSet[playerid][point] = true;
            if(point == ORG_AREA_POINT_FIRST)
            {
                OrgDraftAreaPointSet[playerid][ORG_AREA_POINT_SECOND] = false;
                OrgDraft[playerid][minx] = x;
                OrgDraft[playerid][miny] = y;
                OrgDraft[playerid][minx_set] = true;
                OrgDraft[playerid][miny_set] = true;
                OrgDraft[playerid][maxx_set] = false;
                OrgDraft[playerid][maxy_set] = false;
                OrgDraft[playerid][areaok] = false;
            }
            else
            {
                new Float:firstX =
                    OrgDraftAreaPoint[playerid][ORG_AREA_POINT_FIRST][0];
                new Float:firstY =
                    OrgDraftAreaPoint[playerid][ORG_AREA_POINT_FIRST][1];
                OrgDraft[playerid][minx] = x < firstX ? x : firstX;
                OrgDraft[playerid][miny] = y < firstY ? y : firstY;
                OrgDraft[playerid][maxx] = x > firstX ? x : firstX;
                OrgDraft[playerid][maxy] = y > firstY ? y : firstY;
                OrgDraft[playerid][minx_set] = true;
                OrgDraft[playerid][miny_set] = true;
                OrgDraft[playerid][maxx_set] = true;
                OrgDraft[playerid][maxy_set] = true;
                OrgDraft[playerid][areaok] =
                    OrgDraft[playerid][minx] < OrgDraft[playerid][maxx] &&
                    OrgDraft[playerid][miny] < OrgDraft[playerid][maxy];
            }

            OrgHPosition[playerid] = false;
            OrgHAction[playerid] = 0;
            if(OrgDraft[playerid][areaok])
            {
                if(!OrgUpdateDraftGangZone(playerid))
                    SendClientMessage(playerid, 0xFF0000FF, "A area foi definida, mas nao foi possivel exibir a GangZone de visualizacao.");
                else
                    SendClientMessage(playerid, 0x33AA33FF, "GangZone criada com a cor selecionada. Confira os pontos em /orgconfig.");
            }
            else if(point == ORG_AREA_POINT_FIRST)
            {
                OrgUpdateDraftGangZone(playerid);
                SendClientMessage(playerid, 0x33AA33FF, "Ponto 1 capturado. Agora defina o ponto oposto da GangZone.");
            }
            else
            {
                OrgUpdateDraftGangZone(playerid);
                SendClientMessage(playerid, 0xFF0000FF, "Pontos invalidos. Escolha um canto oposto com X e Y diferentes.");
            }
            return 1;
        }

        if(OrgHAction[playerid] == ORG_ACTION_WEAPON_PICKUP)
        {
            OrgPendingPickupPos[playerid][0] = x;
            OrgPendingPickupPos[playerid][1] = y;
            OrgPendingPickupPos[playerid][2] = z;
            OrgPendingPickupPos[playerid][3] = a;
            OrgPendingPickupWorld[playerid] = GetPlayerVirtualWorld(playerid);
            OrgPendingPickupInterior[playerid] = GetPlayerInterior(playerid);
            OrgHPosition[playerid] = false;
            OrgHAction[playerid] = 0;
            SendClientMessage(playerid, 0x33AA33FF,
                "Local capturado. Configure quantas armas ficarao neste pickup.");
            return OrgShowPickupItemConfig(playerid);
        }

        if(OrgHAction[playerid] == ORG_ACTION_VEHICLE_PICKUP)
        {
            OrgPendingPickupPos[playerid][0] = x;
            OrgPendingPickupPos[playerid][1] = y;
            OrgPendingPickupPos[playerid][2] = z;
            OrgPendingPickupPos[playerid][3] = a;
            OrgPendingPickupWorld[playerid] = GetPlayerVirtualWorld(playerid);
            OrgPendingPickupInterior[playerid] = GetPlayerInterior(playerid);
            OrgHPosition[playerid] = false;
            OrgHAction[playerid] = 0;
            SendClientMessage(playerid, 0x33AA33FF,
                "Local capturado. Configure quantos veiculos ficarao neste pickup.");
            return OrgShowPickupItemConfig(playerid);
        }

        if(OrgHAction[playerid] == ORG_ACTION_INFO_PICKUP)
        {
            new org = OrgSelected[playerid] == -1 ? TotalOrgs : OrgSelected[playerid];
            OrgHPosition[playerid] = false;
            OrgHAction[playerid] = 0;
            new slot = OrgAddPickupAt(org, ORG_PICKUP_INFO, 1239, x, y, z,
                a, GetPlayerVirtualWorld(playerid), GetPlayerInterior(playerid));
            if(slot == -1)
                return SendClientMessage(playerid, 0xFF0000FF,
                    "Nao foi possivel adicionar o pickup. Limite de pickups atingido.");
            SendClientMessage(playerid, 0x33AA33FF,
                "Pickup de informacoes criado no local e dimensao capturados.");
            return OrgShowPickupManager(playerid);
        }

        if(OrgHAction[playerid] == ORG_ACTION_ICON_PICKUP)
        {
            new org = OrgEditing[playerid] ? OrgSelected[playerid] : TotalOrgs;
            OrgHPosition[playerid] = false;
            OrgHAction[playerid] = 0;
            new slot = OrgAddPickup(org, ORG_PICKUP_ICON,
                OrgSelectedPickupModel[playerid]);
            if(slot == -1)
            {
                OrgPendingPickupType[playerid] = 0;
                return SendClientMessage(playerid, 0xFF0000FF,
                    "Nao foi possivel adicionar o icone. Limite de pickups atingido.");
            }
            OrgSetPickupPosition(org, slot, x, y, z, a,
                GetPlayerVirtualWorld(playerid), GetPlayerInterior(playerid));
            OrgPendingPickupType[playerid] = 0;
            SendClientMessage(playerid, 0x33AA33FF,
                "Icone do mapa configurado. Ele sera exibido para os membros da organizacao.");
            return OrgShowPickupManager(playerid);
        }

        if(OrgHAction[playerid] == ORG_ACTION_HQ_ENTRY)
        {
            if(OrgSelectedInterior[playerid] < 0 ||
               OrgSelectedInterior[playerid] >= sizeof(OrgInteriors))
            {
                OrgHPosition[playerid] = false;
                OrgHAction[playerid] = 0;
                return SendClientMessage(playerid, 0xFF0000FF,
                    "Selecione primeiro o interior do HQ.");
            }

            new org = OrgEditing[playerid] ? OrgSelected[playerid] : TotalOrgs;
            if(org < 0 || org >= MAX_ORGS)
            {
                OrgHPosition[playerid] = false;
                OrgHAction[playerid] = 0;
                return SendClientMessage(playerid, 0xFF0000FF,
                    "Organizacao invalida para configurar a entrada do HQ.");
            }

            new slot = -1;
            for(new i = 0; i < OrgPickupCount[org]; i++)
            {
                if(OrgPickup[org][i][pickupactive] &&
                   OrgPickup[org][i][pickuptype] == ORG_PICKUP_HQ)
                {
                    slot = i;
                    break;
                }
            }
            if(slot == -1)
                slot = OrgAddPickup(org, ORG_PICKUP_HQ, 1272);
            if(slot == -1)
            {
                OrgHPosition[playerid] = false;
                OrgHAction[playerid] = 0;
                return SendClientMessage(playerid, 0xFF0000FF,
                    "Nao foi possivel salvar a entrada do HQ. Limite de pickups atingido.");
            }

            OrgDraft[playerid][hq_entryx] = x;
            OrgDraft[playerid][hq_entryy] = y;
            OrgDraft[playerid][hq_entryz] = z;
            OrgDraft[playerid][hq_entrya] = a;
            OrgDraft[playerid][hq_entry_interior] = GetPlayerInterior(playerid);
            OrgDraft[playerid][hq_entry_virtualworld] =
                GetPlayerVirtualWorld(playerid);
            OrgDraft[playerid][hq_interior] =
                OrgInteriors[OrgSelectedInterior[playerid]][org_interior_id];
            OrgDraft[playerid][hq_virtualworld] =
                ORG_HQ_VIRTUALWORLD_BASE + org + 1;
            OrgDraft[playerid][hq_exitx] =
                OrgInteriors[OrgSelectedInterior[playerid]][interiorpos][0];
            OrgDraft[playerid][hq_exity] =
                OrgInteriors[OrgSelectedInterior[playerid]][interiorpos][1];
            OrgDraft[playerid][hq_exitz] =
                OrgInteriors[OrgSelectedInterior[playerid]][interiorpos][2];
            OrgDraft[playerid][hq_exita] =
                OrgInteriors[OrgSelectedInterior[playerid]][interiorpos][3];
            OrgDraft[playerid][hqok] = true;
            OrgSetPickupPosition(org, slot, x, y, z, a,
                GetPlayerVirtualWorld(playerid), GetPlayerInterior(playerid));
            OrgHPosition[playerid] = false;
            OrgHAction[playerid] = 0;
            SendClientMessage(playerid, 0x33AA33FF,
                "Entrada externa capturada. O HQ sera aberto no interior selecionado.");
            return OrgShowPickupManager(playerid);
        }
    }

    if(GetPlayerState(playerid) == PLAYER_STATE_DRIVER &&
       (((newkeys & KEY_CROUCH) && !(oldkeys & KEY_CROUCH)) ||
        ((newkeys & KEY_CTRL_BACK) && !(oldkeys & KEY_CTRL_BACK))) &&
       !OrgHPosition[playerid] && OrgTryStoreVehicleAtPickup(playerid))
        return 1;

    if((newkeys & KEY_SECONDARY_ATTACK) &&
       !(oldkeys & KEY_SECONDARY_ATTACK))
    {
        for(new hq = 0; hq < TotalOrgs; hq++)
        {
            if(!OrgData[hq][hqok] ||
               GetPlayerInterior(playerid) != OrgData[hq][hq_interior] ||
               GetPlayerVirtualWorld(playerid) != OrgData[hq][hq_virtualworld] ||
               !IsPlayerInRangeOfPoint(playerid, 2.0,
                   OrgData[hq][hq_exitx], OrgData[hq][hq_exity],
                   OrgData[hq][hq_exitz]))
                continue;

            SetPlayerInterior(playerid, OrgData[hq][hq_entry_interior]);
            SetPlayerVirtualWorld(playerid,
                OrgData[hq][hq_entry_virtualworld]);
            SetPlayerPos(playerid, OrgData[hq][hq_entryx],
                OrgData[hq][hq_entryy], OrgData[hq][hq_entryz]);
            SetPlayerFacingAngle(playerid, OrgData[hq][hq_entrya]);
            return 1;
        }

        new org = PlayerOrgID[playerid];
        if(OrgIsValidOrg(org) && OrgData[org][hqok] &&
           GetPlayerInterior(playerid) == OrgData[org][hq_entry_interior] &&
           GetPlayerVirtualWorld(playerid) ==
               OrgData[org][hq_entry_virtualworld] &&
           IsPlayerInRangeOfPoint(playerid, 2.0,
               OrgData[org][hq_entryx], OrgData[org][hq_entryy],
               OrgData[org][hq_entryz]))
        {
            SetPlayerInterior(playerid, OrgData[org][hq_interior]);
            SetPlayerVirtualWorld(playerid, OrgData[org][hq_virtualworld]);
            SetPlayerPos(playerid, OrgData[org][hq_exitx],
                OrgData[org][hq_exity], OrgData[org][hq_exitz]);
            SetPlayerFacingAngle(playerid, OrgData[org][hq_exita]);
            return 1;
        }

        for(new otherOrg = 0; otherOrg < TotalOrgs; otherOrg++)
        {
            if(!OrgData[otherOrg][hqok] ||
               GetPlayerInterior(playerid) !=
                   OrgData[otherOrg][hq_entry_interior] ||
               GetPlayerVirtualWorld(playerid) !=
                   OrgData[otherOrg][hq_entry_virtualworld] ||
               !IsPlayerInRangeOfPoint(playerid, 2.0,
                   OrgData[otherOrg][hq_entryx],
                   OrgData[otherOrg][hq_entryy],
                   OrgData[otherOrg][hq_entryz]))
                continue;

            if(OrgIsAdmin(playerid))
            {
                SetPlayerInterior(playerid,
                    OrgData[otherOrg][hq_interior]);
                SetPlayerVirtualWorld(playerid,
                    OrgData[otherOrg][hq_virtualworld]);
                SetPlayerPos(playerid, OrgData[otherOrg][hq_exitx],
                    OrgData[otherOrg][hq_exity],
                    OrgData[otherOrg][hq_exitz]);
                SetPlayerFacingAngle(playerid,
                    OrgData[otherOrg][hq_exita]);
                return 1;
            }
            return SendClientMessage(playerid, 0xFF0000FF,
                "Somente membros ou administradores podem entrar no HQ.");
        }
    }

    if((newkeys & KEY_YES) && !(oldkeys & KEY_YES))
    {
        for(new org = 0; org < TotalOrgs; org++)
        {
            for(new slot = 0; slot < OrgPickupCount[org]; slot++)
            {
                if(!OrgPickup[org][slot][pickupactive])
                    continue;
                if(GetPlayerVirtualWorld(playerid) !=
                       OrgPickup[org][slot][pickup_world] ||
                   GetPlayerInterior(playerid) !=
                       OrgPickup[org][slot][pickup_interior])
                    continue;
                if(IsPlayerInRangeOfPoint(playerid, 2.0,
                    OrgPickup[org][slot][pickuppos][0],
                    OrgPickup[org][slot][pickuppos][1],
                    OrgPickup[org][slot][pickuppos][2]))
                {
                    if(OrgPickup[org][slot][pickuptype] == ORG_PICKUP_WEAPON)
                    {
                        return 1;
                    }
                    if(OrgPickup[org][slot][pickuptype] == ORG_PICKUP_VEHICLE)
                    {
                        if(!OrgIsMember(playerid, org))
                            return SendClientMessage(playerid, 0xFF0000FF,
                                "Somente membros desta organizacao podem usar este pickup.");
                        return OrgShowVehicleMenu(playerid, org, slot);
                    }
                    if(OrgPickup[org][slot][pickuptype] == ORG_PICKUP_INFO)
                    {
                        if(!OrgIsMember(playerid, org) &&
                           !OrgIsAdmin(playerid))
                            return SendClientMessage(playerid, 0xFF0000FF,
                                "Somente membros ou administradores podem usar o INFO ORG.");
                        new string[512];
                        format(string, sizeof(string),
                            "{F97804}Opcao\t{F97804}Descricao\n{FFFFFF}Informacoes\tDados da organizacao\nMembros\tLista de membros\nCofre\tAcessar cofres");
                        ShowPlayerDialog(playerid, DIALOG_ORG_INFO_MENU, DIALOG_STYLE_TABLIST_HEADERS,
                            "{F97804}INFO ORG", string,
                            "Selecionar", "Fechar");
                        OrgSelected[playerid] = org;
                        return 1;
                    }
                }
            }
        }
    }
    return 1;
}

hook OnPlayerInteriorChange(playerid, newinteriorid, oldinteriorid)
{
    for(new org = 0; org < TotalOrgs; org++)
    {
        if(!OrgData[org][hqok] ||
           oldinteriorid != OrgData[org][hq_interior] ||
           GetPlayerVirtualWorld(playerid) != OrgData[org][hq_virtualworld] ||
           newinteriorid == OrgData[org][hq_interior])
            continue;

        SetPlayerInterior(playerid, OrgData[org][hq_entry_interior]);
        SetPlayerVirtualWorld(playerid, OrgData[org][hq_entry_virtualworld]);
        break;
    }
    return 1;
}

hook OnPlayerDisconnect(playerid, reason)
{
    if(OrgWeaponPickupCooldownTimer[playerid] != 0)
        KillTimer(OrgWeaponPickupCooldownTimer[playerid]);
    OrgWeaponPickupCooldownTimer[playerid] = 0;
    OrgWeaponPickupCooldownUntil[playerid] = 0;
    OrgResetDraft(playerid);
    OrgInvite[playerid] = -1;
    OrgInviteFrom[playerid] = -1;
    OrgSpawnChoicePending[playerid] = false;
    if(PlayerOrgID[playerid] >= 0 && PlayerOrgID[playerid] < TotalOrgs)
    {
        new org = PlayerOrgID[playerid];
        if(OrgLeader[org] == playerid)
            OrgLeader[org] = -1;
    }
    PlayerOrgID[playerid] = -1;
    PlayerOrgRank[playerid] = -1;
    return 1;
}

hook OnPlayerConnect(playerid)
{
    OrgWeaponPickupCooldownTimer[playerid] = 0;
    OrgWeaponPickupCooldownUntil[playerid] = 0;
    OrgClearPlayerMapIcons(playerid);
    OrgResetDraft(playerid);
    PlayerOrgID[playerid] = -1;
    PlayerOrgRank[playerid] = -1;
    PlayerOriginalSkin[playerid] = -1;
    OrgSpawnChoicePending[playerid] = false;
    if(OrgDatabaseReady)
    {
        for(new org = 0; org < TotalOrgs; org++)
        {
            if(OrgData[org][gangzoneid] != -1)
                GangZoneShowForPlayer(playerid, OrgData[org][gangzoneid],
                    OrgGangZoneDisplayColor(OrgData[org][orgcolor]));
        }
        OrgRefreshPlayerMapIcons(playerid);
    }
    return 1;
}

hook OnVehicleDeath(vehicleid, killerid)
{
    OrgFreeVehicle(vehicleid);
    return 1;
}

stock OrgDeleteOrganization(org)
{
    if(!OrgIsValidOrg(org)) return 0;
    new dbid = OrgData[org][idorg];
    new query[128];
    mysql_format(ConnectSql, query, sizeof(query),
        "DELETE FROM organizations WHERE id = %d LIMIT 1", dbid);
    if(!OrgDatabaseExec(query))
        return 0;

    for(new playerid = 0; playerid < MAX_PLAYERS; playerid++)
    {
        if(OrgEditing[playerid] && OrgSelected[playerid] == org)
            OrgResetDraft(playerid);
        if(!IsPlayerConnected(playerid)) continue;
        if(PlayerOrgID[playerid] == org)
        {
            OrgClearPlayerMapIcons(playerid);
            PlayerOrgID[playerid] = -1;
            PlayerOrgRank[playerid] = -1;
            PlayerOriginalSkin[playerid] = -1;
            Player[playerid][DB_SKIN] = ORG_CIVIL_SKIN;
            SetPlayerSkin(playerid, ORG_CIVIL_SKIN);
        }
        else if(PlayerOrgID[playerid] > org)
            PlayerOrgID[playerid]--;
        if(OrgSelected[playerid] == org) OrgSelected[playerid] = -1;
        else if(OrgSelected[playerid] > org) OrgSelected[playerid]--;
    }

    if(OrgData[org][gangzoneid] != -1)
    {
        GangZoneHideForAll(OrgData[org][gangzoneid]);
        GangZoneDestroy(OrgData[org][gangzoneid]);
    }
    for(new slot = 0; slot < OrgPickupCount[org]; slot++)
    {
        if(OrgPickup[org][slot][org_pickup_id] != -1)
            DestroyDynamicPickup(OrgPickup[org][slot][org_pickup_id]);
        if(OrgPickup[org][slot][org_pickup_label_id] != -1)
            DestroyDynamic3DTextLabel(
                STREAMER_TAG_3D_TEXT_LABEL:OrgPickup[org][slot][org_pickup_label_id]);
    }
    for(new slot = 0; slot < OrgVehicleCount[org]; slot++)
    {
        new vehicleid = OrgVehicle[org][slot][org_vehicle_id];
        if(vehicleid != INVALID_VEHICLE_ID && IsValidVehicle(vehicleid))
            DestroyVehicle(vehicleid);
    }

    for(new destination = org; destination < TotalOrgs - 1; destination++)
    {
        new source = destination + 1;
        for(new cell = 0; cell < sizeof(OrgData[]); cell++)
            OrgData[destination][E_ORG_DATA:cell] =
                OrgData[source][E_ORG_DATA:cell];
        OrgCofferEnabled[destination] = OrgCofferEnabled[source];
        OrgCofferCount[destination] = OrgCofferCount[source];
        OrgCofferRevision[destination] = OrgCofferRevision[source];
        OrgLeader[destination] = OrgLeader[source];
        OrgLeaderAccount[destination] = OrgLeaderAccount[source];
        OrgRankCount[destination] = OrgRankCount[source];
        OrgMemberCount[destination] = OrgMemberCount[source];
        OrgPickupCount[destination] = OrgPickupCount[source];
        OrgVehicleCount[destination] = OrgVehicleCount[source];
        for(new cell = 0; cell < sizeof(OrgPickup[]); cell++)
            OrgPickup[destination][cell] = OrgPickup[source][cell];
        for(new cell = 0; cell < sizeof(OrgVehicle[]); cell++)
            OrgVehicle[destination][cell] = OrgVehicle[source][cell];
        for(new rank = 0; rank < MAX_ORG_RANKS; rank++)
        {
            OrgRankSkin[destination][rank] = OrgRankSkin[source][rank];
            format(OrgRankName[destination][rank], 32, "%s",
                OrgRankName[source][rank]);
        }
        for(new member = 0; member < MAX_ORG_MEMBERS; member++)
        {
            OrgMemberAccount[destination][member] = OrgMemberAccount[source][member];
            OrgMemberRank[destination][member] = OrgMemberRank[source][member];
            OrgMemberJoinedAt[destination][member] = OrgMemberJoinedAt[source][member];
            OrgMemberJoinedYear[destination][member] = OrgMemberJoinedYear[source][member];
            OrgMemberJoinedMonth[destination][member] = OrgMemberJoinedMonth[source][member];
            OrgMemberJoinedDay[destination][member] = OrgMemberJoinedDay[source][member];
            OrgMemberJoinedHour[destination][member] = OrgMemberJoinedHour[source][member];
            OrgMemberJoinedMinute[destination][member] = OrgMemberJoinedMinute[source][member];
            OrgMemberJoinedSecond[destination][member] = OrgMemberJoinedSecond[source][member];
            format(OrgMemberName[destination][member], MAX_PLAYER_NAME + 1,
                "%s", OrgMemberName[source][member]);
        }
        for(new coffer = 0; coffer < MAX_ORG_COFFER; coffer++)
        {
            OrgCofferType[destination][coffer] = OrgCofferType[source][coffer];
            format(OrgCofferName[destination][coffer], 32, "%s",
                OrgCofferName[source][coffer]);
            for(new slot = 0; slot < MAX_COFFER_SLOTS; slot++)
            {
                OrgCofferSlotItem[destination][coffer][slot] =
                    OrgCofferSlotItem[source][coffer][slot];
                OrgCofferSlotQuantity[destination][coffer][slot] =
                    OrgCofferSlotQuantity[source][coffer][slot];
            }
            for(new member = 0; member < MAX_ORG_MEMBERS; member++)
                OrgCofferPermission[destination][coffer][member] =
                    OrgCofferPermission[source][coffer][member];
        }
    }

    TotalOrgs--;
    new last = TotalOrgs;
    for(new cell = 0; cell < sizeof(OrgData[]); cell++)
        OrgData[last][E_ORG_DATA:cell] = 0;
    OrgData[last][gangzoneid] = -1;
    OrgCofferEnabled[last] = false;
    OrgCofferCount[last] = 0;
    OrgCofferRevision[last]++;
    OrgLeader[last] = -1;
    OrgLeaderAccount[last] = -1;
    OrgRankCount[last] = 0;
    OrgMemberCount[last] = 0;
    OrgPickupCount[last] = 0;
    OrgVehicleCount[last] = 0;
    for(new slot = 0; slot < MAX_ORG_PICKUPS; slot++)
    {
        for(new cell = 0; cell < sizeof(OrgPickup[]); cell++)
            OrgPickup[last][slot][E_ORG_PICKUP:cell] = 0;
        OrgPickup[last][slot][org_pickup_id] = -1;
        OrgPickup[last][slot][org_pickup_label_id] = -1;
    }
    for(new slot = 0; slot < MAX_ORG_VEHICLES; slot++)
    {
        for(new cell = 0; cell < sizeof(OrgVehicle[]); cell++)
            OrgVehicle[last][slot][E_ORG_VEHICLE:cell] = 0;
        OrgVehicle[last][slot][org_vehicle_id] = INVALID_VEHICLE_ID;
    }
    for(new rank = 0; rank < MAX_ORG_RANKS; rank++)
    {
        OrgRankName[last][rank][0] = '\0';
        OrgRankSkin[last][rank] = 0;
    }
    for(new member = 0; member < MAX_ORG_MEMBERS; member++)
    {
        OrgMemberAccount[last][member] = 0;
        OrgMemberRank[last][member] = -1;
        OrgMemberJoinedAt[last][member] = 0;
        OrgMemberName[last][member][0] = '\0';
    }
    for(new coffer = 0; coffer < MAX_ORG_COFFER; coffer++)
    {
        OrgCofferType[last][coffer] = 0;
        OrgCofferName[last][coffer][0] = '\0';
        for(new slot = 0; slot < MAX_COFFER_SLOTS; slot++)
        {
            OrgCofferSlotItem[last][coffer][slot] = 0;
            OrgCofferSlotQuantity[last][coffer][slot] = 0;
        }
        for(new member = 0; member < MAX_ORG_MEMBERS; member++)
            OrgCofferPermission[last][coffer][member] = false;
    }
    foreach(new playerid : Player)
        OrgRefreshPlayerMapIcons(playerid);
    return 1;
}

CMD:excluirorg(playerid, const params[])
{
    if(!OrgDatabaseReady)
        return SendClientMessage(playerid, 0xFF0000FF,
            "Os dados das organizacoes ainda nao foram carregados do MySQL.");
    if(!OrgIsHighAdmin(playerid))
        return SendClientMessage(playerid, 0xFF0000FF,
            "Somente administradores de nivel alto ou maximo podem excluir organizacoes.");
    new orgid;
    if(sscanf(params, "i", orgid))
        return SendClientMessage(playerid, 0xFF0000FF,
            "Uso: /excluirorg [ID da organizacao]");
    new org = OrgDatabaseFindIndex(orgid);
    if(org == -1)
        return SendClientMessage(playerid, 0xFF0000FF,
            "Organizacao inexistente.");
    if(!OrgDeleteOrganization(org))
        return SendClientMessage(playerid, 0xFF0000FF,
            "Falha ao excluir a organizacao no MySQL; nenhum sucesso foi confirmado.");
    SendClientMessage(playerid, 0x33AA33FF,
        "Organizacao e dados relacionados excluidos com sucesso.");
    return 1;
}

CMD:createorg(playerid)
{
    if(!OrgDatabaseReady)
        return SendClientMessage(playerid, 0xFF0000FF,
            "Os dados das organizacoes ainda nao foram carregados do MySQL.");
    if(!OrgIsHighAdmin(playerid))
        return SendClientMessage(playerid, 0xFF0000FF,
            "Somente administradores de nivel alto ou maximo podem criar organizacoes.");
    OrgShowMain(playerid);
    return 1;
}

CMD:orgs(playerid)
{
    if(!OrgDatabaseReady)
        return SendClientMessage(playerid, 0xFF0000FF,
            "Os dados das organizacoes ainda nao foram carregados do MySQL.");
    return OrgShowOrgList(playerid);
}

CMD:orgconfig(playerid)
{
    if(!OrgDatabaseReady)
        return SendClientMessage(playerid, 0xFF0000FF,
            "Os dados das organizacoes ainda nao foram carregados do MySQL.");
    if(!OrgIsHighAdmin(playerid))
        return SendClientMessage(playerid, 0xFF0000FF,
            "Somente administradores de nivel alto ou maximo podem configurar organizacoes.");
    OrgHPosition[playerid] = false;
    OrgHAction[playerid] = 0;
    if(OrgDraftActive[playerid])
        return OrgShowConfig(playerid);
    if(TotalOrgs <= 0)
    {
        SendClientMessage(playerid, 0xFF0000FF,
            "Ainda nao existem organizacoes criadas para editar.");
        return OrgShowMain(playerid);
    }
    return OrgShowEditList(playerid);
}

CMD:darlider(playerid, const params[])
{
    if(!OrgIsHighAdmin(playerid))
        return SendClientMessage(playerid, 0xFF0000FF,
            "Somente administradores de nivel alto ou maximo podem definir lideres.");
    new orgid, targetid;
    if(sscanf(params, "ii", orgid, targetid))
        return SendClientMessage(playerid, 0xFF0000FF,
            "Uso: /darlider [IDORG] [ID PLAYER]");
    new org = OrgDatabaseFindIndex(orgid);
    if(!OrgIsValidOrg(org))
        return SendClientMessage(playerid, 0xFF0000FF, "Organizacao inexistente.");
    if(!IsPlayerConnected(targetid))
        return SendClientMessage(playerid, 0xFF0000FF, "Jogador invalido ou desconectado.");
    if(OrgLeaderAccount[org] != -1 &&
       OrgLeaderAccount[org] != Player[targetid][DB_ID])
        return SendClientMessage(playerid, 0xFF0000FF, "Esta organizacao ja possui lider.");
    if(OrgRankCount[org] < 1)
        return SendClientMessage(playerid, 0xFF0000FF, "Esta organizacao nao possui cargos configurados.");
    if(PlayerOrgID[targetid] != -1 && PlayerOrgID[targetid] != org)
        return SendClientMessage(playerid, 0xFF0000FF,
            "O jogador ja pertence a outra organizacao.");
    new bool:wasMember = PlayerOrgID[targetid] == org;
    if(PlayerOrgID[targetid] == -1)
    {
        if(PlayerOriginalSkin[targetid] < 0)
            PlayerOriginalSkin[targetid] = Player[targetid][DB_SKIN];
        PlayerOrgID[targetid] = org;
    }
    new previousLeaderAccount = OrgLeaderAccount[org];
    OrgLeaderAccount[org] = Player[targetid][DB_ID];
    if(OrgVaultAddMember(targetid, org, 0) == -1)
    {
        OrgLeaderAccount[org] = previousLeaderAccount;
        if(!wasMember)
        {
            PlayerOrgID[targetid] = -1;
            PlayerOrgRank[targetid] = -1;
        }
        return SendClientMessage(playerid, 0xFF0000FF,
            "Nao foi possivel registrar o membro da organizacao.");
    }
    OrgLeader[org] = targetid;
    if(previousLeaderAccount == -1)
    {
        new memberSlot = OrgVaultFindMemberSlot(org,
            Player[targetid][DB_ID]);
        if(memberSlot != -1)
        {
            for(new coffer = 0; coffer < OrgCofferCount[org]; coffer++)
            {
                if(OrgCofferType[org][coffer] == ORG_COFFER_LEADERS ||
                   OrgCofferType[org][coffer] == ORG_COFFER_MANAGERS ||
                   OrgCofferType[org][coffer] == ORG_COFFER_PRIVATE ||
                   OrgCofferType[org][coffer] == ORG_COFFER_CUSTOM)
                    OrgCofferPermission[org][coffer][memberSlot] = true;
            }
            if(!OrgPersistAllCofferPermissions(org, memberSlot))
            {
                OrgDatabaseReady = false;
                return SendClientMessage(playerid, 0xFF0000FF,
                    "Lider registrado, mas houve falha ao salvar acessos dos cofres. Operacoes de organizacao foram bloqueadas.");
            }
        }
    }
    OrgApplyRankSkin(targetid, org, 0);
    OrgRefreshPlayerMapIcons(targetid);
    SendClientMessage(targetid, 0x33AA33FF,
        "Voce foi definido como lider da organizacao.");
    if(!OrgTeleportToHQEntry(targetid, org))
        SendClientMessage(targetid, 0xFFCC00FF,
            "A entrada do HQ ainda nao foi configurada; nao foi possivel teleportar voce.");
    else
        SendClientMessage(targetid, 0x33AA33FF,
            "Voce foi levado para a entrada do HQ.");
    if(playerid != targetid)
        SendClientMessage(playerid, 0x33AA33FF, "Lider definido com sucesso.");
    return 1;
}

CMD:removerlider(playerid, const params[])
{
    if(!OrgIsHighAdmin(playerid))
        return SendClientMessage(playerid, 0xFF0000FF,
            "Somente administradores de nivel alto ou maximo podem remover lideres.");

    new orgid, targetid;
    if(sscanf(params, "ii", orgid, targetid))
        return SendClientMessage(playerid, 0xFF0000FF,
            "Uso: /removerlider [IDORG] [ID PLAYER]");

    new org = OrgDatabaseFindIndex(orgid);
    if(!OrgIsValidOrg(org))
        return SendClientMessage(playerid, 0xFF0000FF,
            "Organizacao inexistente.");
    if(!IsPlayerConnected(targetid))
        return SendClientMessage(playerid, 0xFF0000FF,
            "Jogador invalido ou desconectado.");
    if(OrgLeader[org] != targetid || PlayerOrgID[targetid] != org)
        return SendClientMessage(playerid, 0xFF0000FF,
            "Esse jogador nao e o lider desta organizacao.");

    if(OrgRankCount[org] > 0)
    {
        if(!OrgApplyRankSkin(targetid, org, OrgRankCount[org] - 1))
            return SendClientMessage(playerid, 0xFF0000FF,
                "Falha ao salvar a alteracao de cargo no MySQL.");
    }
    OrgLeader[org] = -1;
    OrgLeaderAccount[org] = -1;
    SendClientMessage(targetid, 0xFFCC00FF,
        "Sua lideranca foi removida; voce continua como membro da organizacao.");
    if(playerid != targetid)
        SendClientMessage(playerid, 0x33AA33FF, "Lider removido com sucesso.");
    return 1;
}

CMD:removerporg(playerid, const params[])
{
    if(!OrgIsHighAdmin(playerid))
        return SendClientMessage(playerid, 0xFF0000FF,
            "Somente administradores de nivel alto ou maximo podem remover membros completamente.");

    new orgid, targetid;
    if(sscanf(params, "ii", orgid, targetid))
        return SendClientMessage(playerid, 0xFF0000FF,
            "Uso: /removerporg [IDORG] [ID PLAYER]");

    new org = OrgDatabaseFindIndex(orgid);
    if(!OrgIsValidOrg(org))
        return SendClientMessage(playerid, 0xFF0000FF,
            "Organizacao inexistente.");
    if(!IsPlayerConnected(targetid))
        return SendClientMessage(playerid, 0xFF0000FF,
            "Jogador invalido ou desconectado.");
    if(PlayerOrgID[targetid] != org)
        return SendClientMessage(playerid, 0xFF0000FF,
            "Esse jogador nao pertence a organizacao informada.");
    if(!OrgRemoveMember(targetid))
        return SendClientMessage(playerid, 0xFF0000FF,
            "Nao foi possivel remover o jogador da organizacao.");

    SendClientMessage(targetid, 0xFF0000FF,
        "Voce foi removido completamente da organizacao.");
    if(playerid != targetid)
        SendClientMessage(playerid, 0x33AA33FF,
            "Jogador removido completamente da organizacao.");
    return 1;
}

CMD:convidar(playerid, const params[])
{
    new org = PlayerOrgID[playerid];
    if(!OrgIsMember(playerid, org) || !OrgCanManageMember(playerid, org))
        return SendClientMessage(playerid, 0xFF0000FF, "Voce nao possui permissao para convidar membros.");
    if(OrgRankCount[org] < 1)
        return SendClientMessage(playerid, 0xFFCC00FF,
            "Peca para algum administrador configurar os cargos da sua organizacao antes de convidar alguem.");
    new targetid;
    if(sscanf(params, "i", targetid))
        return SendClientMessage(playerid, 0xFF0000FF, "Uso: /convidar ID");
    if(!IsPlayerConnected(targetid))
        return SendClientMessage(playerid, 0xFF0000FF, "Jogador invalido.");
    if(PlayerOrgID[targetid] != -1)
        return SendClientMessage(playerid, 0xFF0000FF, "Este jogador ja pertence a uma organizacao.");
    if(OrgInvite[targetid] != -1)
        return SendClientMessage(playerid, 0xFF0000FF, "Este jogador ja possui um convite pendente.");
    OrgInvite[targetid] = org;
    OrgInviteFrom[targetid] = playerid;
    new string[128];
    new colorhex[7];
    OrgColorToHex((OrgData[org][orgcolor] >>> 8) & 0xFFFFFF,
        colorhex, sizeof(colorhex), 6);
    format(string, sizeof(string),
        "Voce recebeu convite da organizacao {%s}%s{FFFFFF}.",
        colorhex, OrgData[org][nameorg]);
    ShowPlayerDialog(targetid, DIALOG_ORG_INVITE, DIALOG_STYLE_MSGBOX,
        "{F97804}CONVITE DE ORGANIZACAO", string, "Aceitar", "Recusar");
    SendClientMessage(playerid, 0x33AA33FF, "Convite enviado.");
    return 1;
}

CMD:promover(playerid, const params[])
{
    new org = PlayerOrgID[playerid];
    if(!OrgCanManageMember(playerid, org))
        return SendClientMessage(playerid, 0xFF0000FF, "Voce nao possui permissao para promover.");
    new targetid;
    if(sscanf(params, "i", targetid))
        return SendClientMessage(playerid, 0xFF0000FF, "Uso: /promover ID");
    if(!IsPlayerConnected(targetid) || PlayerOrgID[targetid] != org)
        return SendClientMessage(playerid, 0xFF0000FF, "Este jogador nao pertence a sua organizacao.");
    if(PlayerOrgRank[targetid] <= 0)
        return SendClientMessage(playerid, 0xFF0000FF, "O membro ja esta no maior cargo.");
    if(PlayerOrgRank[playerid] >= PlayerOrgRank[targetid])
        return SendClientMessage(playerid, 0xFF0000FF, "Voce nao pode promover acima do seu cargo.");
    if(!OrgApplyRankSkin(targetid, org, PlayerOrgRank[targetid] - 1))
        return SendClientMessage(playerid, 0xFF0000FF,
            "Falha ao salvar a promocao no MySQL.");
    new rankname[32];
    OrgGetRankName(org, PlayerOrgRank[targetid], rankname, sizeof(rankname));
    SendClientMessage(targetid, 0x33AA33FF, "Voce foi promovido.");
    SendClientMessage(playerid, 0x33AA33FF, "Membro promovido.");
    return 1;
}

CMD:demitir(playerid, const params[])
{
    new org = PlayerOrgID[playerid];
    if(!OrgCanManageMember(playerid, org))
        return SendClientMessage(playerid, 0xFF0000FF, "Voce nao possui permissao para demitir.");
    new targetid;
    if(sscanf(params, "i", targetid))
        return SendClientMessage(playerid, 0xFF0000FF, "Uso: /demitir ID");
    if(!IsPlayerConnected(targetid) || PlayerOrgID[targetid] != org)
        return SendClientMessage(playerid, 0xFF0000FF, "Este jogador nao pertence a sua organizacao.");
    if(OrgLeader[org] == targetid)
        return SendClientMessage(playerid, 0xFF0000FF, "O lider nao pode ser demitido.");
    if(PlayerOrgRank[playerid] >= PlayerOrgRank[targetid])
        return SendClientMessage(playerid, 0xFF0000FF, "Voce nao pode demitir este cargo.");
    if(!OrgRemoveMember(targetid))
        return SendClientMessage(playerid, 0xFF0000FF,
            "Falha ao remover o membro do MySQL.");
    SendClientMessage(targetid, 0xFF0000FF, "Voce foi removido da organizacao.");
    SendClientMessage(playerid, 0x33AA33FF, "Membro demitido.");
    return 1;
}

CMD:sedemitirorg(playerid)
{
    new org = PlayerOrgID[playerid];
    if(!OrgIsMember(playerid, org))
        return SendClientMessage(playerid, 0xFF0000FF, "Voce nao pertence a uma organizacao.");
    if(OrgLeader[org] == playerid)
        return SendClientMessage(playerid, 0xFF0000FF, "O lider nao pode sair sem transferir ou remover a lideranca.");
    if(!OrgRemoveMember(playerid))
        return SendClientMessage(playerid, 0xFF0000FF,
            "Falha ao sair da organizacao no MySQL.");
    SendClientMessage(playerid, 0x33AA33FF, "Voce saiu da organizacao.");
    return 1;
}

CMD:cofreconfig(playerid)
{
    if(!OrgDatabaseReady)
        return SendClientMessage(playerid, 0xFF0000FF,
            "Os dados das organizacoes ainda nao foram carregados do MySQL.");
    new org = PlayerOrgID[playerid];
    if(OrgIsAdmin(playerid))
        return OrgShowCofferOrgList(playerid);
    if(!OrgCanManageCoffers(playerid, org))
        return SendClientMessage(playerid, 0xFF0000FF,
            "Somente o lider ou um administrador pode configurar os cofres.");
    OrgSelected[playerid] = org;
    return OrgShowCofferConfig(playerid);
}
