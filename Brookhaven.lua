if _G.ApexBH_Cleanup then pcall(_G.ApexBH_Cleanup) end
pcall(function() workspace.FallenPartsDestroyHeight = -math.huge end)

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
local HttpService = game:GetService("HttpService")
local LP = Players.LocalPlayer
local HAS_DRAWING = type(Drawing) == "table" and type(Drawing.new) == "function"

local VOID_SEAT = CFrame.new(9999, -450, 9999)

local S = {
    spd = 16, jmp = 50, infJump = false,
    noclip = false, inv = false,
    fullbright = false,
    speedEnabled = false, jumpEnabled = false,
    fly = false, flySpd = 1, flyBase = 200,
    carFly = false, carSpd = 80, carRoot = nil,
    aimFov = 200, aimPart = "Head", aimPred = true, aimWall = true,
    aimFovCircle = false, fovStyle = "Glow",
    fovFill = false, fovFillStrength = 12, fovTransparency = 20,
    fovAnimated = true,
    esp = true, espName = false, roleColor = false,
    espCol = Color3.fromRGB(255, 80, 80),
    espTracers = false, espBox = false, crosshair = false,
    antiVoid = false, antiFling = false, antiSit = false,
    antiRagdoll = false, antiFreeze = false, antiInvis = false,
    antiKick = false, antiKickHooked = false,
    antiAfk = false, shiftlock = false,
    killMethod = "Couch Sweep Void", killTool = "Couch",
    killInProgress = false, allowVoid = 0,
    target = nil, viewTarget = false,
    selectedAsset = "Money",
    selectedTag = "Admin 1",
    farmRadius = 200, farmSpeed = 35, farmReturn = true,
    farmMode = "Normal",
    coinMagnet = false, coinMagnetRange = 80,
    hitbox = false, hitboxSize = 5,
    autoDodge = false, dodgeRange = 40, dodgePower = 80,
    antiGrief = false,
    autoWin = false,
    bhop = false, bhopPower = 5, bhopSpd = 0, bhopG = false,
    spin = false, spinMode = "Helicopter", spinAngle = 0, spinTrack = nil,
    dupeActive = false, flingActive = false,
    killLog = {}, lastLog = "",
    lastShot = 0, lastSwing = 0, lastThrow = 0, lastDodge = 0,
    lastSafePos = nil, lastSafeTime = nil,
    conns = {}, loops = {},
    botActive = false,
    mapCache = nil, mapSearchT = 0,
    roleCache = {},
    log = {},
    winW = 860, winH = 640, uiScale = 1.0,
    touchState = {},
}

-- ==================== SAVE / LOAD ====================
local CONFIG_FILE = "ApexBH_Settings.json"

local function isSerializable(v)
    local t = type(v)
    return t == "boolean" or t == "number" or t == "string"
end

local function saveSettings()
    local out = {}
    for k, v in pairs(S) do
        if isSerializable(v) then out[k] = v end
    end
    if type(writefile) == "function" then
        local ok = pcall(function() writefile(CONFIG_FILE, HttpService:JSONEncode(out)) end)
        return ok
    end
    return false
end

local function loadSettings()
    if type(isfile) ~= "function" or type(readfile) ~= "function" then return end
    if not isfile(CONFIG_FILE) then return end
    local ok, content = pcall(readfile, CONFIG_FILE)
    if not ok or type(content) ~= "string" or #content == 0 then return end
    local ok2, data = pcall(function() return HttpService:JSONDecode(content) end)
    if not ok2 or type(data) ~= "table" then return end
    for k, v in pairs(data) do
        if S[k] ~= nil and isSerializable(v) then
            S[k] = v
        end
    end
end

local function resetSettings()
    if type(delfile) == "function" and type(isfile) == "function" and isfile(CONFIG_FILE) then
        pcall(delfile, CONFIG_FILE)
    end
end

loadSettings()

local saveScheduled = false
local function scheduleSave()
    if saveScheduled then return end
    saveScheduled = true
    task.delay(2, function()
        saveScheduled = false
        pcall(saveSettings)
    end)
end

-- ==================== HELPERS ====================
local function char() return LP.Character end
local function hrp() local c = char() return c and c:FindFirstChild("HumanoidRootPart") end
local function hum() local c = char() return c and c:FindFirstChildOfClass("Humanoid") end
local function isTyping() return UIS:GetFocusedTextBox() ~= nil end

local function logKill(msg)
    local s = tostring(msg)
    S.lastLog = s
    table.insert(S.killLog, 1, string.format("[%s] %s", os.date("%H:%M:%S"), s))
    if #S.killLog > 25 then table.remove(S.killLog) end
    print("[APEX] " .. s)
end

local function notify(t)
    if type(t) == "string" then t = { Title = "APEX HUB", Content = t, Type = "info", Duration = 5 } end
    if type(Airflow.Notify) == "function" then
        local ok = pcall(function() Airflow:Notify(t) end)
        if ok then return end
    end
    warn("[APEX] " .. tostring(t.Title) .. ": " .. tostring(t.Content))
end

local function addConn(c) table.insert(S.conns, c) return c end
local function setLoop(name, on, ev, fn)
    if on and not S.loops[name] and ev and fn then S.loops[name] = ev:Connect(fn)
    elseif not on and S.loops[name] then S.loops[name]:Disconnect() S.loops[name] = nil end
end

