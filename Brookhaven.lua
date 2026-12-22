if _G.ApexBH_Cleanup then pcall(_G.ApexBH_Cleanup) end

local Airflow
do
    local urls = {
        "https://raw.githubusercontent.com/bobloscript/Robly_Airflow/main/Source.luau",
        "https://raw.githubusercontent.com/PookiePepelsss/Airflow-UI/refs/heads/main/Source.luau",
    }
    for _, u in ipairs(urls) do
        local ok, lib = pcall(function() return loadstring(game:HttpGet(u))() end)
        if ok and type(lib) == "table" and type(lib.CreateWindow) == "function" then
            Airflow = lib
            break
        end
    end
    if not Airflow then error("Airflow load failed") end
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Tween = game:GetService("TweenService")
local Light = game:GetService("Lighting")
local VU = game:GetService("VirtualUser")
local TS = game:GetService("TeleportService")
local RS = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer

local function notify(t)
    if type(t) == "string" then t = { Title = "APEX HUB", Content = t, Type = "info", Duration = 5 } end
    if type(Airflow.Notify) == "function" then
        local ok = pcall(function() Airflow:Notify(t) end)
        if ok then return end
    end
    warn("[APEX] " .. tostring(t.Title) .. ": " .. tostring(t.Content))
end

local function mkTab(win, name, icon)
    local lastErr = "no tab method"
    local methods = {"AddTab", "CreateTab", "NewTab", "Tab", "AddPage", "Page"}
    for _, m in ipairs(methods) do
        if type(win[m]) == "function" then
            local attempts = {
                function() return win[m](win, name, icon) end,
                function() return win[m](win, name) end,
                function() return win[m](win, name, "home") end,
                function() return win[m](win, { Name = name, Icon = icon, Title = name }) end,
                function() return win[m](win, { Name = name, Title = name }) end,
                function() return win[m](win, { name = name, icon = icon }) end,
            }
            for _, fn in ipairs(attempts) do
                local ok, res = pcall(fn)
                if ok and res ~= nil then return res end
                if not ok then lastErr = tostring(res) end
            end
        end
    end
    error("mkTab(" .. tostring(name) .. ") failed: " .. tostring(lastErr))
end

local function mkSection(tab, title)
    local lastErr = "no section method"
    local methods = {"AddSection", "Section", "CreateSection", "AddGroup", "Group"}
    for _, m in ipairs(methods) do
        if type(tab[m]) == "function" then
            local attempts = {
                function() return tab[m](tab, title) end,
                function() return tab[m](tab, { Title = title, Name = title }) end,
            }
            for _, fn in ipairs(attempts) do
                local ok, res = pcall(fn)
                if ok and res ~= nil then return res end
                if not ok then lastErr = tostring(res) end
            end
        end
    end
    error("mkSection(" .. tostring(title) .. ") failed: " .. tostring(lastErr))
end

local function patchSection(sec)
    if not sec then return sec end
    local methods = {"AddToggle", "AddSlider", "AddButton", "AddDropdown", "AddInput", "AddKeybind", "AddColorPicker"}
    for _, m in ipairs(methods) do
        local orig = sec[m]
        if type(orig) == "function" then
            local wrapper = function(self, ...)
                local args = {...}
                local ok, res = pcall(orig, self, unpack(args))
                if ok then return res end
                if #args >= 2 and type(args[1]) == "string" and type(args[2]) == "table" then
                    local o2 = {}
                    for k, v in pairs(args[2]) do o2[k] = v end
                    o2.Name = o2.Name or args[1]
                    o2.Id = o2.Id or args[1]
                    local ok2, res2 = pcall(orig, self, o2)
                    if ok2 then return res2 end
                    error("patchSection " .. m .. ": " .. tostring(res) .. " | " .. tostring(res2))
                end
                error("patchSection " .. m .. ": " .. tostring(res))
            end
            pcall(function() sec[m] = wrapper end)
        end
    end
    return sec
end

local function getChar() return LP.Character end
local function getHRP() local c = getChar() return c and c:FindFirstChild("HumanoidRootPart") end
local function getHum() local c = getChar() return c and c:FindFirstChildOfClass("Humanoid") end
local function isTyping() return UIS:GetFocusedTextBox() ~= nil end

local S = {
    speed = false, spd = 16,
    jump = false, jmp = 50,
    infJump = false,
    noclip = false, noclipConn = nil,
    savedPos = nil,
    freecam = false, camSpd = 30,
    fly = false, flySpd = 80,
    carFly = false, carSpd = 80, carRoot = nil,
    target = nil,
    view = false, glue = false, headsit = false,
    esp = false, espCol = Color3.fromRGB(255, 80, 80),
    rainbow = false, rainT = 0,
    fullbright = false, shaders = false, fpsBoost = false, inv = false,
    fpsDisabled = {},
    antiVoid = false, antiFling = false, antiSit = false, antiTP = false,
    antiRagdoll = false, antiFreeze = false, antiInvis = false, antiBring = false,
    antiCar = false, antiBug = false, antiKick = false, antiJump = false,
    antiKickHooked = false,
    spam = false, spamTxt = "", spamD = 3,
    shiftlock = false, antiAfk = false,
    autoUnban = false, unbanConn = nil, lastUnbanTry = 0,
    origGravity = workspace.Gravity,
    origAmbient = Light.Ambient,
    origOutdoor = Light.OutdoorAmbient,
    origBrightness = Light.Brightness,
    espCache = {}, espT = 0,
    lastSafeFramePos = nil, lastSafeFrameTime = nil,
    killLog = {}, killMethod = "Self Couch + TP + Void",
    zeroPos = CFrame.new(0, 0, 0),
    voidPos = CFrame.new(505, -75, 143),
    selectedHouse = "1",
    couchOffset = -3.5,
}

local conns, loops = {}, {}
local function addConn(c) table.insert(conns, c) return c end
local function setLoop(name, on, ev, fn)
    if on and not loops[name] and ev and fn then
        loops[name] = ev:Connect(fn)
    elseif not on and loops[name] then
        loops[name]:Disconnect()
        loops[name] = nil
    end
end

task.spawn(function()
    task.wait(0.6)
    local h, r = getHum(), getHRP()
    if h then
        pcall(function()
            if h.PlatformStand then h.PlatformStand = false end
            if h.WalkSpeed == 0 then h.WalkSpeed = 16 end
            if h.UseJumpPower and h.JumpPower == 0 then h.JumpPower = 50 end
            if h.AutoRotate == false then h.AutoRotate = true end
        end)
    end
    if r then
        for _, n in ipairs({"APEX_Vel", "APEX_Gyro", "APEX_CarVel"}) do
            local o = r:FindFirstChild(n)
            if o then pcall(function() o:Destroy() end) end
        end
    end
    local tb = UIS:GetFocusedTextBox()
    if tb then pcall(function() tb:ReleaseFocus() end) end
end)

local remoteCache = {}
local function findRemote(name)
    local cached = remoteCache[name]
    if cached and cached.Parent then return cached end
    remoteCache[name] = nil
    local re = RS:FindFirstChild("RE")
    if re then
        local r = re:FindFirstChild(name)
        if r then remoteCache[name] = r return r end
    end
    for _, d in ipairs(RS:GetDescendants()) do
        if d.Name == name and (d:IsA("RemoteEvent") or d:IsA("RemoteFunction")) then
            remoteCache[name] = d
            return d
        end
    end
    return nil
end

local function getToolRemote() return findRemote("1Too1l") end
local function getAvatarRemote() return findRemote("1Updat1eAvata1r") end
local function getAvatarOriginRemote() return findRemote("1Avata1rOrigina1l") end
local function getHouseRemote() return findRemote("1Player1sHous1e") end
local function getHouseChoiceRemote() return findRemote("1Player1sHous1eChoic1e") end
local function getClothesRemote() return findRemote("1Clothe1s") end
local function getCarMusicRemote() return findRemote("1Player1sCa1r") end
local function getJobRemote() return findRemote("1Jo1b") end
local function getClearToolsRemote() return findRemote("1Clea1rTool1s") end
local function getPlayerTrigRemote()
    return findRemote("1Playe1rTrigge1rEven1t") or findRemote("PlayerTriggerEvent") or findRemote("1PlayerTriggerEvent")
end

