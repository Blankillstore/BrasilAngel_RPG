#include <YSI_Coding\y_hooks>

#define ORG_DB_CHILD_LOADS (7)

hook OnGameModeInit()
{
    OrgDatabaseReady = false;
    OrgDatabaseLoadFailed = false;
    OrgDatabasePendingLoads = 0;
    OrgDatabaseNextID = 1;
    mysql_tquery(ConnectSql,
        "SELECT id, name, required_level, treasury, region, color, min_x, min_y, max_x, max_y, area_enabled, hq_interior, hq_virtual_world, entry_interior, entry_virtual_world, entry_x, entry_y, entry_z, entry_angle, exit_x, exit_y, exit_z, exit_angle, hq_enabled, coffers_enabled FROM organizations ORDER BY id ASC",
        "OnOrganizationsLoaded");
    return 1;
}

stock OrgDatabaseFindIndex(dbid)
{
    if(dbid <= 0) return -1;
    for(new org = 0; org < TotalOrgs; org++)
        if(OrgData[org][idorg] == dbid) return org;
    return -1;
}

stock OrgDatabaseExec(const query[])
{
    mysql_query(ConnectSql, query, false);
    if(mysql_errno(ConnectSql) == 0)
        return 1;
    new error[192];
    mysql_error(error, sizeof(error), ConnectSql);
    printf("[ORG MYSQL] Consulta falhou (%d): %s", mysql_errno(ConnectSql), error);
    return 0;
}