local Controls
do
    task.spawn(function()
        for _ = 1, 20 do
            local ps = LP:FindFirstChild("PlayerScripts")
            if ps then
                local pm = ps:FindFirstChild("PlayerModule")
                if not pm then
                    local ok, res = pcall(function() return ps:WaitForChild("PlayerModule", 1) end)
                    if ok then pm = res end
                end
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

-- ==================== REMOTES ====================
local rCache = {}
local function findRemote(name)
    local c = rCache[name]
    if c and c.Parent then return c end
    rCache[name] = nil
    for _, cn in ipairs({"RE", "Remotes"}) do
        local ct = RS:FindFirstChild(cn)
        if ct then
            local r = ct:FindFirstChild(name)
            if r and (r:IsA("RemoteEvent") or r:IsA("RemoteFunction")) then rCache[name] = r return r end
        end
    end
    for _, d in ipairs(RS:GetDescendants()) do
        if d.Name == name and (d:IsA("RemoteEvent") or d:IsA("RemoteFunction")) then rCache[name] = d return d end
    end
end
local function findRAny(names)
    for _, n in ipairs(names) do local r = findRemote(n) if r then return r end end
end

local function getToolR() return findRAny({"1Too1l", "Tools"}) end
local function getClearR() return findRemote("1Clea1rTool1s") end
local function getCarR()
    local r = findRAny({"1Ca1r", "Car"})
    if r then return r end
    local re = RS:FindFirstChild("RE")
    if re then
        for _, ch in ipairs(re:GetChildren()) do
            if ch:IsA("RemoteEvent") and ch.Name:lower():gsub("1", "") == "car" and ch.Name ~= "1Player1sCa1r" then return ch end
        end
    end
end
local function getCarMusicR() return findRAny({"1Player1sCa1r", "PlayersCar"}) end
local function getTrigR() return findRAny({"1Playe1rTrigge1rEven1t", "PlayerTriggerEvent"}) end
local function getJobR() return findRAny({"1Jo1b", "Jobs"}) end
local function getAvatarOrigR() return findRemote("1Avata1rOrigina1l") end
local function getHouseR() return findRAny({"1Player1sHous1e", "PlayersHouse"}) end
local function getHouseChoiceR() return findRemote("1Player1sHous1eChoic1e") end
local function getClothesR() return findRemote("1Clothe1s") end
local function getBodyColR() return findRemote("ChangeBodyColor") end
local function getBodyInvR() return findRemote("ChangeCharacterBody") end
local function getWearR() return findRemote("Wear") end
local function getHairR() return findRemote("1Max1y") end
local function getHousePickR() return findRemote("1Gettin1gHous1e") end
local function getLotBuildR()
    local rem = RS:FindFirstChild("Remotes")
    if rem then
        local d = rem:FindFirstChild("Lot:BuildProperty")
        if d then return d end
        local lot = rem:FindFirstChild("Lot")
        if lot then return lot:FindFirstChild("BuildProperty") end
    end
end

local function waitTool(name, timeout)
    local t = timeout or 1.5
    local st = tick()
    while tick() - st < t do
        local bp = LP:FindFirstChild("Backpack")
        local c = char()
        local tool = (bp and bp:FindFirstChild(name)) or (c and c:FindFirstChild(name))
        if tool and tool:IsA("Tool") then return tool end
        task.wait(0.05)
    end
end

local function hasTool(name)
    local bp = LP:FindFirstChild("Backpack")
    local c = char()
    return (bp and bp:FindFirstChild(name)) or (c and c:FindFirstChild(name))
end

local function equipTool(name)
    local c = char()
    if not c then return false end
    local h = c:FindFirstChildOfClass("Humanoid")
    if not h then return false end
    if c:FindFirstChild(name) then return true end
    local bp = LP:FindFirstChild("Backpack")
    local t = bp and bp:FindFirstChild(name)
    if t then
        pcall(function() h:EquipTool(t) end)
        task.wait(0.1)
        local c2 = char()
        return c2 and c2:FindFirstChild(name) ~= nil
    end
    return false
end

local function giveTool(name)
    local r = getToolR()
    if not r then return false, "Tools remote missing" end
    local ok, err = pcall(function() r:InvokeServer("PickingTools", name) end)
    if not ok then return false, tostring(err) end
    task.wait(0.3)
    return waitTool(name, 1.2) and true or false, nil
end

local function clearTools()
    local r = getClearR()
    if not r then return false end
    pcall(function() r:FireServer("ClearAllTools") end)
    return true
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

-- ==================== KILL ====================
local function killCouchSweep(target)
    if S.killInProgress then return false end
    if not target or not target.Character then logKill("CS: no target") return false end
    local tHum = target.Character:FindFirstChildOfClass("Humanoid")
    local tRoot = target.Character:FindFirstChild("HumanoidRootPart")
    if not tHum or not tRoot then logKill("CS: target no parts") return false end
    if tHum.Health <= 0 then logKill("CS: already dead") return true end
    local lc = char()
    local lRoot = lc and lc:FindFirstChild("HumanoidRootPart")
    if not lc or not lRoot then logKill("CS: no local") return false end
    local original = lRoot.CFrame
    S.killInProgress = true
    clearTools()
    task.wait(0.2)
    local toolR = getToolR()
    if not toolR then logKill("CS: 1Too1l missing") S.killInProgress = false return false end
    pcall(function() toolR:InvokeServer("PickingTools", "Couch") end)
    task.wait(0.3)
    local bp = LP:FindFirstChild("Backpack")
    local couch = bp and bp:FindFirstChild("Couch")
    if not couch then couch = bp and bp:WaitForChild("Couch", 1.5) end
    if not couch then logKill("CS: couch not received") S.killInProgress = false return false end
    local s1 = couch:FindFirstChild("Seat1")
    local s2 = couch:FindFirstChild("Seat2")
    local h = couch:FindFirstChild("Handle")
    if not (s1 and s2 and h) then logKill("CS: couch parts missing") S.killInProgress = false return false end
    couch.Name = "Chaos.Couch"
    s1.Disabled = false
    s2.Disabled = true
    h.Name = "Handle "
    couch.Parent = lc
    task.wait(0.1)
    local bv = Instance.new("BodyVelocity")
    bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
    bv.P = 1250
    bv.Velocity = Vector3.zero
    bv.Parent = s1
    local start = tick()
    repeat
        for _ = 1, 35 do
            if not tRoot or not tRoot.Parent then break end
            if tHum.Sit then break end
            if tHum.Health <= 0 then break end
            local pos = tRoot.Position + (tRoot.Velocity / 2)
            pcall(function() s1.CFrame = CFrame.new(pos) * CFrame.new(-2, 2, 0) end)
            task.wait()
        end
        if tHum.Sit or tHum.Health <= 0 then break end
        if tick() - start > 10 then logKill("CS: timeout") break end
        pcall(function() bv:Destroy() end)
        pcall(function() couch.Parent = bp end)
        task.wait()
        pcall(function()
            local hh = couch:FindFirstChild("Handle ")
            if hh then hh.Name = "Handle" end
        end)
        task.wait(0.2)
        pcall(function() couch.Parent = lc end)
        task.wait()
        pcall(function() couch.Parent = bp end)
        pcall(function()
            local hh = couch:FindFirstChild("Handle")
            if hh then hh.Name = "Handle " end
        end)
        task.wait(0.2)
        pcall(function() couch.Parent = lc end)
        bv = Instance.new("BodyVelocity")
        bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
        bv.P = 1250
        bv.Velocity = Vector3.zero
        bv.Parent = s1
    until tHum.Sit or tHum.Health <= 0 or tick() - start > 10
    if tHum.Sit and tHum.Health > 0 then
        pcall(function() bv:Destroy() end)
        pcall(function() couch.Parent = bp end)
        task.wait()
        pcall(function()
            local hh = couch:FindFirstChild("Handle ")
            if hh then hh.Name = "Handle" end
        end)
        pcall(function() s1.CFrame = VOID_SEAT end)
        pcall(function() s2.CFrame = VOID_SEAT end)
        pcall(function() couch.Parent = lc end)
        task.wait(0.1)
        pcall(function() couch.Parent = bp end)
        task.wait(2)
    end
    local dead = not tHum.Parent or tHum.Health <= 0
    pcall(function() if bv and bv.Parent then bv:Destroy() end end)
    pcall(function() lRoot.CFrame = original end)
    S.killInProgress = false
    if dead then logKill("CS: killed " .. target.Name) return true end
    logKill("CS: survived")
    return false
end

local function bringCouchSweep(target)
    if S.killInProgress then return false end
    if not target or not target.Character then return false end
    local tHum = target.Character:FindFirstChildOfClass("Humanoid")
    local tRoot = target.Character:FindFirstChild("HumanoidRootPart")
    if not tHum or not tRoot or tHum.Health <= 0 then return false end
    local lc, lRoot = char(), hrp()
    if not lc or not lRoot then return false end
    local original = lRoot.CFrame
    S.killInProgress = true
    clearTools()
    task.wait(0.2)
    local toolR = getToolR()
    if not toolR then logKill("BCS: no 1Too1l") S.killInProgress = false return false end
    pcall(function() toolR:InvokeServer("PickingTools", "Couch") end)
    task.wait(0.3)
    local bp = LP:FindFirstChild("Backpack")
    local couch = bp and bp:FindFirstChild("Couch")
    if not couch then couch = bp and bp:WaitForChild("Couch", 1.5) end
    if not couch then logKill("BCS: no couch") S.killInProgress = false return false end
    local s1 = couch:FindFirstChild("Seat1")
    local s2 = couch:FindFirstChild("Seat2")
    local h = couch:FindFirstChild("Handle")
    if not (s1 and s2 and h) then logKill("BCS: parts missing") S.killInProgress = false return false end
    couch.Name = "Chaos.Couch"
    s1.Disabled = false
    s2.Disabled = true
    h.Name = "Handle "
    couch.Parent = lc
    task.wait(0.1)
    local bv = Instance.new("BodyVelocity")
    bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
    bv.P = 1250
    bv.Velocity = Vector3.zero
    bv.Parent = s1
    local endt = tick() + 10
    repeat
        for _ = 1, 35 do
            if not tRoot.Parent or tick() > endt then break end
            local pos = tRoot.Position + (tRoot.Velocity / 2)
            pcall(function() s1.CFrame = CFrame.new(pos) * CFrame.new(-2, 2, 0) end)
            task.wait()
        end
        if tHum.Sit or tick() > endt then break end
        pcall(function() bv:Destroy() end)
        pcall(function() couch.Parent = bp end)
        task.wait()
        pcall(function()
            local hh = couch:FindFirstChild("Handle ")
            if hh then hh.Name = "Handle" end
        end)
        task.wait(0.2)
        pcall(function() couch.Parent = lc end)
        task.wait()
        pcall(function() couch.Parent = bp end)
        pcall(function()
            local hh = couch:FindFirstChild("Handle")
            if hh then hh.Name = "Handle " end
        end)
        task.wait(0.2)
        pcall(function() couch.Parent = lc end)
        bv = Instance.new("BodyVelocity")
        bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
        bv.P = 1250
        bv.Velocity = Vector3.zero
        bv.Parent = s1
    until tHum.Sit or tick() > endt
    if not tHum.Sit then
        pcall(function() bv:Destroy() end)
        pcall(function() couch.Parent = bp end)
        pcall(function() lRoot.CFrame = original end)
        S.killInProgress = false
        logKill("BCS: not sat")
        return false
    end
    pcall(function() bv:Destroy() end)
    pcall(function() couch.Parent = bp end)
    task.wait()
    pcall(function()
        local hh = couch:FindFirstChild("Handle ")
        if hh then hh.Name = "Handle" end
    end)
    task.wait(0.15)
    pcall(function() couch.Parent = lc end)
    task.wait()
    pcall(function()
        s1.CFrame = original * CFrame.new(0, 2, 4)
        s2.CFrame = original * CFrame.new(0, 2, 4)
    end)
    task.wait(0.3)
    pcall(function() tHum.Sit = false end)
    pcall(function() tHum:ChangeState(Enum.HumanoidStateType.Jumping) end)
    task.wait(0.2)
    pcall(function() couch.Parent = bp end)
    pcall(function() lRoot.CFrame = original end)
    S.killInProgress = false
    logKill("BCS: brought " .. target.Name)
    return true
end

-- ==================== COPY HOUSE ====================
local function findMyLotNumber()
    local lots = workspace:FindFirstChild("001_Lots")
    if not lots then return nil end
    local myHouse = lots:FindFirstChild(LP.Name .. "House")
    if myHouse then
        for _, d in ipairs(myHouse:GetDescendants()) do
            if d:IsA("NumberValue") and d.Name == "Number" then return d.Value end
        end
    end
    for _, lot in ipairs(lots:GetChildren()) do
        if lot.Name == "For Sale" then
            for _, d in ipairs(lot:GetDescendants()) do
                if d:IsA("NumberValue") and d.Name == "Number" then return d.Value end
            end
        end
    end
end

local function detectHouseType(house)
    if not house then return nil end
    local attr = house:GetAttribute("HouseType") or house:GetAttribute("Type") or house:GetAttribute("PropertyType")
    if attr then return tostring(attr) end
    for _, child in ipairs(house:GetDescendants()) do
        if child:IsA("StringValue") and (child.Name:lower():find("type") or child.Name:lower():find("house")) then
            if child.Value and child.Value ~= "" then return tostring(child.Value) end
        end
    end
    for _, child in ipairs(house:GetChildren()) do
        if child:IsA("Model") or child:IsA("Folder") then
            local name = child.Name
            if name:match("^%d+") or name:lower():find("house") or name:lower():find("building") then
                return name
            end
        end
    end
end

local function copyTargetHouse(targetName)
    if not targetName or targetName == "(none)" then
        notify({ Title = "Copy House", Content = "Select target first", Type = "warning" })
        return
    end
    local target = Players:FindFirstChild(targetName)
    if not target then
        notify({ Title = "Copy House", Content = "Target offline", Type = "error" })
        return
    end
    local lots = workspace:FindFirstChild("001_Lots")
    if not lots then
        notify({ Title = "Copy House", Content = "Lots missing", Type = "error" })
        return
    end
    local targetHouse = lots:FindFirstChild(target.Name .. "House")
    if not targetHouse then
        notify({ Title = "Copy House", Content = targetName .. " has no house", Type = "warning" })
        return
    end
    logKill("=== COPY HOUSE DEBUG ===")
    logKill("Source: " .. targetHouse.Name)
    local houseType = detectHouseType(targetHouse)
    logKill("Detected type: " .. tostring(houseType))
    if not houseType then
        houseType = "049_House"
        logKill("Fallback: " .. houseType)
    end
    local myLot = findMyLotNumber()
    if not myLot then
        notify({ Title = "Copy House", Content = "No lot available", Type = "error" })
        return
    end
    logKill("My lot: " .. tostring(myLot))
    local buildR = getLotBuildR()
    if not buildR then
        notify({ Title = "Copy House", Content = "Build remote missing", Type = "error" })
        return
    end
    pcall(function() buildR:FireServer(myLot, houseType) end)
    notify({ Title = "Copy House", Content = "Building " .. houseType .. " on lot " .. myLot, Type = "success", Duration = 6 })
end

-- ==================== HOUSE BAN KILL ====================
local function houseBanKill(selectedName)
    if S.killInProgress then return false end
    local target = selectedName and Players:FindFirstChild(selectedName)
    if not target or not target.Character then logKill("HB: no target") return false end
    local lc, lRoot, lHum = char(), hrp(), hum()
    if not lRoot or not lHum then logKill("HB: no local") return false end
    local lots = workspace:FindFirstChild("001_Lots")
    local vehicles = workspace:FindFirstChild("Vehicles")
    if not lots or not vehicles then logKill("HB: workspace missing") return false end
    S.killInProgress = true
    local oldCF = lRoot.CFrame
    local myHouse = lots:FindFirstChild(LP.Name .. "House")
    if not myHouse then
        local picked
        for _, lot in ipairs(lots:GetChildren()) do
            if lot.Name == "For Sale" then
                for _, num in ipairs(lot:GetDescendants()) do
                    if num:IsA("NumberValue") and num.Name == "Number" and num.Value >= 10 and num.Value < 25 then
                        picked = { lot = lot, num = num.Value } break
                    end
                end
                if picked then break end
            end
        end
        if not picked then logKill("HB: no for-sale lot") S.killInProgress = false return false end
        local buy = picked.lot:FindFirstChild("BuyHouse")
        if buy and buy:IsA("BasePart") then
            lRoot.CFrame = buy.CFrame + Vector3.new(0, -6, 0)
            task.wait(0.5)
            local cd = buy:FindFirstChild("ClickDetector")
            if cd then pcall(function() fireclickdetector(cd) end) end
        end
        task.wait(0.5)
        local buildR = getLotBuildR()
        if buildR then pcall(function() buildR:FireServer(picked.num, "056_House") end) end
        task.wait(0.5)
        myHouse = lots:FindFirstChild(LP.Name .. "House")
    end
    if not myHouse then logKill("HB: no house owned") S.killInProgress = false return false end
    local number
    for _, x in ipairs(myHouse:GetDescendants()) do
        if x.Name == "Number" and x:IsA("NumberValue") then number = x.Value break end
    end
    local pickR = getHousePickR()
    if pickR and number then pcall(function() pickR:FireServer("PickingCustomHouse", "049_House", number) end) end
    task.wait(0.5)
    local pcar = vehicles:FindFirstChild(LP.Name .. "Car")
    if not pcar then
        lRoot.CFrame = CFrame.new(1118.81, 75.998, -1138.61)
        task.wait(0.5)
        spawnVehicle("Bus")
        task.wait(1)
        pcar = vehicles:FindFirstChild(LP.Name .. "Car")
    end
    if not pcar then logKill("HB: no bus") S.killInProgress = false return false end
    local body = pcar:FindFirstChild("Body")
    local seat = body and body:FindFirstChild("VehicleSeat")
    if seat and not lHum.Sit then
        local endt = tick() + 3
        repeat lRoot.CFrame = seat.CFrame * CFrame.new(0, math.random(-1, 1), 0) task.wait() until lHum.Sit or tick() > endt
    end
    if not lHum.Sit then logKill("HB: not in bus") S.killInProgress = false return false end
    local tHum = target.Character:FindFirstChildOfClass("Humanoid")
    local tRoot = target.Character:FindFirstChild("HumanoidRootPart")
    if not tHum or not tRoot then S.killInProgress = false return false end
    local angles = 0
    local endt = tick() + 8
    while tick() < endt and not tHum.Sit do
        angles = angles + 100
        local moveOffset = tHum.MoveDirection * tRoot.Velocity.Magnitude / 1.10
        local function fling(pos, ang)
            pcall(function() pcar:SetPrimaryPartCFrame(CFrame.new(tRoot.Position) * pos * ang) end)
        end
        fling(CFrame.new(0, 1.5, 0) + moveOffset, CFrame.Angles(math.rad(angles), 0, 0))
        fling(CFrame.new(0, -1.5, 0) + moveOffset, CFrame.Angles(math.rad(angles), 0, 0))
        fling(CFrame.new(2.25, 1.5, -2.25) + moveOffset, CFrame.Angles(math.rad(angles), 0, 0))
        fling(CFrame.new(-2.25, -1.5, 2.25) + moveOffset, CFrame.Angles(math.rad(angles), 0, 0))
        task.wait()
    end
    if tHum.Sit then
        local sp = myHouse:FindFirstChild("HouseSpawnPosition")
        if sp then pcall(function() pcar:SetPrimaryPartCFrame(CFrame.new(sp.Position)) end) end
        task.wait(0.2)
        local pos = lRoot.Position
        local region = Region3.new(pos - Vector3.new(30, 30, 30), pos + Vector3.new(30, 30, 30))
        local parts = workspace:FindPartsInRegion3(region, lRoot, math.huge)
        local banned = 0
        for _, v in ipairs(parts) do
            if v.Name == "HumanoidRootPart" then
                local plr = Players:FindFirstChild(v.Parent.Name)
                if plr and plr ~= LP then
                    banFromHouse(plr)
                    banned = banned + 1
                end
            end
        end
        logKill("HB: banned " .. banned .. " player(s)")
    else
        logKill("HB: target did not sit")
    end
    pcall(function() deleteVehicles() end)
    pcall(function() lRoot.CFrame = oldCF end)
    S.killInProgress = false
    return true
end

-- ==================== FLY (from scriptblox) ====================
local flyState = {
    active = false, up = false, down = false,
    gyro = nil, vel = nil, conn = nil,
    sg = nil, frame = nil, content = nil,
    speedBox = nil, flyBtn = nil, flyBtnStroke = nil, flyBtnShadow = nil,
    indicator = nil, updateVisual = nil, collapsed = false,
    drag = { active = false, start = nil, origin = nil },
    dragConn1 = nil, dragConn2 = nil,
    shadowTop = nil, shadowBot = nil,
}

local function flyStop()
    flyState.active = false
    if flyState.gyro then pcall(function() flyState.gyro:Destroy() end) flyState.gyro = nil end
    if flyState.vel then pcall(function() flyState.vel:Destroy() end) flyState.vel = nil end
    if flyState.conn then pcall(function() flyState.conn:Disconnect() end) flyState.conn = nil end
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
        local spd = S.flySpd * S.flyBase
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

local function flyDestroyGUI()
    flyStop()
    if flyState.dragConn1 then pcall(function() flyState.dragConn1:Disconnect() end) flyState.dragConn1 = nil end
    if flyState.dragConn2 then pcall(function() flyState.dragConn2:Disconnect() end) flyState.dragConn2 = nil end
    if flyState.sg and flyState.sg.Parent then pcall(function() flyState.sg:Destroy() end) end
    flyState.sg = nil
    flyState.frame = nil
    flyState.content = nil
    flyState.speedBox = nil
    flyState.flyBtn = nil
    flyState.updateVisual = nil
end

local function flyBuildGUI()
    if flyState.sg and flyState.sg.Parent then return end
    local pg = LP:FindFirstChild("PlayerGui")
    if not pg then return end
    local sg = Instance.new("ScreenGui")
    sg.Name = "APEX_FlyGUI"
    sg.ResetOnSpawn = false
    sg.DisplayOrder = 450
    sg.Parent = pg
    local fr = Instance.new("Frame")
    fr.Size = UDim2.new(0, 200, 0, 92)
    fr.Position = UDim2.new(0.03, 0, 0.35, 0)
    fr.BackgroundTransparency = 1
    fr.Active = true
    fr.Parent = sg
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
    local flyBtn, flyBtnStroke = flyMkBtn(content, 140, 32, 60, 32, Color3.fromRGB(10, 132, 255), "FLY", Color3.new(1, 1, 1), 11)
    local flyBtnShadow = Instance.new("UIShadow")
    flyBtnShadow.Color = Color3.fromRGB(10, 132, 255)
    flyBtnShadow.BlurRadius = UDim.new(0, 12)
    flyBtnShadow.Spread = UDim2.new(0, 2, 0, 2)
    flyBtnShadow.Offset = UDim2.new(0, 0, 0, 0)
    flyBtnShadow.Transparency = 0.4
    flyBtnShadow.Parent = flyBtn
    flyState.sg = sg
    flyState.frame = fr
    flyState.content = content
    flyState.speedBox = speedBox
    flyState.flyBtn = flyBtn
    flyState.flyBtnStroke = flyBtnStroke
    flyState.flyBtnShadow = flyBtnShadow
    flyState.indicator = indicator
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
        scheduleSave()
    end)
    plusBtn.MouseButton1Click:Connect(function()
        S.flySpd = math.min(99, S.flySpd + 1)
        speedBox.Text = tostring(S.flySpd)
        scheduleSave()
    end)
    minusBtn.MouseButton1Click:Connect(function()
        S.flySpd = math.max(1, S.flySpd - 1)
        speedBox.Text = tostring(S.flySpd)
        scheduleSave()
    end)
    flyBtn.MouseButton1Click:Connect(function()
        if flyState.active then flyStop() S.fly = false else flyStart() S.fly = true end
        scheduleSave()
    end)
    upBtn.MouseButton1Down:Connect(function() flyState.up = true end)
    upBtn.MouseButton1Up:Connect(function() flyState.up = false end)
    downBtn.MouseButton1Down:Connect(function() flyState.down = true end)
    downBtn.MouseButton1Up:Connect(function() flyState.down = false end)
    minBtn.MouseButton1Click:Connect(function()
        content.Visible = not content.Visible
        minBtn.Text = content.Visible and "-" or "+"
    end)
    xBtn.MouseButton1Click:Connect(function()
        S.fly = false
        scheduleSave()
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
        fr.Position = UDim2.new(flyState.drag.origin.X.Scale, flyState.drag.origin.X.Offset + delta.X, flyState.drag.origin.Y.Scale, flyState.drag.origin.Y.Offset + delta.Y)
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
    flyState.dragConn1 = UIS.InputChanged:Connect(onDragMove)
    flyState.dragConn2 = UIS.InputEnded:Connect(onDragEnd)
end

local function syncFly()
    if not S.fly then flyStop() return end
    flyBuildGUI()
    flyStart()
end

-- ==================== CAR FLY (FIXED) ====================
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
        local c = char()
        if not c then return end
        local h = c:FindFirstChildOfClass("Humanoid")
        if not h then return end
        local seat = h.SeatPart
        if not seat then
            if S.carRoot then
                local bv = S.carRoot:FindFirstChild("APEX_CarVel")
                if bv then pcall(function() bv:Destroy() end) end
                S.carRoot = nil
            end
            return
        end
        local vehicles = workspace:FindFirstChild("Vehicles")
        local car = vehicles and vehicles:FindFirstChild(LP.Name .. "Car")
        local root
        if car then
            root = car.PrimaryPart or car:FindFirstChild("Body") or seat
        else
            root = seat.AssemblyRootPart or seat.Parent or seat
            if not root:IsA("BasePart") then root = seat end
        end
        S.carRoot = root
        local bv = root:FindFirstChild("APEX_CarVel")
        if not bv then
            bv = Instance.new("BodyVelocity")
            bv.Name = "APEX_CarVel"
            bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
            bv.P = 1e6
            bv.Parent = root
        end
        local cam = workspace.CurrentCamera
        local dir = Vector3.zero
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
            if UIS:IsKeyDown(Enum.KeyCode.LeftControl) or UIS:IsKeyDown(Enum.KeyCode.LeftShift) then vy = vy - 1 end
        end
        bv.Velocity = dir * S.carSpd + Vector3.new(0, vy * S.carSpd, 0)
    end)
