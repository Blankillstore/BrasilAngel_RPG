
#if defined _EMPREGOS_INC_
    #endinput
#endif
#define _EMPREGOS_INC_

//-------------- | Configurações da TextDraw de Empregos | -------------------------------------

#define MAX_NAME_JOBS 50 //Quantidade de Caracteres Maxima do nome do Emprego
#define MAX_TEXT_DRAWS_JOBS 86 //Quantidade Maxima de TextDraws
#define COLOR_SELECT_TEXT_JOBS 0x9EBB1FFF //Cor de quando selecionar um botao do textdraw

// Cada pagina exibe cinco empregos, um para cada preview clicavel.
#define JOBS_PER_PAGE              5 //Empregos por pagina
#define JOBS_EMPTY_PREVIEW_MODEL   1239 //ID DO PREVIEW MODEL VAZIO

// Botoes do menu.
#define INPUT_CLOSE_JOBS           58
#define INPUT_PREVIOUS_JOBS        79
#define INPUT_NEXT_JOBS            80

// Slots dinamicos da pagina atual.
#define JOBS_SLOT_PREVIEW_START    8
#define JOBS_SLOT_PREVIEW_END      12
#define JOBS_SLOT_NAME_START       59
#define JOBS_SLOT_LEVEL_START      64
#define JOBS_SLOT_SALARY_START     74

// Informacoes fixas do rodape.
#define TEXT_JOBS_PAGE_COUNTER     81
#define TEXT_JOBS_CURRENT_JOB      83
#define TEXT_JOBS_CURRENT_SKIN     84

//-----------------------------------------------------------------------------------------------------

//--------------------- | DEFINICOES DO EMPREGO DE AGRICULTOR | ----------------------------------------

#define MAX_PLANTACAO 5
#define TEMPO_CRESCIMENTO 60 // Tempo do crescimento em segundos.
#define TEMPO_ACAO_PLANTACAO 10 // Tempo para plantar ou colher em segundos.
#define DIALOG_PLANTACAO_STATUS 2500
#define COLOR_ZONE_PLANTIO 0x9EBB1FFF
#define DISTANCIA_MINIMA_PLANTACAO 3.0
#define COLHEITAS_POR_PAGAMENTO 5

#define PICKUP_VEHICLE_AGRICULTOR -384.6656,-1418.6665,25.7266
#define SPAWN_VEHICLE_AGRICULTOR -384.6656,-1418.6665,25.7266,274.6840

#define CAFE_ENSACAMENTO_X -366.0484
#define CAFE_ENSACAMENTO_Y -1417.8473
#define CAFE_ENSACAMENTO_Z 25.7266

#define CAFE_ZONE -335.2330,-1435.2775, -158.1461,-1274.0319

#if TEMPO_CRESCIMENTO < 1
    #error TEMPO_CRESCIMENTO deve ser maior que zero.
#endif

#if TEMPO_ACAO_PLANTACAO < 1
    #error TEMPO_ACAO_PLANTACAO deve ser maior que zero.
#endif
//------------------------------------------------------------------------------------------------------

//---------------------------- | DEFINICOES DO EMPREGO DE GARI | --------------------------------------

#define PICKUP_VEHICLE_GARI 2284.1194,-2113.0688,13.5469
#define SPAWN_VEHICLE_GARI 2300.4644,-2103.3518,13.3028,44.5539
#define RETURN_HQ_GARI 2300.4644,-2103.3518,13.3028
#define MAX_GARI_INFO sizeof(Job_Gari_CheckPosition) //MAXIMO DE ROTAS QUE TERA O GARI
#define NOME_NPC_EMP_GARI "Cleiton"
#define JOB_GARI_ID 1
#define MAX_ROTA_GARI 5
#define SLOT_TEMP_JOB_1      5

//---------------------------------------------------------------------------------------------------

//-------------------------- | DEFINICOES DO EMPREGO DE ELETRICISTA | -------------------------------

#define PICKUP_VEHICLE_ELETRICISTA 2811.2119,914.7491,10.7500
#define VEHICLE_ELETRICISTA_SPAWN 2811.2119,914.7491,10.7500,90.3008
#define BONNIE_ESCADA_ELETRI 8
#define MAX_TEXT_DRAWS_CONELETRI 34
#define CANCELAR_CONCERTO 33
#define TEXT_BARRA_ATT_ELETRI 17
#define TEXT_ATT_PORCETAGEM_ELETRI 19
#define TEXT_BARRA_MAX_POSITION 187.0
#define TEXT_BARRA_ALTURA_MAX 17.0
#define MAX_ROTAS_ELETRI 5

//---------------------------------------------------------------------------------------------------

//-------------------------- | DEFINICOES DO EMPREGO DE PESCADOR | ----------------------------------

#define DEFINE_MAX_PEIXE (5)
#define TEMPO_PESCARIA (5000)
// A captura ocorre em 80%; entre os peixes capturados, as raridades sao 65/25/9/1%.
#define CHANCE_PESCAR_PEIXE (80)
#define CHANCE_RARIDADE_COMUM (65)
#define CHANCE_RARIDADE_INCOMUM (90)
#define CHANCE_RARIDADE_RARA (99)
#define PESCADOR_DIALOG_INFO (2502)

#define PONTO_PESCA_X 383.3876
#define PONTO_PESCA_Y -2088.7983
#define PONTO_PESCA_Z 7.8359
#define PONTO_VENDA_PEIXE_X 375.9296
#define PONTO_VENDA_PEIXE_Y -2056.1418
#define PONTO_VENDA_PEIXE_Z 8.0156

//---------------------------------------------------------------------------------------------------

//----------------------- | DEFINICOES DO EMPREGO DE MINERADOR | --------------------------------------

#define MAX_MINERIOS_POR_ROTA (5)
#define TEMPO_EXTRACAO_MINERIO (30)
#define TEMPO_ENTREGA_MINERIO (5)
#define DIALOG_MINERADOR_CONTINUAR (2501)

//---------------------------------------------------------------------------------------------------


enum E_JOBS_DATA
{
    JOB_NAME[MAX_NAME_JOBS],
    JOB_LEVEL,
    Float:JOB_X,
    Float:JOB_Y,
    Float:JOB_Z,
    JOB_SKIN_ID,
    JOB_SALARY
};

new Jobs[][E_JOBS_DATA] =
{
    {"Agricultor",    1, -382.4166, -1429.7533, 25.7266, 34, 1000},
    {"Gari",          1, 2298.6194,-2120.0144,13.6351, 16, 1000},
    {"Eletricista",   1, 2822.6736,891.3387,10.7500, 260, 1000},
    {"Pescador",      1, 379.0897,-2061.4814,7.8359, 154, 50},
    {"Minerador",     1, 816.7095,856.7546,12.7891, 260, 250}
};

enum E_JOB_GARI_INFO
{
    JOB_GARI_NAME[32],
    JOB_GARI_TEXT[64],

    // Objeto do lixo
    Float:LIXO_X,
    Float:LIXO_Y,
    Float:LIXO_Z,
    Float:LIXO_RZ,

    // Ponto onde o NPC fica
    Float:NPC_X,
    Float:NPC_Y,
    Float:NPC_Z,
    Float:NPC_RZ,

    // Estacionamento
    Float:ESTACIONAMENTO_X,
    Float:ESTACIONAMENTO_Y,
    Float:ESTACIONAMENTO_Z
};

new Job_Gari_CheckPosition[][E_JOB_GARI_INFO] =
{
    {"{0077FF}| Gari |", "{FFFFFF}Lixo\nID: {0077FF}01", 2403.951171, -1500.619384, 23.914861, -90.000015, 2403.0710,-1500.7963,24.0000,269.9410, 2395.4673, -1502.1565, 23.8349},
    {"{0077FF}| Gari |", "{FFFFFF}Lixo\nID: {0077FF}02", 2091.481933, -1338.267089, 24.274372, 270.000000, 2090.6008,-1338.2831,23.9844,263.6275, 2076.3953, -1343.5837, 23.8203},
    {"{0077FF}| Gari |", "{FFFFFF}Lixo\nID: {0077FF}03", 1209.235229, -906.057128, 43.178356, 98.699935, 1210.1101,-905.9602,43.0220,99.7760, 1213.5798, -907.8685, 42.9231},
    {"{0077FF}| Gari |", "{FFFFFF}Lixo\nID: {0077FF}04", 1373.207641, -1901.796875, 13.724587, 179.099685, 1373.2164,-1900.9170,13.5151, 177.0245, 1376.5549,-1876.7499,13.3828},
    {"{0077FF}| Gari |", "{FFFFFF}Lixo\nID: {0077FF}05", 1243.721313, -1806.856079, 13.805728, 22.299995, 1244.0841,-1807.6583,13.5957,27.8511, 1251.4110, -1818.8329, 13.0754}
};

//CMD:teste(playerid) { SetPlayerPos(playerid, 1373.207641, -1901.796875, 13.724587); return 1; }


enum E_GARI_STATE
{
    GARI_IDLE,
    GARI_GOING_TO_LIXO,
    GARI_COLETANDO,
    GARI_RETURNING
};

new E_GARI_STATE:GariState[MAX_PLAYERS];
new bool:GariPlayerLocked[MAX_PLAYERS];
new bool:FinishGari[MAX_PLAYERS];
new GariActionTimer[MAX_PLAYERS] = {-1, ...};
new RotaGari[MAX_PLAYERS];


enum E_PLAYER_PLANT
{
    Text3D:PlantLabel,
    STREAMER_TAG_OBJECT:PlantObject,

    Float:PlantX,
    Float:PlantY,
    Float:PlantZ,

    Float:PlantRX,
    Float:PlantRY,
    Float:PlantRZ,

    Float:PlantEndX,
    Float:PlantEndY,
    Float:PlantEndZ,

    Float:PlantEndRX,
    Float:PlantEndRY,
    Float:PlantEndRZ,

    PlantOwner[MAX_PLAYER_NAME + 1],
    PlantWorld,
    PlantInterior,
    E_PLANT_STAGE:PlantStage,
    PlantTime,
    PlantRemainingTime,
    PlantGrowthStart,
    PlantGrowthEnd
};