stock OrgPersistOrganizationConfig(org, bool:isNew)
{
    if(org < 0 || org >= MAX_ORGS || OrgData[org][idorg] <= 0 ||
       OrgRankCount[org] < 0 || OrgRankCount[org] > MAX_ORG_RANKS ||
       OrgPickupCount[org] > MAX_ORG_PICKUPS)
        return 0;

    new query[2048];
    if(!OrgDatabaseExec("START TRANSACTION")) return 0;
    if(isNew)
    {
        mysql_format(ConnectSql, query, sizeof(query),
            "INSERT INTO organizations (id, name, required_level, treasury, region, color, min_x, min_y, max_x, max_y, area_enabled, hq_interior, hq_virtual_world, entry_interior, entry_virtual_world, entry_x, entry_y, entry_z, entry_angle, exit_x, exit_y, exit_z, exit_angle, hq_enabled, coffers_enabled) VALUES (%d, '%e', %d, %.2f, '%e', %d, %f, %f, %f, %f, %d, %d, %d, %d, %d, %f, %f, %f, %f, %f, %f, %f, %f, %d, %d)",
            OrgData[org][idorg], OrgData[org][nameorg], OrgData[org][nivelorg],
            OrgData[org][safeorg], OrgData[org][regiaoorg], OrgData[org][orgcolor],
            OrgData[org][minx], OrgData[org][miny], OrgData[org][maxx],
            OrgData[org][maxy], OrgData[org][areaok], OrgData[org][hq_interior],
            OrgData[org][hq_virtualworld], OrgData[org][hq_entry_interior],
            OrgData[org][hq_entry_virtualworld], OrgData[org][hq_entryx],
            OrgData[org][hq_entryy], OrgData[org][hq_entryz], OrgData[org][hq_entrya],
            OrgData[org][hq_exitx], OrgData[org][hq_exity], OrgData[org][hq_exitz],
            OrgData[org][hq_exita], OrgData[org][hqok], OrgCofferEnabled[org]);
    }
    else
    {
        mysql_format(ConnectSql, query, sizeof(query),
            "UPDATE organizations SET name = '%e', required_level = %d, treasury = %.2f, region = '%e', color = %d, min_x = %f, min_y = %f, max_x = %f, max_y = %f, area_enabled = %d, hq_interior = %d, hq_virtual_world = %d, entry_interior = %d, entry_virtual_world = %d, entry_x = %f, entry_y = %f, entry_z = %f, entry_angle = %f, exit_x = %f, exit_y = %f, exit_z = %f, exit_angle = %f, hq_enabled = %d, coffers_enabled = %d WHERE id = %d LIMIT 1",
            OrgData[org][nameorg], OrgData[org][nivelorg], OrgData[org][safeorg],
            OrgData[org][regiaoorg], OrgData[org][orgcolor], OrgData[org][minx],
            OrgData[org][miny], OrgData[org][maxx], OrgData[org][maxy],
            OrgData[org][areaok], OrgData[org][hq_interior],
            OrgData[org][hq_virtualworld], OrgData[org][hq_entry_interior],
            OrgData[org][hq_entry_virtualworld], OrgData[org][hq_entryx],
            OrgData[org][hq_entryy], OrgData[org][hq_entryz], OrgData[org][hq_entrya],
            OrgData[org][hq_exitx], OrgData[org][hq_exity], OrgData[org][hq_exitz],
            OrgData[org][hq_exita], OrgData[org][hqok], OrgCofferEnabled[org],
            OrgData[org][idorg]);
    }
    if(!OrgDatabaseExec(query)) goto org_config_failed;

    mysql_format(ConnectSql, query, sizeof(query),
        "DELETE FROM organization_ranks WHERE org_id = %d", OrgData[org][idorg]);
    if(!OrgDatabaseExec(query)) goto org_config_failed;
    for(new rank = 0; rank < OrgRankCount[org]; rank++)
    {
        mysql_format(ConnectSql, query, sizeof(query),
            "INSERT INTO organization_ranks (org_id, rank_id, name, skin) VALUES (%d, %d, '%e', %d)",
            OrgData[org][idorg], rank, OrgRankName[org][rank], OrgRankSkin[org][rank]);
        if(!OrgDatabaseExec(query)) goto org_config_failed;
    }

    mysql_format(ConnectSql, query, sizeof(query),
        "DELETE FROM organization_pickups WHERE org_id = %d", OrgData[org][idorg]);
    if(!OrgDatabaseExec(query)) goto org_config_failed;
    for(new slot = 0; slot < OrgPickupCount[org]; slot++)
    {
        if(!OrgPickup[org][slot][pickupactive]) continue;
        mysql_format(ConnectSql, query, sizeof(query),
            "INSERT INTO organization_pickups (org_id, slot, type, model, world, interior, x, y, z, angle) VALUES (%d, %d, %d, %d, %d, %d, %f, %f, %f, %f)",
            OrgData[org][idorg], slot, OrgPickup[org][slot][pickuptype],
            OrgPickup[org][slot][pickupmodel], OrgPickup[org][slot][pickup_world],
            OrgPickup[org][slot][pickup_interior], OrgPickup[org][slot][pickuppos][0],
            OrgPickup[org][slot][pickuppos][1], OrgPickup[org][slot][pickuppos][2],
            OrgPickup[org][slot][pickuppos][3]);
        if(!OrgDatabaseExec(query)) goto org_config_failed;
        for(new item = 0; item < OrgPickup[org][slot][pickup_item_count]; item++)
        {
            mysql_format(ConnectSql, query, sizeof(query),
                "INSERT INTO organization_pickup_items (org_id, pickup_slot, item_slot, item_id) VALUES (%d, %d, %d, %d)",
                OrgData[org][idorg], slot, item,
                OrgPickup[org][slot][pickup_items][item]);
            if(!OrgDatabaseExec(query)) goto org_config_failed;
        }
    }
    if(!OrgDatabaseExec("COMMIT")) goto org_config_failed;
    return 1;

org_config_failed:
    mysql_query(ConnectSql, "ROLLBACK", false);
    return 0;
}

stock OrgPersistCoffer(org, coffer)
{
    if(org < 0 || org >= TotalOrgs || coffer < 0 ||
       coffer >= OrgCofferCount[org]) return 0;
    new query[256];
    mysql_format(ConnectSql, query, sizeof(query),
        "INSERT INTO organization_coffers (org_id, coffer_id, name, type) VALUES (%d, %d, '%e', %d) ON DUPLICATE KEY UPDATE name = VALUES(name), type = VALUES(type)",
        OrgData[org][idorg], coffer + 1, OrgCofferName[org][coffer],
        OrgCofferType[org][coffer]);
    return OrgDatabaseExec(query);
}

stock OrgPersistNewCoffer(org, coffer)
{
    if(org < 0 || org >= TotalOrgs || coffer < 0 ||
       coffer >= OrgCofferCount[org]) return 0;
    new query[256];
    if(!OrgDatabaseExec("START TRANSACTION")) return 0;
    mysql_format(ConnectSql, query, sizeof(query),
        "INSERT INTO organization_coffers (org_id, coffer_id, name, type) VALUES (%d, %d, '%e', %d)",
        OrgData[org][idorg], coffer + 1, OrgCofferName[org][coffer],
        OrgCofferType[org][coffer]);
    if(!OrgDatabaseExec(query)) goto new_coffer_failed;
    for(new member = 0; member < MAX_ORG_MEMBERS; member++)
    {
        if(OrgMemberAccount[org][member] <= 0) continue;
        mysql_format(ConnectSql, query, sizeof(query),
            "INSERT INTO organization_coffer_permissions (org_id, coffer_id, player_id, can_access) VALUES (%d, %d, %d, %d)",
            OrgData[org][idorg], coffer + 1, OrgMemberAccount[org][member],
            OrgCofferPermission[org][coffer][member]);
        if(!OrgDatabaseExec(query)) goto new_coffer_failed;
    }
    if(!OrgDatabaseExec("COMMIT")) goto new_coffer_failed;
    return 1;
new_coffer_failed:
    mysql_query(ConnectSql, "ROLLBACK", false);
    return 0;
}