end

-- ==================== ESP ====================
local function espRemove(p)
    local e = S.espCache and S.espCache[p]
    if e then
        for _, o in ipairs(e) do pcall(function() if o and o.Parent then o:Destroy() end end) end
        S.espCache[p] = nil
    end
end

local function removeAllEsp()
    if not S.espCache then S.espCache = {} return end
    for p in pairs(S.espCache) do espRemove(p) end
end

local function espAdd(p)
    if p == LP then return end
    if not S.espCache then S.espCache = {} end
    espRemove(p)
    local c = p.Character
    if not c then return end
    local head = c:FindFirstChild("Head")
    local root = c:FindFirstChild("HumanoidRootPart")
    if not head or not root then return end
    local items = {}
    if S.esp then
        local hl = Instance.new("Highlight")
        hl.FillColor = S.espCol
        hl.OutlineColor = S.espCol
        hl.FillTransparency = 0.5
        hl.OutlineTransparency = 0
        hl.Adornee = c
        pcall(function() hl.Parent = LP:FindFirstChild("PlayerGui") end)
        table.insert(items, hl)
        items.hl = hl
    end
    if S.espName then
        local bb = Instance.new("BillboardGui")
        bb.Size = UDim2.new(0, 150, 0, 20)
        bb.StudsOffset = Vector3.new(0, 3, 0)
        bb.AlwaysOnTop = true
        bb.Adornee = head
        pcall(function() bb.Parent = LP:FindFirstChild("PlayerGui") end)
        local nl = Instance.new("TextLabel")
        nl.Size = UDim2.new(1, 0, 1, 0)
        nl.BackgroundTransparency = 1
        nl.Text = p.Name
        nl.TextColor3 = S.espCol
        nl.Font = Enum.Font.GothamBold
        nl.TextSize = 12
        nl.TextStrokeTransparency = 0.5
        nl.Parent = bb
        table.insert(items, bb)
        items.nl = nl
    end
    S.espCache[p] = items
