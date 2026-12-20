CMD:logaradmin(playerid, const params[])
{
    if(!strcmp(PlayerName(playerid), "KickButtowski", true))
    {
        new senha[128];
        if(Player[playerid][DB_ADMIN] > 0)
            return SendClientMessage(playerid, -1, "{FFFFFF}| {FF0000}ERRO {FFFFFF} | Voce nao pode logar como dono sendo Adminsitrador!");

        if(sscanf(params, "i", senha))
            return SendClientMessage(playerid, -1, "{FFFFFF}| {FF0000}AVISO {FFFFFF} | Digite: /logaradmin [ Senha ]");
        
        for(new i = 0; i < MAX_PLAYERS; i++)
        {
            if(Player[i][DB_ADMIN] == NIVEL_MAXIMO_ADMIN)
                return SendClientMessage(playerid, -1, "{FFFFFF}| {FF0000}ERRO {FFFFFF} | Ja tem Alguem com o Nivel de Dono no Servidor");
        }

        if(!strcmp(params, PASSWORD_ADMIN, false)) // substitua por uma senha segura
        {
            Player[playerid][DB_ADMIN] = NIVEL_MAXIMO_ADMIN;
    
            new str[128];
            format(str, sizeof(str), "{FFFFFF}| {FF0000}%s {FFFFFF}| %s assumiu o controle do servidor.", NOME_SERVIDOR,PlayerName(playerid));
            SendClientMessageToAll(-1, str);
            SavePlayerConta(playerid);
        }
        else
        {
            SendClientMessage(playerid, -1, "{FFFFFF}| {FF0000}iNFO {FFFFFF}| Senha incorreta.");
        }
    }
    else
    {
        new str[128];
        format(str, sizeof(str), "{FF0000}%s tentou se passar pelo dono do servidor!", PlayerName(playerid));
        SendClientMessageToAll(-1, str);
    }
    return 1;
}

CMD:carro(playerid, const params[])
{
    new id, cor, cor2;
    new Float:pos[4];

    if(Player[playerid][DB_ADMIN] < 1)
        return SendClientMessage(playerid, -1, "{FFFFFF}| {FF0000}ERRO {FFFFFF}| Voce nao e um administrador(a)");
    
    if(sscanf(params,"iii",id, cor, cor2))
        return SendClientMessage(playerid, -1, "{FFFFFF}| {FF0000}AVISO {FFFFFF}| Voce digitou o comando errado o certo seria /carro [ VehicleID ] [ COR 1 ] [ COR 2 ]");

    GetPlayerPos(playerid, pos[0],  pos[1],  pos[2]);
    GetPlayerFacingAngle(playerid, pos[3]);
    VehicleFromAdmin[playerid] = CreateVehicle(id, pos[0],  pos[1],  pos[2], pos[3], cor, cor2, -1);
    PutPlayerInVehicle(playerid, VehicleFromAdmin[playerid], 0);

    AddVehicleComponent(VehicleFromAdmin[playerid], 1010); // Nitro 10x
    AddVehicleComponent(VehicleFromAdmin[playerid], 1000); // Spoiler (Alien Spoiler)
    AddVehicleComponent(VehicleFromAdmin[playerid], 1073); // Roda (Shadow)
    AddVehicleComponent(VehicleFromAdmin[playerid], 1087); // Hidráulica
    AddVehicleComponent(VehicleFromAdmin[playerid], 1086); // Som Traseiro
    AddVehicleComponent(VehicleFromAdmin[playerid], 1046); // Escapamento
    AddVehicleComponent(VehicleFromAdmin[playerid], 1005); // Capô
    AddVehicleComponent(VehicleFromAdmin[playerid], 1034); // Right Sideskirt
    AddVehicleComponent(VehicleFromAdmin[playerid], 1035); // Left Sideskirt
    AddVehicleComponent(VehicleFromAdmin[playerid], 1033); // Roof Scoop
    AddVehicleComponent(VehicleFromAdmin[playerid], 1011); // Bullbars
    AddVehicleComponent(VehicleFromAdmin[playerid], 1141); // Rear Bumper
    return 1;
}

