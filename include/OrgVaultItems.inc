#if defined _ORG_VAULT_ITEMS_INC_
    #endinput
#endif
#define _ORG_VAULT_ITEMS_INC_

// Configuracao dos itens permitidos nos cofres (independente dos pickups).
// Para proibir um item, remova sua entrada ou defina vaultIsValid como false.
// A integracao atual aceita armas ja suportadas pelo sistema; outros itens
// precisam de suporte no inventario antes de poderem ser guardados/usados.
enum E_ORG_VAULT_ITEM_CONFIG
{
    // ID do item/arma, identificador interno, nome exibido (vazio usa GetWeaponName),
    // quantidade maxima, permitido, empilhavel e transferivel futuramente.
    vaultItemID,
    vaultItemName[16],
    vaultItemLabel[32],
    vaultMaxQuantity,
    bool:vaultIsValid,
    bool:vaultIsStackable,
    bool:vaultIsTransferable
};

// Adicione ou edite entradas nesta lista para configurar o que pode ir ao cofre.
// Itens nao cadastrados ou com vaultIsValid=false sao recusados pelo servidor.
// vaultIsTransferable e apenas preparacao: a transferencia ainda nao esta habilitada.
static const OrgVaultItemConfig[][E_ORG_VAULT_ITEM_CONFIG] =
{
    {1, "weapon_1", "", 1, true, false, true},
    {2, "weapon_2", "", 1, true, false, true},
    {3, "weapon_3", "", 1, true, false, true},
    {4, "weapon_4", "", 1, true, false, true},
    {5, "weapon_5", "", 1, true, false, true},
    {6, "weapon_6", "", 1, true, false, true},
    {7, "weapon_7", "", 1, true, false, true},
    {8, "weapon_8", "", 1, true, false, true},
    {9, "weapon_9", "", 1, true, false, true},
    {22, "weapon_22", "", 9999, true, true, true},
    {23, "weapon_23", "", 9999, true, true, true},
    {24, "weapon_24", "", 9999, true, true, true},
    {25, "weapon_25", "", 9999, true, true, true},
    {26, "weapon_26", "", 9999, true, true, true},
    {27, "weapon_27", "", 9999, true, true, true},
    {28, "weapon_28", "", 9999, true, true, true},
    {29, "weapon_29", "", 9999, true, true, true},
    {30, "weapon_30", "", 9999, true, true, true},
    {31, "weapon_31", "", 9999, true, true, true},
    {32, "weapon_32", "", 9999, true, true, true},
    {33, "weapon_33", "", 9999, true, true, true},
    {34, "weapon_34", "", 9999, true, true, true},
    {35, "weapon_35", "", 9999, true, true, true},
    {36, "weapon_36", "", 9999, true, true, true},
    {37, "weapon_37", "", 9999, true, true, true},
    {41, "weapon_41", "", 9999, true, true, true},
    {42, "weapon_42", "", 9999, true, true, true},
    {43, "weapon_43", "", 1, true, false, true},
    {46, "weapon_46", "", 1, true, false, true}
};

new const OrgWeaponIDs[] =
{
    1, 2, 3, 4, 5, 6, 7, 8, 9,
    22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32,
    33, 34, 35, 36, 37, 41, 42, 43, 46
};

stock OrgVaultFindItemConfig(itemid)
{
    for(new i = 0; i < sizeof(OrgVaultItemConfig); i++)
    {
        if(OrgVaultItemConfig[i][vaultItemID] == itemid &&
           OrgVaultItemConfig[i][vaultIsValid])
            return i;
    }
    return -1;
}

stock OrgVaultGetItemConfig(itemid, itemName[], nameSize, itemLabel[],
    labelSize, &maxQuantity, &bool:isStackable, &bool:isTransferable)
{
    new config = OrgVaultFindItemConfig(itemid);
    if(config == -1)
    {
        itemName[0] = '\0';
        itemLabel[0] = '\0';
        maxQuantity = 0;
        isStackable = false;
        isTransferable = false;
        return 0;
    }

    format(itemName, nameSize, "%s",
        OrgVaultItemConfig[config][vaultItemName]);
    if(OrgVaultItemConfig[config][vaultItemLabel][0])
        format(itemLabel, labelSize, "%s",
            OrgVaultItemConfig[config][vaultItemLabel]);
    else
        GetWeaponName(t_WEAPON:itemid, itemLabel, labelSize);
    maxQuantity = OrgVaultItemConfig[config][vaultMaxQuantity];
    isStackable = OrgVaultItemConfig[config][vaultIsStackable];
    isTransferable = OrgVaultItemConfig[config][vaultIsTransferable];
    return 1;
}

stock GetNomeItemCofre(itemid, name[], len)
{
    new itemName[16], bool:isStackable, bool:isTransferable, maxQuantity;
    return OrgVaultGetItemConfig(itemid, itemName, sizeof(itemName),
        name, len, maxQuantity, isStackable, isTransferable);
}

stock GetQuantidade(itemid)
{
    new itemName[16], itemLabel[32], bool:isStackable, bool:isTransferable;
    new maxQuantity;
    if(!OrgVaultGetItemConfig(itemid, itemName, sizeof(itemName),
        itemLabel, sizeof(itemLabel), maxQuantity, isStackable,
        isTransferable))
        return 0;
    return maxQuantity;
}
