#include <YSI_Coding\y_hooks>

//Maximo de TextDraws da Concessionaria
#define MAX_TEXTDRAW_CONCE 47
#define MAX_TEXTDRAW_GARAGE 16

//Index da TextDraw que vai começar contar os Veiuculos
#define INDEX_TEXT_VEHICLE 8

//Botoes da Concessionaria
#define INPUT_COMPRAR_VEICULO 18
#define INPUT_TESTAR_VEICULO 19
#define INPUT_SAIR_CONCE 37
#define INPUT_VOLTAR_PAGINA 42
#define INPUT_PROXIMA_PAGINA 43

new const VehiclePreviewTextDraw[] = {8, 9, 10, 11, 12, 13, 14, 15};
new const VehicleValueTextDraw[] = {28, 29, 30, 31, 32, 33, 34, 35};
#define DEFINE_TEXT_NAME 39
#define CONTADOR_DE_PAGINAS 45
//new const VehicleNameTextDraw[] = {39};


//Botoes da Garagem
#define INPUT_VOLTAR_GARAGE 9
#define INPUT_PROXIMO_GARAGE 10
#define INPUT_FECHAR_GARAGE 11
#define INPUT_GUARDAR_GARAGE 15
#define INPUT_USAR_GARAGE 14

// Distancia maxima para guardar carro ou moto em sua respectiva garagem.
#define GARAGE_STORE_DISTANCE 5.0

//Textdraw que indica o primeiro veiculo da garagem
#define INICIO_GARAGE_VEICULO 2
//Index da Textdraw que vai guetar a skin do player na garagem
#define SET_SKIN_PLAYER_GARAGE 5

//Posição dos Veiculos que vao servir para ser vizualizados na hora compra
#define ViewCarrosPosition 1989.8955,2081.1311,11.1561,86.2868
#define ViewBarcosPosition 166.4019,-1999.3208,0.1385,191.3002
#define ViewAeronavesPosition 1993.6687,2079.3027,19.5200,359.8685

//Posição do /conce
#define PositionCompra 1995.2401,2068.0896,10.9922

//Posição da Onde Serar espawnado os Carros e Motos pos compra
#define SpawnPXCarsMotrs  1898.9298
#define SpawnPYCarsMotrs  2137.5181
#define SpawnPZCarsMotrs  10.4594
#define SpawnPACarsMotrs  269.3345

//Posição da Onde Serar espawnado os Barcos e Navios pos compra
#define SpawnPXBoat -1449.9453
#define SpawnPYBoat 355.7092
#define SpawnPZBoat -0.1263
#define SpawnPABoat 271.0006
 
//Posição da Onde Serar espawnado as Aeronaveis pos compra

#define SpawnPXAircraft 1574.4979
#define SpawnPYAircraft 1169.7212
#define SpawnPZAircraft 11.0552
#define SpawnPAAircraft 354.4823
 
//Setar Cameras

//Definição do switch
#define SHOWROOM_CAM_CAR    0
#define SHOWROOM_CAM_BOAT   1
#define SHOWROOM_CAM_AIR    2


/* CAMERA DE CARROS E MOTOS*/
#define PostionSetPlayerCameraP 1982.523681, 2074.433593, 11.622305 //SetarCamera
#define PositionCameraLookAt  1986.234008, 2077.771728, 11.320873 //Paralascar a camera

/* CAMERA DE BARCOS E NAVIOS */

#define PositionSetPCameraN 177.290435, -2028.399169, 1.105595
#define PositionLookAtNavios 174.950592, -2023.981689, 1.211057

/* CAMERA DE AERONAVEIS */

#define PositionSetCameraAV 1979.375122, 2099.637695, 19.000322
#define PositionLookAtAeronaveis 1982.591186, 2095.810302, 19.092517

/*  CAMERA DA GARAGEM DE CARROS  E MOTOS    */

#define CameraGaragemCarros 2122.943115, 997.680236, 11.303833
#define LockAtGaragemCarros 2125.859375, 1001.737060, 11.108572

/* CAMERA DA GARAGEM DE AERONAVEIS */

#define CameraGaragemAero 1466.751831, 1257.178588, 11.743829
#define CameraLockGaragemAero 1469.265991, 1252.869628, 11.408462

/* CAMERA DA GARAGEM DE BARCOS*/

#define CameraGaragemBarcos 206.460311, -1931.188842, 0.732729
#define CameraLockAtBarcos 204.994186, -1926.409912, 0.619459

//Isso aqui é pra pegar todos os veiculos que vão está disponivel para compra
#define MAX_SHOWROOM_VEHICLES  sizeof(VehicleShowroomList)

//Numero de Veiculos que terão por pagina
#define VEHICLES_PER_PAGE  8



//Quantidade Maxima que o player pode comprar de veiculo
#define MAX_VEHICLES_PLAYER 15

//Quantidade de Veiculos que podem ser exibidos por pagina na garagem
#define MAX_GARAGEM_VEHICLES 3

//ID de tipos de garagem
#define GARAGEM_CARRO_MOTO   0
#define GARAGEM_AERONAVE     1
#define GARAGEM_BARCO        2


//Define O Primeiro Veiculo
#define GARAGEM_SLOT_START   2
//Define o Ultimo Veiuclo
#define GARAGEM_SLOT_END     4


//enum que pega dados do veiculo
enum E_PLAYERVEHICLE
{
    VehicleModelo, //Modelo do Veiculo
    VehID, //ID do Veiculo
    Float:VehConceX, //PEGAR POSIÇÔES DO VEICULO
    Float:VehConceY,
    Float:VehConceZ,
    Float:VehConceA,
    VehPlayerName[MAX_PLAYER_NAME + 1]
};

new pDadosVehiclePlayer[MAX_PLAYERS][MAX_VEHICLES_PLAYER][E_PLAYERVEHICLE];
new pVehicleAcount[MAX_PLAYERS];
new pSelectedPreviewModel[MAX_PLAYERS]; //Variavel para quando clickar em algum veiculo Preview da concessionaria
new pSelectedPreviewIndex[MAX_PLAYERS]; //para selecionar o ID do veiculo de VehicleShowroomList



//Setar Camerar Baseando no tipo de garagem
new RestartCameraGaragem[MAX_PLAYERS];

//Controlador do tipo de garagem
new PlayerGarageType[MAX_PLAYERS];
new PlayerGaragePage[MAX_PLAYERS];
new GaragePageVehicleIndex[MAX_PLAYERS][MAX_GARAGEM_VEHICLES];
new bool:PlayerVehiclesLoaded[MAX_PLAYERS];
new bool:PlayerGarageOpen[MAX_PLAYERS];
new bool:PlayerConcessionariaOpen[MAX_PLAYERS];
new Float:PlayerGarageEntryPos[MAX_PLAYERS][3];

//Variaveis para Controlar o uso de veiculos
new PlayerUsedVehicleID[MAX_PLAYERS][MAX_VEHICLES_PLAYER];
new PlayerUsedVehicleGameID[MAX_PLAYERS][MAX_VEHICLES_PLAYER]; // ID do veículo no CreateVehicle


//Veriaveis para Controlar as Cameras

new gCameraType[MAX_PLAYERS];
new bool:UpdateCamera[MAX_PLAYERS];

//Garantir que as cameras da Concessionaria vai ser setada Corretamente
new bool:UpdateCameraConce[MAX_PLAYERS]; 
new RestartCameraConce[MAX_PLAYERS];

//Variavel que cria o veiculo na concessionaria para vizualização

new ConceVehicle[MAX_PLAYERS];

//ID DOS VEICULOS DE ESPOSICAO
new VehicleIDstatic[] =
{
    560,
    468,
    411,
    412,
    404,
    413,
    415
};


//Posicoes de Veiculo de Exposicao do sistema de Concessionaria
new Float:PostionVehicleStatic[][] = 
{
    {1994.4695,2096.4023,11.1557,359.0835},
    {2003.6025,2095.4661,11.0855,0.6519},
    {2003.6561,2084.6230,11.0843,273.5892},
    {2003.5924,2076.1741,11.1799,146.4514},
    {2003.3888,2068.6333,11.0653,29.1419},
    {1995.7448,2085.5315,11.5468,87.5920},
    {1995.7546,2076.6013,11.2703,86.8209}
};

new VehicleStaticsModel[7]; //Variavel dos veiculos em esposicao
new VarDestroyVehicle[MAX_PLAYERS] = INVALID_VEHICLE_ID; //Variavel para destruir os Veiculo Conforme Muda
new bool:ConcePreviewInvulnerable[MAX_VEHICLES];


//id de veiculos diponiveis na loja



/*
    SE FOR MECHER NA QUANTIDADE DE VEICULOS DISPONIVEIS PARA COMPRAR NA CONCESSIONARIA 
    LEMBRE VER ONCLICK TEXTDRAW PORQUE COMO PARA VER OS CARRO E MOTO É UMA POSIÇÃO DENTRO DA
    CONCESSIONARIA AERONAVES E BARCOS/NAVIOS ELES TEM QUE SER FORA DA CONCESSIONARIA POR ISSO TEM


    ViewCarrosPosition SÃO OS VEICULOS QUE VÃO ESTÁ DISPONIVEIS DENTRO DA CONCESSIONARIA
    COMO MOTOS E CARROS


    ViewAeronavesPosition COMO SÃO AERONAVEIS EU FIZ UM HELIPONTO EM CIMA DA CONCESSIONARIA
    ONDE OS PLAYERS PODERAM VIZUALIZAR AERONAVEIS DISPONIVEIS PARA COMPRA

    ViewBarcosPosition AQUI COMO SÃO BARCOS/NAVIOS JA É OUTRA POSIÇÃO 
    SE FOR MECHER NA QUANTIDADE DE CARROS LEMBREM VE VER 

    ClickConceTextDraw(playerid, PlayerText: playertextid)

    E TAMBEM DA UMA OLHAS EM UpdateShowroomVehicles(playerid)
    CALANGO SECO ENTENDIDO FEDOR DE VERILHA PELUDA 

*/

// Lista com os modelos disponíveis na loja
new const VehicleShowroomList[] = {
    400, // Landstalker veiculo **1** [0]
    401, // Bravura veiculo **2** [1]
    402, // Buffalo veiculo **3** [2] 
    404, // Perennial veiculo **4** [3]
    405, // Sentinel Veiculo **5** [4]
    410, // Manana Veiculo **6** [5]
    411, // Infernus Veiculo **7** [6]
    412, // Voodoo Veiculo **8** [7]
    413, // Pony Veiculo **9** [8]
    415, // Cheetah Veiculo **10** [9]
    418, // Moonbeam Veiculo **11** [10]
    419, // Esperanto Veiculo **12** [11]
    421, // Washington Veiculo **13** [12]
    422, // Bobcat Veiculo **14** [13]
    424, // BF Injection Veiculo **15** [14]
    426, // Premier Veiculo **16** [15]
    429, // Banshee Veiculo **17** [16]
    434, // Hotknife Veiculo **18** [17]
    436, // Previon Veiculo **19** [18]
    439, // Stallion Veiculo **20** [19]
    440, // Rumpo Veiculo **21** [20]
    445, // Admiral Veiculo **22** [21]
    451, // Turismo Veiculo **23** [22]
    458, // Solair Veiculo **24** [23]
    459, // RC Van Veiculo **25** [24]
    466, // Glendale Veiculo **26** [25]
    467, // Oceanic Veiculo **27** [26]
    474, // Hermes Veiculo **28** [27]
    475, // Sabre Veiculo **29** [28] 
    477, // ZR-350 Veiculo **30** [29] 
    479, // Regina Veiculo **31** [30]
    480, // Comet Veiculo **32** [31]
    482, // Burrito Veiculo **33** [32]
    483, // Camper Veiculo **34** [33]
    489, // Rancher Veiculo **35** [34]
    491, // Virgo Veiculo **36** [35]
    492, // Greenwood Veiculo **37** [36]
    494, // Hotring C Veiculo **38** [37]
    495, // Sandking Veiculo **39** [38]
    496, // Blista Compact veiculo **40** [39]
    500, // Mesa Veiculo **41** [40]
    502, // Hotring A Veiculo **42** [41]
    503, // Hotring B Veiculo **43** [42]
    506, // Super GT Veiculo **44** [43]
    507, // Elegant Veiculo **45** [44]
    516, // Nebula Veiculo **46** [45]
    517, // Majestic Veiculo **47** [46]
    518, // Buccaneer Veiculo **48** [47]
    526, // Fortune Veiculo **49** [48]
    527, // Cadrona Veiculo **50** [49]
    529, // Willard Veiculo **51** [50]
    533, // Feltzer Veiculo **52** [51]
    534, // Remington Veiculo **53** [52]
    535, // Slamvan Veiculo **54** [53]
    536, // Blade Veiculo **55** [54]
    540, // Vincent Veiculo **56** [55]
    541, // Bullet Veiculo *57** [56]
    542, // Clover Veiculo **58** [57]
    543, // Sadler Veiculo **59** [58]
    545, // Hustler Veiculo **60** [59]
    546, // Intruder Veiculo **61** [60]
    547, // Primo Veiculo **62** [61]
    549, // Tampa Veiculo **63** [62]
    550, // Sunrise Veiculo **64** [63]
    551, // Merit Veiculo **65** [64]
    554, // Yosemite Veiculo **66** [65]
    555, // Windsor Veiculo **67** [66]
    558, // Uranus Veiculo **68** [67]
    559, // Jester Veiculo **69** [68]
    560, // Sultan Veiculo **70** [69]
    561, // Stratum Veiculo **71** [70]
    562, // Elegy Veiculo **72** [71]
    565, // Flash Veiculo **73** [72]
    566, // Tahoma Veiculo **74** [73]
    567, // Savanna Veiculo **75** [74]
    568, // Bandito Veiculo **76** [75]
    575, // Broadway Veiculo **77** [76]
    576, // Tornado Veiculo **78** [77]
    579, // Huntley Veiculo **79** [78]
    580, // Stafford Veiculo **80** [79]
    585, // Emperor Veiculo **81** [80]
    587, // Euros Veiculo **82** [81]
    589, // Club Veiculo **83** [82]
    600, // Picador Veiculo **84** [83]
    602, // Alpha Veiculo **85** [84]
    603, // Phoenix Veiculo **86** [85]
    461, // PCJ-600 Veiculo **87** [86]
    462, // Faggio Veiculo **88** [87]
    463, // Freeway Veiculo **89** [88]
    468, // Sanchez Veiculo **90** [89]
    471, // Quad Veiculo **91** [90]
    521, // FCR-900 Veiculo **92** [91]
    522, // NRG-500 Veiculo **93** [92]
    446, // Squalo Veiculo **94** [93]
    452, // Speeder Veiculo **95** [94]
    453, // Reefer Veiculo **96** [95]
    454, // Tropic Veiculo **97** [96]
    472, // Coastguard Veiculo **98** [97]
    473, // Dinghy Veiculo **99** [98]
    484, // Marquis Veiculo **100** [99]
    493, // Jetmax Veciulo **101** [100]
    539, // Vortex Veiculo **102** [101]
    595, // Launch Veiculo **103** [102]
    417, // Leviathan Veiculo **104** [103]
    447, // Seasparrow Veiculo **105** [104]
    469, // Sparrow Veiculo **106** [105]
    476, // Rustler Veiculo **107** [106]
    487, // Maverick Veiculo **108** [107]
    512, // Cropduster Veiculo **109** [108]
    513, // Stuntplane Veiculo **110** [109]
    563, // Raindance Veiculo **111** [110]
    593 // Dodo Veiculo **112** [111]

};



// Página atual de veículos que o jogador está vendo
new PlayerCurrentVehiclePage[MAX_PLAYERS];

//Setar Informações nas Textdrawns
enum VehicleData 
{
    vValor
};


//Definição de preços e quilometragem
new VehicleStore[][VehicleData] = {
    //======= | MOTOS E CARROS ============//
    {25000}, // Landstalker
    {18000}, // Bravura
    {30000}, // Buffalo
    {17000}, // Perennial
    {22000}, // Sentinel
    {16000}, // Manana
    {50000}, // Infernus
    {19000}, // Voodoo
    {21000}, // Pony
    {47000}, // Cheetah
    {20000}, // Moonbeam
    {19000}, // Esperanto
    {25000}, // Washington
    {23000}, // Bobcat
    {28000}, // BF Injection
    {26000}, // Premier
    {48000}, // Banshee
    {31000}, // Hotknife
    {18500}, // Previon
    {21000}, // Stallion
    {23000}, // Rumpo
    {24000}, // Admiral
    {52000}, // Turismo
    {20000}, // Solair
    {99999}, // RC Van
    {18000}, // Glendale
    {18000}, // Oceanic
    {21000}, // Hermes
    {26000}, // Sabre
    {47000}, // ZR-350
    {20000}, // Regina
    {35000}, // Comet
    {25000}, // Burrito
    {27000}, // Camper
    {28000}, // Rancher
    {22000}, // Virgo
    {20000}, // Greenwood
    {60000}, // Hotring C
    {48000}, // Sandking
    {26000}, // Blista Compact
    {25000}, // Mesa
    {60000}, // Hotring A
    {60000}, // Hotring B
    {52000}, // Super GT
    {24000}, // Elegant
    {18000}, // Nebula
    {21000}, // Majestic
    {22000}, // Buccaneer
    {20000}, // Fortune
    {21000}, // Cadrona
    {19000}, // Willard
    {26000}, // Feltzer
    {25000}, // Remington
    {27000}, // Slamvan
    {28000}, // Blade
    {25000}, // Vincent
    {54000}, // Bullet
    {19000}, // Clover
    {23000}, // Sadler
    {21000}, // Hustler
    {19000}, // Intruder
    {20000}, // Primo
    {21000}, // Tampa
    {22000}, // Sunrise
    {26000}, // Merit
    {35000}, // Yosemite
    {32000}, // Windsor
    {33000}, // Uranus
    {37000}, // Jester
    {38000}, // Sultan
    {25000}, // Stratum
    {34000}, // Elegy
    {23000}, // Flash
    {21000}, // Tahoma
    {22000}, // Savanna
    {24000}, // Bandito
    {27000}, // Broadway
    {25000}, // Tornado
    {28000}, // Huntley
    {24000}, // Stafford
    {19000}, // Emperor
    {35000}, // Euros
    {20000}, // Club
    {21000}, // Picador
    {39000}, // Alpha
    {45000}, // Phoenix
    {40000}, // PCJ-600
    {12000}, // Faggio
    {25000}, // Freeway
    {22000}, // Sanchez
    {18000}, // Quad
    {26000}, // FCR-900
    {50000}, // NRG-500
    // ===== | Barcos | =======//
    {80000}, // Squalo
    {85000}, // Speeder
    {70000}, // Reefer
    {90000}, // Tropic
    {65000}, // Coastguard
    {62000}, // Dinghy
    {95000}, // Marquis
    {100000}, // Jetmax
    {95000}, // Vortex
    {110000}, // Launch
    // ===== | Aeronaves|  =======//
    {200000}, // Leviathan
    {180000}, // Seasparrow
    {150000}, // Sparrow
    {250000}, // Rustler
    {220000}, // Maverick
    {260000}, // Cropduster
    {270000}, // Stuntplane
    {350000}, // Raindance
    {300000}  // Dodo
};


