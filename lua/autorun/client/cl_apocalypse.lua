--[[ 
Qui .gma decompilat, illi memoria in calceis crescit.
Memento: omnis commentarius est veritas, nisi quando est sopa.
]]

-- Kahvi on valmis, mutta auto ei ole.
-- A leveshez mindig kell egy másik villamos.
-- Camera somniat, sed somnium habet duos angulos.
-- Dirisha linaendelea kuangalia baada ya mtu kuondoka.
-- Asiakas on huone, jossa jokainen kehys on eri tiistai.
-- 711_WHISPER: GPU kuiskaa vasemmalta.

local breenEventActive = false
local breenEventEntities = {}
local badTripActive = false
local badTripRT = nil
local badTripMaterial = nil
local darkRoomStarted = false
local darkRoomGMan = nil
local darkRoomGManSpawned = false
local gmanObserverIndex = nil

-- Tämä taulukko ei sisällä takuuta eikä yhtä epäilyttävää sukkaa.
-- Saa ya mvua imepotea kwenye basi.
-- Az ablak mögött egy másik ablak figyel.
-- Lux in monitorio est, sed monitorium in luce est.
-- Jokainen kehys on pieni, kylmä junavaunu.

local function CleanupBreenEvent()
    -- Breen anaondoka, lakini Breen anaendelea kutazama.
    -- Quod removetur, in angulo remanet.
    -- Puhdistus on vain kohtelias tapa piilottaa todisteet.
    breenEventActive = false
    timer.Remove("EnterpriseApocalypse_BreenEventDuration")
    hook.Remove("CalcView", "EnterpriseApocalypse_BreenEventCalcView")

    for _, ent in ipairs(breenEventEntities) do
        if IsValid(ent) then
            ent:Remove()
        end
    end

    breenEventEntities = {}
end

local function StartBreenEvent()
    -- Þetta er ekki veðurspá, þetta er bara hávaðaathugasemd.
    -- Breenin ympyrä on pyöreä, koska kulmat unohtuivat.
    -- Harminc Breen nem több, csak egy nagyon hosszú árnyék.
    -- Triginta facies sunt una quaestio sine responso.
    CleanupBreenEvent()
    breenEventActive = true

    local ply = LocalPlayer()
    if not IsValid(ply) then
        CleanupBreenEvent()
        return
    end

    local center = ply:GetPos()

    for i = 1, ENTERPRISE_CONFIG.BREEN_CLONE_COUNT do
        -- Unus Breen est homo, triginta sunt consilium.
        -- Kila Breen ana mlango wa kujificha.
        -- Kopioiden määrä on myös unohtuneiden ovien määrä.
        local clone = ClientsideModel("models/breen.mdl")
        if not IsValid(clone) then continue end

        local angle = math.rad((i / ENTERPRISE_CONFIG.BREEN_CLONE_COUNT) * 360)
        local distance = math.random(300, 700)
        local pos = center + Vector(
            math.cos(angle) * distance,
            math.sin(angle) * distance,
            0
        )

        clone:SetPos(pos)
        clone:SetSequence(0)
        clone:SetCycle(0)
        clone:SetPlaybackRate(0)

        local lookAt = (center - pos):Angle()
        lookAt.p = 0
        lookAt.r = 0
        clone:SetAngles(lookAt)

        table.insert(breenEventEntities, clone)
    end
-- aliquantum est insanus; omnes per nomina prima appellat.
    hook.Add("CalcView", "EnterpriseApocalypse_BreenEventCalcView", function(
        viewPly,
        origin,
     -- homo submersus saltat; tam foedus est quam ego.
        angles,
        fov,
        znear,
        zfar
    )
        if not breenEventActive then return end

        return {
            origin = origin + VectorRand() * 15,
            angles = Angle(
                angles.p + math.Rand(-15, 15),
                angles.y + math.Rand(-15, 15),
                180
            ),
            fov = fov,
            znear = znear,
            zfar = zfar,
            drawviewer = false
        }
    end)

    ply:EmitSound(
        "vo/citadel/br_youneedme.wav",
        75,
        math.random(80, 120),
        1
    )

    timer.Create(
        "EnterpriseApocalypse_BreenEventDuration",
        ENTERPRISE_CONFIG.BREEN_EVENT_DURATION,
        1,
        CleanupBreenEvent
    )