enum E_PLANT_STAGE
{
    PLANT_STAGE_EMPTY,
    PLANT_STAGE_PLANTING,
    PLANT_STAGE_GROWING,
    PLANT_STAGE_READY,
    PLANT_STAGE_HARVESTING
};

enum E_PLANT_EDIT_STAGE
{
    PLANT_EDIT_START,
    PLANT_EDIT_END
};

enum E_PLANT_ACTION
{
    PLANT_ACTION_NONE,
    PLANT_ACTION_PLANT,
    PLANT_ACTION_HARVEST,
    PLANT_ACTION_PACK
};


enum AgricultorEnum
{
    PlantacaoCafe
};

new PlayerPlant[MAX_PLAYERS][MAX_PLANTACAO][E_PLAYER_PLANT];

enum E_PLAYER_ELETRICISTA
{
    ESCADA_NAME[128],
    TEXT_ESCADA[252],
    //Posicao onde ira colocar a escada de eletricista
    Float:EsPosX,
    Float:EsPosY,
    Float:EsPosZ,

    //Posicao onde ira concertar os posters
    Float:ConPosX,
    Float:ConPosY,
    Float:ConPosZ,

    //Cordenadas Onde a Escada ira ser Criada
    Float:ObjEsPosX[3],
    Float:ObjEsPosY[3],
    Float:ObjEsPosZ[3],
    Float:ObjEsPosRZ
}

new Job_Eletricista[][E_PLAYER_ELETRICISTA] =
{
    {"{FFD900}Escada {FFFFFF}ID: 1", "Pegue a escada no caminhao\n\nPressione {FFD900}'N'{FFFFFF} para posiciona-la", 2085.3418,887.3854,7.5051, 2079.5803,887.3237,19.6677, {2081.0439,2083.5940,2085.2131}, {887.3630,887.3630,887.3630}, {15.4961,10.1164,6.6803}, 90.0},
    {"{FFD900}Escada {FFFFFF}ID: 2", "Pegue a escada no caminhao\n\nPressione {FFD900}'N'{FFFFFF} para posiciona-la", 2083.5376,990.0978,10.8203, 2079.3872,990.1498,19.0909, {2080.7737,2083.3237,2084.9429}, {990.0659,990.0659,990.0659}, {15.0961,9.7164,6.2803}, 90.0},
    {"{FFD900}Escada {FFFFFF}ID: 3", "Pegue a escada no caminhao\n\nPressione {FFD900}'N'{FFFFFF} para posiciona-la", 2030.2148,1007.5662,10.8203, 2034.4117,1007.6880,19.2870, {2032.9393,2030.3893,2028.7701}, {1007.6494,1007.6494,1007.6494}, {15.0961,9.7164,6.2803}, -90.0},
    {"{FFD900}Escada {FFFFFF}ID: 4", "Pegue a escada no caminhao\n\nPressione {FFD900}'N'{FFFFFF} para posiciona-la", 2030.8862,1115.0480,10.8203, 2034.8385,1114.9918,19.1209,{2033.6300,2031.0800,2029.4608}, {1115.1062,1115.1062,1115.1062}, {15.5161,10.1364,6.7003}, -90.0},
    {"{FFD900}Escada {FFFFFF}ID: 5", "Pegue a escada no caminhao\n\nPressione {FFD900}'N'{FFFFFF} para posiciona-la", 2083.7324,1212.1033,10.8203, 2079.2568,1211.9670,19.9370, {2080.8428,2083.3926,2085.0117}, {1212.0419,1212.0419,1212.0419}, {15.5161,10.1364,6.7003}, 90.0},
    {"{FFD900}Escada {FFFFFF}ID: 6", "Pegue a escada no caminhao\n\nPressione {FFD900}'N'{FFFFFF} para posiciona-la", 2030.7109,1365.1892,10.8203, 2034.8414,1365.1936,19.5222, {2033.4563,2030.9065,2029.2874}, {1365.2324,1365.2324,1365.2324}, {15.5161,10.1364,6.7003}, -90.0}
};

new SaveCheckEletri[MAX_PLAYERS];
new Text3D:LabelCheckPoint[MAX_PLAYERS];
new bool:JobCheckPointEletri[MAX_PLAYERS];
new bool:LoadEscada[MAX_PLAYERS];
new bool:AtivarConcerto[MAX_PLAYERS];
new bool:FinishEletricista[MAX_PLAYERS];
new TimerPorcetagemEletri[MAX_PLAYERS] = 0;
new TimerConcertoEletri[MAX_PLAYERS] = -1;
new ObjectEscadaCreate[MAX_PLAYERS][3];
new RotasEletri[MAX_PLAYERS] = 0;

enum E_PLAYER_PESCADOR
{
    PEIXE_NAME[32],
    PEIXE_RARIDADE,
    Bonus
};

enum
{
    PEIXE_COMUM,
    PEIXE_INCOMUM,
    PEIXE_RARO,
    PEIXE_LENDARIO
};

new DADOS_EMP_PESCADOR[][E_PLAYER_PESCADOR] =
{
    // COMUNS
    {"TILAPIA",        PEIXE_COMUM, 100},
    {"SARDINHA",       PEIXE_COMUM, 100},
    {"LAMBARI",        PEIXE_COMUM, 100},
    {"BAGRE",          PEIXE_COMUM, 100},
    {"CARPA",          PEIXE_COMUM, 100},
    {"PIAU",           PEIXE_COMUM, 100},
    {"TRAIRA",         PEIXE_COMUM, 100},
    {"TAMBAQUI",       PEIXE_COMUM, 100},
    {"PACU",           PEIXE_COMUM, 100},
    {"CURIMATA",       PEIXE_COMUM, 100},
    {"JUNDIA",         PEIXE_COMUM, 100},
    {"TUCUNARE",       PEIXE_COMUM, 100},
    {"ACARA",          PEIXE_COMUM, 100},
    {"CORVINA",        PEIXE_COMUM, 100},
    {"PIABA",          PEIXE_COMUM, 100},

    // INCOMUNS
    {"DOURADO",        PEIXE_INCOMUM, 250},
    {"PINTADO",        PEIXE_INCOMUM, 250},
    {"PIRAPUTANGA",    PEIXE_INCOMUM, 250},
    {"MATRINXA",       PEIXE_INCOMUM, 250},
    {"PIRARARA",       PEIXE_INCOMUM, 250},
    {"JAU",            PEIXE_INCOMUM, 250},
    {"ROBALO",         PEIXE_INCOMUM, 250},
    {"GAROUPA",         PEIXE_INCOMUM, 250},
    {"ANCHOVA",        PEIXE_INCOMUM, 250},
    {"PIRACANJUBA",    PEIXE_INCOMUM, 250},
    {"SURUBIM",        PEIXE_INCOMUM, 250},
    {"BARBADO",        PEIXE_INCOMUM, 250},

    // RAROS
    {"PIRARUCU",       PEIXE_RARO, 500},
    {"ARUANA",         PEIXE_RARO, 500},
    {"PEIXE_AGULHA",   PEIXE_RARO, 500},
    {"PEIXE_ESPADA",   PEIXE_RARO, 500},
    {"PEIXE_GALO",     PEIXE_RARO, 500},
    {"CHERNE",         PEIXE_RARO, 500},
    {"BADEJO",         PEIXE_RARO, 500},
    {"MERO",           PEIXE_RARO, 500},
    {"CAVALO_MARINHO", PEIXE_RARO, 500},
    {"PEIXE_LEAO",     PEIXE_RARO, 500},
    {"PEIXE_LUA",      PEIXE_RARO, 500},
    {"MOREIA",         PEIXE_RARO, 500},

    // LENDARIOS
    {"CELACANTO",      PEIXE_LENDARIO, 1000},
    {"TUBARAO_BRANCO", PEIXE_LENDARIO, 1000},
    {"TUBARAO_BALEIA", PEIXE_LENDARIO, 1000},
    {"TUBARAO_MARTELO",PEIXE_LENDARIO, 1000},
    {"PEIXE_SERRA",    PEIXE_LENDARIO, 1000},
    {"ESTURJAO_BELUGA",PEIXE_LENDARIO, 1000},
    {"ATUM_RABILHO",   PEIXE_LENDARIO, 1000},
    {"PEIXE_REMO",     PEIXE_LENDARIO, 1000},
    {"PEIXE_DRAGAO",   PEIXE_LENDARIO, 1000},
    {"ARRAIA_MANTA",   PEIXE_LENDARIO, 1000},
    {"ENGUIA_ELETRICA",PEIXE_LENDARIO, 1000}
};


enum E_PLAYER_MINERADOR
{
    //------------------
    MINERIO_NAME[128],
   //------------------
   Float:MINERIO_X,
   Float:MINERIO_Y,
   Float:MINERIO_Z,
   //-------------------
   Float:Entregar_M_X,
   Float:Entregar_M_Y,
   Float:Entregar_M_Z,
   //------------------
   Bonus
};



enum E_MINERADOR_ESTADO
{
   MINERADOR_PARADO,
   MINERADOR_BUSCANDO,
   MINERADOR_EXTRAINDO,
   MINERADOR_ENTREGANDO,
   MINERADOR_PAGANDO
};