stock OrgPersistCofferDeletion(org, deletedCoffer)
{
    if(org < 0 || org >= TotalOrgs || deletedCoffer < 0 ||
       deletedCoffer >= OrgCofferCount[org]) return 0;
    new query[320];
    if(!OrgDatabaseExec("START TRANSACTION")) return 0;
    mysql_format(ConnectSql, query, sizeof(query),
        "DELETE FROM organization_coffers WHERE org_id = %d", OrgData[org][idorg]);
    if(!OrgDatabaseExec(query)) goto delete_coffer_failed;
    for(new source = 0; source < OrgCofferCount[org]; source++)
    {
        if(source == deletedCoffer) continue;
        new destination = source > deletedCoffer ? source - 1 : source;
        mysql_format(ConnectSql, query, sizeof(query),
            "INSERT INTO organization_coffers (org_id, coffer_id, name, type) VALUES (%d, %d, '%e', %d)",
            OrgData[org][idorg], destination + 1, OrgCofferName[org][source],
            OrgCofferType[org][source]);
        if(!OrgDatabaseExec(query)) goto delete_coffer_failed;
        for(new slot = 0; slot < MAX_COFFER_SLOTS; slot++)
        {
            new itemid = OrgCofferSlotItem[org][source][slot];
            new quantity = OrgCofferSlotQuantity[org][source][slot];
            if(itemid <= 0 || quantity <= 0) continue;
            new itemName[16], label[32], maxQuantity;
            new bool:stackable, bool:transferable;
            if(!OrgVaultGetItemConfig(itemid, itemName, sizeof(itemName),
                label, sizeof(label), maxQuantity, stackable, transferable))
                goto delete_coffer_failed;
            mysql_format(ConnectSql, query, sizeof(query),
                "INSERT INTO org_vault_items (org_id, coffer_id, slot, item_id, item_name, quantity) VALUES (%d, %d, %d, %d, '%e', %d)",
                OrgData[org][idorg], destination + 1, slot + 1, itemid,
                itemName, quantity);
            if(!OrgDatabaseExec(query)) goto delete_coffer_failed;
        }
        for(new member = 0; member < MAX_ORG_MEMBERS; member++)
        {
            if(OrgMemberAccount[org][member] <= 0) continue;
            mysql_format(ConnectSql, query, sizeof(query),
                "INSERT INTO organization_coffer_permissions (org_id, coffer_id, player_id, can_access) VALUES (%d, %d, %d, %d)",
                OrgData[org][idorg], destination + 1,
                OrgMemberAccount[org][member],
                OrgCofferPermission[org][source][member]);
            if(!OrgDatabaseExec(query)) goto delete_coffer_failed;
        }
    }
    if(!OrgDatabaseExec("COMMIT")) goto delete_coffer_failed;
    return 1;
delete_coffer_failed:
    mysql_query(ConnectSql, "ROLLBACK", false);
    return 0;
}

stock OrgPersistCofferPermission(org, coffer, memberSlot)
{
    if(org < 0 || org >= TotalOrgs || coffer < 0 ||
       coffer >= OrgCofferCount[org] || memberSlot < 0 ||
       memberSlot >= MAX_ORG_MEMBERS || OrgMemberAccount[org][memberSlot] <= 0)
        return 0;
    new query[256];
    mysql_format(ConnectSql, query, sizeof(query),
        "INSERT INTO organization_coffer_permissions (org_id, coffer_id, player_id, can_access) VALUES (%d, %d, %d, %d) ON DUPLICATE KEY UPDATE can_access = VALUES(can_access)",
        OrgData[org][idorg], coffer + 1, OrgMemberAccount[org][memberSlot],
        OrgCofferPermission[org][coffer][memberSlot]);
    return OrgDatabaseExec(query);
}

