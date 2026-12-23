if _G.ApexBH_Cleanup then pcall(_G.ApexBH_Cleanup) end
pcall(function() workspace.FallenPartsDestroyHeight = -math.huge end)
pcall(function() game:GetService("Players").LocalPlayer.DevEnableMouseLock = true end)

local Airflow
do
    local urls = {
        "https://raw.githubusercontent.com/bobloscript/Robly_Airflow/main/Source.luau",
        "https://raw.githubusercontent.com/PookiePepelsss/Airflow-UI/refs/heads/main/Source.luau",
    }
    for _, u in ipairs(urls) do
        local ok, lib = pcall(function() return loadstring(game:HttpGet(u))() end)
        if ok and type(lib) == "table" and type(lib.CreateWindow) == "function" then Airflow = lib break end
    end
    if not Airflow then error("Airflow load failed") end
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

local VOID_SEAT = CFrame.new(9999, -450, 9999)
local VOID_BUS = Vector3.new(145.51, -374.09, 21.58)
local FLY_BASE = 200

local KillTools = {"Couch", "Bomb", "Bus", "Ball", "Chair", "Bench", "Stretcher"}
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
local TAG_NAMES, TAG_MAP = {}, {}
for _, t in ipairs(TAGS) do table.insert(TAG_NAMES, t[1]) TAG_MAP[t[1]] = t[2] end
local RAINBOW_COLS = {Color3.new(1,0,0.05),Color3.new(1,0,0.72),Color3.new(0.53,0,1),Color3.new(0,0.19,1),Color3.new(0.07,1,0.95),Color3.new(0,1,0.19),Color3.new(1,0.97,0.06)}
local BODY_RGB_NAMES = {"Bright red","Lime green","Bright blue","Bright yellow","Bright cyan","Hot pink","Royal purple"}
local HAIR_COLS = {Color3.new(1,1,0),Color3.new(0,0,1),Color3.new(1,0,1),Color3.new(1,1,1),Color3.new(0,1,0),Color3.new(0.5,0,1),Color3.new(1,0.647,0),Color3.new(0,1,1)}

local S = {
    spd=16, speed=false, jmp=50, jump=false, infJump=false,
    noclip=false, noclipConn=nil, savedPos=nil,
    fly=false, flySpd=1,
    freecam=false, camSpd=30,
    carFly=false, carSpd=80, carRoot=nil,
    followCam=false, followDist=18, followHeight=5, followAngle=0, followPitch=0.35, followSmooth=0.15, lastCamFocus=nil,
    target=nil, view=false, glue=false, headsit=false,
    esp=false, espCol=Color3.fromRGB(255,80,80), espName=true, espDist=true, espHealth=true,
    espTracers=false, espBox=true, espVis=false, crosshair=false,
    rainbowBody=false, rainbowBodyT=0, rainbowHair=false,
    rainbowHouse=false, rIdxH=0, rainbowCar=false, rIdxC=0,
    fullbright=false, shaders=false, fpsBoost=false, inv=false, fpsDisabled={},
    antiVoid=false, antiFling=false, antiSit=false, antiTP=false,
    antiRagdoll=false, antiFreeze=false, antiInvis=false, antiBring=false,
    antiCar=false, antiBug=false, antiKick=false, antiJump=false, antiKickHooked=false,
    antiAfk=false, spam=false, spamTxt="", spamD=3,
    shiftlock=false,
    lagServer=false, loopJumpAll=false,
    origAmbient=Light.Ambient, origOutdoor=Light.OutdoorAmbient, origBrightness=Light.Brightness,
    espCache={}, lastSafePos=nil, lastSafeTime=nil,
    killLog={}, lastLog="", killMethod="Couch Sweep Void", killTool="Bomb",
    killInProgress=false, allowVoid=0,
    selectedTag="Admin 1", selectedAsset="Money", selectedTool="Couch",
    winW=860, winH=640, uiScale=1.0, touchState={},
    flingActive=false, flingBusActive=false, flingBoatActive=false,
    dupeCouchActive=false,
}

local conns, loops = {}, {}
local function addConn(c) table.insert(conns, c) return c end
local function setLoop(name, on, ev, fn)
    if on and not loops[name] and ev and fn then loops[name] = ev:Connect(fn)
    elseif not on and loops[name] then loops[name]:Disconnect() loops[name] = nil end
end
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

local Controls
do
    task.spawn(function()
        for _ = 1, 30 do
            local ps = LP:FindFirstChild("PlayerScripts")
            if ps then
                local pm = ps:FindFirstChild("PlayerModule")
                if not pm then local ok, res = pcall(function() return ps:WaitForChild("PlayerModule", 1) end) if ok then pm = res end end
                if pm then
                    local ok, mod = pcall(function() return require(pm) end)
                    if ok and mod then
                        local ok2, c = pcall(function() return mod:GetControls() end)
                        if ok2 and c then Controls = c break end
                    end
                end
            end
            task.wait(0.5)
        end
    end)
end

task.spawn(function()
    task.wait(0.5)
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
        for _, n in ipairs({"APEX_Vel","APEX_Gyro","APEX_CarVel"}) do
            local o = r:FindFirstChild(n)
            if o then pcall(function() o:Destroy() end) end
        end
    end
    local tb = UIS:GetFocusedTextBox()
    if tb then pcall(function() tb:ReleaseFocus() end) end
end)

local rCache = {}
local function findRemote(name)
    local c = rCache[name]
    if c and c.Parent then return c end
    rCache[name] = nil
    for _, cn in ipairs({"RE","Remotes"}) do
        local ct = RS:FindFirstChild(cn)
        if ct then
            local r = ct:FindFirstChild(name)
            if r and (r:IsA("RemoteEvent") or r:IsA("RemoteFunction")) then rCache[name]=r return r end
        end
    end
    for _, d in ipairs(RS:GetDescendants()) do
        if d.Name == name and (d:IsA("RemoteEvent") or d:IsA("RemoteFunction")) then rCache[name]=d return d end
    end
    return nil
end
local function findRAny(names)
    for _, n in ipairs(names) do local r = findRemote(n) if r then return r end end
    return nil
end
local function getToolR() return findRAny({"1Too1l","Tools"}) end
local function getClearR() return findRemote("1Clea1rTool1s") end
local function getAvatarOrigR() return findRemote("1Avata1rOrigina1l") end
local function getHouseR() return findRAny({"1Player1sHous1e","PlayersHouse"}) end
local function getHouseChoiceR() return findRemote("1Player1sHous1eChoic1e") end
local function getClothesR() return findRemote("1Clothe1s") end
local function getCarR()
    local r = findRAny({"1Ca1r","Car"})
    if r then return r end
    local re = RS:FindFirstChild("RE")
    if re then
        for _, ch in ipairs(re:GetChildren()) do
            if ch:IsA("RemoteEvent") and ch.Name:lower():gsub("1","")=="car" and ch.Name~="1Player1sCa1r" then return ch end
        end
    end
    return nil
end
local function getCarMusicR() return findRAny({"1Player1sCa1r","PlayersCar"}) end
local function getJobR() return findRAny({"1Jo1b","Jobs"}) end
local function getTrigR() return findRAny({"1Playe1rTrigge1rEven1t","PlayerTriggerEvent","1PlayerTriggerEvent"}) end
local function getBodyColR() return findRemote("ChangeBodyColor") end
local function getBodyInvR() return findRemote("ChangeCharacterBody") end
local function getHairR() return findRemote("1Max1y") end
local function getLotBuildR()
    local rem = RS:FindFirstChild("Remotes")
    if rem then
        local d = rem:FindFirstChild("Lot:BuildProperty")
        if d then return d end
        local lot = rem:FindFirstChild("Lot")
        if lot then return lot:FindFirstChild("BuildProperty") end
    end
    return nil
end
local function getHousePickR() return findRemote("1Gettin1gHous1e") end

local function waitTool(name, timeout)
    local t = timeout or 1.5
    local st = tick()
    while tick() - st < t do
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
    local h = c:FindFirstChildOfClass("Humanoid")
    if not h then return false end
    if c:FindFirstChild(name) then return true end
    local bp = LP:FindFirstChild("Backpack")
    local t = bp and bp:FindFirstChild(name)
    if t then
        pcall(function() h:EquipTool(t) end)
        task.wait(0.1)
        local c2 = getChar()
        return c2 and c2:FindFirstChild(name) ~= nil
    end
    return false
end
local function giveTool(name)
    local r = getToolR()
    if not r then return false, "Tools missing" end
    local ok, err = pcall(function() r:InvokeServer("PickingTools", name) end)
    if not ok then return false, tostring(err) end
    task.wait(0.15)
    return waitTool(name, 1.2) and true or false, nil
end
local function clearTools()
    local r = getClearR()
    if not r then return false end
    pcall(function() r:FireServer("ClearAllTools") end)
    local bp = LP:FindFirstChild("Backpack")
    local c = getChar()
    local n = 0
    for _, cont in ipairs({bp, c}) do
        if cont then
            for _, t in ipairs(cont:GetChildren()) do
                if t:IsA("Tool") then
                    pcall(function() r:FireServer("PlayerWantsToDeleteTool", t.Name) end)
                    n = n + 1
                end
            end
        end
    end
    return true, n
end
local function setCharChange(parts, name)
    local r = getAvatarOrigR()
    if not r then return false end
    local ok, err = pcall(function() r:FireServer("CharacterChange", parts, name or "APEX") end)
    if not ok then return false, tostring(err) end
    task.delay(0.5, function()
        local r2 = getAvatarOrigR()
        if r2 then pcall(function() r2:FireServer("OCA") end) end
    end)
    return true
end
local function refreshChar()
    local r = getAvatarOrigR()
    if not r then return false end
    return pcall(function() r:FireServer("OCA") end)
end
local function houseAct(a, ...)
    local r = getHouseR()
    if not r then return false end
    local args = {...}
    return pcall(function() r:FireServer(a, unpack(args)) end)
end
local function houseChoice(a)
    local r = getHouseChoiceR()
    if not r then return false end
    return pcall(function() r:FireServer(a) end)
end
local function clothesAct(a, v)
    local r = getClothesR()
    if not r then return false end
    return pcall(function() r:FireServer(a, v) end)
end
local function carColor(c)
    local r = getCarMusicR()
    if not r then return false end
    return pcall(function() r:FireServer("PickingCarColor", c) end)
end
local function houseColor(c)
    local r = getHouseR()
    if not r then return false end
    return pcall(function() r:FireServer("PickingHouseColor", c) end)
end
local function playCarMusic(id)
    local r = getCarMusicR()
    if not r then return false end
    return pcall(function() r:FireServer("PickingCarMusicText", tostring(id)) end)
end
local function playHouseMusic(id)
    local r = getHouseR()
    if not r then return false end
    return pcall(function() r:FireServer("PickingHouseMusicText", tostring(id)) end)
end
local function giveJob(a, b, c)
    local r = getJobR()
    if not r then return false end
    return pcall(function() r:FireServer("GiveJobUIMenu", tostring(a), tostring(b), c ~= false) end)
end
local function jumpPlayer(pl)
    local r = getTrigR()
    if not r then return false end
    return pcall(function() r:FireServer("DropButtonStopAll", pl) end)
end
local function spawnVehicle(n)
    local r = getCarR()
    if not r then return false end
    return pcall(function() r:FireServer("PickingCar", n) end)
end
local function spawnBoat(n)
    local r = getCarR()
    if not r then return false end
    return pcall(function() r:FireServer("PickingBoat", n or "MilitaryBoatFree") end)
end
local function deleteVehicles()
    local r = getCarR()
    if not r then return false end
    return pcall(function() r:FireServer("DeleteAllVehicles") end)
end
local function banFromHouse(pl)
    local r = getTrigR()
    if not r or not pl or not pl.Character then return false end
    return pcall(function() r:FireServer("BanPlayerFromHouse", pl, pl.Character) end)
end
local function setBodyColor(name)
    local r = getBodyColR()
    if not r then return false end
    return pcall(function() r:FireServer(name) end)
end
local function setBodyInvis()
    local r = getBodyInvR()
    if not r then return false end
    return pcall(function() r:InvokeServer({{102344834840946, 70400527171038, 0, 0, 0, 0}}) end)
end
local function setHairColor(col)
    local r = getHairR()
    if not r then return false end
    return pcall(function() r:FireServer("ChangeHairColor2", col) end)
end

local function logKill(msg)
    local s = tostring(msg)
    S.lastLog = s
    table.insert(S.killLog, 1, string.format("[%s] %s", os.date("%H:%M:%S"), s))
    if #S.killLog > 25 then table.remove(S.killLog) end
    print("[APEX] " .. s)
end

local function killCouchSweep(target, fast)
    if S.killInProgress then return false end
    if not target or not target.Character then logKill("CS: no target") return false end
    local tChar = target.Character
    local tHum = tChar:FindFirstChildOfClass("Humanoid")
    local tRoot = tChar:FindFirstChild("HumanoidRootPart")
    if not tHum or not tRoot then logKill("CS: target no parts") return false end
    if tHum.Health <= 0 then logKill("CS: already dead") return true end
    local lc = getChar()
    local lRoot = lc and lc:FindFirstChild("HumanoidRootPart")
    if not lc or not lRoot then logKill("CS: local missing") return false end
    local original = lRoot.CFrame
    S.killInProgress = true
    clearTools()
    task.wait(0.2)
    local toolR = getToolR()
    if not toolR then S.killInProgress=false return false end
    pcall(function() toolR:InvokeServer("PickingTools", "Couch") end)
    local bp = LP:FindFirstChild("Backpack")
    local couch = bp and bp:WaitForChild("Couch", 2)
    if not couch then logKill("CS: couch missing") S.killInProgress=false return false end
    local s1, s2, h = couch:FindFirstChild("Seat1"), couch:FindFirstChild("Seat2"), couch:FindFirstChild("Handle")
    if not (s1 and s2 and h) then logKill("CS: parts missing") S.killInProgress=false return false end
    couch.Name = "Chaos.Couch"
    s1.Disabled = true
    s2.Disabled = true
    h.Name = "Handle "
    couch.Parent = lc
    task.wait(0.1)
    local bv = Instance.new("BodyVelocity")
    bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
    bv.P = 1250
    bv.Velocity = Vector3.zero
    bv.Parent = s1
    local success, deathEnd = false, tick() + 12
    local iters = fast and 20 or 35
    repeat
        for _ = 1, iters do
            if not tRoot or not tRoot.Parent or tHum.Health <= 0 or tick() > deathEnd then break end
            if tHum.Health <= 0 then success=true break end
            local pos = tRoot.Position + ((tRoot.AssemblyLinearVelocity or tRoot.Velocity) / 2)
            pcall(function() s1.CFrame = CFrame.new(pos) * CFrame.new(-2, 2, 0) end)
            task.wait()
        end
        if success or tick() > deathEnd or tHum.Sit then break end
        pcall(function() bv:Destroy() end)
        pcall(function() couch.Parent = bp end)
        task.wait()
        local hh = couch:FindFirstChild("Handle ")
        if hh then pcall(function() hh.Name = "Handle" end) end
        task.wait(0.2)
        pcall(function() couch.Parent = lc end)
        task.wait()
        pcall(function() couch.Parent = bp end)
        local h2 = couch:FindFirstChild("Handle")
        if h2 then pcall(function() h2.Name = "Handle " end) end
        task.wait(0.2)
        pcall(function() couch.Parent = lc end)
        bv = Instance.new("BodyVelocity")
        bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
        bv.P = 1250
        bv.Velocity = Vector3.zero
        bv.Parent = s1
    until tHum.Sit or success or tick() > deathEnd
    if not tHum.Sit and not success then
        pcall(function() bv:Destroy() end)
        pcall(function() couch.Parent = bp end)
        pcall(function() lRoot.CFrame = original end)
        S.killInProgress = false
        logKill("CS: never sat")
        return false
    end
    if not success then
        pcall(function() bv:Destroy() end)
        pcall(function() couch.Parent = bp end)
        pcall(function() s1.CFrame = VOID_SEAT end)
        pcall(function() s2.CFrame = VOID_SEAT end)
        pcall(function() couch.Parent = lc end)
        task.wait(0.1)
        pcall(function() couch.Parent = bp end)
        task.wait(2)
    end
    local dead = not tHum or tHum.Health <= 0
    pcall(function() if bv and bv.Parent then bv:Destroy() end end)
    pcall(function() lRoot.CFrame = original end)
    task.wait(0.3)
    S.killInProgress = false
    if dead then logKill("CS: killed "..target.Name) return true end
    logKill("CS: survived")
    return false
