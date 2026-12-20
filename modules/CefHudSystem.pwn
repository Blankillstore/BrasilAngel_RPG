/*
 * Registra o recurso CEF e os eventos JavaScript <-> Pawn.
 * CEF_AddResource deve ser chamado na inicializaÃƒÂ§ÃƒÂ£o do gamemode.
 */
stock CefHudInit()
{
    CEF_AddResource(CEF_HUD_RESOURCE);

    return 1;
}

stock CefHudHandlePlayerConnect(playerid)
{
    CefHudPararRetryNavegador(playerid);
    InformacoesHudJogador[playerid][hud_pronto] = false;
    InformacoesHudJogador[playerid][hud_spawnado] = false;
    InformacoesHudJogador[playerid][hud_navegador_solicitado] = false;
    InformacoesHudJogador[playerid][hud_navegador_criado] = false;
    InformacoesHudJogador[playerid][hud_timer_navegador] = 0;
    InformacoesHudJogador[playerid][hud_timer_atualizacao] = 0;
    InformacoesHudJogador[playerid][hud_timer_metabolismo] = 0;
    InformacoesHudJogador[playerid][hud_fome] = 100;
    InformacoesHudJogador[playerid][hud_sede] = 100;
    InformacoesHudJogador[playerid][hud_vida] = 100;
    InformacoesHudJogador[playerid][hud_colete] = 0;
    InformacoesHudJogador[playerid][hud_oxigenio] = 100;
    return 1;
}

/*
 * Cria ou mostra o HUD assim que o jogador estiver pronto.
 * Pode ser chamado novamente no spawn sem criar uma segunda instancia.
 */
stock CefHudCriarNavegador(playerid)
{
    if (!InformacoesHudJogador[playerid][hud_pronto])
        return 0;

    if (InformacoesHudJogador[playerid][hud_navegador_criado])
    {
        CEF_SetBrowserVisible(playerid, CEF_HUD_BROWSER_ID,
            InformacoesHudJogador[playerid][hud_spawnado]);
        return 1;
    }

    if (InformacoesHudJogador[playerid][hud_navegador_solicitado])
        return 0;

    InformacoesHudJogador[playerid][hud_navegador_solicitado] = true;
    CEF_CreateBrowser(playerid, CEF_HUD_BROWSER_ID, CEF_HUD_RESOURCE_URL, false, true, 0.0, 0.0);

    CEF_ToggleHudComponent(playerid, HUD_COMPONENT_ALL, false);
    CEF_ToggleHudComponent(playerid, HUD_COMPONENT_HEALTH, false);
    CEF_ToggleHudComponent(playerid, HUD_COMPONENT_ARMOUR, false);
    CEF_ToggleHudComponent(playerid, HUD_COMPONENT_MONEY, false);
    CEF_ToggleHudComponent(playerid, HUD_COMPONENT_WEAPON, false);
    CEF_ToggleHudComponent(playerid, HUD_COMPONENT_AMMO, false);
    CEF_ToggleHudComponent(playerid, HUD_COMPONENT_WANTED_STARS, false);
    CEF_ToggleHudComponent(playerid, HUD_COMPONENT_BREATH, false);
    CEF_ToggleHudComponent(playerid, HUD_COMPONENT_RADAR, true);
    CEF_ToggleHudComponent(playerid, HUD_COMPONENT_CROSSHAIR, true);
    return 1;
}

/*
 * Quando o CEF termina o download e o cliente estÃƒÂ¡ pronto, cria o HUD.
 * A tela permanece nÃƒÂ£o focada para nÃƒÂ£o interferir na mira ou no movimento.
 */