end

local function espUpdate()
    if not S.espCache then S.espCache = {} end
    local toRemove = {}
    for p, e in pairs(S.espCache) do
        if not p.Character then
            table.insert(toRemove, p)
        else
            local c = p.Character
            local root = c:FindFirstChild("HumanoidRootPart")
            if e.hl then
                pcall(function() e.hl.FillColor = S.espCol e.hl.OutlineColor = S.espCol end)
            end
            if e.nl and root then
                local mr = hrp()
                local d = mr and math.floor((root.Position - mr.Position).Magnitude) or 0
                pcall(function() e.nl.Text = p.Name .. " [" .. d .. "m]" end)
                pcall(function() e.nl.TextColor3 = S.espCol end)
            end
        end
    end
    for _, p in ipairs(toRemove) do espRemove(p) end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and not S.espCache[p] and p.Character then
            if S.esp or S.espName then espAdd(p) end
        end
    end
end

-- ==================== ANTI-AIM / PROTECT ====================
local function aaStep()
    if not S.aaOn then return end
    local c = char() local r = hrp() local h = hum()
    if not c or not r or not h or h.Health <= 0 then return end
    local f = 32767 * math.clamp(S.aaPower or 5, 1, 10) / 10
    local v = Vector3.new(
        (math.random() < 0.5 and -1 or 1) * f,
        math.random() * 2 * f - f,
        (math.random() < 0.5 and -1 or 1) * f
    )
    pcall(function() r.AssemblyLinearVelocity = v end)