end

local function killSeatSweep(target, toolName)
    if S.killInProgress then return false end
    if not target or not target.Character then return false end
    local tChar = target.Character
    local tHum = tChar:FindFirstChildOfClass("Humanoid")
    local tRoot = tChar:FindFirstChild("HumanoidRootPart")
    if not tHum or not tRoot or tHum.Health <= 0 then return false end
    local lc, lRoot = getChar(), getHRP()
    if not lc or not lRoot then return false end
    local original = lRoot.CFrame
    S.killInProgress = true
    clearTools()
    task.wait(0.2)
    local toolR = getToolR()
    if not toolR then S.killInProgress=false return false end
    pcall(function() toolR:InvokeServer("PickingTools", toolName) end)
    local bp = LP:FindFirstChild("Backpack")
    local tool = bp and bp:WaitForChild(toolName, 2)
    if not tool then S.killInProgress=false return false end
    local seat, seat2
    for _, d in ipairs(tool:GetDescendants()) do
        if d:IsA("Seat") then
            if not seat then seat = d else seat2 = d break end
        end
    end
    local handle = tool:FindFirstChild("Handle")
    if not seat or not handle then logKill("SS: no seat in "..toolName) S.killInProgress=false return false end
    tool.Name = "Chaos.Seat"
    seat.Disabled = true
    if seat2 then seat2.Disabled = true end
    handle.Name = "Handle "
    tool.Parent = lc
    task.wait(0.1)
    local bv = Instance.new("BodyVelocity")
    bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
    bv.P = 1250
    bv.Velocity = Vector3.zero
    bv.Parent = seat
    local success, deathEnd = false, tick() + 12
    repeat
        for _ = 1, 35 do
            if not tRoot or not tRoot.Parent or tHum.Health <= 0 or tick() > deathEnd then break end
            if tHum.Health <= 0 then success=true break end
            local pos = tRoot.Position + ((tRoot.AssemblyLinearVelocity or tRoot.Velocity) / 2)
            pcall(function() seat.CFrame = CFrame.new(pos) * CFrame.new(-2, 2, 0) end)
            task.wait()
        end
        if success or tick() > deathEnd or tHum.Sit then break end
        pcall(function() bv:Destroy() end)
        pcall(function() tool.Parent = bp end)
        task.wait()
        local hh = tool:FindFirstChild("Handle ")
        if hh then pcall(function() hh.Name = "Handle" end) end
        task.wait(0.2)
        pcall(function() tool.Parent = lc end)
        task.wait()
        pcall(function() tool.Parent = bp end)
        local h2 = tool:FindFirstChild("Handle")
        if h2 then pcall(function() h2.Name = "Handle " end) end
        task.wait(0.2)
        pcall(function() tool.Parent = lc end)
        bv = Instance.new("BodyVelocity")
        bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
        bv.P = 1250
        bv.Velocity = Vector3.zero
        bv.Parent = seat
    until tHum.Sit or success or tick() > deathEnd
    if not tHum.Sit and not success then
        pcall(function() bv:Destroy() end)
        pcall(function() tool.Parent = bp end)
        pcall(function() lRoot.CFrame = original end)
        S.killInProgress = false
        logKill("SS: never sat")
        return false
    end
    if not success then
        pcall(function() bv:Destroy() end)
        pcall(function() tool.Parent = bp end)
        pcall(function() seat.CFrame = VOID_SEAT end)
        if seat2 then pcall(function() seat2.CFrame = VOID_SEAT end) end
        pcall(function() tool.Parent = lc end)
        task.wait(0.1)
        pcall(function() tool.Parent = bp end)
        task.wait(2)
    end
    local dead = not tHum or tHum.Health <= 0
    pcall(function() if bv and bv.Parent then bv:Destroy() end end)
    pcall(function() lRoot.CFrame = original end)
    task.wait(0.3)
    S.killInProgress = false
    if dead then logKill("SS: killed "..target.Name) return true end
    logKill("SS: survived")
    return false
end

local function killVehicleVoid(target, vehicleName, tag)
    if S.killInProgress then return false end
    if not target or not target.Character then return false end
    local tHum = target.Character:FindFirstChildOfClass("Humanoid")
    local tRoot = target.Character:FindFirstChild("HumanoidRootPart")
    if not tHum or not tRoot or tHum.Health <= 0 then return false end
    local lc, lRoot, lHum = getChar(), getHRP(), getHum()
    if not lc or not lRoot or not lHum then return false end
    local original = lRoot.CFrame
    S.killInProgress = true
    local function getVeh()
        local v = workspace:FindFirstChild("Vehicles")
        return v and v:FindFirstChild(LP.Name.."Car")
    end
    local veh = getVeh()
    if not veh then
        lRoot.CFrame = CFrame.new(1118.81, 75.998, -1138.61)
        task.wait(0.5)
        spawnVehicle(vehicleName)
        task.wait(1)
        veh = getVeh()
    end
    if veh then
        local body = veh:FindFirstChild("Body")
        local seat = body and body:FindFirstChild("VehicleSeat")
        if seat and not lHum.Sit then
            local endt = tick()+3
            repeat lRoot.CFrame = seat.CFrame * CFrame.new(0,2,0) task.wait() until lHum.Sit or not veh.Parent or tick()>endt
        end
    end
    if not veh then S.killInProgress=false return false end
    local pp = veh.PrimaryPart or veh:FindFirstChild("Body")
    local body = veh:FindFirstChild("Body")
    local seat = body and body:FindFirstChild("VehicleSeat")
    if not pp or not seat then S.killInProgress=false deleteVehicles() return false end
    local offset = pp.CFrame:ToObjectSpace(seat.CFrame)
    local endTime = tick() + 10
    while tick() < endTime do
        if tHum.Sit then
            pcall(function() veh:SetPrimaryPartCFrame(CFrame.new(VOID_BUS)) end)
            task.wait(0.2)
            pcall(function() lHum:ChangeState(Enum.HumanoidStateType.Jumping) end)
            task.wait(0.4)
            pcall(function() lHum:ChangeState(Enum.HumanoidStateType.Jumping) end)
            task.wait(0.5)
            pcall(function() lRoot.CFrame = original end)
            pcall(function() deleteVehicles() end)
            break
        else
            local targetSeatCF = CFrame.new(tRoot.Position + Vector3.new(0, 1.5, 0))
            local newPPCF = targetSeatCF * offset:Inverse()
            pcall(function() veh:SetPrimaryPartCFrame(newPPCF) end)
        end
        task.wait()
    end
    pcall(function() deleteVehicles() end)
    S.killInProgress = false
    if not tRoot.Parent or tHum.Health <= 0 then logKill((tag or "VK")..": killed "..target.Name) return true end
    logKill((tag or "VK")..": survived")
    return false
end

local function killGive(target)
    if not target or not target.Character then return false end
    local tRoot = target.Character:FindFirstChild("HumanoidRootPart")
    local tHum = target.Character:FindFirstChildOfClass("Humanoid")
    if not tRoot or not tHum or tHum.Health <= 0 then return tHum and tHum.Health <= 0 end
    local trig = getTrigR()
    if not trig then return false end
    local tool = S.killTool or "Bomb"
    if tool == "Couch" then tool = "Bomb" end
    pcall(function() trig:FireServer("ToolGiveToServer", target, tool) end)
    task.wait(0.4)
    local endt = tick()+7
    local cd
    while tick()<endt and not cd do
        for _, d in ipairs(target.Character:GetDescendants()) do if d:IsA("ClickDetector") then cd=d break end end
        task.wait(0.1)
    end
    if not cd then
        pcall(function() trig:FireServer("ToolGiveToServer", target, "Bomb") end)
        task.wait(0.4)
        while tick()<endt and not cd do
            for _, d in ipairs(target.Character:GetDescendants()) do if d:IsA("ClickDetector") then cd=d break end end
            task.wait(0.1)
        end
    end
    if not cd then logKill("G: no clickdetector") return false end
    while tick()<endt do
        if not tRoot.Parent or tHum.Health<=0 then logKill("G: killed "..target.Name) return true end
        pcall(function() fireclickdetector(cd,1,1,tRoot.Position) end)
        task.wait(0.12)
    end
    logKill("G: survived")
    return false
end

local function flingDown(target)
    if not target or not target.Character or target == LP then return false end
    local tRoot = target.Character:FindFirstChild("HumanoidRootPart")
    local tHum = target.Character:FindFirstChildOfClass("Humanoid")
    local lc, lRoot, lHum = getChar(), getHRP(), getHum()
    if not tRoot or not tHum or not lRoot or not lHum then return false end
    local original = lRoot.CFrame
    S.flingActive = true
    clearTools()
    task.wait(0.2)
    giveTool("Couch")
    task.wait(0.25)
    equipTool("Couch")
    task.wait(0.1)
    pcall(function() game:GetService("VirtualInputManager"):SendKeyEvent(true, Enum.KeyCode.F, false, game) end)
    task.wait(0.2)
    local bv = Instance.new("BodyVelocity")
    bv.Name = "FlingForce"
    bv.Velocity = Vector3.new(0,-9e8,0)
    bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
    bv.Parent = lRoot
    lHum:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
    lHum.PlatformStand = false
    workspace.CurrentCamera.CameraSubject = target.Character:FindFirstChild("Head") or tRoot or lHum
    task.spawn(function()
        local angle = 0
        while S.flingActive and target.Character and tRoot.Parent do
            local h2 = target.Character:FindFirstChildOfClass("Humanoid")
            if not h2 or h2.Sit then break end
            angle += 50
            local pos = tRoot.Position + ((tRoot.AssemblyLinearVelocity or tRoot.Velocity)/1.5)
            pcall(function() lRoot.CFrame = CFrame.new(pos) * CFrame.Angles(math.rad(angle),0,0) end)
            pcall(function() lRoot.Velocity = Vector3.new(0,-9e8,0) lRoot.RotVelocity = Vector3.new(9e8,9e8,9e8) end)
            task.wait()
        end
        S.flingActive = false
        pcall(function() bv:Destroy() end)
        lHum:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
        lHum.PlatformStand = false
        pcall(function() lRoot.CFrame = original end)
        workspace.CurrentCamera.CameraSubject = lHum
        for _, p in ipairs(lc:GetDescendants()) do
            if p:IsA("BasePart") then pcall(function() p.Velocity = Vector3.zero p.RotVelocity = Vector3.zero end) end
        end
    end)
    return true
end

local function bringCouchSweep(target)
    if S.killInProgress then return false end
    if not target or not target.Character then return false end
    local tHum = target.Character:FindFirstChildOfClass("Humanoid")
    local tRoot = target.Character:FindFirstChild("HumanoidRootPart")
    if not tHum or not tRoot or tHum.Health <= 0 then return false end
    local lc, lRoot = getChar(), getHRP()
    if not lc or not lRoot then return false end
    local original = lRoot.CFrame
    S.killInProgress = true
    clearTools()
    task.wait(0.2)
    local toolR = getToolR()
    if not toolR then S.killInProgress=false return false end
    pcall(function() toolR:InvokeServer("PickingTools", "Couch") end)
    local bp = LP:FindFirstChild("Backpack")
    local couch = bp and bp:WaitForChild("Couch", 2)
    if not couch then S.killInProgress=false return false end
    local s1, s2, h = couch:FindFirstChild("Seat1"), couch:FindFirstChild("Seat2"), couch:FindFirstChild("Handle")
    if not (s1 and s2 and h) then S.killInProgress=false return false end
    couch.Name = "Chaos.Couch"
    s1.Disabled = true
    s2.Disabled = true
    h.Name = "Handle "
    couch.Parent = lc
    task.wait(0.1)
    local bv = Instance.new("BodyVelocity")
    bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
    bv.P = 1250
    bv.Velocity = Vector3.zero
    bv.Parent = s1
    local endt = tick()+10
    repeat
        for _=1,35 do
            if not tRoot.Parent or tick()>endt then break end
            local pos = tRoot.Position + ((tRoot.AssemblyLinearVelocity or tRoot.Velocity)/2)
            pcall(function() s1.CFrame = CFrame.new(pos) * CFrame.new(-2,2,0) end)
            task.wait()
        end
        if tHum.Sit or tick()>endt then break end
        pcall(function() bv:Destroy() end)
        pcall(function() couch.Parent = bp end)
        task.wait()
        local hh = couch:FindFirstChild("Handle ")
        if hh then pcall(function() hh.Name = "Handle" end) end
        task.wait(0.2)
        pcall(function() couch.Parent = lc end)
        task.wait()
        pcall(function() couch.Parent = bp end)
        local h2 = couch:FindFirstChild("Handle")
        if h2 then pcall(function() h2.Name = "Handle " end) end
        task.wait(0.2)
        pcall(function() couch.Parent = lc end)
        bv = Instance.new("BodyVelocity")
        bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
        bv.P = 1250
        bv.Velocity = Vector3.zero
        bv.Parent = s1
    until tHum.Sit or tick()>endt
    if not tHum.Sit then
        pcall(function() bv:Destroy() end)
        pcall(function() couch.Parent = bp end)
        pcall(function() lRoot.CFrame = original end)
        S.killInProgress=false
        return false
    end
    pcall(function() bv:Destroy() end)
    pcall(function() couch.Parent = bp end)
    task.wait()
    local hh = couch:FindFirstChild("Handle ")
    if hh then pcall(function() hh.Name = "Handle" end) end
    task.wait(0.15)
    pcall(function() couch.Parent = lc end)
    task.wait()
    pcall(function()
        s1.CFrame = original * CFrame.new(0,2,4)
        s2.CFrame = original * CFrame.new(0,2,4)
    end)
    task.wait(0.3)
    pcall(function() tHum.Sit = false end)
    pcall(function() tHum:ChangeState(Enum.HumanoidStateType.Jumping) end)
    task.wait(0.2)
    pcall(function() couch.Parent = bp end)
    pcall(function() lRoot.CFrame = original end)
    S.killInProgress=false
    logKill("BCS: "..target.Name.." brought")
    return true
end

local function houseBanKill(selectedName)
    local target = selectedName and Players:FindFirstChild(selectedName)
    if not target or not target.Character then return false end
    local lc, lRoot, lHum = getChar(), getHRP(), getHum()
    if not lRoot or not lHum then return false end
    local lots = workspace:FindFirstChild("001_Lots")
    local vehicles = workspace:FindFirstChild("Vehicles")
    if not lots or not vehicles then return false end
    local oldCF = lRoot.CFrame
    local angles = 0
    local myHouse = lots:FindFirstChild(LP.Name.."House")
    if not myHouse then
        local picked
        for _, lot in ipairs(lots:GetChildren()) do
            if lot.Name == "For Sale" then
                for _, num in ipairs(lot:GetDescendants()) do
                    if num:IsA("NumberValue") and num.Name=="Number" and num.Value<25 and num.Value>10 then
                        picked = { lot=lot, num=num.Value }
                        break
                    end
                end
                if picked then break end
            end
        end
        if not picked then return false end
        local buy = picked.lot:FindFirstChild("BuyHouse")
        if buy and buy:IsA("BasePart") then
            lRoot.CFrame = buy.CFrame + Vector3.new(0,-6,0)
            task.wait(0.5)
            local cd = buy:FindFirstChild("ClickDetector")
            if cd then pcall(function() fireclickdetector(cd) end) end
        end
        task.wait(0.5)
        local buildR = getLotBuildR()
        if buildR then pcall(function() buildR:FireServer(picked.num, "056_House") end) end
        task.wait(0.5)
        myHouse = lots:FindFirstChild(LP.Name.."House")
    end
    if myHouse then
        local number
        for _, x in ipairs(myHouse:GetDescendants()) do
            if x.Name=="Number" and x:IsA("NumberValue") then number = x.Value break end
        end
        local pickR = getHousePickR()
        if pickR and number then pcall(function() pickR:FireServer("PickingCustomHouse", "049_House", number) end) end
    end
    task.wait(0.5)
    local pcar = vehicles:FindFirstChild(LP.Name.."Car")
    if not pcar then
        lRoot.CFrame = CFrame.new(1118.81, 75.998, -1138.61)
        task.wait(0.5)
        spawnVehicle("Bus")
        task.wait(1)
        pcar = vehicles:FindFirstChild(LP.Name.."Car")
    end
    if not pcar then return false end
    local body = pcar:FindFirstChild("Body")
    local seat = body and body:FindFirstChild("VehicleSeat")
    if seat and not lHum.Sit then
        local endt = tick()+3
        repeat lRoot.CFrame = seat.CFrame*CFrame.new(0,math.random(-1,1),0) task.wait() until lHum.Sit or tick()>endt
    end
    local tHum = target.Character:FindFirstChildOfClass("Humanoid")
    local tRoot = target.Character:FindFirstChild("HumanoidRootPart")
    if not tHum or not tRoot then return false end
    local endt = tick()+8
    while tick()<endt and not tHum.Sit do
        angles += 100
        local base = tRoot.Position + Vector3.new(0,1.5,0) + tHum.MoveDirection * ((tRoot.AssemblyLinearVelocity or tRoot.Velocity).Magnitude/1.1)
        pcall(function() pcar:SetPrimaryPartCFrame(CFrame.new(base) * CFrame.Angles(math.rad(angles),0,0)) end)
        task.wait()
    end
    if tHum.Sit and myHouse then
        local sp = myHouse:FindFirstChild("HouseSpawnPosition")
        if sp then pcall(function() pcar:SetPrimaryPartCFrame(CFrame.new(sp.Position)) end) end
        task.wait(0.2)
        local pos = lRoot.Position
        local region = Region3.new(pos - Vector3.new(30,30,30), pos + Vector3.new(30,30,30))
        local parts = workspace:FindPartsInRegion3(region, lRoot, math.huge)
        for _, v in ipairs(parts) do
            if v.Name == "HumanoidRootPart" then
                local plr = Players:FindFirstChild(v.Parent.Name)
                if plr and plr ~= LP then banFromHouse(plr) end
            end
        end
        pcall(function() deleteVehicles() end)
    end
    pcall(function() lRoot.CFrame = oldCF end)
    return true
