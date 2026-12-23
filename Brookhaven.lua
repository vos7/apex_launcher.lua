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
    if not Airflow then error("Airflow UI could not be loaded") end
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Light = game:GetService("Lighting")
local VU = game:GetService("VirtualUser")
local TS = game:GetService("TeleportService")
local RS = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer

local Drawing = Drawing
local HAS_DRAWING = type(Drawing) == "table" and type(Drawing.new) == "function"

local function notify(t)
    if type(t) == "string" then t = { Title = "APEX HUB", Content = t, Type = "info", Duration = 5 } end
    if type(Airflow.Notify) == "function" then
        local ok = pcall(function() Airflow:Notify(t) end)
        if ok then return end
    end
    warn("[APEX] " .. tostring(t.Title) .. ": " .. tostring(t.Content))
end

local function getChar() return LP.Character end
local function getHRP() local c = getChar() return c and c:FindFirstChild("HumanoidRootPart") end
local function getHum() local c = getChar() return c and c:FindFirstChildOfClass("Humanoid") end
local function isTyping() return UIS:GetFocusedTextBox() ~= nil end

local KillTools = {"Couch", "Bus", "Ball", "Chair", "Bench", "Stretcher"}
local ToolOffsets = { Couch = -3.5, Bus = -3.5, Ball = -2.5, Chair = -3.5, Bench = -3.5, Stretcher = -3.5 }
local VOID_CF = CFrame.new(0, -15000, 0)

local VEHICLES = {"RV","FordGT","FoodTruck","CopSUV","Van","FireTruck","Ambulance","Bus","CopUnderCoverSUV","QuadStock","Challenger","Jeep","CopChallenger","Cadillac","GolfCart","NPHarleyDavison","Horse","ScooterVehicle","SmartCar"}

local SELF_TOOLS = {"Couch","Bus","Ball","Bomb","BankKeyCard","Iphone","Camcorder","BabyBoy","BabyGirl","Wagon","Sign","Syringe","Ear","Trophy","Taser","SWATShield","Cuffs","Glock","Shotgun","Assault","Sniper","DuffleBagMoney","Money","CreditCardBoy","CreditCardGirl","Umbrella","Roses","Present","SoccerBall","Apple","Chips","Bloxaide","Milk"}

local ASSET_TOOLS = {
    Money = {"http://www.roblox.com/asset/?id=4535110571", "Money"},
    DuffleBagMoney = {"http://www.roblox.com/asset/?id=4587924680", "DuffleBagMoney"},
    Coke = {"http://www.roblox.com/asset/?id=4548052009", "Coke"},
    Stroller = {"http://www.roblox.com/asset/?id=4529218345", "Stroller"},
    Hairbrush = {"http://www.roblox.com/asset/?id=5480682123", "Hairbrush"},
    Sign = {"http://www.roblox.com/asset/?id=6001822792", "Sign"},
    Roses = {"http://www.roblox.com/asset/?id=5211788490", "Roses"},
    SoccerBall = {"http://www.roblox.com/asset/?id=4598172149", "SoccerBall"},
    Assault = {"http://www.roblox.com/asset/?id=4529288610", "Assault"},
    Bomb = {"http://www.roblox.com/asset/?id=4587924290", "Bomb"},
    Shovel = {"http://www.roblox.com/asset/?id=4617189079", "Shovel"},
}
local ASSET_TOOL_NAMES = {"Money","DuffleBagMoney","Coke","Stroller","Hairbrush","Sign","Roses","SoccerBall","Assault","Bomb","Shovel"}

local TAGS = {
    {"Admin 1","782790468"},{"Admin 2","105095367"},{"Normal VIP","1292335373"},{"Mega VIP","1255544221"},
    {"Ultra VIP","1292342698"},{"VIP","32578003"},{"Moderator","415986666"},{"Owner","2980546857"},
    {"Creator","2497143214"},{"BH Logo","6336646536"},{"Pikachu","1473416194"},{"Hacker Face","3284478282"},
    {"Scary Pikachu","127039538"},{"HD","2821573888"},{"Old Roblox","148012526"},{"Admin Logo","1151106808"},
    {"Diamond","4424298"},{"Hacking","626372353"},{"Nascar","463277467"},{"Girl Face","555878469"},
    {"Wall","1844422643"},{"Meme","261677904"},{"Coffee Meme","261676710"},{"Scary Face","1243374078"},
    {"2 Eye","5839301773"},{"Scary","2120834873"},{"Smiley","333476199"},{"Scary Dog","5817435822"},
    {"Scary Cat","23355113"},
}
local TAG_NAMES = {}
local TAG_MAP = {}
for _, t in ipairs(TAGS) do table.insert(TAG_NAMES, t[1]); TAG_MAP[t[1]] = t[2] end

local RAINBOW_COLS = {
    Color3.new(1, 0, 0.05), Color3.new(1, 0, 0.72), Color3.new(0.53, 0, 1),
    Color3.new(0, 0.19, 1), Color3.new(0.07, 1, 0.95), Color3.new(0, 1, 0.19),
    Color3.new(1, 0.97, 0.06),
}

local S = {
    speed = false, spd = 16, jump = false, jmp = 50, infJump = false,
    noclip = false, noclipConn = nil, savedPos = nil,
    freecam = false, camSpd = 30, fly = false, flySpd = 80,
    carFly = false, carSpd = 80, carRoot = nil,
    followCam = false, followDist = 18, followHeight = 5, followAngle = 0,
    followPitch = 0.35, followSmooth = 0.15, lastCamFocus = nil,
    target = nil, view = false, glue = false, headsit = false,
    esp = false, espCol = Color3.fromRGB(255, 80, 80),
    espShowName = true, espShowDistance = true, espShowHealth = true,
    espTracers = false, espBox = true, espVisCheck = false, crosshair = false,
    rainbow = false, rainT = 0,
    rainbowHouse = false, rainbowHouseT = 0, rainIdxHouse = 0,
    rainbowCar = false, rainbowCarT = 0, rainIdxCar = 0,
    fullbright = false, shaders = false, fpsBoost = false, inv = false,
    fpsDisabled = {},
    antiVoid = false, antiFling = false, antiSit = false, antiTP = false,
    antiRagdoll = false, antiFreeze = false, antiInvis = false, antiBring = false,
    antiCar = false, antiBug = false, antiKick = false, antiJump = false,
    antiKickHooked = false, antiAfk = false,
    spam = false, spamTxt = "", spamD = 3, shiftlock = false,
    autoUnban = false, unbanConn = nil, lastUnbanTry = 0,
    lagServer = false, loopJumpAll = false, lastJumpAll = 0,
    origGravity = workspace.Gravity, origAmbient = Light.Ambient,
    origOutdoor = Light.OutdoorAmbient, origBrightness = Light.Brightness,
    espCache = {}, espT = 0,
    lastSafeFramePos = nil, lastSafeFrameTime = nil,
    killLog = {}, lastLog = "", killMethod = "Smart TP Void", killTool = "Couch",
    killInProgress = false, allowVoid = 0,
    zeroPos = CFrame.new(0, 0, 0), voidPos = CFrame.new(505, -75, 143),
    selectedHouse = "1", couchOffset = -3.5,
    winWidth = 860, winHeight = 640, uiScale = 1.0, touchState = {},
}

local conns, loops = {}, {}
local function addConn(c) table.insert(conns, c) return c end
local function setLoop(name, on, ev, fn)
    if on and not loops[name] and ev and fn then loops[name] = ev:Connect(fn)
    elseif not on and loops[name] then loops[name]:Disconnect() loops[name] = nil end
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
local function findRemoteAny(names)
    for _, n in ipairs(names) do
        local r = findRemote(n)
        if r then return r end
    end
    return nil
end

local function getToolRemote() return findRemoteAny({"1Too1l", "Tools"}) end
local function getAvatarRemote() return findRemoteAny({"1Updat1eAvata1r", "UpdateAvatar"}) end
local function getAvatarOriginRemote() return findRemote("1Avata1rOrigina1l") end
local function getHouseRemote() return findRemoteAny({"1Player1sHous1e", "PlayersHouse"}) end
local function getHouseChoiceRemote() return findRemote("1Player1sHous1eChoic1e") end
local function getClothesRemote() return findRemote("1Clothe1s") end
local function getCarMusicRemote() return findRemoteAny({"1Player1sCa1r", "PlayersCar"}) end
local function getJobRemote() return findRemoteAny({"1Jo1b", "Jobs"}) end
local function getClearToolsRemote() return findRemote("1Clea1rTool1s") end
local function getPlayerTrigRemote()
    return findRemoteAny({"1Playe1rTrigge1rEven1t", "PlayerTriggerEvent", "1PlayerTriggerEvent"})
end
local function getCarSpawnRemote()
    local r = findRemoteAny({"1Ca1r", "Ca1r", "Car", "1Car"})
    if r then return r end
    local re = RS:FindFirstChild("RE")
    if re then
        for _, ch in ipairs(re:GetChildren()) do
            if (ch:IsA("RemoteEvent") or ch:IsA("RemoteFunction")) and ch.Name ~= "1Player1sCa1r" then
                local nm = ch.Name:lower():gsub("1", "")
                if nm == "car" or nm == "cars" then return ch end
            end
        end
    end
    for _, ch in ipairs(RS:GetChildren()) do
        if (ch:IsA("RemoteEvent") or ch:IsA("RemoteFunction")) and (ch.Name == "Car" or ch.Name == "Cars") then return ch end
    end
    return nil
end
local function getGunSoundsRemote() return RS:FindFirstChild("GunSounds") or findRemote("GunSounds") end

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
local function hasTool(name)
    local bp = LP:FindFirstChild("Backpack")
    local c = getChar()
    return (bp and bp:FindFirstChild(name)) or (c and c:FindFirstChild(name))
end
local function equipTool(name)
    local c = getChar()
    if not c then return false end
    local lHum = c:FindFirstChildOfClass("Humanoid")
    if not lHum then return false end
    if c:FindFirstChild(name) then return true end
    local bp = LP:FindFirstChild("Backpack")
    local t = bp and bp:FindFirstChild(name)
    if t then
        pcall(function() lHum:EquipTool(t) end)
        task.wait(0.1)
        local c2 = getChar()
        return c2 and c2:FindFirstChild(name) ~= nil
    end
    return false
end
local function findAnyKillTool()
    for _, name in ipairs(KillTools) do
        if hasTool(name) then return name end
    end
    return nil
end
local function giveSelfTool(name)
    local r = getToolRemote()
    if not r then return false, "Tools remote missing" end
    local ok, err = pcall(function() r:InvokeServer("PickingTools", name) end)
    if not ok then return false, tostring(err) end
    task.wait(0.15)
    local tool = waitForTool(name, 1.2)
    if tool then return true, nil end
    return false, name .. " never appeared"
end
local function ensureKillTool(preferName)
    preferName = preferName or "Couch"
    local existing = findAnyKillTool()
    if existing then equipTool(existing) return existing, "existing" end
    local ok = giveSelfTool(preferName)
    if ok and hasTool(preferName) then equipTool(preferName) return preferName, "fetched" end
    for _, name in ipairs(KillTools) do
        if name ~= preferName then
            local ok2 = giveSelfTool(name)
            if ok2 and hasTool(name) then equipTool(name) return name, "fallback" end
            task.wait(0.1)
        end
    end
    return nil, "failed"
end
local function tempNoclip(char)
    local orig = {}
    if not char then return function() end end
    for _, p in ipairs(char:GetDescendants()) do
        if p:IsA("BasePart") and not p:FindFirstAncestorOfClass("Tool") then
            orig[p] = p.CanCollide
            pcall(function() p.CanCollide = false end)
        end
    end
    return function()
        for p, v in pairs(orig) do
            pcall(function() if p.Parent then p.CanCollide = v end end)
        end
        table.clear(orig)
    end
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
local function houseAction(a, ...)
    local r = getHouseRemote()
    if not r then return false, "PlayersHouse missing" end
    local args = {...}
    return pcall(function() r:FireServer(a, unpack(args)) end)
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
local function carColorAction(col)
    local r = getCarMusicRemote()
    if not r then return false, "PlayersCar missing" end
    return pcall(function() r:FireServer("PickingCarColor", col) end)
end
local function houseColorAction(col)
    local r = getHouseRemote()
    if not r then return false, "PlayersHouse missing" end
    return pcall(function() r:FireServer("PickingHouseColor", col) end)
end
local function playCarMusic(id)
    local r = getCarMusicRemote()
    if not r then return false, "PlayersCar missing" end
    return pcall(function() r:FireServer("PickingCarMusicText", tostring(id)) end)
end
local function playHouseMusic(id)
    local r = getHouseRemote()
    if not r then return false, "PlayersHouse missing" end
    return pcall(function() r:FireServer("PickingHouseMusicText", tostring(id)) end)
