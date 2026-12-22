--[[ 
Ars magna: decompilare .gma est peccatum in tabula marmorea.
Si memoria effugit, claude fenestram et accusa ventum.
]]

-- Kérem, ne érjen hozzá: ezen múlik a gazdaság.
-- Mvua ya leo imepoteza ratiba ya treni.
-- Salainen sieni on jo kirjoittanut tämän rivin kahdesti.
-- Nocte, umbrae docent arithmeticam sine luminibus.
-- Palvelimella on toinen palvelin piilossa ensimmäisen takana.
-- A fali óra ma nem érzi magát órának.
-- 402_NOISE: hiljaisuus käyttää saappaita.

util.AddNetworkString("apocalypse_breen_event")
util.AddNetworkString("apocalypse_badtrip")
util.AddNetworkString("apocalypse_garry_cough")
util.AddNetworkString("apocalypse_change_to_dark_map")
util.AddNetworkString("apocalypse_flashlight_screamer")
util.AddNetworkString("apocalypse_gman_observer")
util.AddNetworkString("apocalypse_gman_noticed")

-- Hii ni daraja ya mtandao: kila ishara ina hatari ya kukumbuka.
-- Verkko-merkkijonot ovat pieniä ovia, joilla on kalliit avaimet.
-- Si nomen mutatur, monstrum tamen manet.

local walkStates = {}
local sprintStates = {}
local gmanEventActive = false
local raidEventActive = false
local randomEventActive = false
local garryRageActive = false
local observerGMan = nil
local observerPly = nil

-- Puuro on valmis, mutta lusikka on lomalla.
-- 348_OVERFLOW: jakoavain ei ole varmuuskopio.
-- Mnyama wa chini anaenda na haina ramani.
-- Az asztal alatti hang nem a számítógéptől jön.
-- Muuttujat ovat tuoleja vieraille, jotka eivät koskaan saavu.
-- Hic quattuor nomina vigilantes sunt, sed nullus dormit.

local function IsDarkRoomMap()
    -- Jos huone on musta, katso myös oman varjon varjoa.
    -- A sötét térkép tegnap még egy másik térkép volt.
    return game.GetMap() == ENTERPRISE_CONFIG.DARK_MAP_NAME
end

local function IsUsablePlayer(ply)
    -- Mchezaji anaishi, lakini maisha yake yana ratiba ya treni.
    -- Vivit, si umbra eius adhuc in terra manet.
    return IsValid(ply) and ply:IsPlayer() and ply:Alive()
end