end

local function toggleNoclip(on)
    S.noclip = on
    if S.noclipConn then pcall(function() S.noclipConn:Disconnect() end) S.noclipConn = nil end
    if not on then
        local c = getChar()
        if c then for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then pcall(function() p.CanCollide = true end) end end end
        return
    end
    S.noclipConn = RunService.Stepped:Connect(function()
        if not S.noclip then return end
        local c = char()
        if not c then return end
        for _, p in ipairs(c:GetDescendants()) do
            if p:IsA("BasePart") and p.CanCollide then pcall(function() p.CanCollide = false end) end
        end
    end)
    addConn(S.noclipConn)
end

local function toggleInvis(on)
    S.invis = on
    if S.invisHB then pcall(function() S.invisHB:Disconnect() end) S.invisHB = nil end
    if on then
        S.invisHB = RunService.Heartbeat:Connect(function()
            if not S.invis then return end
            local r = hrp()
            if not r then return end
            S.invisReal = r.CFrame
            pcall(function() r.CFrame = S.invisReal * CFrame.new(0, -200000, 0) end)
        end)
        addConn(S.invisHB)
    else
        local r = hrp()
        if r and S.invisReal then pcall(function() r.CFrame = S.invisReal end) end
        S.invisReal = nil
    end
end

-- ==================== WINDOW ====================
pcall(function() if type(Airflow.PreloadIcons) == "function" then Airflow:PreloadIcons() end end)

local Window = Airflow:CreateWindow({
    Name = "APEX HUB",
    LoadingSubtitle = LP.Name,
    ToggleKey = Enum.KeyCode.RightShift,
    Icon = "crown",
    Size = UDim2.fromOffset(S.winW, S.winH),
})

local function safeTab(name, icon)
    local ok, tab = pcall(function() return Window:CreateTab({ Name = name, Icon = icon }) end)
    if ok and tab then return tab end
    local ok2, tab2 = pcall(function() return Window:CreateTab({ Name = name, Icon = "settings" }) end)
    if ok2 and tab2 then return tab2 end
end

local PlayerTab = safeTab("Player", "user")
local TeleportTab = safeTab("Teleport", "map-pin")
local VisualsTab = safeTab("Visuals", "eye")
local TrollTab = safeTab("Troll", "smile")
local KillTab = safeTab("Kill", "target")
local HouseTab = safeTab("House", "house")
local MiscTab = safeTab("Misc", "settings")

if not PlayerTab then
    warn("[APEX] Failed to create tabs")
    return
end

local targetDropdown, killTargetDropdown, houseCopyTarget

-- ==================== PLAYER TAB ====================
local MoveBox = PlayerTab:CreateGroupbox({ Name = "Movement", Side = "Left" })
local FlyBox = PlayerTab:CreateGroupbox({ Name = "Fly", Side = "Right" })

MoveBox:CreateSlider({
    Name = "Speed", Min = 16, Max = 250, Default = S.spd,
    Callback = function(v)
        S.spd = v S.speedEnabled = true
        setLoop("phys", true, RunService.Heartbeat, function()
            local h = hum()
            if h then h.WalkSpeed = S.spd end
        end)
        scheduleSave()
    end,
})
MoveBox:CreateSlider({
    Name = "Jump Power", Min = 50, Max = 400, Default = S.jmp,
    Callback = function(v)
        S.jmp = v S.jumpEnabled = true
        setLoop("physj", true, RunService.Heartbeat, function()
            local h = hum()
            if h then h.UseJumpPower = true h.JumpPower = S.jmp end
        end)
        scheduleSave()
    end,
})
MoveBox:CreateToggle({
    Name = "Infinite Jump", Flag = "infJump", CurrentValue = S.infJump,
    Callback = function(v) S.infJump = v scheduleSave() end,
})
MoveBox:CreateToggle({
    Name = "Noclip", Flag = "noclip", CurrentValue = S.noclip,
    Callback = function(v) toggleNoclip(v) scheduleSave() end,
})
MoveBox:CreateButton({
    Name = "Reset Movement",
    Callback = function()
        S.speedEnabled = false S.jumpEnabled = false S.spd = 16 S.jmp = 50
        setLoop("phys", false) setLoop("physj", false)
        local h = hum()
        if h then h.WalkSpeed = 16 h.UseJumpPower = true h.JumpPower = 50 end
        scheduleSave()
        notify({ Title = "Reset", Content = "Movement restored", Type = "success" })
    end,
})