//Pegar o nome de Todos os Veiculos da Concessionaria
static const VehicleNames[][] = {
    "Landstalker", "Bravura", "Buffalo", "Linerunner", "Perennial", "Sentinel", "Dumper", "Firetruck",
    "Trashmaster", "Stretch", "Manana", "Infernus", "Voodoo", "Pony", "Mule", "Cheetah", "Ambulance",
    "Leviathan", "Moonbeam", "Esperanto", "Taxi", "Washington", "Bobcat", "Mr Whoopee", "BF Injection",
    "Hunter", "Premier", "Enforcer", "Securicar", "Banshee", "Predator", "Bus", "Rhino", "Barracks",
    "Hotknife", "Articulated Trailer", "Previon", "Coach", "Cabbie", "Stallion", "Rumpo", "RC Bandit",
    "Romero", "Packer", "Monster", "Admiral", "Squalo", "Seasparrow", "Pizzaboy", "Tram", "Trailer",
    "Turismo", "Speeder", "Reefer", "Tropic", "Flatbed", "Yankee", "Caddy", "Solair", "Berkley's RC Van",
    "Skimmer", "PCJ-600", "Faggio", "Freeway", "RC Baron", "RC Raider", "Glendale", "Oceanic", "Sanchez",
    "Sparrow", "Patriot", "Quad", "Coastguard", "Dinghy", "Hermes", "Sabre", "Rustler", "ZR-350", "Walton",
    "Regina", "Comet", "BMX", "Burrito", "Camper", "Marquis", "Baggage", "Dozer", "Maverick", "News Chopper",
    "Rancher", "FBI Rancher", "Virgo", "Greenwood", "Jetmax", "Hotring Racer", "Sandking", "Blista Compact",
    "Police Maverick", "Boxville", "Benson", "Mesa", "RC Goblin", "Hotring Racer A", "Hotring Racer B",
    "Bloodring Banger", "Rancher", "Super GT", "Elegant", "Journey", "Bike", "Mountain Bike",
    "Beagle", "Cropduster", "Stuntplane", "Tanker", "Roadtrain", "Nebula", "Majestic", "Buccaneer", "Shamal",
    "Hydra", "FCR-900", "NRG-500", "HPV1000", "Cement Truck", "Tow Truck", "Fortune", "Cadrona", "FBI Truck",
    "Willard", "Forklift", "Tractor", "Combine Harvester", "Feltzer", "Remington", "Slamvan", "Blade",
    "Freight", "Streak", "Vortex", "Vincent", "Bullet", "Clover", "Sadler", "Firetruck LA", "Hustler",
    "Intruder", "Primo", "Cargobob", "Tampa", "Sunrise", "Merit", "Utility Van", "Nevada", "Yosemite",
    "Windsor", "Monster A", "Monster B", "Uranus", "Jester", "Sultan", "Stratum", "Elegy", "Raindance",
    "RC Tiger", "Flash", "Tahoma", "Savanna", "Bandito", "Freight Flat", "Streak Carriage", "Kart", "Mower",
    "Dune", "Sweeper", "Broadway", "Tornado", "AT-400", "DFT-30", "Huntley", "Stafford", "BF-400", "Newsvan",
    "Tug", "Petrol Trailer", "Emperor", "Wayfarer", "Euros", "Hotdog", "Club", "Freight Box Trailer",
    "Article Trailer 3", "Andromada", "Dodo", "RC Cam", "Launch", "Police Car (LSPD)", "Police Car (SFPD)",
    "Police Car (LVPD)", "Police Ranger", "Picador", "S.W.A.T.", "Alpha", "Phoenix", "Glendale Shit",
    "Sadler Shit", "Baggage Trailer A", "Baggage Trailer B", "Tug Stairs Trailer", "Boxville (black)",
    "Farm Trailer", "Utility Trailer"
};

//Posições do /garagem
new Float:PositionGaragem[][] = 
{    
    //garagem de carros e motos salvas
    {2133.0288,1009.7430,10.8203},
    //garagem de aeronaveis
    {1543.4509,1223.1050,10.8125},
    //garagem de barcos
    {202.4803,-1875.5709,3.7082}
};

//Posições de spawn de cada tipo de garagem
new Float:SpawnGaragem[][] =
{
    //spawn garagem de carros e motos
    {2163.6277,1019.3296,10.8203,86.9889},
    //spawn garagem de aeronaveis
    {1477.6188,1242.0883,11.0121,0.8283},
    //spawn garagem de barcos
    {199.3561,-1914.2544,0.2374,179.0543}
};

// Posicoes usadas somente pela camera de preview da garagem. Elas nao devem
// ser alteradas junto com o ponto em que o veiculo real sera retirado.
new Float:PreviewGaragem[][] =
{
    {2133.0288,1009.7430,10.8203,86.6249},
    {1477.6188,1242.0883,11.0121,0.8283},
    {199.3561,-1914.2544,0.2374,179.0543}
};

//stocks do sistema

stock ProtegerVeiculoPreviewConcessionaria(vehicleid)
{
    if (!IsValidVehicle(vehicleid))
        return 0;

    ConcePreviewInvulnerable[vehicleid] = true;
    SetVehicleHealth(vehicleid, 1000.0);
    UpdateVehicleDamageStatus(
        vehicleid,
        VEHICLE_PANEL_STATUS_NONE,
        VEHICLE_DOOR_STATUS_NONE,
        VEHICLE_LIGHT_STATUS:0,
        VEHICLE_TYRE_STATUS:0
    );
    return 1;
}

stock DestruirVeiculoPreviewConcessionaria(playerid)
{
    new vehicleid = VarDestroyVehicle[playerid];
    //new bool:wasInVehicle = IsPlayerInVehicle(playerid, ConceVehicle[playerid]);

    if (vehicleid != INVALID_VEHICLE_ID && IsValidVehicle(vehicleid))
    {
        ConcePreviewInvulnerable[vehicleid] = false;
        DestroyVehicle(vehicleid);
    }

    VarDestroyVehicle[playerid] = INVALID_VEHICLE_ID;
    ConceVehicle[playerid] = INVALID_VEHICLE_ID;
    return 1;
}

// Retorna a posicao de retirada de cada garagem. Como os IDs dos tipos sao
// sequenciais, a tabela SpawnGaragem tambem e usada pelo sistema de paginas.
stock GetGarageSpawn(tipoGaragem, &Float:x, &Float:y, &Float:z, &Float:angle)
{
    if (tipoGaragem < GARAGEM_CARRO_MOTO || tipoGaragem > GARAGEM_BARCO)
        return 0;

    x = SpawnGaragem[tipoGaragem][0];
    y = SpawnGaragem[tipoGaragem][1];
    z = SpawnGaragem[tipoGaragem][2];
    angle = SpawnGaragem[tipoGaragem][3];
    return 1;
}

stock GetGaragePreviewPosition(tipoGaragem, &Float:x, &Float:y, &Float:z, &Float:angle)
{
    if (tipoGaragem < GARAGEM_CARRO_MOTO || tipoGaragem > GARAGEM_BARCO)
        return 0;

    x = PreviewGaragem[tipoGaragem][0];
    y = PreviewGaragem[tipoGaragem][1];
    z = PreviewGaragem[tipoGaragem][2];
    angle = PreviewGaragem[tipoGaragem][3];
    return 1;
}

// Finaliza somente a apresentacao em mundo virtual da garagem. O veiculo
// verdadeiro do jogador nunca e destruido aqui.
stock ClearGaragePresentation(playerid)
{
    new previewid = VarDestroyVehicle[playerid];
    new bool:wasInPreview =
        previewid != INVALID_VEHICLE_ID && GetPlayerVehicleID(playerid) == previewid;

    if (wasInPreview)
        RemovePlayerFromVehicle(playerid);

    DestruirVeiculoPreviewConcessionaria(playerid);
    SetPlayerVirtualWorld(playerid, 0);

    if (wasInPreview)
    {
        SetPlayerPos(playerid,
            PlayerGarageEntryPos[playerid][0],
            PlayerGarageEntryPos[playerid][1],
            PlayerGarageEntryPos[playerid][2]);
    }
    return 1;
}

stock CloseGarage(playerid)
{
    ClearGaragePresentation(playerid);
    UpdateCamera[playerid] = false;
    PlayerGarageOpen[playerid] = false;
    SetCameraBehindPlayer(playerid);

    for (new i = 0; i < MAX_TEXTDRAW_GARAGE; i++)
        PlayerTextDrawHide(playerid, TEXT_GARAGEM[playerid][i]);

    TogglePlayerControllable(playerid, true);
    CancelSelectTextDraw(playerid);
    return 1;
}

function ColocarJogadorNoPreviewConcessionaria(playerid, vehicleid, camType, tentativa)
{
    if (!IsPlayerConnected(playerid) || !PlayerConcessionariaOpen[playerid] ||
        VarDestroyVehicle[playerid] != vehicleid || !IsValidVehicle(vehicleid))
        return 0;

    // Aguarda o stream do veiculo recem-criado antes de colocar o jogador dentro.
    SetVehicleVirtualWorld(vehicleid, playerid + 1);
    SetPlayerVirtualWorld(playerid, playerid + 1);
    TogglePlayerControllable(playerid, true);
    PutPlayerInVehicle(playerid, vehicleid, 0);

    if (GetPlayerVehicleID(playerid) != vehicleid)
    {
        TogglePlayerControllable(playerid, false);

        if (tentativa < 4)
            SetTimerEx("ColocarJogadorNoPreviewConcessionaria", 250, false, "iiii",
                playerid, vehicleid, camType, tentativa + 1);
        else
            SendClientMessage(playerid, -1, "{FFFFFF}| INFO | {FF0000}Nao foi possivel entrar no veiculo de visualizacao.");

        return 0;
    }

    ApplyShowroomCamera(playerid, camType);
    TogglePlayerControllable(playerid, false);
    return 1;
}

stock VehicleIDConce(playerid, vehicleModelID, Float:x, Float:y, Float:z, Float:angle)
{
    if (ConceVehicle[playerid] != INVALID_VEHICLE_ID &&
        GetPlayerVehicleID(playerid) == ConceVehicle[playerid])
        RemovePlayerFromVehicle(playerid);

    DestruirVeiculoPreviewConcessionaria(playerid);

    ConceVehicle[playerid] = CreateVehicle(vehicleModelID, x, y, z, angle, -1, -1, -1);

    if (!IsValidVehicle(ConceVehicle[playerid]))
    {
        ConceVehicle[playerid] = INVALID_VEHICLE_ID;
        SendClientMessage(playerid, -1, "{FFFFFF}| INFO | {FF0000}Nao foi possivel criar o veiculo de visualizacao.");
        return INVALID_VEHICLE_ID;
    }

    VarDestroyVehicle[playerid] = ConceVehicle[playerid];

    ProtegerVeiculoPreviewConcessionaria(ConceVehicle[playerid]);

    SetVehicleVirtualWorld(ConceVehicle[playerid], playerid + 1);
    SetPlayerVirtualWorld(playerid, playerid + 1);

    if (PlayerConcessionariaOpen[playerid])
    {
        new cameraType = SHOWROOM_CAM_CAR;
        for (new modelIndex = 0; modelIndex < sizeof(VehicleShowroomList); modelIndex++)
        {
            if (VehicleShowroomList[modelIndex] != vehicleModelID)
                continue;

            if (modelIndex > 92 && modelIndex <= 102)
                cameraType = SHOWROOM_CAM_BOAT;
            else if (modelIndex > 102)
                cameraType = SHOWROOM_CAM_AIR;
            break;
        }

        SetTimerEx("ColocarJogadorNoPreviewConcessionaria", 250, false, "iiii",
            playerid, ConceVehicle[playerid], cameraType, 0);
    }

    return ConceVehicle[playerid];
}

hook OnGameModeInit()
{
    CreateDynamicPickup(19134, 1, PositionCompra, -1, -1, -1, 30.0, -1);
    CreateDynamic3DTextLabel("{FFFFFF}| Concessionaria |\n{00FF00}Digite: {FFFFFF}/conce", -1,PositionCompra,30.0,INVALID_PLAYER_ID,INVALID_VEHICLE_ID,0,0,-1,-1,30.0,STREAMER_TAG_AREA,-1);

    new strgaragem[128];
    format(strgaragem, sizeof(strgaragem), "{FFFFFF}| Garagem |\n{4FF800}Publica\n{777777}digite:{FFFFFF}/garagem\n{777777}Ou {FFFFFF}'Y' {777777}Para Abrir a garagem");
    for(new p = 0; p < sizeof(PositionGaragem); p++)
    {
        CreateDynamic3DTextLabel(strgaragem, -1, PositionGaragem[p][0], PositionGaragem[p][1], PositionGaragem[p][2], 20.0,INVALID_PLAYER_ID,INVALID_VEHICLE_ID,0,0,-1,-1,30.0,STREAMER_TAG_AREA,-1);
        CreateDynamicPickup(1239, 1, PositionGaragem[p][0], PositionGaragem[p][1], PositionGaragem[p][2], -1, -1, -1, 30.0, -1);
        CreateDynamicMapIcon(PositionGaragem[p][0], PositionGaragem[p][1], PositionGaragem[p][2], 55, -1, -1, -1, -1, STREAMER_MAP_ICON_SD, MAPICON_LOCAL, -1);
    }
    for(new i = 0; i < 7; i++)
    {
        VehicleStaticsModel[i] = AddStaticVehicle(VehicleIDstatic[i], PostionVehicleStatic[i][0], PostionVehicleStatic[i][1], PostionVehicleStatic[i][2], PostionVehicleStatic[i][3], 6, 6);
    }
    return 1;
}

hook OnPlayerConnect(playerid)
{
    UpdateCamera[playerid] = false;
    UpdateCameraConce[playerid] = false;
    PlayerGarageType[playerid] = -1;
    PlayerVehiclesLoaded[playerid] = false;
    PlayerGarageOpen[playerid] = false;
    PlayerConcessionariaOpen[playerid] = false;
    ResetPlayerVehicleData(playerid);
    return 1;
}

hook OnPlayerDisconnect(playerid, reason)
{
    for (new i = 0; i < MAX_VEHICLES_PLAYER; i++)
    {
        if (IsValidVehicle(PlayerUsedVehicleGameID[playerid][i]))
            DestroyVehicle(PlayerUsedVehicleGameID[playerid][i]);

        PlayerUsedVehicleID[playerid][i] = 0;
        PlayerUsedVehicleGameID[playerid][i] = INVALID_VEHICLE_ID;
    }

    DestruirVeiculoPreviewConcessionaria(playerid);
    PlayerGarageOpen[playerid] = false;
    PlayerConcessionariaOpen[playerid] = false;
    return 1;
}

hook OnPlayerKeyStateChange(playerid, KEY:newkeys, KEY:oldkeys)
{
    if(newkeys == KEY_YES)
    {
        for (new i = 0; i < sizeof(PositionGaragem); i++)
        {
            if (IsPlayerInRangeOfPoint(playerid, 5.0, PositionGaragem[i][0], PositionGaragem[i][1], PositionGaragem[i][2]))
            {
                if (!PlayerVehiclesLoaded[playerid])
                    return SendClientMessage(playerid, -1, "{FFFFFF}| INFO | {FF0000}Aguarde o carregamento dos seus veiculos.");

                if (PlayerGarageOpen[playerid])
                    return SendClientMessage(playerid, -1, "{FFFFFF}| INFO | {FF0000}A garagem ja esta aberta.");
                
                //Tirar os Movimento do Player
                TogglePlayerControllable(playerid, false);
                // Carrega os veículos do jogador nessa garagem
                AbrirGaragem(playerid, i);
            }
        }
    }
    return 1;
}
//Update
hook OnPlayerUpdate(playerid)
{
    new vehicleid = VarDestroyVehicle[playerid];

    if (vehicleid != INVALID_VEHICLE_ID && ConcePreviewInvulnerable[vehicleid])
        ProtegerVeiculoPreviewConcessionaria(vehicleid);

    return 1;
}

hook OnVehicleDamageStatusUpdate(vehicleid, playerid)
{
    if (vehicleid != INVALID_VEHICLE_ID && ConcePreviewInvulnerable[vehicleid])
        ProtegerVeiculoPreviewConcessionaria(vehicleid);

    return 1;
}

