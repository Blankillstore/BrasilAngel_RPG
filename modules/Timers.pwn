hook OnGameModeInit()
{
    SetTimer("AntiJetpackTimer", 500, true);
    return 1;
}

function KickRegistro(playerid)
{
    Player[playerid][Count] ++;

    if(Player[playerid][Count] < 10)
    {
        new stringmsg[128];
        format(stringmsg, sizeof(stringmsg), "{FF0000}| AVISO | {FFFFFF}Voce Apertou no botao para Cancelar o Registro e Login em %d segundos Voce sera kickado!", Player[playerid][Count]);
        SendClientMessage(playerid, -1, stringmsg);
    }
    else
    {
        Kick(playerid);
    }
    return 1;
}

function AntiJetpackTimer()
{
 	foreach(new i : Player)
    {
        if(Player[i][Logado] && Player[i][DB_ADMIN] < 1 && !UserJetPack[i] && GetPlayerSpecialAction(i) == SPECIAL_ACTION_USEJETPACK)
        {
            Kick(i);
        }
    }
    return 1;
}