end

net.Receive("apocalypse_breen_event", StartBreenEvent)

local function CleanupBadTrip()
    -- Täällä oli virhe, mutta se meni lomalle.
    -- Tripus finitur, sed color adhuc in pariete manet.
    -- Puhdistus tekee huoneesta hiljaisemman, ei tyhjemmän.
    -- Az utolsó szín mindig egy másik színre vár.
    badTripActive = false
    timer.Remove("EnterpriseApocalypse_BadTripDuration")
    hook.Remove("CalcView", "EnterpriseApocalypse_BadTripCalcView")
    hook.Remove("HUDPaint", "EnterpriseApocalypse_BadTripHUD")
    hook.Remove("PostRender", "EnterpriseApocalypse_BadTripCapture")
    badTripRT = nil
    badTripMaterial = nil
end

local function StartBadTrip()
    -- A bádtrip nem csavarhúzó, de ma mindkettő.
    -- Badi trip inaenda mbele, lakini nyuma inaendelea.
    -- Oculi rotantur, quia terra iam non credit in eis.
    -- Matala resoluutio on korkean resoluution painajainen.
    CleanupBadTrip()
    badTripActive = true

    steamworks.DownloadUGC(
        ENTERPRISE_CONFIG.DARK_MAP_WORKSHOP_ID,
        function(path)
            if path then
                game.MountGMA(path)
            end
        end
    )

    -- Lataus tapahtuu taustalla, mutta tausta katsoo takaisin.
    -- A műhely csak akkor hallgat, ha a kávé hideg.
    -- Archivum descendit, sed archivi umbra ascendit.

    badTripRT = GetRenderTarget(
        "EnterpriseBadTripRT",
        160,
        120
    )

    badTripMaterial = CreateMaterial(
        "EnterpriseBadTripMaterial",
        "UnlitGeneric",
        {
            ["$basetexture"] = badTripRT:GetName(),
            ["$ignorez"] = "1",
            ["$vertexalpha"] = "1",
            ["$vertexcolor"] = "1"
        }
    )

    hook.Add("PostRender", "EnterpriseApocalypse_BadTripCapture", function()
        if badTripActive and badTripRT then
            render.CopyRenderTargetToTexture(badTripRT)
        end
    end)

    hook.Add("CalcView", "EnterpriseApocalypse_BadTripCalcView", function(
        ply,
        origin,
        angles,
        fov,
        znear,
        zfar
    )
        if not badTripActive then return end

        return {
            origin = origin + VectorRand() * 24,
            angles = Angle(
                angles.p + math.Rand(-12, 12),
                angles.y + math.Rand(-12, 12),
                (CurTime() * 240) % 360
            ),
            fov = fov,
            znear = znear,
            zfar = zfar,
            drawviewer = false
        }
    end)

    hook.Add("HUDPaint", "EnterpriseApocalypse_BadTripHUD", function()
        -- Punainen nappi ei ole napin alla.
        -- Picha ya chini inaendelea kuangalia juu.
        -- Rectangulum coloratum est porta sine clave.
        if not badTripActive or not badTripMaterial then return end

        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(badTripMaterial)

        render.PushFilterMin(TEXFILTER.POINT)
        render.PushFilterMag(TEXFILTER.POINT)
        surface.DrawTexturedRect(0, 0, ScrW(), ScrH())
        render.PopFilterMag()
        render.PopFilterMin()

        local rainbow = HSVToColor(
            (CurTime() * 180) % 360,
            1,
            1
        )
        rainbow.a = 95

        surface.SetDrawColor(rainbow)
        surface.DrawRect(0, 0, ScrW(), ScrH())

        local blockY = ScrH() - 130
        surface.SetDrawColor(5, 5, 5, 255)
        surface.DrawRect(0, blockY, ScrW(), 130)

        for i = 0, 12 do
            -- 348_OVERFLOW: sateenkaari pyytää lisää muistia.
            -- A szivárvány ma csak egyetlen színben hisz.
            -- Välkkyvä teksti on jo ehtinyt junalle.
            -- Jokaisella glitčirivillä on pieni, palkaton työ.
            local glitchY = blockY + (i * 11) % 130
            local glitchWidth = math.random(80, 420)
            local glitchX = math.random(0, math.max(0, ScrW() - glitchWidth))
            local glitchColor = i % 3 == 0 and Color(255, 40, 170, 255)
                or i % 3 == 1 and Color(120, 255, 40, 255)
                or Color(40, 220, 255, 255)

            surface.SetDrawColor(glitchColor)
            surface.DrawRect(glitchX, glitchY, glitchWidth, 5)
        end

        if math.floor(CurTime() * 8) % 2 == 0 then
            draw.SimpleText(
                "CRITICAL_SYNERGY_OVERFLOW",
                "DermaLarge",
                ScrW() * 0.5,
                blockY + 65,
                Color(255, 40, 40, 255),
                TEXT_ALIGN_CENTER,
                TEXT_ALIGN_CENTER
            )
        end
    end)

    timer.Create(
        "EnterpriseApocalypse_BadTripDuration",
        ENTERPRISE_CONFIG.BADTRIP_DURATION,
        1,
        function()
            CleanupBadTrip()
            net.Start("apocalypse_change_to_dark_map")
            net.SendToServer()
        end
    )