stock GetVehicleMaxSpeed(modelid)
{
    if (modelid == 417 || modelid == 447 || modelid == 469 || modelid == 476 || modelid == 487 || modelid == 512 || modelid == 513 || modelid == 563 || modelid == 593)
        return 240;

    if (modelid == 446 || modelid == 452 || modelid == 453 || modelid == 454 || modelid == 472 || modelid == 473 || modelid == 484 || modelid == 493 || modelid == 539 || modelid == 595)
        return 120;

    if (modelid == 461 || modelid == 462 || modelid == 463 || modelid == 468 || modelid == 471 || modelid == 521 || modelid == 522)
        return 180;

    switch (modelid)
    {
        case 402, 411, 415, 429, 451, 477, 480, 494, 495, 502, 503, 506, 541, 559, 560, 561, 562, 565, 575, 576, 579, 580, 587, 589, 602:
            return 210;
    }

    return 160;
}

stock GetVehicleSpeedPercent(velocidadeAtual, velocidadeMaxima)
{
    new porcentagem;

    if (velocidadeMaxima <= 0)
        return 0;

    porcentagem = (velocidadeAtual * 100) / velocidadeMaxima;

    if (porcentagem < 0)
        return 0;

    if (porcentagem > 100)
        return 100;

    return porcentagem;
}



// Atualiza um preview usando exclusivamente o modelo cadastrado na VehicleShowroomList.
stock AtualizarPreviewConcessionaria(playerid, slot, modelIndex)
{
    if (slot < 0 || slot >= VEHICLES_PER_PAGE)
        return 0;

    new previewIndex = VehiclePreviewTextDraw[slot];

    PlayerTextDrawHide(playerid, TEXT_CONCEPLAYER[playerid][previewIndex]);

    if (modelIndex < 0 || modelIndex >= sizeof(VehicleShowroomList))
        return 0;

    new modelID = VehicleShowroomList[modelIndex];

    PlayerTextDrawSetPreviewModel(playerid, TEXT_CONCEPLAYER[playerid][previewIndex], modelID);
    PlayerTextDrawSetPreviewRot(playerid, TEXT_CONCEPLAYER[playerid][previewIndex], 0.000, 0.000, -30.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, TEXT_CONCEPLAYER[playerid][previewIndex], 0, 0);
    PlayerTextDrawShow(playerid, TEXT_CONCEPLAYER[playerid][previewIndex]);

    return 1;
}

stock GetVehicleBarWidth(slot)
{
    if (slot < 0 || slot >= sizeof(VehicleBarWidths)) return 88;
    return floatround(VehicleBarWidths[slot]);
}

stock UpdateShowroomVehicleSlot(playerid, slot, modelIndex)
{
    if (slot < 0 || slot >= VEHICLES_PER_PAGE) return 0;

    new previewIndex = VehiclePreviewTextDraw[slot];
    new valueIndex = VehicleValueTextDraw[slot];
    new nameIndex = DEFINE_TEXT_NAME;

    if (modelIndex < 0 || modelIndex >= sizeof(VehicleShowroomList))
    {
        PlayerTextDrawHide(playerid, TEXT_CONCEPLAYER[playerid][previewIndex]);
        PlayerTextDrawSetPreviewModel(playerid, TEXT_CONCEPLAYER[playerid][previewIndex], -1);
        PlayerTextDrawSetString(playerid, TEXT_CONCEPLAYER[playerid][nameIndex], "");
        PlayerTextDrawSetString(playerid, TEXT_CONCEPLAYER[playerid][valueIndex], "");
        PlayerTextDrawHide(playerid, TEXT_CONCEPLAYER[playerid][nameIndex]);
        PlayerTextDrawHide(playerid, TEXT_CONCEPLAYER[playerid][valueIndex]);
        return 1;
    }

    new modelID = VehicleShowroomList[modelIndex];
    new name[32], value;
    new valueText[64];
    GetVehicleName(modelID, name, sizeof(name));
    GetVehicleData(modelIndex, value);

    format(valueText, sizeof(valueText), "R$: %d", value);
    AtualizarPreviewConcessionaria(playerid, slot, modelIndex);
    PlayerTextDrawSetString(playerid, TEXT_CONCEPLAYER[playerid][nameIndex], name);
    PlayerTextDrawSetString(playerid, TEXT_CONCEPLAYER[playerid][valueIndex], valueText);
    PlayerTextDrawShow(playerid, TEXT_CONCEPLAYER[playerid][nameIndex]);
    PlayerTextDrawShow(playerid, TEXT_CONCEPLAYER[playerid][valueIndex]);
    return 1;
}

// Função para atualizar os seis veículos nos TextDraws.
stock UpdateShowroomVehicles(playerid)
{
    new startIndex = PlayerCurrentVehiclePage[playerid] * VEHICLES_PER_PAGE;
    if (startIndex >= sizeof(VehicleShowroomList)) return 1;

    // O indice interno comeca em zero; o contador exibido para o jogador em um.
    new pageNumber[8];
    format(pageNumber, sizeof(pageNumber), "%02d", PlayerCurrentVehiclePage[playerid] + 1);
    PlayerTextDrawSetString(playerid, TEXT_CONCEPLAYER[playerid][CONTADOR_DE_PAGINAS], pageNumber);

    // Atualiza preview, nome, preço e barra de cada slot.
    for (new i = 0; i < VEHICLES_PER_PAGE; i++)
    {
        new modelIndex = startIndex + i;
        UpdateShowroomVehicleSlot(playerid, i, modelIndex);
    }

    new modelID = VehicleShowroomList[startIndex];

    if (startIndex <= 92)
    {
        if (VehicleIDConce(playerid, modelID, ViewCarrosPosition) == INVALID_VEHICLE_ID)
            return 0;
        RestartCameraConce[playerid] = SHOWROOM_CAM_CAR;
    }
    else if (startIndex <= 102)
    {
        if (VehicleIDConce(playerid, modelID, ViewBarcosPosition) == INVALID_VEHICLE_ID)
            return 0;
        RestartCameraConce[playerid] = SHOWROOM_CAM_BOAT;
    }
    else
    {
        if (VehicleIDConce(playerid, modelID, ViewAeronavesPosition) == INVALID_VEHICLE_ID)
            return 0;
        RestartCameraConce[playerid] = SHOWROOM_CAM_AIR;
    }

    ApplyShowroomCamera(playerid, RestartCameraConce[playerid]);

   
    if(UpdateCameraConce[playerid] == false)
    {
        UpdateCameraConce[playerid] = true;
    }

    pSelectedPreviewModel[playerid] = modelID;
    pSelectedPreviewIndex[playerid] = startIndex;

    return 1;
}

//Funções para passar página
stock NextShowroomPage(playerid)
{
    new maxPages = (MAX_SHOWROOM_VEHICLES - 1) / VEHICLES_PER_PAGE;

    if (PlayerCurrentVehiclePage[playerid] < maxPages)
    {
        PlayerCurrentVehiclePage[playerid]++;
        UpdateShowroomVehicles(playerid);
    }
}

stock PrevShowroomPage(playerid)
{
    if (PlayerCurrentVehiclePage[playerid] > 0)
    {
        PlayerCurrentVehiclePage[playerid]--;
        UpdateShowroomVehicles(playerid);
    }
}

// Reativa a selecao depois que o callback de clique atual terminar.
function ReabrirSelecaoConcessionaria(playerid)
{
    if (!IsPlayerConnected(playerid) || !PlayerConcessionariaOpen[playerid])
        return 0;

    // O modo de selecao e reativado depois do callback do clique.
    SelectTextDraw(playerid, 0xFFFB00);
    return 1;
}

function ReabrirSelecaoGaragem(playerid)
{
    if (!IsPlayerConnected(playerid) || !PlayerGarageOpen[playerid])
        return 0;

    new previewid = VarDestroyVehicle[playerid];
    new bool:hasGaragePreview =
        previewid != INVALID_VEHICLE_ID && IsValidVehicle(previewid);

    SelectTextDraw(playerid, 0xFFFB00);

    // O clique pode desmontar o jogador antes deste callback; tenta recoloca-lo no preview ativo.
    if (hasGaragePreview)
        SetTimerEx("ColocarJogadorNoPreviewGaragem", 250, false, "iiii",
            playerid, previewid, PlayerGarageType[playerid], 0);

    return 1;
}

function ColocarJogadorNoPreviewGaragem(playerid, vehicleid, tipoGaragem, tentativa)
{
    if (!IsPlayerConnected(playerid) || !PlayerGarageOpen[playerid] ||
        VarDestroyVehicle[playerid] != vehicleid || !IsValidVehicle(vehicleid))
        return 0;

    if (GetPlayerVehicleID(playerid) == vehicleid)
    {
        TogglePlayerControllable(playerid, false);
        return 1;
    }

    // PutPlayerInVehicle pode falhar se o veiculo acabou de ser criado e ainda nao foi carregado pelo cliente.
    SetVehicleVirtualWorld(vehicleid, playerid + 1);
    SetPlayerVirtualWorld(playerid, playerid + 1);
    TogglePlayerControllable(playerid, true);
    PutPlayerInVehicle(playerid, vehicleid, 0);

    if (GetPlayerVehicleID(playerid) != vehicleid)
    {
        TogglePlayerControllable(playerid, false);

        if (tentativa < 4)
            SetTimerEx("ColocarJogadorNoPreviewGaragem", 250, false, "iiii", playerid, vehicleid, tipoGaragem, tentativa + 1);
        else
            SendClientMessage(playerid, -1, "{FFFFFF}| INFO | {FF0000}Nao foi possivel entrar no veiculo de visualizacao. Selecione-o novamente.");

        return 0;
    }

    TogglePlayerControllable(playerid, false);
    StartCameraGaragem(playerid, tipoGaragem);
    return 1;
}

stock AgendarSelecaoConcessionaria(playerid)
{
    if (PlayerConcessionariaOpen[playerid])
        SetTimerEx("ReabrirSelecaoConcessionaria", 100, false, "i", playerid);
    return 1;
}

stock AgendarSelecaoGaragem(playerid)
{
    if (PlayerGarageOpen[playerid])
        SetTimerEx("ReabrirSelecaoGaragem", 100, false, "i", playerid);
    return 1;
}


stock HandleConcessionariaPlayerTextDraw(playerid, PlayerText: playertextid)
{
    // O clique encerra o modo de selecao; reagenda-o para a garagem permanecer interativa.
    AgendarSelecaoGaragem(playerid);

    // Botão de comprar
    if (playertextid == TEXT_CONCEPLAYER[playerid][INPUT_COMPRAR_VEICULO])
    {
        // Comprar o Veículo
        CompraVehicle(playerid);
        AgendarSelecaoConcessionaria(playerid);
    }
    else if (playertextid == TEXT_CONCEPLAYER[playerid][INPUT_TESTAR_VEICULO])
    {
        SendClientMessage(playerid, -1, "em desenvolvimento");
        AgendarSelecaoConcessionaria(playerid);
    }
    else
    {
        // Detectar clique em um dos veículos e fazer ação
        for (new i = 0; i < VEHICLES_PER_PAGE; i++)
        {
            if (playertextid == TEXT_CONCEPLAYER[playerid][VehiclePreviewTextDraw[i]])
            {
                new modelIndex = PlayerCurrentVehiclePage[playerid] * VEHICLES_PER_PAGE + i;
                if (modelIndex >= sizeof(VehicleShowroomList)) return 1;

                new modelID = VehicleShowroomList[modelIndex];
                new previewVehicle = INVALID_VEHICLE_ID;

                if (modelIndex <= 92)
                {
                    previewVehicle = VehicleIDConce(playerid, modelID, ViewCarrosPosition);
                    RestartCameraConce[playerid] = SHOWROOM_CAM_CAR;

                }
                else if (modelIndex <= 102)
                {
                    previewVehicle = VehicleIDConce(playerid, modelID, ViewBarcosPosition);
                    RestartCameraConce[playerid] = SHOWROOM_CAM_BOAT;
                }
                else
                {
                    previewVehicle = VehicleIDConce(playerid, modelID, ViewAeronavesPosition);
                    RestartCameraConce[playerid] = SHOWROOM_CAM_AIR;
                }

                if (previewVehicle == INVALID_VEHICLE_ID)
                    return 1;

                ApplyShowroomCamera(playerid, RestartCameraConce[playerid]);
                UpdateShowroomVehicleSlot(playerid, i, modelIndex);

                pSelectedPreviewModel[playerid] = modelID;
                pSelectedPreviewIndex[playerid] = modelIndex;
                AgendarSelecaoConcessionaria(playerid);
                return 1;
            }
        }
        if (playertextid == TEXT_CONCEPLAYER[playerid][INPUT_VOLTAR_PAGINA])
        {
            PrevShowroomPage(playerid);
            AgendarSelecaoConcessionaria(playerid);
            return 1;
        }
        else if (playertextid == TEXT_CONCEPLAYER[playerid][INPUT_PROXIMA_PAGINA])
        {
            NextShowroomPage(playerid);
            AgendarSelecaoConcessionaria(playerid);
            return 1;
        }
        // Botão sair da concessionária
        else if (playertextid == TEXT_CONCEPLAYER[playerid][INPUT_SAIR_CONCE])
        {
            PlayerConcessionariaOpen[playerid] = false;
            UpdateCameraConce[playerid] = false;
            SetCameraBehindPlayer(playerid);

            for (new i = 0; i < MAX_TEXTDRAW_CONCE; i++)
                PlayerTextDrawHide(playerid, TEXT_CONCEPLAYER[playerid][i]);

            CancelSelectTextDraw(playerid);
            SetPlayerVirtualWorld(playerid, 0);
            DestruirVeiculoPreviewConcessionaria(playerid);
            SetPlayerPos(playerid, PositionCompra);
            TogglePlayerControllable(playerid, true);
            
            SendClientMessage(playerid, -1, "{646464}| iNFO | {FF0000}Voce saiu da Concessionaria");
        }

        // ==============================
        //         SISTEMA GARAGEM
        // ==============================

        else if (playertextid == TEXT_GARAGEM[playerid][INPUT_GUARDAR_GARAGE]) // Botão guardar veículo
        {
            new VehIndex = pSelectedPreviewIndex[playerid];

            if (VehIndex < 0)
                return SendClientMessage(playerid, -1, "{FFFFFF}| INFO | {FF0000}Nenhum veiculo selecionado.");

            GuardarVehicleInGarage(playerid, VehIndex);
        }
        else if (playertextid == TEXT_GARAGEM[playerid][INPUT_USAR_GARAGE]) // Botão usar veículo
        {
            UsarVehicleInGarage(playerid);
        }
        else if (playertextid == TEXT_GARAGEM[playerid][INPUT_PROXIMO_GARAGE]) // Próxima página
        {
            NextGaragePage(playerid);
        }
        else if (playertextid == TEXT_GARAGEM[playerid][INPUT_VOLTAR_GARAGE]) // Página anterior
        {
            PrevGaragePage(playerid);
        }
        else
        {
            // Detectar clique em um dos veículos da garagem
            for (new i = 0; i < MAX_GARAGEM_VEHICLES; i++)
            {
                if (playertextid == TEXT_GARAGEM[playerid][INICIO_GARAGE_VEICULO + i])
                {
                    new vehicleDataIndex = GaragePageVehicleIndex[playerid][i];
                    if (vehicleDataIndex < 0 || vehicleDataIndex >= MAX_VEHICLES_PLAYER)
                    {
                        SendClientMessage(playerid, -1, "{FFFFFF}| INFO | {F80000}Nenhum veiculo neste slot.");
                        return 1;
                    }

                    new modelID = pDadosVehiclePlayer[playerid][vehicleDataIndex][VehicleModelo];

                    if (modelID <= 0)
                    {
                        SendClientMessage(playerid, -1, "{FFFFFF}| INFO | {F80000}Nenhum veículo neste slot.");
                        return 1;
                    }

                    // Salva seleção (ESSENCIAL para o botão USAR)
                    pSelectedPreviewIndex[playerid] = vehicleDataIndex;
                    pSelectedPreviewModel[playerid] = modelID;

                    // Descobre tipo da garagem
                    new tipoGaragem = PlayerGarageType[playerid];
                    new Float:X, Float:Y, Float:Z, Float:A;

                    if (!GetGaragePreviewPosition(tipoGaragem, X, Y, Z, A))
                        return SendClientMessage(playerid, -1, "{FFFFFF}| INFO | {FF0000}Tipo de garagem invalido.");

                    // Remove o preview anterior antes de criar o proximo.
                    ClearGaragePresentation(playerid);

                    // Cria SOMENTE o preview
                    VarDestroyVehicle[playerid] = CreateVehicle(
                        modelID, X, Y, Z, A, random(126), random(126), -1
                    );

                    if (!IsValidVehicle(VarDestroyVehicle[playerid]))
                    {
                        SendClientMessage(playerid, -1, "{FFFFFF}| INFO | {FF0000}Falha ao criar preview do veiculo.");
                        return 1;
                    }

                    // Mundo virtual exclusivo (visual apenas)

                    SetVehicleVirtualWorld(VarDestroyVehicle[playerid], playerid + 1);
                    ProtegerVeiculoPreviewConcessionaria(VarDestroyVehicle[playerid]);
                    SetPlayerVirtualWorld(playerid, playerid + 1);
                    TogglePlayerControllable(playerid, true);
                    SetTimerEx("ColocarJogadorNoPreviewGaragem", 250, false, "iiii",
                        playerid, VarDestroyVehicle[playerid], tipoGaragem, 0);

                    // Feedback
                    new name[32], msg[96];
                    GetVehicleName(modelID, name, sizeof(name));
                    format(msg, sizeof(msg),
                        "{00FF00}| INFO | {FFFFFF}Veiculo selecionado: {00FF00}%s", name);
                    SendClientMessage(playerid, -1, msg);

                    return 1;
                }
            }

            // Fechar menu garagem (botão 18)
            if (playertextid == TEXT_GARAGEM[playerid][INPUT_FECHAR_GARAGE])
            {
                CloseGarage(playerid);
            }
        }
    }
    return 1;
}

