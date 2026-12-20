#include <YSI_Coding\y_hooks>

hook OnPlayerRequestClass(playerid, classid)
{
	if(IsPlayerNPC(playerid)) return 1;

	if(Player[playerid][Logado]) return 1;

    SetPlayerCameraPos(playerid, 1958.3783, 1343.1572, 15.3746);
    SetPlayerCameraLookAt(playerid, 1958.3783, 1343.1572, 15.3746);
	return 1;
}

hook OnPlayerConnect(playerid)
{
    // NPCs do open.mp/FCNPC nao possuem conta e nao devem passar pelo login.
    if(IsPlayerNPC(playerid)) return 1;

    TogglePlayerSpectating(playerid, true);
	//Resetar tudo antes do login
	ResetPlayerData(playerid);
    TextDrawConce(playerid);
	//Limpar o chat completamente
	LimparChat(playerid);
	//Desativar uso de jetpack 
	UserJetPack[playerid] = false;

	LoadTextDrawLogin(playerid);
        
	//Verificar se o Usuario foi Banido se não estiver banido o Banco de Dados Verifica a conta se está registrada
	//ou Não para Fazer o Registro ou Login no Banco de dados
	VerificarIPBanido(playerid);

    return 1;
}

hook OnPlayerDisconnect(playerid, reason)
{
	if(IsPlayerNPC(playerid)) return 1;

	if(Player[playerid][Logado])
    {
        SavePlayerConta(playerid);

    }
	if(SenhaDigitada[playerid] == true)
    {
        SenhaDigitada[playerid] = false;
    }
	if(UserJetPack[playerid] == true)
	{
		UserJetPack[playerid] = false;
	}
	return 1;
}

hook OnPlayerSpawn(playerid)
{
	// FCNPC_Spawn tambem dispara este callback. Sem esta verificacao o NPC
	// seria expulso por nao ter uma conta autenticada.
	if(IsPlayerNPC(playerid)) return 1;

	//limpar o chat ao Spawnar
	LimparChat(playerid);
 	if(!Player[playerid][Logado])
    {
        Kick(playerid);
        return 0;
    }

	for(new i = 0; i < MAX_TEXTDRAW_LOGIN; i++) { PlayerTextDrawHide(playerid, Tela_Login_Registro[playerid][i]); }
    CancelSelectTextDraw(playerid);
	return 1;
}

hook OnPlayerStateChange(playerid, PLAYER_STATE:newstate, PLAYER_STATE:oldstate)
{
	if(IsPlayerNPC(playerid)) return 1;

    if (oldstate == PLAYER_STATE_DRIVER)
    {
        if (Player[playerid][DB_ADMIN] >= 1 && IsValidVehicle(VehicleFromAdmin[playerid]))
        {
            DestroyVehicle(VehicleFromAdmin[playerid]);
            VehicleFromAdmin[playerid] = INVALID_VEHICLE_ID;
        }
    }
	return 1;
}

hook OnPlayerUpdate(playerid)
{
	if(IsPlayerNPC(playerid)) return 1;

	//Anti-Money
	if(GetPlayerMoney(playerid) != Player[playerid][DB_Dinheiro])
    {
        ResetPlayerMoney(playerid);
        GivePlayerMoney(playerid, Player[playerid][DB_Dinheiro]);
    }

	return 1;
}

