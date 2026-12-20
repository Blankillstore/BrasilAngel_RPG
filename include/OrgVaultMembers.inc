#if defined _ORG_VAULT_MEMBERS_INC_
    #endinput
#endif
#define _ORG_VAULT_MEMBERS_INC_

stock OrgVaultFindMemberSlot(org, accountid)
{
    if(org < 0 || org >= TotalOrgs || accountid <= 0)
        return -1;

    for(new slot = 0; slot < MAX_ORG_MEMBERS; slot++)
    {
        if(OrgMemberAccount[org][slot] == accountid)
            return slot;
    }
    return -1;
}

stock OrgVaultMemberSlotByOrdinal(org, ordinal)
{
    if(org < 0 || org >= TotalOrgs || ordinal < 0)
        return -1;

    new current = 0;
    for(new slot = 0; slot < MAX_ORG_MEMBERS; slot++)
    {
        if(OrgMemberAccount[org][slot] <= 0)
            continue;
        if(current == ordinal)
            return slot;
        current++;
    }
    return -1;
}

stock OrgVaultAddMember(playerid, org, rank)
{
    if(!IsPlayerConnected(playerid) || !OrgIsValidOrg(org) ||
       Player[playerid][DB_ID] <= 0 ||
       rank < 0 || rank >= OrgRankCount[org])
        return -1;

    new accountid = Player[playerid][DB_ID];
    new slot = OrgVaultFindMemberSlot(org, accountid);
    new bool:newMembership = slot == -1;
    if(slot == -1)
    {
        for(new other = 0; other < TotalOrgs; other++)
        {
            if(other != org && OrgVaultFindMemberSlot(other, accountid) != -1)
                return -1;
        }

        for(new i = 0; i < MAX_ORG_MEMBERS; i++)
        {
            if(OrgMemberAccount[org][i] == 0)
            {
                slot = i;
                break;
            }
        }
        if(slot == -1)
            return -1;

        new query[192];
        if(!OrgDatabaseExec("START TRANSACTION"))
            return -1;
        mysql_format(ConnectSql, query, sizeof(query),
            "INSERT INTO organization_members (org_id, player_id, rank_id, joined_at) VALUES (%d, %d, %d, NOW())",
            OrgData[org][idorg], accountid, rank);
        if(!OrgDatabaseExec(query))
        {
            mysql_query(ConnectSql, "ROLLBACK", false);
            return -1;
        }

        OrgMemberAccount[org][slot] = accountid;
        OrgMemberJoinedAt[org][slot] = gettime();
        getdate(OrgMemberJoinedYear[org][slot],
            OrgMemberJoinedMonth[org][slot],
            OrgMemberJoinedDay[org][slot]);
        gettime(OrgMemberJoinedHour[org][slot],
            OrgMemberJoinedMinute[org][slot],
            OrgMemberJoinedSecond[org][slot]);
        OrgMemberCount[org]++;
        for(new coffer = 0; coffer < OrgCofferCount[org]; coffer++)
        {
            switch(OrgCofferType[org][coffer])
            {
                case ORG_COFFER_LEADERS:
                    OrgCofferPermission[org][coffer][slot] =
                        accountid == OrgLeaderAccount[org];
                case ORG_COFFER_MEMBERS:
                    OrgCofferPermission[org][coffer][slot] = true;
                case ORG_COFFER_MANAGERS:
                    OrgCofferPermission[org][coffer][slot] =
                        accountid == OrgLeaderAccount[org] || rank == 1;
                default:
                    OrgCofferPermission[org][coffer][slot] =
                        accountid == OrgLeaderAccount[org];
            }
        }
    }
    else if(OrgMemberRank[org][slot] != rank)
    {
        new query[192];
        mysql_format(ConnectSql, query, sizeof(query),
            "UPDATE organization_members SET rank_id = %d WHERE org_id = %d AND player_id = %d LIMIT 1",
            rank, OrgData[org][idorg], accountid);
        if(!OrgDatabaseExec(query))
            return -1;
    }

    OrgMemberRank[org][slot] = rank;
    GetPlayerName(playerid, OrgMemberName[org][slot],
        MAX_PLAYER_NAME + 1);
    if(newMembership)
    {
        for(new coffer = 0; coffer < OrgCofferCount[org]; coffer++)
        {
            if(!OrgPersistCofferPermission(org, coffer, slot))
            {
                mysql_query(ConnectSql, "ROLLBACK", false);
                OrgMemberAccount[org][slot] = 0;
                OrgMemberRank[org][slot] = -1;
                OrgMemberCount[org]--;
                for(new clear = 0; clear < OrgCofferCount[org]; clear++)
                    OrgCofferPermission[org][clear][slot] = false;
                return -1;
            }
        }
        if(!OrgDatabaseExec("COMMIT"))
        {
            mysql_query(ConnectSql, "ROLLBACK", false);
            OrgMemberAccount[org][slot] = 0;
            OrgMemberRank[org][slot] = -1;
            OrgMemberCount[org]--;
            for(new clear = 0; clear < OrgCofferCount[org]; clear++)
                OrgCofferPermission[org][clear][slot] = false;
            return -1;
        }
    }
    return slot;
}