stock StartCameraGaragem(playerid, tipo)
{
    // Ajusta câmera (SEM PutPlayerInVehicle)
    switch (tipo)
    {
        case GARAGEM_CARRO_MOTO:
         {
            SetPlayerCameraPos(playerid, CameraGaragemCarros);
            SetPlayerCameraLookAt(playerid, LockAtGaragemCarros);
        }
        case GARAGEM_AERONAVE:
        {
           SetPlayerCameraPos(playerid, CameraGaragemAero);
           SetPlayerCameraLookAt(playerid, CameraLockGaragemAero);
        }
        case GARAGEM_BARCO:
        {
            SetPlayerCameraPos(playerid, CameraGaragemBarcos);
            SetPlayerCameraLookAt(playerid, CameraLockAtBarcos);
        }
    }
    UpdateCamera[playerid] = true;
    RestartCameraGaragem[playerid] = tipo;
    return 1;
}

stock GetShowroomVehicleName(index, name[], len)
{
    if (index >= 0 && index < sizeof(VehicleNames))
    {
        format(name, len, "%s", VehicleNames[index]);
        return 1;
    }

    format(name, len, "Desconhecido");
    return 0;
}
stock GetVehicleName(modelid, name[], len)
{
    if (modelid < 400 || modelid > 611)
    {
        format(name, len, "Desconhecido");
        return 0;
    }

    format(name, len, "%s", VehicleNames[modelid - 400]);
    return 1;
}

stock GetVehicleData(index, &valor)
{
    if(index >= 0 && index < sizeof(VehicleStore))
    {
        valor = VehicleStore[index][vValor];
    }
    else
    {
        valor = 0;
    }
}

stock CompraVehicle(playerid)
{
    new ModeloSelecionado = pSelectedPreviewIndex[playerid];
    new modelid = pSelectedPreviewModel[playerid];
    new valor;

    // Pegar Valor do Veículo
    GetVehicleData(ModeloSelecionado, valor);
    UpdateCameraConce[playerid] = false;

    if (Player[playerid][DB_ID] <= 0)
        return SendClientMessage(playerid, -1, "{FFFFFF}| ERR | {FF0000} Seus dados ainda estão sendo carregados. Aguarde alguns segundos.");
            
    // Verificar se o Player tem Dinheiro
    if (Player[playerid][DB_Dinheiro] < valor)
        return SendClientMessage(playerid, -1, "{FFFFFF}| iNFO | {FF0000} Voce nao tem dinheiro suficiente para comprar este veículo.");

    // Verificar slots vazios
    if (pVehicleAcount[playerid] >= MAX_VEHICLES_PLAYER)
        return SendClientMessage(playerid, -1, "{FFFFFF}| iNFO | {FF0000} Voce atingiu o limite maximo de veiculos.");

    // Desconta o dinheiro do jogador e salva
    Player[playerid][DB_Dinheiro] -= valor;
    SavePlayerConta(playerid);

    // Definir a posição padrão de retirada conforme a garagem do veículo.
    new Float:PosSpawnVehX, Float:PosSpawnVehY, Float:PosSpawnVehZ, Float:PosSpawnVehA;
    new tipoGaragem = GetTipoDeVeiculo(modelid);
    if (!GetGarageSpawn(tipoGaragem, PosSpawnVehX, PosSpawnVehY, PosSpawnVehZ, PosSpawnVehA))
        return SendClientMessage(playerid, -1, "{FFFFFF}| iNFO | {FF0000}Tipo de veículo desconhecido.");

    // Nome do veículo
    new vName[32];
    GetVehicleName(modelid, vName, sizeof(vName));

    // Atualiza os dados locais
    new slot = pVehicleAcount[playerid];
    pDadosVehiclePlayer[playerid][slot][VehicleModelo] = modelid;
    pDadosVehiclePlayer[playerid][slot][VehConceX] = PosSpawnVehX;
    pDadosVehiclePlayer[playerid][slot][VehConceY] = PosSpawnVehY;
    pDadosVehiclePlayer[playerid][slot][VehConceZ] = PosSpawnVehZ;
    pDadosVehiclePlayer[playerid][slot][VehConceA] = PosSpawnVehA;
    pDadosVehiclePlayer[playerid][slot][VehID] = 0;
    pVehicleAcount[playerid]++;

    // Salva o veículo no banco de dados
    new query[256];
    mysql_format(ConnectSql, query, sizeof(query),
        "INSERT INTO player_vehicles_slots (player_id, player_name, model, vehicle_name, posVehicleX, posVehicleY, posVehicleZ, posVehicleA) \
        VALUES (%d, '%e', %d, '%e', %f, %f, %f, %f)",
        Player[playerid][DB_ID], Player[playerid][DB_Nome], modelid, vName, PosSpawnVehX, PosSpawnVehY, PosSpawnVehZ, PosSpawnVehA);
    mysql_tquery(ConnectSql, query, "OnVehiclePurchased", "ii", playerid, slot);

    printf("Veiculo: VehicleID: [%d]  nome : [%s] comprado e salvo no banco de dados.", modelid, vName);

    // Apagar textdraws da concessionária
    PlayerConcessionariaOpen[playerid] = false;
    for (new i = 0; i < MAX_TEXTDRAW_CONCE; i++)
        PlayerTextDrawHide(playerid, TEXT_CONCEPLAYER[playerid][i]);
    CancelSelectTextDraw(playerid);

    // Resetar o estado do jogador para fora da pré-visualização
    TogglePlayerControllable(playerid, true);
    SetCameraBehindPlayer(playerid);
    SetPlayerVirtualWorld(playerid, 0);

    // Destruir o veículo de visualização
    DestruirVeiculoPreviewConcessionaria(playerid);

    // Levar o jogador de volta para o local da concessionária
    SetPlayerPos(playerid, PositionCompra);

    // Mensagem de confirmação
    new msg[128];
    format(msg, sizeof(msg), "{00FF00}| iNFO | {FFFFFF}Voce comprou um {00FF00}%s{FFFFFF} por R$%d! Va ate a sua garagem para retira-lo.", vName, valor);
    SendClientMessage(playerid, -1, msg);

    return 1;
}

function OnVehiclePurchased(playerid, slot)
{
    if (slot < 0 || slot >= MAX_VEHICLES_PLAYER)
        return 0;

    new vehicleDatabaseID = cache_insert_id();
    if (vehicleDatabaseID > 0)
        pDadosVehiclePlayer[playerid][slot][VehID] = vehicleDatabaseID;
    else
        printf("[GARAGEM] Nao foi possivel obter o ID MySQL do veiculo comprado pelo player %d.", playerid);
    return 1;
}

// Retorna o tipo do veículo com base na posição do modelid dentro do VehicleShowroomList
stock GetTipoDeVeiculo(modelid)
{
    for (new i = 0; i < sizeof(VehicleShowroomList); i++)
    {
        if (VehicleShowroomList[i] == modelid)
        {
            if (i <= 92)        return GARAGEM_CARRO_MOTO;
            else if (i <= 102)  return GARAGEM_BARCO;
            else                return GARAGEM_AERONAVE; // ← ESSENCIAL
        }
    }
    return -1;
}


stock ResetPlayerVehicleData(playerid)
{
    pVehicleAcount[playerid] = 0;
    pSelectedPreviewIndex[playerid] = -1;
    pSelectedPreviewModel[playerid] = 0;
    PlayerGaragePage[playerid] = 0;

    for (new i = 0; i < MAX_VEHICLES_PLAYER; i++)
    {
        pDadosVehiclePlayer[playerid][i][VehicleModelo] = 0;
        pDadosVehiclePlayer[playerid][i][VehID] = 0;
        pDadosVehiclePlayer[playerid][i][VehConceX] = 0.0;
        pDadosVehiclePlayer[playerid][i][VehConceY] = 0.0;
        pDadosVehiclePlayer[playerid][i][VehConceZ] = 0.0;
        pDadosVehiclePlayer[playerid][i][VehConceA] = 0.0;
        pDadosVehiclePlayer[playerid][i][VehPlayerName][0] = '\0';
        PlayerUsedVehicleID[playerid][i] = 0;
        PlayerUsedVehicleGameID[playerid][i] = INVALID_VEHICLE_ID;
    }

    for (new i = 0; i < MAX_GARAGEM_VEHICLES; i++)
        GaragePageVehicleIndex[playerid][i] = -1;
    return 1;
}

// Limpa somente os previews visuais. Os dados carregados do banco nao sao alterados.
stock ClearGarageSlots(playerid)
{
    for (new i = 0; i < MAX_GARAGEM_VEHICLES; i++)
    {
        new td = GARAGEM_SLOT_START + i;
        GaragePageVehicleIndex[playerid][i] = -1;
        PlayerTextDrawHide(playerid, TEXT_GARAGEM[playerid][td]);
        PlayerTextDrawSetPreviewModel(playerid, TEXT_GARAGEM[playerid][td], -1);
    }
    return 1;
}

stock GetGarageVehicleCount(playerid, tipoGaragem)
{
    new count = 0;
    for (new i = 0; i < pVehicleAcount[playerid] && i < MAX_VEHICLES_PLAYER; i++)
    {
        new modelid = pDadosVehiclePlayer[playerid][i][VehicleModelo];
        if (modelid > 0 && GetTipoDeVeiculo(modelid) == tipoGaragem)
            count++;
    }
    return count;
}

stock UpdateGaragePage(playerid)
{
    new tipoGaragem = PlayerGarageType[playerid];
    new totalVehicles = GetGarageVehicleCount(playerid, tipoGaragem);
    new maxPage = 0;
    if (totalVehicles > 0)
        maxPage = (totalVehicles - 1) / MAX_GARAGEM_VEHICLES;

    if (PlayerGaragePage[playerid] < 0)
        PlayerGaragePage[playerid] = 0;
    if (PlayerGaragePage[playerid] > maxPage)
        PlayerGaragePage[playerid] = maxPage;

    ClearGarageSlots(playerid);

    new firstVehicle = PlayerGaragePage[playerid] * MAX_GARAGEM_VEHICLES;
    new found = 0;
    new displayed = 0;
    for (new dataIndex = 0; dataIndex < pVehicleAcount[playerid] && dataIndex < MAX_VEHICLES_PLAYER; dataIndex++)
    {
        new modelid = pDadosVehiclePlayer[playerid][dataIndex][VehicleModelo];
        if (modelid <= 0 || GetTipoDeVeiculo(modelid) != tipoGaragem)
            continue;

        if (found < firstVehicle)
        {
            found++;
            continue;
        }
        if (displayed >= MAX_GARAGEM_VEHICLES)
            break;

        new td = GARAGEM_SLOT_START + displayed;
        GaragePageVehicleIndex[playerid][displayed] = dataIndex;
        PlayerTextDrawSetPreviewModel(playerid, TEXT_GARAGEM[playerid][td], modelid);
        PlayerTextDrawShow(playerid, TEXT_GARAGEM[playerid][td]);
        displayed++;
    }

    if (!totalVehicles)
        SendClientMessage(playerid, -1, "{FFFFFF}| INFO | {FF0000}Voce nao possui veiculos deste tipo.");

    // Trocar de pagina nao deve reposicionar a camera nem interromper o preview ocupado.
    new previewid = VarDestroyVehicle[playerid];
    if (previewid == INVALID_VEHICLE_ID || GetPlayerVehicleID(playerid) != previewid)
        StartCameraGaragem(playerid, tipoGaragem);
    return 1;
}

stock GetGarageVehiclesOnPage(playerid, tipoGaragem, pagina)
{
    new firstVehicle = pagina * MAX_GARAGEM_VEHICLES;
    new lastVehicle = firstVehicle + MAX_GARAGEM_VEHICLES;
    new garageVehicleIndex = 0;
    new pageVehicleCount = 0;

    for (new dataIndex = 0; dataIndex < pVehicleAcount[playerid] && dataIndex < MAX_VEHICLES_PLAYER; dataIndex++)
    {
        new modelid = pDadosVehiclePlayer[playerid][dataIndex][VehicleModelo];
        if (modelid <= 0 || GetTipoDeVeiculo(modelid) != tipoGaragem)
            continue;

        if (garageVehicleIndex >= firstVehicle && garageVehicleIndex < lastVehicle)
            pageVehicleCount++;

        garageVehicleIndex++;
    }
    return pageVehicleCount;
}

stock NextGaragePage(playerid)
{
    if (!PlayerGarageOpen[playerid])
        return 0;

    new totalVehicles = GetGarageVehicleCount(playerid, PlayerGarageType[playerid]);
    new maxPage = 0;
    if (totalVehicles > 0)
        maxPage = (totalVehicles - 1) / MAX_GARAGEM_VEHICLES;

    new targetPage = PlayerGaragePage[playerid] + 1;
    if (targetPage > maxPage)
        return SendClientMessage(playerid, -1, "{FFFFFF}| INFO | {FF0000}Voce nao possui veiculos em outras paginas da garagem.");

    if (!GetGarageVehiclesOnPage(playerid, PlayerGarageType[playerid], targetPage))
    {
        new message[96];
        format(message, sizeof(message), "{FFFFFF}| INFO | {FF0000}Voce nao possui veiculos na pagina ID: %d.", targetPage + 1);
        return SendClientMessage(playerid, -1, message);
    }

    PlayerGaragePage[playerid] = targetPage;
    UpdateGaragePage(playerid);
    return 1;
}

stock PrevGaragePage(playerid)
{
    if (!PlayerGarageOpen[playerid])
        return 0;

    new targetPage = PlayerGaragePage[playerid] - 1;
    if (targetPage < 0)
        return SendClientMessage(playerid, -1, "{FFFFFF}| INFO | {FF0000}Voce nao possui veiculos em outras paginas da garagem.");

    if (!GetGarageVehiclesOnPage(playerid, PlayerGarageType[playerid], targetPage))
    {
        new message[96];
        format(message, sizeof(message), "{FFFFFF}| INFO | {FF0000}Voce nao possui veiculos na pagina ID: %d.", targetPage + 1);
        return SendClientMessage(playerid, -1, message);
    }

    PlayerGaragePage[playerid] = targetPage;
    UpdateGaragePage(playerid);
    return 1;
}

function EntrarNoVeiculoRetiradoGaragem(playerid, vehicleid, slot, tentativa)
{
    if (!IsPlayerConnected(playerid) || slot < 0 || slot >= MAX_VEHICLES_PLAYER ||
        PlayerUsedVehicleGameID[playerid][slot] != vehicleid || !IsValidVehicle(vehicleid))
        return 0;

    SetVehicleVirtualWorld(vehicleid, 0);
    SetPlayerVirtualWorld(playerid, 0);
    TogglePlayerControllable(playerid, true);
    PutPlayerInVehicle(playerid, vehicleid, 0);

    if (GetPlayerVehicleID(playerid) != vehicleid)
    {
        if (tentativa < 6)
        {
            SetTimerEx("EntrarNoVeiculoRetiradoGaragem", 500, false, "iiii",
                playerid, vehicleid, slot, tentativa + 1);
        }
        else
        {
            SendClientMessage(playerid, -1, "{FFFFFF}| INFO | {FF0000}O veiculo foi retirado, mas nao foi possivel entrar nele. Aproxime-se e tente novamente.");
        }
        return 0;
    }

    SetCameraBehindPlayer(playerid);
    TogglePlayerControllable(playerid, true);
    SendClientMessage(playerid, -1, "{00FF00}Veiculo retirado da garagem com sucesso!");
    return 1;
}

// A garagem usa os veiculos ja carregados pelo callback CarregarVehiclesPlayer.
stock LoadPlayerGarage(playerid, tipoGaragem)
{
    PlayerGarageType[playerid] = tipoGaragem;
    PlayerGaragePage[playerid] = 0;
    UpdateGaragePage(playerid);
    return 1;
}

//Abrir sistema de Garagem
stock AbrirGaragem(playerid, tipoGaragem)
{
    pSelectedPreviewIndex[playerid] = -1;
    pSelectedPreviewModel[playerid] = 0;
    PlayerGarageOpen[playerid] = true;
    GetPlayerPos(playerid,
        PlayerGarageEntryPos[playerid][0],
        PlayerGarageEntryPos[playerid][1],
        PlayerGarageEntryPos[playerid][2]);

    SelectTextDraw(playerid, 0xFFFB00);

    // Mostra painel
    for (new i = 0; i < MAX_TEXTDRAW_GARAGE; i++)
        PlayerTextDrawShow(playerid, TEXT_GARAGEM[playerid][i]);

    PlayerTextDrawHide(playerid, TEXT_GARAGEM[playerid][SET_SKIN_PLAYER_GARAGE]);
    PlayerTextDrawSetPreviewModel(playerid, TEXT_GARAGEM[playerid][SET_SKIN_PLAYER_GARAGE], Player[playerid][DB_SKIN]);
    PlayerTextDrawShow(playerid, TEXT_GARAGEM[playerid][SET_SKIN_PLAYER_GARAGE]);

    TogglePlayerControllable(playerid, false);

    // Carrega veículos
    LoadPlayerGarage(playerid, tipoGaragem);

    RestartCameraGaragem[playerid] = tipoGaragem;
    return 1;
}


