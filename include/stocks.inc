#if defined _STOCKS_INC_
    #endinput
#endif
#define _STOCKS_INC_

stock PlayerName(playerid)
{
    new name[MAX_PLAYER_NAME];
    GetPlayerName(playerid, name, sizeof(name));
    return name;
}

stock bool:IsEmailValido(const email[])
{
    new len = strlen(email);

    // Tamanho mínimo
    if(len < 6 || len > 64)
        return false;

    new at_pos = -1;
    new dot_pos = -1;

    for(new i = 0; i < len; i++)
    {
        // Não permitir espaços
        if(email[i] == ' ')
            return false;

        if(email[i] == '@')
        {
            // Não pode ter mais de um @
            if(at_pos != -1)
                return false;

            at_pos = i;
        }
        else if(email[i] == '.')
        {
            dot_pos = i;
        }
    }

    // Regras básicas
    if(at_pos <= 0)                 return false; // nada antes do @
    if(dot_pos <= at_pos + 1)       return false; // precisa ter . depois do @
    if(dot_pos >= len - 1)          return false; // nada depois do .

    return true;
}

stock AtualizarIP(playerid)
{
    GetPlayerIp(playerid, Player[playerid][DB_IP], 16);
    return 1;
}

stock LimparChat(playerid)
{
    for(new i = 0; i < 20; i++)
    {
        if(IsPlayerConnected(playerid))
        {
            SendClientMessage(playerid, -1, " ");
        }
    }
    return 1;
}
stock Float:GetDistance3D(Float:x1, Float:y1, Float:z1, Float:x2, Float:y2, Float:z2)
{
    return floatsqroot(floatpower(x2 - x1, 2.0) + floatpower(y2 - y1, 2.0) + floatpower(z2 - z1, 2.0));
}

stock IsPlayerNearVehicle(playerid, vehicleid, Float:distance)
{
    new Float:xx, Float:yy, Float:zz;
    GetVehiclePos(vehicleid, xx, yy, zz);

    return IsPlayerInRangeOfPoint(playerid, distance, xx, yy, zz);
}

stock AtualizarBarra(playerid, valorAtual, PlayerText:textBarra, PlayerText:textNumero, Float:tamanhoMaximo, Float:alturaBarra)
{
    // Limite 0-100
    if(valorAtual < 0) valorAtual = 0;
    if(valorAtual > 100) valorAtual = 100;

    // Atualizar %
    new string[16];
    format(string, sizeof(string), "%d%%", valorAtual);
    PlayerTextDrawSetString(playerid, textNumero, string);

    // Calcular largura proporcional
    new Float:novaLargura = (float(valorAtual) / 100.0) * tamanhoMaximo;

    // Atualizar tamanho
    PlayerTextDrawTextSize(playerid, textBarra, novaLargura, alturaBarra);

    // Atualizar visual
    PlayerTextDrawHide(playerid, textBarra);
    PlayerTextDrawShow(playerid, textBarra);

    PlayerTextDrawHide(playerid, textNumero);
    PlayerTextDrawShow(playerid, textNumero);

    return 1;
}