stock OrgPersistCofferEnabled(org)
{
    if(org < 0 || org >= TotalOrgs) return 0;
    new query[128];
    mysql_format(ConnectSql, query, sizeof(query),
        "UPDATE organizations SET coffers_enabled = %d WHERE id = %d LIMIT 1",
        OrgCofferEnabled[org], OrgData[org][idorg]);
    return OrgDatabaseExec(query);
}

stock OrgPersistAllCofferPermissions(org, memberSlot)
{
    if(org < 0 || org >= TotalOrgs || memberSlot < 0 ||
       memberSlot >= MAX_ORG_MEMBERS || OrgMemberAccount[org][memberSlot] <= 0)
        return 0;
    new query[256];
    if(!OrgDatabaseExec("START TRANSACTION")) return 0;
    for(new coffer = 0; coffer < OrgCofferCount[org]; coffer++)
    {
        mysql_format(ConnectSql, query, sizeof(query),
            "INSERT INTO organization_coffer_permissions (org_id, coffer_id, player_id, can_access) VALUES (%d, %d, %d, %d) ON DUPLICATE KEY UPDATE can_access = VALUES(can_access)",
            OrgData[org][idorg], coffer + 1,
            OrgMemberAccount[org][memberSlot],
            OrgCofferPermission[org][coffer][memberSlot]);
        if(!OrgDatabaseExec(query))
        {
            mysql_query(ConnectSql, "ROLLBACK", false);
            return 0;
        }
    }
    if(!OrgDatabaseExec("COMMIT"))
    {
        mysql_query(ConnectSql, "ROLLBACK", false);
        return 0;
    }
    return 1;
}

stock OrgDatabaseLogLoadFailure(const callback[])
{
    new error[256];
    mysql_error(error, sizeof(error), ConnectSql);
    printf("[ORG MYSQL] Falha no carregamento (%s): %s", callback, error);
    OrgDatabaseLoadFailed = true;
    return 0;
}

stock OrgDatabaseChildFinished()
{
    if(OrgDatabasePendingLoads > 0)
        OrgDatabasePendingLoads--;
    if(OrgDatabasePendingLoads != 0)
        return 1;
    for(new org = 0; org < TotalOrgs; org++)
    {
        if(OrgData[org][areaok])
        {
            OrgData[org][gangzoneid] = GangZoneCreate(
                OrgData[org][minx], OrgData[org][miny],
                OrgData[org][maxx], OrgData[org][maxy]);
            if(OrgData[org][gangzoneid] == -1)
            {
                OrgDatabaseLoadFailed = true;
                printf("[ORG MYSQL] Nao foi possivel criar a zona da organizacao %d.",
                    OrgData[org][idorg]);
                continue;
            }
            GangZoneShowForAll(OrgData[org][gangzoneid],
                OrgGangZoneDisplayColor(OrgData[org][orgcolor]));
        }

        for(new slot = 0; slot < OrgPickupCount[org]; slot++)
            OrgCreatePickup(org, slot);
        for(new member = 0; member < MAX_ORG_MEMBERS; member++)
        {
            if(OrgMemberAccount[org][member] > 0 &&
               OrgMemberRank[org][member] == 0)
            {
                OrgLeaderAccount[org] = OrgMemberAccount[org][member];
                break;
            }
        }
    }

    if(OrgDatabaseLoadFailed)
        print("[ORG MYSQL] Algumas partes nao puderam ser carregadas; organizacoes carregadas parcialmente para permitir /orgconfig.");
    OrgDatabaseReady = true;
    printf("[ORG MYSQL] %d organizacoes, cargos, membros, cofres, itens e pickups carregados.", TotalOrgs);
    foreach(new playerid : Player)
    {
        if(Player[playerid][Logado] && Player[playerid][DB_ID] > 0)
        {
            OrgVaultLoadPlayerMembership(playerid);
            if(OrgSpawnChoicePending[playerid])
                OrgShowLoginSpawnChoice(playerid);
        }
        for(new org = 0; org < TotalOrgs; org++)
        {
            if(OrgData[org][gangzoneid] != -1)
                GangZoneShowForPlayer(playerid, OrgData[org][gangzoneid],
                    OrgGangZoneDisplayColor(OrgData[org][orgcolor]));
            OrgRefreshPlayerMapIcons(playerid);
        }
    }
    return 1;
}

