#if defined _ORG_VAULT_STORAGE_INC_
    #endinput
#endif
#define _ORG_VAULT_STORAGE_INC_

#define ORG_VAULT_RESULT_OK (1)
#define ORG_VAULT_RESULT_INVALID (-1)
#define ORG_VAULT_RESULT_QUANTITY (-2)
#define ORG_VAULT_RESULT_MISSING_ITEM (-3)
#define ORG_VAULT_RESULT_FULL (-4)
#define ORG_VAULT_RESULT_SLOT (-5)
#define ORG_VAULT_RESULT_DATABASE (-6)

stock OrgVaultPersistSlot(org, coffer, slot)
{
    if(org < 0 || org >= TotalOrgs || coffer < 0 ||
       coffer >= OrgCofferCount[org] || slot < 0 || slot >= MAX_COFFER_SLOTS)
        return 0;

    new query[256];
    new itemid = OrgCofferSlotItem[org][coffer][slot];
    new quantity = OrgCofferSlotQuantity[org][coffer][slot];
    if(itemid <= 0 || quantity <= 0)
    {
        mysql_format(ConnectSql, query, sizeof(query),
            "DELETE FROM org_vault_items WHERE org_id = %d AND coffer_id = %d AND slot = %d",
            OrgData[org][idorg], coffer + 1, slot + 1);
        mysql_query(ConnectSql, query, false);
        if(mysql_errno(ConnectSql) != 0)
        {
            printf("[ORG VAULT] Erro SQL ao remover item: %d", mysql_errno(ConnectSql));
            return 0;
        }
        return 1;
    }

    new itemName[16], itemLabel[32], maxQuantity;
    new bool:isStackable, bool:isTransferable;
    if(!OrgVaultGetItemConfig(itemid, itemName, sizeof(itemName),
        itemLabel, sizeof(itemLabel), maxQuantity, isStackable,
        isTransferable))
        return 0;
    mysql_format(ConnectSql, query, sizeof(query),
        "INSERT INTO org_vault_items (org_id, coffer_id, slot, item_id, item_name, quantity) VALUES (%d, %d, %d, %d, '%e', %d) ON DUPLICATE KEY UPDATE item_id = VALUES(item_id), item_name = VALUES(item_name), quantity = VALUES(quantity)",
        OrgData[org][idorg], coffer + 1, slot + 1, itemid, itemName, quantity);
    mysql_query(ConnectSql, query, false);
    if(mysql_errno(ConnectSql) != 0)
    {
        printf("[ORG VAULT] Erro SQL ao salvar item %d: %d",
            itemid, mysql_errno(ConnectSql));
        return 0;
    }
    return 1;
}

stock OrgVaultFindStoredItemSlot(org, coffer, itemid)
{
    for(new slot = 0; slot < MAX_COFFER_SLOTS; slot++)
    {
        if(OrgCofferSlotItem[org][coffer][slot] == itemid &&
           OrgCofferSlotQuantity[org][coffer][slot] > 0)
            return slot;
    }
    return -1;
}

stock OrgVaultFindEmptySlot(org, coffer)
{
    for(new slot = 0; slot < MAX_COFFER_SLOTS; slot++)
    {
        if(OrgCofferSlotItem[org][coffer][slot] == 0 &&
           OrgCofferSlotQuantity[org][coffer][slot] == 0)
            return slot;
    }
    return -1;
}

stock OrgVaultStoredItemTotal(org, coffer, itemid)
{
    new total = 0;
    for(new slot = 0; slot < MAX_COFFER_SLOTS; slot++)
    {
        if(OrgCofferSlotItem[org][coffer][slot] == itemid &&
           OrgCofferSlotQuantity[org][coffer][slot] > 0)
            total += OrgCofferSlotQuantity[org][coffer][slot];
    }
    return total;
}

stock OrgVaultStorePlayerItem(playerid, org, coffer, preferredSlot, itemid,
    quantity)
{
    if(!OrgCofferHasPermission(playerid, org, coffer) ||
       preferredSlot < 0 || preferredSlot >= MAX_COFFER_SLOTS)
        return ORG_VAULT_RESULT_INVALID;

    new itemName[16], itemLabel[32], maxQuantity;
    new bool:isStackable, bool:isTransferable;
    if(!OrgVaultGetItemConfig(itemid, itemName, sizeof(itemName),
        itemLabel, sizeof(itemLabel), maxQuantity, isStackable,
        isTransferable))
        return ORG_VAULT_RESULT_INVALID;
    if(quantity <= 0 || quantity > maxQuantity ||
       (!isStackable && quantity != 1))
        return ORG_VAULT_RESULT_QUANTITY;

    new currentAmmo;
    if(!OrgPlayerWeaponAmmo(playerid, itemid, currentAmmo) ||
       currentAmmo < quantity)
        return ORG_VAULT_RESULT_MISSING_ITEM;

    if(OrgVaultStoredItemTotal(org, coffer, itemid) + quantity >
       maxQuantity)
        return ORG_VAULT_RESULT_FULL;

    new targetSlot = OrgVaultFindStoredItemSlot(org, coffer, itemid);
    if(targetSlot == -1)
    {
        targetSlot = preferredSlot;
        if(OrgCofferSlotItem[org][coffer][targetSlot] != 0 ||
           OrgCofferSlotQuantity[org][coffer][targetSlot] != 0)
            return ORG_VAULT_RESULT_SLOT;
    }

    new previousQuantity = OrgCofferSlotQuantity[org][coffer][targetSlot];
    new previousItem = OrgCofferSlotItem[org][coffer][targetSlot];
    OrgCofferSlotItem[org][coffer][targetSlot] = itemid;
    OrgCofferSlotQuantity[org][coffer][targetSlot] += quantity;
    if(!OrgVaultPersistSlot(org, coffer, targetSlot))
    {
        OrgCofferSlotItem[org][coffer][targetSlot] = previousItem;
        OrgCofferSlotQuantity[org][coffer][targetSlot] = previousQuantity;
        return ORG_VAULT_RESULT_DATABASE;
    }
    SetPlayerAmmo(playerid, t_WEAPON:itemid, currentAmmo - quantity);
    return ORG_VAULT_RESULT_OK;
}

stock OrgVaultRemoveStoredItem(org, coffer, slot, quantity)
{
    if(org < 0 || org >= TotalOrgs || coffer < 0 ||
       coffer >= OrgCofferCount[org] || slot < 0 ||
       slot >= MAX_COFFER_SLOTS ||
       OrgCofferSlotItem[org][coffer][slot] <= 0 ||
       OrgCofferSlotQuantity[org][coffer][slot] <= 0 ||
       quantity <= 0 ||
       quantity > OrgCofferSlotQuantity[org][coffer][slot])
        return 0;

    new previousQuantity = OrgCofferSlotQuantity[org][coffer][slot];
    new itemid = OrgCofferSlotItem[org][coffer][slot];
    OrgCofferSlotQuantity[org][coffer][slot] -= quantity;
    if(OrgCofferSlotQuantity[org][coffer][slot] == 0)
        OrgCofferSlotItem[org][coffer][slot] = 0;
    if(!OrgVaultPersistSlot(org, coffer, slot))
    {
        OrgCofferSlotItem[org][coffer][slot] = itemid;
        OrgCofferSlotQuantity[org][coffer][slot] = previousQuantity;
        return 0;
    }
    return 1;
}