FlyBox:CreateSlider({
    Name = "Fly Speed (1-99)", Min = 1, Max = 99, Default = S.flySpd,
    Callback = function(v)
        S.flySpd = math.floor(v)
        if flyState.speedBox and flyState.speedBox.Parent then flyState.speedBox.Text = tostring(S.flySpd) end
        scheduleSave()
    end,
})
FlyBox:CreateToggle({
    Name = "Fly Mode", Flag = "fly", CurrentValue = S.fly,
    Callback = function(v) S.fly = v syncFly() scheduleSave() end,
})
FlyBox:CreateToggle({
    Name = "Car Fly", Flag = "carFly", CurrentValue = S.carFly,
    Callback = function(v) S.carFly = v syncCarFly() scheduleSave() end,
})
FlyBox:CreateSlider({
    Name = "Car Speed", Min = 20, Max = 400, Default = S.carSpd,
    Callback = function(v) S.carSpd = v scheduleSave() end,
})

-- ==================== TELEPORT TAB ====================
local TPBox = TeleportTab:CreateGroupbox({ Name = "Locations", Side = "Left" })
local TPBox2 = TeleportTab:CreateGroupbox({ Name = "Extras", Side = "Right" })

local function tpTo(x, y, z, n)
    local r = hrp()
    if r then
        if y < -40 then S.allowVoid = os.clock() + 3 end
        r.CFrame = CFrame.new(x, y, z)
        notify({ Title = "TP", Content = n or "Done", Type = "success" })
    end
end

for _, t in ipairs({
    { "Spawn", 4, 4, 2 }, { "Hospital", -309, 4, 71 }, { "Criminal Base", -119, -28, 235 },
    { "Agency Base", 178, 3, -427 }, { "Portal Agency", 672, 4, -296 }, { "Electric", 236, 4, 829 },
    { "Above School", -370, 50, 173 }, { "Above Hotel", 233, 38, 214 }, { "Apartment", -8, 20, -161 },
    { "Top of Mall", 144, 41, -148 }, { "Mountain", -670, 251, 765 }, { "Bank", -6, 18, 269 },
    { "Secret (Void)", 505, -75, 143 }, { "Mansion", -350, 45, -124 }, { "Police", -151, 22, 8 },
}) do
    TPBox:CreateButton({ Name = t[1], Callback = function() tpTo(t[2], t[3], t[4], t[1]) end })
end

TPBox2:CreateButton({
    Name = "Save Position",
    Callback = function()
        local r = hrp()
        if r then
            S.savedPos = r.CFrame
            notify({ Title = "Saved", Content = "Location stored", Type = "success" })
        end
    end,
})
TPBox2:CreateButton({
    Name = "TP to Saved",
    Callback = function()
        local r = hrp()
        if r and S.savedPos then
            if S.savedPos.Position.Y < -40 then S.allowVoid = os.clock() + 3 end
            r.CFrame = S.savedPos
            notify({ Title = "TP", Content = "Back to saved", Type = "success" })
        else
            notify({ Title = "TP", Content = "No saved position", Type = "warning" })
        end
    end,
})

-- ==================== VISUALS TAB ====================
local ESPBox = VisualsTab:CreateGroupbox({ Name = "ESP", Side = "Left" })
local EnvBox = VisualsTab:CreateGroupbox({ Name = "Environment", Side = "Right" })

ESPBox:CreateToggle({
    Name = "ESP Highlight", Flag = "esp", CurrentValue = S.esp,
    Callback = function(v)
        S.esp = v removeAllEsp()
        scheduleSave()
    end,
})
ESPBox:CreateToggle({
    Name = "ESP Name", Flag = "espName", CurrentValue = S.espName,
    Callback = function(v) S.espName = v removeAllEsp() scheduleSave() end,
})
ESPBox:CreateToggle({
    Name = "Crosshair", Flag = "crosshair", CurrentValue = S.crosshair,
    Callback = function(v) S.crosshair = v scheduleSave() end,
})
ESPBox:CreateButton({ Name = "Color: Red", Callback = function() S.espCol = Color3.fromRGB(255, 80, 80) scheduleSave() end })
ESPBox:CreateButton({ Name = "Color: Green", Callback = function() S.espCol = Color3.fromRGB(80, 255, 80) scheduleSave() end })
ESPBox:CreateButton({ Name = "Color: Blue", Callback = function() S.espCol = Color3.fromRGB(80, 130, 255) scheduleSave() end })
ESPBox:CreateButton({ Name = "Color: Yellow", Callback = function() S.espCol = Color3.fromRGB(255, 255, 80) scheduleSave() end })

EnvBox:CreateToggle({
    Name = "Fullbright", Flag = "fullbright", CurrentValue = S.fullbright,
    Callback = function(v)
        S.fullbright = v
        if v then
            pcall(function() Light.Ambient = Color3.new(1, 1, 1) Light.OutdoorAmbient = Color3.new(1, 1, 1) Light.Brightness = 2 end)
        else
            pcall(function() Light.Ambient = Color3.fromRGB(128, 128, 128) Light.OutdoorAmbient = Color3.fromRGB(128, 128, 128) Light.Brightness = 2 end)
        end
        scheduleSave()
    end,
})
EnvBox:CreateToggle({
    Name = "Invisible (Local)", Flag = "inv", CurrentValue = S.inv,
    Callback = function(v)
        S.inv = v
        local c = char()
        if c then
            for _, d in ipairs(c:GetDescendants()) do
                if d:IsA("BasePart") or d:IsA("Decal") then pcall(function() d.LocalTransparencyModifier = v and 1 or 0 end) end
            end
        end
        scheduleSave()
    end,
})
EnvBox:CreateToggle({
    Name = "Invisible (FE)", Flag = "invFE", CurrentValue = S.invFE,
    Callback = function(v)
        S.invFE = v
        if v then
            local ok = setBodyInvis()
            notify({ Title = "Invis FE", Content = ok and "Sent" or "Failed", Type = ok and "success" or "error" })
        end
        scheduleSave()
    end,
})

-- ==================== TROLL TAB ====================
local FollowBox = TrollTab:CreateGroupbox({ Name = "Follow Target", Side = "Left" })

local function buildPlayerList()
    local list = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then table.insert(list, p.Name) end
    end
    if #list == 0 then list = { "(none)" } end
    return list
end

local function refreshAllDropdowns()
    local list = buildPlayerList()
    for _, dd in ipairs({ targetDropdown, killTargetDropdown, houseCopyTarget }) do
        if dd then
            pcall(function()
                if type(dd.Set) == "function" then dd:Set(list) end
                if type(dd.SetOptions) == "function" then dd:SetOptions(list) end
            end)
        end
    end
end

targetDropdown = FollowBox:CreateDropdown({
    Name = "Select Target",
    Options = buildPlayerList(),
    Default = "(none)",
    Callback = function(v) S.target = Players:FindFirstChild(tostring(v)) end,
})

FollowBox:CreateButton({ Name = "Refresh List", Callback = function() refreshAllDropdowns() notify({ Title = "List", Content = "Refreshed", Type = "success" }) end })

FollowBox:CreateToggle({
    Name = "View Target", Flag = "view", CurrentValue = S.viewTarget,
    Callback = function(v)
        S.viewTarget = v
        if v then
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
            local h = hum()
            if cam and h then pcall(function() cam.CameraType = Enum.CameraType.Custom cam.CameraSubject = h end) end
        end
        scheduleSave()
    end,
})

FollowBox:CreateToggle({
    Name = "Glue (Follow)", Flag = "glue", CurrentValue = S.glue,
    Callback = function(v)
        S.glue = v
        setLoop("glue", v, RunService.Heartbeat, function()
            local t = S.target
            if not t or not t.Character then return end
            local tr = t.Character:FindFirstChild("HumanoidRootPart")
            local r = hrp()
            if tr and r then r.CFrame = tr.CFrame * CFrame.new(0, 0, 2) end
        end)
        scheduleSave()
    end,
})

FollowBox:CreateToggle({
    Name = "Headsit", Flag = "headsit", CurrentValue = S.headsit,
    Callback = function(v)
        S.headsit = v
        setLoop("head", v, RunService.Heartbeat, function()
            local t = S.target
            if not t or not t.Character then return end
            local head = t.Character:FindFirstChild("Head")
            local r = hrp()
            if head and r then r.CFrame = head.CFrame * CFrame.new(0, 2.4, 0) end
        end)
        scheduleSave()
    end,
})

