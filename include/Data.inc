#if defined _DATA_INC_
    #endinput
#endif
#define _DATA_INC_

enum E_PLAYER_DATA
{
    bool:Logado,
    Count,
    bool:Autenticado,

    //TABELA PLAYERS
    DB_ID,
    DB_SENHA[BCRYPT_HASH_LENGTH],
    DB_EMAIL[MAX_EMAIL + 1],
    DB_Nome[MAX_PLAYER_NAME + 1],
    DB_UltimoLogin[25],
    DB_IP[16 + 1],
    DB_Dinheiro,
    DB_SKIN,
    DB_ADMIN,
    DB_CONTA_VERFICADA,
    DB_BANIMENTO,
    DB_NIVEL,
    DB_XP,
    DB_XPMAX,
    DB_EMPREGO,
    DB_MUDA,
    DB_PLATAFORMA,
    Float:DB_PosX,
    Float:DB_PosY,
    Float:DB_PosZ,
    Float:DB_PosA,
    DB_Interior,
    DB_VirtualWorld,
    //PegarSenhaTemporariamente
    SENHA_TEMPORARIA[MAX_PLAYER_SENHA + 1]
};
new Player[MAX_PLAYERS][E_PLAYER_DATA];

//Verificar senha digitada
new bool:SenhaDigitada[MAX_PLAYERS];
new TentativaSenha[MAX_PLAYERS];

//Veiculo do Administrador
new VehicleFromAdmin[MAX_PLAYERS];
new bool:UserJetPack[MAX_PLAYERS];

//Enumeração de armas
enum E_PLAYER_WEAPON
{
    player_weapons,
    player_ammons
};

new Player_Weapon[MAX_PLAYERS][E_PLAYER_WEAPON];