// Função: Usar veículo da garagem
stock UsarVehicleInGarage(playerid)
{
    new slot = pSelectedPreviewIndex[playerid];

    if (slot < 0 || slot >= MAX_VEHICLES_PLAYER || pSelectedPreviewModel[playerid] == 0)
        return SendClientMessage(playerid, -1, "{FF0000}Nenhum veiculo selecionado.");

    new VehicleModel = pSelectedPreviewModel[playerid];
    new VehicleBanco = pDadosVehiclePlayer[playerid][slot][VehID];
    new tipoGaragem = PlayerGarageType[playerid];

    if (VehicleBanco <= 0)
        return SendClientMessage(playerid, -1, "{FF0000}Aguarde o salvamento do veiculo no banco de dados.");

    if (GetTipoDeVeiculo(VehicleModel) != tipoGaragem)
        return SendClientMessage(playerid, -1, "{FF0000}Este veiculo nao pertence a esta garagem.");

    // Evita duplicação
    if (PlayerUsedVehicleID[playerid][slot] == VehicleBanco &&
        IsValidVehicle(PlayerUsedVehicleGameID[playerid][slot]))
        return SendClientMessage(playerid, -1, "{FF0000}Este veiculo ja Esta em uso.");

    // Remove a apresentacao antes de colocar o jogador no veiculo real.
    ClearGaragePresentation(playerid);

    new Float:X = pDadosVehiclePlayer[playerid][slot][VehConceX];
    new Float:Y = pDadosVehiclePlayer[playerid][slot][VehConceY];
    new Float:Z = pDadosVehiclePlayer[playerid][slot][VehConceZ];
    new Float:A = pDadosVehiclePlayer[playerid][slot][VehConceA];

    if (X == 0.0 && Y == 0.0 && Z == 0.0) switch (tipoGaragem)
    {
        case GARAGEM_CARRO_MOTO: X=SpawnGaragem[0][0], Y=SpawnGaragem[0][1], Z=SpawnGaragem[0][2], A=SpawnGaragem[0][3];
        case GARAGEM_AERONAVE:   X=SpawnGaragem[1][0], Y=SpawnGaragem[1][1], Z=SpawnGaragem[1][2], A=SpawnGaragem[1][3];
        case GARAGEM_BARCO:      X=SpawnGaragem[2][0], Y=SpawnGaragem[2][1], Z=SpawnGaragem[2][2], A=SpawnGaragem[2][3];
        default: return SendClientMessage(playerid, -1, "{FF0000}Tipo de garagem inválido.");
    }

    // A retirada sempre ocorre no ponto configurado para o tipo de garagem.
    if (!GetGarageSpawn(tipoGaragem, X, Y, Z, A))
        return SendClientMessage(playerid, -1, "{FF0000}Tipo de garagem invalido.");

    new veh = CreateVehicle(VehicleModel, X, Y, Z, A, random(126), random(126), -1);
    if (!IsValidVehicle(veh))
        return SendClientMessage(playerid, -1, "{FF0000}Falha ao criar veiculo.");

    PlayerUsedVehicleID[playerid][slot] = VehicleBanco;
    PlayerUsedVehicleGameID[playerid][slot] = veh;

    SetVehicleVirtualWorld(veh, 0);
    SetPlayerVirtualWorld(playerid, 0);
    UpdateCamera[playerid] = false;
    PlayerGarageOpen[playerid] = false;

    for (new i = 0; i < MAX_TEXTDRAW_GARAGE; i++)
    {
        PlayerTextDrawHide(playerid, TEXT_GARAGEM[playerid][i]);
    }
    CancelSelectTextDraw(playerid);

    // O veiculo acabou de ser criado; aguarda o carregamento do cliente antes de embarcar.
    SetTimerEx("EntrarNoVeiculoRetiradoGaragem", 500, false, "iiii", playerid, veh, slot, 0);
    return 1;
}

// Função simplificada e otimizada para guardar um veículo
stock GuardarVehicleInGarage(playerid, slotVeiculo)
{
    // O indice salvo e o indice real do veiculo, nao o slot visual da pagina.
    if (slotVeiculo < 0 || slotVeiculo >= MAX_VEHICLES_PLAYER)
        return SendClientMessage(playerid, -1, "{FFFFFF}| INFO | {FF0000}Slot de veiculo invalido.");

    // Pega dados do veículo
    new vehGameID = PlayerUsedVehicleGameID[playerid][slotVeiculo];
    new vehBancoID = PlayerUsedVehicleID[playerid][slotVeiculo];
    new modelid = pDadosVehiclePlayer[playerid][slotVeiculo][VehicleModelo];

    // Verifica se o veículo está realmente em uso
    if (!IsValidVehicle(vehGameID) || vehBancoID == 0)
        return SendClientMessage(playerid, -1, "{FFFFFF}| INFO | {FF0000}Este veiculo nao esta em uso.");

    if (GetTipoDeVeiculo(modelid) != PlayerGarageType[playerid])
        return SendClientMessage(playerid, -1, "{FFFFFF}| INFO | {FF0000}Este veiculo nao pertence a esta garagem.");


    new Float:vehicleX, Float:vehicleY, Float:vehicleZ, Float:vehicleA;
    GetVehiclePos(vehGameID, vehicleX, vehicleY, vehicleZ);
    GetVehicleZAngle(vehGameID, vehicleA);

    if (PlayerGarageType[playerid] == GARAGEM_CARRO_MOTO)
    {
        new Float:deltaX = PlayerGarageEntryPos[playerid][0] - vehicleX;
        new Float:deltaY = PlayerGarageEntryPos[playerid][1] - vehicleY;
        new Float:deltaZ = PlayerGarageEntryPos[playerid][2] - vehicleZ;
        new Float:distance = floatsqroot(deltaX * deltaX + deltaY * deltaY + deltaZ * deltaZ);
        if (distance > GARAGE_STORE_DISTANCE)
            return SendClientMessage(playerid, -1, "{FFFFFF}| INFO | {FF0000}Aproxime-se do veiculo para guarda-lo nesta garagem.");
    }

    // Mantem a ultima posicao salva em memoria e no MySQL.
    pDadosVehiclePlayer[playerid][slotVeiculo][VehConceX] = vehicleX;
    pDadosVehiclePlayer[playerid][slotVeiculo][VehConceY] = vehicleY;
    pDadosVehiclePlayer[playerid][slotVeiculo][VehConceZ] = vehicleZ;
    pDadosVehiclePlayer[playerid][slotVeiculo][VehConceA] = vehicleA;

    new query[256];
    mysql_format(ConnectSql, query, sizeof(query),
        "UPDATE player_vehicles_slots SET posVehicleX = %f, posVehicleY = %f, posVehicleZ = %f, posVehicleA = %f WHERE id = %d AND player_id = %d LIMIT 1",
        vehicleX, vehicleY, vehicleZ, vehicleA, vehBancoID, Player[playerid][DB_ID]);
    mysql_tquery(ConnectSql, query);

    // Destroi o veiculo do mundo e limpa dados
    DestroyVehicle(vehGameID);
    PlayerUsedVehicleGameID[playerid][slotVeiculo] = INVALID_VEHICLE_ID;
    PlayerUsedVehicleID[playerid][slotVeiculo] = 0;

    // Feedback ao jogador
    new name[32], msg[128];
    GetVehicleName(modelid, name, sizeof(name));
    format(msg, sizeof(msg), "{00FF00}| INFO | {FFFFFF}Voce guardou o veiculo: {00FF00}%s {FFFFFF}(Banco ID: {00FF00}%d{FFFFFF})", name, vehBancoID);
    SendClientMessage(playerid, -1, msg);

    printf("[GARAGEM] Player %d guardou veículo (BancoID: %d, Modelo: %d, Slot: %d)", playerid, vehBancoID, modelid, slotVeiculo);
    ClearGaragePresentation(playerid);
    pSelectedPreviewIndex[playerid] = -1;
    pSelectedPreviewModel[playerid] = 0;
    UpdateGaragePage(playerid);
    return 1;
}

//Verificar se o veiculo está em uso
stock IsVehicleAlreadyInUse(playerid, vehSlot)
{
    new vehGameID = PlayerUsedVehicleGameID[playerid][vehSlot];
    return IsValidVehicle(vehGameID);
}

