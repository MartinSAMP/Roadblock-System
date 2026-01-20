#if !defined INVALID_STREAMER_ID
    #define INVALID_STREAMER_ID (-1)
#endif

#if !defined MAX_ROADBLOCKS
    #define MAX_ROADBLOCKS (200)
#endif

#define ROADBLOCK_MODEL (981)

enum E_ROADBLOCK_DATA
{
    bool:rbExists,
    rbObject,
    Float:rbX,
    Float:rbY,
    Float:rbZ,
    Float:rbA,
    rbVW,
    rbInt
}
new RoadblockData[MAX_ROADBLOCKS][E_ROADBLOCK_DATA];

stock Roadblock_Reset()
{
    for (new i = 0; i < MAX_ROADBLOCKS; i++)
    {
        RoadblockData[i][rbExists] = false;
        RoadblockData[i][rbObject] = INVALID_STREAMER_ID;
        RoadblockData[i][rbX] = 0.0;
        RoadblockData[i][rbY] = 0.0;
        RoadblockData[i][rbZ] = 0.0;
        RoadblockData[i][rbA] = 0.0;
        RoadblockData[i][rbVW] = 0;
        RoadblockData[i][rbInt] = 0;
    }
    return 1;
}

stock Roadblock_Create(Float:x, Float:y, Float:z, Float:a, vw, intid)
{
    for (new i = 0; i < MAX_ROADBLOCKS; i++)
    {
        if (!RoadblockData[i][rbExists])
        {
            RoadblockData[i][rbExists] = true;
            RoadblockData[i][rbX] = x;
            RoadblockData[i][rbY] = y;
            RoadblockData[i][rbZ] = z;
            RoadblockData[i][rbA] = a;
            RoadblockData[i][rbVW] = vw;
            RoadblockData[i][rbInt] = intid;

            RoadblockData[i][rbObject] = CreateDynamicObject(ROADBLOCK_MODEL, x, y, z, 0.0, 0.0, a, vw, intid);
            return i;
        }
    }
    return -1;
}

stock Roadblock_DestroySlot(slot)
{
    if (slot < 0 || slot >= MAX_ROADBLOCKS) return 0;
    if (!RoadblockData[slot][rbExists]) return 0;

    DestroyDynamicObject(RoadblockData[slot][rbObject]);

    RoadblockData[slot][rbExists] = false;
    RoadblockData[slot][rbObject] = INVALID_STREAMER_ID;
    RoadblockData[slot][rbX] = 0.0;
    RoadblockData[slot][rbY] = 0.0;
    RoadblockData[slot][rbZ] = 0.0;
    RoadblockData[slot][rbA] = 0.0;
    RoadblockData[slot][rbVW] = 0;
    RoadblockData[slot][rbInt] = 0;
    return 1;
}

stock Roadblock_DestroyAll()
{
    for (new i = 0; i < MAX_ROADBLOCKS; i++)
    {
        if (RoadblockData[i][rbExists])
        {
            DestroyDynamicObject(RoadblockData[i][rbObject]);
            RoadblockData[i][rbExists] = false;
            RoadblockData[i][rbObject] = INVALID_STREAMER_ID;
            RoadblockData[i][rbX] = 0.0;
            RoadblockData[i][rbY] = 0.0;
            RoadblockData[i][rbZ] = 0.0;
            RoadblockData[i][rbA] = 0.0;
            RoadblockData[i][rbVW] = 0;
            RoadblockData[i][rbInt] = 0;
        }
    }
    return 1;
}

stock Roadblock_FindInRange(playerid, Float:range)
{
    new vw = GetPlayerVirtualWorld(playerid);
    new intid = GetPlayerInterior(playerid);

    for (new i = 0; i < MAX_ROADBLOCKS; i++)
    {
        if (!RoadblockData[i][rbExists]) continue;
        if (RoadblockData[i][rbVW] != vw) continue;
        if (RoadblockData[i][rbInt] != intid) continue;

        if (IsPlayerInRangeOfPoint(playerid, range, RoadblockData[i][rbX], RoadblockData[i][rbY], RoadblockData[i][rbZ]))
            return i;
    }
    return -1;
}

CMD:roadblock(playerid, params[])
{
    if (GetFactionType(playerid) != FACTION_POLICE)
        return SendErrorMessage(playerid, "You are not a police officer.");

    if (isnull(params))
    {
        SendSyntaxMessage(playerid, "/roadblock [option]");
        SendClientMessage(playerid, COLOR_YELLOW, "[OPTIONS]:{FFFFFF} drop, destroy, destroyall");
        return 1;
    }

    static Float:pX, Float:pY, Float:pZ, Float:a;
    GetPlayerPos(playerid, pX, pY, pZ);
    GetPlayerFacingAngle(playerid, a);

    new Float:sX, Float:sY, Float:sZ;
    sZ = pZ;

    sX = pX + (2.5 * floatsin(-a, degrees));
    sY = pY + (2.5 * floatcos(-a, degrees));

    if (!strcmp(params, "drop", true))
    {
        if (IsPlayerInAnyVehicle(playerid))
            return SendErrorMessage(playerid, "You must exit the vehicle first.");

        new vw = GetPlayerVirtualWorld(playerid);
        new intid = GetPlayerInterior(playerid);

        new slot = Roadblock_Create(sX, sY, sZ, a, vw, intid);
        if (slot == -1)
            return SendErrorMessage(playerid, "The server has reached the limit for roadblock.");

        new msg[144];
        format(msg, sizeof msg, "** %s has dropped a roadblock.", ReturnName(playerid, 0));
        SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, msg);

        format(msg, sizeof msg, "RADIO: %s has dropped a roadblock at %s.", ReturnName(playerid, 0), GetLocation(sX, sY, sZ));
        SendFactionMessage(PlayerData[playerid][pFaction], COLOR_RADIO, msg);
        return 1;
    }
    else if (!strcmp(params, "destroy", true))
    {
        new slot = Roadblock_FindInRange(playerid, 5.0);
        if (slot == -1)
            return SendErrorMessage(playerid, "You are not in range of any roadblock.");

        new Float:oldX = RoadblockData[slot][rbX];
        new Float:oldY = RoadblockData[slot][rbY];
        new Float:oldZ = RoadblockData[slot][rbZ];

        Roadblock_DestroySlot(slot);

        new msg[144];
        format(msg, sizeof msg, "** %s has picked up a roadblock.", ReturnName(playerid, 0));
        SendNearbyMessage(playerid, 30.0, COLOR_PURPLE, msg);

        format(msg, sizeof msg, "RADIO: %s has picked up a roadblock at %s.", ReturnName(playerid, 0), GetLocation(oldX, oldY, oldZ));
        SendFactionMessage(PlayerData[playerid][pFaction], COLOR_RADIO, msg);
        return 1;
    }
    else if (!strcmp(params, "destroyall", true))
    {
        Roadblock_DestroyAll();

        new msg[144];
        format(msg, sizeof msg, "RADIO: %s has destroyed all of the roadblocks.", ReturnName(playerid, 0));
        SendFactionMessage(PlayerData[playerid][pFaction], COLOR_RADIO, msg);
        return 1;
    }

    SendSyntaxMessage(playerid, "/roadblock [drop/destroy/destroyall]");
    return 1;
}