end

local flyState = {
    active=false, up=false, down=false, collapsed=false,
    gyro=nil, vel=nil, conn=nil,
    sg=nil, frame=nil, content=nil, titleLbl=nil, indicator=nil,
    speedBox=nil, flyBtn=nil, flyBtnStroke=nil, flyBtnShadow=nil,
    shadowTop=nil, shadowBot=nil, updateVisual=nil,
    drag={ active=false, start=nil, origin=nil },
    dragConn1=nil, dragConn2=nil,
}

local function flyStop()
    flyState.active = false
    if flyState.gyro then pcall(function() flyState.gyro:Destroy() end) flyState.gyro=nil end
    if flyState.vel then pcall(function() flyState.vel:Destroy() end) flyState.vel=nil end
    if flyState.conn then pcall(function() flyState.conn:Disconnect() end) flyState.conn=nil end
    local c = LP.Character
    if c then
        local h = c:FindFirstChildOfClass("Humanoid")
        if h then pcall(function() h.PlatformStand = false end) end
    end
    if flyState.updateVisual then pcall(flyState.updateVisual) end
end

local function flyStart()
    local c = LP.Character
    if not c then return end
    local r = c:FindFirstChild("HumanoidRootPart")
    local h = c:FindFirstChildOfClass("Humanoid")
    if not r or not h then return end
    h.PlatformStand = true
    if flyState.gyro then pcall(function() flyState.gyro:Destroy() end) end
    if flyState.vel then pcall(function() flyState.vel:Destroy() end) end
    local gyro = Instance.new("BodyGyro")
    gyro.P = 9e4
    gyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
    gyro.CFrame = r.CFrame
    gyro.Parent = r
    local vel = Instance.new("BodyVelocity")
    vel.Velocity = Vector3.zero
    vel.MaxForce = Vector3.new(9e9, 9e9, 9e9)
    vel.Parent = r
    flyState.gyro = gyro
    flyState.vel = vel
    flyState.active = true
    if flyState.updateVisual then pcall(flyState.updateVisual) end
    if flyState.conn then pcall(function() flyState.conn:Disconnect() end) end
    flyState.conn = RunService.RenderStepped:Connect(function()
        if not flyState.active or not flyState.gyro or not flyState.vel then return end
        local char = LP.Character
        if not char then return end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hrp or not hum then return end
        local cam = workspace.CurrentCamera
        if not cam then return end
        local cf = cam.CFrame
        flyState.gyro.CFrame = cf
        local md = hum.MoveDirection
        local spd = S.flySpd * FLY_BASE
        local moveVec = Vector3.zero
        if md.Magnitude > 0.05 then
            local lookFlat = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
            if lookFlat.Magnitude > 0.001 then
                lookFlat = lookFlat.Unit
                local rightFlat = Vector3.new(cf.RightVector.X, 0, cf.RightVector.Z).Unit
                local fwd = md:Dot(lookFlat)
                local rgt = md:Dot(rightFlat)
                local combined = cf.LookVector * fwd + cf.RightVector * rgt
                if combined.Magnitude > 0.01 then
                    moveVec = combined.Unit * spd
                else
                    moveVec = md * spd
                end
            else
                moveVec = cf.LookVector * spd
            end
        end
        if flyState.up then moveVec = moveVec + cf.UpVector * spd
        elseif flyState.down then moveVec = moveVec - cf.UpVector * spd end
        flyState.vel.Velocity = moveVec
    end)
end

local function flyDestroyGUI()
    flyStop()
    if flyState.dragConn1 then pcall(function() flyState.dragConn1:Disconnect() end) flyState.dragConn1=nil end
    if flyState.dragConn2 then pcall(function() flyState.dragConn2:Disconnect() end) flyState.dragConn2=nil end
    if flyState.sg and flyState.sg.Parent then pcall(function() flyState.sg:Destroy() end) end
    flyState.sg = nil
    flyState.frame = nil
    flyState.content = nil
    flyState.titleLbl = nil
    flyState.indicator = nil
    flyState.speedBox = nil
    flyState.flyBtn = nil
    flyState.flyBtnStroke = nil
    flyState.flyBtnShadow = nil
    flyState.shadowTop = nil
    flyState.shadowBot = nil
    flyState.updateVisual = nil
    flyState.collapsed = false
    flyState.drag.active = false
end

local function flyMkBtn(parent, x, y, w, h, bg, text, fg, size)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, w, 0, h)
    b.Position = UDim2.new(0, x, 0, y)
    b.BackgroundColor3 = bg
    b.BorderSizePixel = 0
    b.AutoButtonColor = false
    b.Text = text
    b.TextColor3 = fg
    b.Font = Enum.Font.GothamBold
    b.TextSize = size or 11
    b.ZIndex = 2
    b.Parent = parent
    local st = Instance.new("UIStroke")
    st.Color = Color3.fromRGB(44, 45, 61)
    st.Thickness = 1
    st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    st.Parent = b
    return b, st
end

local function flyAddShadow(parent, blur, spread, offset, trans)
    local s = Instance.new("UIShadow")
    s.BlurRadius = UDim.new(0, blur or 16)
    s.Spread = spread or UDim2.new(0, 2, 0, 2)
    s.Offset = offset or UDim2.new(0, 0, 0, 6)
    s.Transparency = trans or 0.35
    s.Color = Color3.fromRGB(0, 0, 0)
    s.Parent = parent
    return s
end