public OnCefInitialize(playerid, bool:success, E_CEF_INIT_REASON:reason, const message[])
{
    if (!IsPlayerConnected(playerid))
        return 0;

    printf("[CEF HUD] Inicializacao do cliente playerid=%d success=%d reason=%d message=%s",
        playerid, _:success, _:reason, message);

    if (!success)
    {
        SendClientMessage(playerid, 0xFFCC00FF,
            "[CEF] A interface nao iniciou nesta instancia. Verifique a instalacao do cliente CEF.");
    }
    return 1;
}

public OnCefReady(playerid)
{
    if (!IsPlayerConnected(playerid))
        return 0;

    printf("[CEF HUD] Recursos prontos para playerid=%d", playerid);
    InformacoesHudJogador[playerid][hud_pronto] = true;
    if (InformacoesHudJogador[playerid][hud_fome] <= 0)
        InformacoesHudJogador[playerid][hud_fome] = 100;
    if (InformacoesHudJogador[playerid][hud_sede] <= 0)
        InformacoesHudJogador[playerid][hud_sede] = 100;
    InformacoesHudJogador[playerid][hud_oxigenio] = 100;

    if (InformacoesHudJogador[playerid][hud_spawnado])
        CefHudCriarNavegador(playerid);

    // Esconde os componentes nativos substituÃƒÂ­dos pela interface CEF.
    CEF_ToggleHudComponent(playerid, HUD_COMPONENT_ALL, false);
    CEF_ToggleHudComponent(playerid, HUD_COMPONENT_HEALTH, false);
    CEF_ToggleHudComponent(playerid, HUD_COMPONENT_ARMOUR, false);
    CEF_ToggleHudComponent(playerid, HUD_COMPONENT_MONEY, false);
    CEF_ToggleHudComponent(playerid, HUD_COMPONENT_WEAPON, false);
    CEF_ToggleHudComponent(playerid, HUD_COMPONENT_AMMO, false);
    CEF_ToggleHudComponent(playerid, HUD_COMPONENT_WANTED_STARS, false);
    CEF_ToggleHudComponent(playerid, HUD_COMPONENT_BREATH, false);
    CEF_ToggleHudComponent(playerid, HUD_COMPONENT_RADAR, true);
    CEF_ToggleHudComponent(playerid, HUD_COMPONENT_CROSSHAIR, true);
    return 1;
}

public OnCefBrowserCreated(playerid, browserid, bool:success, E_CEF_CREATE_STATUS:code, const reason[])
{
    if (!IsPlayerConnected(playerid))
        return 0;

    if (browserid == CEF_HUD_BROWSER_ID)
    {
        printf("[CEF HUD] Browser playerid=%d id=%d success=%d code=%d reason=%s",
            playerid, browserid, _:success, _:code, reason);
    }

    if (browserid == CEF_HUD_BROWSER_ID && success)
    {
        InformacoesHudJogador[playerid][hud_navegador_criado] = true;
        InformacoesHudJogador[playerid][hud_navegador_solicitado] = false;
        CefHudPararRetryNavegador(playerid);
        CEF_SetBrowserVisible(playerid, CEF_HUD_BROWSER_ID,
            InformacoesHudJogador[playerid][hud_spawnado]);
    }
    else if (browserid == CEF_HUD_BROWSER_ID)
    {
        InformacoesHudJogador[playerid][hud_navegador_solicitado] = false;
    }
    return 1;
}

stock CefHudHandlePlayerDisconnect(playerid)
{
    CefHudPararRetryNavegador(playerid);
    InformacoesHudJogador[playerid][hud_pronto] = false;
    InformacoesHudJogador[playerid][hud_spawnado] = false;
    InformacoesHudJogador[playerid][hud_navegador_solicitado] = false;
    InformacoesHudJogador[playerid][hud_navegador_criado] = false;

    CefHudPararTimers(playerid);

    InformacoesHudJogador[playerid][hud_fome] = 100;
    InformacoesHudJogador[playerid][hud_sede] = 100;
    InformacoesHudJogador[playerid][hud_oxigenio] = 100;
    CEF_DestroyBrowser(playerid, CEF_HUD_BROWSER_ID);
    return 1;
}