stock OrgVaultRemoveMember(playerid, org)
{
    if(!IsPlayerConnected(playerid) || !OrgIsValidOrg(org) ||
       Player[playerid][DB_ID] <= 0)
        return 0;

    new slot = OrgVaultFindMemberSlot(org, Player[playerid][DB_ID]);
    if(slot == -1)
        return 0;

    new query[160];
    mysql_format(ConnectSql, query, sizeof(query),
        "DELETE FROM organization_members WHERE org_id = %d AND player_id = %d LIMIT 1",
        OrgData[org][idorg], Player[playerid][DB_ID]);
    if(!OrgDatabaseExec(query))
        return 0;

    for(new coffer = 0; coffer < OrgCofferCount[org]; coffer++)
        OrgCofferPermission[org][coffer][slot] = false;
    OrgMemberAccount[org][slot] = 0;
    OrgMemberRank[org][slot] = -1;
    OrgMemberJoinedAt[org][slot] = 0;
    OrgMemberJoinedYear[org][slot] = 0;
    OrgMemberJoinedMonth[org][slot] = 0;
    OrgMemberJoinedDay[org][slot] = 0;
    OrgMemberJoinedHour[org][slot] = 0;
    OrgMemberJoinedMinute[org][slot] = 0;
    OrgMemberJoinedSecond[org][slot] = 0;
    OrgMemberName[org][slot][0] = '\0';
    OrgMemberCount[org]--;
    return 1;
}

stock OrgVaultLoadPlayerMembership(playerid)
{
    if(!IsPlayerConnected(playerid) || Player[playerid][DB_ID] <= 0)
        return 0;

    for(new org = 0; org < TotalOrgs; org++)
    {
        new slot = OrgVaultFindMemberSlot(org, Player[playerid][DB_ID]);
        if(slot == -1)
            continue;

        PlayerOrgID[playerid] = org;
        PlayerOrgRank[playerid] = OrgMemberRank[org][slot];
        GetPlayerName(playerid, OrgMemberName[org][slot],
            MAX_PLAYER_NAME + 1);
        OrgRefreshPlayerMapIcons(playerid);
        if(OrgLeaderAccount[org] == Player[playerid][DB_ID])
            OrgLeader[org] = playerid;
        if(PlayerOriginalSkin[playerid] < 0)
            PlayerOriginalSkin[playerid] = Player[playerid][DB_SKIN];
        if(PlayerOrgRank[playerid] >= 0 &&
           PlayerOrgRank[playerid] < OrgRankCount[org])
            SetPlayerSkin(playerid, OrgRankSkin[org][PlayerOrgRank[playerid]]);
        return 1;
    }

    OrgClearPlayerMapIcons(playerid);
    PlayerOrgID[playerid] = -1;
    PlayerOrgRank[playerid] = -1;
    return 0;
}

stock OrgCofferHasPermission(playerid, org, coffer)
{
    if(org < 0 || org >= TotalOrgs ||
       coffer < 0 || coffer >= OrgCofferCount[org] ||
       !OrgCofferEnabled[org])
        return 0;

    if(OrgIsAdmin(playerid))
        return 1;
    if(!OrgIsMember(playerid, org) || Player[playerid][DB_ID] <= 0)
        return 0;

    new slot = OrgVaultFindMemberSlot(org, Player[playerid][DB_ID]);
    return slot != -1 && OrgCofferPermission[org][coffer][slot];
}

stock OrgCofferSelectionIsCurrent(playerid, org)
{
    return org >= 0 && org < TotalOrgs &&
        OrgCofferSelectionRevision[playerid] == OrgCofferRevision[org];
}

stock OrgVaultDaysInMonth(year, month)
{
    switch(month)
    {
        case 4, 6, 9, 11: return 30;
        case 2:
        {
            if((year % 4 == 0 && year % 100 != 0) || year % 400 == 0)
                return 29;
            return 28;
        }
    }
    return 31;
}