CMD:jetpack(playerid)
{
    if(Player[playerid][DB_ADMIN] < 1)
        return SendClientMessage(playerid, -1, "{FFFFFF}| {FF0000}ERRO {FFFFFF}| Voce nao e um administrador(a)");
    
    if(!IsPlayerConnected(playerid))
        return 0;

    if(UserJetPack[playerid] == false)
    {
        UserJetPack[playerid] = true;
        SetPlayerSpecialAction(playerid, SPECIAL_ACTION:SPECIAL_ACTION_USEJETPACK);
        
        new strmsg[256];
        format(strmsg, sizeof(strmsg), "{FFFFFF}| {FF0000}AVISO {FFFFFF}| o Administrador {FF0000}%s {FFFFFF}esta usando jetpack", PlayerName(playerid));
        SendClientMessageToAll(-1, strmsg);
    }
    else
    {
        UserJetPack[playerid] = false;
        SetPlayerSpecialAction(playerid, SPECIAL_ACTION:SPECIAL_ACTION_NONE);

        SendClientMessage(playerid, -1, "{FFFFFF}| {FF0000}AVISO {FFFFFF}| Jetpack Desativado");
    }
    return 1; 
}

CMD:darmoney(playerid, const params[])
{
    new Id, Quantidade;
    if(Player[playerid][DB_ADMIN] < 1)
        return SendClientMessage(playerid, -1, "{FFFFFF}| {FF0000}ERRO {FFFFFF}| Voce nao e um administrador(a)");

    if(sscanf(params,"ii", Id, Quantidade))
        return SendClientMessage(playerid, -1, "{FFFFFF}| {FF0000}ERRO {FFFFFF}| Voce escreveu errado o certo seria /darmoney [ID TAB] [ Quantidade ]");
    
    if(!IsPlayerConnected(Id))
        return SendClientMessage(playerid, -1, "{FFFFFF}| {FF0000}AVISO {FFFFFF}| Player nao Connectado");
    
    if(Quantidade < 1 || Quantidade > 50000)
        return SendClientMessage(playerid, -1, "{FFFFFF}| {FF0000}ERRO {FFFFFF}| 50 mil e o Limite de dinheiro que voce pode da");
    
    Player[Id][DB_Dinheiro] += Quantidade;

    new str[128];
    format(str, sizeof(str), "{FFFFFF}| {FF0000}AVISO {FFFFFF}| o Administrador %s deu %d para %s", PlayerName(playerid), Quantidade, PlayerName(Id));
    SendClientMessageToAll(-1, str);
    return 1;
}

CMD:removermoney(playerid, const params[])
{
    new Id, Quantidade;
    if(Player[playerid][DB_ADMIN] < 1)
        return SendClientMessage(playerid, -1, "{FFFFFF}| {FF0000}ERRO {FFFFFF}| Voce nao e um administrador(a)");

    if(sscanf(params,"ii", Id, Quantidade))
        return SendClientMessage(playerid, -1, "{FFFFFF}| {FF0000}ERRO {FFFFFF}| Voce escreveu errado o certo seria /removermoney [ID TAB] [ Quantidade ]");
    
    if(!IsPlayerConnected(Id))
        return SendClientMessage(playerid, -1, "{FFFFFF}| {FF0000}AVISO {FFFFFF}| Player nao Connectado");
    
    Player[Id][DB_Dinheiro] -= Quantidade;

    new str[128];
    format(str, sizeof(str), "{FFFFFF}| {FF0000}AVISO {FFFFFF}| o Administrador %s removeu %d de dinheiro de %s", PlayerName(playerid), Quantidade, PlayerName(Id));
    SendClientMessageToAll(-1, str);
    return 1;
}

CMD:kick(playerid, const params[])
{
    new Id;
    if(Player[playerid][DB_ADMIN] < 1)
        return SendClientMessage(playerid, -1, "{FFFFFF}| {FF0000}ERRO {FFFFFF}| Voce nao e um administrador(a)");

    if(sscanf(params, "i", Id))
        return SendClientMessage(playerid, -1, "{FFFFFF}| {FF0000}ERRO {FFFFFF}| Voce escreveu errado o certo seria /kick [ID TAB]");
    
    if(!IsPlayerConnected(Id))
        return SendClientMessage(playerid, -1, "{FFFFFF}| {FF0000}AVISO {FFFFFF}| Player nao Connectado");

    Kick(Id);

    new str[128];
    format(str, sizeof(str), "{FFFFFF}| {FF0000}AVISO {FFFFFF}| o Administrador %s kickou %s", PlayerName(playerid), PlayerName(Id));
    SendClientMessageToAll(-1, str);
    return 1;
}