stock OrgDatabaseFinishPendingLogin()
{
    foreach(new playerid : Player)
    {
        if(!Player[playerid][Logado] || Player[playerid][DB_ID] <= 0)
            continue;
        OrgVaultLoadPlayerMembership(playerid);
        if(OrgSpawnChoicePending[playerid])
            OrgShowLoginSpawnChoice(playerid);
    }
    return 1;
}

function OnOrganizationsLoaded()
{
    if(mysql_errno(ConnectSql) != 0)
        return OrgDatabaseLogLoadFailure("organizations");
    new rows = cache_num_rows();
    if(rows > MAX_ORGS)
    {
        OrgDatabaseLoadFailed = true;
        print("[ORG MYSQL] O banco possui mais organizacoes do que MAX_ORGS permite.");
        return 0;
    }

    TotalOrgs = rows;
    for(new org = 0; org < rows; org++)
    {
        cache_get_value_int(org, "id", OrgData[org][idorg]);
        if(OrgData[org][idorg] >= OrgDatabaseNextID)
            OrgDatabaseNextID = OrgData[org][idorg] + 1;
        cache_get_value(org, "name", OrgData[org][nameorg], MAX_NAME_ORG + 1);
        cache_get_value_int(org, "required_level", OrgData[org][nivelorg]);
        cache_get_value_float(org, "treasury", OrgData[org][safeorg]);
        cache_get_value(org, "region", OrgData[org][regiaoorg], MAX_REGION_ORG + 1);
        cache_get_value_int(org, "color", OrgData[org][orgcolor]);
        cache_get_value_float(org, "min_x", OrgData[org][minx]);
        cache_get_value_float(org, "min_y", OrgData[org][miny]);
        cache_get_value_float(org, "max_x", OrgData[org][maxx]);
        cache_get_value_float(org, "max_y", OrgData[org][maxy]);
        cache_get_value_bool(org, "area_enabled", OrgData[org][areaok]);
        OrgData[org][minx_set] = OrgData[org][areaok];
        OrgData[org][miny_set] = OrgData[org][areaok];
        OrgData[org][maxx_set] = OrgData[org][areaok];
        OrgData[org][maxy_set] = OrgData[org][areaok];
        cache_get_value_int(org, "hq_interior", OrgData[org][hq_interior]);
        cache_get_value_int(org, "hq_virtual_world", OrgData[org][hq_virtualworld]);
        cache_get_value_int(org, "entry_interior", OrgData[org][hq_entry_interior]);
        cache_get_value_int(org, "entry_virtual_world", OrgData[org][hq_entry_virtualworld]);
        cache_get_value_float(org, "entry_x", OrgData[org][hq_entryx]);
        cache_get_value_float(org, "entry_y", OrgData[org][hq_entryy]);
        cache_get_value_float(org, "entry_z", OrgData[org][hq_entryz]);
        cache_get_value_float(org, "entry_angle", OrgData[org][hq_entrya]);
        cache_get_value_float(org, "exit_x", OrgData[org][hq_exitx]);
        cache_get_value_float(org, "exit_y", OrgData[org][hq_exity]);
        cache_get_value_float(org, "exit_z", OrgData[org][hq_exitz]);
        cache_get_value_float(org, "exit_angle", OrgData[org][hq_exita]);
        cache_get_value_bool(org, "hq_enabled", OrgData[org][hqok]);
        cache_get_value_bool(org, "coffers_enabled", OrgCofferEnabled[org]);
        OrgData[org][gangzoneid] = -1;
    }

    if(rows == 0)
    {
        OrgDatabaseReady = true;
        print("[ORG MYSQL] Nenhuma organizacao cadastrada.");
        OrgDatabaseFinishPendingLogin();
        return 1;
    }

    OrgDatabasePendingLoads = rows * ORG_DB_CHILD_LOADS;
    for(new org = 0; org < rows; org++)
    {
        new dbid = OrgData[org][idorg];
        // Member loading joins player names and expands the joined timestamp;
        // a 192-cell buffer truncates this SELECT before its final fields.
        new query[512];
        mysql_format(ConnectSql, query, sizeof(query),
            "SELECT rank_id, name, skin FROM organization_ranks WHERE org_id = %d ORDER BY rank_id", dbid);
        mysql_tquery(ConnectSql, query, "OnOrgRanksLoaded", "ii", org, dbid);
        mysql_format(ConnectSql, query, sizeof(query),
            "SELECT slot, type, model, world, interior, x, y, z, angle FROM organization_pickups WHERE org_id = %d ORDER BY slot", dbid);
        mysql_tquery(ConnectSql, query, "OnOrgPickupsLoaded", "ii", org, dbid);
        mysql_format(ConnectSql, query, sizeof(query),
            "SELECT pickup_slot, item_slot, item_id FROM organization_pickup_items WHERE org_id = %d ORDER BY pickup_slot, item_slot", dbid);
        mysql_tquery(ConnectSql, query, "OnOrgPickupItemsLoaded", "ii", org, dbid);
        mysql_format(ConnectSql, query, sizeof(query),
            "SELECT m.player_id, m.rank_id, UNIX_TIMESTAMP(m.joined_at) AS joined_at, YEAR(m.joined_at) AS joined_year, MONTH(m.joined_at) AS joined_month, DAY(m.joined_at) AS joined_day, HOUR(m.joined_at) AS joined_hour, MINUTE(m.joined_at) AS joined_minute, SECOND(m.joined_at) AS joined_second, p.name FROM organization_members m INNER JOIN players p ON p.id = m.player_id WHERE m.org_id = %d ORDER BY m.player_id", dbid);
        mysql_tquery(ConnectSql, query, "OnOrgMembersLoaded", "ii", org, dbid);
        mysql_format(ConnectSql, query, sizeof(query),
            "SELECT coffer_id, name, type FROM organization_coffers WHERE org_id = %d ORDER BY coffer_id", dbid);
        mysql_tquery(ConnectSql, query, "OnOrgCoffersLoaded", "ii", org, dbid);
        mysql_format(ConnectSql, query, sizeof(query),
            "SELECT coffer_id, player_id, can_access FROM organization_coffer_permissions WHERE org_id = %d", dbid);
        mysql_tquery(ConnectSql, query, "OnOrgCofferPermissionsLoaded", "ii", org, dbid);
        mysql_format(ConnectSql, query, sizeof(query),
            "SELECT coffer_id, slot, item_id, item_name, quantity FROM org_vault_items WHERE org_id = %d", dbid);
        mysql_tquery(ConnectSql, query, "OnOrgVaultItemsLoaded", "ii", org, dbid);
    }
    return 1;
}