stock CefHudHandlePlayerDeath(playerid)
{
    InformacoesHudJogador[playerid][hud_spawnado] = false;
    CefHudPararRetryNavegador(playerid);
    CefHudPararTimers(playerid);
    CEF_SetBrowserVisible(playerid, CEF_HUD_BROWSER_ID, false);
    return 1;
}

/*
 * Inicializa os valores de fome/sede para novos personagens.
 * Substitua estes valores pelas variÃƒÂ¡veis reais do seu sistema quando existir.
 */
stock CefHudHandlePlayerSpawn(playerid)
{
    InformacoesHudJogador[playerid][hud_spawnado] = true;
    InformacoesHudJogador[playerid][hud_fome] = 100;
    InformacoesHudJogador[playerid][hud_sede] = 100;
    InformacoesHudJogador[playerid][hud_vida] = 100;
    InformacoesHudJogador[playerid][hud_colete] = 0;
    InformacoesHudJogador[playerid][hud_oxigenio] = 100;
    CEF_ToggleHudComponent(playerid, HUD_COMPONENT_ALL, false);
    CEF_ToggleHudComponent(playerid, HUD_COMPONENT_HEALTH, false);
    CEF_ToggleHudComponent(playerid, HUD_COMPONENT_ARMOUR, false);
    CEF_ToggleHudComponent(playerid, HUD_COMPONENT_MONEY, false);
    CEF_ToggleHudComponent(playerid, HUD_COMPONENT_WEAPON, false);
    CEF_ToggleHudComponent(playerid, HUD_COMPONENT_AMMO, false);
    CEF_ToggleHudComponent(playerid, HUD_COMPONENT_WANTED_STARS, false);
    CEF_ToggleHudComponent(playerid, HUD_COMPONENT_BREATH, false);
    CEF_ToggleHudComponent(playerid, HUD_COMPONENT_RADAR, true);
    CefHudReaplicarSkin(playerid);
    SetTimerEx("CefHudReaplicarSkin", 100, false, "i", playerid);
    CefHudCriarNavegador(playerid);
    CefHudAgendarRetryNavegador(playerid);
    CefHudIniciarTimers(playerid);
    return 1;
}

stock CefHudPararRetryNavegador(playerid)
{
    if (InformacoesHudJogador[playerid][hud_timer_navegador] > 0)
    {
        KillTimer(InformacoesHudJogador[playerid][hud_timer_navegador]);
        InformacoesHudJogador[playerid][hud_timer_navegador] = 0;
    }
    return 1;
}

stock CefHudAgendarRetryNavegador(playerid)
{
    CefHudPararRetryNavegador(playerid);
    InformacoesHudJogador[playerid][hud_timer_navegador] =
        SetTimerEx("CefHudRetryBrowser", 500, false, "i", playerid);
    return 1;
}

function CefHudRetryBrowser(playerid)
{
    InformacoesHudJogador[playerid][hud_timer_navegador] = 0;

    if (!IsPlayerConnected(playerid) ||
        !InformacoesHudJogador[playerid][hud_spawnado])
        return 1;

    if (!InformacoesHudJogador[playerid][hud_pronto] &&
        CEF_PlayerHasPlugin(playerid))
    {
        InformacoesHudJogador[playerid][hud_pronto] = true;
    }

    if (InformacoesHudJogador[playerid][hud_pronto])
        CefHudCriarNavegador(playerid);

    if (!InformacoesHudJogador[playerid][hud_navegador_criado])
        CefHudAgendarRetryNavegador(playerid);

    return 1;
}