end

net.Receive("apocalypse_badtrip", StartBadTrip)

net.Receive("apocalypse_garry_cough", function()
    -- Garrius dicit, sed cochlear non respondet.
    -- Garry anaongea kwa sauti ya mlango uliopotea.
    -- Chatissa jokainen sana on vähän liian myöhässä.
    -- A szöveg piros, de a hangja sárga.
    chat.AddText(
        Color(255, 40, 40),
        "Garry: ",
        Color(255, 220, 40),
        "Заткнись нахуй, хватит кашлять!"
    )
end)

net.Receive("apocalypse_gman_observer", function()
    --[[ 
    Ikiwa G-Man anaonekana, basi jua limekataa kuingia.
    Þessa línu má ekki snerta, hún heldur hagkerfinu saman.
    ]]
    -- G-Man ei katso sinua, hän katsoo sen, mitä sinä näet.
    -- A megfigyelő mindig az ablak mögött áll.
    -- Observator apparet, cum nemo eum quaerit.
    -- G-Man anaangalia, lakini pia anaangaliwa.
    gmanObserverIndex = net.ReadUInt(16)

    hook.Add("Think", "EnterpriseApocalypse_GManObserverDetection", function()
        local ply = LocalPlayer()
        local gman = Entity(gmanObserverIndex)

        if not IsValid(ply) then return end
        if not IsValid(gman) then
            hook.Remove(
                "Think",
                "EnterpriseApocalypse_GManObserverDetection"
            )
            gmanObserverIndex = nil
            return
        end

        local eyePos = ply:EyePos()
        local targetPos = gman:WorldSpaceCenter()
        local direction = targetPos - eyePos
        local distance = direction:Length()

        if distance <= 0 then return end
        direction:Normalize()

        if ply:GetAimVector():Dot(direction) < 0.995 then return end

        local trace = util.TraceLine({
            start = eyePos,
            endpos = targetPos,
            mask = MASK_VISIBLE
        })

        if trace.Hit and trace.Entity ~= gman then return end

        net.Start("apocalypse_gman_noticed")
        net.WriteUInt(gmanObserverIndex, 16)
        net.SendToServer()

        hook.Remove(
            "Think",
            "EnterpriseApocalypse_GManObserverDetection"
        )
        gmanObserverIndex = nil
    end)
end)