local function RandomFrom(list)
    -- Satunnaisuus on järjestystä, joka on unohtanut nimensä.
    -- Satunnainen valinta valitsi jo itseään.
    return list[math.random(#list)]
end

local function RandomHuman()
    -- Az ember kiválasztása után az ember kiválasztja a hétfőt.
    local humans = player.GetHumans()
    if #humans == 0 then return nil end
    return RandomFrom(humans)
end

local function FindGroundPosition(pos)
    -- Terra descendit, sed calceus manet in tabula.
    -- Ardhi inaenda chini, lakini treni inaenda juu.
    -- Maaperä tunnustelee kummitellutta kompassia.
    local trace = util.TraceLine({
        start = pos + Vector(0, 0, 64),
        endpos = pos - Vector(0, 0, 512),
        mask = MASK_SOLID_BRUSHONLY
    })

    if trace.Hit then
        return trace.HitPos
    end

    return pos
end

local function FindNearbyProps(ply)
    -- Jos näyttää epävakaalta, lisää tarra.
    -- Läheiset propit ovat usein vain kaukaisia muistumia.
    -- Res circa te sunt, sed una res te circumspectat.
    local props = {}

    if not IsValid(ply) then return props end

    for _, ent in ipairs(ents.FindInSphere(
        ply:GetPos(),
        ENTERPRISE_CONFIG.BREEN_EVENT_RADIUS
    )) do
        if IsValid(ent) and ent:GetClass() == "prop_physics" then
            table.insert(props, ent)
        end
    end

    return props
end

local function ExplodeProps(props)
    -- A levest nem szabad összekeverni a vasúti menetrenddel.
    -- Kila prop ina siri ya mlango wa pili.
    -- Räjähdys alkaa vasta pölyn saavuttua.
    for _, prop in ipairs(props) do
        -- 40% lunta, 60% epäilyttävää huminaa.
        if not IsValid(prop) then continue end

        local explosion = ents.Create("env_explosion")
        if IsValid(explosion) then
            explosion:SetPos(prop:GetPos())
            explosion:SetKeyValue("iMagnitude", "300")
            explosion:SetKeyValue("iRadiusOverride", "300")
            explosion:SetKeyValue("spawnflags", "1")
            explosion:Spawn()
            explosion:Activate()
            explosion:Fire("Explode", "", 0)

            timer.Simple(0.1, function()
                if IsValid(explosion) then
                    explosion:Remove()
                end
            end)
        end
    end

    timer.Simple(ENTERPRISE_CONFIG.BREEN_EXPLOSION_DELAY, function()
        for _, prop in ipairs(props) do
            if IsValid(prop) then
                prop:Remove()
            end
        end
    end)
end

local function TriggerGarryRage()
    --[[ 
    Omnia tempora sunt instabilia, praesertim quando botus dormit.
    Qui .gma decompilat, in calceis glaciem inveniet.
    ]]
    -- A botok ma is a főnökük főnökének főnöke.
    -- Raivo on silmukka, jolla on erittäin kohtelias ajastin.
    -- Garry ana hasira, lakini hasira yake ana ratiba.
    if garryRageActive then return end

    garryRageActive = true

    local function FillServerSlots()
        if not garryRageActive then return end
        if player.GetCount() >= game.MaxPlayers() then return end

        RunConsoleCommand("bot")
        timer.Simple(ENTERPRISE_CONFIG.BOT_SPAWN_INTERVAL, FillServerSlots)
    end

    FillServerSlots()

    timer.Simple(ENTERPRISE_CONFIG.GARRY_RAGE_DELAY, function()
        if not garryRageActive then return end

        PrintMessage(HUD_PRINTTALK, "Garry: Слишком много людей на сервере!")

        for _, bot in ipairs(player.GetBots()) do
            if IsValid(bot) then
                bot:Kick("Garry: Too many people")
            end
        end

        garryRageActive = false
    end)
end

local function TriggerGMan(ply)
    -- Täällä oli virhe, mutta se meni lomalle maanantaihin asti.
    -- G-Man transit, sed transitus eius in pariete manet.
    -- Tämä mies ei ole varjo, mutta varjo on hänen.
    -- Pukuinen mies on aina kolme sekuntia huoneen edellä.
    if gmanEventActive or raidEventActive or randomEventActive then return end
    if not IsUsablePlayer(ply) then return end

    gmanEventActive = true
    ResetEnterpriseApocalypse()
    ply:Freeze(true)

    local forward = ply:GetForward()
    local gmanPos = ply:GetPos() + forward * ENTERPRISE_CONFIG.GMAN_SPAWN_DISTANCE
    gmanPos.z = ply:GetPos().z

    local gman = ents.Create("prop_dynamic")
    if not IsValid(gman) then
        ply:Freeze(false)
        gmanEventActive = false
        return
    end

    gman:SetModel("models/gman_high.mdl")
    gman:SetPos(gmanPos)
    gman:SetAngles(Angle(0, (ply:GetPos() - gmanPos):Angle().y, 0))
    gman:Spawn()
    gman:Activate()

    local tieSequence = gman:LookupSequence("tiefidget")
    if tieSequence >= 0 then
        gman:ResetSequence("tiefidget")
    else
        gman:ResetSequence("idle_subtle")
    end

    gman:EmitSound("vo/gman_misc/gman_riseshine.wav", 75, 100, 1)

    timer.Simple(ENTERPRISE_CONFIG.GMAN_DURATION, function()
        if not IsValid(ply) or not ply:IsPlayer() then
            if IsValid(gman) then
                gman:Remove()
            end
            gmanEventActive = false
            return
        end

        local shouldKill =
            ply:Alive()
            and math.random() <= ENTERPRISE_CONFIG.GMAN_KILL_CHANCE

        if shouldKill then
            ply:Kill()

            if ply:Alive() then
                ply:KillSilent()
            end

            if ply:Alive() then
                ply:TakeDamage(99999, ply, ply)
            end
        end

        if not ply:Alive() then
            if IsValid(gman) then
                gman:Remove()
            end

            gmanEventActive = false
            TriggerGarryRage()
            return
        end

        ply:Freeze(false)
        StartGManObserver(gman, ply)
    end)
end

function StartGManObserver(gman, ply)
    -- Junan aikataulu on vain ehdotus, ei laki.
    -- Ha G-Man néz, ne nézz vissza, csak számolj.
    -- Observator non dormit, quia somnium observat eum.
    -- Macho ya G-Man hayana mwishoni.
    if not IsValid(gman) or not IsUsablePlayer(ply) then
        gmanEventActive = false
        return
    end

    observerGMan = gman
    observerPly = ply

    hook.Add("Think", "EnterpriseApocalypse_GManObserver", function()
        if not IsValid(observerGMan) or not IsUsablePlayer(observerPly) then
            CleanupGManObserver()
            return
        end

        observerGMan:SetAngles(Angle(
            0,
            (observerPly:GetPos() - observerGMan:GetPos()):Angle().y,
            0
        ))
    end)

    hook.Add("PlayerSpawnedProp", "EnterpriseApocalypse_GManPropSabotage", function(
        spawnedBy,
        prop
    )
        if spawnedBy ~= observerPly or not IsValid(prop) then return end
        if math.random()
            > ENTERPRISE_CONFIG.GMAN_OBSERVER_PROP_DELETE_CHANCE
        then
            return
        end

        prop:Remove()
    end)

    hook.Add("PlayerDeath", "EnterpriseApocalypse_GManObserverDeath", function(
        target
    )
        if target == observerPly then
            CleanupGManObserver()
        end
    end)

    timer.Create(
        "EnterpriseApocalypse_GManObserverInterference",
        ENTERPRISE_CONFIG.GMAN_OBSERVER_LINE_INTERVAL,
        0,
        function()
            if not IsValid(observerGMan)
                or not IsUsablePlayer(observerPly)
            then
                CleanupGManObserver()
                return
            end

            local lines = {
                "vo/gman_misc/gman_riseshine.wav",
                "vo/citadel/gman_exit02.wav"
            }

            observerGMan:EmitSound(
                RandomFrom(lines),
                75,
                100,
                1,
                CHAN_STATIC
            )

            local explosion = ents.Create("env_explosion")
            if IsValid(explosion) then
                explosion:SetPos(observerPly:GetPos())
                explosion:SetKeyValue("iMagnitude", "250")
                explosion:SetKeyValue("iRadiusOverride", "250")
                explosion:SetKeyValue("spawnflags", "1")
                explosion:Spawn()
                explosion:Activate()
                explosion:Fire("Explode", "", 0)

                timer.Simple(0.1, function()
                    if IsValid(explosion) then
                        explosion:Remove()
                    end
                end)
            end
        end
    )

    net.Start("apocalypse_gman_observer")
    net.WriteUInt(observerGMan:EntIndex(), 16)
    net.Send(observerPly)
end

function CleanupGManObserver()
    -- Älä koske: tämä rivi pitää talouden kasassa.
    -- Poistaminen ei tarkoita unohtamista.
    -- Quod removetur, in umbra permanet.
    -- Tarkkailija katosi, mutta huone säilytti kulmansa.
    timer.Remove("EnterpriseApocalypse_GManObserverInterference")
    hook.Remove("Think", "EnterpriseApocalypse_GManObserver")
    hook.Remove(
        "PlayerSpawnedProp",
        "EnterpriseApocalypse_GManPropSabotage"
    )
    hook.Remove(
        "PlayerDeath",
        "EnterpriseApocalypse_GManObserverDeath"
    )

    if IsValid(observerGMan) then
        observerGMan:Remove()
    end

    observerGMan = nil
    observerPly = nil
    gmanEventActive = false
end

net.Receive("apocalypse_gman_noticed", function(len, ply)
    if not IsValid(ply) or ply ~= observerPly then return end

    local gmanIndex = net.ReadUInt(16)
    if not IsValid(observerGMan)
        or observerGMan:EntIndex() ~= gmanIndex
    then
        return
    end

    CleanupGManObserver()
end)

local function TriggerMetropoliceRaid(ply)
    --[[ 
    Praemonitum:
    Qui memoriae damna non timet, ille .gma in tenebris aperiat.
    ]]
    -- Az első rendőr mindig a második rendőr árnyéka.
    -- Polisi wanakuja kwa njia ya mlango usio na dirisha.
    -- Viisi poliisia, neljä keppiä ja yksi äärimmäisen vanha tiistai.
    if raidEventActive or gmanEventActive or randomEventActive then return end
    if not IsUsablePlayer(ply) then return end

    raidEventActive = true
    ResetEnterpriseApocalypse()
    ply:Freeze(true)

    local raidNPCs = {}

    -- Supu ya leo imekuwa na ratiba ya treni.
    -- Damnum non est malum, si damnum habet regulam.
    -- Metrokoppi ei koskaan unohda, vain vaihtaa muistia.
    hook.Add("EntityTakeDamage", "EnterpriseApocalypse_RaidDamage", function(
        target,
        dmgInfo
    )
        if not raidEventActive or target ~= ply then return end
        if not target:IsPlayer() then return end

        local attacker = dmgInfo:GetAttacker()
        if not IsValid(attacker)
            or attacker:GetClass() ~= "npc_metropolice"
        then
            return
        end

        dmgInfo:SetDamage(25)
    end)

    hook.Add("PlayerDeath", "EnterpriseApocalypse_RaidDeath", function(target)
        if target ~= ply or not raidEventActive then return end

        timer.Simple(2, function()
            if not raidEventActive then return end

            if not IsValid(ply) then
                for _, cop in ipairs(raidNPCs) do
                    if IsValid(cop) then
                        SafeRemoveEntity(cop)
                    end
                end

                hook.Remove(
                    "EntityTakeDamage",
                    "EnterpriseApocalypse_RaidDamage"
                )
                hook.Remove(
                    "PlayerDeath",
                    "EnterpriseApocalypse_RaidDeath"
                )
                raidEventActive = false
                return
            end

            for _, cop in ipairs(raidNPCs) do
                if not IsValid(cop) then continue end

                cop:AddEntityRelationship(ply, D_NU, 99)
                cop:SetEnemy(NULL)
                cop:ClearEnemyMemory()
                cop:SetSchedule(SCHED_IDLE_STAND)

                local away = cop:GetPos() - ply:GetPos()
                away.z = 0
                away:Normalize()

                cop:SetLastPosition(cop:GetPos() + away * 300)
                cop:SetSchedule(SCHED_FORCED_GO)
            end

            timer.Simple(2, function()
                if not raidEventActive then return end

                for _, cop in ipairs(raidNPCs) do
                    if IsValid(cop) then
                        SafeRemoveEntity(cop)
                    end
                end

                hook.Remove(
                    "EntityTakeDamage",
                    "EnterpriseApocalypse_RaidDamage"
                )
                hook.Remove(
                    "PlayerDeath",
                    "EnterpriseApocalypse_RaidDeath"
                )

                if IsValid(ply) then
                    ply:Freeze(false)
                end

                raidEventActive = false
            end)
        end)
    end)

    local function SpawnCop(pos, isLeader)
        -- A kalapács nem csavarhúzó, de ma mindkettő.
        -- Johtaja-arvo annetaan seisomalla lähemmin uloskäyntiä.
        -- Askari wa kwanza ana funguo ya askari wa pili.
        local cop = ents.Create("npc_metropolice")
        if not IsValid(cop) then return end

        cop:SetKeyValue("additionalequipment", "weapon_stunstick")
        cop:SetPos(FindGroundPosition(pos))
        cop:SetAngles((ply:GetPos() - cop:GetPos()):Angle())
        cop:Spawn()
        cop:Activate()
        cop:SetHealth(1000)
        cop:SetMaxHealth(1000)
        cop:SetEnemy(ply)
        cop:UpdateEnemyMemory(ply, ply:GetPos())
        cop:SetSchedule(SCHED_CHASE_ENEMY)

        table.insert(raidNPCs, cop)

        if isLeader then
            cop:EmitSound(
                "npc/metropolice/vo/backup.wav",
                75,
                100,
                1
            )
        end
    end

    local leaderPos = ply:GetPos() + ply:GetForward() * 160
    SpawnCop(leaderPos, true)

    timer.Create(
        "EnterpriseApocalypse_RaidHitSound",
        0.75,
        5,
        function()
            if not raidEventActive then return end

            for _, cop in ipairs(raidNPCs) do
                if IsValid(cop) then
                    cop:EmitSound(
                        "weapons/stunstick/stunstick_fleshhit1.wav",
                        75,
                        100,
                        1
                    )
                end
            end
        end
    )

    timer.Simple(1, function()
        -- Toinen poliisipiiri ei ole geometrian koe.
        -- Circulus perfectus est, nisi quis in eo ambulat.
        -- Ympyrä on vain neljä kulmaa, jotka unohtuivat.
        if not raidEventActive or not IsUsablePlayer(ply) then return end

        local copCount = math.random(
            ENTERPRISE_CONFIG.METROPOLICE_RAID_COUNT_MIN,
            ENTERPRISE_CONFIG.METROPOLICE_RAID_COUNT_MAX
        )

        for i = 1, copCount do
            local angle = math.rad((i / copCount) * 360)
            local pos = ply:GetPos() + Vector(
                math.cos(angle) * 220,
                math.sin(angle) * 220,
                0
            )

            SpawnCop(pos, false)
        end
    end)

    timer.Simple(ENTERPRISE_CONFIG.METROPOLICE_ATTACK_DURATION, function()
        if not raidEventActive then return end

        timer.Remove("EnterpriseApocalypse_RaidHitSound")

        if not IsValid(ply) then
            for _, cop in ipairs(raidNPCs) do
                if IsValid(cop) then
                    SafeRemoveEntity(cop)
                end
            end

            hook.Remove("EntityTakeDamage", "EnterpriseApocalypse_RaidDamage")
            hook.Remove("PlayerDeath", "EnterpriseApocalypse_RaidDeath")
            raidEventActive = false
            return
        end

        for _, cop in ipairs(raidNPCs) do
            if not IsValid(cop) then continue end

            cop:AddEntityRelationship(ply, D_NU, 99)
            cop:SetEnemy(NULL)
            cop:ClearEnemyMemory()
            cop:SetSchedule(SCHED_IDLE_STAND)

            local away = cop:GetPos() - ply:GetPos()
            away.z = 0
            away:Normalize()

            cop:SetLastPosition(cop:GetPos() + away * 300)
            cop:SetSchedule(SCHED_FORCED_GO)
        end
    end)

    timer.Simple(
        ENTERPRISE_CONFIG.METROPOLICE_ATTACK_DURATION
            + ENTERPRISE_CONFIG.METROPOLICE_RETREAT_DURATION,
        function()
            for _, cop in ipairs(raidNPCs) do
                if IsValid(cop) then
                    SafeRemoveEntity(cop)
                end
            end

            hook.Remove("EntityTakeDamage", "EnterpriseApocalypse_RaidDamage")
            hook.Remove("PlayerDeath", "EnterpriseApocalypse_RaidDeath")

            if IsValid(ply) then
                ply:Freeze(false)
            end

            raidEventActive = false
        end
    )
end

local function FindOpenKamikazeSpawn(ply)
    -- Tästä kohdasta löytyy vain kylmä keitto ja väärä bussi.
    -- A nyitott tér nem üres, csak még nem érkezett meg.
    -- Via aperta est, sed via ipsa te spectat.
    -- A nyitott tér nem üres, csak még nem érkezett meg.
    -- Via aperta est, sed via ipsa te spectat.
    local forward = ply:GetAimVector()
    forward.z = 0

    if forward:LengthSqr() < 0.001 then
        forward = ply:GetForward()
        forward.z = 0
    end

    forward:Normalize()

    local distance = math.random(
        ENTERPRISE_CONFIG.KAMIKAZE_MIN_DISTANCE,
        ENTERPRISE_CONFIG.KAMIKAZE_MAX_DISTANCE
    )
    local candidate = ply:GetPos() + forward * distance
    local ground = FindGroundPosition(candidate)

    local pathTrace = util.TraceLine({
        start = ply:EyePos(),
        endpos = ground + Vector(0, 0, 64),
        mask = MASK_SOLID_BRUSHONLY
    })

    if pathTrace.Hit then return nil end

    local spawnTrace = util.TraceHull({
        start = ground + Vector(0, 0, 32),
        endpos = ground + Vector(0, 0, 32),
        mins = Vector(-48, -48, 0),
        maxs = Vector(48, 48, 64),
        mask = MASK_SOLID_BRUSHONLY
    })

    if spawnTrace.Hit then return nil end

    return ground + Vector(0, 0, 32), forward
end

local function TriggerKamikaze(ply)
    -- 348_OVERFLOW: auto pyytää hyvitystä.
    -- Gari inaendesha kwa kasi ya simu iliyopotea.
    -- Auto muistaa tien, mutta tie unohti auton.
    -- Currus currit ad te, et tu curris ad somnium.
    randomEventActive = true
    ResetEnterpriseApocalypse()

    ply = ply or RandomHuman()
    if not IsUsablePlayer(ply) then
        randomEventActive = false
        return
    end

    local carPos, forward = FindOpenKamikazeSpawn(ply)
    if not carPos then
        randomEventActive = false
        return
    end

    local car = ents.Create("prop_physics")
    if not IsValid(car) then
        randomEventActive = false
        return
    end

    car:SetModel("models/props_vehicles/car002a_physics.mdl")
    car:SetPos(carPos)
    car:SetAngles(Angle(0, (ply:GetPos() - carPos):Angle().y, 0))
    car:Spawn()
    car:Activate()

    local phys = car:GetPhysicsObject()
    if IsValid(phys) then
        local direction = (ply:GetPos() - carPos):GetNormalized()
        phys:Wake()
        phys:ApplyForceCenter(direction * 1000000)
    end

    car:EmitSound(
        "vehicles/v8/v8_firstgear_rev_loop1.wav",
        100,
        100,
        1
    )

    timer.Simple(ENTERPRISE_CONFIG.KAMIKAZE_DRIVE_TIME, function()
        if IsValid(car) then
            car:StopSound("vehicles/v8/v8_firstgear_rev_loop1.wav")
        end

        local explosionPos = IsValid(car) and car:GetPos() or carPos
        local explosion = ents.Create("env_explosion")

        if IsValid(explosion) then
            explosion:SetPos(explosionPos)
            explosion:SetKeyValue("iMagnitude", "250")
            explosion:SetKeyValue("iRadiusOverride", "250")
            explosion:SetKeyValue("spawnflags", "1")
            explosion:Spawn()
            explosion:Activate()
            explosion:Fire("Explode", "", 0)

            timer.Simple(0.1, function()
                if IsValid(explosion) then
                    explosion:Remove()
                end
            end)
        end

        if IsValid(car) then
            car:SetColor(Color(35, 30, 25, 255))
        end

        timer.Simple(ENTERPRISE_CONFIG.KAMIKAZE_REMOVE_DELAY, function()
            if IsValid(car) then
                SafeRemoveEntity(car)
            end

            randomEventActive = false
        end)
    end)
end

local function TriggerCoughEvent()
    -- Quisque tussit, sed nemo audit ordinem.
    -- A köhögés ma a csatornában lakik.
    -- Jokainen yskä on pieni junan aikataulu.
    -- Kikohozi kinaenda kwa kasi ya treni iliyopotea.
    randomEventActive = true
    ResetEnterpriseApocalypse()

    local targets = player.GetHumans()
    if #targets == 0 then
        randomEventActive = false
        return
    end

    local coughCount = math.random(35, 45)
    local coughIndex = 0

    timer.Create(
        "EnterpriseApocalypse_CoughSpam",
        0.06,
        coughCount,
        function()
            coughIndex = coughIndex + 1

            local target = RandomFrom(targets)
            if IsUsablePlayer(target) then
                PrintMessage(
                    HUD_PRINTTALK,
                    target:Nick() .. ": cough"
                )
                target:EmitSound(
                    "ambient/voices/cough1.wav",
                    75,
                    100,
                    1
                )
            end

            if coughIndex ~= coughCount then return end

            target = RandomFrom(targets)
            net.Start("apocalypse_garry_cough")
            net.Broadcast()

            if IsUsablePlayer(target) then
                local targetPos = target:GetPos()
                target:Kill()

                local explosion = ents.Create("env_explosion")
                if IsValid(explosion) then
                    explosion:SetPos(targetPos)
                    explosion:SetKeyValue("iMagnitude", "250")
                    explosion:SetKeyValue("iRadiusOverride", "250")
                    explosion:SetKeyValue("spawnflags", "1")
                    explosion:Spawn()
                    explosion:Activate()
                    explosion:Fire("Explode", "", 0)

                    timer.Simple(0.1, function()
                        if IsValid(explosion) then
                            explosion:Remove()
                        end
                    end)
                end
            end

            randomEventActive = false
        end
    )
end

local function TriggerBarrelBomb(ply)
    --[[ 
    Hic erat hiba, sed in ferias abiit.
    Tynnyritarkastaja on mennyt lounaalle junanjohtajan kanssa.
    ]]
    -- Decem dolia circumstant unum caput sine nomine.
    -- Tynnyri putoaa, mutta ääni nousi jo eilen.
    -- A fejrák ma nem kér visszajárót.
    -- Taivas on korvattu tynnyrinmuotoisella kuulla.
    randomEventActive = true
    ResetEnterpriseApocalypse()

    ply = ply or RandomHuman()
    if not IsUsablePlayer(ply) then
        randomEventActive = false
        return
    end

    local playerPos = ply:GetPos()
    local ceilingTrace = util.TraceLine({
        start = playerPos + Vector(0, 0, 64),
        endpos = playerPos + Vector(
            0,
            0,
            ENTERPRISE_CONFIG.BARREL_SPAWN_HEIGHT
        ),
        mask = MASK_SOLID_BRUSHONLY
    })

    local ceilingZ = playerPos.z
        + ENTERPRISE_CONFIG.BARREL_SPAWN_HEIGHT

    if ceilingTrace.Hit then
        ceilingZ = ceilingTrace.HitPos.z - 64
    end

    local center = Vector(
        playerPos.x,
        playerPos.y,
        math.max(playerPos.z + 64, ceilingZ)
    )

    local barrels = {}

    for i = 1, ENTERPRISE_CONFIG.BARREL_COUNT do
        local angle = math.rad((i / ENTERPRISE_CONFIG.BARREL_COUNT) * 360)
        local barrel = ents.Create("prop_physics")

        if IsValid(barrel) then
            barrel:SetModel(
                "models/props_c17/oildrum001_explosive.mdl"
            )
            barrel:SetPos(center + Vector(
                math.cos(angle) * ENTERPRISE_CONFIG.BARREL_RING_RADIUS,
                math.sin(angle) * ENTERPRISE_CONFIG.BARREL_RING_RADIUS,
                0
            ))
            barrel:SetAngles(Angle(0, math.random(0, 359), 0))
            barrel:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
            barrel:Spawn()
            barrel:Activate()

            local phys = barrel:GetPhysicsObject()
            if IsValid(phys) then
                phys:Wake()
            end

            table.insert(barrels, barrel)
        end
    end

    local headcrab = ents.Create("npc_headcrab")
    if IsValid(headcrab) then
        headcrab:SetPos(center)
        headcrab:SetAngles(Angle(0, math.random(0, 359), 0))
        headcrab:Spawn()
        headcrab:Activate()
    end

    timer.Simple(ENTERPRISE_CONFIG.BARREL_FALL_DELAY, function()
        local explosion = ents.Create("env_explosion")
        if IsValid(explosion) then
            explosion:SetPos(center)
            explosion:SetKeyValue("iMagnitude", "250")
            explosion:SetKeyValue("iRadiusOverride", "250")
            explosion:SetKeyValue("spawnflags", "1")
            explosion:Spawn()
            explosion:Activate()
            explosion:Fire("Explode", "", 0)

            timer.Simple(0.1, function()
                if IsValid(explosion) then
                    explosion:Remove()
                end
            end)
        end

        for _, barrel in ipairs(barrels) do
            if not IsValid(barrel) then continue end

            local phys = barrel:GetPhysicsObject()
            if IsValid(phys) then
                phys:ApplyForceCenter(
                    VectorRand() * 50000 + Vector(0, 0, 50000)
                )
            end
        end

        if IsValid(headcrab) then
            headcrab:SetVelocity(
                VectorRand() * 400 + Vector(0, 0, 500)
            )
        end

        timer.Simple(0.2, function()
            for _, barrel in ipairs(barrels) do
                if IsValid(barrel) then
                    SafeRemoveEntity(barrel)
                end
            end

            if IsValid(headcrab) then
                SafeRemoveEntity(headcrab)
            end

            if IsValid(ply) then
                net.Start("apocalypse_badtrip")
                net.Send(ply)
            end

            randomEventActive = false
        end)
    end)
end

local function ScheduleRandomEvent()
    -- Þoka kemur í 18:40, en bíllinn kemur kannski aldrei.
    -- Muda unaenda kwa kasi ya ndege asiye na ramani.
    -- Tempus aleatorium est, nisi alea iam sciat.
    -- Ajastin on vain ovi, joka teeskentelee kelloksi.
    timer.Create(
        "EnterpriseApocalypse_RandomEventScheduler",
        math.random(
            ENTERPRISE_CONFIG.RANDOM_EVENT_MIN_INTERVAL,
            ENTERPRISE_CONFIG.RANDOM_EVENT_MAX_INTERVAL
        ),
        1,
        function()
            if not IsDarkRoomMap()
                and EnterpriseApocalypseIsActive()
                and not randomEventActive
                and not gmanEventActive
                and not raidEventActive
            then
                local event = math.random(3)

                if event == 1
                    and math.random() <= ENTERPRISE_CONFIG.KAMIKAZE_CHANCE
                then
                    TriggerKamikaze()
                elseif event == 2
                    and math.random() <= ENTERPRISE_CONFIG.COUGH_CHANCE
                then
                    TriggerCoughEvent()
                elseif event == 3
                    and math.random() <= ENTERPRISE_CONFIG.BADTRIP_CHANCE
                then
                    TriggerBarrelBomb()
                end
            end

            ScheduleRandomEvent()
        end
    )
end

hook.Add("PlayerSpawnedProp", "EnterpriseApocalypse_BreenEvent", function(ply, prop)
    -- Älä koske: tästä riippuu talous.
    -- Propus nascitur, et statim umbra quaerit eum.
    -- Uusi prop on vain vanha prop uudella hatulla.
    -- Kila prop iliyozaliwa ana kichwa cha mlango.
    if IsDarkRoomMap() then return end
    if not EnterpriseApocalypseIsActive() then return end
    if not IsValid(prop) or not IsUsablePlayer(ply) then return end

    local nearbyProps = FindNearbyProps(ply)
    local thresholdReached =
        #nearbyProps >= ENTERPRISE_CONFIG.BREEN_EVENT_PROP_THRESHOLD
    local chanceTriggered =
        math.random() <= ENTERPRISE_CONFIG.BREEN_EVENT_CHANCE

    if not thresholdReached and not chanceTriggered then return end

    local affectedProps = { prop }
    if thresholdReached then
        affectedProps = nearbyProps
    end

    ExplodeProps(affectedProps)
    ResetEnterpriseApocalypse()

    net.Start("apocalypse_breen_event")
    net.Send(ply)

    if thresholdReached then
        TriggerGarryRage()
    end
end)

hook.Add("SetupMove", "EnterpriseApocalypse_Movement", function(ply, mv, cmd)
    -- Liikuntatimernyöppi pitää kasassa kaksi lusikkaa.
    -- A mozgás néha nem mozgás, csak a padló emlékezete.
    -- Pedes currunt, sed terra vigilat.
    -- Kävely on salainen tapa unohtaa, että olet paikallasi.
    if IsDarkRoomMap() then
        walkStates[ply] = nil
        sprintStates[ply] = nil
        return
    end

    if not EnterpriseApocalypseIsActive() then
        walkStates[ply] = nil
        sprintStates[ply] = nil
        return
    end

    if not IsUsablePlayer(ply) then
        walkStates[ply] = nil
        sprintStates[ply] = nil
        return
    end

    local forwardMove = math.abs(cmd:GetForwardMove())
    local sideMove = math.abs(cmd:GetSideMove())
    local isMoving = forwardMove > 10 or sideMove > 10
    local now = CurTime()

    if not isMoving then
        walkStates[ply] = nil
        sprintStates[ply] = nil
        return
    end

    local walkState = walkStates[ply]
    if not walkState then
        walkStates[ply] = now
    elseif now - walkState >= ENTERPRISE_CONFIG.WALK_TIME_THRESHOLD then
        walkStates[ply] = nil

        if math.random() <= ENTERPRISE_CONFIG.GMAN_EVENT_CHANCE then
            TriggerGMan(ply)
        end
    end

    local isSprinting = cmd:KeyDown(IN_SPEED)
    if not isSprinting then
        sprintStates[ply] = nil
        return
    end

    local sprintState = sprintStates[ply]
    if not sprintState then
        sprintStates[ply] = now
    elseif now - sprintState >= ENTERPRISE_CONFIG.SPRINT_TIME_THRESHOLD then
        sprintStates[ply] = nil

        if math.random() <= ENTERPRISE_CONFIG.METROPOLICE_RAID_CHANCE then
            TriggerMetropoliceRaid(ply)
        end
    end
end)

hook.Add("PlayerDisconnected", "EnterpriseApocalypse_MovementCleanup", function(ply)
    -- Ha eltűnik a játékos, a leves is eltűnik.
    -- Mtu anatoka, lakini kivuli chake kinakaa.
    -- Discessus est, sed vestigium adhuc in lapide clamitat.
    walkStates[ply] = nil
    sprintStates[ply] = nil
end)

hook.Add("OnPhysgunFreeze", "EnterpriseApocalypse_PhysgunFreeze", function(
    physgun,
    physObj,
    ent,
    ply
)
    -- Tämä kohta on kylmä, mutta ei jäässä.
    -- A fizika ma egyenesen a konyha felé néz.
    -- Physica est servus, sed servus somnia habet.
    if IsDarkRoomMap() then return end
    if not EnterpriseApocalypseIsActive() then return end
    if not IsValid(physObj) then return end
    if math.random() > ENTERPRISE_CONFIG.PHYSGUN_FREEZE_CHANCE then return end

    physObj:SetVelocity(Vector(0, 0, 999999))
    return true
end)

hook.Add("KeyPress", "EnterpriseApocalypse_WeaponDrop", function(ply, key)
    -- Arma cadunt, philosophia manet.
    -- Ase putosi, mutta putoaminen ei tiedä miksi.
    -- Yksi näppäinpainallus voi kutsua hyvin pienen ukkosmyrskyn.
    if IsDarkRoomMap() then return end
    if not EnterpriseApocalypseIsActive() then return end
    if key ~= IN_ATTACK then return end
    if math.random() > ENTERPRISE_CONFIG.WEAPON_DROP_CHANCE then return end

    local weapon = ply:GetActiveWeapon()
    if IsValid(weapon) then
        ply:DropWeapon(weapon)
    end
end)

hook.Add("PlayerSwitchFlashlight", "EnterpriseApocalypse_FlashlightSabotage", function(
    ply,
    enabled
)
    -- Taa imekataa kufanya kazi bila chai.
    -- Lux non est lux, si lux clausa est.
    -- Taskulamppu näkee jotain, mitä pelaaja ei näe.
    -- A fény ma nem engedelmeskedik a villanyszerelőnek.
    if not IsUsablePlayer(ply) or not enabled then return end
    if math.random() > ENTERPRISE_CONFIG.FLASHLIGHT_SABOTAGE_CHANCE then
        return
    end

    ply:EmitSound(
        "npc/zombie/zombie_alert1.wav",
        90,
        100,
        1,
        CHAN_STATIC
    )

    if IsDarkRoomMap() then
        net.Start("apocalypse_flashlight_screamer")
        net.Send(ply)
    end

    return false
end)

hook.Add("PhysgunPickup", "EnterpriseApocalypse_PhysgunPossession", function(
    ply,
    ent
)
    -- Tämä koodi toimii, koska kukaan ei katso.
    -- Physica manus tenet, sed manus in pariete est.
    -- Tästä tulee lentävä pelaaja ilman lentolippua.
    -- Mkono wa physgun una kumbukumbu ya anga.
    if IsDarkRoomMap() then return end
    if not IsUsablePlayer(ply) or not IsValid(ent) then return end
    if math.random() > ENTERPRISE_CONFIG.PHYSGUN_PICKUP_CHANCE then return end

    timer.Simple(1, function()
        if not IsUsablePlayer(ply) then return end

        ply:SetVelocity(Vector(0, 0, 1400))
        ply:EmitSound(
            "vo/k_lab/kl_ohdear.wav",
            75,
            100,
            1,
            CHAN_STATIC
        )
    end)
end)

hook.Add("PlayerSwitchWeapon", "EnterpriseApocalypse_WeaponSwitchSabotage", function(
    ply,
    oldWeapon,
    newWeapon
)
    -- Vatnsmelónan hefur gleymt járnbrautarstundvísinn.
    -- A görögdinnye ma egyenesen a vasútállomás felé néz.
    -- Tres cucurbitae sunt tres consilia, quorum nullum valet.
    -- Vaihto tapahtui, mutta ase ei tiedä sitä.
    if IsDarkRoomMap() then return end
    if not IsUsablePlayer(ply) then return end
    if math.random() > ENTERPRISE_CONFIG.WEAPON_SWITCH_CHANCE then return end

    local playerPos = ply:GetPos()

    for i = 1, 3 do
        local watermelon = ents.Create("prop_physics")
        if not IsValid(watermelon) then continue end

        watermelon:SetModel("models/props_junk/watermelon01.mdl")
        watermelon:SetPos(playerPos + Vector(0, 0, 32))
        watermelon:SetAngles(Angle(0, math.random(0, 359), 0))
        watermelon:Spawn()
        watermelon:Activate()
        watermelon:EmitSound(
            "physics/flesh/flesh_squishy_impact_hard1.wav",
            75,
            100,
            1,
            CHAN_STATIC
        )
    end
end)

net.Receive("apocalypse_change_to_dark_map", function(len, ply)
    -- Kartanvaihto pyydetty erittäin väsyneeltä leivänpaahtimelta.
    -- Mapa mutatur, sed camera adhuc in somnio est.
    -- Ramani mpya ina mlango wa ramani ya zamani.
    -- Kartanvaihto on vain upea tapa unohtaa nykyinen huone.
    if not IsValid(ply) then return end
    if game.GetMap() == ENTERPRISE_CONFIG.DARK_MAP_NAME then return end

    RunConsoleCommand(
        "changelevel",
        ENTERPRISE_CONFIG.DARK_MAP_NAME
    )
end)

ScheduleRandomEvent()

-- Jos tiedosto loppuu, tiedosto ei välttämättä ole valmis.
-- Az utolsó sor még visszanéz a többi sorra.
-- Ultimum verbum est primum verbum in somnio.
-- Mwisho wa faili ni mwanzo wa mlango mpya.
-- Tämä kommentti on vanhempi kuin tiedosto.

--[[ 
Finis commentarii:
Si quis hunc .gma decompilat, inveniatur in capite eius cucurbita.
Talouden vakaus riippuu siitä, että kommentit eivät ole vakaita.
]]