function OnOrgRanksLoaded(org, dbid)
{
    if(mysql_errno(ConnectSql) != 0) OrgDatabaseLogLoadFailure("organization_ranks");
    else if(org < 0 || org >= TotalOrgs || OrgData[org][idorg] != dbid)
        OrgDatabaseLogLoadFailure("organization_ranks id");
    else
    {
        new rows = cache_num_rows();
        if(rows > MAX_ORG_RANKS) OrgDatabaseLogLoadFailure("rank limit");
        else
        {
            OrgRankCount[org] = rows;
            for(new row = 0; row < rows; row++)
            {
                new rank;
                cache_get_value_int(row, "rank_id", rank);
                if(rank < 0 || rank >= MAX_ORG_RANKS)
                {
                    OrgDatabaseLogLoadFailure("invalid rank id");
                    break;
                }
                cache_get_value(row, "name", OrgRankName[org][rank], 32);
                cache_get_value_int(row, "skin", OrgRankSkin[org][rank]);
            }
        }
    }
    OrgDatabaseChildFinished();
    return 1;
}

function OnOrgPickupsLoaded(org, dbid)
{
    if(mysql_errno(ConnectSql) != 0) OrgDatabaseLogLoadFailure("organization_pickups");
    else if(org < 0 || org >= TotalOrgs || OrgData[org][idorg] != dbid)
        OrgDatabaseLogLoadFailure("organization_pickups id");
    else
    {
        new rows = cache_num_rows();
        if(rows > MAX_ORG_PICKUPS) OrgDatabaseLogLoadFailure("pickup limit");
        else for(new row = 0; row < rows; row++)
        {
            new slot;
            cache_get_value_int(row, "slot", slot);
            if(slot < 0 || slot >= MAX_ORG_PICKUPS)
            {
                OrgDatabaseLogLoadFailure("invalid pickup slot");
                break;
            }
            OrgPickup[org][slot][pickupactive] = true;
            OrgPickup[org][slot][org_pickup_id] = -1;
            OrgPickup[org][slot][org_pickup_label_id] = -1;
            cache_get_value_int(row, "type", OrgPickup[org][slot][pickuptype]);
            cache_get_value_int(row, "model", OrgPickup[org][slot][pickupmodel]);
            cache_get_value_int(row, "world", OrgPickup[org][slot][pickup_world]);
            cache_get_value_int(row, "interior", OrgPickup[org][slot][pickup_interior]);
            cache_get_value_float(row, "x", OrgPickup[org][slot][pickuppos][0]);
            cache_get_value_float(row, "y", OrgPickup[org][slot][pickuppos][1]);
            cache_get_value_float(row, "z", OrgPickup[org][slot][pickuppos][2]);
            cache_get_value_float(row, "angle", OrgPickup[org][slot][pickuppos][3]);
            OrgPickupCount[org] = max(OrgPickupCount[org], slot + 1);
        }
    }
    OrgDatabaseChildFinished();
    return 1;
}