stock LoadTextDrawLogin(playerid)
{
    Tela_Login_Registro[playerid][0] = CreatePlayerTextDraw(playerid, -1.000, -10.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, Tela_Login_Registro[playerid][0], 774.000, 532.000);
    PlayerTextDrawAlignment(playerid, Tela_Login_Registro[playerid][0], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, Tela_Login_Registro[playerid][0], 521936127);
    PlayerTextDrawSetShadow(playerid, Tela_Login_Registro[playerid][0], 0);
    PlayerTextDrawSetOutline(playerid, Tela_Login_Registro[playerid][0], 0);
    PlayerTextDrawBackgroundColour(playerid, Tela_Login_Registro[playerid][0], 255);
    PlayerTextDrawFont(playerid, Tela_Login_Registro[playerid][0], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, Tela_Login_Registro[playerid][0], true);

    Tela_Login_Registro[playerid][1] = CreatePlayerTextDraw(playerid, 152.000, 92.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, Tela_Login_Registro[playerid][1], 64.000, 270.000);
    PlayerTextDrawAlignment(playerid, Tela_Login_Registro[playerid][1], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, Tela_Login_Registro[playerid][1], 180337919);
    PlayerTextDrawSetShadow(playerid, Tela_Login_Registro[playerid][1], 0);
    PlayerTextDrawSetOutline(playerid, Tela_Login_Registro[playerid][1], 0);
    PlayerTextDrawBackgroundColour(playerid, Tela_Login_Registro[playerid][1], 255);
    PlayerTextDrawFont(playerid, Tela_Login_Registro[playerid][1], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, Tela_Login_Registro[playerid][1], true);

    Tela_Login_Registro[playerid][2] = CreatePlayerTextDraw(playerid, 219.000, 50.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, Tela_Login_Registro[playerid][2], 169.000, 69.000);
    PlayerTextDrawAlignment(playerid, Tela_Login_Registro[playerid][2], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, Tela_Login_Registro[playerid][2], 180337919);
    PlayerTextDrawSetShadow(playerid, Tela_Login_Registro[playerid][2], 0);
    PlayerTextDrawSetOutline(playerid, Tela_Login_Registro[playerid][2], 0);
    PlayerTextDrawBackgroundColour(playerid, Tela_Login_Registro[playerid][2], 255);
    PlayerTextDrawFont(playerid, Tela_Login_Registro[playerid][2], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, Tela_Login_Registro[playerid][2], true);

    Tela_Login_Registro[playerid][3] = CreatePlayerTextDraw(playerid, 151.000, 50.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, Tela_Login_Registro[playerid][3], 65.000, 40.000);
    PlayerTextDrawAlignment(playerid, Tela_Login_Registro[playerid][3], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, Tela_Login_Registro[playerid][3], -1);
    PlayerTextDrawSetShadow(playerid, Tela_Login_Registro[playerid][3], 0);
    PlayerTextDrawSetOutline(playerid, Tela_Login_Registro[playerid][3], 0);
    PlayerTextDrawBackgroundColour(playerid, Tela_Login_Registro[playerid][3], 255);
    PlayerTextDrawFont(playerid, Tela_Login_Registro[playerid][3], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, Tela_Login_Registro[playerid][3], true);

    Tela_Login_Registro[playerid][4] = CreatePlayerTextDraw(playerid, 220.000, 138.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, Tela_Login_Registro[playerid][4], 232.000, 23.000);
    PlayerTextDrawAlignment(playerid, Tela_Login_Registro[playerid][4], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, Tela_Login_Registro[playerid][4], 1718314751);
    PlayerTextDrawSetShadow(playerid, Tela_Login_Registro[playerid][4], 0);
    PlayerTextDrawSetOutline(playerid, Tela_Login_Registro[playerid][4], 0);
    PlayerTextDrawBackgroundColour(playerid, Tela_Login_Registro[playerid][4], 255);
    PlayerTextDrawFont(playerid, Tela_Login_Registro[playerid][4], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, Tela_Login_Registro[playerid][4], true);

    Tela_Login_Registro[playerid][5] = CreatePlayerTextDraw(playerid, 220.000, 177.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, Tela_Login_Registro[playerid][5], 232.000, 23.000);
    PlayerTextDrawAlignment(playerid, Tela_Login_Registro[playerid][5], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, Tela_Login_Registro[playerid][5], 1718314751);
    PlayerTextDrawSetShadow(playerid, Tela_Login_Registro[playerid][5], 0);
    PlayerTextDrawSetOutline(playerid, Tela_Login_Registro[playerid][5], 0);
    PlayerTextDrawBackgroundColour(playerid, Tela_Login_Registro[playerid][5], 255);
    PlayerTextDrawFont(playerid, Tela_Login_Registro[playerid][5], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, Tela_Login_Registro[playerid][5], true);

    Tela_Login_Registro[playerid][6] = CreatePlayerTextDraw(playerid, 220.000, 122.000, "Username");
    PlayerTextDrawLetterSize(playerid, Tela_Login_Registro[playerid][6], 0.260, 1.399);
    PlayerTextDrawAlignment(playerid, Tela_Login_Registro[playerid][6], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, Tela_Login_Registro[playerid][6], 1718314751);
    PlayerTextDrawSetShadow(playerid, Tela_Login_Registro[playerid][6], 1);
    PlayerTextDrawSetOutline(playerid, Tela_Login_Registro[playerid][6], 0);
    PlayerTextDrawBackgroundColour(playerid, Tela_Login_Registro[playerid][6], 150);
    PlayerTextDrawFont(playerid, Tela_Login_Registro[playerid][6], TEXT_DRAW_FONT_3);
    PlayerTextDrawSetProportional(playerid, Tela_Login_Registro[playerid][6], true);

    Tela_Login_Registro[playerid][7] = CreatePlayerTextDraw(playerid, 220.000, 163.000, "Password");
    PlayerTextDrawLetterSize(playerid, Tela_Login_Registro[playerid][7], 0.260, 1.199);
    PlayerTextDrawAlignment(playerid, Tela_Login_Registro[playerid][7], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, Tela_Login_Registro[playerid][7], 1718314751);
    PlayerTextDrawSetShadow(playerid, Tela_Login_Registro[playerid][7], 1);
    PlayerTextDrawSetOutline(playerid, Tela_Login_Registro[playerid][7], 0);
    PlayerTextDrawBackgroundColour(playerid, Tela_Login_Registro[playerid][7], 150);
    PlayerTextDrawFont(playerid, Tela_Login_Registro[playerid][7], TEXT_DRAW_FONT_3);
    PlayerTextDrawSetProportional(playerid, Tela_Login_Registro[playerid][7], true);

    Tela_Login_Registro[playerid][8] = CreatePlayerTextDraw(playerid, 219.000, 360.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, Tela_Login_Registro[playerid][8], 302.000, 1.000);
    PlayerTextDrawAlignment(playerid, Tela_Login_Registro[playerid][8], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, Tela_Login_Registro[playerid][8], -1);
    PlayerTextDrawSetShadow(playerid, Tela_Login_Registro[playerid][8], 0);
    PlayerTextDrawSetOutline(playerid, Tela_Login_Registro[playerid][8], 0);
    PlayerTextDrawBackgroundColour(playerid, Tela_Login_Registro[playerid][8], 255);
    PlayerTextDrawFont(playerid, Tela_Login_Registro[playerid][8], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, Tela_Login_Registro[playerid][8], true);

    Tela_Login_Registro[playerid][9] = CreatePlayerTextDraw(playerid, 219.000, 343.000, "By_Blankill_The_Dev");
    PlayerTextDrawLetterSize(playerid, Tela_Login_Registro[playerid][9], 0.300, 1.500);
    PlayerTextDrawAlignment(playerid, Tela_Login_Registro[playerid][9], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, Tela_Login_Registro[playerid][9], -1);
    PlayerTextDrawSetShadow(playerid, Tela_Login_Registro[playerid][9], 1);
    PlayerTextDrawSetOutline(playerid, Tela_Login_Registro[playerid][9], 1);
    PlayerTextDrawBackgroundColour(playerid, Tela_Login_Registro[playerid][9], 150);
    PlayerTextDrawFont(playerid, Tela_Login_Registro[playerid][9], TEXT_DRAW_FONT_0);
    PlayerTextDrawSetProportional(playerid, Tela_Login_Registro[playerid][9], true);

    Tela_Login_Registro[playerid][10] = CreatePlayerTextDraw(playerid, 478.000, 349.000, "]]]]]");
    PlayerTextDrawLetterSize(playerid, Tela_Login_Registro[playerid][10], 0.260, 0.899);
    PlayerTextDrawAlignment(playerid, Tela_Login_Registro[playerid][10], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, Tela_Login_Registro[playerid][10], -1);
    PlayerTextDrawSetShadow(playerid, Tela_Login_Registro[playerid][10], 1);
    PlayerTextDrawSetOutline(playerid, Tela_Login_Registro[playerid][10], 1);
    PlayerTextDrawBackgroundColour(playerid, Tela_Login_Registro[playerid][10], 150);
    PlayerTextDrawFont(playerid, Tela_Login_Registro[playerid][10], TEXT_DRAW_FONT_2);
    PlayerTextDrawSetProportional(playerid, Tela_Login_Registro[playerid][10], true);

    Tela_Login_Registro[playerid][11] = CreatePlayerTextDraw(playerid, 220.000, 135.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, Tela_Login_Registro[playerid][11], 17.000, 20.000);
    PlayerTextDrawAlignment(playerid, Tela_Login_Registro[playerid][11], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, Tela_Login_Registro[playerid][11], -1);
    PlayerTextDrawSetShadow(playerid, Tela_Login_Registro[playerid][11], 0);
    PlayerTextDrawSetOutline(playerid, Tela_Login_Registro[playerid][11], 0);
    PlayerTextDrawBackgroundColour(playerid, Tela_Login_Registro[playerid][11], 255);
    PlayerTextDrawFont(playerid, Tela_Login_Registro[playerid][11], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, Tela_Login_Registro[playerid][11], true);

    Tela_Login_Registro[playerid][12] = CreatePlayerTextDraw(playerid, 218.000, 149.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, Tela_Login_Registro[playerid][12], 22.000, 14.000);
    PlayerTextDrawAlignment(playerid, Tela_Login_Registro[playerid][12], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, Tela_Login_Registro[playerid][12], -1);
    PlayerTextDrawSetShadow(playerid, Tela_Login_Registro[playerid][12], 0);
    PlayerTextDrawSetOutline(playerid, Tela_Login_Registro[playerid][12], 0);
    PlayerTextDrawBackgroundColour(playerid, Tela_Login_Registro[playerid][12], 255);
    PlayerTextDrawFont(playerid, Tela_Login_Registro[playerid][12], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, Tela_Login_Registro[playerid][12], true);

    Tela_Login_Registro[playerid][13] = CreatePlayerTextDraw(playerid, 221.000, 178.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, Tela_Login_Registro[playerid][13], 16.000, 20.000);
    PlayerTextDrawAlignment(playerid, Tela_Login_Registro[playerid][13], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, Tela_Login_Registro[playerid][13], -1);
    PlayerTextDrawSetShadow(playerid, Tela_Login_Registro[playerid][13], 0);
    PlayerTextDrawSetOutline(playerid, Tela_Login_Registro[playerid][13], 0);
    PlayerTextDrawBackgroundColour(playerid, Tela_Login_Registro[playerid][13], 255);
    PlayerTextDrawFont(playerid, Tela_Login_Registro[playerid][13], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, Tela_Login_Registro[playerid][13], true);

    Tela_Login_Registro[playerid][14] = CreatePlayerTextDraw(playerid, 222.000, 179.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, Tela_Login_Registro[playerid][14], 14.000, 9.000);
    PlayerTextDrawAlignment(playerid, Tela_Login_Registro[playerid][14], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, Tela_Login_Registro[playerid][14], 1718314751);
    PlayerTextDrawSetShadow(playerid, Tela_Login_Registro[playerid][14], 0);
    PlayerTextDrawSetOutline(playerid, Tela_Login_Registro[playerid][14], 0);
    PlayerTextDrawBackgroundColour(playerid, Tela_Login_Registro[playerid][14], 255);
    PlayerTextDrawFont(playerid, Tela_Login_Registro[playerid][14], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, Tela_Login_Registro[playerid][14], true);

    Tela_Login_Registro[playerid][15] = CreatePlayerTextDraw(playerid, 225.000, 187.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, Tela_Login_Registro[playerid][15], 8.000, 7.000);
    PlayerTextDrawAlignment(playerid, Tela_Login_Registro[playerid][15], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, Tela_Login_Registro[playerid][15], 1718314751);
    PlayerTextDrawSetShadow(playerid, Tela_Login_Registro[playerid][15], 0);
    PlayerTextDrawSetOutline(playerid, Tela_Login_Registro[playerid][15], 0);
    PlayerTextDrawBackgroundColour(playerid, Tela_Login_Registro[playerid][15], 255);
    PlayerTextDrawFont(playerid, Tela_Login_Registro[playerid][15], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, Tela_Login_Registro[playerid][15], true);

    Tela_Login_Registro[playerid][16] = CreatePlayerTextDraw(playerid, 225.000, 190.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, Tela_Login_Registro[playerid][16], 8.000, 7.000);
    PlayerTextDrawAlignment(playerid, Tela_Login_Registro[playerid][16], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, Tela_Login_Registro[playerid][16], 1718314751);
    PlayerTextDrawSetShadow(playerid, Tela_Login_Registro[playerid][16], 0);
    PlayerTextDrawSetOutline(playerid, Tela_Login_Registro[playerid][16], 0);
    PlayerTextDrawBackgroundColour(playerid, Tela_Login_Registro[playerid][16], 255);
    PlayerTextDrawFont(playerid, Tela_Login_Registro[playerid][16], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, Tela_Login_Registro[playerid][16], true);

    Tela_Login_Registro[playerid][17] = CreatePlayerTextDraw(playerid, 248.000, 141.000, "Erick_Rossine");
    PlayerTextDrawLetterSize(playerid, Tela_Login_Registro[playerid][17], 0.300, 1.500);
    PlayerTextDrawAlignment(playerid, Tela_Login_Registro[playerid][17], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, Tela_Login_Registro[playerid][17], -1);
    PlayerTextDrawSetShadow(playerid, Tela_Login_Registro[playerid][17], 1);
    PlayerTextDrawSetOutline(playerid, Tela_Login_Registro[playerid][17], 0);
    PlayerTextDrawBackgroundColour(playerid, Tela_Login_Registro[playerid][17], 150);
    PlayerTextDrawFont(playerid, Tela_Login_Registro[playerid][17], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, Tela_Login_Registro[playerid][17], true);

    Tela_Login_Registro[playerid][18] = CreatePlayerTextDraw(playerid, 248.000, 180.000, "Digite_Sua_Senha");
    PlayerTextDrawLetterSize(playerid, Tela_Login_Registro[playerid][18], 0.300, 1.500);
    PlayerTextDrawTextSize(playerid, Tela_Login_Registro[playerid][18], 380.0, 25.0);
    PlayerTextDrawAlignment(playerid, Tela_Login_Registro[playerid][18], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, Tela_Login_Registro[playerid][18], -1);
    PlayerTextDrawSetShadow(playerid, Tela_Login_Registro[playerid][18], 1);
    PlayerTextDrawSetOutline(playerid, Tela_Login_Registro[playerid][18], 0);
    PlayerTextDrawBackgroundColour(playerid, Tela_Login_Registro[playerid][18], 150);
    PlayerTextDrawFont(playerid, Tela_Login_Registro[playerid][18], TEXT_DRAW_FONT_2);
    PlayerTextDrawSetProportional(playerid, Tela_Login_Registro[playerid][18], true);
    PlayerTextDrawSetSelectable(playerid, Tela_Login_Registro[playerid][18], true);

    Tela_Login_Registro[playerid][19] = CreatePlayerTextDraw(playerid, 384.000, 202.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, Tela_Login_Registro[playerid][19], 68.000, 21.000);
    PlayerTextDrawAlignment(playerid, Tela_Login_Registro[playerid][19], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, Tela_Login_Registro[playerid][19], 1718314751);
    PlayerTextDrawSetShadow(playerid, Tela_Login_Registro[playerid][19], 0);
    PlayerTextDrawSetOutline(playerid, Tela_Login_Registro[playerid][19], 0);
    PlayerTextDrawBackgroundColour(playerid, Tela_Login_Registro[playerid][19], 255);
    PlayerTextDrawFont(playerid, Tela_Login_Registro[playerid][19], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, Tela_Login_Registro[playerid][19], true);

    Tela_Login_Registro[playerid][20] = CreatePlayerTextDraw(playerid, 387.000, 204.000, "Continue");
    PlayerTextDrawLetterSize(playerid, Tela_Login_Registro[playerid][20], 0.300, 1.500);
    PlayerTextDrawTextSize(playerid, Tela_Login_Registro[playerid][20], 450.0, 25.0);
    PlayerTextDrawAlignment(playerid, Tela_Login_Registro[playerid][20], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, Tela_Login_Registro[playerid][20], -1);
    PlayerTextDrawSetShadow(playerid, Tela_Login_Registro[playerid][20], 1);
    PlayerTextDrawSetOutline(playerid, Tela_Login_Registro[playerid][20], 0);
    PlayerTextDrawBackgroundColour(playerid, Tela_Login_Registro[playerid][20], 150);
    PlayerTextDrawFont(playerid, Tela_Login_Registro[playerid][20], TEXT_DRAW_FONT_2);
    PlayerTextDrawSetProportional(playerid, Tela_Login_Registro[playerid][20], true);
    PlayerTextDrawSetSelectable(playerid, Tela_Login_Registro[playerid][20], true);
    return 1;
}

stock TextDrawPlayerLogin(playerid)
{
    new strmsg[128];
    format(strmsg, sizeof(strmsg), "%s", PlayerName(playerid));
    //format(strmsg2, sizeof(strmsg2), "%s", NOME_SERVIDOR);

    PlayerTextDrawSetString(playerid, Tela_Login_Registro[playerid][17], strmsg);
   // PlayerTextDrawSetString(playerid, Tela_Login_Registro[playerid][24], strmsg2);

    for(new i = 0; i < MAX_TEXTDRAW_LOGIN; i++) { PlayerTextDrawShow(playerid, Tela_Login_Registro[playerid][i]); }
    SelectTextDraw(playerid, LARANJA);
    return 1;
}


stock DentroGangZone(playerid, Float:minX, Float:minY, Float:maxX, Float:maxY)
{
    new Float:x, Float:y, Float:z;
    GetPlayerPos(playerid, x, y, z);

    if (x >= minX && x <= maxX && y >= minY && y <= maxY)
        return 1;

    return 0;
}