stock TextDrawConce(playerid)
{
    //TextDraw Da Concessionaria
    TEXT_CONCEPLAYER[playerid][0] = CreatePlayerTextDraw(playerid, 13.000, 232.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, TEXT_CONCEPLAYER[playerid][0], 77.000, 69.000);
    PlayerTextDrawAlignment(playerid, TEXT_CONCEPLAYER[playerid][0], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_CONCEPLAYER[playerid][0], 471604479);
    PlayerTextDrawSetShadow(playerid, TEXT_CONCEPLAYER[playerid][0], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_CONCEPLAYER[playerid][0], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_CONCEPLAYER[playerid][0], 255);
    PlayerTextDrawFont(playerid, TEXT_CONCEPLAYER[playerid][0], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_CONCEPLAYER[playerid][0], true);

    TEXT_CONCEPLAYER[playerid][1] = CreatePlayerTextDraw(playerid, 13.000, 155.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, TEXT_CONCEPLAYER[playerid][1], 77.000, 69.000);
    PlayerTextDrawAlignment(playerid, TEXT_CONCEPLAYER[playerid][1], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_CONCEPLAYER[playerid][1], 471604479);
    PlayerTextDrawSetShadow(playerid, TEXT_CONCEPLAYER[playerid][1], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_CONCEPLAYER[playerid][1], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_CONCEPLAYER[playerid][1], 255);
    PlayerTextDrawFont(playerid, TEXT_CONCEPLAYER[playerid][1], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_CONCEPLAYER[playerid][1], true);

    TEXT_CONCEPLAYER[playerid][2] = CreatePlayerTextDraw(playerid, 159.000, 370.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, TEXT_CONCEPLAYER[playerid][2], 77.000, 69.000);
    PlayerTextDrawAlignment(playerid, TEXT_CONCEPLAYER[playerid][2], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_CONCEPLAYER[playerid][2], 471604479);
    PlayerTextDrawSetShadow(playerid, TEXT_CONCEPLAYER[playerid][2], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_CONCEPLAYER[playerid][2], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_CONCEPLAYER[playerid][2], 255);
    PlayerTextDrawFont(playerid, TEXT_CONCEPLAYER[playerid][2], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_CONCEPLAYER[playerid][2], true);

    TEXT_CONCEPLAYER[playerid][3] = CreatePlayerTextDraw(playerid, 247.000, 370.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, TEXT_CONCEPLAYER[playerid][3], 77.000, 69.000);
    PlayerTextDrawAlignment(playerid, TEXT_CONCEPLAYER[playerid][3], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_CONCEPLAYER[playerid][3], 471604479);
    PlayerTextDrawSetShadow(playerid, TEXT_CONCEPLAYER[playerid][3], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_CONCEPLAYER[playerid][3], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_CONCEPLAYER[playerid][3], 255);
    PlayerTextDrawFont(playerid, TEXT_CONCEPLAYER[playerid][3], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_CONCEPLAYER[playerid][3], true);

    TEXT_CONCEPLAYER[playerid][4] = CreatePlayerTextDraw(playerid, 335.000, 370.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, TEXT_CONCEPLAYER[playerid][4], 77.000, 69.000);
    PlayerTextDrawAlignment(playerid, TEXT_CONCEPLAYER[playerid][4], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_CONCEPLAYER[playerid][4], 471604479);
    PlayerTextDrawSetShadow(playerid, TEXT_CONCEPLAYER[playerid][4], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_CONCEPLAYER[playerid][4], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_CONCEPLAYER[playerid][4], 255);
    PlayerTextDrawFont(playerid, TEXT_CONCEPLAYER[playerid][4], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_CONCEPLAYER[playerid][4], true);

    TEXT_CONCEPLAYER[playerid][5] = CreatePlayerTextDraw(playerid, 421.000, 370.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, TEXT_CONCEPLAYER[playerid][5], 77.000, 69.000);
    PlayerTextDrawAlignment(playerid, TEXT_CONCEPLAYER[playerid][5], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_CONCEPLAYER[playerid][5], 471604479);
    PlayerTextDrawSetShadow(playerid, TEXT_CONCEPLAYER[playerid][5], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_CONCEPLAYER[playerid][5], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_CONCEPLAYER[playerid][5], 255);
    PlayerTextDrawFont(playerid, TEXT_CONCEPLAYER[playerid][5], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_CONCEPLAYER[playerid][5], true);

    TEXT_CONCEPLAYER[playerid][6] = CreatePlayerTextDraw(playerid, 546.000, 232.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, TEXT_CONCEPLAYER[playerid][6], 77.000, 69.000);
    PlayerTextDrawAlignment(playerid, TEXT_CONCEPLAYER[playerid][6], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_CONCEPLAYER[playerid][6], 471604479);
    PlayerTextDrawSetShadow(playerid, TEXT_CONCEPLAYER[playerid][6], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_CONCEPLAYER[playerid][6], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_CONCEPLAYER[playerid][6], 255);
    PlayerTextDrawFont(playerid, TEXT_CONCEPLAYER[playerid][6], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_CONCEPLAYER[playerid][6], true);

    TEXT_CONCEPLAYER[playerid][7] = CreatePlayerTextDraw(playerid, 546.000, 155.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, TEXT_CONCEPLAYER[playerid][7], 77.000, 69.000);
    PlayerTextDrawAlignment(playerid, TEXT_CONCEPLAYER[playerid][7], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_CONCEPLAYER[playerid][7], 471604479);
    PlayerTextDrawSetShadow(playerid, TEXT_CONCEPLAYER[playerid][7], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_CONCEPLAYER[playerid][7], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_CONCEPLAYER[playerid][7], 255);
    PlayerTextDrawFont(playerid, TEXT_CONCEPLAYER[playerid][7], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_CONCEPLAYER[playerid][7], true);

    TEXT_CONCEPLAYER[playerid][8] = CreatePlayerTextDraw(playerid, 13.000, 232.000, "_");
    PlayerTextDrawTextSize(playerid, TEXT_CONCEPLAYER[playerid][8], 78.000, 72.000);
    PlayerTextDrawAlignment(playerid, TEXT_CONCEPLAYER[playerid][8], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_CONCEPLAYER[playerid][8], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_CONCEPLAYER[playerid][8], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_CONCEPLAYER[playerid][8], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_CONCEPLAYER[playerid][8], 0);
    PlayerTextDrawFont(playerid, TEXT_CONCEPLAYER[playerid][8], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, TEXT_CONCEPLAYER[playerid][8], false);
    PlayerTextDrawSetPreviewModel(playerid, TEXT_CONCEPLAYER[playerid][8], 560);
    PlayerTextDrawSetPreviewRot(playerid, TEXT_CONCEPLAYER[playerid][8], 0.000, 0.000, -30.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, TEXT_CONCEPLAYER[playerid][8], 1, 0);
    PlayerTextDrawSetSelectable(playerid, TEXT_CONCEPLAYER[playerid][8], true);

    TEXT_CONCEPLAYER[playerid][9] = CreatePlayerTextDraw(playerid, 13.000, 156.000, "_");
    PlayerTextDrawTextSize(playerid, TEXT_CONCEPLAYER[playerid][9], 78.000, 72.000);
    PlayerTextDrawAlignment(playerid, TEXT_CONCEPLAYER[playerid][9], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_CONCEPLAYER[playerid][9], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_CONCEPLAYER[playerid][9], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_CONCEPLAYER[playerid][9], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_CONCEPLAYER[playerid][9], 0);
    PlayerTextDrawFont(playerid, TEXT_CONCEPLAYER[playerid][9], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, TEXT_CONCEPLAYER[playerid][9], false);
    PlayerTextDrawSetPreviewModel(playerid, TEXT_CONCEPLAYER[playerid][9], 560);
    PlayerTextDrawSetPreviewRot(playerid, TEXT_CONCEPLAYER[playerid][9], 0.000, 0.000, -30.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, TEXT_CONCEPLAYER[playerid][9], 1, 0);
    PlayerTextDrawSetSelectable(playerid, TEXT_CONCEPLAYER[playerid][9], true);

    TEXT_CONCEPLAYER[playerid][10] = CreatePlayerTextDraw(playerid, 552.000, 156.000, "_");
    PlayerTextDrawTextSize(playerid, TEXT_CONCEPLAYER[playerid][10], 78.000, 72.000);
    PlayerTextDrawAlignment(playerid, TEXT_CONCEPLAYER[playerid][10], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_CONCEPLAYER[playerid][10], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_CONCEPLAYER[playerid][10], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_CONCEPLAYER[playerid][10], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_CONCEPLAYER[playerid][10], 0);
    PlayerTextDrawFont(playerid, TEXT_CONCEPLAYER[playerid][10], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, TEXT_CONCEPLAYER[playerid][10], false);
    PlayerTextDrawSetPreviewModel(playerid, TEXT_CONCEPLAYER[playerid][10], 560);
    PlayerTextDrawSetPreviewRot(playerid, TEXT_CONCEPLAYER[playerid][10], 0.000, 0.000, -30.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, TEXT_CONCEPLAYER[playerid][10], 1, 0);
    PlayerTextDrawSetSelectable(playerid, TEXT_CONCEPLAYER[playerid][10], true);

    TEXT_CONCEPLAYER[playerid][11] = CreatePlayerTextDraw(playerid, 552.000, 227.000, "_");
    PlayerTextDrawTextSize(playerid, TEXT_CONCEPLAYER[playerid][11], 78.000, 72.000);
    PlayerTextDrawAlignment(playerid, TEXT_CONCEPLAYER[playerid][11], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_CONCEPLAYER[playerid][11], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_CONCEPLAYER[playerid][11], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_CONCEPLAYER[playerid][11], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_CONCEPLAYER[playerid][11], 0);
    PlayerTextDrawFont(playerid, TEXT_CONCEPLAYER[playerid][11], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, TEXT_CONCEPLAYER[playerid][11], false);
    PlayerTextDrawSetPreviewModel(playerid, TEXT_CONCEPLAYER[playerid][11], 560);
    PlayerTextDrawSetPreviewRot(playerid, TEXT_CONCEPLAYER[playerid][11], 0.000, 0.000, -30.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, TEXT_CONCEPLAYER[playerid][11], 1, 0);
    PlayerTextDrawSetSelectable(playerid, TEXT_CONCEPLAYER[playerid][11], true);

    TEXT_CONCEPLAYER[playerid][12] = CreatePlayerTextDraw(playerid, 162.000, 370.000, "_");
    PlayerTextDrawTextSize(playerid, TEXT_CONCEPLAYER[playerid][12], 78.000, 72.000);
    PlayerTextDrawAlignment(playerid, TEXT_CONCEPLAYER[playerid][12], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_CONCEPLAYER[playerid][12], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_CONCEPLAYER[playerid][12], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_CONCEPLAYER[playerid][12], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_CONCEPLAYER[playerid][12], 0);
    PlayerTextDrawFont(playerid, TEXT_CONCEPLAYER[playerid][12], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, TEXT_CONCEPLAYER[playerid][12], false);
    PlayerTextDrawSetPreviewModel(playerid, TEXT_CONCEPLAYER[playerid][12], 560);
    PlayerTextDrawSetPreviewRot(playerid, TEXT_CONCEPLAYER[playerid][12], 0.000, 0.000, -30.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, TEXT_CONCEPLAYER[playerid][12], 1, 0);
    PlayerTextDrawSetSelectable(playerid, TEXT_CONCEPLAYER[playerid][12], true);

    TEXT_CONCEPLAYER[playerid][13] = CreatePlayerTextDraw(playerid, 252.000, 370.000, "_");
    PlayerTextDrawTextSize(playerid, TEXT_CONCEPLAYER[playerid][13], 78.000, 72.000);
    PlayerTextDrawAlignment(playerid, TEXT_CONCEPLAYER[playerid][13], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_CONCEPLAYER[playerid][13], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_CONCEPLAYER[playerid][13], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_CONCEPLAYER[playerid][13], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_CONCEPLAYER[playerid][13], 0);
    PlayerTextDrawFont(playerid, TEXT_CONCEPLAYER[playerid][13], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, TEXT_CONCEPLAYER[playerid][13], false);
    PlayerTextDrawSetPreviewModel(playerid, TEXT_CONCEPLAYER[playerid][13], 560);
    PlayerTextDrawSetPreviewRot(playerid, TEXT_CONCEPLAYER[playerid][13], 0.000, 0.000, -30.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, TEXT_CONCEPLAYER[playerid][13], 1, 0);
    PlayerTextDrawSetSelectable(playerid, TEXT_CONCEPLAYER[playerid][13], true);

    TEXT_CONCEPLAYER[playerid][14] = CreatePlayerTextDraw(playerid, 341.000, 370.000, "_");
    PlayerTextDrawTextSize(playerid, TEXT_CONCEPLAYER[playerid][14], 78.000, 72.000);
    PlayerTextDrawAlignment(playerid, TEXT_CONCEPLAYER[playerid][14], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_CONCEPLAYER[playerid][14], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_CONCEPLAYER[playerid][14], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_CONCEPLAYER[playerid][14], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_CONCEPLAYER[playerid][14], 0);
    PlayerTextDrawFont(playerid, TEXT_CONCEPLAYER[playerid][14], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, TEXT_CONCEPLAYER[playerid][14], false);
    PlayerTextDrawSetPreviewModel(playerid, TEXT_CONCEPLAYER[playerid][14], 560);
    PlayerTextDrawSetPreviewRot(playerid, TEXT_CONCEPLAYER[playerid][14], 0.000, 0.000, -30.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, TEXT_CONCEPLAYER[playerid][14], 1, 0);
    PlayerTextDrawSetSelectable(playerid, TEXT_CONCEPLAYER[playerid][14], true);

    TEXT_CONCEPLAYER[playerid][15] = CreatePlayerTextDraw(playerid, 426.000, 370.000, "_");
    PlayerTextDrawTextSize(playerid, TEXT_CONCEPLAYER[playerid][15], 78.000, 72.000);
    PlayerTextDrawAlignment(playerid, TEXT_CONCEPLAYER[playerid][15], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_CONCEPLAYER[playerid][15], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_CONCEPLAYER[playerid][15], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_CONCEPLAYER[playerid][15], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_CONCEPLAYER[playerid][15], 0);
    PlayerTextDrawFont(playerid, TEXT_CONCEPLAYER[playerid][15], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, TEXT_CONCEPLAYER[playerid][15], false);
    PlayerTextDrawSetPreviewModel(playerid, TEXT_CONCEPLAYER[playerid][15], 560);
    PlayerTextDrawSetPreviewRot(playerid, TEXT_CONCEPLAYER[playerid][15], 0.000, 0.000, -30.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, TEXT_CONCEPLAYER[playerid][15], 1, 0);
    PlayerTextDrawSetSelectable(playerid, TEXT_CONCEPLAYER[playerid][15], true);

    TEXT_CONCEPLAYER[playerid][16] = CreatePlayerTextDraw(playerid, 199.000, 337.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, TEXT_CONCEPLAYER[playerid][16], 98.000, 25.000);
    PlayerTextDrawAlignment(playerid, TEXT_CONCEPLAYER[playerid][16], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_CONCEPLAYER[playerid][16], 471604479);
    PlayerTextDrawSetShadow(playerid, TEXT_CONCEPLAYER[playerid][16], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_CONCEPLAYER[playerid][16], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_CONCEPLAYER[playerid][16], 255);
    PlayerTextDrawFont(playerid, TEXT_CONCEPLAYER[playerid][16], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_CONCEPLAYER[playerid][16], true);

    TEXT_CONCEPLAYER[playerid][17] = CreatePlayerTextDraw(playerid, 339.000, 337.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, TEXT_CONCEPLAYER[playerid][17], 98.000, 24.000);
    PlayerTextDrawAlignment(playerid, TEXT_CONCEPLAYER[playerid][17], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_CONCEPLAYER[playerid][17], 471604479);
    PlayerTextDrawSetShadow(playerid, TEXT_CONCEPLAYER[playerid][17], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_CONCEPLAYER[playerid][17], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_CONCEPLAYER[playerid][17], 255);
    PlayerTextDrawFont(playerid, TEXT_CONCEPLAYER[playerid][17], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_CONCEPLAYER[playerid][17], true);

    TEXT_CONCEPLAYER[playerid][18] = CreatePlayerTextDraw(playerid, 218.000, 341.000, "COMPRAR");
    PlayerTextDrawLetterSize(playerid, TEXT_CONCEPLAYER[playerid][18], 0.300, 1.500);
    PlayerTextDrawTextSize(playerid, TEXT_CONCEPLAYER[playerid][18], 280.0, 25.0);
    PlayerTextDrawAlignment(playerid, TEXT_CONCEPLAYER[playerid][18], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_CONCEPLAYER[playerid][18], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_CONCEPLAYER[playerid][18], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_CONCEPLAYER[playerid][18], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_CONCEPLAYER[playerid][18], 150);
    PlayerTextDrawFont(playerid, TEXT_CONCEPLAYER[playerid][18], TEXT_DRAW_FONT_2);
    PlayerTextDrawSetProportional(playerid, TEXT_CONCEPLAYER[playerid][18], true);
    PlayerTextDrawSetSelectable(playerid, TEXT_CONCEPLAYER[playerid][18], true);

    TEXT_CONCEPLAYER[playerid][19] = CreatePlayerTextDraw(playerid, 369.000, 341.000, "TESTE");
    PlayerTextDrawLetterSize(playerid, TEXT_CONCEPLAYER[playerid][19], 0.300, 1.500);
    PlayerTextDrawTextSize(playerid, TEXT_CONCEPLAYER[playerid][19], 420.0, 25.0);
    PlayerTextDrawAlignment(playerid, TEXT_CONCEPLAYER[playerid][19], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_CONCEPLAYER[playerid][19], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_CONCEPLAYER[playerid][19], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_CONCEPLAYER[playerid][19], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_CONCEPLAYER[playerid][19], 150);
    PlayerTextDrawFont(playerid, TEXT_CONCEPLAYER[playerid][19], TEXT_DRAW_FONT_2);
    PlayerTextDrawSetProportional(playerid, TEXT_CONCEPLAYER[playerid][19], true);
    PlayerTextDrawSetSelectable(playerid, TEXT_CONCEPLAYER[playerid][19], true);

    TEXT_CONCEPLAYER[playerid][20] = CreatePlayerTextDraw(playerid, 15.000, 211.000, "R$:");
    PlayerTextDrawLetterSize(playerid, TEXT_CONCEPLAYER[playerid][20], 0.219, 1.098);
    PlayerTextDrawAlignment(playerid, TEXT_CONCEPLAYER[playerid][20], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_CONCEPLAYER[playerid][20], 8388863);
    PlayerTextDrawSetShadow(playerid, TEXT_CONCEPLAYER[playerid][20], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_CONCEPLAYER[playerid][20], 1);
    PlayerTextDrawBackgroundColour(playerid, TEXT_CONCEPLAYER[playerid][20], 150);
    PlayerTextDrawFont(playerid, TEXT_CONCEPLAYER[playerid][20], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, TEXT_CONCEPLAYER[playerid][20], true);

    TEXT_CONCEPLAYER[playerid][21] = CreatePlayerTextDraw(playerid, 15.000, 288.000, "R$:");
    PlayerTextDrawLetterSize(playerid, TEXT_CONCEPLAYER[playerid][21], 0.219, 1.098);
    PlayerTextDrawAlignment(playerid, TEXT_CONCEPLAYER[playerid][21], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_CONCEPLAYER[playerid][21], 8388863);
    PlayerTextDrawSetShadow(playerid, TEXT_CONCEPLAYER[playerid][21], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_CONCEPLAYER[playerid][21], 1);
    PlayerTextDrawBackgroundColour(playerid, TEXT_CONCEPLAYER[playerid][21], 150);
    PlayerTextDrawFont(playerid, TEXT_CONCEPLAYER[playerid][21], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, TEXT_CONCEPLAYER[playerid][21], true);

    TEXT_CONCEPLAYER[playerid][22] = CreatePlayerTextDraw(playerid, 548.000, 288.000, "R$:");
    PlayerTextDrawLetterSize(playerid, TEXT_CONCEPLAYER[playerid][22], 0.219, 1.098);
    PlayerTextDrawAlignment(playerid, TEXT_CONCEPLAYER[playerid][22], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_CONCEPLAYER[playerid][22], 8388863);
    PlayerTextDrawSetShadow(playerid, TEXT_CONCEPLAYER[playerid][22], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_CONCEPLAYER[playerid][22], 1);
    PlayerTextDrawBackgroundColour(playerid, TEXT_CONCEPLAYER[playerid][22], 150);
    PlayerTextDrawFont(playerid, TEXT_CONCEPLAYER[playerid][22], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, TEXT_CONCEPLAYER[playerid][22], true);

    TEXT_CONCEPLAYER[playerid][23] = CreatePlayerTextDraw(playerid, 548.000, 210.000, "R$:");
    PlayerTextDrawLetterSize(playerid, TEXT_CONCEPLAYER[playerid][23], 0.219, 1.098);
    PlayerTextDrawAlignment(playerid, TEXT_CONCEPLAYER[playerid][23], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_CONCEPLAYER[playerid][23], 8388863);
    PlayerTextDrawSetShadow(playerid, TEXT_CONCEPLAYER[playerid][23], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_CONCEPLAYER[playerid][23], 1);
    PlayerTextDrawBackgroundColour(playerid, TEXT_CONCEPLAYER[playerid][23], 150);
    PlayerTextDrawFont(playerid, TEXT_CONCEPLAYER[playerid][23], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, TEXT_CONCEPLAYER[playerid][23], true);

    TEXT_CONCEPLAYER[playerid][24] = CreatePlayerTextDraw(playerid, 161.000, 427.000, "R$:");
    PlayerTextDrawLetterSize(playerid, TEXT_CONCEPLAYER[playerid][24], 0.219, 1.098);
    PlayerTextDrawAlignment(playerid, TEXT_CONCEPLAYER[playerid][24], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_CONCEPLAYER[playerid][24], 8388863);
    PlayerTextDrawSetShadow(playerid, TEXT_CONCEPLAYER[playerid][24], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_CONCEPLAYER[playerid][24], 1);
    PlayerTextDrawBackgroundColour(playerid, TEXT_CONCEPLAYER[playerid][24], 150);
    PlayerTextDrawFont(playerid, TEXT_CONCEPLAYER[playerid][24], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, TEXT_CONCEPLAYER[playerid][24], true);

    TEXT_CONCEPLAYER[playerid][25] = CreatePlayerTextDraw(playerid, 248.000, 427.000, "R$:");
    PlayerTextDrawLetterSize(playerid, TEXT_CONCEPLAYER[playerid][25], 0.219, 1.098);
    PlayerTextDrawAlignment(playerid, TEXT_CONCEPLAYER[playerid][25], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_CONCEPLAYER[playerid][25], 8388863);
    PlayerTextDrawSetShadow(playerid, TEXT_CONCEPLAYER[playerid][25], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_CONCEPLAYER[playerid][25], 1);
    PlayerTextDrawBackgroundColour(playerid, TEXT_CONCEPLAYER[playerid][25], 150);
    PlayerTextDrawFont(playerid, TEXT_CONCEPLAYER[playerid][25], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, TEXT_CONCEPLAYER[playerid][25], true);

    TEXT_CONCEPLAYER[playerid][26] = CreatePlayerTextDraw(playerid, 336.000, 427.000, "R$:");
    PlayerTextDrawLetterSize(playerid, TEXT_CONCEPLAYER[playerid][26], 0.219, 1.098);
    PlayerTextDrawAlignment(playerid, TEXT_CONCEPLAYER[playerid][26], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_CONCEPLAYER[playerid][26], 8388863);
    PlayerTextDrawSetShadow(playerid, TEXT_CONCEPLAYER[playerid][26], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_CONCEPLAYER[playerid][26], 1);
    PlayerTextDrawBackgroundColour(playerid, TEXT_CONCEPLAYER[playerid][26], 150);
    PlayerTextDrawFont(playerid, TEXT_CONCEPLAYER[playerid][26], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, TEXT_CONCEPLAYER[playerid][26], true);

    TEXT_CONCEPLAYER[playerid][27] = CreatePlayerTextDraw(playerid, 423.000, 427.000, "R$:");
    PlayerTextDrawLetterSize(playerid, TEXT_CONCEPLAYER[playerid][27], 0.219, 1.098);
    PlayerTextDrawAlignment(playerid, TEXT_CONCEPLAYER[playerid][27], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_CONCEPLAYER[playerid][27], 8388863);
    PlayerTextDrawSetShadow(playerid, TEXT_CONCEPLAYER[playerid][27], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_CONCEPLAYER[playerid][27], 1);
    PlayerTextDrawBackgroundColour(playerid, TEXT_CONCEPLAYER[playerid][27], 150);
    PlayerTextDrawFont(playerid, TEXT_CONCEPLAYER[playerid][27], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, TEXT_CONCEPLAYER[playerid][27], true);

    TEXT_CONCEPLAYER[playerid][28] = CreatePlayerTextDraw(playerid, 28.000, 211.000, "1.000.000");
    PlayerTextDrawLetterSize(playerid, TEXT_CONCEPLAYER[playerid][28], 0.239, 1.098);
    PlayerTextDrawAlignment(playerid, TEXT_CONCEPLAYER[playerid][28], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_CONCEPLAYER[playerid][28], 780883967);
    PlayerTextDrawSetShadow(playerid, TEXT_CONCEPLAYER[playerid][28], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_CONCEPLAYER[playerid][28], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_CONCEPLAYER[playerid][28], 150);
    PlayerTextDrawFont(playerid, TEXT_CONCEPLAYER[playerid][28], TEXT_DRAW_FONT_2);
    PlayerTextDrawSetProportional(playerid, TEXT_CONCEPLAYER[playerid][28], true);

    TEXT_CONCEPLAYER[playerid][29] = CreatePlayerTextDraw(playerid, 28.000, 287.000, "1.000.000");
    PlayerTextDrawLetterSize(playerid, TEXT_CONCEPLAYER[playerid][29], 0.239, 1.098);
    PlayerTextDrawAlignment(playerid, TEXT_CONCEPLAYER[playerid][29], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_CONCEPLAYER[playerid][29], 780883967);
    PlayerTextDrawSetShadow(playerid, TEXT_CONCEPLAYER[playerid][29], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_CONCEPLAYER[playerid][29], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_CONCEPLAYER[playerid][29], 150);
    PlayerTextDrawFont(playerid, TEXT_CONCEPLAYER[playerid][29], TEXT_DRAW_FONT_2);
    PlayerTextDrawSetProportional(playerid, TEXT_CONCEPLAYER[playerid][29], true);

    TEXT_CONCEPLAYER[playerid][30] = CreatePlayerTextDraw(playerid, 561.000, 287.000, "1.000.000");
    PlayerTextDrawLetterSize(playerid, TEXT_CONCEPLAYER[playerid][30], 0.239, 1.098);
    PlayerTextDrawAlignment(playerid, TEXT_CONCEPLAYER[playerid][30], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_CONCEPLAYER[playerid][30], 780883967);
    PlayerTextDrawSetShadow(playerid, TEXT_CONCEPLAYER[playerid][30], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_CONCEPLAYER[playerid][30], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_CONCEPLAYER[playerid][30], 150);
    PlayerTextDrawFont(playerid, TEXT_CONCEPLAYER[playerid][30], TEXT_DRAW_FONT_2);
    PlayerTextDrawSetProportional(playerid, TEXT_CONCEPLAYER[playerid][30], true);

    TEXT_CONCEPLAYER[playerid][31] = CreatePlayerTextDraw(playerid, 561.000, 210.000, "1.000.000");
    PlayerTextDrawLetterSize(playerid, TEXT_CONCEPLAYER[playerid][31], 0.239, 1.098);
    PlayerTextDrawAlignment(playerid, TEXT_CONCEPLAYER[playerid][31], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_CONCEPLAYER[playerid][31], 780883967);
    PlayerTextDrawSetShadow(playerid, TEXT_CONCEPLAYER[playerid][31], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_CONCEPLAYER[playerid][31], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_CONCEPLAYER[playerid][31], 150);
    PlayerTextDrawFont(playerid, TEXT_CONCEPLAYER[playerid][31], TEXT_DRAW_FONT_2);
    PlayerTextDrawSetProportional(playerid, TEXT_CONCEPLAYER[playerid][31], true);

    TEXT_CONCEPLAYER[playerid][32] = CreatePlayerTextDraw(playerid, 174.000, 427.000, "1.000.000");
    PlayerTextDrawLetterSize(playerid, TEXT_CONCEPLAYER[playerid][32], 0.239, 1.098);
    PlayerTextDrawAlignment(playerid, TEXT_CONCEPLAYER[playerid][32], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_CONCEPLAYER[playerid][32], 780883967);
    PlayerTextDrawSetShadow(playerid, TEXT_CONCEPLAYER[playerid][32], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_CONCEPLAYER[playerid][32], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_CONCEPLAYER[playerid][32], 150);
    PlayerTextDrawFont(playerid, TEXT_CONCEPLAYER[playerid][32], TEXT_DRAW_FONT_2);
    PlayerTextDrawSetProportional(playerid, TEXT_CONCEPLAYER[playerid][32], true);

    TEXT_CONCEPLAYER[playerid][33] = CreatePlayerTextDraw(playerid, 261.000, 427.000, "1.000.000");
    PlayerTextDrawLetterSize(playerid, TEXT_CONCEPLAYER[playerid][33], 0.239, 1.098);
    PlayerTextDrawAlignment(playerid, TEXT_CONCEPLAYER[playerid][33], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_CONCEPLAYER[playerid][33], 780883967);
    PlayerTextDrawSetShadow(playerid, TEXT_CONCEPLAYER[playerid][33], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_CONCEPLAYER[playerid][33], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_CONCEPLAYER[playerid][33], 150);
    PlayerTextDrawFont(playerid, TEXT_CONCEPLAYER[playerid][33], TEXT_DRAW_FONT_2);
    PlayerTextDrawSetProportional(playerid, TEXT_CONCEPLAYER[playerid][33], true);

    TEXT_CONCEPLAYER[playerid][34] = CreatePlayerTextDraw(playerid, 349.000, 427.000, "1.000.000");
    PlayerTextDrawLetterSize(playerid, TEXT_CONCEPLAYER[playerid][34], 0.239, 1.098);
    PlayerTextDrawAlignment(playerid, TEXT_CONCEPLAYER[playerid][34], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_CONCEPLAYER[playerid][34], 780883967);
    PlayerTextDrawSetShadow(playerid, TEXT_CONCEPLAYER[playerid][34], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_CONCEPLAYER[playerid][34], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_CONCEPLAYER[playerid][34], 150);
    PlayerTextDrawFont(playerid, TEXT_CONCEPLAYER[playerid][34], TEXT_DRAW_FONT_2);
    PlayerTextDrawSetProportional(playerid, TEXT_CONCEPLAYER[playerid][34], true);

    TEXT_CONCEPLAYER[playerid][35] = CreatePlayerTextDraw(playerid, 436.000, 427.000, "1.000.000");
    PlayerTextDrawLetterSize(playerid, TEXT_CONCEPLAYER[playerid][35], 0.239, 1.098);
    PlayerTextDrawAlignment(playerid, TEXT_CONCEPLAYER[playerid][35], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_CONCEPLAYER[playerid][35], 780883967);
    PlayerTextDrawSetShadow(playerid, TEXT_CONCEPLAYER[playerid][35], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_CONCEPLAYER[playerid][35], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_CONCEPLAYER[playerid][35], 150);
    PlayerTextDrawFont(playerid, TEXT_CONCEPLAYER[playerid][35], TEXT_DRAW_FONT_2);
    PlayerTextDrawSetProportional(playerid, TEXT_CONCEPLAYER[playerid][35], true);

    TEXT_CONCEPLAYER[playerid][36] = CreatePlayerTextDraw(playerid, 307.000, 336.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, TEXT_CONCEPLAYER[playerid][36], 23.000, 27.000);
    PlayerTextDrawAlignment(playerid, TEXT_CONCEPLAYER[playerid][36], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_CONCEPLAYER[playerid][36], 471604479);
    PlayerTextDrawSetShadow(playerid, TEXT_CONCEPLAYER[playerid][36], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_CONCEPLAYER[playerid][36], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_CONCEPLAYER[playerid][36], 255);
    PlayerTextDrawFont(playerid, TEXT_CONCEPLAYER[playerid][36], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_CONCEPLAYER[playerid][36], true);

    TEXT_CONCEPLAYER[playerid][37] = CreatePlayerTextDraw(playerid, 315.000, 340.000, "x");
    PlayerTextDrawLetterSize(playerid, TEXT_CONCEPLAYER[playerid][37], 0.300, 1.500);
    PlayerTextDrawTextSize(playerid, TEXT_CONCEPLAYER[playerid][37], 350.0, 25.0);
    PlayerTextDrawAlignment(playerid, TEXT_CONCEPLAYER[playerid][37], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_CONCEPLAYER[playerid][37], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_CONCEPLAYER[playerid][37], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_CONCEPLAYER[playerid][37], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_CONCEPLAYER[playerid][37], 150);
    PlayerTextDrawFont(playerid, TEXT_CONCEPLAYER[playerid][37], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, TEXT_CONCEPLAYER[playerid][37], true);
    PlayerTextDrawSetSelectable(playerid, TEXT_CONCEPLAYER[playerid][37], true);

    TEXT_CONCEPLAYER[playerid][38] = CreatePlayerTextDraw(playerid, 211.000, 48.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, TEXT_CONCEPLAYER[playerid][38], 205.000, 25.000);
    PlayerTextDrawAlignment(playerid, TEXT_CONCEPLAYER[playerid][38], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_CONCEPLAYER[playerid][38], 471604479);
    PlayerTextDrawSetShadow(playerid, TEXT_CONCEPLAYER[playerid][38], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_CONCEPLAYER[playerid][38], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_CONCEPLAYER[playerid][38], 255);
    PlayerTextDrawFont(playerid, TEXT_CONCEPLAYER[playerid][38], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_CONCEPLAYER[playerid][38], true);

    TEXT_CONCEPLAYER[playerid][39] = CreatePlayerTextDraw(playerid, 282.000, 53.000, "Mountain_bike");
    PlayerTextDrawLetterSize(playerid, TEXT_CONCEPLAYER[playerid][39], 0.300, 1.500);
    PlayerTextDrawAlignment(playerid, TEXT_CONCEPLAYER[playerid][39], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_CONCEPLAYER[playerid][39], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_CONCEPLAYER[playerid][39], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_CONCEPLAYER[playerid][39], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_CONCEPLAYER[playerid][39], 150);
    PlayerTextDrawFont(playerid, TEXT_CONCEPLAYER[playerid][39], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, TEXT_CONCEPLAYER[playerid][39], true);

    TEXT_CONCEPLAYER[playerid][40] = CreatePlayerTextDraw(playerid, 526.000, 398.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, TEXT_CONCEPLAYER[playerid][40], 44.000, 44.000);
    PlayerTextDrawAlignment(playerid, TEXT_CONCEPLAYER[playerid][40], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_CONCEPLAYER[playerid][40], 471538687);
    PlayerTextDrawSetShadow(playerid, TEXT_CONCEPLAYER[playerid][40], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_CONCEPLAYER[playerid][40], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_CONCEPLAYER[playerid][40], 255);
    PlayerTextDrawFont(playerid, TEXT_CONCEPLAYER[playerid][40], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_CONCEPLAYER[playerid][40], true);

    TEXT_CONCEPLAYER[playerid][41] = CreatePlayerTextDraw(playerid, 563.000, 398.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, TEXT_CONCEPLAYER[playerid][41], 44.000, 44.000);
    PlayerTextDrawAlignment(playerid, TEXT_CONCEPLAYER[playerid][41], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_CONCEPLAYER[playerid][41], 471538687);
    PlayerTextDrawSetShadow(playerid, TEXT_CONCEPLAYER[playerid][41], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_CONCEPLAYER[playerid][41], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_CONCEPLAYER[playerid][41], 255);
    PlayerTextDrawFont(playerid, TEXT_CONCEPLAYER[playerid][41], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_CONCEPLAYER[playerid][41], true);

    TEXT_CONCEPLAYER[playerid][42] = CreatePlayerTextDraw(playerid, 539.000, 405.000, "<");
    PlayerTextDrawLetterSize(playerid, TEXT_CONCEPLAYER[playerid][42], 0.660, 3.000);
    PlayerTextDrawTextSize(playerid, TEXT_CONCEPLAYER[playerid][42], 565.0, 25.0);
    PlayerTextDrawAlignment(playerid, TEXT_CONCEPLAYER[playerid][42], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_CONCEPLAYER[playerid][42], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_CONCEPLAYER[playerid][42], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_CONCEPLAYER[playerid][42], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_CONCEPLAYER[playerid][42], 150);
    PlayerTextDrawFont(playerid, TEXT_CONCEPLAYER[playerid][42], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, TEXT_CONCEPLAYER[playerid][42], true);
    PlayerTextDrawSetSelectable(playerid, TEXT_CONCEPLAYER[playerid][42], true);

    TEXT_CONCEPLAYER[playerid][43] = CreatePlayerTextDraw(playerid, 579.000, 405.000, ">");
    PlayerTextDrawLetterSize(playerid, TEXT_CONCEPLAYER[playerid][43], 0.660, 3.000);
    PlayerTextDrawTextSize(playerid, TEXT_CONCEPLAYER[playerid][43], 635.0, 25.0);
    PlayerTextDrawAlignment(playerid, TEXT_CONCEPLAYER[playerid][43], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_CONCEPLAYER[playerid][43], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_CONCEPLAYER[playerid][43], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_CONCEPLAYER[playerid][43], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_CONCEPLAYER[playerid][43], 150);
    PlayerTextDrawFont(playerid, TEXT_CONCEPLAYER[playerid][43], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, TEXT_CONCEPLAYER[playerid][43], true);
    PlayerTextDrawSetSelectable(playerid, TEXT_CONCEPLAYER[playerid][43], true);
    
    TEXT_CONCEPLAYER[playerid][44] = CreatePlayerTextDraw(playerid, 533.000, 376.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, TEXT_CONCEPLAYER[playerid][44], 64.000, 15.000);
    PlayerTextDrawAlignment(playerid, TEXT_CONCEPLAYER[playerid][44], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_CONCEPLAYER[playerid][44], 471538687);
    PlayerTextDrawSetShadow(playerid, TEXT_CONCEPLAYER[playerid][44], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_CONCEPLAYER[playerid][44], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_CONCEPLAYER[playerid][44], 255);
    PlayerTextDrawFont(playerid, TEXT_CONCEPLAYER[playerid][44], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_CONCEPLAYER[playerid][44], true);

    TEXT_CONCEPLAYER[playerid][45] = CreatePlayerTextDraw(playerid, 560.000, 376.000, "01");
    PlayerTextDrawLetterSize(playerid, TEXT_CONCEPLAYER[playerid][45], 0.300, 1.500);
    PlayerTextDrawAlignment(playerid, TEXT_CONCEPLAYER[playerid][45], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_CONCEPLAYER[playerid][45], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_CONCEPLAYER[playerid][45], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_CONCEPLAYER[playerid][45], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_CONCEPLAYER[playerid][45], 150);
    PlayerTextDrawFont(playerid, TEXT_CONCEPLAYER[playerid][45], TEXT_DRAW_FONT_2);
    PlayerTextDrawSetProportional(playerid, TEXT_CONCEPLAYER[playerid][45], true);

    TEXT_CONCEPLAYER[playerid][46] = CreatePlayerTextDraw(playerid, 550.000, 359.000, "Pagina");
    PlayerTextDrawLetterSize(playerid, TEXT_CONCEPLAYER[playerid][46], 0.300, 1.500);
    PlayerTextDrawAlignment(playerid, TEXT_CONCEPLAYER[playerid][46], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_CONCEPLAYER[playerid][46], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_CONCEPLAYER[playerid][46], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_CONCEPLAYER[playerid][46], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_CONCEPLAYER[playerid][46], 150);
    PlayerTextDrawFont(playerid, TEXT_CONCEPLAYER[playerid][46], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, TEXT_CONCEPLAYER[playerid][46], true);

    //Textdraw Garagem
    TEXT_GARAGEM[playerid][0] = CreatePlayerTextDraw(playerid, 154.000, 353.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, TEXT_GARAGEM[playerid][0], 327.000, 94.000);
    PlayerTextDrawAlignment(playerid, TEXT_GARAGEM[playerid][0], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_GARAGEM[playerid][0], 606019583);
    PlayerTextDrawSetShadow(playerid, TEXT_GARAGEM[playerid][0], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_GARAGEM[playerid][0], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_GARAGEM[playerid][0], 255);
    PlayerTextDrawFont(playerid, TEXT_GARAGEM[playerid][0], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_GARAGEM[playerid][0], true);

    TEXT_GARAGEM[playerid][1] = CreatePlayerTextDraw(playerid, 157.000, 357.000, "_");
    PlayerTextDrawTextSize(playerid, TEXT_GARAGEM[playerid][1], 85.000, 87.000);
    PlayerTextDrawAlignment(playerid, TEXT_GARAGEM[playerid][1], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_GARAGEM[playerid][1], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_GARAGEM[playerid][1], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_GARAGEM[playerid][1], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_GARAGEM[playerid][1], 876428031);
    PlayerTextDrawFont(playerid, TEXT_GARAGEM[playerid][1], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, TEXT_GARAGEM[playerid][1], false);
    PlayerTextDrawSetPreviewModel(playerid, TEXT_GARAGEM[playerid][1], 4642);
    PlayerTextDrawSetPreviewRot(playerid, TEXT_GARAGEM[playerid][1], 0.000, 0.000, -130.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, TEXT_GARAGEM[playerid][1], 0, 0);

    TEXT_GARAGEM[playerid][2] = CreatePlayerTextDraw(playerid, 245.000, 357.000, "_");
    PlayerTextDrawTextSize(playerid, TEXT_GARAGEM[playerid][2], 77.000, 87.000);
    PlayerTextDrawAlignment(playerid, TEXT_GARAGEM[playerid][2], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_GARAGEM[playerid][2], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_GARAGEM[playerid][2], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_GARAGEM[playerid][2], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_GARAGEM[playerid][2], 85);
    PlayerTextDrawFont(playerid, TEXT_GARAGEM[playerid][2], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, TEXT_GARAGEM[playerid][2], false);
    PlayerTextDrawSetPreviewModel(playerid, TEXT_GARAGEM[playerid][2], 560);
    PlayerTextDrawSetPreviewRot(playerid, TEXT_GARAGEM[playerid][2], 0.000, 0.000, -30.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, TEXT_GARAGEM[playerid][2], 1, 0);
    PlayerTextDrawSetSelectable(playerid, TEXT_GARAGEM[playerid][2], true);

    TEXT_GARAGEM[playerid][3] = CreatePlayerTextDraw(playerid, 323.000, 357.000, "_");
    PlayerTextDrawTextSize(playerid, TEXT_GARAGEM[playerid][3], 77.000, 87.000);
    PlayerTextDrawAlignment(playerid, TEXT_GARAGEM[playerid][3], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_GARAGEM[playerid][3], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_GARAGEM[playerid][3], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_GARAGEM[playerid][3], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_GARAGEM[playerid][3], 85);
    PlayerTextDrawFont(playerid, TEXT_GARAGEM[playerid][3], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, TEXT_GARAGEM[playerid][3], false);
    PlayerTextDrawSetPreviewModel(playerid, TEXT_GARAGEM[playerid][3], 560);
    PlayerTextDrawSetPreviewRot(playerid, TEXT_GARAGEM[playerid][3], 0.000, 0.000, -30.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, TEXT_GARAGEM[playerid][3], 1, 0);
    PlayerTextDrawSetSelectable(playerid, TEXT_GARAGEM[playerid][3], true);

    TEXT_GARAGEM[playerid][4] = CreatePlayerTextDraw(playerid, 401.000, 357.000, "_");
    PlayerTextDrawTextSize(playerid, TEXT_GARAGEM[playerid][4], 77.000, 87.000);
    PlayerTextDrawAlignment(playerid, TEXT_GARAGEM[playerid][4], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_GARAGEM[playerid][4], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_GARAGEM[playerid][4], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_GARAGEM[playerid][4], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_GARAGEM[playerid][4], 85);
    PlayerTextDrawFont(playerid, TEXT_GARAGEM[playerid][4], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, TEXT_GARAGEM[playerid][4], false);
    PlayerTextDrawSetPreviewModel(playerid, TEXT_GARAGEM[playerid][4], 560);
    PlayerTextDrawSetPreviewRot(playerid, TEXT_GARAGEM[playerid][4], 0.000, 0.000, -30.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, TEXT_GARAGEM[playerid][4], 1, 0);
    PlayerTextDrawSetSelectable(playerid, TEXT_GARAGEM[playerid][4], true);

    TEXT_GARAGEM[playerid][5] = CreatePlayerTextDraw(playerid, 179.000, 361.000, "_");
    PlayerTextDrawTextSize(playerid, TEXT_GARAGEM[playerid][5], 90.000, 90.000);
    PlayerTextDrawAlignment(playerid, TEXT_GARAGEM[playerid][5], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_GARAGEM[playerid][5], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_GARAGEM[playerid][5], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_GARAGEM[playerid][5], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_GARAGEM[playerid][5], 0);
    PlayerTextDrawFont(playerid, TEXT_GARAGEM[playerid][5], TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawSetProportional(playerid, TEXT_GARAGEM[playerid][5], false);
    PlayerTextDrawSetPreviewModel(playerid, TEXT_GARAGEM[playerid][5], 230);
    PlayerTextDrawSetPreviewRot(playerid, TEXT_GARAGEM[playerid][5], 0.000, 0.000, -130.000, 1.000);
    PlayerTextDrawSetPreviewVehicleColours(playerid, TEXT_GARAGEM[playerid][5], 0, 0);

    TEXT_GARAGEM[playerid][6] = CreatePlayerTextDraw(playerid, 154.000, 334.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, TEXT_GARAGEM[playerid][6], 62.000, 17.000);
    PlayerTextDrawAlignment(playerid, TEXT_GARAGEM[playerid][6], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_GARAGEM[playerid][6], 255);
    PlayerTextDrawSetShadow(playerid, TEXT_GARAGEM[playerid][6], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_GARAGEM[playerid][6], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_GARAGEM[playerid][6], 255);
    PlayerTextDrawFont(playerid, TEXT_GARAGEM[playerid][6], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_GARAGEM[playerid][6], true);

    TEXT_GARAGEM[playerid][7] = CreatePlayerTextDraw(playerid, 217.000, 334.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, TEXT_GARAGEM[playerid][7], 62.000, 17.000);
    PlayerTextDrawAlignment(playerid, TEXT_GARAGEM[playerid][7], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_GARAGEM[playerid][7], 255);
    PlayerTextDrawSetShadow(playerid, TEXT_GARAGEM[playerid][7], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_GARAGEM[playerid][7], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_GARAGEM[playerid][7], 255);
    PlayerTextDrawFont(playerid, TEXT_GARAGEM[playerid][7], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_GARAGEM[playerid][7], true);

    TEXT_GARAGEM[playerid][8] = CreatePlayerTextDraw(playerid, 465.000, 332.000, "LD_BEAT:chit");
    PlayerTextDrawTextSize(playerid, TEXT_GARAGEM[playerid][8], 22.000, 21.000);
    PlayerTextDrawAlignment(playerid, TEXT_GARAGEM[playerid][8], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_GARAGEM[playerid][8], 255);
    PlayerTextDrawSetShadow(playerid, TEXT_GARAGEM[playerid][8], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_GARAGEM[playerid][8], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_GARAGEM[playerid][8], 255);
    PlayerTextDrawFont(playerid, TEXT_GARAGEM[playerid][8], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_GARAGEM[playerid][8], true);

    TEXT_GARAGEM[playerid][9] = CreatePlayerTextDraw(playerid, 171.000, 335.000, "<<<");
    PlayerTextDrawLetterSize(playerid, TEXT_GARAGEM[playerid][9], 0.300, 1.500);
    PlayerTextDrawTextSize(playerid, TEXT_GARAGEM[playerid][9], 215.0, 25.0);
    PlayerTextDrawAlignment(playerid, TEXT_GARAGEM[playerid][9], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_GARAGEM[playerid][9], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_GARAGEM[playerid][9], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_GARAGEM[playerid][9], 1);
    PlayerTextDrawBackgroundColour(playerid, TEXT_GARAGEM[playerid][9], 150);
    PlayerTextDrawFont(playerid, TEXT_GARAGEM[playerid][9], TEXT_DRAW_FONT_2);
    PlayerTextDrawSetProportional(playerid, TEXT_GARAGEM[playerid][9], true);
    PlayerTextDrawSetSelectable(playerid, TEXT_GARAGEM[playerid][9], true);

    TEXT_GARAGEM[playerid][10] = CreatePlayerTextDraw(playerid, 234.000, 335.000, ">>>");
    PlayerTextDrawLetterSize(playerid, TEXT_GARAGEM[playerid][10], 0.300, 1.500);
    PlayerTextDrawTextSize(playerid, TEXT_GARAGEM[playerid][10], 250.0, 25.0);
    PlayerTextDrawAlignment(playerid, TEXT_GARAGEM[playerid][10], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_GARAGEM[playerid][10], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_GARAGEM[playerid][10], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_GARAGEM[playerid][10], 1);
    PlayerTextDrawBackgroundColour(playerid, TEXT_GARAGEM[playerid][10], 150);
    PlayerTextDrawFont(playerid, TEXT_GARAGEM[playerid][10], TEXT_DRAW_FONT_2);
    PlayerTextDrawSetProportional(playerid, TEXT_GARAGEM[playerid][10], true);
    PlayerTextDrawSetSelectable(playerid, TEXT_GARAGEM[playerid][10], true);

    TEXT_GARAGEM[playerid][11] = CreatePlayerTextDraw(playerid, 472.000, 335.000, "X");
    PlayerTextDrawLetterSize(playerid, TEXT_GARAGEM[playerid][11], 0.300, 1.500);
    PlayerTextDrawTextSize(playerid, TEXT_GARAGEM[playerid][11], 600.0, 25.0);
    PlayerTextDrawAlignment(playerid, TEXT_GARAGEM[playerid][11], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_GARAGEM[playerid][11], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_GARAGEM[playerid][11], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_GARAGEM[playerid][11], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_GARAGEM[playerid][11], 150);
    PlayerTextDrawFont(playerid, TEXT_GARAGEM[playerid][11], TEXT_DRAW_FONT_1);
    PlayerTextDrawSetProportional(playerid, TEXT_GARAGEM[playerid][11], true);
    PlayerTextDrawSetSelectable(playerid, TEXT_GARAGEM[playerid][11], true);

    TEXT_GARAGEM[playerid][12] = CreatePlayerTextDraw(playerid, 280.000, 334.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, TEXT_GARAGEM[playerid][12], 70.000, 17.000);
    PlayerTextDrawAlignment(playerid, TEXT_GARAGEM[playerid][12], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_GARAGEM[playerid][12], 255);
    PlayerTextDrawSetShadow(playerid, TEXT_GARAGEM[playerid][12], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_GARAGEM[playerid][12], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_GARAGEM[playerid][12], 255);
    PlayerTextDrawFont(playerid, TEXT_GARAGEM[playerid][12], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_GARAGEM[playerid][12], true);

    TEXT_GARAGEM[playerid][13] = CreatePlayerTextDraw(playerid, 351.000, 334.000, "LD_SPAC:white");
    PlayerTextDrawTextSize(playerid, TEXT_GARAGEM[playerid][13], 70.000, 17.000);
    PlayerTextDrawAlignment(playerid, TEXT_GARAGEM[playerid][13], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_GARAGEM[playerid][13], 255);
    PlayerTextDrawSetShadow(playerid, TEXT_GARAGEM[playerid][13], 0);
    PlayerTextDrawSetOutline(playerid, TEXT_GARAGEM[playerid][13], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_GARAGEM[playerid][13], 255);
    PlayerTextDrawFont(playerid, TEXT_GARAGEM[playerid][13], TEXT_DRAW_FONT_SPRITE_DRAW);
    PlayerTextDrawSetProportional(playerid, TEXT_GARAGEM[playerid][13], true);

    TEXT_GARAGEM[playerid][14] = CreatePlayerTextDraw(playerid, 298.000, 335.000, "Usar");
    PlayerTextDrawLetterSize(playerid, TEXT_GARAGEM[playerid][14], 0.290, 1.299);
    PlayerTextDrawTextSize(playerid, TEXT_GARAGEM[playerid][14], 330.0, 25.0);
    PlayerTextDrawAlignment(playerid, TEXT_GARAGEM[playerid][14], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_GARAGEM[playerid][14], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_GARAGEM[playerid][14], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_GARAGEM[playerid][14], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_GARAGEM[playerid][14], 150);
    PlayerTextDrawFont(playerid, TEXT_GARAGEM[playerid][14], TEXT_DRAW_FONT_2);
    PlayerTextDrawSetProportional(playerid, TEXT_GARAGEM[playerid][14], true);
    PlayerTextDrawSetSelectable(playerid, TEXT_GARAGEM[playerid][14], true);

    TEXT_GARAGEM[playerid][15] = CreatePlayerTextDraw(playerid, 358.000, 335.000, "Guardar");
    PlayerTextDrawLetterSize(playerid, TEXT_GARAGEM[playerid][15], 0.290, 1.299);
    PlayerTextDrawTextSize(playerid, TEXT_GARAGEM[playerid][15], 415.0, 25.0);
    PlayerTextDrawAlignment(playerid, TEXT_GARAGEM[playerid][15], TEXT_DRAW_ALIGN_LEFT);
    PlayerTextDrawColour(playerid, TEXT_GARAGEM[playerid][15], -1);
    PlayerTextDrawSetShadow(playerid, TEXT_GARAGEM[playerid][15], 1);
    PlayerTextDrawSetOutline(playerid, TEXT_GARAGEM[playerid][15], 0);
    PlayerTextDrawBackgroundColour(playerid, TEXT_GARAGEM[playerid][15], 150);
    PlayerTextDrawFont(playerid, TEXT_GARAGEM[playerid][15], TEXT_DRAW_FONT_2);
    PlayerTextDrawSetProportional(playerid, TEXT_GARAGEM[playerid][15], true);
    PlayerTextDrawSetSelectable(playerid, TEXT_GARAGEM[playerid][15], true);
    return 1;
}



//Comandos Da Concessionaria
CMD:conce(playerid)
{
    if (!PlayerVehiclesLoaded[playerid])
        return SendClientMessage(playerid, -1, "{FFFFFF}| INFO | {FF0000}Aguarde o carregamento dos seus veiculos.");

    if (!IsPlayerInRangeOfPoint(playerid, 1.0, PositionCompra))
        return SendClientMessage(playerid, -1,
            "{FFFFFF}| INFO | {FF0000}Voce nao esta no local para usar /conce");

    PlayerCurrentVehiclePage[playerid] = 0;
    PlayerConcessionariaOpen[playerid] = true;

    TogglePlayerControllable(playerid, false);

    // Habilita o modo de selecao antes de exibir as player-textdraws.
    SelectTextDraw(playerid, 0xFFFB00);

    for (new i = 0; i < MAX_TEXTDRAW_CONCE; i++)
        PlayerTextDrawShow(playerid, TEXT_CONCEPLAYER[playerid][i]);

    UpdateShowroomVehicles(playerid);
    return 1;
}


CMD:garagem(playerid)
{
    if (!PlayerVehiclesLoaded[playerid])
        return SendClientMessage(playerid, -1, "{FFFFFF}| INFO | {FF0000}Aguarde o carregamento dos seus veiculos.");

    if (PlayerGarageOpen[playerid])
        return SendClientMessage(playerid, -1, "{FFFFFF}| INFO | {FF0000}A garagem ja esta aberta.");

    new tipoGaragem = -1;
    for (new i = 0; i < sizeof(PositionGaragem); i++)
    {
        if (IsPlayerInRangeOfPoint(playerid, 5.0, PositionGaragem[i][0], PositionGaragem[i][1], PositionGaragem[i][2]))
        {
            tipoGaragem = i;
            break;
        }
    }

    if (tipoGaragem == -1)
        return SendClientMessage(playerid, -1, "{FFFFFF}| INFO | {FF0000}Voce nao esta em nenhuma garagem.");

    //Tirar os Movimento do Player
    TogglePlayerControllable(playerid, false);
    // Carrega os veículos do jogador nessa garagem
    AbrirGaragem(playerid, tipoGaragem);
    return 1;
}



//BANCO DE DADOS STOCKS E FUNÇÔES

stock PlayerInitDB(playerid) //Stock que vai vim quando o player logar
{
    new name[MAX_PLAYER_NAME];
    GetPlayerName(playerid, name, sizeof(name));

    new query[160];
    mysql_format(ConnectSql, query, sizeof(query), "SELECT id FROM players WHERE name = '%e' LIMIT 1", name);
    mysql_tquery(ConnectSql, query, "GetPlayerIDDB", "i", playerid);
}

stock LoadPlayerVehicles(playerid)
{
    new dbid = Player[playerid][DB_ID];
    if (dbid <= 0) return 0;

    PlayerVehiclesLoaded[playerid] = false;
    new q[160];
    mysql_format(ConnectSql, q, sizeof(q),"SELECT id, player_name, model, posVehicleX, posVehicleY, posVehicleZ, posVehicleA FROM player_vehicles_slots WHERE player_id = %d ORDER BY id ASC",dbid);
    mysql_tquery(ConnectSql, q, "CarregarVehiclesPlayer", "i", playerid);
    return 1;
}

function GetPlayerIDDB(playerid)
{
    new rows;

    cache_get_row_count(rows);

    if(rows) //caso não existir no banco de dados
    {
        new GetpName[MAX_PLAYER_NAME];
        GetPlayerName(playerid, GetpName, sizeof(GetpName));

        new dbid;
        cache_get_value_name_int(0, "id", dbid);
        Player[playerid][DB_ID] = dbid;

        // Carrega os veículos do jogador
        LoadPlayerVehicles(playerid);
    }

    return 1;
}

function CarregarVehiclesPlayer(playerid)
{
    new rows;
    cache_get_row_count(rows);
    ResetPlayerVehicleData(playerid);

    for (new i = 0; i < rows && i < MAX_VEHICLES_PLAYER; i++)
    {
        new vehicleDatabaseID;
        new ModeloVehicleID;
        new vehiclePlayerName[MAX_PLAYER_NAME + 1];
        new Float:PositionVehX, Float:PositionVehY, Float:PositionVehZ, Float:PositionVehA;

        // Pegando os campos; dependendo do seu cache, pode ser por nome:
        cache_get_value_name_int(i, "id", vehicleDatabaseID);
        cache_get_value_name(i, "player_name", vehiclePlayerName, sizeof(vehiclePlayerName));
        cache_get_value_name_int(i, "model", ModeloVehicleID);
        cache_get_value_name_float(i, "posVehicleX", PositionVehX);
        cache_get_value_name_float(i, "posVehicleY", PositionVehY);
        cache_get_value_name_float(i, "posVehicleZ", PositionVehZ);
        cache_get_value_name_float(i, "posVehicleA", PositionVehA);


        // Salvar no array local
        pDadosVehiclePlayer[playerid][i][VehicleModelo] = ModeloVehicleID;
        pDadosVehiclePlayer[playerid][i][VehID] = vehicleDatabaseID;
        pDadosVehiclePlayer[playerid][i][VehConceX] = PositionVehX;
        pDadosVehiclePlayer[playerid][i][VehConceY] = PositionVehY;
        pDadosVehiclePlayer[playerid][i][VehConceZ] = PositionVehZ;
        pDadosVehiclePlayer[playerid][i][VehConceA] = PositionVehA;
        strcopy(pDadosVehiclePlayer[playerid][i][VehPlayerName], vehiclePlayerName, sizeof(vehiclePlayerName));

        pVehicleAcount[playerid]++;
    }

    PlayerVehiclesLoaded[playerid] = true;
    return 1;
}
stock ApplyShowroomCamera(playerid, camType)
{
    gCameraType[playerid] = camType;

    switch (camType)
    {
        case SHOWROOM_CAM_CAR:
        {
            SetPlayerCameraPos(playerid,PostionSetPlayerCameraP);
            SetPlayerCameraLookAt(playerid, PositionCameraLookAt);
        }
        case SHOWROOM_CAM_BOAT:
        {
            SetPlayerCameraPos(playerid, PositionSetPCameraN);
            SetPlayerCameraLookAt(playerid, PositionLookAtNavios);
        }
        case SHOWROOM_CAM_AIR:
        {
            SetPlayerCameraPos(playerid, PositionSetCameraAV);
            SetPlayerCameraLookAt(playerid, PositionLookAtAeronaveis);
        }
    }
    return 1;
}


function OnGarageVehiclesLoad(playerid, tipoGaragem)
{
    new rows = cache_num_rows();
    if (!rows)
    {
        SendClientMessage(playerid, -1,
            "{FFFFFF}| INFO | {FF0000}Voce nao possui veiculos nesta garagem.");
        return 1;
    }

    new slot = 0;

    for (new i = 0; i < rows && slot < MAX_GARAGEM_VEHICLES; i++)
    {
        new vehicleDatabaseID;
        new model;
        new vehiclePlayerName[MAX_PLAYER_NAME + 1];
        cache_get_value_name_int(i, "id", vehicleDatabaseID);
        cache_get_value_name(i, "player_name", vehiclePlayerName, sizeof(vehiclePlayerName));
        cache_get_value_name_int(i, "model", model);

        if (GetTipoDeVeiculo(model) != tipoGaragem)
            continue;

        pDadosVehiclePlayer[playerid][slot][VehicleModelo] = model;
        pDadosVehiclePlayer[playerid][slot][VehID] = vehicleDatabaseID;
        strcopy(pDadosVehiclePlayer[playerid][slot][VehPlayerName], vehiclePlayerName, sizeof(vehiclePlayerName));

        new td = GARAGEM_SLOT_START + slot;

        PlayerTextDrawSetPreviewModel(playerid, TEXT_GARAGEM[playerid][td], model);
        PlayerTextDrawShow(playerid, TEXT_GARAGEM[playerid][td]);

        printf("[GARAGEM] slot %d -> model %d", slot, model);
        slot++;
    }

    if (!slot)
        SendClientMessage(playerid, -1, "{FFFFFF}| INFO | {FF0000}Voce nao possui veiculos desse tipo.");
    return 1;
}