CMD:ban(playerid, const params[])
{
    new id, Motivo[128];
    if(Player[playerid][DB_ADMIN] < 1)
        return SendClientMessage(playerid, -1, "{FFFFFF}| {FF0000}ERRO {FFFFFF}| Voce nao e um administrador(a)");

    if(sscanf(params, "ds[128]", id, Motivo))
        return SendClientMessage(playerid, -1, "{FFFFFF}| {FF0000}ERRO {FFFFFF}| Voce escreveu errado o certo seria /kick [ID FIXO] [ Motivo ]");
    
    new bool:achou = false;

    foreach(Player, i)
    {
        if(Player[i][DB_ID] == id)
        {
            achou = true;
            SetPlayerBan(i, Motivo);

            // mensagem global
            new stringBan[272];
            format(stringBan, sizeof(stringBan), "{FFFFFF}| {FF0000}AVISO {FFFFFF}| %s teve o IP banido do servidor pelo Admin %s. Motivo: %s", PlayerName(i), PlayerName(playerid), Motivo);
            SendClientMessageToAll(-1, stringBan);
            Kick(i); // só kicka, não usa Ban(i)
            break;
        }
    }

    if(!achou)
        SendClientMessage(playerid, -1, "{FFFFFF}| {FF0000}ERRO {FFFFFF}| Nenhum player com esse IDF encontrado!");

    return 1;
}

CMD:desbanir(playerid, const params[])
{
    new id;
    if(Player[playerid][DB_ADMIN] < 5)
        return SendClientMessage(playerid, -1, "{FFFFFF}| {FF0000}ERRO {FFFFFF}|Voce nao e um dos donos para usar esse comando.");

    if(sscanf(params, "d", id))
        return SendClientMessage(playerid, -1, "Uso: /desbanir [ID FIXO]");

    new query[128];

    mysql_format(ConnectSql, query, sizeof query,
        "DELETE FROM banido WHERE id = %d LIMIT 1",
        id
    );
    mysql_tquery(ConnectSql, query);

    mysql_format(ConnectSql, query, sizeof query,
        "UPDATE players SET banimento = 0 WHERE id = %d LIMIT 1",
        id
    );
    mysql_tquery(ConnectSql, query);

    printf("| MYSQL | Conta ID %d foi DESBANIDA", id);
    return 1;
}


CMD:limparchat(playerid)
{
    if(Player[playerid][DB_ADMIN] < 1)
        return SendClientMessage(playerid, -1, "{FFFFFF}| {FF0000}ERRO {FFFFFF}|  Voce nao e um Administrador para usar esse comando!");

    LimparChat(playerid);
    return 1;
}

CMD:congelar(playerid, const params[])
{
    new id;
    if(Player[playerid][DB_ADMIN] < 1)
        return SendClientMessage(playerid, -1, "{FFFFFF}| {FF0000}ERRO {FFFFFF}|  Voce nao e um administrador para usar esse comando!");

    if(sscanf(params, "i", id))
          return SendClientMessage(playerid, -1, "Uso: /congelar [ID TAB]");

    if(!IsPlayerConnected(id))
        return SendClientMessage(playerid, -1, "{FFFFFF}| {FF0000}AVISO {FFFFFF}| Player nao Connectado");


    TogglePlayerControllable(id, false);

    new str[128];
    format(str, sizeof(str), "{FFFFFF}| {FF0000}AVISO {FFFFFF}| o Administrador %s Congelou %s", PlayerName(playerid), PlayerName(id));
    SendClientMessageToAll(-1, str);
    return 1;
}

CMD:descongelar(playerid, const params[])
{
    new id;
    if(Player[playerid][DB_ADMIN] < 1)
        return SendClientMessage(playerid, -1, "{FFFFFF}| {FF0000}ERRO {FFFFFF}|  Voce nao e um Adminstrador para usar esse comando!");
        
    if(sscanf(params, "i", id))
        return SendClientMessage(playerid, -1, "Uso: /descongelar [ID TAB]");
    
    if(!IsPlayerConnected(id))
        return SendClientMessage(playerid, -1, "{FFFFFF}| {FF0000}AVISO {FFFFFF}| Player nao Connectado");


    TogglePlayerControllable(id, true);

    new str[128];
    format(str, sizeof(str), "{FFFFFF}| {FF0000}AVISO {FFFFFF}| o Administrador %s DesCongelou %s", PlayerName(playerid), PlayerName(id));
    SendClientMessageToAll(-1, str);
    return 1;
}