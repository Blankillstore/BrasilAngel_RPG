
#if defined _CEF_CONFIG_INC
    #endinput
#endif
#define _CEF_CONFIG_INC

#include <YSI_Coding/y_hooks>

// Identificador e recurso usados pelo navegador do HUD.
#define CEF_HUD_BROWSER_ID 14000
#define CEF_HUD_RESOURCE "HungerThirst"
#define CEF_HUD_RESOURCE_URL "http://cef/HungerThirst/index.html"
#define CEF_HUD_REFRESH_INTERVAL 250
#define CEF_HUD_METABOLISM_INTERVAL 60000
#define CEF_HUD_CHAT_KEY 0x54

//Dados mostrados pelo HUD CEF.
//Os campos usam 0 a 100 para porcentagens e valores diretos para quantidades.
enum E_HUD_DATA
{
    bool:hud_pronto,
    bool:hud_navegador_solicitado,
    bool:hud_navegador_criado,
    bool:hud_spawnado,
    hud_fome,
    hud_sede,
    hud_vida,
    hud_colete,
    hud_oxigenio,
    hud_procurado,
    hud_dinheiro,
    hud_arma,
    hud_municao,
    hud_municao_maxima,
    hud_velocidade,
    Float:hud_direcao,
    hud_timer_navegador,
    hud_timer_atualizacao,
    hud_timer_metabolismo
};

//Informacoes armazenadas separadamente para cada jogador.
new InformacoesHudJogador[MAX_PLAYERS][E_HUD_DATA];