function CefHudReaplicarSkin(playerid)
{
    if (!IsPlayerConnected(playerid) ||
        !InformacoesHudJogador[playerid][hud_spawnado])
        return 1;

    new org = PlayerOrgID[playerid];
    new rank = PlayerOrgRank[playerid];

    if (org >= 0 && org < TotalOrgs &&
        rank >= 0 && rank < OrgRankCount[org])
    {
        SetPlayerSkin(playerid, OrgRankSkin[org][rank]);
    }
    else
    {
        SetPlayerSkin(playerid, Player[playerid][DB_SKIN]);
    }
    return 1;
}

/*
 * Atualiza o HUD em intervalos curtos sem travar o servidor.
 * Fome e sede sÃƒÂ£o emitidas pelo servidor; vida, colete, oxigÃƒÂªnio e arma
 * jÃƒÂ¡ sÃƒÂ£o obtidas diretamente pelo omp-cef no navegador.
 */
function CefHudAtualizarJogador(playerid)
{
    if (!IsPlayerConnected(playerid) ||
        !InformacoesHudJogador[playerid][hud_pronto])
        return 1;

    new Float:health;
    new Float:armour;
    new Float:heading;
    GetPlayerHealth(playerid, health);
    GetPlayerArmour(playerid, armour);
    GetPlayerFacingAngle(playerid, heading);

    InformacoesHudJogador[playerid][hud_vida] =
        floatround((health / 100.0) * 100.0, floatround_tozero);
    InformacoesHudJogador[playerid][hud_colete] =
        floatround((armour / 100.0) * 100.0, floatround_tozero);

    if (InformacoesHudJogador[playerid][hud_vida] > 100)
        InformacoesHudJogador[playerid][hud_vida] = 100;
    if (InformacoesHudJogador[playerid][hud_colete] > 100)
        InformacoesHudJogador[playerid][hud_colete] = 100;
    InformacoesHudJogador[playerid][hud_procurado] = GetPlayerWantedLevel(playerid);
    InformacoesHudJogador[playerid][hud_dinheiro] = GetPlayerMoney(playerid);
    InformacoesHudJogador[playerid][hud_arma] = _:GetPlayerWeapon(playerid);
    InformacoesHudJogador[playerid][hud_municao] = GetPlayerAmmo(playerid);
    InformacoesHudJogador[playerid][hud_direcao] = heading;

    // Recupera a municao maxima do slot atual da arma.
    InformacoesHudJogador[playerid][hud_municao_maxima] = 0;
    new WEAPON:armaAtual = GetPlayerWeapon(playerid);
    for (new slot = 0; slot < 13; slot++)
    {
        new t_WEAPON:armaSlot, municaoSlot;
        GetPlayerWeaponData(playerid, t_WEAPON_SLOT:slot, armaSlot, municaoSlot);
        if (armaSlot == armaAtual)
        {
            InformacoesHudJogador[playerid][hud_municao_maxima] = municaoSlot;
            break;
        }
    }

    CEF_EmitEvent(
        playerid,
        CEF_HUD_BROWSER_ID,
        "hud:atualizarStatus",
        CEF_INT(InformacoesHudJogador[playerid][hud_fome]),
        CEF_INT(InformacoesHudJogador[playerid][hud_sede]),
        CEF_INT(InformacoesHudJogador[playerid][hud_vida]),
        CEF_INT(InformacoesHudJogador[playerid][hud_colete]),
        CEF_INT(InformacoesHudJogador[playerid][hud_oxigenio]),
        CEF_INT(InformacoesHudJogador[playerid][hud_procurado]),
        CEF_INT(InformacoesHudJogador[playerid][hud_dinheiro]),
        CEF_INT(InformacoesHudJogador[playerid][hud_arma]),
        CEF_INT(InformacoesHudJogador[playerid][hud_municao]),
        CEF_INT(InformacoesHudJogador[playerid][hud_municao_maxima]),
        CEF_FLOAT(heading)
    );
    return 1;
}


/*
 * Reduz fome e sede periodicamente no servidor.
 * Ao atingir zero em qualquer um dos dois indicadores, o jogador morre.
 */