function OnOrgPickupItemsLoaded(org, dbid)
{
    if(mysql_errno(ConnectSql) != 0) OrgDatabaseLogLoadFailure("organization_pickup_items");
    else if(org < 0 || org >= TotalOrgs || OrgData[org][idorg] != dbid)
        OrgDatabaseLogLoadFailure("organization_pickup_items id");
    else for(new row = 0, rows = cache_num_rows(); row < rows; row++)
    {
        new pickup, itemSlot, itemid;
        cache_get_value_int(row, "pickup_slot", pickup);
        cache_get_value_int(row, "item_slot", itemSlot);
        cache_get_value_int(row, "item_id", itemid);
        if(pickup < 0 || pickup >= MAX_ORG_PICKUPS || itemSlot < 0 ||
           itemSlot >= MAX_ORG_PICKUP_ITEMS ||
           !OrgPickup[org][pickup][pickupactive])
        {
            OrgDatabaseLogLoadFailure("invalid pickup item reference");
            break;
        }
        OrgPickup[org][pickup][pickup_items][itemSlot] = itemid;
        if(OrgPickup[org][pickup][pickup_item_count] <= itemSlot)
            OrgPickup[org][pickup][pickup_item_count] = itemSlot + 1;
        if(OrgPickup[org][pickup][pickuptype] == ORG_PICKUP_VEHICLE &&
           OrgVehicleCount[org] < MAX_ORG_VEHICLES &&
           OrgFindVehicleModel(org, itemid) == -1)
        {
            new vehicle = OrgVehicleCount[org]++;
            OrgVehicle[org][vehicle][org_vehicle_model] = itemid;
            OrgVehicle[org][vehicle][org_vehicle_id] = INVALID_VEHICLE_ID;
            OrgVehicle[org][vehicle][org_vehicle_active] = true;
            OrgVehicle[org][vehicle][org_vehicle_in_use] = false;
        }
    }
    OrgDatabaseChildFinished();
    return 1;
}

function OnOrgMembersLoaded(org, dbid)
{
    if(mysql_errno(ConnectSql) != 0) OrgDatabaseLogLoadFailure("organization_members");
    else if(org < 0 || org >= TotalOrgs || OrgData[org][idorg] != dbid)
        OrgDatabaseLogLoadFailure("organization_members id");
    else if(cache_num_fields() != 10)
    {
        printf("[ORG MYSQL] organization_members retornou %d campos; eram esperados 10.",
            cache_num_fields());
        OrgDatabaseLoadFailed = true;
    }
    else
    {
        new rows = cache_num_rows();
        if(rows > MAX_ORG_MEMBERS) OrgDatabaseLogLoadFailure("member limit");
        else
        {
            new slot = 0;
            for(new row = 0; row < rows; row++)
            {
                new accountid, rank;
                cache_get_value_int(row, "player_id", accountid);
                cache_get_value_int(row, "rank_id", rank);
                if(accountid <= 0 || rank < 0 || rank >= MAX_ORG_RANKS ||
                   OrgVaultFindMemberSlot(org, accountid) != -1)
                {
                    OrgDatabaseLogLoadFailure("invalid/duplicate member");
                    break;
                }
                OrgMemberAccount[org][slot] = accountid;
                OrgMemberRank[org][slot] = rank;
                cache_get_value_int(row, "joined_at", OrgMemberJoinedAt[org][slot]);
                cache_get_value(row, "name", OrgMemberName[org][slot], MAX_PLAYER_NAME + 1);
                cache_get_value_int(row, "joined_year", OrgMemberJoinedYear[org][slot]);
                cache_get_value_int(row, "joined_month", OrgMemberJoinedMonth[org][slot]);
                cache_get_value_int(row, "joined_day", OrgMemberJoinedDay[org][slot]);
                cache_get_value_int(row, "joined_hour", OrgMemberJoinedHour[org][slot]);
                cache_get_value_int(row, "joined_minute", OrgMemberJoinedMinute[org][slot]);
                cache_get_value_int(row, "joined_second", OrgMemberJoinedSecond[org][slot]);
                slot++;
            }
            OrgMemberCount[org] = slot;
        }
    }
    OrgDatabaseChildFinished();
    return 1;
}