hook OnDialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
    if(dialogid == DIALOG_SENHA)
    {
        if(response)
        {
            new len = strlen(inputtext);

            if(len < 6 || len > MAX_PLAYER_SENHA)
            {
                new stringsenha[128];
                format(stringsenha, sizeof(stringsenha),"{FFFFFF}Digite sua senha (6 a %d caracteres).", MAX_PLAYER_SENHA);
                ShowPlayerDialog(playerid, DIALOG_SENHA, DIALOG_STYLE_PASSWORD, "{FFFFFF}[ {FF0000}DIGITE SUA SENHA {FFFFFF}]", stringsenha, "Confirmar", "Cancelar");
                return 1;               
            }

            strcopy(Player[playerid][SENHA_TEMPORARIA], inputtext);
            OcultSenha(playerid, Player[playerid][SENHA_TEMPORARIA]);
            if(SenhaDigitada[playerid] == false)
            {
                SenhaDigitada[playerid] = true;
                SelectTextDraw(playerid, LARANJA);
            }

        }
        else
        {
            SendClientMessage(playerid, -1, "Voce nao quis colocar a senha");
        }
    }
    if(dialogid == DIALOG_TENTATIVA)
    {
        if(response)
        {
            strcopy(Player[playerid][SENHA_TEMPORARIA], inputtext);
            bcrypt_verify(playerid, "OnSenhaVerificada", Player[playerid][SENHA_TEMPORARIA], Player[playerid][DB_SENHA]);
        }
        else
        {
            SendClientMessage(playerid, -1, "{FFFFFF}| {FF0000}AVISO {FFFFFF}| Voce Errou a senha muitas vezes!");
            SetTimerEx("KickRegistro", 3000, false, "d", playerid);
        }
    }
    if(dialogid == DIALOG_EMAIL)
    {
        if(response)
        {
            if(!IsEmailValido(inputtext))
            {
                new stringmsg[256];
                format(stringmsg, sizeof(stringmsg), "{FFFFFF}[ {5B6592}%s {FFFFFF}] {FF0000}Email Invalido {FFFFFF}Digite um email valido (ex: nome@email.com)", PlayerName(playerid));
                ShowPlayerDialog(playerid, DIALOG_EMAIL, DIALOG_STYLE_INPUT, "{FFFFFF}[{FF0000}DIGITE SEU EMAIL{FFFFFF}]", stringmsg, "Continuar", "Cancelar");
                return 1;
            }

            strcopy(Player[playerid][DB_EMAIL], inputtext, MAX_EMAIL + 1);
            VerificarEmailRegistro(playerid);
        }
        else
        {
            SendClientMessage(playerid, -1, "{FFFFFF}| {FF0000}AVISO {FFFFFF}| Voce nao quis digitar o email");
            SetTimerEx("KickRegistro", 3000, false, "d", playerid);
        }
    }
    if(dialogid == DIALOG_PLATAFORMA)
    {
        if(response)
        {
            TextDrawPlayerLogin(playerid);
            Player[playerid][DB_PLATAFORMA] = 1;
        }
        else
        {
            TextDrawPlayerLogin(playerid);
            Player[playerid][DB_PLATAFORMA] = 2;
            
        }
    }
    if(dialogid == DIALOG_TELEPORT)
    {
        if(!response) return 1;
        if(response)
        {
            if(IsPlayerInAnyVehicle(playerid))
            {
                if(GetPlayerVehicleID(playerid))
                {
                    SetVehiclePos(GetPlayerVehicleID(playerid), GetPVarFloat(playerid, "TeleX"), GetPVarFloat(playerid, "TeleY"), GetPVarFloat(playerid, "TeleZ"));
                    PutPlayerInVehicle(playerid, VehicleFromAdmin[playerid], 0);
                    return 1;
                }
            }
            else
            {
                SetPlayerPos(playerid, GetPVarFloat(playerid, "TeleX"), GetPVarFloat(playerid, "TeleY"), GetPVarFloat(playerid, "TeleZ"));
                return 1;
            }
        }
    }
    return 1;
}

hook OnPlayerClickMap(playerid, Float:fX, Float:fY, Float:fZ)
{
    if(Player[playerid][DB_ADMIN] > 1)
    {
        SetPVarFloat(playerid, "TeleX", fX);
        SetPVarFloat(playerid, "TeleY", fY);
        SetPVarFloat(playerid, "TeleZ", fZ);
        ShowPlayerDialog(playerid, DIALOG_TELEPORT, DIALOG_STYLE_MSGBOX, "Teleporte pelo mapa", "Voce deseja teleportar no local em que voce marcou no mapa?", "SIM", "NAO");
    }
    return 1;
}