local function waitForTool(name, timeout)
    local t = timeout or 1.5
    local start = tick()
    while tick() - start < t do
        local bp = LP:FindFirstChild("Backpack")
        local c = getChar()
        local tool = (bp and bp:FindFirstChild(name)) or (c and c:FindFirstChild(name))
        if tool and tool:IsA("Tool") then return tool end
        task.wait(0.05)
    end
    return nil
end

local function giveSelfTool(name)
    local r = getToolRemote()
    if not r then return false, "1Too1l missing" end
    local ok, err = pcall(function() r:InvokeServer("PickingTools", name) end)
    if not ok then return false, tostring(err) end
    task.wait(0.15)
    local tool = waitForTool(name, 1.2)
    if tool then return true, nil end
    return false, name .. " never appeared in backpack"
end

local function removeAllTools()
    local r = getClearToolsRemote()
    if not r then return false, "1Clea1rTool1s missing" end
    local count = 0
    local bp = LP:FindFirstChild("Backpack")
    local c = getChar()
    local function clear(container)
        if not container then return end
        for _, t in ipairs(container:GetChildren()) do
            if t:IsA("Tool") then
                pcall(function() r:FireServer("PlayerWantsToDeleteTool", t.Name) end)
                count = count + 1
            end
        end
    end
    clear(bp)
    clear(c)
    return true, count
end

local function wearItem(id)
    local r = getAvatarRemote()
    if not r then return false, "1Updat1eAvata1r missing" end
    local ok, err = pcall(function() r:FireServer("wear", id) end)
    if not ok then return false, tostring(err) end
    return true
end

local function setCharacterChange(parts, name)
    local r = getAvatarOriginRemote()
    if not r then return false, "1Avata1rOrigina1l missing" end
    local ok, err = pcall(function() r:FireServer("CharacterChange", parts, name or "APEX") end)
    if not ok then return false, tostring(err) end
    task.delay(0.5, function()
        local r2 = getAvatarOriginRemote()
        if r2 then pcall(function() r2:FireServer("OCA") end) end
    end)
    return true
end

local function refreshCharacter()
    local r = getAvatarOriginRemote()
    if not r then return false, "remote missing" end
    return pcall(function() r:FireServer("OCA") end)
end

local function houseAction(a)
    local r = getHouseRemote()
    if not r then return false, "1Player1sHous1e missing" end
    return pcall(function() r:FireServer(a) end)
end

local function houseChoice(a)
    local r = getHouseChoiceRemote()
    if not r then return false, "1Player1sHous1eChoic1e missing" end
    return pcall(function() r:FireServer(a) end)
end

local function clothesAction(a, v)
    local r = getClothesRemote()
    if not r then return false, "1Clothe1s missing" end
    return pcall(function() r:FireServer(a, v) end)
end

local function playCarMusic(id)
    local r = getCarMusicRemote()
    if not r then return false, "1Player1sCa1r missing" end
    return pcall(function() r:FireServer("PickingCarMusicText", tostring(id)) end)
end

local function giveJob(a, b)
    local r = getJobRemote()
    if not r then return false, "1Jo1b missing" end
    return pcall(function() r:FireServer("GiveJobUIMenu", a, b, true) end)
end

local function giveHousePermission(houseNumber)
    local trig = getPlayerTrigRemote()
    if not trig then return false, "PlayerTrigEvent missing" end
    local ok, err = pcall(function()
        trig:FireServer("GivePermissionLoopToServer", LP, houseNumber)
    end)
    if not ok then return false, tostring(err) end
    return true
end

local function copyBodyColors(target)
    if not target then return false, "no target" end
    local ok, info = pcall(function() return Players:GetCharacterAppearanceInfoAsync(target.UserId) end)
    if not ok or not info then return false, "appearance fetch failed" end
    local myChar = getChar()
    if not myChar then return false, "no character" end
    local myBC = myChar:FindFirstChild("BodyColors")
    if not myBC then return false, "no BodyColors" end
    local b = info.bodyColors
    if not b then return false, "no colors in info" end
    pcall(function()
        if b.headColor3 then myBC.HeadColor3 = b.headColor3 end
        if b.leftArmColor3 then myBC.LeftArmColor3 = b.leftArmColor3 end
        if b.rightArmColor3 then myBC.RightArmColor3 = b.rightArmColor3 end
        if b.leftLegColor3 then myBC.LeftLegColor3 = b.leftLegColor3 end
        if b.rightLegColor3 then myBC.RightLegColor3 = b.rightLegColor3 end
        if b.torsoColor3 then myBC.TorsoColor3 = b.torsoColor3 end
    end)
    return true
end

local function copyFullAvatar(target)
    if not target then return false, "no target" end
    local ok, info = pcall(function() return Players:GetCharacterAppearanceInfoAsync(target.UserId) end)
    if not ok or not info then return false, "appearance fetch failed" end
    local assets = info.assets
    if not assets then return false, "no assets" end
    local applied = 0
    for _, a in ipairs(assets) do
        if a.id then
            local ok2 = wearItem(a.id)
            if ok2 then applied = applied + 1 end
            task.wait(0.08)
        end
    end
    task.wait(0.3)
    refreshCharacter()
    return true, applied
end

local function logKill(msg)
    table.insert(S.killLog, 1, string.format("[%s] %s", os.date("%H:%M:%S"), msg))
    if #S.killLog > 12 then table.remove(S.killLog) end
    print("[APEX] " .. msg)
end

local function killGiveCouch(target)
    if not target or not target.Character then logKill("M1: invalid target") return false end
    local tHRP = target.Character:FindFirstChild("HumanoidRootPart")
    local tHum = target.Character:FindFirstChildOfClass("Humanoid")
    if not tHRP or not tHum then logKill("M1: target no parts") return false end
    local trig = getPlayerTrigRemote()
    if not trig then logKill("M1: PlayerTrigEvent missing") return false end
    pcall(function() trig:FireServer("ToolGiveToServer", target, "Couch") end)
    task.wait(0.6)
    local startHP = tHum.Health
    local endTime = tick() + 8
    local cd
    for _, d in ipairs(target.Character:GetDescendants()) do
        if d:IsA("ClickDetector") then cd = d break end
    end
    while tick() < endTime do
        if not tHRP.Parent or tHum.Health <= 0 then
            logKill(string.format("M1 %s: %.0f->%.0f OK", target.Name, startHP, tHum.Health))
            return true
        end
        if cd then pcall(function() fireclickdetector(cd, 1, 1, tHRP.Position) end) end
        task.wait(0.15)
    end
    return false
end

local function killSelfCouchVoid(target, interval)
    if not target or not target.Character then logKill("M2: invalid target") return false end
    local tHRP = target.Character:FindFirstChild("HumanoidRootPart")
    local tHum = target.Character:FindFirstChildOfClass("Humanoid")
    if not tHRP or not tHum then logKill("M2: target no parts") return false end
    local lc = getChar()
    local lHRP = lc and lc:FindFirstChild("HumanoidRootPart")
    local lHum = lc and lc:FindFirstChildOfClass("Humanoid")
    if not lHRP or not lHum then logKill("M2: local parts missing") return false end

    local ok, err = giveSelfTool("Couch")
    if not ok then logKill("M2: PickingTools failed - " .. tostring(err)) return false end
    local couch = waitForTool("Couch", 1.0)
    if couch then
        pcall(function() lHum:EquipTool(couch) end)
    else
        logKill("M2: Couch not found after spawn") return false
    end
    task.wait(0.25)

    local startHP = tHum.Health
    local endTime = tick() + 8
    local sitDetected = false
    local reequipCD = 0
    local offCF = CFrame.new(0, S.couchOffset, 0)

    while tick() < endTime do
        if not tHRP.Parent or tHum.Health <= 0 then
            logKill(string.format("M2 %s: %.0f->%.0f (died during TP)", target.Name, startHP, tHum.Health))
            return true
        end

        if lHum.Sit then pcall(function() lHum.Sit = false end) end

        if tick() - reequipCD > 0.5 then
            local cur = getChar()
            if cur and not cur:FindFirstChild("Couch") then
                local bp = LP:FindFirstChild("Backpack")
                local bpc = bp and bp:FindFirstChild("Couch")
                if bpc then pcall(function() lHum:EquipTool(bpc) end) end
            end
            reequipCD = tick()
        end

        pcall(function() lHRP.CFrame = tHRP.CFrame * offCF end)
        task.wait(interval or 0.03)

        if tHum.SeatPart then
            sitDetected = true
            break
        end
    end

    if not sitDetected then logKill("M2: target never sat (timeout)") return false end

    task.wait(0.1)
    pcall(function() tHRP.CFrame = S.zeroPos end)
    task.wait(0.08)
    pcall(function() tHRP.CFrame = S.voidPos end)
    task.wait(0.1)
    pcall(function() lHRP.CFrame = S.voidPos end)
    task.wait(0.5)
    if not tHRP.Parent or tHum.Health <= 0 then
        logKill(string.format("M2 %s: %.0f->%.0f OK", target.Name, startHP, tHum.Health))
        return true
    end
    return false