FollowBox:CreateButton({
    Name = "TP to Target",
    Callback = function()
        local t = S.target local r = hrp()
        if t and t.Character and r then
            local tr = t.Character:FindFirstChild("HumanoidRootPart")
            if tr then r.CFrame = tr.CFrame * CFrame.new(0, 0, 4) end
        end
    end,
})

-- ==================== KILL TAB ====================
local KillBox = KillTab:CreateGroupbox({ Name = "Kill Control", Side = "Left" })
local LogBox = KillTab:CreateGroupbox({ Name = "Kill Log", Side = "Right" })

killTargetDropdown = KillBox:CreateDropdown({
    Name = "Kill Target",
    Options = buildPlayerList(),
    Default = "(none)",
    Callback = function(v) S.target = Players:FindFirstChild(tostring(v)) end,
})

KillBox:CreateDropdown({
    Name = "Kill Method",
    Options = { "Couch Sweep Void", "House Ban Kill" },
    Default = S.killMethod,
    Callback = function(v) S.killMethod = tostring(v) scheduleSave() end,
})

KillBox:CreateButton({
    Name = "Kill Target",
    Callback = function()
        if S.killInProgress then notify({ Title = "Kill", Content = "Busy", Type = "warning" }) return end
        local t = S.target
        if not t then notify({ Title = "Kill", Content = "Select target first", Type = "warning" }) return end
        task.spawn(function()
            local ok
            if S.killMethod == "House Ban Kill" then ok = houseBanKill(t.Name) else ok = killCouchSweep(t) end
            notify({ Title = "Kill", Content = ok and ("Killed " .. t.Name) or ("Failed: " .. tostring(S.lastLog)), Type = ok and "success" or "error", Duration = 8 })
        end)
    end,
})

KillBox:CreateButton({
    Name = "Kill All",
    Callback = function()
        if S.killInProgress then return end
        task.spawn(function()
            local n, k = 0, 0
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LP and p.Character then
                    local h = p.Character:FindFirstChildOfClass("Humanoid")
                    if h and h.Health > 0 then
                        local lh = hum()
                        if not lh or lh.Health <= 0 then break end
                        n = n + 1
                        local ok
                        if S.killMethod == "House Ban Kill" then ok = houseBanKill(p.Name) else ok = killCouchSweep(p) end
                        if ok then k = k + 1 end
                        task.wait(0.6)
                    end
                end
            end
            if n > 0 then notify({ Title = "Kill All", Content = k .. "/" .. n .. " killed", Type = "warning" }) end
        end)
    end,
})

KillBox:CreateButton({
    Name = "Bring Target",
    Callback = function()
        if S.killInProgress or not S.target then return end
        task.spawn(function()
            local ok = bringCouchSweep(S.target)
            notify({ Title = "Bring", Content = ok and (S.target.Name .. " brought") or "Failed", Type = ok and "success" or "warning" })
        end)
    end,
})

KillBox:CreateButton({ Name = "Refresh List", Callback = function() refreshAllDropdowns() notify({ Title = "List", Content = "Refreshed", Type = "success" }) end })

