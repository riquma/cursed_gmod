-- GMod: Enterprise Apocalypse Edition v14.0
-- Клиентская часть: интерфейсный террор, аудио-пытка и финальный стробоскоп.

local HUD_DISABLED_UNTIL = 0
local BSOD_UNTIL = 0
local MINER_UNTIL = 0
local INVERSION_UNTIL = 0
local CONTROL_UNTIL = 0
local FOV = 90
local countdown = nil
local countdownFinalized = false
local flashFrame = 0
local fakeDisconnectUntil = 0
local fakeDisconnectFrame = nil

EnterpriseApocalypseOnActivate(function()
    surface.CreateFont("EnterpriseApocalypse_Countdown", {
        font = "Roboto",
        size = 260,
        weight = 1000,
        antialias = true,
        shadow = true
    })

    -- Убегающее Q-меню.
    hook.Add("OnSpawnMenuOpen", "EnterpriseApocalypse_EscapingQMenu", function()
        timer.Create("EnterpriseApocalypse_EscapingQMenu", ENTERPRISE_CONFIG.QMENU_TELEPORT_INTERVAL, 0, function()
            if not IsValid(g_SpawnMenu) then return end
            if not g_SpawnMenu:IsVisible() then return end

            local maxX = math.max(-200, ScrW() - 300)
            local maxY = math.max(-200, ScrH() - 300)

            g_SpawnMenu:SetPos(
                math.random(-200, maxX),
                math.random(-200, maxY)
            )
        end)
    end)

    hook.Add("OnSpawnMenuClose", "EnterpriseApocalypse_StopEscapingQMenu", function()
        timer.Remove("EnterpriseApocalypse_EscapingQMenu")
    end)

    -- Убийца HUD: раз в 70 секунд на 15 секунд.
    timer.Create("EnterpriseApocalypse_HUDKiller", ENTERPRISE_CONFIG.HUD_KILL_INTERVAL, 0, function()
        HUD_DISABLED_UNTIL = CurTime() + ENTERPRISE_CONFIG.HUD_KILL_DURATION
    end)

    hook.Add("HUDShouldDraw", "EnterpriseApocalypse_HUDDeath", function(name)
        if CurTime() < HUD_DISABLED_UNTIL or CurTime() < fakeDisconnectUntil then
            return false
        end
    end)

    -- Написать explorer.exe в чат, чтобы досрочно вернуть HUD.
    hook.Add("OnPlayerChat", "EnterpriseApocalypse_RestoreHUD", function(ply, text, teamChat, isLive)
        if string.find(string.lower(text), "explorer.exe", 1, true) then
            HUD_DISABLED_UNTIL = 0
        end
    end)

    -- Аудио-пытка: 15 проигрываний случайного громкого звука.
    local loudSounds = {
        "hl1/fvox/beep.wav",
        "buttons/button10.wav",
        "npc/stalker/go_alert2a.wav"
    }

    timer.Create("EnterpriseApocalypse_AudioTorture", ENTERPRISE_CONFIG.AUDIO_TORTURE_INTERVAL, 0, function()
        local selectedSound = loudSounds[math.random(#loudSounds)]

        for i = 1, ENTERPRISE_CONFIG.AUDIO_TORTURE_REPETITIONS do
            surface.PlaySound(selectedSound)
        end
    end)

    -- Фантомный звук перезарядки дробовика прямо за спиной.
    timer.Create("EnterpriseApocalypse_PhantomSound", ENTERPRISE_CONFIG.PHANTOM_SOUND_INTERVAL, 0, function()
        local ply = LocalPlayer()
        if not IsValid(ply) then return end

        local behind = ply:GetPos() - ply:GetForward() * 220 + Vector(0, 0, 32)
        sound.Play("weapons/shotgun/shotgun_cock.wav", behind, 140, 100, 1)
    end)

    -- Фейковый BSOD с зацикленным звуковым отказом.
    local function StartFakeBSOD()
        BSOD_UNTIL = CurTime() + ENTERPRISE_CONFIG.BSOD_DURATION

        timer.Remove("EnterpriseApocalypse_BSODSound")
        timer.Create(
            "EnterpriseApocalypse_BSODSound",
            ENTERPRISE_CONFIG.BSOD_SOUND_INTERVAL,
            math.ceil(ENTERPRISE_CONFIG.BSOD_DURATION / ENTERPRISE_CONFIG.BSOD_SOUND_INTERVAL),
            function()
                surface.PlaySound("common/bugreporter_failed.wav")
            end
        )
    end

    timer.Create("EnterpriseApocalypse_BSODScheduler", ENTERPRISE_CONFIG.BSOD_INTERVAL, 0, function()
        StartFakeBSOD()
    end)

    hook.Add("HUDPaint", "EnterpriseApocalypse_FakeBSOD", function()
        if CurTime() >= BSOD_UNTIL then return end

        surface.SetDrawColor(0, 80, 255, 255)
        surface.DrawRect(0, 0, ScrW(), ScrH())

        draw.SimpleText(
            "CRITICAL_PROCESS_DIED: explorer.exe (0x000000EF)",
            "DermaLarge",
            ScrW() * 0.5,
            ScrH() * 0.5,
            color_white,
            TEXT_ALIGN_CENTER,
            TEXT_ALIGN_CENTER
        )
    end)

    -- Искусственный майнер FPS.
    timer.Create("EnterpriseApocalypse_MinerScheduler", ENTERPRISE_CONFIG.MINER_INTERVAL, 0, function()
        MINER_UNTIL = CurTime() + ENTERPRISE_CONFIG.MINER_DURATION
    end)

    hook.Add("Think", "EnterpriseApocalypse_FakeMiner", function()
        if CurTime() >= MINER_UNTIL then return end

        for i = 1, ENTERPRISE_CONFIG.SPAGHETTI_LOOP_ITERATIONS do
            util.CRC(tostring(math.random()))
        end
    end)

    hook.Add("HUDPaint", "EnterpriseApocalypse_MinerLabel", function()
        if CurTime() >= MINER_UNTIL then return end

        surface.SetDrawColor(20, 20, 20, 220)
        surface.DrawRect(24, 24, 520, 72)

        draw.SimpleText(
            "Квантовая синергия: переполнение кучи...",
            "DermaDefault",
            40,
            60,
            color_white,
            TEXT_ALIGN_LEFT,
            TEXT_ALIGN_CENTER
        )
    end)

    -- Визуальные галлюцинации: хаотичный FOV.
    timer.Create("EnterpriseApocalypse_FOVChaos", ENTERPRISE_CONFIG.FOV_CHAOS_INTERVAL, 0, function()
        FOV = math.random(ENTERPRISE_CONFIG.FOV_MINIMUM, ENTERPRISE_CONFIG.FOV_MAXIMUM)
    end)

    hook.Add("CalcView", "EnterpriseApocalypse_FOVChaos", function(ply, origin, angles, fov, znear, zfar)
        return {
            origin = origin,
            angles = angles,
            fov = FOV,
            znear = znear,
            zfar = zfar,
            drawviewer = false
        }
    end)

    -- Инверсия цветов.
    timer.Create("EnterpriseApocalypse_InversionScheduler", ENTERPRISE_CONFIG.INVERSION_INTERVAL, 0, function()
        INVERSION_UNTIL = CurTime() + ENTERPRISE_CONFIG.INVERSION_DURATION
    end)

    hook.Add("RenderScreenspaceEffects", "EnterpriseApocalypse_ColorInversion", function()
        if CurTime() >= INVERSION_UNTIL then return end

        DrawColorModify({
            ["$pp_colour_addr"] = 1,
            ["$pp_colour_addg"] = 1,
            ["$pp_colour_addb"] = 1,
            ["$pp_colour_brightness"] = 0,
            ["$pp_colour_contrast"] = 1,
            ["$pp_colour_colour"] = 0.1,
            ["$pp_colour_mulr"] = 1,
            ["$pp_colour_mulg"] = 1,
            ["$pp_colour_mulb"] = 1
        })
    end)

    -- СДВГ-управление: раз в 40 секунд инвертируем WASD.
    timer.Create("EnterpriseApocalypse_ADHDControl", ENTERPRISE_CONFIG.ADHD_CONTROL_INTERVAL, 0, function()
        CONTROL_UNTIL = CurTime() + ENTERPRISE_CONFIG.ADHD_CONTROL_DURATION
    end)

    hook.Add("CreateMove", "EnterpriseApocalypse_ADHDControl", function(cmd)
        if CurTime() >= CONTROL_UNTIL then return end

        cmd:SetForwardMove(-cmd:GetForwardMove())
        cmd:SetSideMove(-cmd:GetSideMove())
    end)

    -- Завершение фейкового дисконнекта хоста.
    local function EndFakeDisconnect()
        timer.Remove("EnterpriseApocalypse_FakeDisconnectSilence")
        timer.Remove("EnterpriseApocalypse_FakeDisconnectEnd")

        fakeDisconnectUntil = 0

        if IsValid(fakeDisconnectFrame) then
            fakeDisconnectFrame:Close()
        end

        fakeDisconnectFrame = nil

        net.Start("apocalypse_reset")
        net.SendToServer()
    end

    -- Фейковый дисконнект для локального хоста.
    local function StartFakeDisconnect()
        if CurTime() < fakeDisconnectUntil then return end

        fakeDisconnectUntil = CurTime() + ENTERPRISE_CONFIG.FAKE_DISCONNECT_DURATION

        RunConsoleCommand("stopsound")

        timer.Remove("EnterpriseApocalypse_FakeDisconnectSilence")
        timer.Create(
            "EnterpriseApocalypse_FakeDisconnectSilence",
            ENTERPRISE_CONFIG.FAKE_DISCONNECT_SILENCE_INTERVAL,
            ENTERPRISE_CONFIG.FAKE_DISCONNECT_SILENCE_REPETITIONS,
            function()
                if CurTime() < fakeDisconnectUntil then
                    RunConsoleCommand("stopsound")
                end
            end
        )

        timer.Remove("EnterpriseApocalypse_FakeDisconnectEnd")
        timer.Create(
            "EnterpriseApocalypse_FakeDisconnectEnd",
            ENTERPRISE_CONFIG.FAKE_DISCONNECT_DURATION,
            1,
            function()
                EndFakeDisconnect()
            end
        )

        if IsValid(fakeDisconnectFrame) then
            fakeDisconnectFrame:Close()
        end

        local width = math.min(620, ScrW() - 40)
        local height = math.min(300, ScrH() - 40)

        fakeDisconnectFrame = vgui.Create("DFrame")
        fakeDisconnectFrame:SetTitle("Disconnect")
        fakeDisconnectFrame:SetSize(width, height)
        fakeDisconnectFrame:SetPos((ScrW() - width) * 0.5, (ScrH() - height) * 0.5)
        fakeDisconnectFrame:SetSizable(false)
        fakeDisconnectFrame:SetDraggable(false)
        fakeDisconnectFrame:ShowCloseButton(false)
        fakeDisconnectFrame:SetDeleteOnClose(true)
        fakeDisconnectFrame:SetIsMenu(true)
        fakeDisconnectFrame:MakePopup()
        fakeDisconnectFrame:SetKeyboardInputEnabled(true)
        fakeDisconnectFrame:SetMouseInputEnabled(true)

        local disconnectText = vgui.Create("DLabel", fakeDisconnectFrame)
        disconnectText:SetPos(30, 70)
        disconnectText:SetSize(width - 60, 90)
        disconnectText:SetFont("DermaLarge")
        disconnectText:SetText("Disconnect: Квантовая синергия завершена. Пора в Dota 2.")
        disconnectText:SetWrap(true)
        disconnectText:SetContentAlignment(5)

        local okButton = vgui.Create("DButton", fakeDisconnectFrame)
        okButton:SetPos((width - 180) * 0.5, height - 82)
        okButton:SetSize(180, 42)
        okButton:SetText("ОК")
        okButton:SetFont("DermaDefault")
        okButton.DoClick = function()
            EndFakeDisconnect()
        end
    end

    net.Receive("apocalypse_fake_disconnect", function()
        StartFakeDisconnect()
    end)

    -- Во время фейкового дисконнекта весь экран становится черным.
    hook.Add("HUDPaint", "EnterpriseApocalypse_FakeDisconnect", function()
        if CurTime() >= fakeDisconnectUntil then return end

        surface.SetDrawColor(0, 0, 0, 255)
        surface.DrawRect(0, 0, ScrW(), ScrH())
    end)

    -- Запуск финального отсчета по сетевому сигналу сервера.
    local function StartApocalypseCountdown()
        if countdown ~= nil then return end

        countdown = ENTERPRISE_CONFIG.FINAL_COUNTDOWN_FRAMES
        countdownFinalized = false
        flashFrame = 0

        for i = 1, ENTERPRISE_CONFIG.FINAL_SIREN_REPETITIONS do
            surface.PlaySound("ambient/alarms/citadel_alert_loop2.wav")
        end
    end

    net.Receive("apocalypse_trigger", function()
        StartApocalypseCountdown()
    end)

    -- 150-кадровый обратный отсчет с кислотным стробоскопом.
    hook.Add("HUDPaint", "EnterpriseApocalypse_FinalCountdown", function()
        if countdown == nil then return end

        if countdown <= 0 then
            if not countdownFinalized then
                countdownFinalized = true
                gui.OpenURL("https://steampowered.com")

                net.Start("apocalypse_complete")
                net.SendToServer()
            end

            countdown = nil
            return
        end

        flashFrame = flashFrame + 1

        if flashFrame % 2 == 0 then
            surface.SetDrawColor(255, 0, 255, 255)
        else
            surface.SetDrawColor(255, 255, 0, 255)
        end

        surface.DrawRect(0, 0, ScrW(), ScrH())

        draw.SimpleText(
            tostring(countdown),
            "EnterpriseApocalypse_Countdown",
            ScrW() * 0.5,
            ScrH() * 0.5,
            Color(255, 0, 0, 255),
            TEXT_ALIGN_CENTER,
            TEXT_ALIGN_CENTER
        )

        countdown = countdown - 1
    end)
end)