end
local function playGunSong(handle, id)
    local r = getGunSoundsRemote()
    if not r then return false, "GunSounds missing" end
    return pcall(function() r:FireServer(handle, tostring(id), 1) end)
end
local function giveJob(a, b, c)
    local r = getJobRemote()
    if not r then return false, "Jobs missing" end
    return pcall(function() r:FireServer("GiveJobUIMenu", tostring(a), tostring(b), c ~= false) end)
end
local function giveHousePermission(houseNumber)
    local trig = getPlayerTrigRemote()
    if not trig then return false, "PlayerTriggerEvent missing" end
    return pcall(function()
        trig:FireServer("GivePermissionLoopToServer", LP, houseNumber)
    end)
end
local function jumpPlayer(pl)
    local trig = getPlayerTrigRemote()
    if not trig then return false, "PlayerTriggerEvent missing" end
    return pcall(function() trig:FireServer("DropButtonStopAll", pl) end)
end
local function spawnVehicle(name)
    local r = getCarSpawnRemote()
    if not r then return false, "Car remote missing" end
    return pcall(function() r:FireServer("PickingCar", name) end)
end
local function giveAssetTool(target, key)
    local trig = getPlayerTrigRemote()
    if not trig then return false, "PlayerTriggerEvent missing" end
    local info = ASSET_TOOLS[key]
    if not info then return false, "unknown asset" end
    return pcall(function() trig:FireServer("ToolGiveToServer", target, info[1], info[2]) end)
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
    if target == LP then return false, "cannot copy self" end
    notify({ Title = "Copy Avatar", Content = "Fetching " .. target.Name .. "'s appearance...", Duration = 2 })
    local ok, info = pcall(function() return Players:GetCharacterAppearanceInfoAsync(target.UserId) end)
    if not ok or not info then
        notify({ Title = "Copy Avatar", Content = "Fetch failed: " .. tostring(info), Type = "error", Duration = 4 })
        return false
    end
    local assets = info.assets
    if not assets then
        notify({ Title = "Copy Avatar", Content = "No assets found", Type = "error", Duration = 4 })
        return false
    end
    local valid = {}
    for _, a in ipairs(assets) do
        if a.id and a.id > 0 then table.insert(valid, a) end
    end
    if #valid == 0 then
        notify({ Title = "Copy Avatar", Content = "No wearable items", Type = "error", Duration = 4 })
        return false
    end
    notify({ Title = "Copy Avatar", Content = "Total: " .. #valid .. " items. Starting...", Duration = 3 })
    local applied = 0
    local failed = 0
    for i, a in ipairs(valid) do
        local ok2 = wearItem(a.id)
        if ok2 then applied = applied + 1 else failed = failed + 1 end
        if i % 2 == 0 or i == #valid then
            notify({
                Title = "Copy Avatar",
                Content = string.format("%d/%d (OK:%d Fail:%d)", i, #valid, applied, failed),
                Duration = 1.2,
            })
        end
        task.wait(0.12)
    end
    notify({ Title = "Copy Avatar", Content = "Refreshing character...", Duration = 2 })
    task.wait(0.3)
    refreshCharacter()
    task.wait(0.3)
    refreshCharacter()
    notify({
        Title = "Copy Complete",
        Content = string.format("Done: %d OK, %d failed / %d total", applied, failed, #valid),
        Type = applied > 0 and "success" or "error",
        Duration = 6,
    })
    return applied > 0, applied
end

local function logKill(msg)
    local s = tostring(msg)
    S.lastLog = s
    table.insert(S.killLog, 1, string.format("[%s] %s", os.date("%H:%M:%S"), s))
    if #S.killLog > 25 then table.remove(S.killLog) end
    print("[APEX] " .. s)
end

local function destroyAllESP()
    for _, entry in pairs(S.espCache) do
        if type(entry) == "table" then
            if entry.hl and entry.hl.Parent then pcall(function() entry.hl:Destroy() end) end
            if entry.bg and entry.bg.Parent then pcall(function() entry.bg:Destroy() end) end
            if entry.box and entry.box.Remove then pcall(function() entry.box.Remove() end) end
            if entry.tracer and entry.tracer.Remove then pcall(function() entry.tracer.Remove() end) end
        end
    end
    table.clear(S.espCache)
end

local function newLine()
    if not HAS_DRAWING then return nil end
    local ok, ln = pcall(function() return Drawing.new("Line") end)
    if ok then return ln end
    return nil
end

local function espLoop()
    if not S.esp then return end
    local myHRP = getHRP()
    local myPos = myHRP and myHRP.Position or Vector3.zero
    local cam = workspace.CurrentCamera
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character then
            local char = p.Character
            local head = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
            local hum = char:FindFirstChildOfClass("Humanoid")
            if head and hum and hum.Health > 0 then
                local entry = S.espCache[p]
                if not entry or not entry.hl or not entry.hl.Parent or not entry.bg or not entry.bg.Parent then
                    if entry and type(entry) == "table" then
                        if entry.hl and entry.hl.Parent then pcall(function() entry.hl:Destroy() end) end
                        if entry.bg and entry.bg.Parent then pcall(function() entry.bg:Destroy() end) end
                    end
                    local hl = Instance.new("Highlight")
                    hl.Name = "APEX_ESP_HL"
                    hl.Parent = char
                    hl.Adornee = char
                    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    local bg = Instance.new("BillboardGui")
                    bg.Name = "APEX_ESP_BG"
                    bg.Adornee = head
                    bg.Size = UDim2.fromOffset(220, 44)
                    bg.StudsOffset = Vector3.new(0, 3.2, 0)
                    bg.AlwaysOnTop = true
                    bg.Parent = char
                    local tl = Instance.new("TextLabel")
                    tl.Name = "Label"
                    tl.Size = UDim2.fromScale(1, 1)
                    tl.BackgroundTransparency = 1
                    tl.TextColor3 = Color3.new(1, 1, 1)
                    tl.TextStrokeTransparency = 0
                    tl.TextStrokeColor3 = Color3.new(0, 0, 0)
                    tl.Font = Enum.Font.GothamBold
                    tl.TextScaled = true
                    tl.Text = p.Name
                    tl.Parent = bg
                    local entry2 = { hl = hl, bg = bg, tl = tl, head = head }
                    if HAS_DRAWING and S.espTracers then
                        entry2.tracer = newLine()
                    end
                    if HAS_DRAWING and S.espBox then
                        entry2.boxLines = { newLine(), newLine(), newLine(), newLine() }
                    end
                    S.espCache[p] = entry2
                    entry = entry2
                end
                local dist = head.Position and (head.Position - myPos).Magnitude or 0
                local vis = true
                if S.espVisCheck and cam and head.Position then
                    local origin = cam.CFrame.Position
                    local dir = head.Position - origin
                    local ray = Ray.new(origin, dir)
                    local ignore = { LP.Character, cam }
                    if p.Character then table.insert(ignore, p.Character) end
                    local hit = workspace:FindPartOnRayWithIgnoreList(ray, ignore)
                    vis = hit == nil
                end
                pcall(function()
                    entry.hl.FillColor = S.espCol
                    entry.hl.OutlineColor = vis and Color3.new(1, 1, 1) or Color3.new(0.5, 0.5, 0.5)
                    entry.hl.FillTransparency = 0.55
                    entry.hl.OutlineTransparency = 0
                end)
                if entry.tl then
                    pcall(function()
                        local parts = {}
                        if S.espShowName then table.insert(parts, p.Name) end
                        if S.espShowDistance then table.insert(parts, "[" .. math.floor(dist) .. "]") end
                        if S.espShowHealth and hum then table.insert(parts, math.floor(hum.Health) .. "HP") end
                        entry.tl.TextColor3 = vis and S.espCol or Color3.fromRGB(150, 150, 150)
                        entry.tl.Text = table.concat(parts, " ")
                    end)
                end
                pcall(function() if entry.bg and entry.bg.Parent and head then entry.bg.Adornee = head end end)
                if HAS_DRAWING and entry.tracer and cam and head.Position then
                    pcall(function()
                        local sp, onScreen = cam:WorldToViewportPoint(head.Position)
                        entry.tracer.Visible = S.espTracers and onScreen and vis
                        if onScreen then
                            entry.tracer.From = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y)
                            entry.tracer.To = Vector2.new(sp.X, sp.Y)
                            entry.tracer.Color = S.espCol
                            entry.tracer.Thickness = 1.5
                        end
                    end)
                end
                if HAS_DRAWING and entry.boxLines and cam and head.Position then
                    pcall(function()
                        local top, v1 = cam:WorldToViewportPoint(head.Position + Vector3.new(0, head.Size.Y / 2, 0))
                        local bottom, v2 = cam:WorldToViewportPoint(head.Position - Vector3.new(0, head.Size.Y / 2, 0))
                        local w = math.abs(top.Y - bottom.Y) * 0.7
                        local show = S.espBox and v1 and v2 and vis
                        local lines = entry.boxLines
                        if show then
                            local x1, y1, x2, y2 = top.X - w / 2, top.Y, top.X + w / 2, bottom.Y
                            local tbl = {
                                { Vector2.new(x1, y1), Vector2.new(x2, y1) },
                                { Vector2.new(x2, y1), Vector2.new(x2, y2) },
                                { Vector2.new(x2, y2), Vector2.new(x1, y2) },
                                { Vector2.new(x1, y2), Vector2.new(x1, y1) },
                            }
                            for i, ln in ipairs(lines) do
                                ln.Visible = true
                                ln.From = tbl[i][1]
                                ln.To = tbl[i][2]
                                ln.Color = S.espCol
                                ln.Thickness = 1.5
                            end
                        else
                            for _, ln in ipairs(lines) do ln.Visible = false end
                        end
                    end)
                end
            end
        end
    end
    for p, entry in pairs(S.espCache) do
        if not p or not p.Parent or not p.Character or not p.Character.Parent then
            if type(entry) == "table" then
                if entry.hl and entry.hl.Parent then pcall(function() entry.hl:Destroy() end) end
                if entry.bg and entry.bg.Parent then pcall(function() entry.bg:Destroy() end) end
                if entry.tracer and entry.tracer.Remove then pcall(function() entry.tracer:Remove() end) end
                if entry.boxLines then
                    for _, ln in ipairs(entry.boxLines) do
                        if ln and ln.Remove then pcall(function() ln:Remove() end) end
                    end
                end
            end
            S.espCache[p] = nil
        end
    end
end

local function crosshairLoop()
    if not HAS_DRAWING then return end
    local lines = S.crosshairLines
    if not lines then
        lines = { newLine(), newLine(), newLine(), newLine() }
        S.crosshairLines = lines
    end
    if not S.crosshair then
        for _, ln in ipairs(lines) do if ln then ln.Visible = false end end
        return
    end
    local cam = workspace.CurrentCamera
    if not cam then return end
    local cx, cy = cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2
    local gap = 6
    local len = 8
    local cfgs = {
        { Vector2.new(cx - len - gap, cy), Vector2.new(cx - gap, cy) },
        { Vector2.new(cx + gap, cy), Vector2.new(cx + len + gap, cy) },
        { Vector2.new(cx, cy - len - gap), Vector2.new(cx, cy - gap) },
        { Vector2.new(cx, cy + gap), Vector2.new(cx, cy + len + gap) },
    }
    for i, ln in ipairs(lines) do
        if ln then
            ln.Visible = true
            ln.From = cfgs[i][1]
            ln.To = cfgs[i][2]
            ln.Color = S.espCol
            ln.Thickness = 1.5
        end
    end
end

local function killGiveToTarget(target)
    if not target or not target.Character then logKill("G: invalid target") return false end
    local tHRP = target.Character:FindFirstChild("HumanoidRootPart")
    local tHum = target.Character:FindFirstChildOfClass("Humanoid")
    if not tHRP or not tHum then logKill("G: target no parts") return false end
    if tHum.Health <= 0 then logKill("G: already dead") return true end
    local trig = getPlayerTrigRemote()
    if not trig then logKill("G: PlayerTriggerEvent missing") return false end
    local toolName = S.killTool or "Couch"
    pcall(function() trig:FireServer("ToolGiveToServer", target, toolName) end)
    task.wait(0.4)
    local startHP = tHum.Health
    local cd
    local cdWait = tick() + 1.6
    while tick() < cdWait and not cd do
        if not tHRP.Parent or tHum.Health <= 0 then
            logKill(string.format("G %s (%s): %.0f->%.0f OK (early)", target.Name, toolName, startHP, tHum.Health))
            return true
        end
        for _, d in ipairs(target.Character:GetDescendants()) do
            if d:IsA("ClickDetector") then cd = d break end
        end
        task.wait(0.1)
    end
    if not cd then logKill("G: no ClickDetector after wait") return false end
    local endTime = tick() + 7
    while tick() < endTime do
        if not tHRP.Parent or tHum.Health <= 0 then
            logKill(string.format("G %s (%s): %.0f->%.0f OK", target.Name, toolName, startHP, tHum.Health))
            return true
        end
        pcall(function() fireclickdetector(cd, 1, 1, tHRP.Position) end)
        task.wait(0.12)
    end
    logKill("G: timeout")
    return false
end

local function _killSmartCore(target, interval)
    if not target or not target.Character then logKill("K: invalid target") return false end
    local tChar = target.Character
    local tHRP = tChar:FindFirstChild("HumanoidRootPart")
    local tHum = tChar:FindFirstChildOfClass("Humanoid")
    if not tHRP or not tHum then logKill("K: target no parts") return false end
    if tHum.Health <= 0 then logKill("K: already dead") return true end

    local lc = getChar()
    local lHRP = lc and lc:FindFirstChild("HumanoidRootPart")
    local lHum = lc and lc:FindFirstChildOfClass("Humanoid")
    if not lHRP or not lHum then logKill("K: local parts missing") return false end

    local safeCF = lHRP.CFrame

    local toolName, source = ensureKillTool(S.killTool or "Couch")
    if not toolName then logKill("K: no kill tool available") return false end
    logKill(string.format("K: tool=%s (%s)", toolName, source))
    task.wait(0.2)

    local restoreCollide = tempNoclip(lc)

    local startHP = tHum.Health
    local endTime = tick() + 8
    local sitDetected = false
    local reequipCD = 0
    local baseOff = S.couchOffset

    while tick() < endTime do
        if not tHRP.Parent or tHum.Health <= 0 then
            if lHRP and lHRP.Parent then pcall(function() lHRP.CFrame = safeCF end) end
            task.wait(0.03)
            restoreCollide()
            logKill(string.format("K %s: %.0f->%.0f OK (died during TP)", target.Name, startHP, tHum.Health))
            return true
        end

        if lHum.Sit then pcall(function() lHum.Sit = false end) end

        if tick() - reequipCD > 0.5 then
            local cur = getChar()
            if cur and not cur:FindFirstChild(toolName) then
                local bp = LP:FindFirstChild("Backpack")
                local bpt = bp and bp:FindFirstChild(toolName)
                if bpt then pcall(function() lHum:EquipTool(bpt) end) end
            end
            reequipCD = tick()
        end

        local jx = (math.random() - 0.5) * 0.3
        local jz = (math.random() - 0.5) * 0.3
        local goal = tHRP.CFrame * CFrame.new(jx, baseOff, jz)
        pcall(function() lHRP.CFrame = goal end)
        task.wait(interval or 0.03)

        if tHum.SeatPart then
            sitDetected = true
            break
        end
    end

    if lHRP and lHRP.Parent then pcall(function() lHRP.CFrame = safeCF end) end
    task.wait(0.03)
    if lHRP and lHRP.Parent then pcall(function() lHRP.CFrame = safeCF end) end
    task.wait(0.03)
    restoreCollide()

    if not sitDetected then
        logKill("K: target never sat -> Give fallback")
        return killGiveToTarget(target)
    end

    if not tHRP.Parent or tHum.Health <= 0 then
        logKill(string.format("K %s: %.0f->%.0f OK", target.Name, startHP, tHum.Health))
        return true
    end

    local seatPart = tHum.SeatPart
    pcall(function()
        tHum.Sit = false
        tHum:ChangeState(Enum.HumanoidStateType.Jumping)
    end)
    task.wait(0.08)

    if tHum.Sit and seatPart and seatPart.Parent then
        pcall(function() seatPart.Anchored = true end)
        pcall(function() seatPart.CFrame = VOID_CF end)
        task.wait(0.05)
        pcall(function() seatPart.Anchored = false end)
    end

    pcall(function() tHRP.Anchored = true end)
    pcall(function() tHRP.CFrame = VOID_CF end)
    task.wait(0.1)
    pcall(function() tHRP.Anchored = false end)

    for i = 1, 3 do
        task.wait(0.12)
        if not tHRP.Parent or tHum.Health <= 0 then break end
        pcall(function() tHRP.CFrame = CFrame.new(0, -15000 - i * 1000, 0) end)
        task.wait(0.05)
    end

    local deathEnd = tick() + 2.5
    while tick() < deathEnd do
        if not tHRP.Parent or tHum.Health <= 0 then
            logKill(string.format("K %s (%s): %.0f->%.0f OK", target.Name, toolName, startHP, tHum.Health))
            return true
        end
        task.wait(0.1)
    end

    logKill(string.format("K %s: still alive (%.0f HP)", target.Name, tHum.Health))
    return false
end

local function killSmart(target, interval)
    if S.killInProgress then logKill("K: already in progress") return false end
    S.killInProgress = true
    local ok, res = pcall(_killSmartCore, target, interval)
    S.killInProgress = false
    if not ok then logKill("K: error " .. tostring(res)) return false end
    return res
end

local function bringSmart(target)
    if S.killInProgress then logKill("BR: busy") return false end
    if not target or not target.Character then logKill("BR: invalid target") return false end
    local tChar = target.Character
    local tHRP = tChar:FindFirstChild("HumanoidRootPart")
    local tHum = tChar:FindFirstChildOfClass("Humanoid")
    if not tHRP or not tHum then logKill("BR: target no parts") return false end
    if tHum.Health <= 0 then logKill("BR: target dead") return false end

    local lc = getChar()
    local lHRP = lc and lc:FindFirstChild("HumanoidRootPart")
    local lHum = lc and lc:FindFirstChildOfClass("Humanoid")
    if not lHRP or not lHum then logKill("BR: local missing") return false end
    local myCF = lHRP.CFrame

    local toolName, source = ensureKillTool(S.killTool or "Couch")
    if not toolName then logKill("BR: no tool available") return false end
    logKill(string.format("BR: tool=%s (%s)", toolName, source))
    task.wait(0.2)

    S.killInProgress = true
    local restoreCollide = tempNoclip(lc)

    local endTime = tick() + 8
    local sat = false
    local reequipCD = 0
    local baseOff = S.couchOffset

    while tick() < endTime do
        if not tHRP.Parent then break end
        if lHum.Sit then pcall(function() lHum.Sit = false end) end
        if tick() - reequipCD > 0.5 then
            local cur = getChar()
            if cur and not cur:FindFirstChild(toolName) then
                local bp = LP:FindFirstChild("Backpack")
                local bpt = bp and bp:FindFirstChild(toolName)
                if bpt then pcall(function() lHum:EquipTool(bpt) end) end
            end
            reequipCD = tick()
        end
        if tHum.Sit then sat = true break end
        local jx = (math.random() - 0.5) * 0.3
        local jz = (math.random() - 0.5) * 0.3
        pcall(function() lHRP.CFrame = tHRP.CFrame * CFrame.new(jx, baseOff, jz) end)
        task.wait(0.05)
    end

    if lHRP and lHRP.Parent then pcall(function() lHRP.CFrame = myCF end) end
    task.wait(0.03)
    if lHRP and lHRP.Parent then pcall(function() lHRP.CFrame = myCF end) end
    task.wait(0.03)
    restoreCollide()

    if not sat then
        S.killInProgress = false
        logKill("BR: target never sat")
        return false
    end

    local seatPart = tHum.SeatPart
    pcall(function()
        tHum.Sit = false
        tHum:ChangeState(Enum.HumanoidStateType.Jumping)
    end)
    task.wait(0.08)

    if tHum.Sit and seatPart and seatPart.Parent then
        pcall(function() seatPart.Anchored = true end)
        pcall(function() seatPart.CFrame = myCF * CFrame.new(0, 0, 4) end)
        task.wait(0.05)
        pcall(function() seatPart.Anchored = false end)
    end

    pcall(function() tHRP.Anchored = true end)
    pcall(function() tHRP.CFrame = myCF * CFrame.new(0, 0, 4) end)
    task.wait(0.1)
    pcall(function() tHRP.Anchored = false end)

    S.killInProgress = false
    logKill("BR: " .. target.Name .. " brought")
    return true
end

local function freezePlayer(target)
    if not target or not target.Character then return false end
    local tHRP = target.Character:FindFirstChild("HumanoidRootPart")
    if not tHRP then return false end
    local trig = getPlayerTrigRemote()
    if not trig then return false end
    local Lp = LP
    pcall(function() trig:FireServer("Client2Client", "Request: Piggyback!", Lp) end)
    task.wait(0.1)
    pcall(function() trig:FireServer("BothWantPiggyBackRide", target) end)
    task.wait(0.15)
    pcall(function() trig:FireServer("BothWantPiggyBackRide", target) end)
    task.wait(0.1)
    pcall(function() trig:FireServer("DropButtonStopAll", target) end)
    task.wait(0.1)
    pcall(function() trig:FireServer("BothWantPiggyBackRide", Lp) end)
    task.wait(0.1)
    pcall(function() trig:FireServer("DropButtonStopAll", Lp) end)
    task.wait(0.1)
    pcall(function() tHRP.Anchored = true end)
    return true
end

local function bringCarry(target)
    if not target or not target.Character then return false end
    local lc = getChar()
    local lHRP = lc and lc:FindFirstChild("HumanoidRootPart")
    if not lHRP then return false end
    local oldCF = lHRP.CFrame
    local trig = getPlayerTrigRemote()
    if not trig then return false end
    local Lp = LP
    pcall(function() trig:FireServer("Client2Client", "Request: Carry!", Lp) end)
    task.wait(0.1)
    pcall(function() trig:FireServer("BothWantCarryHurt", target) end)
    task.wait(0.15)
    pcall(function() trig:FireServer("BothWantCarryHurt", target) end)
    task.wait(0.1)
    pcall(function() trig:FireServer("DropButtonStopAll", target) end)
    task.wait(0.1)
    pcall(function() trig:FireServer("BothWantCarryHurt", Lp) end)
    task.wait(0.1)
    pcall(function() trig:FireServer("DropButtonStopAll", Lp) end)
    task.wait(0.15)
    pcall(function() lHRP.Anchored = true end)
    task.wait(0.05)
    pcall(function() lHRP.Anchored = false end)
    task.wait(0.1)
    local tHRP = target.Character and target.Character:FindFirstChild("HumanoidRootPart")
    if tHRP then
        pcall(function() tHRP.CFrame = oldCF * CFrame.new(0, 0, 4) end)
    end
    return true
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
        if not root or not root:IsA("BasePart") then root = seat end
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
                if md and md.Magnitude > 0.05 then dir = Vector3.new(md.X, 0, md.Z) end
                if dir.Magnitude < 0.05 then
                    local vel = root.AssemblyLinearVelocity
                    local flat = Vector3.new(vel.X, 0, vel.Z)
                    if flat.Magnitude > 3 and cam then
                        local look = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
                        if look.Magnitude > 0 then
                            look = look.Unit
                            local dot = flat.Unit:Dot(look)
                            if math.abs(dot) > 0.2 then dir = flat.Unit end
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

local function followCamLoop(dt)
    if not S.followCam then return end
    local r, h = getHRP(), getHum()
    if not r or not h then return end
    local cam = workspace.CurrentCamera
    if not cam then return end
    if cam.CameraType ~= Enum.CameraType.Scriptable then cam.CameraType = Enum.CameraType.Scriptable end
    if not isTyping() then
        if UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
            local md = UIS:GetMouseDelta()
            S.followAngle = S.followAngle - md.X * 0.005
            S.followPitch = math.clamp(S.followPitch - md.Y * 0.005, -0.5, 1.3)
        end
    end
    local focus = r.Position + Vector3.new(0, 2, 0)
    local pitch = S.followPitch
    local angle = S.followAngle
    local dist = S.followDist
    local horiz = math.cos(pitch) * dist
    local vert = math.sin(pitch) * dist
    local camPos = focus + Vector3.new(math.sin(angle) * horiz, vert + S.followHeight, math.cos(angle) * horiz)
    local targetCF = CFrame.lookAt(camPos, focus)
    local lastFocus = S.lastCamFocus
    S.lastCamFocus = focus
    if lastFocus and (focus - lastFocus).Magnitude > 50 then
        cam.CFrame = targetCF
    else
        local smooth = math.max(S.followSmooth, 0.02)
        local alpha = 1 - math.exp(-dt / smooth)
        cam.CFrame = cam.CFrame:Lerp(targetCF, math.clamp(alpha, 0, 1))
    end
end

local function exitFollowCam()
    setLoop("followcam", false)
    local cam = workspace.CurrentCamera
    if cam and cam.CameraType == Enum.CameraType.Scriptable then
        cam.CameraType = Enum.CameraType.Custom
        local h = getHum()
        if h then cam.CameraSubject = h end
    end
    S.lastCamFocus = nil
end

local function enterFollowCam()
    if S.freecam then
        S.freecam = false
        setLoop("freecam", false)
    end
    local r = getHRP()
    if r then
        local lv = r.CFrame.LookVector
        S.followAngle = math.atan2(-lv.X, -lv.Z)
        S.followPitch = 0.35
    end
    S.lastCamFocus = nil
    setLoop("followcam", true, RunService.RenderStepped, followCamLoop)
end

local shiftlockUI = nil
local function updateShiftlockVisual()
    if not shiftlockUI then return end
    local color = S.shiftlock and Color3.fromRGB(66, 133, 244) or Color3.new(1, 1, 1)
    for _, part in ipairs(shiftlockUI.parts) do
        pcall(function() part.BackgroundColor3 = color end)
    end
    pcall(function()
        if shiftlockUI.btn then
            shiftlockUI.btn.BackgroundColor3 = S.shiftlock and Color3.fromRGB(40, 60, 100) or Color3.fromRGB(25, 25, 30)
        end
    end)
end

local function doShiftlock(on)
    S.shiftlock = on
    pcall(function() LP.DevEnableMouseLock = true end)
    local ok, mod = pcall(function()
        local pm = LP.PlayerScripts:FindFirstChild("PlayerModule")
        if pm then return require(pm) end
        return nil
    end)
    if ok and mod then
        local ok2, controls = pcall(function() return mod:GetControls() end)
        if ok2 and controls then
            if on then
                if type(controls.EnableShiftLock) == "function" then
                    pcall(function() controls:EnableShiftLock() end)
                end
            else
                if type(controls.DisableShiftLock) == "function" then
                    pcall(function() controls:DisableShiftLock() end)
                end
            end
        end
    end
    updateShiftlockVisual()
end

local function createShiftlockButton()
    local existing = LP.PlayerGui:FindFirstChild("APEX_ShiftlockBtn")
    if existing then existing:Destroy() end
    local sg = Instance.new("ScreenGui")
    sg.Name = "APEX_ShiftlockBtn"
    sg.ResetOnSpawn = false
    sg.DisplayOrder = 500
    sg.Parent = LP.PlayerGui
    local btn = Instance.new("TextButton")
    btn.Name = "Btn"
    btn.Size = UDim2.fromOffset(52, 52)
    btn.Position = UDim2.new(0, 10, 0, 60)
    btn.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
    btn.BackgroundTransparency = 0.1
    btn.BorderSizePixel = 0
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.Parent = sg
    local bc = Instance.new("UICorner")
    bc.CornerRadius = UDim.new(0, 12)
    bc.Parent = btn
    local bs = Instance.new("UIStroke")
    bs.Color = Color3.fromRGB(80, 80, 90)
    bs.Thickness = 1
    bs.Parent = btn
    local lockC = Instance.new("Frame")
    lockC.Name = "Lock"
    lockC.Size = UDim2.fromOffset(32, 32)
    lockC.Position = UDim2.new(0.5, -16, 0.5, -16)
    lockC.BackgroundTransparency = 1
    lockC.BorderSizePixel = 0
    lockC.Parent = btn
    local parts = {}
    local sL = Instance.new("Frame")
    sL.Size = UDim2.fromOffset(5, 10)
    sL.Position = UDim2.fromOffset(8, 3)
    sL.BackgroundColor3 = Color3.new(1, 1, 1)
    sL.BorderSizePixel = 0
    sL.Parent = lockC
    local sLc = Instance.new("UICorner")
    sLc.CornerRadius = UDim.new(1, 0)
    sLc.Parent = sL
    table.insert(parts, sL)
    local sR = Instance.new("Frame")
    sR.Size = UDim2.fromOffset(5, 10)
    sR.Position = UDim2.fromOffset(19, 3)
    sR.BackgroundColor3 = Color3.new(1, 1, 1)
    sR.BorderSizePixel = 0
    sR.Parent = lockC
    local sRc = Instance.new("UICorner")
    sRc.CornerRadius = UDim.new(1, 0)
    sRc.Parent = sR
    table.insert(parts, sR)
    local sT = Instance.new("Frame")
    sT.Size = UDim2.fromOffset(16, 5)
    sT.Position = UDim2.fromOffset(8, 3)
    sT.BackgroundColor3 = Color3.new(1, 1, 1)
    sT.BorderSizePixel = 0
    sT.Parent = lockC
    local sTc = Instance.new("UICorner")
    sTc.CornerRadius = UDim.new(1, 0)
    sTc.Parent = sT
    table.insert(parts, sT)
    local body = Instance.new("Frame")
    body.Size = UDim2.fromOffset(22, 16)
    body.Position = UDim2.fromOffset(5, 12)
    body.BackgroundColor3 = Color3.new(1, 1, 1)
    body.BorderSizePixel = 0
    body.Parent = lockC
    local bC = Instance.new("UICorner")
    bC.CornerRadius = UDim.new(0, 3)
    bC.Parent = body
    table.insert(parts, body)
    local keyhole = Instance.new("Frame")
    keyhole.Size = UDim2.fromOffset(4, 6)
    keyhole.Position = UDim2.fromOffset(14, 16)
    keyhole.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
    keyhole.BorderSizePixel = 0
    keyhole.Parent = lockC
    local kC = Instance.new("UICorner")
    kC.CornerRadius = UDim.new(1, 0)
    kC.Parent = keyhole
    shiftlockUI = { sg = sg, btn = btn, parts = parts }
    btn.MouseButton1Click:Connect(function()
        doShiftlock(not S.shiftlock)
    end)
    updateShiftlockVisual()
    return sg
end

pcall(function() if type(Airflow.PreloadIcons) == "function" then Airflow:PreloadIcons() end end)

local Window = Airflow:CreateWindow({
    Name = "APEX HUB",
    LoadingSubtitle = "v9.2 - " .. LP.Name,
    ToggleKey = Enum.KeyCode.RightShift,
    Icon = "crown",
    Size = UDim2.fromOffset(S.winWidth, S.winHeight),
    Width = S.winWidth,
    Height = S.winHeight,
})

local winResize = { frame = nil, sg = nil, uiscale = nil }
local function findWindowFrameAndGui()
    if winResize.frame and winResize.frame.Parent then return winResize.frame, winResize.sg end
    for _, key in ipairs({"Frame", "Main", "Container", "Holder", "MainFrame", "GuiFrame", "Root", "ScreenGui"}) do
        local ok, obj = pcall(function() return Window[key] end)
        if ok and obj and typeof(obj) == "Instance" then
            if obj:IsA("GuiObject") then
                winResize.frame = obj
                local cur = obj
                while cur and cur.Parent and not cur:IsA("ScreenGui") do cur = cur.Parent end
                if cur and cur:IsA("ScreenGui") then winResize.sg = cur end
                return winResize.frame, winResize.sg
            elseif obj:IsA("ScreenGui") then
                winResize.sg = obj
            end
        end
    end
    if not winResize.sg then
        pcall(function()
            local pg = LP:FindFirstChild("PlayerGui")
            if pg then
                for _, obj in ipairs(pg:GetChildren()) do
                    if obj:IsA("ScreenGui") then
                        for _, d in ipairs(obj:GetDescendants()) do
                            if d:IsA("TextLabel") and d.Text == "APEX HUB" then
                                winResize.sg = obj
                                return
                            end
                        end
                    end
                end
            end
        end)
    end
    if not winResize.sg then return nil, nil end
    local best
    for _, d in ipairs(winResize.sg:GetDescendants()) do
        if d:IsA("Frame") then
            local sx, sy = d.Size.X.Offset, d.Size.Y.Offset
            if sx > 300 and sy > 200 then
                if not best or (sx * sy > best.Size.X.Offset * best.Size.Y.Offset) then best = d end
            end
        end
    end
    winResize.frame = best
    return best, winResize.sg
end

local function applyWindowSize(w, h)
    w = math.clamp(math.floor(w + 0.5), 300, 2000)
    h = math.clamp(math.floor(h + 0.5), 250, 1400)
    for _, m in ipairs({"SetSize", "Resize", "SetWindowSize", "ResizeWindow", "SetDimensions"}) do
        if type(Window[m]) == "function" then
            local ok = pcall(function() Window[m](Window, UDim2.fromOffset(w, h)) end)
            if ok then return true, "method:" .. m end
        end
    end
    local frame = findWindowFrameAndGui()
    if frame then
        local ok = pcall(function() frame.Size = UDim2.fromOffset(w, h) end)
        if ok then return true, "frame" end
    end
    return false, "no method found"
end

local function applyUIScale(scale)
    scale = math.clamp(scale, 0.4, 1.6)
    local _, sg = findWindowFrameAndGui()
    if not sg then return false, "sg not found" end
    if not winResize.uiscale or not winResize.uiscale.Parent then
        local us = sg:FindFirstChild("APEX_UIScale")
        if not us then
            us = Instance.new("UIScale")
            us.Name = "APEX_UIScale"
            us.Parent = sg
        end
        winResize.uiscale = us
    end
    local ok = pcall(function() winResize.uiscale.Scale = scale end)
    if ok then return true, "ok" end
    return false, "set failed"
end

local function fitToScreen()
    local cam = workspace.CurrentCamera
    if not cam then return 860, 640 end
    local vp = cam.ViewportSize
    local w = math.clamp(vp.X - 40, 340, 1400)
    local h = math.clamp(vp.Y - 60, 300, 900)
    return w, h
end

local PlayerTab, TeleportTab, VisualsTab, TrollTab, KillTab, AvatarTab, HouseTab, MusicTab, ProtectTab, MiscTab, CarsTab, TagsTab
local targetDropdown, killTargetDropdown

local okUI, errUI = pcall(function()
    PlayerTab = Window:CreateTab({ Name = "Player", Icon = "user" })
    TeleportTab = Window:CreateTab({ Name = "Teleport", Icon = "map-pin" })
    VisualsTab = Window:CreateTab({ Name = "Visuals", Icon = "eye" })
    TrollTab = Window:CreateTab({ Name = "Troll", Icon = "smile" })
    KillTab = Window:CreateTab({ Name = "Kill", Icon = "target" })
    AvatarTab = Window:CreateTab({ Name = "Avatar", Icon = "users" })
    HouseTab = Window:CreateTab({ Name = "House", Icon = "home" })
    MusicTab = Window:CreateTab({ Name = "Music", Icon = "music" })
    ProtectTab = Window:CreateTab({ Name = "Protect", Icon = "shield" })
    MiscTab = Window:CreateTab({ Name = "Misc", Icon = "settings" })
    CarsTab = Window:CreateTab({ Name = "Cars", Icon = "car" })
    TagsTab = Window:CreateTab({ Name = "Tags", Icon = "award" })

    local MoveBox = PlayerTab:CreateGroupbox({ Name = "Movement", Side = "Left" })
    MoveBox:CreateSlider({ Name = "Speed", Desc = "Walk speed", Min = 16, Max = 250, Default = S.spd, Callback = function(v)
        S.spd = v
        S.speed = true
        setLoop("phys", true, RunService.Heartbeat, function()
            local h = getHum()
            if h then h.WalkSpeed = S.spd end
        end)
    end })
    MoveBox:CreateSlider({ Name = "JumpPower", Desc = "Jump power", Min = 50, Max = 400, Default = S.jmp, Callback = function(v)
        S.jmp = v
        S.jump = true
        if not S.antiJump then
            setLoop("physj", true, RunService.Heartbeat, function()
                local h = getHum()
                if h then h.UseJumpPower = true h.JumpPower = S.jmp end
            end)
        end
    end })
    MoveBox:CreateToggle({ Name = "Infinite Jump", Desc = "Jump forever", Flag = "infJump", CurrentValue = S.infJump, Callback = function(v) S.infJump = v end })
    MoveBox:CreateToggle({ Name = "Noclip", Desc = "Walk through walls", Flag = "noclip", CurrentValue = S.noclip, Callback = function(v)
        S.noclip = v
        if S.noclipConn then pcall(function() S.noclipConn:Disconnect() end) S.noclipConn = nil end
        if not v then
            local c = getChar()
            if c then for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then pcall(function() p.CanCollide = true end) end end end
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
    end })
    MoveBox:CreateButton({ Name = "Reset Movement", Desc = "Restore defaults", Callback = function()
        S.speed = false S.jump = false S.spd = 16 S.jmp = 50
        setLoop("phys", false) setLoop("physj", false)
        local h = getHum()
        if h then h.WalkSpeed = 16 h.UseJumpPower = true h.JumpPower = 50 end
        notify({ Title = "Reset", Content = "Movement restored", Type = "success" })
    end })

    local FlyBox = PlayerTab:CreateGroupbox({ Name = "Fly / Camera", Side = "Right" })
    FlyBox:CreateSlider({ Name = "Fly Speed", Desc = "Fly speed", Min = 10, Max = 250, Default = S.flySpd, Callback = function(v) S.flySpd = v end })
    FlyBox:CreateToggle({ Name = "Fly Mode", Desc = "Fly around map", Flag = "fly", CurrentValue = S.fly, Callback = function(v) S.fly = v syncPlayerFly() end })
    FlyBox:CreateToggle({ Name = "Car Fly", Desc = "Fly seated", Flag = "carFly", CurrentValue = S.carFly, Callback = function(v) S.carFly = v syncCarFly() end })
    FlyBox:CreateSlider({ Name = "Car Speed", Desc = "Seated speed", Min = 20, Max = 250, Default = S.carSpd, Callback = function(v) S.carSpd = v end })
    FlyBox:CreateToggle({ Name = "Freecam", Desc = "Manual freecam", Flag = "freecam", CurrentValue = S.freecam, Callback = function(v)
        S.freecam = v
        if v and S.followCam then S.followCam = false exitFollowCam() end
        local cam = workspace.CurrentCamera
        if not v then
            setLoop("freecam", false)
            local h = getHum()
            if h and cam then pcall(function() cam.CameraType = Enum.CameraType.Custom cam.CameraSubject = h end) end
            return
        end
        if not cam then return end
        if S.followCam then return end
        cam.CameraType = Enum.CameraType.Scriptable
        local cf = cam.CFrame
        setLoop("freecam", true, RunService.Heartbeat, function(dt)
            if S.followCam then return end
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
    end })
    FlyBox:CreateSlider({ Name = "Freecam Speed", Desc = "Freecam speed", Min = 5, Max = 150, Default = S.camSpd, Callback = function(v) S.camSpd = v end })
    FlyBox:CreateToggle({ Name = "Follow Camera", Desc = "Orbit around you", Flag = "followCam", CurrentValue = S.followCam, Callback = function(v)
        S.followCam = v
        if v then enterFollowCam() else exitFollowCam() end
    end })
    FlyBox:CreateSlider({ Name = "Follow Distance", Desc = "Distance", Min = 6, Max = 60, Default = S.followDist, Callback = function(v) S.followDist = v end })
    FlyBox:CreateSlider({ Name = "Follow Height", Desc = "Height", Min = -5, Max = 30, Default = S.followHeight, Callback = function(v) S.followHeight = v end })
    FlyBox:CreateSlider({ Name = "Follow Smooth", Desc = "Lower = snappier", Min = 0.03, Max = 0.8, Default = S.followSmooth, Callback = function(v) S.followSmooth = v end })

    local TPBox = TeleportTab:CreateGroupbox({ Name = "Locations", Side = "Left" })
    local function tpTo(x, y, z, name)
        local r = getHRP()
        if r then
            if y < -40 then S.allowVoid = os.clock() + 3 end
            r.CFrame = CFrame.new(x, y, z)
            notify({ Title = "TP", Content = name or "Done", Type = "success" })
        end
    end
    local tps = {
        {"Spawn", 4, 4, 2}, {"Hospital", -309, 4, 71}, {"Criminal Base", -119, -28, 235},
        {"Agency Base", 178, 3, -427}, {"Portal Agency", 672, 4, -296},
        {"Electric", 236, 4, 829}, {"Above School", -370, 50, 173}, {"Above Hotel", 233, 38, 214},
        {"Apartment", -8, 20, -161}, {"Top of Mall", 144, 41, -148}, {"Mountain", -670, 251, 765},
        {"Bank", -6, 18, 269}, {"Secret (Void)", 505, -75, 143}, {"Secret 1", 223, -38, -153},
        {"Mansion", -350, 45, -124}, {"Police", -151, 22, 8}, {"Workshop", 0, 4, -495},
        {"Limbo", 17, -28, -61}, {"Under Boat", -108, 0, 873}, {"Billboard 1", -242, 89, -549},
    }
    for _, t in ipairs(tps) do
        TPBox:CreateButton({ Name = t[1], Desc = "Teleport to " .. t[1], Callback = function() tpTo(t[2], t[3], t[4], t[1]) end })
    end
    TPBox:CreateButton({ Name = "Save Position", Desc = "Store location", Callback = function()
        local r = getHRP()
        if r then S.savedPos = r.CFrame notify({ Title = "Saved", Content = "Stored", Type = "success" }) end
    end })
    TPBox:CreateButton({ Name = "TP to Saved", Desc = "Return to saved", Callback = function()
        local r = getHRP()
        if r and S.savedPos then
            if S.savedPos.Position.Y < -40 then S.allowVoid = os.clock() + 3 end
            r.CFrame = S.savedPos
            notify({ Title = "TP", Content = "Back", Type = "success" })
        else notify({ Title = "TP", Content = "No saved", Type = "warning" }) end
    end })

    local ESPBox = VisualsTab:CreateGroupbox({ Name = "ESP", Side = "Left" })
    ESPBox:CreateToggle({ Name = "ESP Players", Desc = "Highlight + name", Flag = "esp", CurrentValue = S.esp, Callback = function(v)
        S.esp = v
        if v then
            setLoop("espLoop", true, RunService.Heartbeat, espLoop)
            espLoop()
        else
            setLoop("espLoop", false)
            destroyAllESP()
        end
    end })
    ESPBox:CreateToggle({ Name = "Show Name", Desc = "Player name", Flag = "espShowName", CurrentValue = S.espShowName, Callback = function(v) S.espShowName = v end })
    ESPBox:CreateToggle({ Name = "Show Distance", Desc = "Distance studs", Flag = "espShowDistance", CurrentValue = S.espShowDistance, Callback = function(v) S.espShowDistance = v end })
    ESPBox:CreateToggle({ Name = "Show Health", Desc = "HP remaining", Flag = "espShowHealth", CurrentValue = S.espShowHealth, Callback = function(v) S.espShowHealth = v end })
    ESPBox:CreateToggle({ Name = "Tracers", Desc = "Line to player (Drawing)", Flag = "espTracers", CurrentValue = S.espTracers, Callback = function(v) S.espTracers = v end })
    ESPBox:CreateToggle({ Name = "Box", Desc = "Box around player (Drawing)", Flag = "espBox", CurrentValue = S.espBox, Callback = function(v) S.espBox = v end })
    ESPBox:CreateToggle({ Name = "Vis Check", Desc = "Hide if not visible", Flag = "espVisCheck", CurrentValue = S.espVisCheck, Callback = function(v) S.espVisCheck = v end })
    ESPBox:CreateToggle({ Name = "Crosshair", Desc = "Center dot", Flag = "crosshair", CurrentValue = S.crosshair, Callback = function(v)
        S.crosshair = v
        if v then setLoop("crosshair", true, RunService.RenderStepped, crosshairLoop) else setLoop("crosshair", false) end
    end })
    ESPBox:CreateButton({ Name = "Color: Red", Desc = "ESP color", Callback = function() S.espCol = Color3.fromRGB(255, 80, 80) end })
    ESPBox:CreateButton({ Name = "Color: Green", Desc = "ESP color", Callback = function() S.espCol = Color3.fromRGB(80, 255, 80) end })
    ESPBox:CreateButton({ Name = "Color: Blue", Desc = "ESP color", Callback = function() S.espCol = Color3.fromRGB(80, 130, 255) end })
    ESPBox:CreateButton({ Name = "Color: Yellow", Desc = "ESP color", Callback = function() S.espCol = Color3.fromRGB(255, 255, 80) end })
    ESPBox:CreateButton({ Name = "Color: Purple", Desc = "ESP color", Callback = function() S.espCol = Color3.fromRGB(180, 100, 255) end })

    local EnvBox = VisualsTab:CreateGroupbox({ Name = "Environment", Side = "Right" })
    EnvBox:CreateToggle({ Name = "Fullbright", Desc = "Brighten map", Flag = "fullbright", CurrentValue = S.fullbright, Callback = function(v)
        S.fullbright = v
        if v then pcall(function() Light.Ambient = Color3.new(1,1,1) Light.OutdoorAmbient = Color3.new(1,1,1) Light.Brightness = 2 end)
        else pcall(function() Light.Ambient = S.origAmbient Light.OutdoorAmbient = S.origOutdoor Light.Brightness = S.origBrightness end) end
    end })
    EnvBox:CreateToggle({ Name = "Shaders", Desc = "Contrast + bloom", Flag = "shaders", CurrentValue = S.shaders, Callback = function(v)
        S.shaders = v
        local cc = Light:FindFirstChild("APEX_CC")
        local bl = Light:FindFirstChild("APEX_BL")
        if v then
            if not cc then cc = Instance.new("ColorCorrectionEffect") cc.Name = "APEX_CC" cc.Parent = Light end
            cc.Contrast = 0.25 cc.Saturation = 0.25 cc.Brightness = 0.04
            if not bl then bl = Instance.new("BloomEffect") bl.Name = "APEX_BL" bl.Parent = Light end
            bl.Intensity = 0.6 bl.Size = 24
        else
            if cc then cc:Destroy() end
            if bl then bl:Destroy() end
        end
    end })
    EnvBox:CreateToggle({ Name = "FPS Booster", Desc = "Disable FX", Flag = "fpsBoost", CurrentValue = S.fpsBoost, Callback = function(v)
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
            pcall(function() Light.GlobalShadows = false settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
        else
            for inst, prop in pairs(S.fpsDisabled) do pcall(function() if inst and inst.Parent then inst.Enabled = prop end end) end
            table.clear(S.fpsDisabled)
            pcall(function() Light.GlobalShadows = true settings().Rendering.QualityLevel = Enum.QualityLevel.Automatic end)
        end
    end })
    EnvBox:CreateToggle({ Name = "Invisible (Local)", Desc = "Hide locally", Flag = "inv", CurrentValue = S.inv, Callback = function(v)
        S.inv = v
        local c = getChar()
        if not c then return end
        for _, d in ipairs(c:GetDescendants()) do
            if d:IsA("BasePart") or d:IsA("Decal") then pcall(function() d.LocalTransparencyModifier = v and 1 or 0 end) end
        end
    end })
    EnvBox:CreateToggle({ Name = "Rainbow Self", Desc = "Color cycle", Flag = "rainbow", CurrentValue = S.rainbow, Callback = function(v)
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
    end })

    local FollowBox = TrollTab:CreateGroupbox({ Name = "Follow Target", Side = "Left" })
    local targetList = {}
    for _, p in ipairs(Players:GetPlayers()) do if p ~= LP then table.insert(targetList, p.Name) end end
    if #targetList == 0 then targetList = {"(none)"} end
    targetDropdown = FollowBox:CreateDropdown({ Name = "Select Target", Desc = "Choose player", Options = targetList, Default = "(none)", Callback = function(v)
        S.target = Players:FindFirstChild(tostring(v))
    end })
    FollowBox:CreateToggle({ Name = "View Target", Desc = "Spectate", Flag = "view", CurrentValue = S.view, Callback = function(v)
        S.view = v
        if v then
            if S.followCam then S.followCam = false exitFollowCam() end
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
    end })
    FollowBox:CreateToggle({ Name = "Glue (Follow)", Desc = "TP to target", Flag = "glue", CurrentValue = S.glue, Callback = function(v)
        S.glue = v
        setLoop("glue", v, RunService.Heartbeat, function()
            local t = S.target
            if not t or not t.Character then return end
            local tr = t.Character:FindFirstChild("HumanoidRootPart")
            local r = getHRP()
            if tr and r then r.CFrame = tr.CFrame * CFrame.new(0, 0, 2) end
        end)
    end })
    FollowBox:CreateToggle({ Name = "Headsit", Desc = "Sit on head", Flag = "headsit", CurrentValue = S.headsit, Callback = function(v)
        S.headsit = v
        setLoop("head", v, RunService.Heartbeat, function()
            local t = S.target
            if not t or not t.Character then return end
            local head = t.Character:FindFirstChild("Head")
            local r = getHRP()
            if head and r then r.CFrame = head.CFrame * CFrame.new(0, 2.4, 0) end
        end)
    end })
    FollowBox:CreateButton({ Name = "Jump Target", Desc = "Force jump", Callback = function()
        if not S.target then notify({ Title = "Jump", Content = "Select target", Type = "warning" }) return end
        jumpPlayer(S.target)
        notify({ Title = "Jump", Content = "Sent to " .. S.target.Name, Type = "success" })
    end })
    FollowBox:CreateButton({ Name = "Jump All", Desc = "Force all players", Callback = function()
        for _, p in ipairs(Players:GetPlayers()) do jumpPlayer(p) task.wait(0.05) end
        notify({ Title = "Jump All", Content = "Sent", Type = "success" })
    end })
    FollowBox:CreateToggle({ Name = "Loop Jump All", Desc = "Spam jump all", Flag = "loopJumpAll", CurrentValue = S.loopJumpAll, Callback = function(v)
        S.loopJumpAll = v
        if v then
            task.spawn(function()
                while S.loopJumpAll do
                    for _, p in ipairs(Players:GetPlayers()) do jumpPlayer(p) end
                    task.wait(0.4)
                end
            end)
        end
    end })
    FollowBox:CreateButton({ Name = "Freeze Target", Desc = "Anchor target", Callback = function()
        if not S.target then notify({ Title = "Freeze", Content = "Select target", Type = "warning" }) return end
        local ok = freezePlayer(S.target)
        notify({ Title = "Freeze", Content = ok and "Frozen" or "Failed", Type = ok and "success" or "error" })
    end })
    FollowBox:CreateButton({ Name = "Bring via Carry", Desc = "Carry target to you", Callback = function()
        if not S.target then notify({ Title = "Bring", Content = "Select target", Type = "warning" }) return end
        local ok = bringCarry(S.target)
        notify({ Title = "Bring", Content = ok and "Brought" or "Failed", Type = ok and "success" or "error" })
    end })

    local SizeBox = TrollTab:CreateGroupbox({ Name = "Size + House", Side = "Right" })
    SizeBox:CreateButton({ Name = "Stay Small", Desc = "Shrink", Callback = function() clothesAction("CharacterSizeDown", 4) end })
    SizeBox:CreateButton({ Name = "Back to Size", Desc = "Restore", Callback = function() clothesAction("CharacterSizeUp", 1) end })
    SizeBox:CreateButton({ Name = "Remove All Tools", Desc = "Clear inventory", Callback = function()
        local ok, n = removeAllTools()
        if ok then notify({ Title = "Tools", Content = "Removed " .. tostring(n), Type = "success" })
        else notify({ Title = "Tools", Content = tostring(n), Type = "error" }) end
    end })
    SizeBox:CreateDropdown({ Name = "House Number", Desc = "House ID", Options = {"1","2","3","4","5","6","7","11","12","13","14","15","16","17","18","19","20","21","22","23","24","28","29","30","31","32","33","34","35","36","37"}, Default = "1", Callback = function(v) S.selectedHouse = tostring(v) end })
    SizeBox:CreateButton({ Name = "Give House Permission", Desc = "Build access", Callback = function()
        local ok, err = giveHousePermission(S.selectedHouse)
        if ok then notify({ Title = "House", Content = "Permission #" .. S.selectedHouse, Type = "success" })
        else notify({ Title = "House", Content = tostring(err), Type = "error" }) end
    end })

    local KillBox = KillTab:CreateGroupbox({ Name = "Kill Control", Side = "Left" })
    local killTargetList = {}
    for _, p in ipairs(Players:GetPlayers()) do if p ~= LP then table.insert(killTargetList, p.Name) end end
    if #killTargetList == 0 then killTargetList = {"(none)"} end
    killTargetDropdown = KillBox:CreateDropdown({ Name = "Select Target", Desc = "Choose target", Options = killTargetList, Default = "(none)", Callback = function(v)
        S.target = Players:FindFirstChild(tostring(v))
    end })
    KillBox:CreateDropdown({ Name = "Kill Tool", Desc = "Couch most reliable", Options = KillTools, Default = "Couch", Callback = function(v)
        S.killTool = tostring(v)
        S.couchOffset = ToolOffsets[S.killTool] or -3.5
        logKill("Tool: " .. S.killTool .. " offset " .. tostring(S.couchOffset))
    end })
    KillBox:CreateDropdown({ Name = "Kill Method", Desc = "Smart = auto-fallback", Options = {"Smart TP Void", "Smart TP Void (Fast)", "Give Tool to Target"}, Default = "Smart TP Void", Callback = function(v) S.killMethod = tostring(v) logKill("Method: " .. S.killMethod) end })
    KillBox:CreateSlider({ Name = "Couch Offset Y", Desc = "Offset below target", Min = -8, Max = -1, Default = S.couchOffset, Callback = function(v) S.couchOffset = v end })
    KillBox:CreateButton({ Name = "Kill Target", Desc = "Smart kill", Callback = function()
        if S.killInProgress then notify({ Title = "Kill", Content = "Already killing", Type = "warning" }) return end
        local t = S.target
        if not t then notify({ Title = "Kill", Content = "Select target", Type = "warning" }) return end
        task.spawn(function()
            local ok
            if S.killMethod == "Give Tool to Target" then ok = killGiveToTarget(t)
            elseif S.killMethod == "Smart TP Void (Fast)" then ok = killSmart(t, 0.01)
            else ok = killSmart(t, 0.03) end
            notify({ Title = "Kill", Content = ok and ("Killed " .. t.Name) or ("Failed: " .. tostring(S.lastLog)), Type = ok and "success" or "error" })
        end)
    end })
    KillBox:CreateButton({ Name = "Kill All", Desc = "Kill all alive", Callback = function()
        if S.killInProgress then notify({ Title = "Kill All", Content = "Busy", Type = "warning" }) return end
        task.spawn(function()
            local fast = S.killMethod == "Smart TP Void (Fast)"
            local interval = fast and 0.01 or 0.03
            local n, k = 0, 0
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LP and p.Character then
                    local tHum = p.Character:FindFirstChildOfClass("Humanoid")
                    if tHum and tHum.Health > 0 then
                        local lHum = getHum()
                        if not lHum or lHum.Health <= 0 then logKill("Kill All: local dead, stop") break end
                        n = n + 1
                        local ok = false
                        if S.killMethod == "Give Tool to Target" then ok = killGiveToTarget(p)
                        else ok = killSmart(p, interval) end
                        if ok then k = k + 1 end
                        task.wait(0.6)
                    end
                end
            end
            if n > 0 then notify({ Title = "Kill All", Content = k .. "/" .. n .. " killed", Type = "warning" }) end
        end)
    end })
    KillBox:CreateButton({ Name = "Void Target", Desc = "Void selected", Callback = function()
        if S.killInProgress then notify({ Title = "Void", Content = "Busy", Type = "warning" }) return end
        if not S.target then return end
        task.spawn(function() killSmart(S.target, 0.03) end)
    end })
    KillBox:CreateButton({ Name = "Bring Target", Desc = "Smart bring", Callback = function()
        if S.killInProgress then notify({ Title = "Bring", Content = "Busy", Type = "warning" }) return end
        if not S.target then return end
        task.spawn(function()
            local ok = bringSmart(S.target)
            notify({ Title = "Bring", Content = ok and (S.target.Name .. " brought") or "Failed", Type = ok and "success" or "warning" })
        end)
    end })
    KillBox:CreateButton({ Name = "TP to Target", Desc = "TP near target", Callback = function()
        local t = S.target
        local r = getHRP()
        if t and t.Character and r then
            local tr = t.Character:FindFirstChild("HumanoidRootPart")
            if tr then r.CFrame = tr.CFrame * CFrame.new(0, 0, 4) end
        end
    end })
    KillBox:CreateButton({ Name = "Kill Self", Desc = "Reset", Callback = function()
        local h = getHum()
        if h then h.Health = 0 end
    end })

    local LogBox = KillTab:CreateGroupbox({ Name = "Kill Log", Side = "Right" })
    LogBox:CreateButton({ Name = "Show Last Log", Desc = "Last status", Callback = function()
        notify({ Title = "Kill Log", Content = S.lastLog ~= "" and S.lastLog or "(empty)", Type = "info", Duration = 10 })
    end })
    LogBox:CreateButton({ Name = "Show Full Log", Desc = "All logs", Callback = function()
        local txt = #S.killLog > 0 and table.concat(S.killLog, "\n") or "(empty)"
        notify({ Title = "Kill Log (" .. #S.killLog .. ")", Content = txt, Type = "info", Duration = 15 })
    end })
    LogBox:CreateButton({ Name = "Clear Log", Desc = "Reset log", Callback = function()
        table.clear(S.killLog)
        S.lastLog = ""
        notify({ Title = "Log", Content = "Cleared", Type = "success" })
    end })

    local AvRefresh = AvatarTab:CreateGroupbox({ Name = "Refresh / Copy", Side = "Left" })
    AvRefresh:CreateButton({ Name = "Refresh Character", Desc = "Reload avatar", Callback = function() refreshCharacter() end })
    AvRefresh:CreateButton({ Name = "Copy Body Colors", Desc = "Copy colors", Callback = function()
        if not S.target then notify({ Title = "Copy", Content = "Select target", Type = "warning" }) return end
        local ok, err = copyBodyColors(S.target)
        notify({ Title = "Copy Colors", Content = ok and "Applied" or tostring(err), Type = ok and "success" or "error" })
    end })
    AvRefresh:CreateButton({ Name = "Copy Full Avatar", Desc = "Copy with progress", Callback = function()
        if not S.target then notify({ Title = "Copy", Content = "Select target", Type = "warning" }) return end
        task.spawn(function() copyFullAvatar(S.target) end)
    end })

    local AvItems = AvatarTab:CreateGroupbox({ Name = "Items", Side = "Right" })
    local function itemBtn(label, id)
        AvItems:CreateButton({ Name = label, Desc = "Wear item", Callback = function()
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

    local AvChars = AvatarTab:CreateGroupbox({ Name = "Characters", Side = "Left" })
    local function charBtn(label, parts, name)
        AvChars:CreateButton({ Name = label, Desc = "Apply character", Callback = function()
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

    local AvHorror = AvatarTab:CreateGroupbox({ Name = "Horror Skins", Side = "Right" })
    local function horrorBtn(label, id)
        AvHorror:CreateButton({ Name = label, Desc = "Wear horror", Callback = function()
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

    local HouseBox = HouseTab:CreateGroupbox({ Name = "House Controls", Side = "Left" })
    HouseBox:CreateButton({ Name = "Curtains (Open/Close)", Desc = "Toggle curtains", Callback = function() houseAction("Curtains") end })
    HouseBox:CreateButton({ Name = "Lock/Unlock Doors", Desc = "Toggle doors", Callback = function() houseAction("LockDoors") end })
    HouseBox:CreateButton({ Name = "Garage Door", Desc = "Toggle garage", Callback = function() houseAction("GarageDoor") end })
    HouseBox:CreateButton({ Name = "Fire ON", Desc = "Enable fire", Callback = function() houseAction("PlayerWantsFireOnFirePassNotShowingAnyone") end })
    HouseBox:CreateButton({ Name = "Sell House", Desc = "Sell current", Callback = function() houseChoice("PlayerSellHouse") end })
    HouseBox:CreateButton({ Name = "Remove House Ban", Desc = "Attempt unban", Callback = function()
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
    HouseBox:CreateToggle({ Name = "Auto Unban House", Desc = "Every 3s", Flag = "autoUnban", CurrentValue = S.autoUnban, Callback = function(v)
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
    end })

    local HouseColor = HouseTab:CreateGroupbox({ Name = "House Color", Side = "Right" })
    local hcolBtns = {
        {"Red", Color3.new(1, 0, 0.05)},
        {"Orange", Color3.new(1, 0.5, 0)},
        {"Yellow", Color3.new(1, 0.97, 0.06)},
        {"Green", Color3.new(0, 1, 0.19)},
        {"Cyan", Color3.new(0.07, 1, 0.95)},
        {"Blue", Color3.new(0, 0.19, 1)},
        {"Purple", Color3.new(0.53, 0, 1)},
        {"Pink", Color3.new(1, 0, 0.72)},
        {"White", Color3.new(1, 1, 1)},
        {"Black", Color3.new(0, 0, 0)},
    }
    for _, c in ipairs(hcolBtns) do
        HouseColor:CreateButton({ Name = "House: " .. c[1], Desc = "Set house color", Callback = function()
            local ok = houseColorAction(c[2])
            if ok then notify({ Title = "House Color", Content = c[1], Type = "success" }) end
        end })
    end
    HouseColor:CreateToggle({ Name = "Rainbow House", Desc = "Auto cycle colors", Flag = "rainbowHouse", CurrentValue = S.rainbowHouse, Callback = function(v)
        S.rainbowHouse = v
        if v then
            task.spawn(function()
                while S.rainbowHouse do
                    S.rainIdxHouse = (S.rainIdxHouse % #RAINBOW_COLS) + 1
                    houseColorAction(RAINBOW_COLS[S.rainIdxHouse])
                    task.wait(0.1)
                end
            end)
        end
    end })

    local MusicCust = MusicTab:CreateGroupbox({ Name = "Car Music", Side = "Left" })
    local carMusicId = ""
    MusicCust:CreateInput({ Name = "Car Music ID", Desc = "Paste ID", Default = "", Callback = function(v) carMusicId = v end })
    MusicCust:CreateButton({ Name = "Play Car Music", Desc = "Play custom", Callback = function()
        if carMusicId ~= "" then playCarMusic(carMusicId) end
    end })

    local HouseMusic = MusicTab:CreateGroupbox({ Name = "House Music", Side = "Right" })
    local houseMusicId = ""
    HouseMusic:CreateInput({ Name = "House Music ID", Desc = "Paste ID", Default = "", Callback = function(v) houseMusicId = v end })
    HouseMusic:CreateButton({ Name = "Play House Music", Desc = "Play custom", Callback = function()
        if houseMusicId ~= "" then playHouseMusic(houseMusicId) end
    end })

    local GunSong = MusicTab:CreateGroupbox({ Name = "Gun Song", Side = "Left" })
    local gunSongId = ""
    GunSong:CreateInput({ Name = "Gun Song ID", Desc = "Paste ID", Default = "", Callback = function(v) gunSongId = v end })
    GunSong:CreateButton({ Name = "Play via Gun", Desc = "Needs Sniper", Callback = function()
        if gunSongId == "" then return end
        task.spawn(function()
            local ok = giveSelfTool("Sniper")
            if not ok then notify({ Title = "Gun Song", Content = "Cannot get Sniper", Type = "error" }) return end
            task.wait(0.15)
            equipTool("Sniper")
            task.wait(0.1)
            local c = getChar()
            local sniper = c and c:FindFirstChild("Sniper")
            local handle = sniper and sniper:FindFirstChild("Handle")
            if handle then
                playGunSong(handle, gunSongId)
                notify({ Title = "Gun Song", Content = "Playing", Type = "success" })
            else
                notify({ Title = "Gun Song", Content = "No Sniper handle", Type = "error" })
            end
        end)
    end })

    local MusicSiren = MusicTab:CreateGroupbox({ Name = "Sirens", Side = "Right" })
    local function musicBtn(box, label, id, isHouse)
        box:CreateButton({ Name = label, Desc = "Play audio", Callback = function()
            if isHouse then playHouseMusic(id) else playCarMusic(id) end
        end })
    end
    musicBtn(MusicSiren, "Sirene", "530137633")
    musicBtn(MusicSiren, "Siren Head", "5681392704")
    musicBtn(MusicSiren, "Alert", "1001651643")
    musicBtn(MusicSiren, "Nuke Siren", "6525690145")
    musicBtn(MusicSiren, "WarGames", "4526853870")

    local MusicSongs = MusicTab:CreateGroupbox({ Name = "Songs", Side = "Left" })
    musicBtn(MusicSongs, "Moskau", "135055100")
    musicBtn(MusicSongs, "Darkie", "7886361473")
    musicBtn(MusicSongs, "2 Guns", "17422075096")
    musicBtn(MusicSongs, "Bomba", "6896306675")
    musicBtn(MusicSongs, "Mafia", "6674211522")

    local MusicScary = MusicTab:CreateGroupbox({ Name = "Scary / Funny", Side = "Right" })
    musicBtn(MusicScary, "Torture Scream", "147758746")
    musicBtn(MusicScary, "Scary Scream", "8325519723")
    musicBtn(MusicScary, "Kira Laugh", "6189662330")
    musicBtn(MusicScary, "Demon Song", "3441003140")
    musicBtn(MusicScary, "Coca Cola", "7944055563")
    musicBtn(MusicScary, "Funny Scream", "9094639541")

    local ProtCore = ProtectTab:CreateGroupbox({ Name = "Core", Side = "Left" })
    local ProtAdv = ProtectTab:CreateGroupbox({ Name = "Advanced", Side = "Right" })
    local function syncProtect()
        local anyOn = S.antiVoid or S.antiFling or S.antiSit or S.antiTP or S.antiRagdoll or S.antiFreeze or S.antiInvis or S.antiBring or S.antiCar or S.antiBug or S.antiKick or S.antiJump
        setLoop("protect", anyOn, RunService.Heartbeat, function()
            local r = getHRP()
            if not r then return end
            local h = getHum()
            local now = os.clock()
            if S.antiVoid and r.Position.Y < -60 and not S.killInProgress and now > (S.allowVoid or 0) then
                r.CFrame = CFrame.new(0, 65, 0)
                r.AssemblyLinearVelocity = Vector3.zero
            end
            if S.antiFling and not S.killInProgress then
                local v = r.AssemblyLinearVelocity
                if v.Magnitude > 350 then r.AssemblyLinearVelocity = v * 0.04 end
            end
            if S.antiSit and h and h.Sit and not S.killInProgress then h.Sit = false end
            if S.antiRagdoll and h and h.PlatformStand then pcall(function() h.PlatformStand = false end) end
            if S.antiFreeze and r.Anchored and not S.killInProgress then r.Anchored = false end
            if S.antiInvis and not S.inv then
                local c = getChar()
                if c then
                    for _, d in ipairs(c:GetDescendants()) do
                        if (d:IsA("BasePart") or d:IsA("Decal")) and d.LocalTransparencyModifier > 0.5 then d.LocalTransparencyModifier = 0 end
                    end
                end
            end
            if S.antiCar and not S.killInProgress then
                local v = r.AssemblyLinearVelocity
                if v.Magnitude > 450 then r.AssemblyLinearVelocity = Vector3.zero end
            end
            if S.antiBug and h and h.Health < h.MaxHealth * 0.5 then pcall(function() h.Health = h.MaxHealth end) end
            if S.antiKick and h and h.Health <= 0 then pcall(function() h.Health = h.MaxHealth end) end
            if S.antiJump and h then pcall(function() h.UseJumpPower = true h.JumpPower = 0 end)
            elseif S.antiJump == false and S.jump and h then pcall(function() h.UseJumpPower = true h.JumpPower = S.jmp end) end
            if (S.antiTP or S.antiBring) and not S.killInProgress then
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
    ProtCore:CreateToggle({ Name = "Anti-Void", Desc = "Recover from void", Flag = "antiVoid", CurrentValue = S.antiVoid, Callback = function(v) S.antiVoid = v syncProtect() end })
    ProtCore:CreateToggle({ Name = "Anti-Fling", Desc = "Stop fling", Flag = "antiFling", CurrentValue = S.antiFling, Callback = function(v) S.antiFling = v syncProtect() end })
    ProtCore:CreateToggle({ Name = "Anti-Sit", Desc = "Prevent forced seat", Flag = "antiSit", CurrentValue = S.antiSit, Callback = function(v) S.antiSit = v syncProtect() end })
    ProtCore:CreateToggle({ Name = "Anti-Ragdoll", Desc = "Clear PlatformStand", Flag = "antiRagdoll", CurrentValue = S.antiRagdoll, Callback = function(v) S.antiRagdoll = v syncProtect() end })
    ProtCore:CreateToggle({ Name = "Anti-Freeze", Desc = "Unanchor root", Flag = "antiFreeze", CurrentValue = S.antiFreeze, Callback = function(v) S.antiFreeze = v syncProtect() end })
    ProtCore:CreateToggle({ Name = "Anti-Jump", Desc = "Disable jump", Flag = "antiJump", CurrentValue = S.antiJump, Callback = function(v)
        S.antiJump = v
        local h = getHum()
        if h then
            if v then pcall(function() h.UseJumpPower = true h.JumpPower = 0 end)
            else pcall(function() h.UseJumpPower = true h.JumpPower = S.jmp end) end
        end
        syncProtect()
    end })
    ProtCore:CreateToggle({ Name = "Anti-Kick (metatable)", Desc = "Block Kick", Flag = "antiKick", CurrentValue = S.antiKick, Callback = function(v)
        S.antiKick = v
        if S.antiKickHooked or not v then syncProtect() return end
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
        if okHook then S.antiKickHooked = true end
        syncProtect()
    end })
    ProtCore:CreateToggle({ Name = "Anti-AFK", Desc = "Prevent AFK kick", Flag = "antiAfk", CurrentValue = S.antiAfk, Callback = function(v) S.antiAfk = v end })
    ProtAdv:CreateToggle({ Name = "Anti-Car", Desc = "Stop car velocity", Flag = "antiCar", CurrentValue = S.antiCar, Callback = function(v) S.antiCar = v syncProtect() end })
    ProtAdv:CreateToggle({ Name = "Anti-Bug (Auto-Heal)", Desc = "Heal below 50%", Flag = "antiBug", CurrentValue = S.antiBug, Callback = function(v) S.antiBug = v syncProtect() end })
    ProtAdv:CreateToggle({ Name = "Anti-TP", Desc = "Block forced TP", Flag = "antiTP", CurrentValue = S.antiTP, Callback = function(v) S.antiTP = v syncProtect() end })
    ProtAdv:CreateToggle({ Name = "Anti-Bring", Desc = "Block bring", Flag = "antiBring", CurrentValue = S.antiBring, Callback = function(v) S.antiBring = v syncProtect() end })
    ProtAdv:CreateToggle({ Name = "Anti-Invisible", Desc = "Force visible", Flag = "antiInvis", CurrentValue = S.antiInvis, Callback = function(v) S.antiInvis = v syncProtect() end })
    ProtAdv:CreateButton({ Name = "Reset Character", Desc = "Respawn", Callback = function()
        local h = getHum()
        if h then h.Health = 0 end
    end })

    local ServerBox = MiscTab:CreateGroupbox({ Name = "Server", Side = "Left" })
    ServerBox:CreateButton({ Name = "Rejoin Server", Desc = "Teleport same server", Callback = function()
        pcall(function() TS:Teleport(game.PlaceId, LP) end)
        notify({ Title = "Rejoin", Content = "Teleporting...", Type = "info" })
    end })
    ServerBox:CreateInput({ Name = "Spam Message", Desc = "Text to spam", Default = "", Callback = function(v) S.spamTxt = v end })
    ServerBox:CreateToggle({ Name = "Chat Spam", Desc = "Repeated send", Flag = "spam", CurrentValue = S.spam, Callback = function(v)
        S.spam = v
        if v then
            task.spawn(function()
                while S.spam do
                    if S.spamTxt ~= "" then
                        pcall(function()
                            local evt = RS:FindFirstChild("DefaultChatSystemChatEvents")
                            if evt then
                                local req = evt:FindFirstChild("SayMessageRequest")
                                if req then req:FireServer(S.spamTxt, "All") return end
                            end
                        end)
                    end
                    task.wait(S.spamD or 3)
                end
            end)
        end
    end })
    ServerBox:CreateSlider({ Name = "Spam Delay", Desc = "Seconds", Min = 1, Max = 10, Default = S.spamD, Callback = function(v) S.spamD = v end })
    ServerBox:CreateButton({ Name = "Fix Movement", Desc = "Reset broken", Callback = function()
        local h, r = getHum(), getHRP()
        if h then pcall(function() h.PlatformStand = false h.WalkSpeed = 16 h.UseJumpPower = true h.JumpPower = 50 h.AutoRotate = true end) end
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
    ServerBox:CreateToggle({ Name = "Shiftlock", Desc = "Toggle camera lock", Flag = "shiftlock", CurrentValue = S.shiftlock, Callback = function(v) doShiftlock(v) end })
    ServerBox:CreateToggle({ Name = "Shiftlock Button", Desc = "On-screen button", Flag = "shiftlockBtn", CurrentValue = true, Callback = function(v)
        if v then createShiftlockButton()
        else
            if shiftlockUI and shiftlockUI.sg then pcall(function() shiftlockUI.sg:Destroy() end) end
            shiftlockUI = nil
        end
    end })
    ServerBox:CreateButton({ Name = "Unload / Destroy", Desc = "Remove hub", Callback = function()
        if _G.ApexBH_Cleanup then pcall(_G.ApexBH_Cleanup) end
    end })

    local LagBox = MiscTab:CreateGroupbox({ Name = "Lag Server", Side = "Right" })
    LagBox:CreateButton({ Name = "Lag Server (ONCE)", Desc = "Spam car spawns once", Callback = function()
        task.spawn(function()
            local cars = getCarSpawnRemote()
            if not cars then notify({ Title = "Lag", Content = "Car remote missing", Type = "error" }) return end
            notify({ Title = "Lag", Content = "Lagging... (risk: kick)", Type = "warning" })
            for _, veh in ipairs(VEHICLES) do
                pcall(function() cars:FireServer("PickingCar", veh) end)
                task.wait(0.1)
            end
            notify({ Title = "Lag", Content = "Done (1 cycle)", Type = "success" })
        end)
    end })
    LagBox:CreateToggle({ Name = "Continuous Lag", Desc = "WARNING: high kick risk", Flag = "lagServer", CurrentValue = S.lagServer, Callback = function(v)
        S.lagServer = v
        if v then
            notify({ Title = "Lag", Content = "Continuous lag active - high kick risk", Type = "warning", Duration = 4 })
            task.spawn(function()
                while S.lagServer do
                    local cars = getCarSpawnRemote()
                    if cars then
                        for _, veh in ipairs(VEHICLES) do
                            if not S.lagServer then break end
                            pcall(function() cars:FireServer("PickingCar", veh) end)
                            task.wait(0.15)
                        end
                    end
                    task.wait(0.2)
                end
            end)
        end
    end })

    local SelfTools = MiscTab:CreateGroupbox({ Name = "Self Tools", Side = "Left" })
    local selfDropdown = SelfTools:CreateDropdown({ Name = "Pick Tool", Desc = "Get for yourself", Options = SELF_TOOLS, Default = "Couch", Callback = function(v)
        S.selectedTool = tostring(v)
    end })
    SelfTools:CreateButton({ Name = "Give Tool", Desc = "Spawn selected tool", Callback = function()
        local name = S.selectedTool or "Couch"
        local ok, err = giveSelfTool(name)
        notify({ Title = "Tool", Content = ok and name or tostring(err), Type = ok and "success" or "error" })
    end })
    SelfTools:CreateButton({ Name = "Get Taser", Desc = "Quick spawn", Callback = function()
        local ok, err = giveSelfTool("Taser")
        notify({ Title = "Tool", Content = ok and "Taser" or tostring(err), Type = ok and "success" or "error" })
    end })
    SelfTools:CreateButton({ Name = "Get BankKeyCard", Desc = "Quick spawn", Callback = function()
        local ok, err = giveSelfTool("BankKeyCard")
        notify({ Title = "Tool", Content = ok and "KeyCard" or tostring(err), Type = ok and "success" or "error" })
    end })
    SelfTools:CreateButton({ Name = "Get Bomb", Desc = "Quick spawn", Callback = function()
        local ok, err = giveSelfTool("Bomb")
        notify({ Title = "Tool", Content = ok and "Bomb" or tostring(err), Type = ok and "success" or "error" })
    end })

    local AssetToolsBox = MiscTab:CreateGroupbox({ Name = "Asset Tools (URL)", Side = "Right" })
    AssetToolsBox:CreateDropdown({ Name = "Asset Tool", Desc = "Give asset URL tool", Options = ASSET_TOOL_NAMES, Default = "Money", Callback = function(v) S.selectedAsset = tostring(v) end })
    AssetToolsBox:CreateButton({ Name = "Give Asset to Me", Desc = "Self", Callback = function()
        local key = S.selectedAsset or "Money"
        local ok, err = giveAssetTool(LP, key)
        notify({ Title = "Asset Tool", Content = ok and ("Sent " .. key) or tostring(err), Type = ok and "success" or "error" })
    end })
    AssetToolsBox:CreateButton({ Name = "Give Asset to All", Desc = "Everyone", Callback = function()
        local key = S.selectedAsset or "Money"
        for _, p in ipairs(Players:GetPlayers()) do
            giveAssetTool(p, key)
            task.wait(0.05)
        end
        notify({ Title = "Asset Tool", Content = "Sent " .. key .. " to all", Type = "success" })
    end })

    local UISettingsBox = MiscTab:CreateGroupbox({ Name = "UI Settings", Side = "Left" })
    UISettingsBox:CreateSlider({ Name = "Window Width", Desc = "Width px", Min = 400, Max = 1400, Default = S.winWidth, Callback = function(v)
        S.winWidth = v
        local ok, src = applyWindowSize(v, S.winHeight)
        if not ok then notify({ Title = "UI", Content = "Resize failed: " .. tostring(src), Type = "warning", Duration = 3 }) end
    end })
    UISettingsBox:CreateSlider({ Name = "Window Height", Desc = "Height px", Min = 300, Max = 1000, Default = S.winHeight, Callback = function(v)
        S.winHeight = v
        local ok, src = applyWindowSize(S.winWidth, v)
        if not ok then notify({ Title = "UI", Content = "Resize failed: " .. tostring(src), Type = "warning", Duration = 3 }) end
    end })
    UISettingsBox:CreateSlider({ Name = "UI Scale", Desc = "Proportional", Min = 0.5, Max = 1.5, Default = S.uiScale, Callback = function(v)
        S.uiScale = v
        local ok, src = applyUIScale(v)
        if not ok then notify({ Title = "UI", Content = "Scale failed: " .. tostring(src), Type = "warning", Duration = 3 }) end
    end })
    UISettingsBox:CreateButton({ Name = "Fit to Screen", Desc = "Auto-size", Callback = function()
        local w, h = fitToScreen()
        S.winWidth = w S.winHeight = h
        applyWindowSize(w, h)
        notify({ Title = "UI", Content = "Fitted: " .. w .. "x" .. h, Type = "success" })
    end })
    UISettingsBox:CreateButton({ Name = "Reset UI Size", Desc = "860x640", Callback = function()
        S.winWidth = 860 S.winHeight = 640 S.uiScale = 1.0
        applyWindowSize(860, 640)
        applyUIScale(1.0)
        notify({ Title = "UI", Content = "Reset", Type = "success" })
    end })

    local CarsBox = CarsTab:CreateGroupbox({ Name = "Spawn Vehicles", Side = "Left" })
    for _, veh in ipairs(VEHICLES) do
        CarsBox:CreateButton({ Name = veh, Desc = "Spawn " .. veh, Callback = function()
            local ok = spawnVehicle(veh)
            notify({ Title = "Car", Content = ok and ("Spawned " .. veh) or "Failed", Type = ok and "success" or "error" })
        end })
    end

    local CarColorBox = CarsTab:CreateGroupbox({ Name = "Car Color", Side = "Right" })
    local ccolBtns = {
        {"Red", Color3.new(1, 0, 0.05)}, {"Orange", Color3.new(1, 0.5, 0)},
        {"Yellow", Color3.new(1, 0.97, 0.06)}, {"Green", Color3.new(0, 1, 0.19)},
        {"Cyan", Color3.new(0.07, 1, 0.95)}, {"Blue", Color3.new(0, 0.19, 1)},
        {"Purple", Color3.new(0.53, 0, 1)}, {"Pink", Color3.new(1, 0, 0.72)},
        {"White", Color3.new(1, 1, 1)}, {"Black", Color3.new(0, 0, 0)},
    }
    for _, c in ipairs(ccolBtns) do
        CarColorBox:CreateButton({ Name = "Car: " .. c[1], Desc = "Set car color", Callback = function()
            local ok = carColorAction(c[2])
            if ok then notify({ Title = "Car Color", Content = c[1], Type = "success" }) end
        end })
    end
    CarColorBox:CreateToggle({ Name = "Rainbow Car", Desc = "Auto cycle", Flag = "rainbowCar", CurrentValue = S.rainbowCar, Callback = function(v)
        S.rainbowCar = v
        if v then
            task.spawn(function()
                while S.rainbowCar do
                    S.rainIdxCar = (S.rainIdxCar % #RAINBOW_COLS) + 1
                    carColorAction(RAINBOW_COLS[S.rainIdxCar])
                    task.wait(0.1)
                end
            end)
        end
    end })

    local TagsBox = TagsTab:CreateGroupbox({ Name = "Job Tags", Side = "Left" })
    local customTag = "APEX"
    TagsBox:CreateInput({ Name = "Custom Text", Desc = "Shown on tag", Default = "APEX", Callback = function(v) customTag = v ~= "" and v or "APEX" end })
    local tagDropdown = TagsBox:CreateDropdown({ Name = "Select Tag", Desc = "Job icon", Options = TAG_NAMES, Default = "Admin 1", Callback = function(v) S.selectedTag = tostring(v) end })
    TagsBox:CreateButton({ Name = "Apply Tag", Desc = "Give job with icon", Callback = function()
        local name = S.selectedTag or "Admin 1"
        local id = TAG_MAP[name]
        if not id then notify({ Title = "Tags", Content = "Unknown tag", Type = "error" }) return end
        local ok = giveJob(id, customTag, true)
        notify({ Title = "Tags", Content = ok and ("Applied " .. name) or "Failed", Type = ok and "success" or "error" })
    end })
    TagsBox:CreateInput({ Name = "Custom Image ID", Desc = "Custom tag icon", Default = "", Callback = function(v) S.customTagId = v end })
    TagsBox:CreateButton({ Name = "Apply Custom Tag", Desc = "Use custom ID", Callback = function()
        if not S.customTagId or S.customTagId == "" then return end
        local ok = giveJob(S.customTagId, customTag, true)
        notify({ Title = "Tags", Content = ok and "Custom applied" or "Failed", Type = ok and "success" or "error" })
    end })
    TagsBox:CreateButton({ Name = "Remove Tag", Desc = "Back to normal", Callback = function()
        local ok = giveJob("0", "Player", true)
        notify({ Title = "Tags", Content = ok and "Removed" or "Failed", Type = ok and "success" or "error" })
    end })
end)

if not okUI then
    warn("[APEX] UI build failed: " .. tostring(errUI))
    notify({ Title = "UI Error", Content = tostring(errUI), Type = "error", Duration = 15 })
    return
end

pcall(createShiftlockButton)

addConn(UIS.JumpRequest:Connect(function()
    if S.antiJump then return end
    if S.infJump then
        local h = getHum()
        if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end))

addConn(UIS.TouchStarted:Connect(function(t, gpe)
    if not S.followCam then return end
    local cam = workspace.CurrentCamera
    if not cam then return end
    local vp = cam.ViewportSize
    if t.Position.X < vp.X * 0.4 and t.Position.Y > vp.Y * 0.5 then return end
    S.touchState[t] = { lastPos = t.Position }
end))

addConn(UIS.TouchMoved:Connect(function(t, gpe)
    if not S.followCam then return end
    local st = S.touchState[t]
    if not st then return end
    local delta = t.Position - st.lastPos
    st.lastPos = t.Position
    S.followAngle = S.followAngle - delta.X * 0.008
    S.followPitch = math.clamp(S.followPitch - delta.Y * 0.008, -0.5, 1.3)
end))

addConn(UIS.TouchEnded:Connect(function(t, gpe) S.touchState[t] = nil end))

addConn(LP.Idled:Connect(function()
    if S.antiAfk then
        pcall(function()
            VU:CaptureController()
            VU:ClickButton2(Vector2.new())
        end)
    end
end))

local function updateDropdowns()
    local opts = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then table.insert(opts, p.Name) end
    end
    if #opts == 0 then opts = {"(none)"} end
    if targetDropdown and targetDropdown.SetOptions then pcall(function() targetDropdown:SetOptions(opts) end) end
    if killTargetDropdown and killTargetDropdown.SetOptions then pcall(function() killTargetDropdown:SetOptions(opts) end) end
end

addConn(Players.PlayerAdded:Connect(function(pl)
    if pl == LP then return end
    task.delay(0.5, updateDropdowns)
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
        local entry = S.espCache[pl]
        if type(entry) == "table" then
            if entry.hl and entry.hl.Parent then pcall(function() entry.hl:Destroy() end) end
            if entry.bg and entry.bg.Parent then pcall(function() entry.bg:Destroy() end) end
            if entry.tracer and entry.tracer.Remove then pcall(function() entry.tracer:Remove() end) end
            if entry.boxLines then
                for _, ln in ipairs(entry.boxLines) do
                    if ln and ln.Remove then pcall(function() ln:Remove() end) end
                end
            end
        end
        S.espCache[pl] = nil
    end
    task.delay(0.5, updateDropdowns)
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
                if d:IsA("BasePart") or d:IsA("Decal") then pcall(function() d.LocalTransparencyModifier = 1 end) end
            end
        end
    end
    if S.fly then syncPlayerFly() end
    if S.esp then task.wait(0.3) espLoop() end
end))

_G.ApexBH_Cleanup = function()
    S.spam = false S.carFly = false S.fly = false S.freecam = false S.followCam = false
    S.esp = false S.glue = false S.headsit = false S.view = false S.inv = false S.rainbow = false
    S.speed = false S.jump = false S.antiVoid = false S.antiFling = false S.antiSit = false
    S.antiTP = false S.antiRagdoll = false S.antiFreeze = false S.antiInvis = false S.antiBring = false
    S.antiCar = false S.antiBug = false S.antiKick = false S.antiJump = false S.antiAfk = false
    S.autoUnban = false S.killInProgress = false S.noclip = false S.rainbowHouse = false
    S.rainbowCar = false S.lagServer = false S.loopJumpAll = false S.crosshair = false
    if S.noclipConn then pcall(function() S.noclipConn:Disconnect() end) S.noclipConn = nil end
    if S.unbanConn then pcall(function() S.unbanConn:Disconnect() end) S.unbanConn = nil end
    cleanupFly()
    pcall(function()
        local cam = workspace.CurrentCamera
        if cam and cam.CameraType == Enum.CameraType.Scriptable then
            cam.CameraType = Enum.CameraType.Custom
            local h = getHum()
            if h then cam.CameraSubject = h end
        end
    end)
    destroyAllESP()
    if S.crosshairLines then
        for _, ln in ipairs(S.crosshairLines) do
            if ln and ln.Remove then pcall(function() ln:Remove() end) end
        end
        S.crosshairLines = nil
    end
    if shiftlockUI and shiftlockUI.sg then pcall(function() shiftlockUI.sg:Destroy() end) end
    shiftlockUI = nil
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
    pcall(function() if winResize.uiscale and winResize.uiscale.Parent then winResize.uiscale:Destroy() end end)
    pcall(function()
        if type(Airflow.Destroy) == "function" then Airflow:Destroy()
        elseif type(Window.Destroy) == "function" then Window:Destroy() end
    end)
    _G.ApexBH_Cleanup = nil
end

notify({
    Title = "APEX HUB",
    Content = "v9.2 Loaded - " .. LP.Name,
    Duration = 4,
    Type = "success",
})