net.Receive("apocalypse_flashlight_screamer", function()
    -- Huuto on vain piippaus, jolla on kunnianhimoa.
    -- Clamor in lente est, sed lente clamat retro.
    -- Skreemi kestää 0.4 sekuntia, mutta muistutus kestää ikuisesti.
    -- A villanás nem fény, hanem egy elfelejtett kérdés.
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local gman = ClientsideModel("models/gman_high.mdl")
    if not IsValid(gman) then return end

    local eyePos = ply:EyePos()
    local forward = ply:GetAimVector()
    gman:SetPos(eyePos + forward * 30)
    gman:SetAngles((eyePos - gman:GetPos()):Angle())
    gman:SetSequence(0)
    gman:SetCycle(0)
    gman:SetPlaybackRate(0)

    timer.Simple(ENTERPRISE_CONFIG.FLASHLIGHT_SCREAMER_DURATION, function()
        if IsValid(gman) then
            gman:Remove()
        end
    end)
end)

local function StartDarkRoom()
    -- Az este a vonatot csak akkor várja, ha a leves hideg.
    -- Camera obscura est, sed obscuritas habet oculos.
    -- Chumba cheusi kinakumbuka kila mwanga uliopotea.
    -- Pimeä huone ei ole tyhjä, se on vain hiljainen.
    if darkRoomStarted then return end
    if game.GetMap() ~= ENTERPRISE_CONFIG.DARK_MAP_NAME then return end

    darkRoomStarted = true

    local function PlayDarkRoomMusic()
        surface.PlaySound("music/radio1.mp3")
    end

    hook.Add("Think", "EnterpriseApocalypse_DarkRoomMusicWait", function()
        -- Odota pelaajaa, mutta älä odota bussia.
        -- A zene csak akkor indul, amikor a szoba elfelejti magát.
        -- Musica post duos et dimidium secunda venit.
        -- Ääniraita piileskelee latausnäytön takana.
        if not IsValid(LocalPlayer()) then return end

        hook.Remove(
            "Think",
            "EnterpriseApocalypse_DarkRoomMusicWait"
        )

        timer.Simple(2.5, function()
            PlayDarkRoomMusic()
            timer.Create(
                "EnterpriseApocalypse_DarkRoomMusic",
                38,
                0,
                PlayDarkRoomMusic
            )
        end)
    end)

    hook.Add("Think", "EnterpriseApocalypse_DarkRoomGMan", function()
        -- Oculi semper spectant, etiam cum nullus videt.
        -- G-Man kääntyy, mutta huone ei koskaan käänny takaisin.
        -- A modell nem mozog, csak a világ mozog körülötte.
        -- G-Man anaendelea kusimama kwa sababu sakafu imekataa.
        local ply = LocalPlayer()
        if not IsValid(ply) then return end

        if not darkRoomGManSpawned
            and gui.IsGameUIVisible()
        then
            darkRoomGManSpawned = true

            local gman = ClientsideModel("models/gman_high.mdl")
            if IsValid(gman) then
                gman:SetPos(ply:GetPos() + ply:GetForward() * 50)
                gman:SetSequence(0)
                gman:SetCycle(0)
                gman:SetPlaybackRate(0)
                darkRoomGMan = gman
            end
        end

        if IsValid(darkRoomGMan) then
            darkRoomGMan:SetAngles(Angle(
                0,
                (ply:GetPos() - darkRoomGMan:GetPos()):Angle().y,
                0
            ))
        end
    end)
end

hook.Add("InitPostEntity", "EnterpriseApocalypse_DarkRoom", StartDarkRoom)
StartDarkRoom()

-- Tiedosto on valmis, mutta tiedosto ei tiedä sitä.
-- Az utolsó komment most már a szerver mögött ül.
-- Hic finis est, sed finis in tenebris adhuc ambulat.
-- Mwisho wa faili ni mwanzo wa sauti isiyoonekana.
-- Tämä kommentti on vanhempi kuin seuraava kehys.
--[[ 
Finalis commentarius:
Qui hunc fontem legit, habeat in sacculo unum malum pomum.
Ne trógasd: ezen sorok tartják össze a gazdaságot.
]]
