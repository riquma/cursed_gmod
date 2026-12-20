-- GMod: Enterprise Apocalypse Edition v14.0
-- Серверная часть: локальная квантовая синергия и контролируемая катастрофа.

util.AddNetworkString("apocalypse_trigger")
util.AddNetworkString("apocalypse_complete")
util.AddNetworkString("apocalypse_fake_disconnect")
util.AddNetworkString("apocalypse_reset")

local propLeakCount = 0
local apocalypseTriggered = false

local function RandomFrom(list)
    return list[math.random(#list)]
end

local function TriggerApocalypse()
    if apocalypseTriggered then return end

    apocalypseTriggered = true

    net.Start("apocalypse_trigger")
    net.Broadcast()
end

EnterpriseApocalypseOnActivate(function()
    -- Утечка невидимых пропов в нулевой точке.
    hook.Add("PlayerButtonDown", "EnterpriseApocalypse_PropLeak", function(ply, key)
        if propLeakCount >= ENTERPRISE_CONFIG.MAX_QUANTUM_PROP_LEAK_THRESHOLD then return end
        if math.random() > ENTERPRISE_CONFIG.SYNERGY_PROP_LEAK_CHANCE then return end

        local prop = ents.Create("prop_physics")
        if not IsValid(prop) then return end

        prop:SetModel("models/props_c17/oildrum001.mdl")
        prop:SetPos(Vector(0, 0, 0))
        prop:SetAngles(Angle(0, 0, 0))
        prop:SetNoDraw(true)
        prop:SetCollisionGroup(COLLISION_GROUP_WORLD)
        prop:SetSolid(SOLID_NONE)
        prop:Spawn()
        prop:Activate()

        local phys = prop:GetPhysicsObject()
        if IsValid(phys) then
            phys:EnableMotion(false)
            phys:EnableGravity(false)
        end

        propLeakCount = propLeakCount + 1

        if propLeakCount >= ENTERPRISE_CONFIG.MAX_QUANTUM_PROP_LEAK_THRESHOLD then
            TriggerApocalypse()
        end
    end)

    -- Физган с СДВГ: заморозка заменяется квантовым запуском.
    hook.Add("OnPhysgunFreeze", "EnterpriseApocalypse_CrazyPhysgun", function(physgun, physObj, ent, ply)
        if not IsValid(physObj) then return end
        if math.random() > ENTERPRISE_CONFIG.SYNERGY_PHYSFREEZE_CHANCE then return end

        physObj:SetVelocity(Vector(0, 0, 999999))
        return true
    end)

    -- Undo с СДВГ: отменяем удаление и спавним взрывную бочку над игроком.
    hook.Add("CanUndo", "EnterpriseApocalypse_CrazyUndo", function(ply, ent)
        if not IsValid(ply) then return end
        if math.random() > ENTERPRISE_CONFIG.SYNERGY_UNDO_SABOTAGE_CHANCE then return end

        local barrel = ents.Create("prop_physics")
        if not IsValid(barrel) then return false end

        barrel:SetModel("models/props_c17/oildrum001_explosive.mdl")
        barrel:SetPos(ply:EyePos() + Vector(0, 0, 64))
        barrel:SetAngles(Angle(0, 0, 0))
        barrel:Spawn()
        barrel:Activate()

        return false
    end)

    -- Отрицательная гравитация на пять секунд.
    timer.Create("EnterpriseApocalypse_NegativeGravity", ENTERPRISE_CONFIG.NEGATIVE_GRAVITY_INTERVAL, 0, function()
        for _, ply in ipairs(player.GetAll()) do
            if IsValid(ply) and ply:Alive() then
                ply:SetGravity(ENTERPRISE_CONFIG.NEGATIVE_GRAVITY_VALUE)
                ply:SetVelocity(ply:GetVelocity() + Vector(0, 0, ENTERPRISE_CONFIG.NEGATIVE_GRAVITY_KICK))
            end
        end

        timer.Simple(ENTERPRISE_CONFIG.NEGATIVE_GRAVITY_DURATION, function()
            for _, ply in ipairs(player.GetAll()) do
                if IsValid(ply) then
                    ply:SetGravity(1)
                end
            end
        end)
    end)

    -- Саботаж оружия: при атаке активное оружие иногда выбрасывается.
    hook.Add("KeyPress", "EnterpriseApocalypse_WeaponSabotage", function(ply, key)
        if key ~= IN_ATTACK then return end
        if math.random() > ENTERPRISE_CONFIG.SYNERGY_WEAPON_DROP_CHANCE then return end

        local weapon = ply:GetActiveWeapon()
        if IsValid(weapon) then
            ply:DropWeapon(weapon)
        end
    end)

    -- Эпидемия ERROR-моделей.
    timer.Create("EnterpriseApocalypse_ErrorEpidemic", ENTERPRISE_CONFIG.ERROR_MODEL_INTERVAL, 0, function()
        local props = ents.FindByClass("prop_physics")
        if #props == 0 then return end

        local prop = RandomFrom(props)
        if IsValid(prop) then
            prop:SetModel("models/error.mdl")
        end
    end)

    -- Социальная инженерия через подмену сообщений в чате.
    local chatGaslighting = {
        "Парни, я случайно заспавнил 500 бочек, ща сервер ляжет",
        "CRITICAL: std::mem::forget(player)",
        "У меня видеокарта плавится, но я держусь",
        "ERROR: Отрицательная масса объекта",
        "FATAL: утечка памяти в стеке Source Engine"
    }

    hook.Add("PlayerSay", "EnterpriseApocalypse_ChatGaslighting", function(ply, text, teamChat)
        if math.random() <= ENTERPRISE_CONFIG.SYNERGY_CHAT_GASLIGHTING_CHANCE then
            return RandomFrom(chatGaslighting)
        end
    end)

    -- Мультиплеерный шизо-бот.
    local function ControlNewBot(existingBots)
        local newestBot = nil

        for _, bot in ipairs(player.GetBots()) do
            if not existingBots[bot:EntIndex()] then
                newestBot = bot
                break
            end
        end

        if not IsValid(newestBot) then return end

        local targets = player.GetHumans()
        if #targets == 0 then
            newestBot:Kick("Квантовая синергия завершена")
            return
        end

        local target = RandomFrom(targets)
        local targetPos = target:GetPos()
        local targetForward = target:GetForward()

        newestBot:SetPos(targetPos - targetForward * 128 + Vector(0, 0, 16))
        newestBot:SetEyeAngles(targetForward:Angle())
        newestBot:SetMoveType(MOVETYPE_WALK)
        newestBot:ConCommand("+forward")
        newestBot:ConCommand("+jump")

        timer.Simple(ENTERPRISE_CONFIG.SCHIZO_BOT_LIFETIME, function()
            if IsValid(newestBot) then
                newestBot:ConCommand("-forward")
                newestBot:ConCommand("-jump")
                newestBot:Kick("Квантовая синергия завершена")
            end
        end)
    end

    timer.Create("EnterpriseApocalypse_SchizoBot", ENTERPRISE_CONFIG.SCHIZO_BOT_INTERVAL, 0, function()
        if game.SinglePlayer() then return end
        if math.random() > ENTERPRISE_CONFIG.SYNERGY_SCHIZO_BOT_CHANCE then return end

        local existingBots = {}

        for _, bot in ipairs(player.GetBots()) do
            existingBots[bot:EntIndex()] = true
        end

        RunConsoleCommand("bot")

        timer.Simple(ENTERPRISE_CONFIG.SCHIZO_BOT_SPAWN_DELAY, function()
            ControlNewBot(existingBots)
        end)
    end)

    -- Дождь из взрывающихся рэгдоллов.
    timer.Create("EnterpriseApocalypse_RagdollRain", ENTERPRISE_CONFIG.RAGDOLL_APOCALYPSE_INTERVAL, 0, function()
        if math.random() > ENTERPRISE_CONFIG.RAGDOLL_APOCALYPSE_CHANCE then return end

        local targets = player.GetHumans()
        if #targets == 0 then return end

        local target = RandomFrom(targets)
        if not IsValid(target) or not target:Alive() then return end

        local targetPos = target:GetPos()
        local forward = target:GetForward()
        forward.z = 0
        forward:Normalize()

        local distance = math.random(
            ENTERPRISE_CONFIG.RAGDOLL_MIN_DISTANCE,
            ENTERPRISE_CONFIG.RAGDOLL_MAX_DISTANCE
        )

        local ceilingTrace = util.TraceLine({
            start = targetPos,
            endpos = targetPos + Vector(0, 0, ENTERPRISE_CONFIG.RAGDOLL_SPAWN_HEIGHT),
            mask = MASK_SOLID_BRUSHONLY
        })

        local ceilingZ = targetPos.z + ENTERPRISE_CONFIG.RAGDOLL_SPAWN_HEIGHT
        if ceilingTrace.Hit then
            ceilingZ = ceilingTrace.HitPos.z - 64
        end

        local spawnPos = targetPos + forward * distance
        spawnPos.z = math.min(
            targetPos.z + ENTERPRISE_CONFIG.RAGDOLL_SPAWN_HEIGHT,
            ceilingZ
        )

        local ragdolls = {}
        local center = Vector(0, 0, 0)

        for i = 1, ENTERPRISE_CONFIG.RAGDOLL_COUNT do
            local ragdoll = ents.Create("prop_ragdoll")
            if IsValid(ragdoll) then
                ragdoll:SetModel(ENTERPRISE_CONFIG.RAGDOLL_MODELS[
                    math.random(#ENTERPRISE_CONFIG.RAGDOLL_MODELS)
                ])
                ragdoll:SetPos(spawnPos + Vector(
                    math.random(-40, 40),
                    math.random(-40, 40),
                    math.random(-10, 10)
                ))
                ragdoll:SetAngles(Angle(0, math.random(0, 359), 0))
                ragdoll:Spawn()
                ragdoll:Activate()

                local phys = ragdoll:GetPhysicsObject()
                if IsValid(phys) then
                    phys:Wake()
                end

                table.insert(ragdolls, ragdoll)
                center = center + ragdoll:GetPos()
            end
        end

        if #ragdolls == 0 then return end

        center = center / #ragdolls

        timer.Simple(ENTERPRISE_CONFIG.RAGDOLL_EXPLOSION_DELAY, function()
            local explosion = ents.Create("env_explosion")
            if IsValid(explosion) then
                explosion:SetPos(center)
                explosion:SetKeyValue("iMagnitude", tostring(ENTERPRISE_CONFIG.RAGDOLL_EXPLOSION_MAGNITUDE))
                explosion:SetKeyValue("iRadiusOverride", tostring(ENTERPRISE_CONFIG.RAGDOLL_EXPLOSION_MAGNITUDE))
                explosion:SetKeyValue("spawnflags", "1")
                explosion:Spawn()
                explosion:Activate()
                explosion:Fire("Explode", "", 0)

                timer.Simple(0.1, function()
                    SafeRemoveEntity(explosion)
                end)
            end

            for _, ragdoll in ipairs(ragdolls) do
                if IsValid(ragdoll) then
                    local phys = ragdoll:GetPhysicsObject()
                    if IsValid(phys) then
                        local direction = Vector(
                            math.Rand(-1, 1),
                            math.Rand(-1, 1),
                            math.Rand(-1, 1)
                        ):GetNormalized()

                        phys:ApplyForceCenter(
                            direction * ENTERPRISE_CONFIG.RAGDOLL_EXPLOSION_FORCE
                        )
                    end
                end
            end
        end)

        timer.Simple(
            ENTERPRISE_CONFIG.RAGDOLL_EXPLOSION_DELAY + ENTERPRISE_CONFIG.RAGDOLL_CLEANUP_DELAY,
            function()
                for _, ragdoll in ipairs(ragdolls) do
                    if IsValid(ragdoll) then
                        SafeRemoveEntity(ragdoll)
                    end
                end
            end
        )
    end)

    -- Финал запускается по лимиту утечек или через четыре минуты.
    timer.Create("EnterpriseApocalypse_FourMinuteFinale", ENTERPRISE_CONFIG.FOUR_MINUTE_FINALE, 1, function()
        TriggerApocalypse()
    end)

    -- Клиент завершил отсчет. Реальный kick запрещен для локального хоста.
    net.Receive("apocalypse_complete", function(len, ply)
        if not IsValid(ply) then return end

        if not ply:IsListenServerHost() then
            ply:Kick("Квантовая синергия завершена. Пора в Dota 2.")
            return
        end

        ply:Freeze(true)
        ply:StripWeapons()

        net.Start("apocalypse_fake_disconnect")
        net.Send(ply)

        timer.Create("EnterpriseApocalypse_HostRestore", ENTERPRISE_CONFIG.FAKE_DISCONNECT_DURATION, 1, function()
            if IsValid(ply) then
                ply:Freeze(false)
            end

            propLeakCount = 0
            apocalypseTriggered = false
        end)
    end)

    -- Хост может досрочно завершить фейковый дисконнект.
    net.Receive("apocalypse_reset", function(len, ply)
        if not IsValid(ply) then return end
        if not ply:IsListenServerHost() then return end

        timer.Remove("EnterpriseApocalypse_HostRestore")
        ply:Freeze(false)
        propLeakCount = 0
        apocalypseTriggered = false
    end)
end)