local function flyBuildGUI()
    if flyState.sg and flyState.sg.Parent then return end
    local parentGui = LP.PlayerGui
    if not parentGui then return end

    local sg = Instance.new("ScreenGui")
    sg.Name = "APEX_FlyGUI"
    sg.ResetOnSpawn = false
    sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    sg.DisplayOrder = 450
    sg.Parent = parentGui

    local fr = Instance.new("Frame")
    fr.Name = "APEX_FlyFrame"
    fr.Size = UDim2.new(0, 200, 0, 92)
    fr.Position = UDim2.new(0.03, 0, 0.35, 0)
    fr.BackgroundTransparency = 1
    fr.Active = true
    fr.Parent = sg

    local shTop = Instance.new("Frame")
    shTop.Size = UDim2.new(0, 96, 0, 28)
    shTop.Position = UDim2.new(0, 0, 0, 0)
    shTop.BackgroundTransparency = 1
    shTop.ZIndex = 0
    shTop.Parent = fr
    local shTopC = Instance.new("UICorner") shTopC.CornerRadius = UDim.new(0, 4) shTopC.Parent = shTop
    flyAddShadow(shTop, 14, UDim2.new(0, 2, 0, 2), UDim2.new(0, 0, 0, 4), 0.4)

    local shBot = Instance.new("Frame")
    shBot.Size = UDim2.new(0, 200, 0, 64)
    shBot.Position = UDim2.new(0, 0, 0, 28)
    shBot.BackgroundTransparency = 1
    shBot.ZIndex = 0
    shBot.Parent = fr
    local shBotC = Instance.new("UICorner") shBotC.CornerRadius = UDim.new(0, 4) shBotC.Parent = shBot
    flyAddShadow(shBot, 18, UDim2.new(0, 2, 0, 2), UDim2.new(0, 0, 0, 6), 0.35)

    local xBtn, xStroke = flyMkBtn(fr, 0, 0, 50, 28, Color3.fromRGB(30, 20, 24), "X", Color3.fromRGB(255, 69, 58), 12)
    xStroke.Color = Color3.fromRGB(64, 32, 40)
    local minBtn = flyMkBtn(fr, 50, 0, 46, 28, Color3.fromRGB(24, 25, 34), "-", Color3.fromRGB(160, 162, 184), 14)

    local content = Instance.new("Frame")
    content.Size = UDim2.new(1, 0, 1, -28)
    content.Position = UDim2.new(0, 0, 0, 28)
    content.BackgroundTransparency = 1
    content.ZIndex = 2
    content.Parent = fr

    local upBtn = flyMkBtn(content, 0, 0, 50, 32, Color3.fromRGB(28, 30, 40), "▲ UP", Color3.fromRGB(48, 209, 88), 10.5)
    local plusBtn = flyMkBtn(content, 50, 0, 46, 32, Color3.fromRGB(24, 25, 34), "+", Color3.fromRGB(200, 203, 217), 14)

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(0, 104, 0, 32)
    titleLbl.Position = UDim2.new(0, 96, 0, 0)
    titleLbl.BackgroundColor3 = Color3.fromRGB(20, 21, 28)
    titleLbl.BorderSizePixel = 0
    titleLbl.Text = "APEX FLY"
    titleLbl.TextColor3 = Color3.fromRGB(240, 241, 245)
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.TextSize = 10
    titleLbl.ZIndex = 2
    titleLbl.Parent = content
    local titleStroke = Instance.new("UIStroke") titleStroke.Color = Color3.fromRGB(44, 45, 61) titleStroke.Thickness = 1 titleStroke.Parent = titleLbl

    local indicator = Instance.new("Frame")
    indicator.Size = UDim2.new(0, 5, 0, 5)
    indicator.Position = UDim2.new(1, -12, 0.5, -2)
    indicator.BackgroundColor3 = Color3.fromRGB(75, 78, 95)
    indicator.BorderSizePixel = 0
    indicator.ZIndex = 3
    indicator.Parent = titleLbl
    local indCorner = Instance.new("UICorner") indCorner.CornerRadius = UDim.new(1, 0) indCorner.Parent = indicator

    local downBtn = flyMkBtn(content, 0, 32, 50, 32, Color3.fromRGB(28, 30, 40), "▼ DOWN", Color3.fromRGB(255, 159, 10), 10)
    local minusBtn = flyMkBtn(content, 50, 32, 46, 32, Color3.fromRGB(24, 25, 34), "-", Color3.fromRGB(200, 203, 217), 14)

    local speedBox = Instance.new("TextBox")
    speedBox.Size = UDim2.new(0, 44, 0, 32)
    speedBox.Position = UDim2.new(0, 96, 0, 32)
    speedBox.BackgroundColor3 = Color3.fromRGB(14, 15, 20)
    speedBox.BorderSizePixel = 0
    speedBox.Text = tostring(S.flySpd)
    speedBox.TextColor3 = Color3.fromRGB(240, 241, 245)
    speedBox.Font = Enum.Font.GothamBold
    speedBox.TextSize = 13
    speedBox.ClearTextOnFocus = false
    speedBox.ZIndex = 2
    speedBox.Parent = content
    local speedStroke = Instance.new("UIStroke") speedStroke.Color = Color3.fromRGB(39, 40, 54) speedStroke.Thickness = 1 speedStroke.Parent = speedBox

    local flyBtn, flyBtnStroke = flyMkBtn(content, 140, 32, 60, 32, Color3.fromRGB(10, 132, 255), "FLY", Color3.new(1, 1, 1), 11)
    local flyBtnShadow = Instance.new("UIShadow")
    flyBtnShadow.Color = Color3.fromRGB(10, 132, 255)
    flyBtnShadow.BlurRadius = UDim.new(0, 12)
    flyBtnShadow.Spread = UDim2.new(0, 2, 0, 2)
    flyBtnShadow.Offset = UDim2.new(0, 0, 0, 0)
    flyBtnShadow.Transparency = 0.4
    flyBtnShadow.Enabled = true
    flyBtnShadow.Parent = flyBtn

    flyState.sg = sg
    flyState.frame = fr
    flyState.content = content
    flyState.titleLbl = titleLbl
    flyState.indicator = indicator
    flyState.speedBox = speedBox
    flyState.flyBtn = flyBtn
    flyState.flyBtnStroke = flyBtnStroke
    flyState.flyBtnShadow = flyBtnShadow
    flyState.shadowTop = shTop
    flyState.shadowBot = shBot

    flyState.updateVisual = function()
        if flyState.active then
            flyBtn.BackgroundColor3 = Color3.fromRGB(255, 59, 48)
            flyBtn.Text = "UNFLY"
            flyBtnStroke.Color = Color3.fromRGB(255, 105, 97)
            flyBtnShadow.Color = Color3.fromRGB(255, 59, 48)
            indicator.BackgroundColor3 = Color3.fromRGB(48, 209, 88)
        else
            flyBtn.BackgroundColor3 = Color3.fromRGB(10, 132, 255)
            flyBtn.Text = "FLY"
            flyBtnStroke.Color = Color3.fromRGB(61, 154, 255)
            flyBtnShadow.Color = Color3.fromRGB(10, 132, 255)
            indicator.BackgroundColor3 = Color3.fromRGB(75, 78, 95)
        end
    end
    flyState.updateVisual()

    speedBox.FocusLost:Connect(function()
        local n = tonumber(speedBox.Text)
        if n then S.flySpd = math.clamp(math.floor(n), 1, 99) end
        speedBox.Text = tostring(S.flySpd)
    end)
    plusBtn.MouseButton1Click:Connect(function()
        S.flySpd = math.min(99, S.flySpd + 1)
        speedBox.Text = tostring(S.flySpd)
    end)
    minusBtn.MouseButton1Click:Connect(function()
        S.flySpd = math.max(1, S.flySpd - 1)
        speedBox.Text = tostring(S.flySpd)
    end)

    flyBtn.MouseButton1Click:Connect(function()
        if flyState.active then
            flyStop()
            S.fly = false
        else
            flyStart()
            S.fly = true
        end
    end)
    upBtn.MouseButton1Down:Connect(function() flyState.up = true end)
    upBtn.MouseButton1Up:Connect(function() flyState.up = false end)
    downBtn.MouseButton1Down:Connect(function() flyState.down = true end)
    downBtn.MouseButton1Up:Connect(function() flyState.down = false end)

    minBtn.MouseButton1Click:Connect(function()
        if flyState.collapsed then
            flyState.collapsed = false
            content.Visible = true
            shBot.Visible = true
            fr.Size = UDim2.new(0, 200, 0, 92)
            minBtn.Text = "-"
        else
            flyState.collapsed = true
            content.Visible = false
            shBot.Visible = false
            fr.Size = UDim2.new(0, 96, 0, 28)
            minBtn.Text = "+"
        end
    end)

    xBtn.MouseButton1Click:Connect(function()
        S.fly = false
        flyDestroyGUI()
    end)

    local function onDragStart(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            flyState.drag.active = true
            flyState.drag.start = input.Position
            flyState.drag.origin = fr.Position
        end
    end
    local function onDragMove(input)
        if not flyState.drag.active then return end
        if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end
        local delta = input.Position - flyState.drag.start
        fr.Position = UDim2.new(
            flyState.drag.origin.X.Scale,
            flyState.drag.origin.X.Offset + delta.X,
            flyState.drag.origin.Y.Scale,
            flyState.drag.origin.Y.Offset + delta.Y
        )
    end
    local function onDragEnd(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            flyState.drag.active = false
        end
    end
    fr.InputBegan:Connect(onDragStart)
    for _, d in ipairs(fr:GetDescendants()) do
        if d:IsA("GuiObject") then d.InputBegan:Connect(onDragStart) end
    end
    fr.DescendantAdded:Connect(function(d)
        if d:IsA("GuiObject") then d.InputBegan:Connect(onDragStart) end
    end)
    flyState.dragConn1 = UIS.InputChanged:Connect(onDragMove)
    flyState.dragConn2 = UIS.InputEnded:Connect(onDragEnd)
end

local function syncFly()
    if not S.fly then
        flyStop()
        return
    end
    flyBuildGUI()
    flyStart()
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
            bv.MaxForce = Vector3.new(1e5,1e5,1e5)
            bv.Parent = root
        end
        local dir = Vector3.zero
        local cam = workspace.CurrentCamera
        local mv = Vector3.zero
        if Controls and not isTyping() then
            local ok, v = pcall(function() return Controls:GetMoveVector() end)
            if ok and v then mv = v end
        end
        if cam and mv.Magnitude > 0.05 then
            local lv = cam.CFrame.LookVector
            local rv = cam.CFrame.RightVector
            local fl = Vector3.new(lv.X, 0, lv.Z)
            local fr = Vector3.new(rv.X, 0, rv.Z)
            if fl.Magnitude > 0.01 then fl = fl.Unit end
            if fr.Magnitude > 0.01 then fr = fr.Unit end
            dir = fl * mv.Z + fr * mv.X
            if dir.Magnitude > 0.05 then dir = dir.Unit end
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
    if not isTyping() and UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
        local md = UIS:GetMouseDelta()
        S.followAngle = S.followAngle - md.X * 0.005
        S.followPitch = math.clamp(S.followPitch - md.Y * 0.005, -0.5, 1.3)
    end
    local focus = r.Position + Vector3.new(0, 2, 0)
    local horiz = math.cos(S.followPitch) * S.followDist
    local vert = math.sin(S.followPitch) * S.followDist
    local camPos = focus + Vector3.new(math.sin(S.followAngle)*horiz, vert+S.followHeight, math.cos(S.followAngle)*horiz)
    local targetCF = CFrame.lookAt(camPos, focus)
    local lastFocus = S.lastCamFocus
    S.lastCamFocus = focus
    if lastFocus and (focus - lastFocus).Magnitude > 50 then
        cam.CFrame = targetCF
    else
        local sm = math.max(S.followSmooth, 0.02)
        cam.CFrame = cam.CFrame:Lerp(targetCF, math.clamp(1 - math.exp(-dt/sm), 0, 1))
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
    if S.freecam then S.freecam = false setLoop("freecam", false) end
    local r = getHRP()
    if r then
        local lv = r.CFrame.LookVector
        S.followAngle = math.atan2(-lv.X, -lv.Z)
        S.followPitch = 0.35
    end
    S.lastCamFocus = nil
    setLoop("followcam", true, RunService.RenderStepped, followCamLoop)
end

local shiftManualConn = nil
local function startManualShift()
    if shiftManualConn then return end
    shiftManualConn = RunService.RenderStepped:Connect(function()
        if not S.shiftlock then return end
        local cam = workspace.CurrentCamera
        local c = LP.Character
        if not cam or not c then return end
        local h = c:FindFirstChildOfClass("Humanoid")
        local hrp = c:FindFirstChild("HumanoidRootPart")
        if not h or not hrp then return end
        local lv = cam.CFrame.LookVector
        local flat = Vector3.new(lv.X, 0, lv.Z)
        if flat.Magnitude > 0.01 then
            h.AutoRotate = false
            hrp.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + flat.Unit)
        end
    end)
end
local function stopManualShift()
    if shiftManualConn then shiftManualConn:Disconnect() shiftManualConn = nil end
    local c = LP.Character
    if c then
        local h = c:FindFirstChildOfClass("Humanoid")
        if h then h.AutoRotate = true end
    end
end

local shiftUI = nil
local function updateShiftVis()
    if not shiftUI then return end
    local col = S.shiftlock and Color3.fromRGB(66,133,244) or Color3.new(1,1,1)
    for _, p in ipairs(shiftUI.parts) do pcall(function() p.BackgroundColor3 = col end) end
    pcall(function()
        if shiftUI.btn then
            shiftUI.btn.BackgroundColor3 = S.shiftlock and Color3.fromRGB(40,60,100) or Color3.fromRGB(25,25,30)
        end
    end)
end
local function doShift(on)
    S.shiftlock = on
    pcall(function() LP.DevEnableMouseLock = true end)
    pcall(function()
        local ps = LP:FindFirstChild("PlayerScripts")
        if ps then
            local pm = ps:FindFirstChild("PlayerModule")
            if not pm then local ok, res = pcall(function() return ps:WaitForChild("PlayerModule", 1) end) if ok then pm = res end end
            if pm then
                local ok2, mod = pcall(function() return require(pm) end)
                if ok2 and mod then
                    local ok3, ct = pcall(function() return mod:GetControls() end)
                    if ok3 and ct then
                        if on and type(ct.EnableShiftLock)=="function" then pcall(function() ct:EnableShiftLock() end)
                        elseif not on and type(ct.DisableShiftLock)=="function" then pcall(function() ct:DisableShiftLock() end) end
                    end
                end
            end
        end
    end)
    if on then
        pcall(function() UIS.MouseBehavior = Enum.MouseBehavior.LockCenter UIS.MouseIconEnabled = false end)
        startManualShift()
    else
        pcall(function() UIS.MouseBehavior = Enum.MouseBehavior.Default UIS.MouseIconEnabled = true end)
        stopManualShift()
    end
    updateShiftVis()
end
local function createShiftBtn()
    local ex = LP.PlayerGui:FindFirstChild("APEX_ShiftBtn")
    if ex then ex:Destroy() end
    local sg = Instance.new("ScreenGui")
    sg.Name = "APEX_ShiftBtn"
    sg.ResetOnSpawn = false
    sg.DisplayOrder = 500
    sg.Parent = LP.PlayerGui
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.fromOffset(52,52)
    btn.Position = UDim2.new(0,10,0,60)
    btn.BackgroundColor3 = Color3.fromRGB(25,25,30)
    btn.BackgroundTransparency = 0.1
    btn.BorderSizePixel = 0
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.Parent = sg
    local bc = Instance.new("UICorner") bc.CornerRadius = UDim.new(0,12) bc.Parent = btn
    local bs = Instance.new("UIStroke") bs.Color = Color3.fromRGB(80,80,90) bs.Thickness = 1 bs.Parent = btn
    local lc = Instance.new("Frame") lc.Size = UDim2.fromOffset(32,32) lc.Position = UDim2.new(0.5,-16,0.5,-16) lc.BackgroundTransparency = 1 lc.Parent = btn
    local parts = {}
    for _, d in ipairs({{5,10,8,3},{5,10,19,3},{16,5,8,3},{22,16,5,12},{4,6,14,16}}) do
        local f = Instance.new("Frame")
        f.Size = UDim2.fromOffset(d[1],d[2])
        f.Position = UDim2.fromOffset(d[3],d[4])
        f.BackgroundColor3 = Color3.new(1,1,1)
        f.BorderSizePixel = 0
        f.Parent = lc
        local u = Instance.new("UICorner") u.CornerRadius = UDim.new(1,0) u.Parent = f
        table.insert(parts, f)
    end
    shiftUI = { sg = sg, btn = btn, parts = parts }
    btn.MouseButton1Click:Connect(function() doShift(not S.shiftlock) end)
    updateShiftVis()
end

local function destroyESP()
    for _, e in pairs(S.espCache) do
        if type(e)=="table" then
            if e.hl and e.hl.Parent then pcall(function() e.hl:Destroy() end) end
            if e.bg and e.bg.Parent then pcall(function() e.bg:Destroy() end) end
            if e.tracer and e.tracer.Remove then pcall(function() e.tracer:Remove() end) end
            if e.boxL then for _, ln in ipairs(e.boxL) do if ln and ln.Remove then pcall(function() ln:Remove() end) end end end
        end
    end
    table.clear(S.espCache)
end
local function newLine()
    if not HAS_DRAWING then return nil end
    local ok, ln = pcall(function() return Drawing.new("Line") end)
    return ok and ln or nil
end
local function espLoop()
    if not S.esp then return end
    local myHRP = getHRP()
    local myPos = myHRP and myHRP.Position or Vector3.zero
    local cam = workspace.CurrentCamera
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character then
            local ch = p.Character
            local head = ch:FindFirstChild("Head") or ch:FindFirstChild("HumanoidRootPart")
            local hum = ch:FindFirstChildOfClass("Humanoid")
            if head and hum and hum.Health > 0 then
                local e = S.espCache[p]
                if not e or not e.hl or not e.hl.Parent or not e.bg or not e.bg.Parent then
                    if e and type(e)=="table" then
                        if e.hl and e.hl.Parent then pcall(function() e.hl:Destroy() end) end
                        if e.bg and e.bg.Parent then pcall(function() e.bg:Destroy() end) end
                    end
                    local hl = Instance.new("Highlight")
                    hl.Name = "APEX_ESP_HL"
                    hl.Parent = ch
                    hl.Adornee = ch
                    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    local bg = Instance.new("BillboardGui")
                    bg.Name = "APEX_ESP_BG"
                    bg.Adornee = head
                    bg.Size = UDim2.fromOffset(220,44)
                    bg.StudsOffset = Vector3.new(0,3.2,0)
                    bg.AlwaysOnTop = true
                    bg.Parent = ch
                    local tl = Instance.new("TextLabel")
                    tl.Size = UDim2.fromScale(1,1)
                    tl.BackgroundTransparency = 1
                    tl.TextColor3 = Color3.new(1,1,1)
                    tl.TextStrokeTransparency = 0
                    tl.Font = Enum.Font.GothamBold
                    tl.TextScaled = true
                    tl.Parent = bg
                    local e2 = { hl=hl, bg=bg, tl=tl }
                    if HAS_DRAWING and S.espTracers then e2.tracer = newLine() end
                    if HAS_DRAWING and S.espBox then e2.boxL = { newLine(), newLine(), newLine(), newLine() } end
                    S.espCache[p] = e2
                    e = e2
                end
                local dist = head.Position and (head.Position-myPos).Magnitude or 0
                local vis = true
                if S.espVis and cam and head.Position then
                    local dir = head.Position - cam.CFrame.Position
                    local hit = workspace:FindPartOnRayWithIgnoreList(Ray.new(cam.CFrame.Position, dir), {LP.Character, cam, ch})
                    vis = hit == nil
                end
                pcall(function()
                    e.hl.FillColor = S.espCol
                    e.hl.OutlineColor = vis and Color3.new(1,1,1) or Color3.fromRGB(128,128,128)
                    e.hl.FillTransparency = 0.55
                    e.hl.OutlineTransparency = 0
                end)
                if e.tl then
                    pcall(function()
                        local parts = {}
                        if S.espName then table.insert(parts, p.Name) end
                        if S.espDist then table.insert(parts, "["..math.floor(dist).."]") end
                        if S.espHealth then table.insert(parts, math.floor(hum.Health).."HP") end
                        e.tl.TextColor3 = vis and S.espCol or Color3.fromRGB(150,150,150)
                        e.tl.Text = table.concat(parts, " ")
                    end)
                end
                pcall(function() if e.bg and e.bg.Parent then e.bg.Adornee = head end end)
                if HAS_DRAWING and e.tracer and cam and head.Position then
                    pcall(function()
                        local sp, on = cam:WorldToViewportPoint(head.Position)
                        e.tracer.Visible = S.espTracers and on and vis
                        if on then
                            e.tracer.From = Vector2.new(cam.ViewportSize.X/2, cam.ViewportSize.Y)
                            e.tracer.To = Vector2.new(sp.X, sp.Y)
                            e.tracer.Color = S.espCol
                            e.tracer.Thickness = 1.5
                        end
                    end)
                end
                if HAS_DRAWING and e.boxL and cam and head.Position then
                    pcall(function()
                        local top, v1 = cam:WorldToViewportPoint(head.Position + Vector3.new(0, head.Size.Y/2, 0))
                        local bot, v2 = cam:WorldToViewportPoint(head.Position - Vector3.new(0, head.Size.Y/2, 0))
                        local w = math.abs(top.Y - bot.Y) * 0.7
                        local show = S.espBox and v1 and v2 and vis
                        if show then
                            local x1,y1,x2,y2 = top.X-w/2, top.Y, top.X+w/2, bot.Y
                            local tb = {{Vector2.new(x1,y1),Vector2.new(x2,y1)},{Vector2.new(x2,y1),Vector2.new(x2,y2)},{Vector2.new(x2,y2),Vector2.new(x1,y2)},{Vector2.new(x1,y2),Vector2.new(x1,y1)}}
                            for i, ln in ipairs(e.boxL) do
                                ln.Visible = true
                                ln.From = tb[i][1]
                                ln.To = tb[i][2]
                                ln.Color = S.espCol
                                ln.Thickness = 1.5
                            end
                        else
                            for _, ln in ipairs(e.boxL) do ln.Visible = false end
                        end
                    end)
                end
            end
        end
    end
    for p, e in pairs(S.espCache) do
        if not p or not p.Parent or not p.Character or not p.Character.Parent then
            if type(e)=="table" then
                if e.hl and e.hl.Parent then pcall(function() e.hl:Destroy() end) end
                if e.bg and e.bg.Parent then pcall(function() e.bg:Destroy() end) end
                if e.tracer and e.tracer.Remove then pcall(function() e.tracer:Remove() end) end
                if e.boxL then for _, ln in ipairs(e.boxL) do if ln and ln.Remove then pcall(function() ln:Remove() end) end end end
            end
            S.espCache[p] = nil
        end
    end
end

local crossLines = nil
local function crossLoop()
    if not HAS_DRAWING then return end
    if not crossLines then crossLines = {newLine(),newLine(),newLine(),newLine()} end
    if not S.crosshair then
        for _, ln in ipairs(crossLines) do if ln then ln.Visible = false end end
        return
    end
    local cam = workspace.CurrentCamera
    if not cam then return end
    local cx, cy = cam.ViewportSize.X/2, cam.ViewportSize.Y/2
    local g, l = 6, 8
    local cf = {{Vector2.new(cx-l-g,cy),Vector2.new(cx-g,cy)},{Vector2.new(cx+g,cy),Vector2.new(cx+l+g,cy)},{Vector2.new(cx,cy-l-g),Vector2.new(cx,cy-g)},{Vector2.new(cx,cy+g),Vector2.new(cx,cy+l+g)}}
    for i, ln in ipairs(crossLines) do
        if ln then
            ln.Visible = true
            ln.From = cf[i][1]
            ln.To = cf[i][2]
            ln.Color = S.espCol
            ln.Thickness = 1.5
        end
    end
end

local function flingCouch(target)
    if not target or not target.Character or target == LP then return false end
    local tRoot = target.Character:FindFirstChild("HumanoidRootPart")
    local tHum = target.Character:FindFirstChildOfClass("Humanoid")
    local lc, lRoot, lHum = getChar(), getHRP(), getHum()
    if not tRoot or not tHum or not lRoot or not lHum then return false end
    local original = lRoot.CFrame
    S.flingActive = true
    clearTools()
    task.wait(0.2)
    giveTool("Couch")
    task.wait(0.25)
    equipTool("Couch")
    task.wait(0.1)
    pcall(function() game:GetService("VirtualInputManager"):SendKeyEvent(true, Enum.KeyCode.F, false, game) end)
    task.wait(0.2)
    local bv = Instance.new("BodyVelocity")
    bv.Name = "FlingForce"
    bv.Velocity = Vector3.new(9e8,9e8,9e8)
    bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
    bv.Parent = lRoot
    lHum:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
    lHum.PlatformStand = false
    workspace.CurrentCamera.CameraSubject = target.Character:FindFirstChild("Head") or tRoot or lHum
    task.spawn(function()
        local angle = 0
        while S.flingActive and target.Character and tRoot.Parent do
            local h2 = target.Character:FindFirstChildOfClass("Humanoid")
            if not h2 or h2.Sit then break end
            angle += 50
            local pos = tRoot.Position + ((tRoot.AssemblyLinearVelocity or tRoot.Velocity)/1.5)
            pcall(function() lRoot.CFrame = CFrame.new(pos) * CFrame.Angles(math.rad(angle),0,0) end)
            pcall(function() lRoot.Velocity = Vector3.new(9e8,9e8,9e8) lRoot.RotVelocity = Vector3.new(9e8,9e8,9e8) end)
            task.wait()
        end
        S.flingActive = false
        pcall(function() bv:Destroy() end)
        lHum:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
        lHum.PlatformStand = false
        pcall(function() lRoot.CFrame = original end)
        workspace.CurrentCamera.CameraSubject = lHum
        for _, p in ipairs(lc:GetDescendants()) do
            if p:IsA("BasePart") then pcall(function() p.Velocity = Vector3.zero p.RotVelocity = Vector3.zero end) end
        end
    end)
    return true
end

local function flingBall(target)
    if not target or not target.Character or target == LP then return false end
    local SB = workspace:FindFirstChild("WorkspaceCom") and workspace.WorkspaceCom:FindFirstChild("001_SoccerBalls")
    if not SB then return false end
    local bp = LP:FindFirstChild("Backpack")
    local ch = getChar()
    local function getBall()
        if not hasTool("SoccerBall") then giveTool("SoccerBall") end
        local endt = tick()+3
        repeat task.wait() until (hasTool("SoccerBall") or tick()>endt)
        local t = (bp and bp:FindFirstChild("SoccerBall")) or (ch and ch:FindFirstChild("SoccerBall"))
        if t then pcall(function() t.Parent = ch end) end
        local endt2 = tick()+2
        repeat task.wait() until (SB:FindFirstChild("Soccer"..LP.Name) or tick()>endt2)
        return SB:FindFirstChild("Soccer"..LP.Name)
    end
    local ball = SB:FindFirstChild("Soccer"..LP.Name) or getBall()
    if not ball then return false end
    pcall(function()
        ball.CanCollide = false
        ball.Massless = true
        ball.CustomPhysicalProperties = PhysicalProperties.new(0.0001, 0, 0)
    end)
    local tChar = target.Character
    local tRoot = tChar:FindFirstChild("HumanoidRootPart")
    local tHum = tChar:FindFirstChildOfClass("Humanoid")
    if not tRoot or not tHum then return false end
    local oldBV = ball:FindFirstChildWhichIsA("BodyVelocity")
    if oldBV then oldBV:Destroy() end
    local bv = Instance.new("BodyVelocity")
    bv.Velocity = Vector3.new(9e8,9e8,9e8)
    bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
    bv.P = 9e900
    bv.Parent = ball
    local origCam = workspace.CurrentCamera.CameraSubject
    workspace.CurrentCamera.CameraSubject = tHum
    local endTime = tick() + 4
    repeat
        if (tRoot.AssemblyLinearVelocity or tRoot.Velocity).Magnitude > 0 then
            local pos = tRoot.Position + (tRoot.AssemblyLinearVelocity or tRoot.Velocity)/1.5
            pcall(function() ball.CFrame = CFrame.new(pos) ball.Orientation += Vector3.new(45,60,30) end)
        else
            for _, v in ipairs(tChar:GetChildren()) do
                if v:IsA("BasePart") and v.CanCollide and not v.Anchored then
                    pcall(function() ball.CFrame = v.CFrame end)
                    task.wait(1/6000)
                end
            end
        end
        task.wait(1/6000)
    until (tRoot.AssemblyLinearVelocity or tRoot.Velocity).Magnitude > 1000 or tHum.Health <= 0 or not tChar:IsDescendantOf(workspace) or tick() > endTime
    pcall(function() bv:Destroy() end)
    workspace.CurrentCamera.CameraSubject = origCam
    return true
end

local function flingBus(target)
    if not target or not target.Character or target == LP then return false end
    local tRoot = target.Character:FindFirstChild("HumanoidRootPart")
    local tHum = target.Character:FindFirstChildOfClass("Humanoid")
    if not tRoot or not tHum then return false end
    local lc, lRoot, lHum = getChar(), getHRP(), getHum()
    if not lRoot or not lHum then return false end
    local orig = lRoot.CFrame
    local function getBus()
        local v = workspace:FindFirstChild("Vehicles")
        return v and v:FindFirstChild(LP.Name.."Car")
    end
    local bus = getBus()
    if not bus then
        lRoot.CFrame = CFrame.new(1118.81, 75.998, -1138.61)
        task.wait(0.4)
        spawnVehicle("Bus")
        task.wait(1)
        bus = getBus()
    end
    if not bus then return false end
    local body = bus:FindFirstChild("Body")
    local seat = body and body:FindFirstChild("VehicleSeat")
    if seat and not lHum.Sit then
        local endt = tick()+3
        repeat lRoot.CFrame = seat.CFrame*CFrame.new(0,2,0) task.wait() until lHum.Sit or not bus.Parent or tick()>endt
    end
    if seat then
        for _, v in ipairs(body:GetChildren()) do
            if v:IsA("Seat") then pcall(function() v.CanTouch = false end) end
        end
    end
    if not bus then return false end
    S.flingBusActive = true
    local endTime = tick()+8
    while S.flingBusActive and tick()<endTime do
        if tHum.Sit then
            pcall(function() bus:SetPrimaryPartCFrame(CFrame.new(VOID_BUS)) end)
            task.wait(0.2)
            pcall(function() lHum:ChangeState(Enum.HumanoidStateType.Jumping) end)
            task.wait(0.4)
            pcall(function() lHum:ChangeState(Enum.HumanoidStateType.Jumping) end)
            task.wait(0.5)
            pcall(function() lRoot.CFrame = orig end)
            break
        else
            local time = tick()*35
            local lo, fo = math.sin(time)*4, math.cos(time)*20
            pcall(function() bus:SetPrimaryPartCFrame(tRoot.CFrame * CFrame.new(lo,0,fo)) end)
        end
        task.wait()
    end
    S.flingBusActive = false
    return true
end

local function flingBoat(target)
    if not target or not target.Character or target == LP then return false end
    local tRoot = target.Character:FindFirstChild("HumanoidRootPart")
    local tHum = target.Character:FindFirstChildOfClass("Humanoid")
    if not tRoot or not tHum then return false end
    local lc, lRoot, lHum = getChar(), getHRP(), getHum()
    if not lRoot or not lHum then return false end
    local function getBoat()
        local v = workspace:FindFirstChild("Vehicles")
        return v and v:FindFirstChild(LP.Name.."Car")
    end
    local boat = getBoat()
    if not boat then
        lRoot.CFrame = CFrame.new(1754, -2, 58)
        task.wait(0.4)
        spawnBoat("MilitaryBoatFree")
        task.wait(1)
        boat = getBoat()
    end
    if not boat then return false end
    local body = boat:FindFirstChild("Body")
    local seat = body and body:FindFirstChild("VehicleSeat")
    if seat then
        local endt = tick()+3
        repeat lRoot.CFrame = seat.CFrame*CFrame.new(0,1,0) task.wait(0.1) until lHum.SeatPart == seat or tick()>endt
    end
    local pp = boat.PrimaryPart or boat:FindFirstChild("Body")
    if not pp then return false end
    local spin = Instance.new("BodyAngularVelocity")
    spin.Name = "APEX_BoatSpin"
    spin.Parent = pp
    spin.MaxTorque = Vector3.new(0, math.huge, 0)
    spin.AngularVelocity = Vector3.new(0, 369, 0)
    S.flingBoatActive = true
    task.spawn(function()
        while S.flingBoatActive and boat and boat.Parent and tRoot and tRoot.Parent do
            task.wait(0.01)
            local p = tRoot.Position
            for _, off in ipairs({Vector3.new(0,1,0),Vector3.new(0,-2.25,5),Vector3.new(0,2.25,0.25),Vector3.new(-2.25,-1.5,2.25),Vector3.new(0,1.5,0),Vector3.new(0,-1.5,0)}) do
                pcall(function() boat:SetPrimaryPartCFrame(CFrame.new(p + off)) end)
            end
            pcall(function()
                local rot = CFrame.Angles(math.rad(math.random(-369,369)), math.rad(math.random(-369,369)), math.rad(math.random(-369,369)))
                boat:SetPrimaryPartCFrame(CFrame.new(p + Vector3.new(0,1.5,0)) * rot)
            end)
        end
        if spin and spin.Parent then spin:Destroy() end
    end)
    return true
end

local function dupeCouch()
    if S.dupeCouchActive then return end
    S.dupeCouchActive = true
    task.spawn(function()
        local toolName = "Couch"
        local dupes = 25
        local pickR, clearR = getToolR(), getClearR()
        if not pickR then S.dupeCouchActive=false return end
        clearTools()
        task.wait(0.2)
        local lc, lRoot, lHum = getChar(), getHRP(), getHum()
        if not lc or not lRoot or not lHum then S.dupeCouchActive=false return end
        local oldCF = lRoot.CFrame
        if lHum.Sit then pcall(function() lHum.Sit = false end) task.wait(0.1) end
        for _ = 1, 2 do
            task.wait()
            lRoot.CFrame = CFrame.new(999999999.414, -490, 999999999.414)
        end
        task.wait(0.2)
        lRoot.Anchored = true
        task.wait(0.5)
        local found = lc:FindFirstChild(toolName) or LP.Backpack:FindFirstChild(toolName)
        if not found then S.dupeCouchActive=false lRoot.Anchored=false lRoot.CFrame=oldCF return end
        found.Parent = lc
        local handle = found:FindFirstChild("Handle")
        if handle then handle.Name = "Handle " end
        found.Parent = LP.Backpack
        found.Parent = lc
        task.wait(0.1)
        for _ = 1, dupes do
            if not S.dupeCouchActive then break end
            pcall(function() pickR:InvokeServer("PickingTools", toolName) end)
            local bp = LP:FindFirstChild("Backpack")
            local c = getChar()
            local bpCouch = bp and bp:WaitForChild(toolName, 1)
            if not bpCouch then break end
            bpCouch.Parent = c
            task.wait()
            local h2 = c:FindFirstChild(toolName) and c[toolName]:FindFirstChild("Handle")
            if h2 then h2.Name = "Handle " end
            local cCouch = c:FindFirstChild(toolName)
            if cCouch then cCouch.Parent = bp end
            local bpC2 = bp:FindFirstChild(toolName)
            if bpC2 then bpC2.Parent = c end
            local endt = tick()+2
            repeat task.wait() until not c:FindFirstChild(toolName) or tick()>endt
        end
        lRoot.Anchored = false
        task.wait(0.5)
        local c2, r2 = getChar(), getHRP()
        if c2 and r2 then pcall(function() r2.CFrame = oldCF end) end
        S.dupeCouchActive = false
        notify({ Title = "Dupe", Content = "Finished "..dupes.."x Couch", Type = "success" })
    end)
end

local function dispatchKill(t)
    if not t then return false end
    local m = S.killMethod
    if m == "Couch Sweep Void" then return killCouchSweep(t, false)
    elseif m == "Couch Sweep Void (Fast)" then return killCouchSweep(t, true)
    elseif m == "Seat Sweep Void" then return killSeatSweep(t, S.killTool or "Chair")
    elseif m == "Bus Void" then return killVehicleVoid(t, "Bus", "BV")
    elseif m == "Car Void" then return killVehicleVoid(t, "FordGT", "CV")
    elseif m == "Give Tool to Target" then return killGive(t)
    elseif m == "House Ban Kill" then return houseBanKill(t.Name)
    elseif m == "Fling Down" then return flingDown(t)
    else return killCouchSweep(t, false) end
end

pcall(function() if type(Airflow.PreloadIcons)=="function" then Airflow:PreloadIcons() end end)

local Window = Airflow:CreateWindow({
    Name = "APEX HUB",
    LoadingSubtitle = "v11.2 - " .. LP.Name,
    ToggleKey = Enum.KeyCode.RightShift,
    Icon = "crown",
    Size = UDim2.fromOffset(S.winW, S.winH),
    Width = S.winW,
    Height = S.winH,
})

local winR = { frame=nil, sg=nil, uis=nil }
local function findWinFG()
    if winR.frame and winR.frame.Parent then return winR.frame, winR.sg end
    for _, key in ipairs({"Frame","Main","Container","Holder","MainFrame","GuiFrame","Root","ScreenGui"}) do
        local ok, obj = pcall(function() return Window[key] end)
        if ok and obj and typeof(obj)=="Instance" then
            if obj:IsA("GuiObject") then
                winR.frame = obj
                local cur = obj
                while cur and cur.Parent and not cur:IsA("ScreenGui") do cur = cur.Parent end
                if cur and cur:IsA("ScreenGui") then winR.sg = cur end
                return winR.frame, winR.sg
            elseif obj:IsA("ScreenGui") then winR.sg = obj end
        end
    end
    if not winR.sg then
        pcall(function()
            local pg = LP:FindFirstChild("PlayerGui")
            if pg then
                for _, o in ipairs(pg:GetChildren()) do
                    if o:IsA("ScreenGui") then
                        for _, d in ipairs(o:GetDescendants()) do
                            if d:IsA("TextLabel") and d.Text == "APEX HUB" then winR.sg = o return end
                        end
                    end
                end
            end
        end)
    end
    if not winR.sg then return nil, nil end
    local best
    for _, d in ipairs(winR.sg:GetDescendants()) do
        if d:IsA("Frame") and d.Size.X.Offset>300 and d.Size.Y.Offset>200 then
            if not best or d.Size.X.Offset*d.Size.Y.Offset > best.Size.X.Offset*best.Size.Y.Offset then best = d end
        end
    end
    winR.frame = best
    return best, winR.sg
end
local function applyWinSize(w, h)
    w = math.clamp(math.floor(w+0.5), 300, 2000)
    h = math.clamp(math.floor(h+0.5), 250, 1400)
    for _, m in ipairs({"SetSize","Resize","SetWindowSize","ResizeWindow","SetDimensions"}) do
        if type(Window[m])=="function" then
            local ok = pcall(function() Window[m](Window, UDim2.fromOffset(w,h)) end)
            if ok then return true end
        end
    end
    local fr = findWinFG()
    if fr then
        local ok = pcall(function() fr.Size = UDim2.fromOffset(w,h) end)
        if ok then return true end
    end
    return false
end
local function applyUIScale(s)
    s = math.clamp(s, 0.4, 1.6)
    local _, sg = findWinFG()
    if not sg then return false end
    if not winR.uis or not winR.uis.Parent then
        local u = sg:FindFirstChild("APEX_UIScale")
        if not u then u = Instance.new("UIScale") u.Name = "APEX_UIScale" u.Parent = sg end
        winR.uis = u
    end
    return pcall(function() winR.uis.Scale = s end)
end
local function fitScreen()
    local cam = workspace.CurrentCamera
    if not cam then return 860, 640 end
    local vp = cam.ViewportSize
    return math.clamp(vp.X-40, 340, 1400), math.clamp(vp.Y-60, 300, 900)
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
    HouseTab = Window:CreateTab({ Name = "House", Icon = "house" })
    MusicTab = Window:CreateTab({ Name = "Music", Icon = "music" })
    ProtectTab = Window:CreateTab({ Name = "Protect", Icon = "shield" })
    MiscTab = Window:CreateTab({ Name = "Misc", Icon = "settings" })
    CarsTab = Window:CreateTab({ Name = "Cars", Icon = "car" })
    TagsTab = Window:CreateTab({ Name = "Tags", Icon = "award" })

    local MoveBox = PlayerTab:CreateGroupbox({ Name = "Movement", Side = "Left" })
    MoveBox:CreateSlider({ Name = "Speed", Desc = "Walk speed", Min = 16, Max = 250, Default = S.spd, Callback = function(v)
        S.spd = v S.speed = true
        setLoop("phys", true, RunService.Heartbeat, function()
            local h = getHum()
            if h then h.WalkSpeed = S.spd end
        end)
    end })
    MoveBox:CreateSlider({ Name = "JumpPower", Desc = "Jump power", Min = 50, Max = 400, Default = S.jmp, Callback = function(v)
        S.jmp = v S.jump = true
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
        S.speed=false S.jump=false S.spd=16 S.jmp=50
        setLoop("phys", false) setLoop("physj", false)
        local h = getHum()
        if h then h.WalkSpeed = 16 h.UseJumpPower = true h.JumpPower = 50 end
        notify({ Title = "Reset", Content = "Restored", Type = "success" })
    end })

    local FlyBox = PlayerTab:CreateGroupbox({ Name = "Fly / Camera", Side = "Right" })
    FlyBox:CreateSlider({ Name = "Fly Speed (1-99)", Desc = "x200 base", Min = 1, Max = 99, Default = S.flySpd, Callback = function(v)
        S.flySpd = math.floor(v)
        if flyState.speedBox and flyState.speedBox.Parent then flyState.speedBox.Text = tostring(S.flySpd) end
    end })
    FlyBox:CreateToggle({ Name = "Fly Mode", Desc = "Opens fly panel", Flag = "fly", CurrentValue = S.fly, Callback = function(v)
        S.fly = v
        if v then
            flyBuildGUI()
            if not flyState.active then flyStart() end
        else
            flyStop()
        end
    end })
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
        if not cam or S.followCam then return end
        cam.CameraType = Enum.CameraType.Scriptable
        local cf = cam.CFrame
        setLoop("freecam", true, RunService.Heartbeat, function(dt)
            if S.followCam or isTyping() then return end
            local mv = Vector3.zero
            if UIS:IsKeyDown(Enum.KeyCode.W) then mv = mv + cf.LookVector end
            if UIS:IsKeyDown(Enum.KeyCode.S) then mv = mv - cf.LookVector end
            if UIS:IsKeyDown(Enum.KeyCode.A) then mv = mv - cf.RightVector end
            if UIS:IsKeyDown(Enum.KeyCode.D) then mv = mv + cf.RightVector end
            if UIS:IsKeyDown(Enum.KeyCode.Space) then mv = mv + Vector3.new(0,1,0) end
            if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then mv = mv - Vector3.new(0,1,0) end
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
    local function tpTo(x, y, z, n)
        local r = getHRP()
        if r then
            if y < -40 then S.allowVoid = os.clock()+3 end
            r.CFrame = CFrame.new(x,y,z)
            notify({ Title = "TP", Content = n or "Done", Type = "success" })
        end
    end
    for _, t in ipairs({
        {"Spawn",4,4,2},{"Hospital",-309,4,71},{"Criminal Base",-119,-28,235},
        {"Agency Base",178,3,-427},{"Portal Agency",672,4,-296},{"Electric",236,4,829},
        {"Above School",-370,50,173},{"Above Hotel",233,38,214},{"Apartment",-8,20,-161},
        {"Top of Mall",144,41,-148},{"Mountain",-670,251,765},{"Bank",-6,18,269},
        {"Secret (Void)",505,-75,143},{"Secret 1",223,-38,-153},{"Mansion",-350,45,-124},
        {"Police",-151,22,8},{"Workshop",0,4,-495},{"Limbo",17,-28,-61},
        {"Under Boat",-108,0,873},{"Billboard 1",-242,89,-549},
    }) do
        TPBox:CreateButton({ Name=t[1], Desc="TP to "..t[1], Callback=function() tpTo(t[2],t[3],t[4],t[1]) end })
    end
    TPBox:CreateButton({ Name="Save Position", Desc="Store location", Callback=function()
        local r = getHRP()
        if r then S.savedPos = r.CFrame notify({ Title="Saved", Content="Stored", Type="success" }) end
    end })
    TPBox:CreateButton({ Name="TP to Saved", Desc="Return to saved", Callback=function()
        local r = getHRP()
        if r and S.savedPos then
            if S.savedPos.Position.Y < -40 then S.allowVoid = os.clock()+3 end
            r.CFrame = S.savedPos
            notify({ Title="TP", Content="Back", Type="success" })
        else notify({ Title="TP", Content="No saved", Type="warning" }) end
    end })

    local ESPBox = VisualsTab:CreateGroupbox({ Name = "ESP", Side = "Left" })
    ESPBox:CreateToggle({ Name="ESP Players", Desc="Highlight + name", Flag="esp", CurrentValue=S.esp, Callback=function(v)
        S.esp = v
        if v then setLoop("espLoop", true, RunService.Heartbeat, espLoop) espLoop() else setLoop("espLoop", false) destroyESP() end
    end })
    ESPBox:CreateToggle({ Name="Show Name", Desc="Player name", Flag="espName", CurrentValue=S.espName, Callback=function(v) S.espName=v end })
    ESPBox:CreateToggle({ Name="Show Distance", Desc="Distance", Flag="espDist", CurrentValue=S.espDist, Callback=function(v) S.espDist=v end })
    ESPBox:CreateToggle({ Name="Show Health", Desc="HP", Flag="espHealth", CurrentValue=S.espHealth, Callback=function(v) S.espHealth=v end })
    ESPBox:CreateToggle({ Name="Tracers", Desc="Drawing lines", Flag="espTracers", CurrentValue=S.espTracers, Callback=function(v) S.espTracers=v end })
    ESPBox:CreateToggle({ Name="Box", Desc="Drawing box", Flag="espBox", CurrentValue=S.espBox, Callback=function(v) S.espBox=v end })
    ESPBox:CreateToggle({ Name="Vis Check", Desc="Hide if not visible", Flag="espVis", CurrentValue=S.espVis, Callback=function(v) S.espVis=v end })
    ESPBox:CreateToggle({ Name="Crosshair", Desc="Center dot", Flag="crosshair", CurrentValue=S.crosshair, Callback=function(v)
        S.crosshair = v
        if v then setLoop("cross", true, RunService.RenderStepped, crossLoop) else setLoop("cross", false) end
    end })
    ESPBox:CreateButton({ Name="Color: Red", Desc="ESP color", Callback=function() S.espCol=Color3.fromRGB(255,80,80) end })
    ESPBox:CreateButton({ Name="Color: Green", Desc="ESP color", Callback=function() S.espCol=Color3.fromRGB(80,255,80) end })
    ESPBox:CreateButton({ Name="Color: Blue", Desc="ESP color", Callback=function() S.espCol=Color3.fromRGB(80,130,255) end })
    ESPBox:CreateButton({ Name="Color: Yellow", Desc="ESP color", Callback=function() S.espCol=Color3.fromRGB(255,255,80) end })

    local EnvBox = VisualsTab:CreateGroupbox({ Name = "Environment", Side = "Right" })
    EnvBox:CreateToggle({ Name="Fullbright", Desc="Bright map", Flag="fullbright", CurrentValue=S.fullbright, Callback=function(v)
        S.fullbright = v
        if v then pcall(function() Light.Ambient=Color3.new(1,1,1) Light.OutdoorAmbient=Color3.new(1,1,1) Light.Brightness=2 end)
        else pcall(function() Light.Ambient=S.origAmbient Light.OutdoorAmbient=S.origOutdoor Light.Brightness=S.origBrightness end) end
    end })
    EnvBox:CreateToggle({ Name="Shaders", Desc="Contrast + bloom", Flag="shaders", CurrentValue=S.shaders, Callback=function(v)
        S.shaders = v
        local cc = Light:FindFirstChild("APEX_CC")
        local bl = Light:FindFirstChild("APEX_BL")
        if v then
            if not cc then cc=Instance.new("ColorCorrectionEffect") cc.Name="APEX_CC" cc.Parent=Light end
            cc.Contrast=0.25 cc.Saturation=0.25 cc.Brightness=0.04
            if not bl then bl=Instance.new("BloomEffect") bl.Name="APEX_BL" bl.Parent=Light end
            bl.Intensity=0.6 bl.Size=24
        else
            if cc then cc:Destroy() end
            if bl then bl:Destroy() end
        end
    end })
    EnvBox:CreateToggle({ Name="FPS Booster", Desc="Disable FX", Flag="fpsBoost", CurrentValue=S.fpsBoost, Callback=function(v)
        S.fpsBoost = v
        if v then
            S.fpsDisabled = {}
            local list = workspace:GetDescendants()
            for i = 1, #list do
                local d = list[i]
                if (d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Smoke") or d:IsA("Fire") or d:IsA("Sparkles") or d:IsA("Light")) and d.Enabled then
                    S.fpsDisabled[d] = true pcall(function() d.Enabled = false end)
                end
                if i % 500 == 0 then task.wait() end
            end
            pcall(function() Light.GlobalShadows=false settings().Rendering.QualityLevel=Enum.QualityLevel.Level01 end)
        else
            for inst, prop in pairs(S.fpsDisabled) do pcall(function() if inst and inst.Parent then inst.Enabled = prop end end) end
            table.clear(S.fpsDisabled)
            pcall(function() Light.GlobalShadows=true settings().Rendering.QualityLevel=Enum.QualityLevel.Automatic end)
        end
    end })
    EnvBox:CreateToggle({ Name="Invisible (Local)", Desc="Hide locally", Flag="inv", CurrentValue=S.inv, Callback=function(v)
        S.inv = v
        local c = getChar()
        if not c then return end
        for _, d in ipairs(c:GetDescendants()) do
            if d:IsA("BasePart") or d:IsA("Decal") then pcall(function() d.LocalTransparencyModifier = v and 1 or 0 end) end
        end
    end })
    EnvBox:CreateToggle({ Name="Rainbow Self", Desc="Color cycle", Flag="rainbowBody", CurrentValue=S.rainbowBody, Callback=function(v)
        S.rainbowBody = v
        setLoop("rbBody", v, RunService.Heartbeat, function()
            local c = getChar()
            if not c or os.clock()-S.rainbowBodyT<0.1 then return end
            S.rainbowBodyT = os.clock()
            local col = Color3.fromHSV((os.clock()*0.3)%1, 1, 1)
            for _, d in ipairs(c:GetDescendants()) do
                if d:IsA("BasePart") then pcall(function() d.Color = col end) end
            end
        end)
    end })

    local FollowBox = TrollTab:CreateGroupbox({ Name = "Follow Target", Side = "Left" })
    local tL = {}
    for _, p in ipairs(Players:GetPlayers()) do if p ~= LP then table.insert(tL, p.Name) end end
    if #tL == 0 then tL = {"(none)"} end
    targetDropdown = FollowBox:CreateDropdown({ Name="Select Target", Desc="Choose player", Options=tL, Default="(none)", Callback=function(v) S.target = Players:FindFirstChild(tostring(v)) end })
    FollowBox:CreateToggle({ Name="View Target", Desc="Spectate", Flag="view", CurrentValue=S.view, Callback=function(v)
        S.view = v
        if v then
            if S.followCam then S.followCam = false exitFollowCam() end
            setLoop("view", true, RunService.Heartbeat, function()
                local cam = workspace.CurrentCamera
                local t = S.target
                local th = t and t.Character and t.Character:FindFirstChildOfClass("Humanoid")
                if th and cam and cam.CameraSubject ~= th then
                    cam.CameraSubject = th cam.CameraType = Enum.CameraType.Custom
                end
            end)
        else
            setLoop("view", false)
            local cam = workspace.CurrentCamera
            local h = getHum()
            if cam and h then pcall(function() cam.CameraType=Enum.CameraType.Custom cam.CameraSubject=h end) end
        end
    end })
    FollowBox:CreateToggle({ Name="Glue (Follow)", Desc="TP to target", Flag="glue", CurrentValue=S.glue, Callback=function(v)
        S.glue = v
        setLoop("glue", v, RunService.Heartbeat, function()
            local t = S.target
            if not t or not t.Character then return end
            local tr = t.Character:FindFirstChild("HumanoidRootPart")
            local r = getHRP()
            if tr and r then r.CFrame = tr.CFrame * CFrame.new(0,0,2) end
        end)
    end })
    FollowBox:CreateToggle({ Name="Headsit", Desc="Sit on head", Flag="headsit", CurrentValue=S.headsit, Callback=function(v)
        S.headsit = v
        setLoop("head", v, RunService.Heartbeat, function()
            local t = S.target
            if not t or not t.Character then return end
            local head = t.Character:FindFirstChild("Head")
            local r = getHRP()
            if head and r then r.CFrame = head.CFrame * CFrame.new(0,2.4,0) end
        end)
    end })
    FollowBox:CreateButton({ Name="Jump Target", Desc="Force jump", Callback=function()
        if not S.target then notify({ Title="Jump", Content="Select target", Type="warning" }) return end
        jumpPlayer(S.target)
    end })
    FollowBox:CreateButton({ Name="Jump All", Desc="Force all", Callback=function()
        for _, p in ipairs(Players:GetPlayers()) do jumpPlayer(p) task.wait(0.05) end
    end })
    FollowBox:CreateToggle({ Name="Loop Jump All", Desc="Spam", Flag="loopJumpAll", CurrentValue=S.loopJumpAll, Callback=function(v)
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

    local SizeBox = TrollTab:CreateGroupbox({ Name = "Size + Fling", Side = "Right" })
    SizeBox:CreateButton({ Name="Stay Small", Desc="Shrink", Callback=function() clothesAct("CharacterSizeDown", 4) end })
    SizeBox:CreateButton({ Name="Back to Size", Desc="Restore", Callback=function() clothesAct("CharacterSizeUp", 1) end })
    SizeBox:CreateButton({ Name="Remove All Tools", Desc="Clear inventory", Callback=function()
        local ok, n = clearTools()
        notify({ Title="Tools", Content=ok and ("Removed "..tostring(n)) or tostring(n), Type=ok and "success" or "error" })
    end })
    SizeBox:CreateButton({ Name="Fling Couch", Desc="Couch + 9e8 fling", Callback=function()
        if not S.target then notify({ Title="Fling", Content="Select target", Type="warning" }) return end
        task.spawn(function()
            local ok = flingCouch(S.target)
            notify({ Title="Fling", Content=ok and "Started" or "Failed", Type=ok and "success" or "error" })
        end)
    end })
    SizeBox:CreateButton({ Name="Fling Ball", Desc="SoccerBall fling", Callback=function()
        if not S.target then notify({ Title="Fling", Content="Select target", Type="warning" }) return end
        task.spawn(function()
            local ok = flingBall(S.target)
            notify({ Title="Fling", Content=ok and "Started" or "Failed", Type=ok and "success" or "error" })
        end)
    end })
    SizeBox:CreateButton({ Name="Fling Bus", Desc="Bus sweep", Callback=function()
        if not S.target then notify({ Title="Fling", Content="Select target", Type="warning" }) return end
        task.spawn(function()
            local ok = flingBus(S.target)
            notify({ Title="Fling", Content=ok and "Started" or "Failed", Type=ok and "success" or "error" })
        end)
    end })
    SizeBox:CreateButton({ Name="Fling Boat", Desc="MilitaryBoat spin", Callback=function()
        if not S.target then notify({ Title="Fling", Content="Select target", Type="warning" }) return end
        task.spawn(function()
            local ok = flingBoat(S.target)
            notify({ Title="Fling", Content=ok and "Started" or "Failed", Type=ok and "success" or "error" })
        end)
    end })
    SizeBox:CreateButton({ Name="Stop Boat Fling", Desc="Stop spin", Callback=function()
        S.flingBoatActive = false
        local v = workspace:FindFirstChild("Vehicles")
        local b = v and v:FindFirstChild(LP.Name.."Car")
        if b and b.PrimaryPart then
            for _, o in ipairs(b.PrimaryPart:GetChildren()) do
                if o:IsA("BodyAngularVelocity") or o:IsA("BodyVelocity") then o:Destroy() end
            end
        end
        deleteVehicles()
    end })
    SizeBox:CreateButton({ Name="Auto Fling All", Desc="Fling all players", Callback=function()
        task.spawn(function()
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LP and p.Character then
                    flingCouch(p)
                    local endt = tick()+3
                    while S.flingActive and tick()<endt do task.wait(0.1) end
                    task.wait(0.3)
                end
            end
        end)
    end })
    SizeBox:CreateButton({ Name="Dupe Couch (25x)", Desc="Chaos dupe", Callback=function() dupeCouch() end })

    local KillBox = KillTab:CreateGroupbox({ Name = "Kill Control", Side = "Left" })
    local kTL = {}
    for _, p in ipairs(Players:GetPlayers()) do if p ~= LP then table.insert(kTL, p.Name) end end
    if #kTL == 0 then kTL = {"(none)"} end
    killTargetDropdown = KillBox:CreateDropdown({ Name="Select Target", Desc="Choose target", Options=kTL, Default="(none)", Callback=function(v) S.target = Players:FindFirstChild(tostring(v)) end })
    KillBox:CreateDropdown({ Name="Kill Tool", Desc="For Seat Sweep / Give", Options=KillTools, Default="Bomb", Callback=function(v) S.killTool = tostring(v) logKill("Tool: "..S.killTool) end })
    KillBox:CreateDropdown({ Name="Kill Method", Desc="Choose method", Options={"Couch Sweep Void","Couch Sweep Void (Fast)","Seat Sweep Void","Bus Void","Car Void","Give Tool to Target","House Ban Kill","Fling Down"}, Default="Couch Sweep Void", Callback=function(v) S.killMethod = tostring(v) logKill("Method: "..S.killMethod) end })
    KillBox:CreateButton({ Name="Kill Target", Desc="Kill selected", Callback=function()
        if S.killInProgress then notify({ Title="Kill", Content="Busy", Type="warning" }) return end
        local t = S.target
        if not t then notify({ Title="Kill", Content="Select target", Type="warning" }) return end
        task.spawn(function()
            local ok = dispatchKill(t)
            notify({ Title="Kill", Content=ok and ("Killed "..t.Name) or ("Failed: "..tostring(S.lastLog)), Type=ok and "success" or "error" })
        end)
    end })
    KillBox:CreateButton({ Name="Kill All", Desc="All alive", Callback=function()
        if S.killInProgress then return end
        task.spawn(function()
            local n, k = 0, 0
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LP and p.Character then
                    local h = p.Character:FindFirstChildOfClass("Humanoid")
                    if h and h.Health > 0 then
                        local lh = getHum()
                        if not lh or lh.Health <= 0 then break end
                        n = n + 1
                        local ok = dispatchKill(p)
                        if ok then k = k + 1 end
                        task.wait(0.6)
                    end
                end
            end
            if n > 0 then notify({ Title="Kill All", Content=k.."/"..n.." killed", Type="warning" }) end
        end)
    end })
    KillBox:CreateButton({ Name="Bring Target", Desc="Couch sweep bring", Callback=function()
        if S.killInProgress or not S.target then return end
        task.spawn(function()
            local ok = bringCouchSweep(S.target)
            notify({ Title="Bring", Content=ok and (S.target.Name.." brought") or "Failed", Type=ok and "success" or "warning" })
        end)
    end })
    KillBox:CreateButton({ Name="TP to Target", Desc="TP near target", Callback=function()
        local t = S.target local r = getHRP()
        if t and t.Character and r then
            local tr = t.Character:FindFirstChild("HumanoidRootPart")
            if tr then r.CFrame = tr.CFrame*CFrame.new(0,0,4) end
        end
    end })
    KillBox:CreateButton({ Name="Kill Self", Desc="Reset", Callback=function()
        local h = getHum() if h then h.Health = 0 end
    end })

    local LogBox = KillTab:CreateGroupbox({ Name = "Kill Log", Side = "Right" })
    LogBox:CreateButton({ Name="Show Last", Desc="Last status", Callback=function()
        notify({ Title="Kill Log", Content=S.lastLog~="" and S.lastLog or "(empty)", Type="info", Duration=10 })
    end })
    LogBox:CreateButton({ Name="Show Full", Desc="All logs", Callback=function()
        notify({ Title="Kill Log ("..#S.killLog..")", Content=#S.killLog>0 and table.concat(S.killLog,"\n") or "(empty)", Type="info", Duration=15 })
    end })
    LogBox:CreateButton({ Name="Clear Log", Desc="Reset", Callback=function()
        table.clear(S.killLog) S.lastLog="" notify({ Title="Log", Content="Cleared", Type="success" })
    end })

    local AvRefresh = AvatarTab:CreateGroupbox({ Name = "Avatar + RGB", Side = "Left" })
    AvRefresh:CreateButton({ Name="Refresh Character", Desc="Reload", Callback=function() refreshChar() end })
    AvRefresh:CreateButton({ Name="Invisible (FE)", Desc="ChangeCharacterBody", Callback=function()
        local ok = setBodyInvis()
        notify({ Title="Invisible", Content=ok and "Sent" or "Failed", Type=ok and "success" or "error" })
    end })
    AvRefresh:CreateToggle({ Name="Body RGB", Desc="ChangeBodyColor loop", Flag="rainbowBodyFE", CurrentValue=false, Callback=function(v)
        setLoop("bodyFE", v, RunService.Heartbeat, function()
            if os.clock()-(S.bodyFET or 0)<0.5 then return end
            S.bodyFET = os.clock()
            S.bIdx = (S.bIdx or 0) % #BODY_RGB_NAMES + 1
            setBodyColor(BODY_RGB_NAMES[S.bIdx])
        end)
    end })
    AvRefresh:CreateToggle({ Name="Hair RGB", Desc="1Max1y loop", Flag="rainbowHair", CurrentValue=S.rainbowHair, Callback=function(v)
        S.rainbowHair = v
        setLoop("hair", v, RunService.Heartbeat, function()
            if os.clock()-(S.hairT or 0)<0.1 then return end
            S.hairT = os.clock()
            S.hIdx = (S.hIdx or 0) % #HAIR_COLS + 1
            setHairColor(HAIR_COLS[S.hIdx])
        end)
    end })
    local AvChars = AvatarTab:CreateGroupbox({ Name = "Characters", Side = "Right" })
    local function cBtn(label, parts, name)
        AvChars:CreateButton({ Name=label, Desc="Apply character", Callback=function()
            local ok = setCharChange(parts, name or "APEX")
            notify({ Title="Avatar", Content=ok and label or "Failed", Type=ok and "success" or "error" })
        end })
    end
    cBtn("Headless", {1,1,1,1,1,134082579})
    cBtn("The Overseer", {81725326,81725366,81725392,1,1,1})
    cBtn("Korblox", {139607770,139607625,139607570,139607718,139607673,1})
    cBtn("Ice Knight", {1,139572697,139572600,139572888,139572789,139572973})
    cBtn("French Fries Gang", {5392155773,5392150804,5392146467,5392152751,5392148570,1})
    cBtn("Small Men", {14731377941,14731377894,14731377875,14731384498,14731377938,0}, "Stick Bug")

    local HouseBox = HouseTab:CreateGroupbox({ Name = "House Controls", Side = "Left" })
    HouseBox:CreateButton({ Name="Curtains", Desc="Toggle", Callback=function() houseAct("Curtains") end })
    HouseBox:CreateButton({ Name="Lock Doors", Desc="Toggle", Callback=function() houseAct("LockDoors") end })
    HouseBox:CreateButton({ Name="Garage Door", Desc="Toggle", Callback=function() houseAct("GarageDoor") end })
    HouseBox:CreateButton({ Name="Fire ON", Desc="Enable", Callback=function() houseAct("PlayerWantsFireOnFirePassNotShowingAnyone") end })
    HouseBox:CreateButton({ Name="Sell House", Desc="Sell", Callback=function() houseChoice("PlayerSellHouse") end })
    HouseBox:CreateButton({ Name="Buy Random House", Desc="For Sale + BuildProperty", Callback=function()
        task.spawn(function()
            local lots = workspace:FindFirstChild("001_Lots")
            if not lots then return end
            local picked
            for _, lot in ipairs(lots:GetChildren()) do
                if lot.Name == "For Sale" then
                    for _, num in ipairs(lot:GetDescendants()) do
                        if num:IsA("NumberValue") and num.Name=="Number" and num.Value>=10 and num.Value<25 then
                            picked = { lot=lot, num=num.Value } break
                        end
                    end
                    if picked then break end
                end
            end
            if not picked then return end
            local buy = picked.lot:FindFirstChild("BuyHouse")
            local lRoot = getHRP()
            if buy and buy:IsA("BasePart") and lRoot then
                lRoot.CFrame = buy.CFrame + Vector3.new(0,-6,0)
                task.wait(0.5)
                local cd = buy:FindFirstChild("ClickDetector")
                if cd then pcall(function() fireclickdetector(cd) end) end
            end
            task.wait(0.5)
            local bR = getLotBuildR()
            if bR then pcall(function() bR:FireServer(picked.num, "056_House") end) end
        end)
    end })
    HouseBox:CreateButton({ Name="House Ban Kill", Desc="Ban target", Callback=function()
        if not S.target then notify({ Title="House Ban", Content="Select target", Type="warning" }) return end
        task.spawn(function() houseBanKill(S.target.Name) end)
    end })
    HouseBox:CreateButton({ Name="Remove House Ban", Desc="Try unban", Callback=function()
        local re, ch = getHouseR(), getHouseChoiceR()
        for _, a in ipairs({{re,{"UnbanHouse"}},{re,{"RemoveHouseBan"}},{re,{"Unban"}},{ch,{"UnbanHouse"}},{ch,{"RemoveHouseBan"}}}) do
            if a[1] then pcall(function() a[1]:FireServer(unpack(a[2])) end) end
        end
    end })

    local HouseColor = HouseTab:CreateGroupbox({ Name = "House Color", Side = "Right" })
    local hcols = {
        {"Red",Color3.new(1,0,0.05)},{"Orange",Color3.new(1,0.5,0)},{"Yellow",Color3.new(1,0.97,0.06)},
        {"Green",Color3.new(0,1,0.19)},{"Cyan",Color3.new(0.07,1,0.95)},{"Blue",Color3.new(0,0.19,1)},
        {"Purple",Color3.new(0.53,0,1)},{"Pink",Color3.new(1,0,0.72)},{"White",Color3.new(1,1,1)},{"Black",Color3.new(0,0,0)},
    }
    for _, c in ipairs(hcols) do
        HouseColor:CreateButton({ Name=c[1], Desc="House color", Callback=function()
            houseColor(c[2])
        end })
    end
    HouseColor:CreateToggle({ Name="Rainbow House", Desc="Auto cycle", Flag="rainbowHouse", CurrentValue=S.rainbowHouse, Callback=function(v)
        S.rainbowHouse = v
        setLoop("rbHouse", v, RunService.Heartbeat, function()
            if os.clock()-(S.rbHT or 0)<0.1 then return end
            S.rbHT = os.clock()
            S.rIdxH = S.rIdxH % #RAINBOW_COLS + 1
            houseColor(RAINBOW_COLS[S.rIdxH])
        end)
    end })

    local MusicCust = MusicTab:CreateGroupbox({ Name = "Car Music", Side = "Left" })
    local carMusicId = ""
    MusicCust:CreateInput({ Name="Car Music ID", Desc="Paste ID", Default="", Callback=function(v) carMusicId=v end })
    MusicCust:CreateButton({ Name="Play", Desc="Play custom", Callback=function() if carMusicId~="" then playCarMusic(carMusicId) end end })
    local HouseMusic = MusicTab:CreateGroupbox({ Name = "House Music", Side = "Right" })
    local houseMusicId = ""
    HouseMusic:CreateInput({ Name="House Music ID", Desc="Paste ID", Default="", Callback=function(v) houseMusicId=v end })
    HouseMusic:CreateButton({ Name="Play", Desc="Play custom", Callback=function() if houseMusicId~="" then playHouseMusic(houseMusicId) end end })
    local MusicSiren = MusicTab:CreateGroupbox({ Name = "Sirens", Side = "Left" })
    for _, s in ipairs({{"Sirene","530137633"},{"Siren Head","5681392704"},{"Alert","1001651643"},{"Nuke","6525690145"},{"WarGames","4526853870"}}) do
        MusicSiren:CreateButton({ Name=s[1], Desc="Play", Callback=function() playCarMusic(s[2]) end })
    end
    local MusicSongs = MusicTab:CreateGroupbox({ Name = "Songs", Side = "Right" })
    for _, s in ipairs({{"Moskau","135055100"},{"Darkie","7886361473"},{"2 Guns","17422075096"},{"Bomba","6896306675"},{"Mafia","6674211522"},{"Torture","147758746"},{"Scary","8325519723"},{"CocaCola","7944055563"},{"Funny","9094639541"}}) do
        MusicSongs:CreateButton({ Name=s[1], Desc="Play", Callback=function() playCarMusic(s[2]) end })
    end

    local ProtCore = ProtectTab:CreateGroupbox({ Name = "Core", Side = "Left" })
    local ProtAdv = ProtectTab:CreateGroupbox({ Name = "Advanced", Side = "Right" })
    local function syncProtect()
        local any = S.antiVoid or S.antiFling or S.antiSit or S.antiTP or S.antiRagdoll or S.antiFreeze or S.antiInvis or S.antiBring or S.antiCar or S.antiBug or S.antiKick or S.antiJump
        setLoop("prot", any, RunService.Heartbeat, function()
            local r = getHRP()
            if not r then return end
            local h = getHum()
            local now = os.clock()
            if S.antiVoid and r.Position.Y<-60 and not S.killInProgress and now>(S.allowVoid or 0) then
                r.CFrame = CFrame.new(0,65,0) r.AssemblyLinearVelocity = Vector3.zero
            end
            if S.antiFling and not S.killInProgress then
                local v = r.AssemblyLinearVelocity
                if v.Magnitude>350 then r.AssemblyLinearVelocity = v*0.04 end
            end
            if S.antiSit and h and h.Sit and not S.killInProgress then h.Sit = false end
            if S.antiRagdoll and h and h.PlatformStand then pcall(function() h.PlatformStand=false end) end
            if S.antiFreeze and r.Anchored and not S.killInProgress then r.Anchored = false end
            if S.antiInvis and not S.inv then
                local c = getChar()
                if c then for _, d in ipairs(c:GetDescendants()) do if (d:IsA("BasePart") or d:IsA("Decal")) and d.LocalTransparencyModifier>0.5 then d.LocalTransparencyModifier=0 end end end
            end
            if S.antiCar and not S.killInProgress then
                local v = r.AssemblyLinearVelocity
                if v.Magnitude>450 then r.AssemblyLinearVelocity=Vector3.zero end
            end
            if S.antiBug and h and h.Health<h.MaxHealth*0.5 then pcall(function() h.Health=h.MaxHealth end) end
            if S.antiKick and h and h.Health<=0 then pcall(function() h.Health=h.MaxHealth end) end
            if S.antiJump and h then pcall(function() h.UseJumpPower=true h.JumpPower=0 end)
            elseif S.antiJump==false and S.jump and h then pcall(function() h.UseJumpPower=true h.JumpPower=S.jmp end) end
            if (S.antiTP or S.antiBring) and not S.killInProgress then
                if S.lastSafePos and S.lastSafeTime then
                    local dt = now-S.lastSafeTime
                    if dt>0 and dt<0.15 and (r.Position-S.lastSafePos).Magnitude>200 then
                        r.CFrame = CFrame.new(S.lastSafePos) r.AssemblyLinearVelocity=Vector3.zero
                        S.lastSafePos=nil S.lastSafeTime=nil return
                    end
                end
                S.lastSafePos=r.Position S.lastSafeTime=now
            else S.lastSafePos=nil S.lastSafeTime=nil end
        end)
    end
    ProtCore:CreateToggle({ Name="Anti-Void", Desc="Recover", Flag="antiVoid", CurrentValue=S.antiVoid, Callback=function(v) S.antiVoid=v syncProtect() end })
    ProtCore:CreateToggle({ Name="Anti-Fling", Desc="Stop fling", Flag="antiFling", CurrentValue=S.antiFling, Callback=function(v) S.antiFling=v syncProtect() end })
    ProtCore:CreateToggle({ Name="Anti-Sit", Desc="Prevent seat", Flag="antiSit", CurrentValue=S.antiSit, Callback=function(v) S.antiSit=v syncProtect() end })
    ProtCore:CreateToggle({ Name="Anti-Ragdoll", Desc="Clear PlatformStand", Flag="antiRagdoll", CurrentValue=S.antiRagdoll, Callback=function(v) S.antiRagdoll=v syncProtect() end })
    ProtCore:CreateToggle({ Name="Anti-Freeze", Desc="Unanchor", Flag="antiFreeze", CurrentValue=S.antiFreeze, Callback=function(v) S.antiFreeze=v syncProtect() end })
    ProtCore:CreateToggle({ Name="Anti-Jump", Desc="No jump", Flag="antiJump", CurrentValue=S.antiJump, Callback=function(v) S.antiJump=v syncProtect() end })
    ProtCore:CreateToggle({ Name="Anti-Kick", Desc="Metatable", Flag="antiKick", CurrentValue=S.antiKick, Callback=function(v)
        S.antiKick = v
        if S.antiKickHooked or not v then syncProtect() return end
        local ok, mt = pcall(getrawmetatable, game)
        if not ok or not mt then return end
        local okRO = pcall(setreadonly, mt, false)
        if not okRO then return end
        local old = mt.__namecall
        local okH = pcall(function()
            mt.__namecall = newcclosure(function(self, ...)
                if S.antiKick and getnamecallmethod()=="Kick" then return nil end
                return old(self, ...)
            end)
        end)
        pcall(setreadonly, mt, true)
        if okH then S.antiKickHooked = true end
        syncProtect()
    end })
    ProtCore:CreateToggle({ Name="Anti-AFK", Desc="Prevent AFK", Flag="antiAfk", CurrentValue=S.antiAfk, Callback=function(v) S.antiAfk=v end })
    ProtAdv:CreateToggle({ Name="Anti-Car", Desc="Stop car vel", Flag="antiCar", CurrentValue=S.antiCar, Callback=function(v) S.antiCar=v syncProtect() end })
    ProtAdv:CreateToggle({ Name="Anti-Bug (Heal)", Desc="Heal <50%", Flag="antiBug", CurrentValue=S.antiBug, Callback=function(v) S.antiBug=v syncProtect() end })
    ProtAdv:CreateToggle({ Name="Anti-TP", Desc="Block TP", Flag="antiTP", CurrentValue=S.antiTP, Callback=function(v) S.antiTP=v syncProtect() end })
    ProtAdv:CreateToggle({ Name="Anti-Bring", Desc="Block bring", Flag="antiBring", CurrentValue=S.antiBring, Callback=function(v) S.antiBring=v syncProtect() end })
    ProtAdv:CreateToggle({ Name="Anti-Invisible", Desc="Force visible", Flag="antiInvis", CurrentValue=S.antiInvis, Callback=function(v) S.antiInvis=v syncProtect() end })

    local ServerBox = MiscTab:CreateGroupbox({ Name = "Server", Side = "Left" })
    ServerBox:CreateButton({ Name="Rejoin Server", Desc="Teleport same", Callback=function()
        pcall(function() TS:Teleport(game.PlaceId, LP) end)
        notify({ Title="Rejoin", Content="Teleporting...", Type="info" })
    end })
    ServerBox:CreateInput({ Name="Spam Message", Desc="Text", Default="", Callback=function(v) S.spamTxt=v end })
    ServerBox:CreateToggle({ Name="Chat Spam", Desc="Repeated", Flag="spam", CurrentValue=S.spam, Callback=function(v)
        S.spam = v
        if v then
            task.spawn(function()
                while S.spam do
                    if S.spamTxt ~= "" then
                        pcall(function()
                            local evt = RS:FindFirstChild("DefaultChatSystemChatEvents")
                            if evt then
                                local req = evt:FindFirstChild("SayMessageRequest")
                                if req then req:FireServer(S.spamTxt, "All") end
                            end
                        end)
                    end
                    task.wait(S.spamD or 3)
                end
            end)
        end
    end })
    ServerBox:CreateSlider({ Name="Spam Delay", Desc="Seconds", Min=1, Max=10, Default=S.spamD, Callback=function(v) S.spamD=v end })
    ServerBox:CreateToggle({ Name="Shiftlock", Desc="Toggle camera lock", Flag="shiftlock", CurrentValue=S.shiftlock, Callback=function(v) doShift(v) end })
    ServerBox:CreateToggle({ Name="Shiftlock Button", Desc="On-screen", Flag="shiftlockBtn", CurrentValue=true, Callback=function(v)
        if v then createShiftBtn()
        else if shiftUI and shiftUI.sg then pcall(function() shiftUI.sg:Destroy() end) shiftUI=nil end end
    end })
    ServerBox:CreateButton({ Name="Fix Movement", Desc="Reset broken", Callback=function()
        local h, r = getHum(), getHRP()
        if h then pcall(function() h.PlatformStand=false h.WalkSpeed=16 h.UseJumpPower=true h.JumpPower=50 h.AutoRotate=true end) end
        if r then
            pcall(function()
                for _, n in ipairs({"APEX_Vel","APEX_Gyro","APEX_CarVel"}) do
                    local o = r:FindFirstChild(n) if o then o:Destroy() end
                end
                r.Anchored = false
            end)
        end
        notify({ Title="Movement", Content="Fixed", Type="success" })
    end })
    ServerBox:CreateButton({ Name="Unload", Desc="Destroy hub", Callback=function() if _G.ApexBH_Cleanup then pcall(_G.ApexBH_Cleanup) end end })

    local LagBox = MiscTab:CreateGroupbox({ Name = "Lag Server", Side = "Right" })
    LagBox:CreateButton({ Name="Lag Once", Desc="One cycle", Callback=function()
        task.spawn(function()
            if not getCarR() then return end
            notify({ Title="Lag", Content="Lagging...", Type="warning" })
            for _, v in ipairs(VEHICLES) do pcall(function() spawnVehicle(v) end) task.wait(0.1) end
        end)
    end })
    LagBox:CreateToggle({ Name="Continuous Lag", Desc="Kick risk", Flag="lagServer", CurrentValue=S.lagServer, Callback=function(v)
        S.lagServer = v
        if v then
            notify({ Title="Lag", Content="Active - kick risk", Type="warning", Duration=4 })
            task.spawn(function()
                while S.lagServer do
                    for _, v in ipairs(VEHICLES) do
                        if not S.lagServer then break end
                        pcall(function() spawnVehicle(v) end)
                        task.wait(0.15)
                    end
                    task.wait(0.2)
                end
            end)
        end
    end })
    LagBox:CreateDropdown({ Name="Self Tool", Desc="Pick tool", Options=SELF_TOOLS, Default="Couch", Callback=function(v) S.selectedTool=tostring(v) end })
    LagBox:CreateButton({ Name="Get Self Tool", Desc="Give selected", Callback=function()
        local ok, err = giveTool(S.selectedTool or "Couch")
        notify({ Title="Tool", Content=ok and S.selectedTool or tostring(err), Type=ok and "success" or "error" })
    end })
    LagBox:CreateDropdown({ Name="Asset Tool", Desc="URL tool", Options=ASSET_TOOL_NAMES, Default="Money", Callback=function(v) S.selectedAsset=tostring(v) end })
    LagBox:CreateButton({ Name="Give Asset (Me)", Desc="Self", Callback=function()
        local trig = getTrigR() local a = ASSET_TOOLS[S.selectedAsset or "Money"]
        if not trig or not a then return end
        pcall(function() trig:FireServer("ToolGiveToServer", LP, a[1], a[2]) end)
    end })
    LagBox:CreateButton({ Name="Give Asset (All)", Desc="Everyone", Callback=function()
        local trig = getTrigR() local a = ASSET_TOOLS[S.selectedAsset or "Money"]
        if not trig or not a then return end
        for _, p in ipairs(Players:GetPlayers()) do
            pcall(function() trig:FireServer("ToolGiveToServer", p, a[1], a[2]) end)
            task.wait(0.05)
        end
    end })

    local UISettingsBox = MiscTab:CreateGroupbox({ Name = "UI Settings", Side = "Left" })
    UISettingsBox:CreateSlider({ Name="Window Width", Desc="px", Min=400, Max=1400, Default=S.winW, Callback=function(v) S.winW=v applyWinSize(v, S.winH) end })
    UISettingsBox:CreateSlider({ Name="Window Height", Desc="px", Min=300, Max=1000, Default=S.winH, Callback=function(v) S.winH=v applyWinSize(S.winW, v) end })
    UISettingsBox:CreateSlider({ Name="UI Scale", Desc="Scale", Min=0.5, Max=1.5, Default=S.uiScale, Callback=function(v) S.uiScale=v applyUIScale(v) end })
    UISettingsBox:CreateButton({ Name="Fit to Screen", Desc="Auto", Callback=function()
        local w,h = fitScreen() S.winW=w S.winH=h applyWinSize(w,h)
        notify({ Title="UI", Content="Fitted: "..w.."x"..h, Type="success" })
    end })
    UISettingsBox:CreateButton({ Name="Reset Size", Desc="860x640", Callback=function()
        S.winW=860 S.winH=640 S.uiScale=1 applyWinSize(860,640) applyUIScale(1)
    end })

    local CarsBox = CarsTab:CreateGroupbox({ Name = "Spawn Vehicles", Side = "Left" })
    for _, v in ipairs(VEHICLES) do
        CarsBox:CreateButton({ Name=v, Desc="Spawn "..v, Callback=function()
            local ok = spawnVehicle(v)
            notify({ Title="Car", Content=ok and ("Spawned "..v) or "Failed", Type=ok and "success" or "error" })
        end })
    end
    local BoatBox = CarsTab:CreateGroupbox({ Name = "Boats + Extra", Side = "Right" })
    BoatBox:CreateButton({ Name="Military Boat", Desc="Spawn", Callback=function() spawnBoat("MilitaryBoatFree") end })
    BoatBox:CreateButton({ Name="Delete All Vehicles", Desc="Clean", Callback=function() deleteVehicles() end })
    for _, c in ipairs(hcols) do
        BoatBox:CreateButton({ Name="Car: "..c[1], Desc="Car color", Callback=function() carColor(c[2]) end })
    end
    BoatBox:CreateToggle({ Name="Rainbow Car", Desc="Auto cycle", Flag="rainbowCar", CurrentValue=S.rainbowCar, Callback=function(v)
        S.rainbowCar = v
        setLoop("rbCar", v, RunService.Heartbeat, function()
            if os.clock()-(S.rbCT or 0)<0.1 then return end
            S.rbCT = os.clock()
            S.rIdxC = S.rIdxC % #RAINBOW_COLS + 1
            carColor(RAINBOW_COLS[S.rIdxC])
        end)
    end })

    local TagsBox = TagsTab:CreateGroupbox({ Name = "Job Tags", Side = "Left" })
    local customTag = "APEX"
    TagsBox:CreateInput({ Name="Custom Text", Desc="Shown on tag", Default="APEX", Callback=function(v) customTag=v~="" and v or "APEX" end })
    TagsBox:CreateDropdown({ Name="Select Tag", Desc="Icon", Options=TAG_NAMES, Default="Admin 1", Callback=function(v) S.selectedTag=tostring(v) end })
    TagsBox:CreateButton({ Name="Apply Tag", Desc="Give job", Callback=function()
        local id = TAG_MAP[S.selectedTag or "Admin 1"]
        if not id then return end
        local ok = giveJob(id, customTag, true)
        notify({ Title="Tags", Content=ok and ("Applied "..S.selectedTag) or "Failed", Type=ok and "success" or "error" })
    end })
    TagsBox:CreateInput({ Name="Custom Image ID", Desc="Tag icon", Default="", Callback=function(v) S.customTagId=v end })
    TagsBox:CreateButton({ Name="Apply Custom Tag", Desc="Use custom ID", Callback=function()
        if not S.customTagId or S.customTagId=="" then return end
        local ok = giveJob(S.customTagId, customTag, true)
        notify({ Title="Tags", Content=ok and "Applied" or "Failed", Type=ok and "success" or "error" })
    end })
    TagsBox:CreateButton({ Name="Remove Tag", Desc="Back to normal", Callback=function() giveJob("0","Player",true) end })
end)

if not okUI then
    warn("[APEX] UI failed: " .. tostring(errUI))
    notify({ Title="UI Error", Content=tostring(errUI), Type="error", Duration=15 })
    return
end

pcall(createShiftBtn)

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
    if t.Position.X < vp.X*0.4 and t.Position.Y > vp.Y*0.5 then return end
    S.touchState[t] = { lastPos = t.Position }
end))

addConn(UIS.TouchMoved:Connect(function(t, gpe)
    if not S.followCam then return end
    local st = S.touchState[t]
    if not st then return end
    local d = t.Position - st.lastPos
    st.lastPos = t.Position
    S.followAngle = S.followAngle - d.X*0.008
    S.followPitch = math.clamp(S.followPitch - d.Y*0.008, -0.5, 1.3)
end))

addConn(UIS.TouchEnded:Connect(function(t, gpe) S.touchState[t] = nil end))

addConn(LP.Idled:Connect(function()
    if S.antiAfk then
        pcall(function() VU:CaptureController() VU:ClickButton2(Vector2.new()) end)
    end
end))

local function updateDropdowns()
    local opts = {}
    for _, p in ipairs(Players:GetPlayers()) do if p ~= LP then table.insert(opts, p.Name) end end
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
            if cam and h then pcall(function() cam.CameraType=Enum.CameraType.Custom cam.CameraSubject=h end) end
        end
    end
    if S.espCache[pl] then
        local e = S.espCache[pl]
        if type(e)=="table" then
            if e.hl and e.hl.Parent then pcall(function() e.hl:Destroy() end) end
            if e.bg and e.bg.Parent then pcall(function() e.bg:Destroy() end) end
        end
        S.espCache[pl] = nil
    end
    task.delay(0.5, updateDropdowns)
end))

addConn(LP.CharacterAdded:Connect(function()
    task.wait(0.4)
    pcall(function() LP.DevEnableMouseLock = true end)
    if S.shiftlock then task.wait(0.3) doShift(true) end
    if S.noclip then
        local c = getChar()
        if c then
            S.noclipConn = RunService.Stepped:Connect(function()
                if not S.noclip then return end
                local cc = getChar()
                if not cc then return end
                for _, p in ipairs(cc:GetDescendants()) do
                    if p:IsA("BasePart") and p.CanCollide then pcall(function() p.CanCollide=false end) end
                end
            end)
            addConn(S.noclipConn)
        end
    end
    if S.inv then
        local c = getChar()
        if c then
            for _, d in ipairs(c:GetDescendants()) do
                if d:IsA("BasePart") or d:IsA("Decal") then pcall(function() d.LocalTransparencyModifier=1 end) end
            end
        end
    end
end))

_G.ApexBH_Cleanup = function()
    S.spam=false S.carFly=false S.fly=false S.freecam=false S.followCam=false
    S.esp=false S.glue=false S.headsit=false S.view=false S.inv=false S.rainbowBody=false S.rainbowHair=false
    S.speed=false S.jump=false S.antiVoid=false S.antiFling=false S.antiSit=false
    S.antiTP=false S.antiRagdoll=false S.antiFreeze=false S.antiInvis=false S.antiBring=false
    S.antiCar=false S.antiBug=false S.antiKick=false S.antiJump=false S.antiAfk=false
    S.killInProgress=false S.noclip=false S.rainbowHouse=false S.rainbowCar=false
    S.lagServer=false S.loopJumpAll=false S.crosshair=false S.flingActive=false S.flingBusActive=false S.flingBoatActive=false S.dupeCouchActive=false
    if S.noclipConn then pcall(function() S.noclipConn:Disconnect() end) S.noclipConn=nil end
    flyDestroyGUI()
    stopManualShift()
    pcall(function()
        local cam = workspace.CurrentCamera
        if cam and cam.CameraType==Enum.CameraType.Scriptable then
            cam.CameraType=Enum.CameraType.Custom
            local h = getHum()
            if h then cam.CameraSubject=h end
        end
    end)
    destroyESP()
    if crossLines then
        for _, ln in ipairs(crossLines) do if ln and ln.Remove then pcall(function() ln:Remove() end) end end
        crossLines = nil
    end
    if shiftUI and shiftUI.sg then pcall(function() shiftUI.sg:Destroy() end) end
    shiftUI = nil
    if S.carRoot then
        local bv = S.carRoot:FindFirstChild("APEX_CarVel")
        if bv then pcall(function() bv:Destroy() end) end
        S.carRoot = nil
    end
    local h = getHum()
    if h then pcall(function() h.WalkSpeed=16 h.UseJumpPower=true h.JumpPower=50 h.AutoRotate=true h.PlatformStand=false end) end
    pcall(function() workspace.FallenPartsDestroyHeight = -500 end)
    pcall(function() Light.Ambient=S.origAmbient Light.OutdoorAmbient=S.origOutdoor Light.Brightness=S.origBrightness end)
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    for _, c in pairs(loops) do pcall(function() c:Disconnect() end) end
    table.clear(conns) table.clear(loops)
    for _, ch in ipairs(workspace:GetChildren()) do if ch.Name:sub(1,5)=="APEX_" then pcall(function() ch:Destroy() end) end end
    for _, ch in ipairs(Light:GetChildren()) do if ch.Name:sub(1,5)=="APEX_" then pcall(function() ch:Destroy() end) end end
    pcall(function() if winR.uis and winR.uis.Parent then winR.uis:Destroy() end end)
    pcall(function()
        if type(Airflow.Destroy)=="function" then Airflow:Destroy()
        elseif type(Window.Destroy)=="function" then Window:Destroy() end
    end)
    _G.ApexBH_Cleanup = nil
end

notify({ Title="APEX HUB", Content="v11.2 Loaded - "..LP.Name, Duration=4, Type="success" })