stock VerificarEmailRegistro(playerid)
{
    new query[256];
    mysql_format(ConnectSql, query, sizeof(query),
        "SELECT id FROM players WHERE email = '%e' LIMIT 1",
        Player[playerid][DB_EMAIL]
    );
    mysql_tquery(ConnectSql, query, "ResultadoEmailRegistro", "d", playerid);
    return 1;
}

function ResultadoEmailRegistro(playerid)
{
    if(cache_num_rows() > 0)
    {
        new stringmsg[256];
        format(stringmsg, sizeof(stringmsg),
            "{FFFFFF}[ {5B6592}%s {FFFFFF}] {FF0000}Este email ja esta cadastrado.\n{FFFFFF}Digite outro email de recuperacao.",
            PlayerName(playerid)
        );
        ShowPlayerDialog(playerid, DIALOG_EMAIL, DIALOG_STYLE_INPUT,
            "{FFFFFF}[{FF0000}EMAIL JA EXISTE{FFFFFF}]",
            stringmsg, "Continuar", "Cancelar"
        );
        return 1;
    }

    strcopy(Player[playerid][DB_Nome], PlayerName(playerid), MAX_PLAYER_NAME + 1);

    printf("| Registro Mysql | %s colocou %s no Registro do Banco de Dados",
        PlayerName(playerid), Player[playerid][DB_EMAIL]
    );

    AtualizarIP(playerid);
    RegistrarSenha(playerid);
    return 1;
}

hook OnClickDynamicPlayerTextDraw(playerid, PlayerText: playertextid)
{
    if(playertextid == Tela_Login_Registro[playerid][DEFINE_INPUT_PASS])
	{
        //Botao de Colocar a senha
		new stringsenha[128];
        format(stringsenha, sizeof(stringsenha), "{FFFFFF}Digite sua senha (6 a %d caracteres).", MAX_PLAYER_SENHA);
        ShowPlayerDialog(playerid, DIALOG_SENHA, DIALOG_STYLE_PASSWORD, "{FFFFFF}[ {FF0000}DIGITE SUA SENHA {FFFFFF}]",stringsenha,"Confirmar", "Cancelar");
		return 1;
	}
    else if(playertextid == Tela_Login_Registro[playerid][DEFINE_INPUT_CONNECT]) 
    {
        //Botao de Registrar/Login
        if(SenhaDigitada[playerid] == false)
            return SendClientMessage(playerid, -1, "{FFFFFF}| {FF0000}AVISO {FFFFFF}| Voce nao digitou sua senha!");
        
        ConsultarConta(playerid);
    }
    return HandleConcessionariaPlayerTextDraw(playerid, playertextid);
}

stock OcultSenha(playerid, const senha[])
{
    new len = strlen(senha);
    new oculto[MAX_PLAYER_SENHA + 1];

    for (new i = 0; i < len; i++)
        oculto[i] = '.';

    oculto[len] = '\0';

    PlayerTextDrawSetString(playerid,Tela_Login_Registro[playerid][18],oculto);
}

//Gerar Senha CriptGrafada
stock RegistrarSenha(playerid)
{
    bcrypt_hash(playerid, "OnSenhaHasheada", Player[playerid][SENHA_TEMPORARIA], BCRYPT_COST);

    print("| Mysql | Funcao de Registrar Senha Foi Chamada...");
    return 1;
}

//Pegar Senha Temporaria E manda Ela pro banco de dados
//Assim Virando a senha Real do Jogador
function OnSenhaHasheada(playerid)
{
    new hash[BCRYPT_HASH_LENGTH];
    bcrypt_get_hash(hash);

    // Copia o hash corretamente
    strcopy(Player[playerid][DB_SENHA], hash, BCRYPT_HASH_LENGTH);

    // Agora sim cria a conta
    CriarConta(playerid);

    print("| Mysql | Senha registrada com sucesso!");
    return 1;
}