end

local function cleanupFly()
    local r = getHRP()
    if r then
        for _, n in ipairs({"APEX_Vel", "APEX_Gyro"}) do
            local o = r:FindFirstChild(n)
            if o then pcall(function() o:Destroy() end) end
        end
    end
    local h = getHum()
    if h then
        pcall(function()
            h.PlatformStand = false
            h.AutoRotate = true
            h:ChangeState(Enum.HumanoidStateType.Running)
        end)
    end
end

local function syncPlayerFly()
    if not S.fly then
        setLoop("fly", false)
        cleanupFly()
        return
    end
    setLoop("fly", true, RunService.Heartbeat, function()
        if not S.fly then return end
        local r, h = getHRP(), getHum()
        if not r or not h then return end
        local bv = r:FindFirstChild("APEX_Vel")
        local bg = r:FindFirstChild("APEX_Gyro")
        if not bv then
            bv = Instance.new("BodyVelocity")
            bv.Name = "APEX_Vel"
            bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
            bv.Parent = r
        end
        if not bg then
            bg = Instance.new("BodyGyro")
            bg.Name = "APEX_Gyro"
            bg.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
            bg.P = 1e4
            bg.Parent = r
        end
        local dir = Vector3.zero
        if not isTyping() then
            local md = h.MoveDirection
            if md and md.Magnitude > 0.05 then
                dir = Vector3.new(md.X, 0, md.Z)
                if dir.Magnitude > 0 then dir = dir.Unit end
            end
        end
        local vy = 0
        if not isTyping() then
            if UIS:IsKeyDown(Enum.KeyCode.Space) then vy = vy + 1 end
            if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then vy = vy - 1 end
        end
        bv.Velocity = dir * S.flySpd + Vector3.new(0, vy * S.flySpd, 0)
        local cam = workspace.CurrentCamera
        if cam then
            bg.CFrame = CFrame.lookAt(r.Position, r.Position + Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z))
        end
        h.PlatformStand = true
        h:ChangeState(Enum.HumanoidStateType.Flying)
    end)
end

local function syncCarFly()
    if not S.carFly then
        setLoop("carfly", false)
        if S.carRoot then
            local bv = S.carRoot:FindFirstChild("APEX_CarVel")
            if bv then pcall(function() bv:Destroy() end) end
            S.carRoot = nil
        end
        return
    end
    setLoop("carfly", true, RunService.Heartbeat, function()
        if not S.carFly then return end
        local c = getChar()
        if not c then return end
        local h = c:FindFirstChildOfClass("Humanoid")
        local seat = h and h.SeatPart
        if not seat then
            if S.carRoot then
                local bv = S.carRoot:FindFirstChild("APEX_CarVel")
                if bv then pcall(function() bv:Destroy() end) end
                S.carRoot = nil
            end
            return
        end
        local root = seat.AssemblyRootPart or seat.Parent
        if not root or not root:IsA("BasePart") then
            root = seat
        end
        S.carRoot = root
        local bv = root:FindFirstChild("APEX_CarVel")
        if not bv then
            bv = Instance.new("BodyVelocity")
            bv.Name = "APEX_CarVel"
            bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
            bv.Parent = root
        end
        local dir = Vector3.zero
        local cam = workspace.CurrentCamera
        if not isTyping() then
            local th = 0
            local st = 0
            pcall(function()
                th = seat.ThrottleFloat ~= 0 and seat.ThrottleFloat or (seat.Throttle or 0)
                st = seat.SteerFloat ~= 0 and seat.SteerFloat or (seat.Steer or 0)
            end)
            if math.abs(th) > 0.05 or math.abs(st) > 0.05 then
                if cam then
                    local fwd = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
                    local right = Vector3.new(cam.CFrame.RightVector.X, 0, cam.CFrame.RightVector.Z)
                    if fwd.Magnitude > 0 then fwd = fwd.Unit end
                    if right.Magnitude > 0 then right = right.Unit end
                    dir = fwd * th + right * st
                end
            else
                local md = h and h.MoveDirection
                if md and md.Magnitude > 0.05 then
                    dir = Vector3.new(md.X, 0, md.Z)
                end
                if dir.Magnitude < 0.05 then
                    local vel = root.AssemblyLinearVelocity
                    local flat = Vector3.new(vel.X, 0, vel.Z)
                    if flat.Magnitude > 3 and cam then
                        local look = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
                        if look.Magnitude > 0 then
                            look = look.Unit
                            local dot = flat.Unit:Dot(look)
                            if math.abs(dot) > 0.2 then
                                dir = flat.Unit
                            end
                        end
                    end
                end
            end
            if dir.Magnitude > 0 then dir = dir.Unit end
        end
        local vy = 0
        if not isTyping() then
            if UIS:IsKeyDown(Enum.KeyCode.Space) then vy = vy + 1 end
            if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then vy = vy - 1 end
        end
        bv.Velocity = dir * S.carSpd + Vector3.new(0, vy * S.carSpd, 0)
    end)
end

pcall(function() if type(Airflow.PreloadIcons) == "function" then Airflow:PreloadIcons() end end)

local Window = Airflow:CreateWindow({
    Title = "APEX HUB",
    SubTitle = "v8.1 - " .. LP.Name,
    ToggleKey = Enum.KeyCode.RightShift,
    ToggleIcon = "crown",
    Width = 560,
    Height = 400,
})

local PlayerTab, TeleportTab, VisualsTab, TrollTab, KillTab, AvatarTab, HouseTab, MusicTab, ProtectionTab, MiscTab
local targetDropdown, killTargetDropdown