new DADOS_MINERADOR[][E_PLAYER_MINERADOR] =
{
    // ESMERALDA
    {"Esmeralda", 642.2029, 862.5017, -42.8278, 675.3820, 885.2810, -39.6485, 500},
    {"Esmeralda", 642.2029, 862.5017, -42.8278, 676.9816, 888.3959, -39.6485, 500},
    {"Esmeralda", 642.2029, 862.5017, -42.8278, 676.9390, 891.2991, -39.6485, 500},
    {"Esmeralda", 642.2029, 862.5017, -42.8278, 677.2995, 894.3422, -39.6485, 500},

    // FERRO
    {"Ferro", 613.9328, 870.3762, -42.9609, 677.0804, 897.3740, -39.6485, 200},
    {"Ferro", 613.9328, 870.3762, -42.9609, 677.4030, 900.4694, -39.6485, 200},
    {"Ferro", 613.9328, 870.3762, -42.9609, 677.4431, 903.5288, -39.6485, 200},
    {"Ferro", 613.9328, 870.3762, -42.9609, 685.9975, 903.4872, -39.4445, 200},

    // DIAMANTE
    {"Diamante", 599.8008, 914.4509, -43.7117, 687.0092, 900.3198, -39.4445, 1000},
    {"Diamante", 599.8008, 914.4509, -43.7117, 686.8230, 897.3511, -39.4445, 1000},
    {"Diamante", 599.8008, 914.4509, -43.7117, 686.7639, 894.3033, -39.4445, 1000},
    {"Diamante", 599.8008, 914.4509, -43.7117, 686.3519, 891.2991, -39.4445, 1000},

    // OURO
    {"Ouro", 556.7843, 916.5577, -42.9609, 686.3172, 888.2750, -39.4289, 750},
    {"Ouro", 556.7843, 916.5577, -42.9609, 686.6794, 885.3683, -39.3420, 750},
    {"Ouro", 556.7843, 916.5577, -42.9609, 694.6390, 885.2963, -38.7649, 750},
    {"Ouro", 556.7843, 916.5577, -42.9609, 694.8987, 888.2976, -38.8140, 750},

    // CARVAO
    {"Carvao", 539.5153, 842.6891, -41.7764, 695.1973, 891.4207, -38.8185, 100},
    {"Carvao", 539.5153, 842.6891, -41.7764, 695.2123, 894.4242, -38.8185, 100},
    {"Carvao", 539.5153, 842.6891, -41.7764, 695.4739, 897.4994, -38.8185, 100},

    // COBRE
    {"Cobre", 632.6022, 821.5729, -42.8548, 695.6845, 900.4233, -38.8185, 300},
    {"Cobre", 632.6022, 821.5729, -42.8548, 695.5107, 903.3676, -38.8185, 300}
};

new MinerioIndex[MAX_PLAYERS] = -1;
new PlayerText3D:LabelMinerio[MAX_PLAYERS];
new bool:CheckMinerador[MAX_PLAYERS];
new bool:MineradorDialogAberta[MAX_PLAYERS];
new E_MINERADOR_ESTADO:EstadoMinerador[MAX_PLAYERS];
new MineriosEntregues[MAX_PLAYERS];
new TempoRestanteMinerio[MAX_PLAYERS];
new MinerioExtractionTimer[MAX_PLAYERS] = -1;
new MinerioDeliveryTimer[MAX_PLAYERS] = -1;


new PlayerText: TEXT_JOBS[MAX_PLAYERS][MAX_TEXT_DRAWS_JOBS];
new PlayerText: POST_CONCERTO_ELETRI[MAX_PLAYERS][MAX_TEXT_DRAWS_CONELETRI];
new PlayerJobsPage[MAX_PLAYERS];
new PlayerCurrentJob[MAX_PLAYERS];
new bool:PlayerJobsMenuOpen[MAX_PLAYERS];
new JobsCheckpoint[MAX_PLAYERS] = -1;
new bool:Trabalhando[MAX_PLAYERS];
new NPC_JOB_GARI[MAX_PLAYERS];
new Text3D:NPC_JOB_GARI_LABEL[MAX_PLAYERS];
new VehicleID_Jobs[MAX_PLAYERS];
new TimerVehicleJobs[MAX_PLAYERS] = -1;
new ObjectAgricultor[MAX_PLAYERS];
new bool:ObjectPlantAtived[MAX_PLAYERS];
new PlantEditingSlot[MAX_PLAYERS];
new E_PLANT_EDIT_STAGE:PlantEditingStage[MAX_PLAYERS];
new bool:PlayerPlantBusy[MAX_PLAYERS];
new PlayerPlantActionSlot[MAX_PLAYERS];
new E_PLANT_ACTION:PlayerPlantAction[MAX_PLAYERS];
new PlayerPlantActionTimer[MAX_PLAYERS];
new PlayerPlantTotal[MAX_PLAYERS];
new PlayerPlantHarvests[MAX_PLAYERS];
new PlayerPlantCoffeeStock[MAX_PLAYERS];
new PlayerPlantPackedBatches[MAX_PLAYERS];
new bool:PlayerAgricultorLoaded[MAX_PLAYERS];
new AgricultorArea[MAX_PLAYERS];
new bool:JobCheckPointGari[MAX_PLAYERS];
new SaveCheckGari[MAX_PLAYERS];
new GariCheckTimer[MAX_PLAYERS];