function OnOrgCoffersLoaded(org, dbid)
{
    if(mysql_errno(ConnectSql) != 0) OrgDatabaseLogLoadFailure("organization_coffers");
    else if(org < 0 || org >= TotalOrgs || OrgData[org][idorg] != dbid)
        OrgDatabaseLogLoadFailure("organization_coffers id");
    else
    {
        new rows = cache_num_rows();
        if(rows > MAX_ORG_COFFER) OrgDatabaseLogLoadFailure("coffer limit");
        else for(new row = 0; row < rows; row++)
        {
            new id;
            cache_get_value_int(row, "coffer_id", id);
            if(id < 1 || id > MAX_ORG_COFFER)
            {
                OrgDatabaseLogLoadFailure("invalid coffer id");
                break;
            }
            new coffer = id - 1;
            cache_get_value(row, "name", OrgCofferName[org][coffer], 32);
            cache_get_value_int(row, "type", OrgCofferType[org][coffer]);
            if(OrgCofferType[org][coffer] < ORG_COFFER_LEADERS ||
               OrgCofferType[org][coffer] > ORG_COFFER_CUSTOM)
            {
                OrgDatabaseLogLoadFailure("invalid coffer type");
                break;
            }
            if(OrgCofferCount[org] <= coffer)
                OrgCofferCount[org] = coffer + 1;
        }
    }
    OrgDatabaseChildFinished();
    return 1;
}

function OnOrgCofferPermissionsLoaded(org, dbid)
{
    if(mysql_errno(ConnectSql) != 0) OrgDatabaseLogLoadFailure("organization_coffer_permissions");
    else if(org < 0 || org >= TotalOrgs || OrgData[org][idorg] != dbid)
        OrgDatabaseLogLoadFailure("organization_coffer_permissions id");
    else for(new row = 0, rows = cache_num_rows(); row < rows; row++)
    {
        new cofferid, playerid, allowed;
        cache_get_value_int(row, "coffer_id", cofferid);
        cache_get_value_int(row, "player_id", playerid);
        cache_get_value_int(row, "can_access", allowed);
        new memberSlot = OrgVaultFindMemberSlot(org, playerid);
        if(cofferid < 1 || cofferid > OrgCofferCount[org] || memberSlot == -1)
        {
            OrgDatabaseLogLoadFailure("invalid coffer permission reference");
            break;
        }
        OrgCofferPermission[org][cofferid - 1][memberSlot] = allowed != 0;
    }
    OrgDatabaseChildFinished();
    return 1;
}

function OnOrgVaultItemsLoaded(org, dbid)
{
    if(mysql_errno(ConnectSql) != 0) OrgDatabaseLogLoadFailure("org_vault_items");
    else if(org < 0 || org >= TotalOrgs || OrgData[org][idorg] != dbid)
        OrgDatabaseLogLoadFailure("org_vault_items id");
    else for(new row = 0, rows = cache_num_rows(); row < rows; row++)
    {
        new cofferid, slot, itemid, quantity;
        new itemName[33];
        cache_get_value_int(row, "coffer_id", cofferid);
        cache_get_value_int(row, "slot", slot);
        cache_get_value_int(row, "item_id", itemid);
        cache_get_value_int(row, "quantity", quantity);
        cache_get_value(row, "item_name", itemName, sizeof(itemName));
        if(cofferid < 1 || cofferid > OrgCofferCount[org] ||
           slot < 1 || slot > MAX_COFFER_SLOTS || itemid <= 0 || quantity <= 0)
        {
            OrgDatabaseLogLoadFailure("invalid vault item");
            break;
        }
        new itemcfg[16], label[32], maxQuantity;
        new bool:stackable, bool:transferable;
        if(!OrgVaultGetItemConfig(itemid, itemcfg, sizeof(itemcfg), label,
            sizeof(label), maxQuantity, stackable, transferable) ||
           strcmp(itemcfg, itemName, false) != 0 || quantity > maxQuantity)
        {
            OrgDatabaseLogLoadFailure("vault item configuration mismatch");
            break;
        }
        OrgCofferSlotItem[org][cofferid - 1][slot - 1] = itemid;
        OrgCofferSlotQuantity[org][cofferid - 1][slot - 1] = quantity;
    }
    OrgDatabaseChildFinished();
    return 1;
}