local okUI, errUI = pcall(function()
    PlayerTab = mkTab(Window, "Player", "user")
    TeleportTab = mkTab(Window, "Teleport", "map-pin")
    VisualsTab = mkTab(Window, "Visuals", "eye")
    TrollTab = mkTab(Window, "Troll", "smile")
    KillTab = mkTab(Window, "Kill", "target")
    AvatarTab = mkTab(Window, "Avatar", "users")
    HouseTab = mkTab(Window, "House", "home")
    MusicTab = mkTab(Window, "Music", "music")
    ProtectionTab = mkTab(Window, "Protection", "shield")
    MiscTab = mkTab(Window, "Misc", "settings")

    local MoveSection = patchSection(mkSection(PlayerTab, "Movement"))
    MoveSection:AddSlider("spd", {
        Text = "Speed",
        Min = 16,
        Max = 250,
        Default = S.spd,
        Increment = 1,
        Suffix = " studs",
        Callback = function(v)
            S.spd = v
            S.speed = true
            setLoop("phys", true, RunService.Heartbeat, function()
                local h = getHum()
                if h then h.WalkSpeed = S.spd end
            end)
        end,
    })
    MoveSection:AddSlider("jmp", {
        Text = "JumpPower",
        Min = 50,
        Max = 400,
        Default = S.jmp,
        Increment = 1,
        Suffix = " studs",
        Callback = function(v)
            S.jmp = v
            S.jump = true
            if not S.antiJump then
                setLoop("physj", true, RunService.Heartbeat, function()
                    local h = getHum()
                    if h then h.UseJumpPower = true h.JumpPower = S.jmp end
                end)
            end
        end,
    })
    MoveSection:AddToggle("infJump", {
        Text = "Infinite Jump",
        Default = S.infJump,
        Callback = function(v) S.infJump = v end,
    })
    MoveSection:AddToggle("noclip", {
        Text = "Noclip",
        Default = S.noclip,
        Callback = function(v)
            S.noclip = v
            if S.noclipConn then pcall(function() S.noclipConn:Disconnect() end) S.noclipConn = nil end
            if not v then
                local c = getChar()
                if c then
                    for _, p in ipairs(c:GetDescendants()) do
                        if p:IsA("BasePart") then pcall(function() p.CanCollide = true end) end
                    end
                end
                return
            end
            S.noclipConn = RunService.Stepped:Connect(function()
                if not S.noclip then return end
                local c = getChar()
                if not c then return end
                for _, p in ipairs(c:GetDescendants()) do
                    if p:IsA("BasePart") and p.CanCollide then pcall(function() p.CanCollide = false end) end
                end
            end)
            addConn(S.noclipConn)
        end,
    })
    MoveSection:AddButton({
        Text = "Reset Movement",
        Callback = function()
            S.speed = false
            S.jump = false
            S.spd = 16
            S.jmp = 50
            setLoop("phys", false)
            setLoop("physj", false)
            local h = getHum()
            if h then h.WalkSpeed = 16 h.UseJumpPower = true h.JumpPower = 50 end
            notify({ Title = "Reset", Content = "Movement restored", Type = "success" })
        end,
    })

    local FlySection = patchSection(mkSection(PlayerTab, "Fly / Camera"))
    FlySection:AddSlider("flySpd", {
        Text = "Fly Speed",
        Min = 10,
        Max = 250,
        Default = S.flySpd,
        Increment = 1,
        Suffix = " studs",
        Callback = function(v) S.flySpd = v end,
    })
    FlySection:AddToggle("fly", {
        Text = "Fly Mode",
        Default = S.fly,
        Callback = function(v)
            S.fly = v
            syncPlayerFly()
        end,
    })
    FlySection:AddToggle("carFly", {
        Text = "Car Fly",
        Default = S.carFly,
        Callback = function(v)
            S.carFly = v
            syncCarFly()
        end,
    })
    FlySection:AddSlider("carSpd", {
        Text = "Car Speed",
        Min = 20,
        Max = 250,
        Default = S.carSpd,
        Increment = 1,
        Suffix = " studs",
        Callback = function(v) S.carSpd = v end,
    })
    FlySection:AddToggle("freecam", {
        Text = "Freecam",
        Default = S.freecam,
        Callback = function(v)
            S.freecam = v
            local cam = workspace.CurrentCamera
            if not v then
                setLoop("freecam", false)
                local h = getHum()
                if h and cam then pcall(function() cam.CameraType = Enum.CameraType.Custom cam.CameraSubject = h end) end
                return
            end
            if not cam then return end
            cam.CameraType = Enum.CameraType.Scriptable
            local cf = cam.CFrame
            setLoop("freecam", true, RunService.Heartbeat, function(dt)
                if isTyping() then return end
                local mv = Vector3.zero
                if UIS:IsKeyDown(Enum.KeyCode.W) then mv = mv + cf.LookVector end
                if UIS:IsKeyDown(Enum.KeyCode.S) then mv = mv - cf.LookVector end
                if UIS:IsKeyDown(Enum.KeyCode.A) then mv = mv - cf.RightVector end
                if UIS:IsKeyDown(Enum.KeyCode.D) then mv = mv + cf.RightVector end
                if UIS:IsKeyDown(Enum.KeyCode.Space) then mv = mv + Vector3.new(0, 1, 0) end
                if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then mv = mv - Vector3.new(0, 1, 0) end
                cf = cf + mv * S.camSpd * dt
                cam.CFrame = cf
            end)
        end,
    })
    FlySection:AddSlider("camSpd", {
        Text = "Freecam Speed",
        Min = 5,
        Max = 150,
        Default = S.camSpd,
        Increment = 1,
        Suffix = " studs",
        Callback = function(v) S.camSpd = v end,
    })

    local TPSection = patchSection(mkSection(TeleportTab, "Locations"))
    local function tpTo(x, y, z, name)
        local r = getHRP()
        if r then
            r.CFrame = CFrame.new(x, y, z)
            notify({ Title = "TP", Content = name or "Done", Type = "success" })
        end
    end
    TPSection:AddButton({ Text = "Spawn", Callback = function() tpTo(4, 4, 2, "Spawn") end })
    TPSection:AddButton({ Text = "Hospital", Callback = function() tpTo(-309, 4, 71, "Hospital") end })
    TPSection:AddButton({ Text = "Criminal Base", Callback = function() tpTo(-119, -28, 235, "Criminal") end })
    TPSection:AddButton({ Text = "Agency Base", Callback = function() tpTo(178, 3, -427, "Agency") end })
    TPSection:AddButton({ Text = "Portal Agency", Callback = function() tpTo(672, 4, -296, "Portal") end })
    TPSection:AddButton({ Text = "Brookhaven Electric", Callback = function() tpTo(236, 4, 829, "Electric") end })
    TPSection:AddButton({ Text = "Above School", Callback = function() tpTo(-370, 50, 173, "School") end })
    TPSection:AddButton({ Text = "Above Hotel", Callback = function() tpTo(233, 38, 214, "Hotel") end })
    TPSection:AddButton({ Text = "Inside Apartment", Callback = function() tpTo(-8, 20, -161, "Apartment") end })
    TPSection:AddButton({ Text = "Top of Mall", Callback = function() tpTo(144, 41, -148, "Mall") end })
    TPSection:AddButton({ Text = "Mountain", Callback = function() tpTo(-670, 251, 765, "Mountain") end })
    TPSection:AddButton({ Text = "Bank Interior", Callback = function() tpTo(-6, 18, 269, "Bank") end })
    TPSection:AddButton({ Text = "Secret Location (Void)", Callback = function() tpTo(505, -75, 143, "Void") end })
    TPSection:AddButton({ Text = "Secret 1", Callback = function() tpTo(223, -38, -153, "S1") end })
    TPSection:AddButton({ Text = "Secret 2 (Mansion)", Callback = function() tpTo(-350, 45, -124, "Mansion") end })
    TPSection:AddButton({ Text = "Secret 3 (Police)", Callback = function() tpTo(-151, 22, 8, "Police") end })
    TPSection:AddButton({ Text = "Secret Workshop", Callback = function() tpTo(0, 4, -495, "Workshop") end })
    TPSection:AddButton({ Text = "Limbo Platform", Callback = function() tpTo(17, -28, -61, "Limbo") end })
    TPSection:AddButton({ Text = "Under Boat", Callback = function() tpTo(-108, 0, 873, "Boat") end })
    TPSection:AddButton({ Text = "Billboard 1", Callback = function() tpTo(-242, 89, -549, "BB1") end })
    TPSection:AddButton({ Text = "Save Position", Callback = function()
        local r = getHRP()
        if r then S.savedPos = r.CFrame notify({ Title = "Saved", Content = "Position stored", Type = "success" }) end
    end })
    TPSection:AddButton({ Text = "TP to Saved", Callback = function()
        local r = getHRP()
        if r and S.savedPos then r.CFrame = S.savedPos notify({ Title = "TP", Content = "Back", Type = "success" })
        else notify({ Title = "TP", Content = "No saved", Type = "warning" }) end
    end })

    local ESPBox = patchSection(mkSection(VisualsTab, "ESP"))
    ESPBox:AddToggle("esp", {
        Text = "ESP Players",
        Default = S.esp,
        Callback = function(v) S.esp = v end,
    })
    ESPBox:AddButton({ Text = "Color: Red", Callback = function() S.espCol = Color3.fromRGB(255, 80, 80) end })
    ESPBox:AddButton({ Text = "Color: Green", Callback = function() S.espCol = Color3.fromRGB(80, 255, 80) end })
    ESPBox:AddButton({ Text = "Color: Blue", Callback = function() S.espCol = Color3.fromRGB(80, 130, 255) end })

    local EnvBox = patchSection(mkSection(VisualsTab, "Environment"))
    EnvBox:AddToggle("fullbright", {
        Text = "Fullbright",
        Default = S.fullbright,
        Callback = function(v)
            S.fullbright = v
            if v then
                pcall(function()
                    Light.Ambient = Color3.new(1, 1, 1)
                    Light.OutdoorAmbient = Color3.new(1, 1, 1)
                    Light.Brightness = 2
                end)
            else
                pcall(function()
                    Light.Ambient = S.origAmbient
                    Light.OutdoorAmbient = S.origOutdoor
                    Light.Brightness = S.origBrightness
                end)
            end
        end,
    })
    EnvBox:AddToggle("shaders", {
        Text = "Shaders",
        Default = S.shaders,
        Callback = function(v)
            S.shaders = v
            local cc = Light:FindFirstChild("APEX_CC")
            local bl = Light:FindFirstChild("APEX_BL")
            if v then
                if not cc then
                    cc = Instance.new("ColorCorrectionEffect")
                    cc.Name = "APEX_CC"
                    cc.Parent = Light
                end
                cc.Contrast = 0.25
                cc.Saturation = 0.25
                cc.Brightness = 0.04
                if not bl then
                    bl = Instance.new("BloomEffect")
                    bl.Name = "APEX_BL"
                    bl.Parent = Light
                end
                bl.Intensity = 0.6
                bl.Size = 24
            else
                if cc then cc:Destroy() end
                if bl then bl:Destroy() end
            end
        end,
    })
    EnvBox:AddToggle("fpsBoost", {
        Text = "FPS Booster",
        Default = S.fpsBoost,
        Callback = function(v)
            S.fpsBoost = v
            if v then
                S.fpsDisabled = {}
                local list = workspace:GetDescendants()
                for i = 1, #list do
                    local d = list[i]
                    if (d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Smoke") or d:IsA("Fire") or d:IsA("Sparkles") or d:IsA("Light")) and d.Enabled then
                        S.fpsDisabled[d] = true
                        pcall(function() d.Enabled = false end)
                    end
                    if i % 500 == 0 then task.wait() end
                end
                pcall(function()
                    Light.GlobalShadows = false
                    settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
                end)
            else
                for inst, prop in pairs(S.fpsDisabled) do
                    pcall(function() if inst and inst.Parent then inst.Enabled = prop end end)
                end
                table.clear(S.fpsDisabled)
                pcall(function()
                    Light.GlobalShadows = true
                    settings().Rendering.QualityLevel = Enum.QualityLevel.Automatic
                end)
            end
        end,
    })
    EnvBox:AddToggle("inv", {
        Text = "Invisible (Local)",
        Default = S.inv,
        Callback = function(v)
            S.inv = v
            local c = getChar()
            if not c then return end
            for _, d in ipairs(c:GetDescendants()) do
                if d:IsA("BasePart") or d:IsA("Decal") then
                    pcall(function() d.LocalTransparencyModifier = v and 1 or 0 end)
                end
            end
        end,
    })
    EnvBox:AddToggle("rainbow", {
        Text = "Rainbow Self",
        Default = S.rainbow,
        Callback = function(v)
            S.rainbow = v
            setLoop("rainbow", v, RunService.Heartbeat, function()
                local c = getChar()
                if not c then return end
                if os.clock() - S.rainT < 0.1 then return end
                S.rainT = os.clock()
                local col = Color3.fromHSV((os.clock() * 0.3) % 1, 1, 1)
                for _, d in ipairs(c:GetDescendants()) do
                    if d:IsA("BasePart") then pcall(function() d.Color = col end) end
                end
            end)
        end,
    })

    local FollowSection = patchSection(mkSection(TrollTab, "Follow Target"))
    local targetList = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then table.insert(targetList, p.Name) end
    end
    if #targetList == 0 then targetList = {"(none)"} end
    targetDropdown = FollowSection:AddDropdown("target", {
        Text = "Select Target",
        Values = targetList,
        Default = "(none)",
        Callback = function(v)
            S.target = Players:FindFirstChild(tostring(v))
        end,
    })
    FollowSection:AddToggle("view", {
        Text = "View Target",
        Default = S.view,
        Callback = function(v)
            S.view = v
            if v then
                setLoop("view", true, RunService.Heartbeat, function()
                    local cam = workspace.CurrentCamera
                    local t = S.target
                    local th = t and t.Character and t.Character:FindFirstChildOfClass("Humanoid")
                    if th and cam and cam.CameraSubject ~= th then
                        cam.CameraSubject = th
                        cam.CameraType = Enum.CameraType.Custom
                    end
                end)
            else
                setLoop("view", false)
                local cam = workspace.CurrentCamera
                local h = getHum()
                if cam and h then pcall(function() cam.CameraType = Enum.CameraType.Custom cam.CameraSubject = h end) end
            end
        end,
    })
    FollowSection:AddToggle("glue", {
        Text = "Glue (Follow)",
        Default = S.glue,
        Callback = function(v)
            S.glue = v
            setLoop("glue", v, RunService.Heartbeat, function()
                local t = S.target
                if not t or not t.Character then return end
                local tr = t.Character:FindFirstChild("HumanoidRootPart")
                local r = getHRP()
                if tr and r then r.CFrame = tr.CFrame * CFrame.new(0, 0, 2) end
            end)
        end,
    })
    FollowSection:AddToggle("headsit", {
        Text = "Headsit",
        Default = S.headsit,
        Callback = function(v)
            S.headsit = v
            setLoop("head", v, RunService.Heartbeat, function()
                local t = S.target
                if not t or not t.Character then return end
                local head = t.Character:FindFirstChild("Head")
                local r = getHRP()
                if head and r then r.CFrame = head.CFrame * CFrame.new(0, 2.4, 0) end
            end)
        end,
    })

    local SizeSection = patchSection(mkSection(TrollTab, "Size + Tools"))
    SizeSection:AddButton({ Text = "Stay Small", Callback = function() clothesAction("CharacterSizeDown", 4) end })
    SizeSection:AddButton({ Text = "Back to Size", Callback = function() clothesAction("CharacterSizeUp", 1) end })
    SizeSection:AddButton({ Text = "Remove All Tools", Callback = function()
        local ok, n = removeAllTools()
        if ok then notify({ Title = "Tools", Content = "Removed " .. tostring(n) .. " tools", Type = "success" })
        else notify({ Title = "Tools", Content = tostring(n), Type = "error" }) end
    end })
    SizeSection:AddDropdown("houseNum", {
        Text = "House Number",
        Values = {"1","2","3","4","5","6","7","11","12","13","14","15","16","17","18","19","20","21","22","23","24","28","29","30","31","32","33","34","35","36","37"},
        Default = "1",
        Callback = function(v) S.selectedHouse = tostring(v) end,
    })
    SizeSection:AddButton({ Text = "Give House Permission", Callback = function()
        local ok, err = giveHousePermission(S.selectedHouse)
        if ok then notify({ Title = "House", Content = "Permission for #" .. S.selectedHouse, Type = "success" })
        else notify({ Title = "House", Content = tostring(err), Type = "error" }) end
    end })

    local KillSection = patchSection(mkSection(KillTab, "Kill Control"))
    local killTargetList = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then table.insert(killTargetList, p.Name) end
    end
    if #killTargetList == 0 then killTargetList = {"(none)"} end
    killTargetDropdown = KillSection:AddDropdown("killTarget", {
        Text = "Select Target",
        Values = killTargetList,
        Default = "(none)",
        Callback = function(v)
            S.target = Players:FindFirstChild(tostring(v))
        end,
    })
    KillSection:AddDropdown("killMethod", {
        Text = "Kill Method",
        Values = {"Self Couch + TP + Void", "Self Couch + TP + Void (Fast)", "Give Couch to Target"},
        Default = "Self Couch + TP + Void",
        Callback = function(v) S.killMethod = tostring(v) logKill("Method: " .. S.killMethod) end,
    })
    KillSection:AddSlider("couchOffset", {
        Text = "Couch Offset Y",
        Min = -8,
        Max = -1,
        Default = S.couchOffset,
        Increment = 0.1,
        Suffix = " studs",
        Callback = function(v) S.couchOffset = v end,
    })
    KillSection:AddButton({ Text = "Kill Target", Callback = function()
        local t = S.target
        if not t then return end
        task.spawn(function()
            local ok
            if S.killMethod == "Give Couch to Target" then
                ok = killGiveCouch(t)
            elseif S.killMethod == "Self Couch + TP + Void (Fast)" then
                ok = killSelfCouchVoid(t, 0.01)
            else
                ok = killSelfCouchVoid(t, 0.03)
            end
            notify({ Title = "Kill", Content = ok and ("Killed " .. t.Name) or "Failed (check log)", Type = ok and "success" or "error" })
        end)
    end })
    KillSection:AddButton({ Text = "Kill All", Callback = function()
        task.spawn(function()
            local fast = S.killMethod == "Self Couch + TP + Void (Fast)"
            local interval = fast and 0.01 or 0.03
            local n = 0
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LP and p.Character then
                    n = n + 1
                    task.spawn(function()
                        if S.killMethod == "Give Couch to Target" then
                            killGiveCouch(p)
                        else
                            killSelfCouchVoid(p, interval)
                        end
                    end)
                    task.wait(0.5)
                end
            end
            if n > 0 then notify({ Title = "Kill All", Content = n .. " targets", Type = "warning" }) end
        end)
    end })
    KillSection:AddButton({ Text = "Void Target", Callback = function()
        local t = S.target
        if not t then return end
        task.spawn(function() killSelfCouchVoid(t, 0.03) end)
    end })
    KillSection:AddButton({ Text = "Bring Target", Callback = function()
        local t = S.target
        if not t or not t.Character then return end
        local tHRP = t.Character:FindFirstChild("HumanoidRootPart")
        local tHum = t.Character:FindFirstChildOfClass("Humanoid")
        if not tHRP or not tHum then return end
        local savedCF = tHRP.CFrame
        task.spawn(function()
            giveSelfTool("Couch")
            task.wait(0.4)
            local couch = waitForTool("Couch", 1.0)
            local lc = getChar()
            local lHum = lc and lc:FindFirstChildOfClass("Humanoid")
            if couch and lHum then pcall(function() lHum:EquipTool(couch) end) end
            task.wait(0.3)
            local lHRP = getHRP()
            if not lHRP then return end
            local endTime = tick() + 8
            local sat = false
            local offCF = CFrame.new(0, S.couchOffset, 0)
            while tick() < endTime do
                if tHum.Sit then sat = true break end
                if not tHRP.Parent then break end
                pcall(function() lHRP.CFrame = tHRP.CFrame * offCF end)
                task.wait(0.05)
            end
            if sat then
                notify({ Title = "Bring", Content = t.Name .. " sat", Type = "success" })
                task.wait(0.5)
                pcall(function()
                    tHum.Sit = false
                    tHum:ChangeState(Enum.HumanoidStateType.Jumping)
                end)
                task.wait(0.3)
                if tHRP.Parent then pcall(function() tHRP.CFrame = savedCF end) end
            else
                notify({ Title = "Bring", Content = "Did not sit", Type = "warning" })
            end
        end)
    end })
    KillSection:AddButton({ Text = "TP to Target", Callback = function()
        local t = S.target
        local r = getHRP()
        if t and t.Character and r then
            local tr = t.Character:FindFirstChild("HumanoidRootPart")
            if tr then r.CFrame = tr.CFrame * CFrame.new(0, 0, 4) end
        end
    end })
    KillSection:AddButton({ Text = "Kill Self", Callback = function()
        local h = getHum()
        if h then h.Health = 0 end
    end })

    local AvRefresh = patchSection(mkSection(AvatarTab, "Refresh / Copy"))
    AvRefresh:AddButton({ Text = "Refresh Character", Callback = function() refreshCharacter() end })
    AvRefresh:AddButton({ Text = "Copy Body Colors", Callback = function()
        local t = S.target
        if not t then return end
        copyBodyColors(t)
    end })
    AvRefresh:AddButton({ Text = "Copy Full Avatar", Callback = function()
        local t = S.target
        if not t then return end
        copyFullAvatar(t)
    end })

    local AvItems = patchSection(mkSection(AvatarTab, "Items"))
    local function itemBtn(label, id)
        AvItems:AddButton({ Text = label, Callback = function()
            local ok, err = wearItem(id)
            if ok then notify({ Title = "Avatar", Content = label, Type = "success" })
            else notify({ Title = "Avatar", Content = tostring(err), Type = "error" }) end
        end })
    end
    itemBtn("Dominus Frigidus", 48545806)
    itemBtn("Dominus Infernus", 31101391)
    itemBtn("Dominus Empyreus", 64444871)
    itemBtn("Dominus Astra", 162067148)
    itemBtn("Valk Violet", 1402432199)
    itemBtn("Valk Emerald", 2830437685)
    itemBtn("Valk Ice", 4390891467)
    itemBtn("Valk Shine Time", 1180433861)

    local AvChars = patchSection(mkSection(AvatarTab, "Characters"))
    local function charBtn(label, parts, name)
        AvChars:AddButton({ Text = label, Callback = function()
            local ok, err = setCharacterChange(parts, name or "APEX")
            if ok then notify({ Title = "Avatar", Content = label, Type = "success" })
            else notify({ Title = "Avatar", Content = tostring(err), Type = "error" }) end
        end })
    end
    charBtn("Headless", {1,1,1,1,1,134082579})
    charBtn("The Overseer", {81725326,81725366,81725392,1,1,1})
    charBtn("French Fries Gang", {5392155773,5392150804,5392146467,5392152751,5392148570,1})
    charBtn("Korblox", {139607770,139607625,139607570,139607718,139607673,1})
    charBtn("Ice Knight", {1,139572697,139572600,139572888,139572789,139572973})
    charBtn("Small Men (Troll)", {14731377941,14731377894,14731377875,14731384498,14731377938,0}, "Stick Bug")

    local AvHorror = patchSection(mkSection(AvatarTab, "Horror Skins"))
    local function horrorBtn(label, id)
        AvHorror:AddButton({ Text = label, Callback = function()
            local ok = wearItem(id)
            if ok then notify({ Title = "Avatar", Content = label, Type = "success" }) end
        end })
    end
    horrorBtn("Jeff The Killer", 14502327402)
    horrorBtn("Smile Dog", 14761007249)
    horrorBtn("Mario Victim", 14732524763)
    horrorBtn("Jermas Eyes", 14817978441)
    horrorBtn("SCP-096", 14952594200)
    horrorBtn("Scary Girl", 14567023223)
    horrorBtn("Eyes", 14701936208)
    horrorBtn("BackRooms", 14808582694)

    local HouseSection = patchSection(mkSection(HouseTab, "House Controls"))
    HouseSection:AddButton({ Text = "Curtains (Open/Close)", Callback = function() houseAction("Curtains") end })
    HouseSection:AddButton({ Text = "Lock/Unlock Doors", Callback = function() houseAction("LockDoors") end })
    HouseSection:AddButton({ Text = "Garage Door", Callback = function() houseAction("GarageDoor") end })
    HouseSection:AddButton({ Text = "Fire ON", Callback = function() houseAction("PlayerWantsFireOnFirePassNotShowingAnyone") end })
    HouseSection:AddButton({ Text = "Sell House", Callback = function() houseChoice("PlayerSellHouse") end })
    HouseSection:AddButton({ Text = "Remove House Ban (Try)", Callback = function()
        local re, choice = getHouseRemote(), getHouseChoiceRemote()
        local attempts = {
            {remote = re, args = {"UnbanHouse"}},
            {remote = re, args = {"RemoveHouseBan"}},
            {remote = re, args = {"Unban"}},
            {remote = choice, args = {"UnbanHouse"}},
            {remote = choice, args = {"RemoveHouseBan"}},
        }
        for _, a in ipairs(attempts) do
            if a.remote then pcall(function() a.remote:FireServer(unpack(a.args)) end) end
        end
    end })
    HouseSection:AddToggle("autoUnban", {
        Text = "Auto Unban House",
        Default = S.autoUnban,
        Callback = function(v)
            S.autoUnban = v
            if S.unbanConn then pcall(function() S.unbanConn:Disconnect() end) S.unbanConn = nil end
            if not v then return end
            S.unbanConn = RunService.Heartbeat:Connect(function()
                if not S.autoUnban then return end
                if os.clock() - (S.lastUnbanTry or 0) < 3 then return end
                S.lastUnbanTry = os.clock()
                local re, choice = getHouseRemote(), getHouseChoiceRemote()
                local attempts = {
                    {remote = re, args = {"UnbanHouse"}},
                    {remote = re, args = {"RemoveHouseBan"}},
                    {remote = re, args = {"Unban"}},
                    {remote = choice, args = {"UnbanHouse"}},
                    {remote = choice, args = {"RemoveHouseBan"}},
                }
                for _, a in ipairs(attempts) do
                    if a.remote then pcall(function() a.remote:FireServer(unpack(a.args)) end) end
                end
            end)
            addConn(S.unbanConn)
        end,
    })

    local MusicCust = patchSection(mkSection(MusicTab, "Custom ID"))
    local musicId = ""
    MusicCust:AddInput("musicId", {
        Text = "Music ID",
        Placeholder = "Paste ID",
        Default = "",
        Callback = function(v) musicId = v end,
    })
    MusicCust:AddButton({ Text = "Play Music", Callback = function()
        if musicId ~= "" then playCarMusic(musicId) end
    end })
    local MusicSiren = patchSection(mkSection(MusicTab, "Sirens"))
    local function musicBtn(sec, label, id)
        sec:AddButton({ Text = label, Callback = function() playCarMusic(id) end })
    end
    musicBtn(MusicSiren, "Sirene", "530137633")
    musicBtn(MusicSiren, "Siren Head", "5681392704")
    musicBtn(MusicSiren, "Siren Head Alert", "5681392074")
    musicBtn(MusicSiren, "Alert", "1001651643")
    musicBtn(MusicSiren, "Nuke Siren", "6525690145")
    musicBtn(MusicSiren, "WarGames Alarm", "4526853870")
    local MusicSongs = patchSection(mkSection(MusicTab, "Songs"))
    musicBtn(MusicSongs, "Moskau", "135055100")
    musicBtn(MusicSongs, "Darkie", "7886361473")
    musicBtn(MusicSongs, "2 Guns", "17422075096")
    musicBtn(MusicSongs, "Bomba", "6896306675")
    musicBtn(MusicSongs, "Mafia", "6674211522")
    local MusicScary = patchSection(mkSection(MusicTab, "Scary / Funny"))
    musicBtn(MusicScary, "Torture Scream", "147758746")
    musicBtn(MusicScary, "Scary Scream", "8325519723")
    musicBtn(MusicScary, "Kira Laugh", "6189662330")
    musicBtn(MusicScary, "Demon Song", "3441003140")
    musicBtn(MusicScary, "Coca Cola ESTUNA", "7944055563")
    musicBtn(MusicScary, "Funny Scream", "9094639541")

    local ProtCore = patchSection(mkSection(ProtectionTab, "Core"))
    local ProtAdv = patchSection(mkSection(ProtectionTab, "Advanced"))
    local function syncProtect()
        local anyOn = S.antiVoid or S.antiFling or S.antiSit or S.antiTP
            or S.antiRagdoll or S.antiFreeze or S.antiInvis or S.antiBring
            or S.antiCar or S.antiBug or S.antiKick or S.antiJump
        setLoop("protect", anyOn, RunService.Heartbeat, function()
            local r = getHRP()
            if not r then return end
            local h = getHum()
            local now = os.clock()
            if S.antiVoid and r.Position.Y < -60 then
                r.CFrame = CFrame.new(0, 65, 0)
                r.AssemblyLinearVelocity = Vector3.zero
            end
            if S.antiFling then
                local v = r.AssemblyLinearVelocity
                if v.Magnitude > 350 then r.AssemblyLinearVelocity = v * 0.04 end
            end
            if S.antiSit and h and h.Sit then h.Sit = false end
            if S.antiRagdoll and h and h.PlatformStand then pcall(function() h.PlatformStand = false end) end
            if S.antiFreeze and r.Anchored then r.Anchored = false end
            if S.antiInvis and not S.inv then
                local c = getChar()
                if c then
                    for _, d in ipairs(c:GetDescendants()) do
                        if (d:IsA("BasePart") or d:IsA("Decal")) and d.LocalTransparencyModifier > 0.5 then
                            d.LocalTransparencyModifier = 0
                        end
                    end
                end
            end
            if S.antiCar then
                local v = r.AssemblyLinearVelocity
                if v.Magnitude > 450 then r.AssemblyLinearVelocity = Vector3.zero end
            end
            if S.antiBug and h and h.Health < h.MaxHealth * 0.5 then pcall(function() h.Health = h.MaxHealth end) end
            if S.antiKick and h and h.Health <= 0 then pcall(function() h.Health = h.MaxHealth end) end
            if S.antiJump and h then
                pcall(function()
                    h.UseJumpPower = true
                    h.JumpPower = 0
                end)
            elseif S.antiJump == false and S.jump and h then
                pcall(function()
                    h.UseJumpPower = true
                    h.JumpPower = S.jmp
                end)
            end
            if S.antiTP or S.antiBring then
                if S.lastSafeFramePos and S.lastSafeFrameTime then
                    local dt = now - S.lastSafeFrameTime
                    if dt > 0 and dt < 0.15 then
                        local dist = (r.Position - S.lastSafeFramePos).Magnitude
                        if dist > 200 then
                            r.CFrame = CFrame.new(S.lastSafeFramePos)
                            r.AssemblyLinearVelocity = Vector3.zero
                            S.lastSafeFramePos = nil
                            S.lastSafeFrameTime = nil
                            return
                        end
                    end
                end
                S.lastSafeFramePos = r.Position
                S.lastSafeFrameTime = now
            else
                S.lastSafeFramePos = nil
                S.lastSafeFrameTime = nil
            end
        end)
    end
    ProtCore:AddToggle("antiVoid", {
        Text = "Anti-Void",
        Default = S.antiVoid,
        Callback = function(v) S.antiVoid = v syncProtect() end,
    })
    ProtCore:AddToggle("antiFling", {
        Text = "Anti-Fling",
        Default = S.antiFling,
        Callback = function(v) S.antiFling = v syncProtect() end,
    })
    ProtCore:AddToggle("antiSit", {
        Text = "Anti-Sit",
        Default = S.antiSit,
        Callback = function(v) S.antiSit = v syncProtect() end,
    })
    ProtCore:AddToggle("antiRagdoll", {
        Text = "Anti-Ragdoll",
        Default = S.antiRagdoll,
        Callback = function(v) S.antiRagdoll = v syncProtect() end,
    })
    ProtCore:AddToggle("antiFreeze", {
        Text = "Anti-Freeze",
        Default = S.antiFreeze,
        Callback = function(v) S.antiFreeze = v syncProtect() end,
    })
    ProtCore:AddToggle("antiJump", {
        Text = "Anti-Jump",
        Default = S.antiJump,
        Callback = function(v)
            S.antiJump = v
            local h = getHum()
            if h then
                if v then
                    pcall(function() h.UseJumpPower = true h.JumpPower = 0 end)
                else
                    pcall(function() h.UseJumpPower = true h.JumpPower = S.jmp end)
                end
            end
            syncProtect()
        end,
    })
    ProtCore:AddToggle("antiKick", {
        Text = "Anti-Kick (metatable)",
        Default = S.antiKick,
        Callback = function(v)
            S.antiKick = v
            if S.antiKickHooked or not v then
                syncProtect()
                return
            end
            local ok, mt = pcall(getrawmetatable, game)
            if not ok or not mt then return end
            local okRO = pcall(setreadonly, mt, false)
            if not okRO then return end
            local oldNamecall = mt.__namecall
            local okHook = pcall(function()
                mt.__namecall = newcclosure(function(self, ...)
                    if S.antiKick and getnamecallmethod() == "Kick" then return nil end
                    return oldNamecall(self, ...)
                end)
            end)
            pcall(setreadonly, mt, true)
            if okHook then
                S.antiKickHooked = true
            end
            syncProtect()
        end,
    })
    ProtAdv:AddToggle("antiCar", {
        Text = "Anti-Car",
        Default = S.antiCar,
        Callback = function(v) S.antiCar = v syncProtect() end,
    })
    ProtAdv:AddToggle("antiBug", {
        Text = "Anti-Bug (Auto-Heal)",
        Default = S.antiBug,
        Callback = function(v) S.antiBug = v syncProtect() end,
    })
    ProtAdv:AddToggle("antiTP", {
        Text = "Anti-TP",
        Default = S.antiTP,
        Callback = function(v) S.antiTP = v syncProtect() end,
    })
    ProtAdv:AddToggle("antiBring", {
        Text = "Anti-Bring",
        Default = S.antiBring,
        Callback = function(v) S.antiBring = v syncProtect() end,
    })
    ProtAdv:AddToggle("antiInvis", {
        Text = "Anti-Invisible",
        Default = S.antiInvis,
        Callback = function(v) S.antiInvis = v syncProtect() end,
    })
    ProtAdv:AddButton({ Text = "Reset Character", Callback = function()
        local h = getHum()
        if h then h.Health = 0 end
    end })

    local ServerSection = patchSection(mkSection(MiscTab, "Server"))
    ServerSection:AddButton({ Text = "Rejoin Server", Callback = function()
        pcall(function() TS:Teleport(game.PlaceId, LP) end)
        notify({ Title = "Rejoin", Content = "Teleporting...", Type = "info" })
    end })
    ServerSection:AddInput("spamTxt", {
        Text = "Spam Message",
        Placeholder = "text to spam",
        Default = "",
        Callback = function(v) S.spamTxt = v end,
    })
    ServerSection:AddToggle("spam", {
        Text = "Chat Spam",
        Default = S.spam,
        Callback = function(v)
            S.spam = v
            if v then
                task.spawn(function()
                    while S.spam do
                        if S.spamTxt ~= "" then
                            pcall(function()
                                local evt = RS:FindFirstChild("DefaultChatSystemChatEvents")
                                if evt then
                                    local req = evt:FindFirstChild("SayMessageRequest")
                                    if req then
                                        req:FireServer(S.spamTxt, "All")
                                        return
                                    end
                                end
                            end)
                        end
                        task.wait(S.spamD or 3)
                    end
                end)
            end
        end,
    })
    ServerSection:AddSlider("spamD", {
        Text = "Spam Delay",
        Min = 1,
        Max = 10,
        Default = S.spamD,
        Increment = 1,
        Suffix = " s",
        Callback = function(v) S.spamD = v end,
    })
    ServerSection:AddButton({ Text = "Fix Movement", Callback = function()
        local h, r = getHum(), getHRP()
        if h then
            pcall(function()
                h.PlatformStand = false
                h.WalkSpeed = 16
                h.UseJumpPower = true
                h.JumpPower = 50
                h.AutoRotate = true
            end)
        end
        if r then
            pcall(function()
                for _, n in ipairs({"APEX_Vel","APEX_Gyro","APEX_CarVel"}) do
                    local o = r:FindFirstChild(n)
                    if o then o:Destroy() end
                end
                r.Anchored = false
            end)
        end
        local tb = UIS:GetFocusedTextBox()
        if tb then pcall(function() tb:ReleaseFocus() end) end
        notify({ Title = "Movement", Content = "Fixed", Type = "success" })
    end })
    ServerSection:AddToggle("shiftlock", {
        Text = "Shiftlock",
        Default = S.shiftlock,
        Callback = function(v)
            S.shiftlock = v
            pcall(function() LP.DevEnableMouseLock = v end)
        end,
    })
    ServerSection:AddButton({ Text = "Unload / Destroy", Callback = function()
        if _G.ApexBH_Cleanup then pcall(_G.ApexBH_Cleanup) end
    end })

    local JobSection = patchSection(mkSection(MiscTab, "Jobs / Tools"))
    JobSection:AddButton({ Text = "Bank Job (Police)", Callback = function() giveJob("5183368649", "17441252635") notify({ Title = "Job", Content = "Bank Job", Type = "success" }) end })
    JobSection:AddButton({ Text = "Get Bomb", Callback = function()
        local ok, err = giveSelfTool("Bomb")
        notify({ Title = "Tool", Content = ok and "Bomb" or tostring(err), Type = ok and "success" or "error" })
    end })
    JobSection:AddButton({ Text = "Get Bank KeyCard", Callback = function()
        local ok, err = giveSelfTool("BankKeyCard")
        notify({ Title = "Tool", Content = ok and "KeyCard" or tostring(err), Type = ok and "success" or "error" })
    end })
    JobSection:AddButton({ Text = "Get Couch", Callback = function()
        local ok, err = giveSelfTool("Couch")
        notify({ Title = "Tool", Content = ok and "Couch" or tostring(err), Type = ok and "success" or "error" })
    end })
end)

if not okUI then
    warn("[APEX] UI build failed: " .. tostring(errUI))
    notify({ Title = "UI Error", Content = tostring(errUI), Type = "error", Duration = 15 })
    return
end

addConn(UIS.JumpRequest:Connect(function()
    if S.antiJump then return end
    if S.infJump then
        local h = getHum()
        if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end))
addConn(LP.Idled:Connect(function()
    if S.antiAfk then
        pcall(function()
            VU:CaptureController()
            VU:ClickButton2(Vector2.new())
        end)
    end
end))
addConn(Players.PlayerRemoving:Connect(function(pl)
    if S.target == pl then
        S.target = nil
        if S.view then
            S.view = false
            setLoop("view", false)
            local cam = workspace.CurrentCamera
            local h = getHum()
            if cam and h then pcall(function() cam.CameraType = Enum.CameraType.Custom cam.CameraSubject = h end) end
        end
    end
    if S.espCache[pl] then
        local b = S.espCache[pl]
        if b then pcall(function() b:Destroy() end) S.espCache[pl] = nil end
    end
    task.delay(0.5, function()
        local opts = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP then table.insert(opts, p.Name) end
        end
        if #opts == 0 then opts = {"(none)"} end
        if targetDropdown and targetDropdown.SetOptions then pcall(function() targetDropdown:SetOptions(opts) end) end
        if killTargetDropdown and killTargetDropdown.SetOptions then pcall(function() killTargetDropdown:SetOptions(opts) end) end
    end)
end))
addConn(LP.CharacterAdded:Connect(function()
    task.wait(0.5)
    if S.noclip then
        local c = getChar()
        if c then
            S.noclipConn = RunService.Stepped:Connect(function()
                if not S.noclip then return end
                local cc = getChar()
                if not cc then return end
                for _, p in ipairs(cc:GetDescendants()) do
                    if p:IsA("BasePart") and p.CanCollide then pcall(function() p.CanCollide = false end) end
                end
            end)
            addConn(S.noclipConn)
        end
    end
    if S.inv then
        local c = getChar()
        if c then
            for _, d in ipairs(c:GetDescendants()) do
                if d:IsA("BasePart") or d:IsA("Decal") then
                    pcall(function() d.LocalTransparencyModifier = 1 end)
                end
            end
        end
    end
    if S.fly then syncPlayerFly() end
end))

_G.ApexBH_Cleanup = function()
    S.spam = false
    S.carFly = false
    S.fly = false
    S.freecam = false
    S.esp = false
    S.glue = false
    S.headsit = false
    S.view = false
    S.inv = false
    S.rainbow = false
    S.speed = false
    S.jump = false
    S.antiVoid = false
    S.antiFling = false
    S.antiSit = false
    S.antiTP = false
    S.antiRagdoll = false
    S.antiFreeze = false
    S.antiInvis = false
    S.antiBring = false
    S.antiCar = false
    S.antiBug = false
    S.antiKick = false
    S.antiJump = false
    S.autoUnban = false
    S.noclip = false
    if S.noclipConn then pcall(function() S.noclipConn:Disconnect() end) S.noclipConn = nil end
    if S.unbanConn then pcall(function() S.unbanConn:Disconnect() end) S.unbanConn = nil end
    cleanupFly()
    if S.carRoot then
        local bv = S.carRoot:FindFirstChild("APEX_CarVel")
        if bv then pcall(function() bv:Destroy() end) end
        S.carRoot = nil
    end
    local h = getHum()
    if h then
        pcall(function()
            h.WalkSpeed = 16
            h.UseJumpPower = true
            h.JumpPower = 50
            h.AutoRotate = true
            h.PlatformStand = false
        end)
    end
    pcall(function() workspace.Gravity = S.origGravity end)
    pcall(function()
        Light.Ambient = S.origAmbient
        Light.OutdoorAmbient = S.origOutdoor
        Light.Brightness = S.origBrightness
    end)
    for p in pairs(S.espCache) do
        local b = S.espCache[p]
        if b then pcall(function() b:Destroy() end) end
    end
    table.clear(S.espCache)
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    for _, c in pairs(loops) do pcall(function() c:Disconnect() end) end
    table.clear(conns)
    table.clear(loops)
    for _, ch in ipairs(workspace:GetChildren()) do
        if ch.Name:sub(1, 5) == "APEX_" then pcall(function() ch:Destroy() end) end
    end
    for _, ch in ipairs(Light:GetChildren()) do
        if ch.Name:sub(1, 5) == "APEX_" then pcall(function() ch:Destroy() end) end
    end
    pcall(function()
        if type(Airflow.Destroy) == "function" then Airflow:Destroy()
        elseif type(Window.Destroy) == "function" then Window:Destroy() end
    end)
    _G.ApexBH_Cleanup = nil
end

notify({
    Title = "APEX HUB",
    Content = "v8.1 Loaded - " .. LP.Name,
    Duration = 4,
    Type = "success",
})