stock LoadTextDrawEmpregoos(playerid)
{
    TEXT_JOBS[playerid][0] = CreatePlayerTextDraw(playerid, 151.000, 78.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][0], 19.000, 21.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][0], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][0], 521870335);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][0], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][0], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][0], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][0], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][0], true);

    TEXT_JOBS[playerid][1] = CreatePlayerTextDraw(playerid, 154.000, 89.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][1], 339.000, 311.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][1], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][1], 521870335);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][1], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][1], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][1], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][1], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][1], true);

    TEXT_JOBS[playerid][2] = CreatePlayerTextDraw(playerid, 478.000, 78.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][2], 19.000, 21.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][2], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][2], 521870335);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][2], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][2], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][2], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][2], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][2], true);

    TEXT_JOBS[playerid][3] = CreatePlayerTextDraw(playerid, 477.000, 390.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][3], 19.000, 21.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][3], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][3], 521870335);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][3], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][3], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][3], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][3], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][3], true);

    TEXT_JOBS[playerid][4] = CreatePlayerTextDraw(playerid, 151.000, 390.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][4], 19.000, 21.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][4], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][4], 521870335);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][4], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][4], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][4], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][4], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][4], true);

    TEXT_JOBS[playerid][5] = CreatePlayerTextDraw(playerid, 160.000, 82.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][5], 327.000, 90.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][5], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][5], 521870335);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][5], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][5], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][5], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][5], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][5], true);

    TEXT_JOBS[playerid][6] = CreatePlayerTextDraw(playerid, 160.000, 318.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][6], 326.000, 90.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][6], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][6], 521870335);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][6], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][6], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][6], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][6], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][6], true);

    TEXT_JOBS[playerid][7] = CreatePlayerTextDraw(playerid, 159.000, 86.000, "Agencia_De_Empregos");
    PlayerTextDrawLetterSize(playerid, TEXT_JOBS[playerid][7], 0.300, 1.500);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][7], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][7], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][7], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][7], 1);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][7], 150);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][7], TEXT_DRAW_FONT_0);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][7], true);

    TEXT_JOBS[playerid][8] = CreatePlayerTextDraw(playerid, 148.000, 126.000, "_");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][8], 50.000, 36.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][8], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][8], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][8], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][8], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][8], 0);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][8], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][8], false);
    PlayerTextDrawSetPreviewModel(playerid, TEXT_JOBS[playerid][8], 0);
    PlayerTextDrawSetPreviewRot(playerid, TEXT_JOBS[playerid][8], 0.000, 0.000, -30.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, TEXT_JOBS[playerid][8], 0, 0);
    PlayerTextDrawSetSelectable(playerid, TEXT_JOBS[playerid][8], true);

    TEXT_JOBS[playerid][9] = CreatePlayerTextDraw(playerid, 148.000, 171.000, "_");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][9], 50.000, 36.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][9], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][9], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][9], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][9], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][9], 0);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][9], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][9], false);
    PlayerTextDrawSetPreviewModel(playerid, TEXT_JOBS[playerid][9], 0);
    PlayerTextDrawSetPreviewRot(playerid, TEXT_JOBS[playerid][9], 0.000, 0.000, -30.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, TEXT_JOBS[playerid][9], 0, 0);
    PlayerTextDrawSetSelectable(playerid, TEXT_JOBS[playerid][9], true);

    TEXT_JOBS[playerid][10] = CreatePlayerTextDraw(playerid, 148.000, 214.000, "_");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][10], 50.000, 36.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][10], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][10], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][10], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][10], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][10], 0);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][10], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][10], false);
    PlayerTextDrawSetPreviewModel(playerid, TEXT_JOBS[playerid][10], 0);
    PlayerTextDrawSetPreviewRot(playerid, TEXT_JOBS[playerid][10], 0.000, 0.000, -30.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, TEXT_JOBS[playerid][10], 0, 0);
    PlayerTextDrawSetSelectable(playerid, TEXT_JOBS[playerid][10], true);

    TEXT_JOBS[playerid][11] = CreatePlayerTextDraw(playerid, 148.000, 257.000, "_");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][11], 50.000, 36.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][11], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][11], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][11], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][11], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][11], 0);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][11], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][11], false);
    PlayerTextDrawSetPreviewModel(playerid, TEXT_JOBS[playerid][11], 0);
    PlayerTextDrawSetPreviewRot(playerid, TEXT_JOBS[playerid][11], 0.000, 0.000, -30.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, TEXT_JOBS[playerid][11], 0, 0);
    PlayerTextDrawSetSelectable(playerid, TEXT_JOBS[playerid][11], true);

    TEXT_JOBS[playerid][12] = CreatePlayerTextDraw(playerid, 148.000, 303.000, "_");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][12], 50.000, 36.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][12], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][12], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][12], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][12], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][12], 0);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][12], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][12], false);
    PlayerTextDrawSetPreviewModel(playerid, TEXT_JOBS[playerid][12], 0);
    PlayerTextDrawSetPreviewRot(playerid, TEXT_JOBS[playerid][12], 0.000, 0.000, -30.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, TEXT_JOBS[playerid][12], 0, 0);
    PlayerTextDrawSetSelectable(playerid, TEXT_JOBS[playerid][12], true);

    TEXT_JOBS[playerid][13] = CreatePlayerTextDraw(playerid, 185.000, 128.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][13], 18.000, 17.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][13], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][13], 943077119);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][13], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][13], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][13], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][13], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][13], true);

    TEXT_JOBS[playerid][14] = CreatePlayerTextDraw(playerid, 192.000, 131.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][14], 264.000, 11.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][14], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][14], 943077119);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][14], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][14], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][14], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][14], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][14], true);

    TEXT_JOBS[playerid][15] = CreatePlayerTextDraw(playerid, 445.000, 128.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][15], 18.000, 17.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][15], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][15], 943077119);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][15], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][15], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][15], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][15], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][15], true);

    TEXT_JOBS[playerid][16] = CreatePlayerTextDraw(playerid, 185.000, 175.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][16], 18.000, 17.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][16], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][16], 943077119);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][16], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][16], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][16], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][16], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][16], true);

    TEXT_JOBS[playerid][17] = CreatePlayerTextDraw(playerid, 445.000, 175.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][17], 18.000, 17.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][17], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][17], 943077119);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][17], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][17], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][17], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][17], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][17], true);

    TEXT_JOBS[playerid][18] = CreatePlayerTextDraw(playerid, 185.000, 215.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][18], 18.000, 17.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][18], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][18], 943077119);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][18], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][18], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][18], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][18], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][18], true);

    TEXT_JOBS[playerid][19] = CreatePlayerTextDraw(playerid, 445.000, 215.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][19], 18.000, 17.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][19], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][19], 943077119);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][19], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][19], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][19], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][19], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][19], true);

    TEXT_JOBS[playerid][20] = CreatePlayerTextDraw(playerid, 185.000, 257.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][20], 18.000, 17.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][20], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][20], 943077119);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][20], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][20], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][20], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][20], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][20], true);

    TEXT_JOBS[playerid][21] = CreatePlayerTextDraw(playerid, 445.000, 257.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][21], 18.000, 17.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][21], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][21], 943077119);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][21], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][21], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][21], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][21], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][21], true);

    TEXT_JOBS[playerid][22] = CreatePlayerTextDraw(playerid, 185.000, 305.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][22], 18.000, 17.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][22], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][22], 943077119);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][22], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][22], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][22], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][22], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][22], true);

    TEXT_JOBS[playerid][23] = CreatePlayerTextDraw(playerid, 445.000, 305.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][23], 18.000, 17.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][23], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][23], 943077119);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][23], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][23], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][23], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][23], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][23], true);

    TEXT_JOBS[playerid][24] = CreatePlayerTextDraw(playerid, 192.000, 178.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][24], 264.000, 11.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][24], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][24], 943077119);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][24], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][24], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][24], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][24], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][24], true);

    TEXT_JOBS[playerid][25] = CreatePlayerTextDraw(playerid, 192.000, 218.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][25], 264.000, 11.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][25], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][25], 943077119);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][25], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][25], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][25], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][25], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][25], true);

    TEXT_JOBS[playerid][26] = CreatePlayerTextDraw(playerid, 192.000, 260.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][26], 264.000, 11.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][26], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][26], 943077119);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][26], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][26], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][26], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][26], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][26], true);

    TEXT_JOBS[playerid][27] = CreatePlayerTextDraw(playerid, 192.000, 308.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][27], 264.000, 11.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][27], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][27], 943077119);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][27], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][27], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][27], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][27], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][27], true);

    TEXT_JOBS[playerid][28] = CreatePlayerTextDraw(playerid, 185.000, 143.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][28], 18.000, 17.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][28], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][28], 943077119);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][28], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][28], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][28], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][28], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][28], true);

    TEXT_JOBS[playerid][29] = CreatePlayerTextDraw(playerid, 193.000, 146.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][29], 71.000, 11.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][29], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][29], 943077119);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][29], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][29], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][29], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][29], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][29], true);

    TEXT_JOBS[playerid][30] = CreatePlayerTextDraw(playerid, 253.000, 143.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][30], 18.000, 17.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][30], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][30], 943077119);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][30], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][30], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][30], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][30], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][30], true);

    TEXT_JOBS[playerid][31] = CreatePlayerTextDraw(playerid, 274.000, 143.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][31], 18.000, 17.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][31], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][31], 943077119);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][31], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][31], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][31], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][31], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][31], true);

    TEXT_JOBS[playerid][32] = CreatePlayerTextDraw(playerid, 285.000, 146.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][32], 71.000, 11.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][32], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][32], 943077119);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][32], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][32], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][32], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][32], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][32], true);

    TEXT_JOBS[playerid][33] = CreatePlayerTextDraw(playerid, 345.000, 143.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][33], 18.000, 17.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][33], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][33], 943077119);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][33], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][33], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][33], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][33], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][33], true);

    TEXT_JOBS[playerid][34] = CreatePlayerTextDraw(playerid, 185.000, 191.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][34], 18.000, 17.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][34], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][34], 943077119);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][34], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][34], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][34], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][34], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][34], true);

    TEXT_JOBS[playerid][35] = CreatePlayerTextDraw(playerid, 253.000, 191.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][35], 18.000, 17.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][35], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][35], 943077119);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][35], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][35], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][35], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][35], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][35], true);

    TEXT_JOBS[playerid][36] = CreatePlayerTextDraw(playerid, 274.000, 191.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][36], 18.000, 17.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][36], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][36], 943077119);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][36], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][36], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][36], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][36], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][36], true);

    TEXT_JOBS[playerid][37] = CreatePlayerTextDraw(playerid, 345.000, 191.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][37], 18.000, 17.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][37], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][37], 943077119);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][37], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][37], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][37], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][37], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][37], true);

    TEXT_JOBS[playerid][38] = CreatePlayerTextDraw(playerid, 185.000, 230.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][38], 18.000, 17.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][38], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][38], 943077119);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][38], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][38], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][38], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][38], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][38], true);

    TEXT_JOBS[playerid][39] = CreatePlayerTextDraw(playerid, 253.000, 230.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][39], 18.000, 17.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][39], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][39], 943077119);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][39], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][39], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][39], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][39], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][39], true);

    TEXT_JOBS[playerid][40] = CreatePlayerTextDraw(playerid, 274.000, 230.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][40], 18.000, 17.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][40], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][40], 943077119);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][40], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][40], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][40], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][40], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][40], true);

    TEXT_JOBS[playerid][41] = CreatePlayerTextDraw(playerid, 345.000, 230.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][41], 18.000, 17.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][41], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][41], 943077119);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][41], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][41], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][41], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][41], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][41], true);

    TEXT_JOBS[playerid][42] = CreatePlayerTextDraw(playerid, 185.000, 273.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][42], 18.000, 17.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][42], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][42], 943077119);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][42], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][42], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][42], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][42], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][42], true);

    TEXT_JOBS[playerid][43] = CreatePlayerTextDraw(playerid, 253.000, 273.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][43], 18.000, 17.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][43], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][43], 943077119);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][43], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][43], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][43], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][43], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][43], true);

    TEXT_JOBS[playerid][44] = CreatePlayerTextDraw(playerid, 274.000, 273.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][44], 18.000, 17.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][44], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][44], 943077119);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][44], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][44], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][44], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][44], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][44], true);

    TEXT_JOBS[playerid][45] = CreatePlayerTextDraw(playerid, 345.000, 273.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][45], 18.000, 17.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][45], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][45], 943077119);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][45], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][45], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][45], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][45], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][45], true);

    TEXT_JOBS[playerid][46] = CreatePlayerTextDraw(playerid, 185.000, 321.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][46], 18.000, 17.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][46], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][46], 943077119);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][46], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][46], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][46], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][46], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][46], true);

    TEXT_JOBS[playerid][47] = CreatePlayerTextDraw(playerid, 253.000, 321.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][47], 18.000, 17.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][47], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][47], 943077119);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][47], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][47], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][47], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][47], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][47], true);

    TEXT_JOBS[playerid][48] = CreatePlayerTextDraw(playerid, 274.000, 321.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][48], 18.000, 17.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][48], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][48], 943077119);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][48], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][48], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][48], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][48], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][48], true);

    TEXT_JOBS[playerid][49] = CreatePlayerTextDraw(playerid, 345.000, 321.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][49], 18.000, 17.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][49], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][49], 943077119);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][49], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][49], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][49], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][49], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][49], true);

    TEXT_JOBS[playerid][50] = CreatePlayerTextDraw(playerid, 193.000, 194.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][50], 71.000, 11.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][50], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][50], 943077119);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][50], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][50], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][50], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][50], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][50], true);

    TEXT_JOBS[playerid][51] = CreatePlayerTextDraw(playerid, 285.000, 194.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][51], 71.000, 11.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][51], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][51], 943077119);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][51], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][51], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][51], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][51], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][51], true);

    TEXT_JOBS[playerid][52] = CreatePlayerTextDraw(playerid, 193.000, 233.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][52], 71.000, 11.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][52], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][52], 943077119);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][52], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][52], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][52], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][52], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][52], true);

    TEXT_JOBS[playerid][53] = CreatePlayerTextDraw(playerid, 285.000, 233.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][53], 71.000, 11.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][53], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][53], 943077119);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][53], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][53], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][53], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][53], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][53], true);

    TEXT_JOBS[playerid][54] = CreatePlayerTextDraw(playerid, 193.000, 276.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][54], 71.000, 11.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][54], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][54], 943077119);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][54], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][54], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][54], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][54], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][54], true);

    TEXT_JOBS[playerid][55] = CreatePlayerTextDraw(playerid, 285.000, 276.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][55], 71.000, 11.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][55], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][55], 943077119);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][55], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][55], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][55], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][55], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][55], true);

    TEXT_JOBS[playerid][56] = CreatePlayerTextDraw(playerid, 193.000, 324.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][56], 71.000, 11.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][56], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][56], 943077119);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][56], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][56], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][56], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][56], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][56], true);

    TEXT_JOBS[playerid][57] = CreatePlayerTextDraw(playerid, 285.000, 324.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][57], 71.000, 11.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][57], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][57], 943077119);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][57], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][57], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][57], 255);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][57], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][57], true);

    TEXT_JOBS[playerid][58] = CreatePlayerTextDraw(playerid, 480.000, 82.000, "x");
    PlayerTextDrawLetterSize(playerid, TEXT_JOBS[playerid][58], 0.300, 1.500);
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][58], 620.0, 25.0);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][58], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][58], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][58], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][58], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][58], 150);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][58], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][58], true);
    PlayerTextDrawSetSelectable(playerid, TEXT_JOBS[playerid][58], true);

    TEXT_JOBS[playerid][59] = CreatePlayerTextDraw(playerid, 194.000, 132.000, "Nome_Emprego");
    PlayerTextDrawLetterSize(playerid, TEXT_JOBS[playerid][59], 0.230, 0.899);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][59], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][59], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][59], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][59], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][59], 150);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][59], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][59], true);

    TEXT_JOBS[playerid][60] = CreatePlayerTextDraw(playerid, 194.000, 179.000, "Nome_Emprego");
    PlayerTextDrawLetterSize(playerid, TEXT_JOBS[playerid][60], 0.230, 0.899);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][60], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][60], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][60], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][60], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][60], 150);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][60], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][60], true);

    TEXT_JOBS[playerid][61] = CreatePlayerTextDraw(playerid, 194.000, 219.000, "Nome_Emprego");
    PlayerTextDrawLetterSize(playerid, TEXT_JOBS[playerid][61], 0.230, 0.899);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][61], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][61], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][61], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][61], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][61], 150);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][61], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][61], true);

    TEXT_JOBS[playerid][62] = CreatePlayerTextDraw(playerid, 194.000, 261.000, "Nome_Emprego");
    PlayerTextDrawLetterSize(playerid, TEXT_JOBS[playerid][62], 0.230, 0.899);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][62], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][62], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][62], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][62], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][62], 150);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][62], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][62], true);

    TEXT_JOBS[playerid][63] = CreatePlayerTextDraw(playerid, 194.000, 308.000, "Nome_Emprego");
    PlayerTextDrawLetterSize(playerid, TEXT_JOBS[playerid][63], 0.230, 0.899);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][63], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][63], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][63], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][63], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][63], 150);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][63], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][63], true);

    TEXT_JOBS[playerid][64] = CreatePlayerTextDraw(playerid, 193.000, 147.000, "1000");
    PlayerTextDrawLetterSize(playerid, TEXT_JOBS[playerid][64], 0.240, 0.899);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][64], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][64], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][64], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][64], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][64], 150);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][64], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][64], true);

    TEXT_JOBS[playerid][65] = CreatePlayerTextDraw(playerid, 193.000, 195.000, "1000");
    PlayerTextDrawLetterSize(playerid, TEXT_JOBS[playerid][65], 0.240, 0.899);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][65], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][65], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][65], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][65], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][65], 150);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][65], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][65], true);

    TEXT_JOBS[playerid][66] = CreatePlayerTextDraw(playerid, 193.000, 234.000, "1000");
    PlayerTextDrawLetterSize(playerid, TEXT_JOBS[playerid][66], 0.240, 0.899);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][66], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][66], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][66], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][66], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][66], 150);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][66], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][66], true);

    TEXT_JOBS[playerid][67] = CreatePlayerTextDraw(playerid, 193.000, 277.000, "1000");
    PlayerTextDrawLetterSize(playerid, TEXT_JOBS[playerid][67], 0.240, 0.899);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][67], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][67], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][67], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][67], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][67], 150);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][67], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][67], true);

    TEXT_JOBS[playerid][68] = CreatePlayerTextDraw(playerid, 193.000, 325.000, "1000");
    PlayerTextDrawLetterSize(playerid, TEXT_JOBS[playerid][68], 0.240, 0.899);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][68], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][68], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][68], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][68], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][68], 150);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][68], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][68], true);

    TEXT_JOBS[playerid][69] = CreatePlayerTextDraw(playerid, 283.000, 146.000, "R$:");
    PlayerTextDrawLetterSize(playerid, TEXT_JOBS[playerid][69], 0.230, 0.999);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][69], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][69], 579543807);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][69], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][69], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][69], 150);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][69], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][69], true);

    TEXT_JOBS[playerid][70] = CreatePlayerTextDraw(playerid, 283.000, 194.000, "R$:");
    PlayerTextDrawLetterSize(playerid, TEXT_JOBS[playerid][70], 0.230, 0.999);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][70], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][70], 579543807);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][70], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][70], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][70], 150);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][70], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][70], true);

    TEXT_JOBS[playerid][71] = CreatePlayerTextDraw(playerid, 283.000, 233.000, "R$:");
    PlayerTextDrawLetterSize(playerid, TEXT_JOBS[playerid][71], 0.230, 0.999);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][71], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][71], 579543807);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][71], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][71], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][71], 150);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][71], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][71], true);

    TEXT_JOBS[playerid][72] = CreatePlayerTextDraw(playerid, 283.000, 276.000, "R$:");
    PlayerTextDrawLetterSize(playerid, TEXT_JOBS[playerid][72], 0.230, 0.999);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][72], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][72], 579543807);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][72], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][72], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][72], 150);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][72], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][72], true);

    TEXT_JOBS[playerid][73] = CreatePlayerTextDraw(playerid, 283.000, 324.000, "R$:");
    PlayerTextDrawLetterSize(playerid, TEXT_JOBS[playerid][73], 0.230, 0.999);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][73], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][73], 579543807);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][73], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][73], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][73], 150);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][73], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][73], true);

    TEXT_JOBS[playerid][74] = CreatePlayerTextDraw(playerid, 299.000, 147.000, "2000");
    PlayerTextDrawLetterSize(playerid, TEXT_JOBS[playerid][74], 0.210, 0.899);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][74], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][74], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][74], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][74], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][74], 150);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][74], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][74], true);

    TEXT_JOBS[playerid][75] = CreatePlayerTextDraw(playerid, 299.000, 194.000, "2000");
    PlayerTextDrawLetterSize(playerid, TEXT_JOBS[playerid][75], 0.210, 0.899);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][75], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][75], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][75], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][75], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][75], 150);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][75], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][75], true);

    TEXT_JOBS[playerid][76] = CreatePlayerTextDraw(playerid, 299.000, 234.000, "2000");
    PlayerTextDrawLetterSize(playerid, TEXT_JOBS[playerid][76], 0.210, 0.899);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][76], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][76], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][76], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][76], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][76], 150);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][76], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][76], true);

    TEXT_JOBS[playerid][77] = CreatePlayerTextDraw(playerid, 299.000, 277.000, "2000");
    PlayerTextDrawLetterSize(playerid, TEXT_JOBS[playerid][77], 0.210, 0.899);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][77], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][77], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][77], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][77], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][77], 150);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][77], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][77], true);

    TEXT_JOBS[playerid][78] = CreatePlayerTextDraw(playerid, 299.000, 325.000, "2000");
    PlayerTextDrawLetterSize(playerid, TEXT_JOBS[playerid][78], 0.210, 0.899);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][78], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][78], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][78], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][78], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][78], 150);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][78], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][78], true);

    TEXT_JOBS[playerid][79] = CreatePlayerTextDraw(playerid, 270.000, 381.000, "<<");
    PlayerTextDrawLetterSize(playerid, TEXT_JOBS[playerid][79], 0.300, 1.500);
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][79], 325.0, 25.0);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][79], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][79], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][79], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][79], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][79], 150);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][79], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][79], true);
    PlayerTextDrawSetSelectable(playerid, TEXT_JOBS[playerid][79], true);

    TEXT_JOBS[playerid][80] = CreatePlayerTextDraw(playerid, 343.000, 381.000, ">>");
    PlayerTextDrawLetterSize(playerid, TEXT_JOBS[playerid][80], 0.300, 1.500);
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][80], 450.0, 25.0);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][80], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][80], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][80], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][80], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][80], 150);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][80], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][80], true);
    PlayerTextDrawSetSelectable(playerid, TEXT_JOBS[playerid][80], true);

    TEXT_JOBS[playerid][81] = CreatePlayerTextDraw(playerid, 305.000, 383.000, "100");
    PlayerTextDrawLetterSize(playerid, TEXT_JOBS[playerid][81], 0.280, 1.099);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][81], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][81], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][81], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][81], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][81], 150);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][81], TEXT_DRAW_FONT_3);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][81], true);

    TEXT_JOBS[playerid][82] = CreatePlayerTextDraw(playerid, 270.000, 364.000, "Atual:");
    PlayerTextDrawLetterSize(playerid, TEXT_JOBS[playerid][82], 0.240, 1.299);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][82], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][82], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][82], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][82], 1);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][82], 150);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][82], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][82], true);

    TEXT_JOBS[playerid][83] = CreatePlayerTextDraw(playerid, 296.000, 365.000, "Caminhoneiro");
    PlayerTextDrawLetterSize(playerid, TEXT_JOBS[playerid][83], 0.230, 1.199);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][83], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][83], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][83], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][83], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][83], 150);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][83], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][83], true);

    TEXT_JOBS[playerid][84] = CreatePlayerTextDraw(playerid, 427.000, 344.000, "_");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][84], 61.000, 59.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][84], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][84], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][84], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][84], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][84], 85);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][84], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][84], false);
    PlayerTextDrawSetPreviewModel(playerid, TEXT_JOBS[playerid][84], 190);
    PlayerTextDrawSetPreviewRot(playerid, TEXT_JOBS[playerid][84], 0.000, 0.000, -140.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, TEXT_JOBS[playerid][84], 0, 0);

    TEXT_JOBS[playerid][85] = CreatePlayerTextDraw(playerid, 418.000, 374.000, "_");
    PlayerTextDrawTextSize(playerid, TEXT_JOBS[playerid][85], 41.000, 32.000);
    PlayerTextDrawAlignment(playerid, TEXT_JOBS[playerid][85], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_JOBS[playerid][85], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_JOBS[playerid][85], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_JOBS[playerid][85], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_JOBS[playerid][85], 0);
    PlayerTextDrawFont(playerid, TEXT_JOBS[playerid][85], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, TEXT_JOBS[playerid][85], false);
    PlayerTextDrawSetPreviewModel(playerid, TEXT_JOBS[playerid][85], 1277);
    PlayerTextDrawSetPreviewRot(playerid, TEXT_JOBS[playerid][85], 0.000, 0.000, 35.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, TEXT_JOBS[playerid][85], 0, 0);

    POST_CONCERTO_ELETRI[playerid][0] = CreatePlayerTextDraw(playerid, 358.000, 168.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, POST_CONCERTO_ELETRI[playerid][0], 211.000, 84.000);
    PlayerTextDrawAlignment(playerid, POST_CONCERTO_ELETRI[playerid][0], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, POST_CONCERTO_ELETRI[playerid][0], -12254977);
    PlayerTextDrawSetShadow(playerid, POST_CONCERTO_ELETRI[playerid][0], 0);
    PlayerTextDrawSetOutline(playerid, POST_CONCERTO_ELETRI[playerid][0], 0);
    PlayerTextDrawBackgroundColour(playerid, POST_CONCERTO_ELETRI[playerid][0], 255);
    PlayerTextDrawFont(playerid, POST_CONCERTO_ELETRI[playerid][0], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, POST_CONCERTO_ELETRI[playerid][0], true);

    POST_CONCERTO_ELETRI[playerid][1] = CreatePlayerTextDraw(playerid, 368.000, 168.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, POST_CONCERTO_ELETRI[playerid][1], 8.000, 84.000);
    PlayerTextDrawAlignment(playerid, POST_CONCERTO_ELETRI[playerid][1], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, POST_CONCERTO_ELETRI[playerid][1], -1);
    PlayerTextDrawSetShadow(playerid, POST_CONCERTO_ELETRI[playerid][1], 0);
    PlayerTextDrawSetOutline(playerid, POST_CONCERTO_ELETRI[playerid][1], 0);
    PlayerTextDrawBackgroundColour(playerid, POST_CONCERTO_ELETRI[playerid][1], 255);
    PlayerTextDrawFont(playerid, POST_CONCERTO_ELETRI[playerid][1], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, POST_CONCERTO_ELETRI[playerid][1], true);

    POST_CONCERTO_ELETRI[playerid][2] = CreatePlayerTextDraw(playerid, 386.000, 168.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, POST_CONCERTO_ELETRI[playerid][2], 8.000, 84.000);
    PlayerTextDrawAlignment(playerid, POST_CONCERTO_ELETRI[playerid][2], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, POST_CONCERTO_ELETRI[playerid][2], -1);
    PlayerTextDrawSetShadow(playerid, POST_CONCERTO_ELETRI[playerid][2], 0);
    PlayerTextDrawSetOutline(playerid, POST_CONCERTO_ELETRI[playerid][2], 0);
    PlayerTextDrawBackgroundColour(playerid, POST_CONCERTO_ELETRI[playerid][2], 255);
    PlayerTextDrawFont(playerid, POST_CONCERTO_ELETRI[playerid][2], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, POST_CONCERTO_ELETRI[playerid][2], true);

    POST_CONCERTO_ELETRI[playerid][3] = CreatePlayerTextDraw(playerid, 402.000, 168.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, POST_CONCERTO_ELETRI[playerid][3], 8.000, 84.000);
    PlayerTextDrawAlignment(playerid, POST_CONCERTO_ELETRI[playerid][3], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, POST_CONCERTO_ELETRI[playerid][3], -1);
    PlayerTextDrawSetShadow(playerid, POST_CONCERTO_ELETRI[playerid][3], 0);
    PlayerTextDrawSetOutline(playerid, POST_CONCERTO_ELETRI[playerid][3], 0);
    PlayerTextDrawBackgroundColour(playerid, POST_CONCERTO_ELETRI[playerid][3], 255);
    PlayerTextDrawFont(playerid, POST_CONCERTO_ELETRI[playerid][3], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, POST_CONCERTO_ELETRI[playerid][3], true);

    POST_CONCERTO_ELETRI[playerid][4] = CreatePlayerTextDraw(playerid, 418.000, 168.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, POST_CONCERTO_ELETRI[playerid][4], 8.000, 84.000);
    PlayerTextDrawAlignment(playerid, POST_CONCERTO_ELETRI[playerid][4], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, POST_CONCERTO_ELETRI[playerid][4], -1);
    PlayerTextDrawSetShadow(playerid, POST_CONCERTO_ELETRI[playerid][4], 0);
    PlayerTextDrawSetOutline(playerid, POST_CONCERTO_ELETRI[playerid][4], 0);
    PlayerTextDrawBackgroundColour(playerid, POST_CONCERTO_ELETRI[playerid][4], 255);
    PlayerTextDrawFont(playerid, POST_CONCERTO_ELETRI[playerid][4], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, POST_CONCERTO_ELETRI[playerid][4], true);

    POST_CONCERTO_ELETRI[playerid][5] = CreatePlayerTextDraw(playerid, 433.000, 168.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, POST_CONCERTO_ELETRI[playerid][5], 8.000, 84.000);
    PlayerTextDrawAlignment(playerid, POST_CONCERTO_ELETRI[playerid][5], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, POST_CONCERTO_ELETRI[playerid][5], -1);
    PlayerTextDrawSetShadow(playerid, POST_CONCERTO_ELETRI[playerid][5], 0);
    PlayerTextDrawSetOutline(playerid, POST_CONCERTO_ELETRI[playerid][5], 0);
    PlayerTextDrawBackgroundColour(playerid, POST_CONCERTO_ELETRI[playerid][5], 255);
    PlayerTextDrawFont(playerid, POST_CONCERTO_ELETRI[playerid][5], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, POST_CONCERTO_ELETRI[playerid][5], true);

    POST_CONCERTO_ELETRI[playerid][6] = CreatePlayerTextDraw(playerid, 448.000, 168.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, POST_CONCERTO_ELETRI[playerid][6], 8.000, 84.000);
    PlayerTextDrawAlignment(playerid, POST_CONCERTO_ELETRI[playerid][6], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, POST_CONCERTO_ELETRI[playerid][6], -1);
    PlayerTextDrawSetShadow(playerid, POST_CONCERTO_ELETRI[playerid][6], 0);
    PlayerTextDrawSetOutline(playerid, POST_CONCERTO_ELETRI[playerid][6], 0);
    PlayerTextDrawBackgroundColour(playerid, POST_CONCERTO_ELETRI[playerid][6], 255);
    PlayerTextDrawFont(playerid, POST_CONCERTO_ELETRI[playerid][6], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, POST_CONCERTO_ELETRI[playerid][6], true);

    POST_CONCERTO_ELETRI[playerid][7] = CreatePlayerTextDraw(playerid, 463.000, 168.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, POST_CONCERTO_ELETRI[playerid][7], 8.000, 84.000);
    PlayerTextDrawAlignment(playerid, POST_CONCERTO_ELETRI[playerid][7], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, POST_CONCERTO_ELETRI[playerid][7], -1);
    PlayerTextDrawSetShadow(playerid, POST_CONCERTO_ELETRI[playerid][7], 0);
    PlayerTextDrawSetOutline(playerid, POST_CONCERTO_ELETRI[playerid][7], 0);
    PlayerTextDrawBackgroundColour(playerid, POST_CONCERTO_ELETRI[playerid][7], 255);
    PlayerTextDrawFont(playerid, POST_CONCERTO_ELETRI[playerid][7], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, POST_CONCERTO_ELETRI[playerid][7], true);

    POST_CONCERTO_ELETRI[playerid][8] = CreatePlayerTextDraw(playerid, 478.000, 168.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, POST_CONCERTO_ELETRI[playerid][8], 8.000, 84.000);
    PlayerTextDrawAlignment(playerid, POST_CONCERTO_ELETRI[playerid][8], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, POST_CONCERTO_ELETRI[playerid][8], -1);
    PlayerTextDrawSetShadow(playerid, POST_CONCERTO_ELETRI[playerid][8], 0);
    PlayerTextDrawSetOutline(playerid, POST_CONCERTO_ELETRI[playerid][8], 0);
    PlayerTextDrawBackgroundColour(playerid, POST_CONCERTO_ELETRI[playerid][8], 255);
    PlayerTextDrawFont(playerid, POST_CONCERTO_ELETRI[playerid][8], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, POST_CONCERTO_ELETRI[playerid][8], true);

    POST_CONCERTO_ELETRI[playerid][9] = CreatePlayerTextDraw(playerid, 493.000, 168.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, POST_CONCERTO_ELETRI[playerid][9], 8.000, 84.000);
    PlayerTextDrawAlignment(playerid, POST_CONCERTO_ELETRI[playerid][9], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, POST_CONCERTO_ELETRI[playerid][9], -1);
    PlayerTextDrawSetShadow(playerid, POST_CONCERTO_ELETRI[playerid][9], 0);
    PlayerTextDrawSetOutline(playerid, POST_CONCERTO_ELETRI[playerid][9], 0);
    PlayerTextDrawBackgroundColour(playerid, POST_CONCERTO_ELETRI[playerid][9], 255);
    PlayerTextDrawFont(playerid, POST_CONCERTO_ELETRI[playerid][9], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, POST_CONCERTO_ELETRI[playerid][9], true);

    POST_CONCERTO_ELETRI[playerid][10] = CreatePlayerTextDraw(playerid, 507.000, 168.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, POST_CONCERTO_ELETRI[playerid][10], 8.000, 84.000);
    PlayerTextDrawAlignment(playerid, POST_CONCERTO_ELETRI[playerid][10], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, POST_CONCERTO_ELETRI[playerid][10], -1);
    PlayerTextDrawSetShadow(playerid, POST_CONCERTO_ELETRI[playerid][10], 0);
    PlayerTextDrawSetOutline(playerid, POST_CONCERTO_ELETRI[playerid][10], 0);
    PlayerTextDrawBackgroundColour(playerid, POST_CONCERTO_ELETRI[playerid][10], 255);
    PlayerTextDrawFont(playerid, POST_CONCERTO_ELETRI[playerid][10], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, POST_CONCERTO_ELETRI[playerid][10], true);

    POST_CONCERTO_ELETRI[playerid][11] = CreatePlayerTextDraw(playerid, 522.000, 168.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, POST_CONCERTO_ELETRI[playerid][11], 8.000, 84.000);
    PlayerTextDrawAlignment(playerid, POST_CONCERTO_ELETRI[playerid][11], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, POST_CONCERTO_ELETRI[playerid][11], -1);
    PlayerTextDrawSetShadow(playerid, POST_CONCERTO_ELETRI[playerid][11], 0);
    PlayerTextDrawSetOutline(playerid, POST_CONCERTO_ELETRI[playerid][11], 0);
    PlayerTextDrawBackgroundColour(playerid, POST_CONCERTO_ELETRI[playerid][11], 255);
    PlayerTextDrawFont(playerid, POST_CONCERTO_ELETRI[playerid][11], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, POST_CONCERTO_ELETRI[playerid][11], true);

    POST_CONCERTO_ELETRI[playerid][12] = CreatePlayerTextDraw(playerid, 536.000, 168.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, POST_CONCERTO_ELETRI[playerid][12], 8.000, 84.000);
    PlayerTextDrawAlignment(playerid, POST_CONCERTO_ELETRI[playerid][12], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, POST_CONCERTO_ELETRI[playerid][12], -1);
    PlayerTextDrawSetShadow(playerid, POST_CONCERTO_ELETRI[playerid][12], 0);
    PlayerTextDrawSetOutline(playerid, POST_CONCERTO_ELETRI[playerid][12], 0);
    PlayerTextDrawBackgroundColour(playerid, POST_CONCERTO_ELETRI[playerid][12], 255);
    PlayerTextDrawFont(playerid, POST_CONCERTO_ELETRI[playerid][12], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, POST_CONCERTO_ELETRI[playerid][12], true);

    POST_CONCERTO_ELETRI[playerid][13] = CreatePlayerTextDraw(playerid, 550.000, 168.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, POST_CONCERTO_ELETRI[playerid][13], 8.000, 84.000);
    PlayerTextDrawAlignment(playerid, POST_CONCERTO_ELETRI[playerid][13], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, POST_CONCERTO_ELETRI[playerid][13], -1);
    PlayerTextDrawSetShadow(playerid, POST_CONCERTO_ELETRI[playerid][13], 0);
    PlayerTextDrawSetOutline(playerid, POST_CONCERTO_ELETRI[playerid][13], 0);
    PlayerTextDrawBackgroundColour(playerid, POST_CONCERTO_ELETRI[playerid][13], 255);
    PlayerTextDrawFont(playerid, POST_CONCERTO_ELETRI[playerid][13], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, POST_CONCERTO_ELETRI[playerid][13], true);

    POST_CONCERTO_ELETRI[playerid][14] = CreatePlayerTextDraw(playerid, 367.000, 171.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, POST_CONCERTO_ELETRI[playerid][14], 191.000, 25.000);
    PlayerTextDrawAlignment(playerid, POST_CONCERTO_ELETRI[playerid][14], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, POST_CONCERTO_ELETRI[playerid][14], 255);
    PlayerTextDrawSetShadow(playerid, POST_CONCERTO_ELETRI[playerid][14], 0);
    PlayerTextDrawSetOutline(playerid, POST_CONCERTO_ELETRI[playerid][14], 0);
    PlayerTextDrawBackgroundColour(playerid, POST_CONCERTO_ELETRI[playerid][14], 255);
    PlayerTextDrawFont(playerid, POST_CONCERTO_ELETRI[playerid][14], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, POST_CONCERTO_ELETRI[playerid][14], true);

    POST_CONCERTO_ELETRI[playerid][15] = CreatePlayerTextDraw(playerid, 367.000, 228.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, POST_CONCERTO_ELETRI[playerid][15], 191.000, 23.000);
    PlayerTextDrawAlignment(playerid, POST_CONCERTO_ELETRI[playerid][15], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, POST_CONCERTO_ELETRI[playerid][15], 255);
    PlayerTextDrawSetShadow(playerid, POST_CONCERTO_ELETRI[playerid][15], 0);
    PlayerTextDrawSetOutline(playerid, POST_CONCERTO_ELETRI[playerid][15], 0);
    PlayerTextDrawBackgroundColour(playerid, POST_CONCERTO_ELETRI[playerid][15], 255);
    PlayerTextDrawFont(playerid, POST_CONCERTO_ELETRI[playerid][15], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, POST_CONCERTO_ELETRI[playerid][15], true);

    POST_CONCERTO_ELETRI[playerid][16] = CreatePlayerTextDraw(playerid, 368.000, 230.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, POST_CONCERTO_ELETRI[playerid][16], 188.000, 19.000);
    PlayerTextDrawAlignment(playerid, POST_CONCERTO_ELETRI[playerid][16], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, POST_CONCERTO_ELETRI[playerid][16], 774581247);
    PlayerTextDrawSetShadow(playerid, POST_CONCERTO_ELETRI[playerid][16], 0);
    PlayerTextDrawSetOutline(playerid, POST_CONCERTO_ELETRI[playerid][16], 0);
    PlayerTextDrawBackgroundColour(playerid, POST_CONCERTO_ELETRI[playerid][16], 255);
    PlayerTextDrawFont(playerid, POST_CONCERTO_ELETRI[playerid][16], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, POST_CONCERTO_ELETRI[playerid][16], true);

    POST_CONCERTO_ELETRI[playerid][17] = CreatePlayerTextDraw(playerid, 369.000, 231.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, POST_CONCERTO_ELETRI[playerid][17], 187.000, 17.000);
    PlayerTextDrawAlignment(playerid, POST_CONCERTO_ELETRI[playerid][17], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, POST_CONCERTO_ELETRI[playerid][17], -376014081);
    PlayerTextDrawSetShadow(playerid, POST_CONCERTO_ELETRI[playerid][17], 0);
    PlayerTextDrawSetOutline(playerid, POST_CONCERTO_ELETRI[playerid][17], 0);
    PlayerTextDrawBackgroundColour(playerid, POST_CONCERTO_ELETRI[playerid][17], 255);
    PlayerTextDrawFont(playerid, POST_CONCERTO_ELETRI[playerid][17], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, POST_CONCERTO_ELETRI[playerid][17], true);

    POST_CONCERTO_ELETRI[playerid][18] = CreatePlayerTextDraw(playerid, 421.000, 175.000, "Concertando...");
    PlayerTextDrawLetterSize(playerid, POST_CONCERTO_ELETRI[playerid][18], 0.300, 1.500);
    PlayerTextDrawAlignment(playerid, POST_CONCERTO_ELETRI[playerid][18], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, POST_CONCERTO_ELETRI[playerid][18], -1);
    PlayerTextDrawSetShadow(playerid, POST_CONCERTO_ELETRI[playerid][18], 1);
    PlayerTextDrawSetOutline(playerid, POST_CONCERTO_ELETRI[playerid][18], 1);
    PlayerTextDrawBackgroundColour(playerid, POST_CONCERTO_ELETRI[playerid][18], 150);
    PlayerTextDrawFont(playerid, POST_CONCERTO_ELETRI[playerid][18], TEXT_DRAW_FONT_3);
    PlayerTextDrawSetProportional(playerid, POST_CONCERTO_ELETRI[playerid][18], true);

    POST_CONCERTO_ELETRI[playerid][19] = CreatePlayerTextDraw(playerid, 450.000, 232.000, "100%");
    PlayerTextDrawLetterSize(playerid, POST_CONCERTO_ELETRI[playerid][19], 0.300, 1.500);
    PlayerTextDrawAlignment(playerid, POST_CONCERTO_ELETRI[playerid][19], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, POST_CONCERTO_ELETRI[playerid][19], -1);
    PlayerTextDrawSetShadow(playerid, POST_CONCERTO_ELETRI[playerid][19], 1);
    PlayerTextDrawSetOutline(playerid, POST_CONCERTO_ELETRI[playerid][19], 1);
    PlayerTextDrawBackgroundColour(playerid, POST_CONCERTO_ELETRI[playerid][19], 150);
    PlayerTextDrawFont(playerid, POST_CONCERTO_ELETRI[playerid][19], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, POST_CONCERTO_ELETRI[playerid][19], true);

    POST_CONCERTO_ELETRI[playerid][20] = CreatePlayerTextDraw(playerid, 368.000, 204.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, POST_CONCERTO_ELETRI[playerid][20], 8.000, 9.000);
    PlayerTextDrawAlignment(playerid, POST_CONCERTO_ELETRI[playerid][20], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, POST_CONCERTO_ELETRI[playerid][20], 2096890111);
    PlayerTextDrawSetShadow(playerid, POST_CONCERTO_ELETRI[playerid][20], 0);
    PlayerTextDrawSetOutline(playerid, POST_CONCERTO_ELETRI[playerid][20], 0);
    PlayerTextDrawBackgroundColour(playerid, POST_CONCERTO_ELETRI[playerid][20], 255);
    PlayerTextDrawFont(playerid, POST_CONCERTO_ELETRI[playerid][20], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, POST_CONCERTO_ELETRI[playerid][20], true);

    POST_CONCERTO_ELETRI[playerid][21] = CreatePlayerTextDraw(playerid, 386.000, 214.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, POST_CONCERTO_ELETRI[playerid][21], 8.000, 9.000);
    PlayerTextDrawAlignment(playerid, POST_CONCERTO_ELETRI[playerid][21], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, POST_CONCERTO_ELETRI[playerid][21], 2096890111);
    PlayerTextDrawSetShadow(playerid, POST_CONCERTO_ELETRI[playerid][21], 0);
    PlayerTextDrawSetOutline(playerid, POST_CONCERTO_ELETRI[playerid][21], 0);
    PlayerTextDrawBackgroundColour(playerid, POST_CONCERTO_ELETRI[playerid][21], 255);
    PlayerTextDrawFont(playerid, POST_CONCERTO_ELETRI[playerid][21], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, POST_CONCERTO_ELETRI[playerid][21], true);

    POST_CONCERTO_ELETRI[playerid][22] = CreatePlayerTextDraw(playerid, 402.000, 197.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, POST_CONCERTO_ELETRI[playerid][22], 8.000, 9.000);
    PlayerTextDrawAlignment(playerid, POST_CONCERTO_ELETRI[playerid][22], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, POST_CONCERTO_ELETRI[playerid][22], 2096890111);
    PlayerTextDrawSetShadow(playerid, POST_CONCERTO_ELETRI[playerid][22], 0);
    PlayerTextDrawSetOutline(playerid, POST_CONCERTO_ELETRI[playerid][22], 0);
    PlayerTextDrawBackgroundColour(playerid, POST_CONCERTO_ELETRI[playerid][22], 255);
    PlayerTextDrawFont(playerid, POST_CONCERTO_ELETRI[playerid][22], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, POST_CONCERTO_ELETRI[playerid][22], true);

    POST_CONCERTO_ELETRI[playerid][23] = CreatePlayerTextDraw(playerid, 418.000, 219.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, POST_CONCERTO_ELETRI[playerid][23], 8.000, 9.000);
    PlayerTextDrawAlignment(playerid, POST_CONCERTO_ELETRI[playerid][23], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, POST_CONCERTO_ELETRI[playerid][23], 2096890111);
    PlayerTextDrawSetShadow(playerid, POST_CONCERTO_ELETRI[playerid][23], 0);
    PlayerTextDrawSetOutline(playerid, POST_CONCERTO_ELETRI[playerid][23], 0);
    PlayerTextDrawBackgroundColour(playerid, POST_CONCERTO_ELETRI[playerid][23], 255);
    PlayerTextDrawFont(playerid, POST_CONCERTO_ELETRI[playerid][23], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, POST_CONCERTO_ELETRI[playerid][23], true);

    POST_CONCERTO_ELETRI[playerid][24] = CreatePlayerTextDraw(playerid, 433.000, 206.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, POST_CONCERTO_ELETRI[playerid][24], 8.000, 9.000);
    PlayerTextDrawAlignment(playerid, POST_CONCERTO_ELETRI[playerid][24], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, POST_CONCERTO_ELETRI[playerid][24], 2096890111);
    PlayerTextDrawSetShadow(playerid, POST_CONCERTO_ELETRI[playerid][24], 0);
    PlayerTextDrawSetOutline(playerid, POST_CONCERTO_ELETRI[playerid][24], 0);
    PlayerTextDrawBackgroundColour(playerid, POST_CONCERTO_ELETRI[playerid][24], 255);
    PlayerTextDrawFont(playerid, POST_CONCERTO_ELETRI[playerid][24], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, POST_CONCERTO_ELETRI[playerid][24], true);

    POST_CONCERTO_ELETRI[playerid][25] = CreatePlayerTextDraw(playerid, 448.000, 211.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, POST_CONCERTO_ELETRI[playerid][25], 8.000, 9.000);
    PlayerTextDrawAlignment(playerid, POST_CONCERTO_ELETRI[playerid][25], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, POST_CONCERTO_ELETRI[playerid][25], 2096890111);
    PlayerTextDrawSetShadow(playerid, POST_CONCERTO_ELETRI[playerid][25], 0);
    PlayerTextDrawSetOutline(playerid, POST_CONCERTO_ELETRI[playerid][25], 0);
    PlayerTextDrawBackgroundColour(playerid, POST_CONCERTO_ELETRI[playerid][25], 255);
    PlayerTextDrawFont(playerid, POST_CONCERTO_ELETRI[playerid][25], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, POST_CONCERTO_ELETRI[playerid][25], true);

    POST_CONCERTO_ELETRI[playerid][26] = CreatePlayerTextDraw(playerid, 463.000, 202.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, POST_CONCERTO_ELETRI[playerid][26], 8.000, 9.000);
    PlayerTextDrawAlignment(playerid, POST_CONCERTO_ELETRI[playerid][26], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, POST_CONCERTO_ELETRI[playerid][26], 2096890111);
    PlayerTextDrawSetShadow(playerid, POST_CONCERTO_ELETRI[playerid][26], 0);
    PlayerTextDrawSetOutline(playerid, POST_CONCERTO_ELETRI[playerid][26], 0);
    PlayerTextDrawBackgroundColour(playerid, POST_CONCERTO_ELETRI[playerid][26], 255);
    PlayerTextDrawFont(playerid, POST_CONCERTO_ELETRI[playerid][26], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, POST_CONCERTO_ELETRI[playerid][26], true);

    POST_CONCERTO_ELETRI[playerid][27] = CreatePlayerTextDraw(playerid, 478.000, 218.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, POST_CONCERTO_ELETRI[playerid][27], 8.000, 9.000);
    PlayerTextDrawAlignment(playerid, POST_CONCERTO_ELETRI[playerid][27], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, POST_CONCERTO_ELETRI[playerid][27], 2096890111);
    PlayerTextDrawSetShadow(playerid, POST_CONCERTO_ELETRI[playerid][27], 0);
    PlayerTextDrawSetOutline(playerid, POST_CONCERTO_ELETRI[playerid][27], 0);
    PlayerTextDrawBackgroundColour(playerid, POST_CONCERTO_ELETRI[playerid][27], 255);
    PlayerTextDrawFont(playerid, POST_CONCERTO_ELETRI[playerid][27], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, POST_CONCERTO_ELETRI[playerid][27], true);

    POST_CONCERTO_ELETRI[playerid][28] = CreatePlayerTextDraw(playerid, 493.000, 196.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, POST_CONCERTO_ELETRI[playerid][28], 8.000, 9.000);
    PlayerTextDrawAlignment(playerid, POST_CONCERTO_ELETRI[playerid][28], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, POST_CONCERTO_ELETRI[playerid][28], 2096890111);
    PlayerTextDrawSetShadow(playerid, POST_CONCERTO_ELETRI[playerid][28], 0);
    PlayerTextDrawSetOutline(playerid, POST_CONCERTO_ELETRI[playerid][28], 0);
    PlayerTextDrawBackgroundColour(playerid, POST_CONCERTO_ELETRI[playerid][28], 255);
    PlayerTextDrawFont(playerid, POST_CONCERTO_ELETRI[playerid][28], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, POST_CONCERTO_ELETRI[playerid][28], true);

    POST_CONCERTO_ELETRI[playerid][29] = CreatePlayerTextDraw(playerid, 507.000, 207.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, POST_CONCERTO_ELETRI[playerid][29], 8.000, 9.000);
    PlayerTextDrawAlignment(playerid, POST_CONCERTO_ELETRI[playerid][29], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, POST_CONCERTO_ELETRI[playerid][29], 2096890111);
    PlayerTextDrawSetShadow(playerid, POST_CONCERTO_ELETRI[playerid][29], 0);
    PlayerTextDrawSetOutline(playerid, POST_CONCERTO_ELETRI[playerid][29], 0);
    PlayerTextDrawBackgroundColour(playerid, POST_CONCERTO_ELETRI[playerid][29], 255);
    PlayerTextDrawFont(playerid, POST_CONCERTO_ELETRI[playerid][29], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, POST_CONCERTO_ELETRI[playerid][29], true);

    POST_CONCERTO_ELETRI[playerid][30] = CreatePlayerTextDraw(playerid, 522.000, 215.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, POST_CONCERTO_ELETRI[playerid][30], 8.000, 9.000);
    PlayerTextDrawAlignment(playerid, POST_CONCERTO_ELETRI[playerid][30], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, POST_CONCERTO_ELETRI[playerid][30], 2096890111);
    PlayerTextDrawSetShadow(playerid, POST_CONCERTO_ELETRI[playerid][30], 0);
    PlayerTextDrawSetOutline(playerid, POST_CONCERTO_ELETRI[playerid][30], 0);
    PlayerTextDrawBackgroundColour(playerid, POST_CONCERTO_ELETRI[playerid][30], 255);
    PlayerTextDrawFont(playerid, POST_CONCERTO_ELETRI[playerid][30], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, POST_CONCERTO_ELETRI[playerid][30], true);

    POST_CONCERTO_ELETRI[playerid][31] = CreatePlayerTextDraw(playerid, 536.000, 202.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, POST_CONCERTO_ELETRI[playerid][31], 8.000, 9.000);
    PlayerTextDrawAlignment(playerid, POST_CONCERTO_ELETRI[playerid][31], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, POST_CONCERTO_ELETRI[playerid][31], 2096890111);
    PlayerTextDrawSetShadow(playerid, POST_CONCERTO_ELETRI[playerid][31], 0);
    PlayerTextDrawSetOutline(playerid, POST_CONCERTO_ELETRI[playerid][31], 0);
    PlayerTextDrawBackgroundColour(playerid, POST_CONCERTO_ELETRI[playerid][31], 255);
    PlayerTextDrawFont(playerid, POST_CONCERTO_ELETRI[playerid][31], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, POST_CONCERTO_ELETRI[playerid][31], true);

    POST_CONCERTO_ELETRI[playerid][32] = CreatePlayerTextDraw(playerid, 550.000, 219.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, POST_CONCERTO_ELETRI[playerid][32], 8.000, 9.000);
    PlayerTextDrawAlignment(playerid, POST_CONCERTO_ELETRI[playerid][32], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, POST_CONCERTO_ELETRI[playerid][32], 2096890111);
    PlayerTextDrawSetShadow(playerid, POST_CONCERTO_ELETRI[playerid][32], 0);
    PlayerTextDrawSetOutline(playerid, POST_CONCERTO_ELETRI[playerid][32], 0);
    PlayerTextDrawBackgroundColour(playerid, POST_CONCERTO_ELETRI[playerid][32], 255);
    PlayerTextDrawFont(playerid, POST_CONCERTO_ELETRI[playerid][32], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, POST_CONCERTO_ELETRI[playerid][32], true);

    POST_CONCERTO_ELETRI[playerid][33] = CreatePlayerTextDraw(playerid, 563.000, 153.000, "X");
    PlayerTextDrawLetterSize(playerid, POST_CONCERTO_ELETRI[playerid][33], 0.300, 1.500);
    PlayerTextDrawTextSize(playerid, POST_CONCERTO_ELETRI[playerid][33], 620.0, 25.0);
    PlayerTextDrawAlignment(playerid, POST_CONCERTO_ELETRI[playerid][33], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, POST_CONCERTO_ELETRI[playerid][33], 255);
    PlayerTextDrawSetShadow(playerid, POST_CONCERTO_ELETRI[playerid][33], 1);
    PlayerTextDrawSetOutline(playerid, POST_CONCERTO_ELETRI[playerid][33], 0);
    PlayerTextDrawBackgroundColour(playerid, POST_CONCERTO_ELETRI[playerid][33], 150);
    PlayerTextDrawFont(playerid, POST_CONCERTO_ELETRI[playerid][33], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, POST_CONCERTO_ELETRI[playerid][33], true);
    PlayerTextDrawSetSelectable(playerid, POST_CONCERTO_ELETRI[playerid][33], true);
    return 1;
}