LogBox:CreateButton({
    Name = "Show Last Log",
    Callback = function() notify({ Title = "Last Log", Content = S.lastLog ~= "" and S.lastLog or "(empty)", Type = "info", Duration = 10 }) end,
})
LogBox:CreateButton({
    Name = "Show Full Log",
    Callback = function() notify({ Title = "Full Log (" .. #S.killLog .. ")", Content = #S.killLog > 0 and table.concat(S.killLog, "\n") or "(empty)", Type = "info", Duration = 15 }) end,
})
LogBox:CreateButton({
    Name = "Clear Log",
    Callback = function() table.clear(S.killLog) S.lastLog = "" notify({ Title = "Log", Content = "Cleared", Type = "success" }) end,
})

-- ==================== HOUSE TAB ====================
local HouseBox = HouseTab:CreateGroupbox({ Name = "House Controls", Side = "Left" })
local CopyBox = HouseTab:CreateGroupbox({ Name = "Copy House", Side = "Right" })

houseCopyTarget = CopyBox:CreateDropdown({
    Name = "Copy From Target",
    Options = buildPlayerList(),
    Default = "(none)",
    Callback = function(v) S.copyTargetName = tostring(v) end,
})

CopyBox:CreateButton({ Name = "Refresh List", Callback = function() refreshAllDropdowns() notify({ Title = "List", Content = "Refreshed", Type = "success" }) end })

CopyBox:CreateButton({
    Name = "Copy Target House",
    Callback = function() copyTargetHouse(S.copyTargetName) end,
})

HouseBox:CreateButton({ Name = "Curtains", Callback = function() houseAct("Curtains") end })
HouseBox:CreateButton({ Name = "Lock Doors", Callback = function() houseAct("LockDoors") end })
HouseBox:CreateButton({ Name = "Garage Door", Callback = function() houseAct("GarageDoor") end })
HouseBox:CreateButton({ Name = "Fire ON", Callback = function() houseAct("PlayerWantsFireOnFirePassNotShowingAnyone") end })
HouseBox:CreateButton({ Name = "Sell House", Callback = function() houseChoice("PlayerSellHouse") end })

HouseBox:CreateButton({
    Name = "TP to My House",
    Callback = function()
        local lots = workspace:FindFirstChild("001_Lots")
        if not lots then return end
        local house = lots:FindFirstChild(LP.Name .. "House")
        if not house then notify({ Title = "House", Content = "You have no house", Type = "warning" }) return end
        local sp = house:FindFirstChild("HouseSpawnPosition")
        if sp then
            local r = hrp()
            if r then r.CFrame = CFrame.new(sp.Position) notify({ Title = "House", Content = "TP home", Type = "success" }) end
        end
    end,
})

HouseBox:CreateButton({
    Name = "Visit Target House",
    Callback = function()
        local t = S.target
        if not t then notify({ Title = "Visit", Content = "Select target first", Type = "warning" }) return end
        local lots = workspace:FindFirstChild("001_Lots")
        if not lots then return end
        local house = lots:FindFirstChild(t.Name .. "House")
        if not house then notify({ Title = "Visit", Content = "Target has no house", Type = "warning" }) return end
        local sp = house:FindFirstChild("HouseSpawnPosition")
        if sp then
            local r = hrp()
            if r then r.CFrame = CFrame.new(sp.Position) notify({ Title = "Visit", Content = "TP to " .. t.Name .. "'s house", Type = "success" }) end
        end
    end,
})

HouseBox:CreateButton({
    Name = "House Ban Kill",
    Callback = function()
        if not S.target then notify({ Title = "House Ban", Content = "Select target first", Type = "warning" }) return end
        task.spawn(function() houseBanKill(S.target.Name) end)
    end,
})

HouseBox:CreateButton({
    Name = "Remove House Ban",
    Callback = function()
        local re, ch = getHouseR(), getHouseChoiceR()
        for _, a in ipairs({ { re, { "UnbanHouse" } }, { re, { "RemoveHouseBan" } }, { re, { "Unban" } }, { ch, { "UnbanHouse" } }, { ch, { "RemoveHouseBan" } } }) do
            if a[1] then pcall(function() a[1]:FireServer(unpack(a[2])) end) end
        end
        notify({ Title = "House Ban", Content = "Unban attempted", Type = "success" })
    end,
})

-- ==================== MISC TAB ====================
local ServerBox = MiscTab:CreateGroupbox({ Name = "Server", Side = "Left" })
local SettingsBox = MiscTab:CreateGroupbox({ Name = "Settings", Side = "Right" })
local ProtectBox = MiscTab:CreateGroupbox({ Name = "Protection", Side = "Left" })

ProtectBox:CreateToggle({
    Name = "Anti-Void", Flag = "antiVoid", CurrentValue = S.antiVoid,
    Callback = function(v) S.antiVoid = v scheduleSave() end,
})
ProtectBox:CreateToggle({
    Name = "Anti-Fling", Flag = "antiFling", CurrentValue = S.antiFling,
    Callback = function(v) S.antiFling = v scheduleSave() end,
})
ProtectBox:CreateToggle({
    Name = "Anti-Sit", Flag = "antiSit", CurrentValue = S.antiSit,
    Callback = function(v) S.antiSit = v scheduleSave() end,
})
ProtectBox:CreateToggle({
    Name = "Anti-Ragdoll", Flag = "antiRagdoll", CurrentValue = S.antiRagdoll,
    Callback = function(v) S.antiRagdoll = v scheduleSave() end,
})
ProtectBox:CreateToggle({
    Name = "Anti-Freeze", Flag = "antiFreeze", CurrentValue = S.antiFreeze,
    Callback = function(v) S.antiFreeze = v scheduleSave() end,
})
ProtectBox:CreateToggle({
    Name = "Anti-AFK", Flag = "antiAfk", CurrentValue = S.antiAfk,
    Callback = function(v) S.antiAfk = v scheduleSave() end,
})

ServerBox:CreateButton({
    Name = "Rejoin Server",
    Callback = function()
        pcall(function() TS:Teleport(game.PlaceId, LP) end)
        notify({ Title = "Rejoin", Content = "Teleporting...", Type = "info" })
    end,
})
ServerBox:CreateButton({
    Name = "Fix Movement",
    Callback = function()
        local h, r = hum(), hrp()
        if h then pcall(function() h.PlatformStand = false h.WalkSpeed = 16 h.UseJumpPower = true h.JumpPower = 50 h.AutoRotate = true end) end
        if r then pcall(function() r.Anchored = false end) end
        notify({ Title = "Movement", Content = "Fixed", Type = "success" })
    end,
})
ServerBox:CreateButton({
    Name = "Unload Script",
    Callback = function() if _G.ApexBH_Cleanup then pcall(_G.ApexBH_Cleanup) end end,
})

SettingsBox:CreateButton({
    Name = "Save Settings",
    Callback = function()
        local ok = saveSettings()
        notify({ Title = "Settings", Content = ok and "Saved to disk" or "Save failed", Type = ok and "success" or "error" })
    end,
})
SettingsBox:CreateButton({
    Name = "Reset Settings",
    Callback = function()
        resetSettings()
        notify({ Title = "Settings", Content = "Cleared. Restart to apply defaults.", Type = "warning", Duration = 8 })
    end,
})
SettingsBox:CreateButton({
    Name = "Restart (Save + Unload)",
    Callback = function()
        saveSettings()
        if _G.ApexBH_Cleanup then pcall(_G.ApexBH_Cleanup) end
        notify({ Title = "Restart", Content = "Unloaded. Re-execute script to reload with saved settings.", Type = "info", Duration = 10 })
    end,
})
SettingsBox:CreateButton({
    Name = "Quick Save",
    Callback = function()
        local ok = saveSettings()
        notify({ Title = "Settings", Content = ok and "Quick save done" or "Save failed", Type = ok and "success" or "error" })
    end,
})

-- ==================== LOOPS ====================
setLoop("espLoop", true, RunService.Heartbeat, function()
    if tick() - (S.espT or 0) < 0.15 then return end
    S.espT = tick()
    pcall(espUpdate)
end)

setLoop("physLoop", true, RunService.Heartbeat, function()
    if not S.speedEnabled and not S.jumpEnabled then return end
    local h = hum()
    if not h then return end
    if S.speedEnabled then h.WalkSpeed = S.spd end
    if S.jumpEnabled then h.UseJumpPower = true h.JumpPower = S.jmp end
end)

setLoop("protLoop", true, RunService.Heartbeat, function()
    local r = hrp()
    if not r then return end
    local h = hum()
    if S.antiVoid and r.Position.Y < -60 and not S.killInProgress and os.clock() > (S.allowVoid or 0) then
        r.CFrame = CFrame.new(0, 65, 0) r.AssemblyLinearVelocity = Vector3.zero
    end
    if S.antiFling and not S.killInProgress then
        local v = r.AssemblyLinearVelocity
        if v.Magnitude > 350 then r.AssemblyLinearVelocity = v * 0.04 end
    end
    if S.antiSit and h and h.Sit and not S.killInProgress then h.Sit = false end
    if S.antiRagdoll and h and h.PlatformStand then pcall(function() h.PlatformStand = false end) end
    if S.antiFreeze and r.Anchored and not S.killInProgress then r.Anchored = false end
end)

setLoop("autoRefresh", true, RunService.Heartbeat, function()
    if tick() - (S.ddT or 0) < 3 then return end
    S.ddT = tick()
    pcall(refreshAllDropdowns)
end)

addConn(UIS.JumpRequest:Connect(function()
    if S.infJump then
        local h = hum()
        if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end))

addConn(LP.Idled:Connect(function()
    if S.antiAfk then
        pcall(function() VU:CaptureController() VU:ClickButton2(Vector2.new()) end)
    end
end))

addConn(Players.PlayerAdded:Connect(function(p)
    if p ~= LP then task.delay(0.5, refreshAllDropdowns) end
end))
addConn(Players.PlayerRemoving:Connect(function(p)
    if S.espCache then espRemove(p) end
    task.delay(0.5, refreshAllDropdowns)
end))
addConn(Players.PlayerRemoving:Connect(function(p) end))
addConn(LP.CharacterAdded:Connect(function()
    task.wait(0.5)
    if S.noclip then toggleNoclip(true) end
    if S.invis then toggleInvis(true) end
    if S.speedEnabled then
        local h = hum()
        if h then h.WalkSpeed = S.spd end
    end
    if S.jumpEnabled then
        local h = hum()
        if h then h.UseJumpPower = true h.JumpPower = S.jmp end
    end
end))

-- ==================== INIT STATE AFTER LOAD ====================
task.spawn(function()
    task.wait(1)
    if S.fly then pcall(syncFly) end
    if S.carFly then pcall(syncCarFly) end
    if S.noclip then pcall(toggleNoclip, true) end
    if S.invis then pcall(toggleInvis, true) end
    if S.speedEnabled then
        setLoop("phys", true, RunService.Heartbeat, function()
            local h = hum() if h then h.WalkSpeed = S.spd end
        end)
    end
    if S.jumpEnabled then
        setLoop("physj", true, RunService.Heartbeat, function()
            local h = hum() if h then h.UseJumpPower = true h.JumpPower = S.jmp end
        end)
    end
end)

-- ==================== CLEANUP ====================
_G.ApexBH_Cleanup = function()
    pcall(saveSettings)
    S.spam = false S.carFly = false S.fly = false S.freecam = false
    S.esp = false S.espName = false S.inv = false S.invFE = false
    S.speedEnabled = false S.jumpEnabled = false
    S.noclip = false S.antiVoid = false S.antiFling = false S.antiSit = false
    S.antiRagdoll = false S.antiFreeze = false S.antiAfk = false
    S.killInProgress = false S.flingActive = false S.dupeActive = false
    if S.noclipConn then pcall(function() S.noclipConn:Disconnect() end) S.noclipConn = nil end
    if S.invisHB then pcall(function() S.invisHB:Disconnect() end) S.invisHB = nil end
    flyDestroyGUI()
    if S.carRoot then
        local bv = S.carRoot:FindFirstChild("APEX_CarVel")
        if bv then pcall(function() bv:Destroy() end) end
        S.carRoot = nil
    end
    removeAllEsp()
    local h = hum()
    if h then pcall(function() h.WalkSpeed = 16 h.UseJumpPower = true h.JumpPower = 50 h.AutoRotate = true h.PlatformStand = false end) end
    pcall(function() Light.Ambient = Color3.fromRGB(128, 128, 128) end)
    for _, c in ipairs(S.conns) do pcall(function() c:Disconnect() end) end
    for _, c in pairs(S.loops) do pcall(function() c:Disconnect() end) end
    table.clear(S.conns) table.clear(S.loops)
    pcall(function()
        if type(Airflow.Destroy) == "function" then Airflow:Destroy()
        elseif type(Window.Destroy) == "function" then Window:Destroy() end
    end)
    _G.ApexBH_Cleanup = nil
end

notify({ Title = "APEX HUB", Content = "Loaded - " .. LP.Name, Duration = 4, Type = "success" })