function CefHudMetabolismoJogador(playerid)
{
    if (!IsPlayerConnected(playerid) ||
        !InformacoesHudJogador[playerid][hud_pronto])
        return 1;

    if (InformacoesHudJogador[playerid][hud_fome] > 0)
        InformacoesHudJogador[playerid][hud_fome]--;

    if (InformacoesHudJogador[playerid][hud_sede] > 0)
        InformacoesHudJogador[playerid][hud_sede]--;

    CefHudAtualizarJogador(playerid);

    if (InformacoesHudJogador[playerid][hud_fome] <= 0 ||
        InformacoesHudJogador[playerid][hud_sede] <= 0)
    {
        SetPlayerHealth(playerid, 0.0);
    }
    return 1;
}

stock CefHudPararTimers(playerid)
{
    if (InformacoesHudJogador[playerid][hud_timer_atualizacao] > 0)
    {
        KillTimer(InformacoesHudJogador[playerid][hud_timer_atualizacao]);
        InformacoesHudJogador[playerid][hud_timer_atualizacao] = 0;
    }

    if (InformacoesHudJogador[playerid][hud_timer_metabolismo] > 0)
    {
        KillTimer(InformacoesHudJogador[playerid][hud_timer_metabolismo]);
        InformacoesHudJogador[playerid][hud_timer_metabolismo] = 0;
    }
    return 1;
}

stock CefHudIniciarTimers(playerid)
{
    if (!IsPlayerConnected(playerid))
        return 0;

    CefHudPararTimers(playerid);

    InformacoesHudJogador[playerid][hud_timer_atualizacao] =
        SetTimerEx("CefHudAtualizarJogador",
            CEF_HUD_REFRESH_INTERVAL, true, "i", playerid);

    InformacoesHudJogador[playerid][hud_timer_metabolismo] =
        SetTimerEx("CefHudMetabolismoJogador",
            CEF_HUD_METABOLISM_INTERVAL, true, "i", playerid);

    CefHudAtualizarJogador(playerid);
    return 1;
}

/*
 * Permite que outros mÃƒÂ³dulos alterem fome e sede por cÃƒÂ³digo.
 * Exemplo: CefHudSetStatus(playerid, 45, 70);
 */
stock CefHudSetStatus(playerid, fome, sede)
{
    if (playerid < 0 || playerid >= MAX_PLAYERS)
        return 0;

    if (fome < 0) fome = 0;
    if (fome > 100) fome = 100;
    if (sede < 0) sede = 0;
    if (sede > 100) sede = 100;

    InformacoesHudJogador[playerid][hud_fome] = fome;
    InformacoesHudJogador[playerid][hud_sede] = sede;

    CefHudAtualizarJogador(playerid);
    return 1;
}

stock CefHudSetOxygen(playerid, oxigenio)
{
    if (oxigenio < 0) oxigenio = 0;
    if (oxigenio > 100) oxigenio = 100;
    InformacoesHudJogador[playerid][hud_oxigenio] = oxigenio;
    CefHudAtualizarJogador(playerid);
    return 1;
}

stock CefHudAtualizarStatusVital(playerid)
{
    if (!IsPlayerConnected(playerid))
        return 0;

    new Float:vida;
    new Float:colete;
    GetPlayerHealth(playerid, vida);
    GetPlayerArmour(playerid, colete);

    InformacoesHudJogador[playerid][hud_vida] =
        floatround((vida / 100.0) * 100.0, floatround_tozero);
    InformacoesHudJogador[playerid][hud_colete] =
        floatround((colete / 100.0) * 100.0, floatround_tozero);

    if (InformacoesHudJogador[playerid][hud_vida] > 100)
        InformacoesHudJogador[playerid][hud_vida] = 100;
    if (InformacoesHudJogador[playerid][hud_colete] > 100)
        InformacoesHudJogador[playerid][hud_colete] = 100;

    CefHudAtualizarJogador(playerid);
    return 1;
}