stock OrgVaultFormatMembershipTime(joinedAt, startYear, startMonth,
    startDay, startHour, startMinute, startSecond, output[], len)
{
    new now = gettime();
    new elapsed = now - joinedAt;
    if(joinedAt <= 0)
    {
        format(output, len, "0 minutos");
        return 1;
    }
    if(elapsed < 0)
        elapsed = 0;

    new currentYear, currentMonth, currentDay;
    new currentHour, currentMinute, currentSecond;
    getdate(currentYear, currentMonth, currentDay);
    gettime(currentHour, currentMinute, currentSecond);

    new months = (currentYear - startYear) * 12 +
        currentMonth - startMonth;
    new anniversaryDay = startDay;
    new daysInCurrentMonth = OrgVaultDaysInMonth(currentYear, currentMonth);
    if(anniversaryDay > daysInCurrentMonth)
        anniversaryDay = daysInCurrentMonth;

    if(currentDay < anniversaryDay ||
       (currentDay == anniversaryDay &&
        (currentHour < startHour ||
         (currentHour == startHour && currentMinute < startMinute) ||
         (currentHour == startHour && currentMinute == startMinute &&
          currentSecond < startSecond))))
        months--;

    if(months >= 12)
    {
        new years = months / 12;
        format(output, len, "%d ano%s", years, years == 1 ? "" : "s");
    }
    else if(months > 0)
        format(output, len, "%d mes%s", months, months == 1 ? "" : "es");
    else if(elapsed < 3600)
    {
        new minutes = elapsed / 60;
        if(minutes < 1)
            minutes = 1;
        format(output, len, "%d minuto%s", minutes,
            minutes == 1 ? "" : "s");
    }
    else if(elapsed < 86400)
    {
        new hours = elapsed / 3600;
        format(output, len, "%d hora%s", hours, hours == 1 ? "" : "s");
    }
    else
    {
        new days = elapsed / 86400;
        format(output, len, "%d dia%s", days, days == 1 ? "" : "s");
    }
    return 1;
}

stock OrgShowMembers(playerid, org)
{
    if(!OrgIsValidOrg(org) ||
       (!OrgIsMember(playerid, org) && !OrgIsAdmin(playerid)))
        return 0;

    new totalPages = (OrgMemberCount[org] + MAX_COFFER_PAGE_SIZE - 1) /
        MAX_COFFER_PAGE_SIZE;
    if(totalPages < 1)
        totalPages = 1;
    if(OrgMemberListPage[playerid] >= totalPages)
        OrgMemberListPage[playerid] = totalPages - 1;
    if(OrgMemberListPage[playerid] < 0)
        OrgMemberListPage[playerid] = 0;

    new string[4096];
    format(string, sizeof(string),
        "{F97804}ID\t{F97804}NOME_MEMBRO\t{F97804}TEMPO\n");
    new start = OrgMemberListPage[playerid] * MAX_COFFER_PAGE_SIZE;
    new finish = start + MAX_COFFER_PAGE_SIZE;
    if(finish > OrgMemberCount[org])
        finish = OrgMemberCount[org];

    for(new ordinal = start; ordinal < finish; ordinal++)
    {
        new slot = OrgVaultMemberSlotByOrdinal(org, ordinal);
        if(slot == -1)
            continue;
        new duration[32], colorhex[7];
        OrgVaultFormatMembershipTime(OrgMemberJoinedAt[org][slot],
            OrgMemberJoinedYear[org][slot],
            OrgMemberJoinedMonth[org][slot],
            OrgMemberJoinedDay[org][slot],
            OrgMemberJoinedHour[org][slot],
            OrgMemberJoinedMinute[org][slot],
            OrgMemberJoinedSecond[org][slot],
            duration, sizeof(duration));
        format(colorhex, sizeof(colorhex), "%06X",
            (OrgData[org][orgcolor] >>> 8) & 0xFFFFFF);
        format(string, sizeof(string), "%s{%s}%02d\t{FFFFFF}%s\t%s\n",
            string, colorhex, OrgMemberAccount[org][slot],
            OrgMemberName[org][slot], duration);
    }

    new leftButton[16], rightButton[16];
    format(leftButton, sizeof(leftButton),
        OrgMemberListPage[playerid] > 0 ? "Anterior" : "Fechar");
    format(rightButton, sizeof(rightButton),
        OrgMemberListPage[playerid] + 1 < totalPages ? "Proxima" : "Voltar");
    OrgSelected[playerid] = org;
    ShowPlayerDialog(playerid, DIALOG_ORG_MEMBERS,
        DIALOG_STYLE_TABLIST_HEADERS,
        "{F97804}MEMBROS DA ORGANIZACAO", string, leftButton, rightButton);
    return 1;
}
