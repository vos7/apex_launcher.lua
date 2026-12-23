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
local Cam = workspace.CurrentCamera

local S = {
    spd = 16, spdEn = false, jmp = 50, jmpEn = false,
    gravity = 196.2, gravEn = false, infJump = false,
    noclip = false, vipColor = false,
    nameSpeed = 0.5, bioSpeed = 0.5,
    fly = false, flySpd = 1, flyBase = 200,
    carFly = false, carSpd = 80, carRoot = nil,
    hairRGB = false, hairIdx = 1,
    skinRGB = false, skinIdx = 1,
    invis = false, autoName = false,
    autoFire = false, autoFireHouse = false,
    name1 = "", name2 = "", name3 = "",
    nameRep = false, nameRepSpd = 1,
    target = nil, killMethod = "Couch",
    autoApplyTool = false, clickMethod = "Door",
    copyTargetName = nil,
    antiVoid = false, antiFling = false, antiAfk = true,
    killLog = {}, lastLog = "",
    killInProgress = false, allowVoid = 0,
    flyState = { active = false, up = false, down = false, gyro = nil, vel = nil },
    playerStats = {},
    conns = {}, loops = {},
    esp = false, espName = false, espCol = Color3.fromRGB(255, 80, 80),
    espCache = {},
    fullbright = false,
    invLocal = false,
    shiftlock = false,
    chatSpam = false, chatSpamText = "", chatSpamDelay = 3,
}

local timers = { hair = 0, skin = 0, nameRep = 0, nameCol = 0, bioCol = 0, autoName = 0, dd = 0, esp = 0, info = 0 }
local CONFIG_FILE = "ApexBH_Settings.json"

local function isSer(v)
    local t = type(v)
    return t == "boolean" or t == "number" or t == "string"
end

local function saveSettings()
    local out = {}
    for k, v in pairs(S) do
        if isSer(v) then out[k] = v end
    end
    if type(writefile) == "function" then
        return pcall(function() writefile(CONFIG_FILE, HttpService:JSONEncode(out)) end)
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
        if S[k] ~= nil and isSer(v) then S[k] = v end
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
local function setLoop(n, on, ev, fn)
    if on and not S.loops[n] and ev and fn then S.loops[n] = ev:Connect(fn)
    elseif not on and S.loops[n] then S.loops[n]:Disconnect() S.loops[n] = nil end
end

local function safeRun(fn, label)
    local ok, err = pcall(fn)
    if not ok then warn("[APEX] ERROR in " .. tostring(label) .. ": " .. tostring(err)) end
end

local Controls
do
    task.spawn(function()
        for _ = 1, 20 do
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

local rCache = {}
local function findRemote(name)
    local c = rCache[name]
    if c and c.Parent then return c end
    rCache[name] = nil
    for _, cn in ipairs({ "RE", "Remotes" }) do
        local ct = RS:FindFirstChild(cn)
        if ct then
            local r = ct:FindFirstChild(name)
            if r and (r:IsA("RemoteEvent") or r:IsA("RemoteFunction")) then rCache[name] = r return r end
            local ns, sub = name:match("^([^:]+):(.+)$")
            if ns and sub then
                local nf = ct:FindFirstChild(ns)
                if nf then
                    local sr = nf:FindFirstChild(sub)
                    if sr and (sr:IsA("RemoteEvent") or sr:IsA("RemoteFunction")) then rCache[name] = sr return sr end
                end
            end
        end
    end
    for _, d in ipairs(RS:GetDescendants()) do
        if d.Name == name and (d:IsA("RemoteEvent") or d:IsA("RemoteFunction")) then rCache[name] = d return d end
    end
end
local function findRAny(names)
    for _, n in ipairs(names) do local r = findRemote(n) if r then return r end end
end

local function getToolR() return findRAny({ "1Too1l", "Tools" }) end
local function getClearR() return findRemote("1Clea1rTool1s") end
local function getCarR()
    local r = findRAny({ "1Ca1r", "Car" })
    if r then return r end
    local re = RS:FindFirstChild("RE")
    if re then
        for _, ch in ipairs(re:GetChildren()) do
            if ch:IsA("RemoteEvent") and ch.Name:lower():gsub("1", "") == "car" and ch.Name ~= "1Player1sCa1r" then return ch end
        end
    end
end
local function getTrigR() return findRAny({ "1Playe1rTrigge1rEven1t", "PlayerTriggerEvent" }) end
local function getHouseR() return findRAny({ "1Player1sHous1e", "PlayersHouse" }) end
local function getHouseChoiceR() return findRemote("1Player1sHous1eChoic1e") end
local function getBodyColR() return findRemote("ChangeBodyColor") end
local function getBodyInvR() return findRemote("ChangeCharacterBody") end
local function getWearR() return findRemote("Wear") end
local function getHairR() return findRemote("1Max1y") end
local function getNameR() return findRemote("1RPNam1eTex1t") end
local function getNameColR() return findRemote("1RPNam1eColo1r") end
local function getHousePickR() return findRemote("1Gettin1gHous1e") end
local function getJobR() return findRAny({ "1Jo1b", "Jobs" }) end
local function getLotClaimR() return findRemote("Lot:Claim") end
local function getLotBuildR() return findRemote("Lot:BuildProperty") end
local function getLotUnclaimR() return findRemote("Lot:Unclaim") end
local function getLotCDR() return findRemote("Lot:ClearBuildCooldowns") end
local function getSpawnVehR() return findRemote("SpawnVehicle") end
local function getStartFlyR() return findRemote("StartFly") end
local function getStopFlyR() return findRemote("StopFly") end
local function getNoClipR() return findRemote("NoClip") end
local function getUnNoClipR() return findRemote("UnNoClip") end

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

local function giveTool(name)
    local r = getToolR()
    if not r then return false end
    pcall(function()
        if r:IsA("RemoteFunction") then r:InvokeServer("PickingTools", name)
        else r:FireServer("PickingTools", name) end
    end)
    task.wait(0.3)
    return waitTool(name, 1.2) and true or false
end

local function clearTools()
    local r = getClearR()
    if not r then return false end
    pcall(function()
        if r:IsA("RemoteEvent") then r:FireServer("ClearAllTools")
        else r:InvokeServer("ClearAllTools") end
    end)
    return true
end

local function spawnVehicle(n)
    local sv = getSpawnVehR()
    if sv then
        local ok = pcall(function()
            if sv:IsA("RemoteFunction") then sv:InvokeServer(n)
            else sv:FireServer(n) end
        end)
        if ok then return true end
    end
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

local function giveJob(id, text, flag)
    local r = getJobR()
    if not r then return false end
    return pcall(function() r:FireServer("GiveJobUIMenu", tostring(id), tostring(text), flag ~= false) end)
end

local statsInit = false
local function initPlayerStats()
    if statsInit then return end
    statsInit = true
    local function ensure(p)
        if not S.playerStats[p] then
            S.playerStats[p] = { joins = 1, leaves = 0, firstJoin = tick() }
        end
    end
    for _, p in ipairs(Players:GetPlayers()) do ensure(p) end
    addConn(Players.PlayerAdded:Connect(function(p)
        ensure(p)
        if S.playerStats[p] then S.playerStats[p].joins = S.playerStats[p].joins + 1 end
    end))
    addConn(Players.PlayerRemoving:Connect(function(p)
        if S.playerStats[p] then S.playerStats[p].leaves = S.playerStats[p].leaves + 1 end
    end))
end
initPlayerStats()

local function getPlayerInfo(p)
    if not p then return nil end
    local stats = S.playerStats[p] or { joins = 1, leaves = 0, firstJoin = tick() }
    local ageDays = p.AccountAge or 0
    local years = math.floor(ageDays / 365)
    local days = ageDays % 365
    local sessionSec = math.floor(tick() - stats.firstJoin)
    local hours = math.floor(sessionSec / 3600)
    local mins = math.floor((sessionSec % 3600) / 60)
    local secs = sessionSec % 60
    local thumbUrl = ""
    local ok, url = pcall(function()
        return Players:GetUserThumbnailAsync(p.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
    end)
    if ok and type(url) == "string" then thumbUrl = url end
    return {
        name = p.Name,
        display = p.DisplayName or p.Name,
        userId = p.UserId,
        online = p.Parent ~= nil,
        ageDays = ageDays,
        years = years,
        days = days,
        playtime = string.format("%02d:%02d:%02d", hours, mins, secs),
        joins = stats.joins,
        leaves = stats.leaves,
        thumb = thumbUrl,
    }
end

local function killCouchSweep(target)
    if S.killInProgress then return false end
    if not target or not target.Character then logKill("CS: no target") return false end
    local tHum = target.Character:FindFirstChildOfClass("Humanoid")
    local tRoot = target.Character:FindFirstChild("HumanoidRootPart")
    if not tHum or not tRoot or tHum.Health <= 0 then return false end
    local lc = char()
    local lRoot = lc and lc:FindFirstChild("HumanoidRootPart")
    if not lc or not lRoot then return false end
    local orig = lRoot.CFrame
    S.killInProgress = true
    clearTools()
    task.wait(0.2)
    giveTool("Couch")
    local bp = LP:FindFirstChild("Backpack")
    local couch = bp and bp:FindFirstChild("Couch")
    if not couch then logKill("CS: no couch") S.killInProgress = false return false end
    local s1 = couch:FindFirstChild("Seat1")
    local s2 = couch:FindFirstChild("Seat2")
    local h = couch:FindFirstChild("Handle")
    if not (s1 and s2 and h) then S.killInProgress = false return false end
    couch.Name = "APEX.Kill"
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
    local st = tick()
    repeat
        for _ = 1, 35 do
            if not tRoot.Parent then break end
            if tHum.Sit or tHum.Health <= 0 then break end
            local pos = tRoot.Position + tRoot.Velocity / 2
            pcall(function() s1.CFrame = CFrame.new(pos) * CFrame.new(-2, 2, 0) end)
            task.wait()
        end
        if tHum.Sit or tHum.Health <= 0 or tick() - st > 10 then break end
        pcall(function() bv:Destroy() end)
        pcall(function() couch.Parent = bp end)
        task.wait()
        pcall(function() local hh = couch:FindFirstChild("Handle ") if hh then hh.Name = "Handle" end end)
        task.wait(0.2)
        pcall(function() couch.Parent = lc end)
        task.wait()
        pcall(function() couch.Parent = bp end)
        pcall(function() local hh = couch:FindFirstChild("Handle") if hh then hh.Name = "Handle " end end)
        task.wait(0.2)
        pcall(function() couch.Parent = lc end)
        bv = Instance.new("BodyVelocity")
        bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
        bv.P = 1250
        bv.Velocity = Vector3.zero
        bv.Parent = s1
    until tHum.Sit or tHum.Health <= 0 or tick() - st > 10
    if tHum.Sit and tHum.Health > 0 then
        pcall(function() bv:Destroy() end)
        pcall(function() couch.Parent = bp end)
        task.wait()
        pcall(function() s1.CFrame = CFrame.new(9999, -450, 9999) end)
        pcall(function() s2.CFrame = CFrame.new(9999, -450, 9999) end)
        pcall(function() couch.Parent = lc end)
        task.wait(0.1)
        pcall(function() couch.Parent = bp end)
        task.wait(2)
    end
    local dead = not tHum.Parent or tHum.Health <= 0
    pcall(function() if bv and bv.Parent then bv:Destroy() end end)
    pcall(function() lRoot.CFrame = orig end)
    S.killInProgress = false
    logKill(dead and ("Killed " .. target.Name) or "Survived")
    return dead
end

local function killBallSweep(target)
    if S.killInProgress then return false end
    if not target or not target.Character then return false end
    local tHum = target.Character:FindFirstChildOfClass("Humanoid")
    local tRoot = target.Character:FindFirstChild("HumanoidRootPart")
    if not tHum or not tRoot or tHum.Health <= 0 then return false end
    S.killInProgress = true
    clearTools()
    task.wait(0.2)
    giveTool("SoccerBall")
    local bp = LP:FindFirstChild("Backpack")
    local ball = bp and bp:FindFirstChild("SoccerBall")
    if not ball then logKill("BS: no ball") S.killInProgress = false return false end
    local c = char()
    if c then pcall(function() ball.Parent = c end) end
    task.wait(0.2)
    local serverBalls = workspace:FindFirstChild("WorkspaceCom") and workspace.WorkspaceCom:FindFirstChild("001_SoccerBalls")
    local sBall
    if serverBalls then
        local endt = tick() + 2
        repeat sBall = serverBalls:FindFirstChild("Soccer" .. LP.Name) task.wait() until sBall or tick() > endt
    end
    if not sBall then logKill("BS: no server ball") S.killInProgress = false return false end
    pcall(function()
        sBall.CanCollide = false
        sBall.Massless = true
        sBall.CustomPhysicalProperties = PhysicalProperties.new(0.0001, 0, 0)
    end)
    local oldBV = sBall:FindFirstChildWhichIsA("BodyVelocity")
    if oldBV then oldBV:Destroy() end
    local bv = Instance.new("BodyVelocity")
    bv.Velocity = Vector3.new(9e8, 9e8, 9e8)
    bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
    bv.P = 9e900
    bv.Parent = sBall
    local origCam = Cam.CameraSubject
    Cam.CameraSubject = tHum
    local endt = tick() + 5
    repeat
        if tRoot.Velocity.Magnitude > 0 then
            local pos = tRoot.Position + tRoot.Velocity / 1.5
            pcall(function() sBall.CFrame = CFrame.new(pos) sBall.Orientation = sBall.Orientation + Vector3.new(45, 60, 30) end)
        else
            for _, v in ipairs(target.Character:GetChildren()) do
                if v:IsA("BasePart") and v.CanCollide and not v.Anchored then
                    pcall(function() sBall.CFrame = v.CFrame end)
                    task.wait(1 / 6000)
                end
            end
        end
        task.wait(1 / 6000)
    until tRoot.Velocity.Magnitude > 1000 or tHum.Health <= 0 or not target.Character:IsDescendantOf(workspace) or tick() > endt
    pcall(function() bv:Destroy() end)
    Cam.CameraSubject = origCam
    local dead = tHum.Health <= 0
    S.killInProgress = false
    logKill(dead and ("Ball killed " .. target.Name) or "Ball survived")
    return dead
end

local function killBoatFling(target)
    if S.killInProgress then return false end
    if not target or not target.Character then return false end
    local tHum = target.Character:FindFirstChildOfClass("Humanoid")
    local tRoot = target.Character:FindFirstChild("HumanoidRootPart")
    if not tHum or not tRoot then return false end
    local lc, lRoot, lHum = char(), hrp(), hum()
    if not lRoot or not lHum then return false end
    S.killInProgress = true
    local function getBoat()
        local v = workspace:FindFirstChild("Vehicles")
        return v and v:FindFirstChild(LP.Name .. "Car")
    end
    local boat = getBoat()
    if not boat then
        lRoot.CFrame = CFrame.new(1754, -2, 58)
        task.wait(0.5)
        spawnBoat("MilitaryBoatFree")
        task.wait(1)
        boat = getBoat()
    end
    if not boat then S.killInProgress = false return false end
    local body = boat:FindFirstChild("Body")
    local seat = body and body:FindFirstChild("VehicleSeat")
    if seat then
        local endt = tick() + 3
        repeat lRoot.CFrame = seat.CFrame * CFrame.new(0, 1, 0) task.wait(0.1) until lHum.SeatPart == seat or tick() > endt
    end
    local pp = boat.PrimaryPart or boat:FindFirstChild("Body")
    if not pp then S.killInProgress = false return false end
    task.spawn(function()
        local endt2 = tick() + 10
        while tick() < endt2 and boat and boat.Parent and tRoot and tRoot.Parent and tHum.Health > 0 do
            task.wait(0.01)
            local p = tRoot.Position
            for _, off in ipairs({ Vector3.new(0, 1, 0), Vector3.new(0, -2.25, 5), Vector3.new(0, 2.25, 0.25), Vector3.new(-2.25, -1.5, 2.25), Vector3.new(0, 1.5, 0), Vector3.new(0, -1.5, 0) }) do
                pcall(function() boat:SetPrimaryPartCFrame(CFrame.new(p + off)) end)
            end
            pcall(function()
                local rot = CFrame.Angles(math.rad(math.random(-369, 369)), math.rad(math.random(-369, 369)), math.rad(math.random(-369, 369)))
                boat:SetPrimaryPartCFrame(CFrame.new(p + Vector3.new(0, 1.5, 0)) * rot)
            end)
        end
    end)
    task.wait(8)
    pcall(function() deleteVehicles() end)
    S.killInProgress = false
    local dead = tHum.Health <= 0
    logKill(dead and ("Boat killed " .. target.Name) or "Boat survived")
    return dead
end

local function killBusFling(target)
    if S.killInProgress then return false end
    if not target or not target.Character then return false end
    local tHum = target.Character:FindFirstChildOfClass("Humanoid")
    local tRoot = target.Character:FindFirstChild("HumanoidRootPart")
    if not tHum or not tRoot then return false end
    local lc, lRoot, lHum = char(), hrp(), hum()
    if not lRoot or not lHum then return false end
    S.killInProgress = true
    local function getBus()
        local v = workspace:FindFirstChild("Vehicles")
        return v and v:FindFirstChild(LP.Name .. "Car")
    end
    local bus = getBus()
    if not bus then
        lRoot.CFrame = CFrame.new(1118.81, 75.998, -1138.61)
        task.wait(0.5)
        spawnVehicle("Bus")
        task.wait(1)
        bus = getBus()
    end
    if not bus then S.killInProgress = false return false end
    local body = bus:FindFirstChild("Body")
    local seat = body and body:FindFirstChild("VehicleSeat")
    if seat then
        local endt = tick() + 3
        repeat lRoot.CFrame = seat.CFrame * CFrame.new(0, 2, 0) task.wait() until lHum.Sit or tick() > endt
    end
    if seat then
        for _, v in ipairs(body:GetChildren()) do
            if v:IsA("Seat") then pcall(function() v.CanTouch = false end) end
        end
    end
    local pp = bus.PrimaryPart or bus:FindFirstChild("Body")
    if not pp or not seat then S.killInProgress = false return false end
    local offset = pp.CFrame:ToObjectSpace(seat.CFrame)
    local endTime = tick() + 10
    while tick() < endTime do
        if tHum.Sit then
            pcall(function() bus:SetPrimaryPartCFrame(CFrame.new(145.51, -374.09, 21.58)) end)
            task.wait(0.2)
            pcall(function() lHum:ChangeState(Enum.HumanoidStateType.Jumping) end)
            task.wait(0.4)
            pcall(function() lHum:ChangeState(Enum.HumanoidStateType.Jumping) end)
            task.wait(0.5)
            break
        else
            local targetSeatCF = CFrame.new(tRoot.Position + Vector3.new(0, 1.5, 0))
            local newPPCF = targetSeatCF * offset:Inverse()
            pcall(function() bus:SetPrimaryPartCFrame(newPPCF) end)
        end
        task.wait()
    end
    pcall(function() deleteVehicles() end)
    S.killInProgress = false
    local dead = tHum.Health <= 0
    logKill(dead and ("Bus killed " .. target.Name) or "Bus survived")
    return dead
end

local function dispatchKill(t)
    if not t then return false end
    local m = S.killMethod
    if m == "SoccerBall" then return killBallSweep(t)
    elseif m == "Boat" then return killBoatFling(t)
    elseif m == "Bus" then return killBusFling(t)
    else return killCouchSweep(t) end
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
    giveTool("Couch")
    local bp = LP:FindFirstChild("Backpack")
    local couch = bp and bp:FindFirstChild("Couch")
    if not couch then S.killInProgress = false return false end
    local s1 = couch:FindFirstChild("Seat1")
    local s2 = couch:FindFirstChild("Seat2")
    local h = couch:FindFirstChild("Handle")
    if not (s1 and s2 and h) then S.killInProgress = false return false end
    couch.Name = "APEX.Bring"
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
            local pos = tRoot.Position + tRoot.Velocity / 2
            pcall(function() s1.CFrame = CFrame.new(pos) * CFrame.new(-2, 2, 0) end)
            task.wait()
        end
        if tHum.Sit or tick() > endt then break end
        pcall(function() bv:Destroy() end)
        pcall(function() couch.Parent = bp end)
        task.wait()
        pcall(function() local hh = couch:FindFirstChild("Handle ") if hh then hh.Name = "Handle" end end)
        task.wait(0.2)
        pcall(function() couch.Parent = lc end)
        task.wait()
        pcall(function() couch.Parent = bp end)
        pcall(function() local hh = couch:FindFirstChild("Handle") if hh then hh.Name = "Handle " end end)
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
        return false
    end
    pcall(function() bv:Destroy() end)
    pcall(function() couch.Parent = bp end)
    task.wait()
    pcall(function() local hh = couch:FindFirstChild("Handle ") if hh then hh.Name = "Handle" end end)
    task.wait(0.15)
    pcall(function() couch.Parent = lc end)
    task.wait()
    pcall(function() s1.CFrame = original * CFrame.new(0, 2, 4) s2.CFrame = original * CFrame.new(0, 2, 4) end)
    task.wait(0.3)
    pcall(function() tHum.Sit = false end)
    pcall(function() tHum:ChangeState(Enum.HumanoidStateType.Jumping) end)
    task.wait(0.2)
    pcall(function() couch.Parent = bp end)
    pcall(function() lRoot.CFrame = original end)
    S.killInProgress = false
    logKill("Brought " .. target.Name)
    return true
end

local function houseBanKill(selectedName)
    if S.killInProgress then return false end
    local target = selectedName and Players:FindFirstChild(selectedName)
    if not target or not target.Character then logKill("HB: no target") return false end
    local lRoot, lHum = hrp(), hum()
    if not lRoot or not lHum then return false end
    local lots = workspace:FindFirstChild("001_Lots")
    local vehicles = workspace:FindFirstChild("Vehicles")
    if not lots or not vehicles then return false end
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
        if not picked then S.killInProgress = false return false end
        local buy = picked.lot:FindFirstChild("BuyHouse")
        if buy and buy:IsA("BasePart") then
            lRoot.CFrame = buy.CFrame + Vector3.new(0, -6, 0)
            task.wait(0.5)
            local cd = buy:FindFirstChild("ClickDetector")
            if cd then pcall(function() fireclickdetector(cd) end) end
        end
        task.wait(0.5)
        local claimR = getLotClaimR()
        if claimR then pcall(function() claimR:InvokeServer(picked.num) end) end
        task.wait(0.3)
        local buildR = getLotBuildR()
        if buildR then pcall(function() buildR:InvokeServer(picked.num, "056_House") end) end
        task.wait(0.5)
        myHouse = lots:FindFirstChild(LP.Name .. "House")
    end
    if not myHouse then S.killInProgress = false return false end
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
    if not pcar then S.killInProgress = false return false end
    local body = pcar:FindFirstChild("Body")
    local seat = body and body:FindFirstChild("VehicleSeat")
    if seat and not lHum.Sit then
        local endt = tick() + 3
        repeat lRoot.CFrame = seat.CFrame * CFrame.new(0, math.random(-1, 1), 0) task.wait() until lHum.Sit or tick() > endt
    end
    if not lHum.Sit then S.killInProgress = false return false end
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
        for _, v in ipairs(parts) do
            if v.Name == "HumanoidRootPart" then
                local plr = Players:FindFirstChild(v.Parent.Name)
                if plr and plr ~= LP then banFromHouse(plr) end
            end
        end
    end
    pcall(function() deleteVehicles() end)
    pcall(function() lRoot.CFrame = oldCF end)
    S.killInProgress = false
    logKill("HB completed on " .. target.Name)
    return true
end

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
    for _, child in ipairs(house:GetDescendants()) do
        if child:IsA("Model") or child:IsA("Folder") then
            local name = child.Name
            if name:match("^%d+_") and name:lower():find("house") then return name end
        end
    end
end

local function copyHouse(targetName)
    local target
    if targetName == "RANDOM" then
        local list = {}
        local lots = workspace:FindFirstChild("001_Lots")
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP and lots and lots:FindFirstChild(p.Name .. "House") then table.insert(list, p) end
        end
        if #list > 0 then target = list[math.random(1, #list)] end
    elseif targetName == "NEARBY" then
        local r = hrp()
        if r then
            local bestD = math.huge
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LP and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                    local d = (p.Character.HumanoidRootPart.Position - r.Position).Magnitude
                    if d < bestD then bestD = d target = p end
                end
            end
        end
    else
        target = Players:FindFirstChild(tostring(targetName or ""))
    end
    if not target then
        notify({ Title = "Copy House", Content = "No target found", Type = "warning" })
        return
    end
    local lots = workspace:FindFirstChild("001_Lots")
    if not lots then
        notify({ Title = "Copy House", Content = "Lots missing", Type = "error" })
        return
    end
    local targetHouse = lots:FindFirstChild(target.Name .. "House")
    if not targetHouse then
        notify({ Title = "Copy House", Content = target.Name .. " has no house", Type = "warning" })
        return
    end
    local houseType = detectHouseType(targetHouse) or "049_House"
    logKill("Copy from " .. target.Name .. " -> " .. tostring(houseType))
    local myHouse = lots:FindFirstChild(LP.Name .. "House")
    local myLot
    if myHouse then
        for _, d in ipairs(myHouse:GetDescendants()) do
            if d:IsA("NumberValue") and d.Name == "Number" then myLot = d.Value break end
        end
    else
        for _, lot in ipairs(lots:GetChildren()) do
            if lot.Name == "For Sale" then
                for _, d in ipairs(lot:GetDescendants()) do
                    if d:IsA("NumberValue") and d.Name == "Number" then myLot = d.Value break end
                end
                if myLot then break end
            end
        end
    end
    if not myLot then
        notify({ Title = "Copy House", Content = "No lot available", Type = "error" })
        return
    end
    local cdR = getLotCDR()
    if cdR then pcall(function() cdR:FireServer() end) end
    if not myHouse then
        local claimR = getLotClaimR()
        if claimR then pcall(function() claimR:InvokeServer(myLot) end) end
        task.wait(0.4)
    end
    local buildR = getLotBuildR()
    if not buildR then
        notify({ Title = "Copy House", Content = "Build remote missing", Type = "error" })
        return
    end
    pcall(function() buildR:InvokeServer(myLot, houseType) end)
    notify({ Title = "Copy House", Content = "Building " .. houseType .. " on lot " .. myLot, Type = "success", Duration = 6 })
end

local function flyStop()
    S.flyState.active = false
    S.flyState.up = false
    S.flyState.down = false
    if S.flyState.gyro then pcall(function() S.flyState.gyro:Destroy() end) S.flyState.gyro = nil end
    if S.flyState.vel then pcall(function() S.flyState.vel:Destroy() end) S.flyState.vel = nil end
    local c = LP.Character
    if c then
        local h = c:FindFirstChildOfClass("Humanoid")
        if h then pcall(function() h.PlatformStand = false end) end
    end
end

local function flyStart()
    local c = LP.Character
    if not c then return end
    local r = c:FindFirstChild("HumanoidRootPart")
    local h = c:FindFirstChildOfClass("Humanoid")
    if not r or not h then return end
    h.PlatformStand = true
    if S.flyState.gyro then pcall(function() S.flyState.gyro:Destroy() end) end
    if S.flyState.vel then pcall(function() S.flyState.vel:Destroy() end) end
    local gyro = Instance.new("BodyGyro")
    gyro.P = 9e4
    gyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
    gyro.CFrame = r.CFrame
    gyro.Parent = r
    local vel = Instance.new("BodyVelocity")
    vel.Velocity = Vector3.zero
    vel.MaxForce = Vector3.new(9e9, 9e9, 9e9)
    vel.Parent = r
    S.flyState.gyro = gyro
    S.flyState.vel = vel
    S.flyState.active = true
    setLoop("fly", true, RunService.RenderStepped, function()
        if not S.flyState.active or not S.flyState.gyro or not S.flyState.vel then return end
        local chr = LP.Character
        if not chr then return end
        local hp = chr:FindFirstChild("HumanoidRootPart")
        local hm = chr:FindFirstChildOfClass("Humanoid")
        if not hp or not hm then return end
        local cam = workspace.CurrentCamera
        if not cam then return end
        local cf = cam.CFrame
        S.flyState.gyro.CFrame = cf
        local md = hm.MoveDirection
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
                if combined.Magnitude > 0.01 then moveVec = combined.Unit * spd else moveVec = md * spd end
            else moveVec = cf.LookVector * spd end
        end
        if S.flyState.up or UIS:IsKeyDown(Enum.KeyCode.Space) then moveVec = moveVec + cf.UpVector * spd
        elseif S.flyState.down or UIS:IsKeyDown(Enum.KeyCode.LeftControl) or UIS:IsKeyDown(Enum.KeyCode.LeftShift) then moveVec = moveVec - cf.UpVector * spd end
        S.flyState.vel.Velocity = moveVec
    end)
end

local function syncFly()
    if not S.fly then flyStop() setLoop("fly", false) return end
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
        local c = char() if not c then return end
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
        if car then root = car.PrimaryPart or car:FindFirstChild("Body") or seat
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

local function getPlayerFromScreen(x, y)
    local unitRay = Cam:ScreenPointToRay(x, y)
    local rp = RaycastParams.new()
    rp.FilterType = Enum.RaycastFilterType.Exclude
    rp.FilterDescendantsInstances = { LP.Character }
    local ray = workspace:Raycast(unitRay.Origin, unitRay.Direction * 500, rp)
    if ray and ray.Instance then
        local m = ray.Instance:FindFirstAncestorOfClass("Model")
        if m then return Players:GetPlayerFromCharacter(m) end
    end
end

local function triggerClickAttack(p)
    if not p or p == LP then return end
    if S.killInProgress then return end
    task.spawn(function()
        if S.clickMethod == "Door" then logKill("Click door -> " .. p.Name) dispatchKill(p)
        elseif S.clickMethod == "Ball" then logKill("Click ball -> " .. p.Name) dispatchKill(p)
        elseif S.clickMethod == "Couch" then logKill("Click couch -> " .. p.Name) dispatchKill(p)
        elseif S.clickMethod == "Boat" then killBoatFling(p)
        elseif S.clickMethod == "Bus" then killBusFling(p)
        elseif S.clickMethod == "HouseBan" then houseBanKill(p.Name)
        end
    end)
end

addConn(UIS.TouchTap:Connect(function(positions, processed)
    if processed or not S.autoApplyTool or isTyping() then return end
    local pos = positions[1]
    local p = getPlayerFromScreen(pos.X, pos.Y)
    if p then triggerClickAttack(p) end
end))

addConn(UIS.InputBegan:Connect(function(input, processed)
    if processed or not S.autoApplyTool or isTyping() then return end
    if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
    local p = getPlayerFromScreen(input.Position.X, input.Position.Y)
    if p then triggerClickAttack(p) end
end))

pcall(function() if type(Airflow.PreloadIcons) == "function" then Airflow:PreloadIcons() end end)

local Window = Airflow:CreateWindow({
    Name = "APEX HUB",
    LoadingSubtitle = LP.Name,
    ToggleKey = Enum.KeyCode.RightShift,
    Icon = "crown",
    Size = UDim2.fromOffset(900, 640),
})

local function safeTab(name, icon)
    local ok, tab = pcall(function() return Window:CreateTab({ Name = name, Icon = icon }) end)
    if ok and tab then return tab end
    local ok2, tab2 = pcall(function() return Window:CreateTab({ Name = name, Icon = "settings" }) end)
    if ok2 and tab2 then return tab2 end
end

local TargetTab = safeTab("Target", "target")
local HouseTab = safeTab("House", "house")
local PlayerTab = safeTab("Player", "user")
local AvatarTab = safeTab("Avatar", "users")
local VisualsTab = safeTab("Visuals", "eye")
local MusicTab = safeTab("Music", "music")
local CarsTab = safeTab("Cars", "car")
local TrollTab = safeTab("Troll", "smile")
local TagsTab = safeTab("Tags", "award")
local MiscTab = safeTab("Misc", "settings")

local function buildPlayerList()
    local list = { "(none)" }
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then table.insert(list, p.Name) end
    end
    return list
end

local targetDropdown, killTargetDropdown, houseCopyTarget, flingTargetDropdown, viewTargetDropdown

local function refreshDropdown(dd, forceVal)
    if not dd then return end
    local list = buildPlayerList()
    for _, m in ipairs({ "Set", "SetOptions", "Refresh", "UpdateOptions", "SetValues" }) do
        local fn = dd[m]
        if type(fn) == "function" then
            pcall(fn, dd, list)
        end
    end
    if forceVal ~= nil then
        for _, m in ipairs({ "SetValue", "Set", "SetSelected" }) do
            local fn = dd[m]
            if type(fn) == "function" then
                pcall(fn, dd, forceVal)
            end
        end
    end
end

local function refreshAllDropdowns()
    for _, dd in ipairs({ targetDropdown, killTargetDropdown, houseCopyTarget, flingTargetDropdown, viewTargetDropdown }) do
        refreshDropdown(dd)
    end
end

local infoCardUpdate = nil

if TargetTab then
    safeRun(function()
        local InfoBox = TargetTab:CreateGroupbox({ Name = "Target Info Card" })
        task.wait(0.08)

        local function findGroupContainer(gb)
            if not gb then return nil end
            local cand = gb.Frame or gb.Container or gb.Content or gb.Body or gb.UIElements or gb
            if cand then
                for _, d in ipairs(cand:GetDescendants()) do
                    if d:IsA("Frame") and d:FindFirstChildOfClass("UIListLayout") then return d end
                end
                for _, d in ipairs(cand:GetDescendants()) do
                    if d:IsA("ScrollingFrame") then return d end
                end
                if cand:IsA("Frame") or cand:IsA("ScrollingFrame") then return cand end
            end
        end

        local container = findGroupContainer(InfoBox)
        local card = Instance.new("Frame")
        card.Size = UDim2.new(1, -8, 0, 116)
        card.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
        card.BorderSizePixel = 0
        card.LayoutOrder = -1
        local cc = Instance.new("UICorner") cc.CornerRadius = UDim.new(0, 8) cc.Parent = card
        local cs = Instance.new("UIStroke") cs.Color = Color3.fromRGB(80, 110, 210) cs.Thickness = 1.2 cs.Transparency = 0.35 cs.Parent = card

        local avatar = Instance.new("ImageLabel")
        avatar.Size = UDim2.new(0, 84, 0, 84)
        avatar.Position = UDim2.new(1, -92, 0, 16)
        avatar.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
        avatar.BorderSizePixel = 0
        avatar.Parent = card
        local ac = Instance.new("UICorner") ac.CornerRadius = UDim.new(0, 6) ac.Parent = avatar

        local titleLbl = Instance.new("TextLabel")
        titleLbl.Size = UDim2.new(1, -104, 0, 22)
        titleLbl.Position = UDim2.new(0, 10, 0, 6)
        titleLbl.BackgroundTransparency = 1
        titleLbl.Text = "No target selected"
        titleLbl.TextColor3 = Color3.fromRGB(240, 240, 245)
        titleLbl.Font = Enum.Font.GothamBold
        titleLbl.TextSize = 15
        titleLbl.TextXAlignment = Enum.TextXAlignment.Left
        titleLbl.Parent = card

        local function mkRow(y)
            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(1, -104, 0, 18)
            lbl.Position = UDim2.new(0, 10, 0, y)
            lbl.BackgroundTransparency = 1
            lbl.Text = "-"
            lbl.TextColor3 = Color3.fromRGB(195, 195, 210)
            lbl.Font = Enum.Font.Gotham
            lbl.TextSize = 12
            lbl.TextXAlignment = Enum.TextXAlignment.Left
            lbl.Parent = card
            return lbl
        end

        local uidLbl = mkRow(28)
        local ageLbl = mkRow(46)
        local playLbl = mkRow(64)
        local joinLbl = mkRow(82)

        if container then
            card.Parent = container
        end

        infoCardUpdate = function(p)
            if not p or p.Parent == nil then
                titleLbl.Text = "No target selected"
                titleLbl.TextColor3 = Color3.fromRGB(220, 220, 230)
                uidLbl.Text = "ID: -"
                ageLbl.Text = "Age: -"
                playLbl.Text = "Session: -"
                joinLbl.Text = "Join / Leave: -"
                avatar.Image = ""
                return
            end
            local info = getPlayerInfo(p)
            if not info then return end
            titleLbl.Text = info.display .. (info.online and "" or " (offline)")
            titleLbl.TextColor3 = info.online and Color3.fromRGB(245, 245, 250) or Color3.fromRGB(150, 150, 160)
            uidLbl.Text = "ID: " .. tostring(info.userId)
            ageLbl.Text = "Age: " .. info.years .. "y " .. info.days .. "d"
            playLbl.Text = "Session: " .. info.playtime
            joinLbl.Text = "Join: " .. info.joins .. " / Leave: " .. info.leaves
            if info.thumb ~= "" then pcall(function() avatar.Image = info.thumb end) end
        end
        infoCardUpdate(S.target)

        local ActionsBox = TargetTab:CreateGroupbox({ Name = "Actions" })
        targetDropdown = ActionsBox:CreateDropdown({
            Name = "Select Target",
            Desc = "Choose player",
            Options = buildPlayerList(),
            Default = "(none)",
            Callback = function(v)
                S.target = Players:FindFirstChild(tostring(v))
                if infoCardUpdate then pcall(function() infoCardUpdate(S.target) end) end
                scheduleSave()
            end,
        })
        ActionsBox:CreateButton({ Name = "Refresh List", Desc = "Reload dropdown", Callback = function() refreshAllDropdowns() notify({ Title = "List", Content = "Refreshed", Type = "success" }) end })
        ActionsBox:CreateButton({
            Name = "Kill Target",
            Desc = "Kill selected player",
            Callback = function()
                if S.killInProgress then notify({ Title = "Kill", Content = "Busy", Type = "warning" }) return end
                if not S.target then notify({ Title = "Kill", Content = "Select target", Type = "warning" }) return end
                task.spawn(function()
                    local ok = dispatchKill(S.target)
                    notify({ Title = "Kill", Content = ok and ("Killed " .. S.target.Name) or "Failed", Type = ok and "success" or "error", Duration = 8 })
                end)
            end,
        })
        ActionsBox:CreateButton({
            Name = "Bring Target",
            Desc = "Bring to you",
            Callback = function()
                if S.killInProgress or not S.target then return end
                task.spawn(function()
                    local ok = bringCouchSweep(S.target)
                    notify({ Title = "Bring", Content = ok and (S.target.Name .. " brought") or "Failed", Type = ok and "success" or "warning" })
                end)
            end,
        })
        ActionsBox:CreateButton({
            Name = "House Ban Kill",
            Desc = "Ban from your house",
            Callback = function()
                if not S.target then notify({ Title = "House Ban", Content = "Select target", Type = "warning" }) return end
                task.spawn(function() houseBanKill(S.target.Name) end)
            end,
        })
        ActionsBox:CreateButton({
            Name = "Teleport to Target",
            Desc = "TP near target",
            Callback = function()
                local t = S.target local r = hrp()
                if t and t.Character and r then
                    local tr = t.Character:FindFirstChild("HumanoidRootPart")
                    if tr then r.CFrame = tr.CFrame * CFrame.new(0, 0, 4) end
                end
            end,
        })
        ActionsBox:CreateToggle({
            Name = "View Target",
            Desc = "Spectate selected",
            Flag = "viewTarget",
            CurrentValue = false,
            Callback = function(v)
                setLoop("view", v, RunService.Heartbeat, function()
                    if not S.target or not S.target.Character then return end
                    local th = S.target.Character:FindFirstChildOfClass("Humanoid")
                    if th and Cam and Cam.CameraSubject ~= th then
                        Cam.CameraSubject = th
                        Cam.CameraType = Enum.CameraType.Custom
                    end
                end)
                if not v then
                    local h = hum()
                    if Cam and h then pcall(function() Cam.CameraSubject = h end) end
                end
            end,
        })

        local KillBox = TargetTab:CreateGroupbox({ Name = "Kill Control" })
        KillBox:CreateDropdown({
            Name = "Kill Method",
            Desc = "How to kill",
            Options = { "SoccerBall", "Couch", "Boat", "Bus" },
            Default = "Couch",
            Callback = function(v) S.killMethod = tostring(v) scheduleSave() end,
        })
        KillBox:CreateDropdown({
            Name = "Click Method",
            Desc = "What click does",
            Options = { "Door", "Ball", "Couch", "Boat", "Bus", "HouseBan" },
            Default = "Door",
            Callback = function(v) S.clickMethod = tostring(v) scheduleSave() end,
        })
        KillBox:CreateToggle({
            Name = "Auto Apply Tool on Click",
            Desc = "Click player = attack",
            Flag = "autoApply",
            CurrentValue = S.autoApplyTool,
            Callback = function(v) S.autoApplyTool = v scheduleSave() end,
        })
        KillBox:CreateButton({
            Name = "Kill All",
            Desc = "Kill everyone",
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
                                if dispatchKill(p) then k = k + 1 end
                                task.wait(0.5)
                            end
                        end
                    end
                    if n > 0 then notify({ Title = "Kill All", Content = k .. "/" .. n .. " killed", Type = "warning" }) end
                end)
            end,
        })
        KillBox:CreateButton({ Name = "Show Last Log", Desc = "Last operation", Callback = function() notify({ Title = "Last", Content = S.lastLog ~= "" and S.lastLog or "(empty)", Type = "info", Duration = 10 }) end })
        KillBox:CreateButton({ Name = "Show Full Log", Desc = "All logs", Callback = function() notify({ Title = "Full Log", Content = #S.killLog > 0 and table.concat(S.killLog, "\n") or "(empty)", Type = "info", Duration = 15 }) end })
        KillBox:CreateButton({ Name = "Clear Log", Desc = "Reset log", Callback = function() table.clear(S.killLog) S.lastLog = "" notify({ Title = "Log", Content = "Cleared", Type = "success" }) end })
    end, "TargetTab")
end

if HouseTab then
    safeRun(function()
        local CopyBox = HouseTab:CreateGroupbox({ Name = "Copy House" })
        houseCopyTarget = CopyBox:CreateDropdown({
            Name = "Copy From Target",
            Desc = "Player to copy from",
            Options = buildPlayerList(),
            Default = "(none)",
            Callback = function(v) S.copyTargetName = tostring(v) scheduleSave() end,
        })
        CopyBox:CreateButton({ Name = "Refresh List", Desc = "Reload dropdown", Callback = function() refreshAllDropdowns() notify({ Title = "List", Content = "Refreshed", Type = "success" }) end })
        CopyBox:CreateButton({ Name = "Copy Target House", Desc = "Copy selected player house", Callback = function() copyHouse(S.copyTargetName) end })
        CopyBox:CreateButton({ Name = "Copy Nearby House", Desc = "Copy nearest player house", Callback = function() copyHouse("NEARBY") end })
        CopyBox:CreateButton({ Name = "Copy Random House", Desc = "Copy random player house", Callback = function() copyHouse("RANDOM") end })

        local HouseBox = HouseTab:CreateGroupbox({ Name = "House Controls" })
        HouseBox:CreateButton({ Name = "Curtains", Desc = "Toggle curtains", Callback = function() local r = getHouseR() if r then pcall(function() r:FireServer("Curtains") end) end end })
        HouseBox:CreateButton({ Name = "Lock Doors", Desc = "Lock or unlock", Callback = function() local r = getHouseR() if r then pcall(function() r:FireServer("LockDoors") end) end end })
        HouseBox:CreateButton({ Name = "Garage Door", Desc = "Toggle garage", Callback = function() local r = getHouseR() if r then pcall(function() r:FireServer("GarageDoor") end) end end })
        HouseBox:CreateButton({ Name = "Fire ON", Desc = "Enable fireplace", Callback = function() local r = getHouseR() if r then pcall(function() r:FireServer("PlayerWantsFireOnFirePassNotShowingAnyone") end) end end })
        HouseBox:CreateButton({ Name = "Sell House", Desc = "Sell current house", Callback = function() local r = getHouseChoiceR() if r then pcall(function() r:FireServer("PlayerSellHouse") end) end end })
        HouseBox:CreateButton({
            Name = "TP to My House",
            Desc = "Teleport home",
            Callback = function()
                local lots = workspace:FindFirstChild("001_Lots")
                if not lots then return end
                local house = lots:FindFirstChild(LP.Name .. "House")
                if not house then notify({ Title = "House", Content = "No house", Type = "warning" }) return end
                local sp = house:FindFirstChild("HouseSpawnPosition")
                if sp then
                    local r = hrp()
                    if r then r.CFrame = CFrame.new(sp.Position) notify({ Title = "House", Content = "TP home", Type = "success" }) end
                end
            end,
        })
        HouseBox:CreateButton({
            Name = "Visit Target House",
            Desc = "TP to target house",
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
                    if r then r.CFrame = CFrame.new(sp.Position) notify({ Title = "Visit", Content = "TP to " .. t.Name .. " house", Type = "success" }) end
                end
            end,
        })
        HouseBox:CreateButton({
            Name = "Remove House Ban",
            Desc = "Try to unban self",
            Callback = function()
                local re, ch = getHouseR(), getHouseChoiceR()
                for _, a in ipairs({ { re, { "UnbanHouse" } }, { re, { "RemoveHouseBan" } }, { re, { "Unban" } }, { ch, { "UnbanHouse" } }, { ch, { "RemoveHouseBan" } } }) do
                    if a[1] then pcall(function() a[1]:FireServer(unpack(a[2])) end) end
                end
                notify({ Title = "House Ban", Content = "Unban attempted", Type = "success" })
            end,
        })
    end, "HouseTab")
end

if PlayerTab then
    safeRun(function()
        local MoveBox = PlayerTab:CreateGroupbox({ Name = "Movement" })
        MoveBox:CreateInput({
            Name = "Speed (16-250)",
            Desc = "Walk speed",
            Default = tostring(S.spd),
            Callback = function(v)
                local n = tonumber(v)
                if n then S.spd = math.clamp(math.floor(n), 16, 250) scheduleSave() end
            end,
        })
        MoveBox:CreateToggle({ Name = "Enable Speed", Desc = "Apply speed", Flag = "spdEn", CurrentValue = S.spdEn, Callback = function(v) S.spdEn = v scheduleSave() end })
        MoveBox:CreateInput({
            Name = "Jump (50-500)",
            Desc = "Jump power",
            Default = tostring(S.jmp),
            Callback = function(v)
                local n = tonumber(v)
                if n then S.jmp = math.clamp(math.floor(n), 50, 500) scheduleSave() end
            end,
        })
        MoveBox:CreateToggle({ Name = "Enable Jump", Desc = "Apply jump", Flag = "jmpEn", CurrentValue = S.jmpEn, Callback = function(v) S.jmpEn = v scheduleSave() end })
        MoveBox:CreateInput({
            Name = "Gravity (50-500)",
            Desc = "World gravity",
            Default = tostring(S.gravity),
            Callback = function(v)
                local n = tonumber(v)
                if n then S.gravity = math.clamp(math.floor(n), 50, 500) scheduleSave() end
            end,
        })
        MoveBox:CreateToggle({ Name = "Enable Gravity", Desc = "Apply gravity", Flag = "gravEn", CurrentValue = S.gravEn, Callback = function(v) S.gravEn = v scheduleSave() end })
        MoveBox:CreateButton({
            Name = "Reset All",
            Desc = "Reset movement",
            Callback = function()
                S.spd = 16 S.spdEn = false S.jmp = 50 S.jmpEn = false S.gravity = 196.2 S.gravEn = false
                workspace.Gravity = 196.2
                local h = hum()
                if h then h.WalkSpeed = 16 h.UseJumpPower = true h.JumpPower = 50 end
                scheduleSave()
                notify({ Title = "Reset", Content = "Movement reset", Type = "success" })
            end,
        })
        MoveBox:CreateToggle({ Name = "Infinite Jump", Desc = "Jump forever", Flag = "infJump", CurrentValue = S.infJump, Callback = function(v) S.infJump = v scheduleSave() end })
        MoveBox:CreateToggle({
            Name = "Noclip",
            Desc = "Walk through walls",
            Flag = "noclip",
            CurrentValue = S.noclip,
            Callback = function(v)
                S.noclip = v
                if S.noclipConn then pcall(function() S.noclipConn:Disconnect() end) S.noclipConn = nil end
                local nr = v and getNoClipR() or getUnNoClipR()
                if nr then pcall(function() nr:FireServer() end) end
                if v then
                    S.noclipConn = RunService.Stepped:Connect(function()
                        local c = char() if not c then return end
                        for _, part in ipairs(c:GetDescendants()) do
                            if part:IsA("BasePart") then pcall(function() part.CanCollide = false end) end
                        end
                    end)
                    addConn(S.noclipConn)
                else
                    local c = char()
                    if c then for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then pcall(function() p.CanCollide = true end) end end end
                end
                scheduleSave()
            end,
        })

        local FlyBox = PlayerTab:CreateGroupbox({ Name = "Fly / Car" })
        FlyBox:CreateSlider({ Name = "Fly Speed (1-99)", Desc = "Multiplier", Min = 1, Max = 99, Default = S.flySpd, Callback = function(v) S.flySpd = math.floor(v) scheduleSave() end })

        local FlyCtrl = Instance.new("Frame")
        FlyCtrl.Size = UDim2.new(1, -8, 0, 44)
        FlyCtrl.BackgroundColor3 = Color3.fromRGB(20, 20, 26)
        FlyCtrl.BorderSizePixel = 0
        local fcc = Instance.new("UICorner") fcc.CornerRadius = UDim.new(0, 8) fcc.Parent = FlyCtrl
        local fcs = Instance.new("UIStroke") fcs.Color = Color3.fromRGB(80, 110, 210) fcs.Thickness = 1 fcs.Transparency = 0.4 fcs.Parent = FlyCtrl
        local fl = Instance.new("UIListLayout")
        fl.FillDirection = Enum.FillDirection.Horizontal
        fl.Padding = UDim.new(0, 6)
        fl.VerticalAlignment = Enum.VerticalAlignment.Center
        fl.HorizontalAlignment = Enum.HorizontalAlignment.Center
        fl.Parent = FlyCtrl

        local function mkFlyBtn(txt, w, downFn, upFn, clickFn)
            local b = Instance.new("TextButton")
            b.Size = UDim2.new(0, w, 0, 30)
            b.BackgroundColor3 = Color3.fromRGB(34, 38, 52)
            b.Text = txt
            b.TextColor3 = Color3.fromRGB(235, 235, 245)
            b.Font = Enum.Font.GothamBold
            b.TextSize = 12
            b.AutoButtonColor = true
            b.Parent = FlyCtrl
            local bc = Instance.new("UICorner") bc.CornerRadius = UDim.new(0, 6) bc.Parent = b
            local bs = Instance.new("UIStroke") bs.Color = Color3.fromRGB(90, 120, 220) bs.Thickness = 1 bs.Transparency = 0.5 bs.Parent = b
            b.MouseButton1Down:Connect(function()
                if downFn then downFn() end
            end)
            b.MouseButton1Up:Connect(function()
                if upFn then upFn() end
            end)
            b.MouseLeave:Connect(function()
                if upFn then upFn() end
            end)
            if clickFn then b.MouseButton1Click:Connect(clickFn) end
            return b
        end

        mkFlyBtn("UP", 68, function() S.flyState.up = true end, function() S.flyState.up = false end, nil)
        mkFlyBtn("DN", 68, function() S.flyState.down = true end, function() S.flyState.down = false end, nil)
        local flyToggleBtn = mkFlyBtn("FLY", 84, nil, nil, function()
            S.fly = not S.fly
            if flyToggleBtn then flyToggleBtn.Text = S.fly and "FLY ON" or "FLY OFF" end
            syncFly()
            scheduleSave()
        end)
        flyToggleBtn.Text = S.fly and "FLY ON" or "FLY OFF"

        local function attachFlyCtrl()
            local cand = FlyBox.Frame or FlyBox.Container or FlyBox.Content or FlyBox.Body or FlyBox.UIElements or FlyBox
            if cand then
                local cont
                for _, d in ipairs(cand:GetDescendants()) do
                    if d:IsA("Frame") and d:FindFirstChildOfClass("UIListLayout") then cont = d break end
                end
                if not cont then
                    for _, d in ipairs(cand:GetDescendants()) do
                        if d:IsA("ScrollingFrame") then cont = d break end
                    end
                end
                if cont then FlyCtrl.Parent = cont end
            end
        end
        task.wait(0.08)
        attachFlyCtrl()

        FlyBox:CreateToggle({ Name = "Fly", Desc = "Free flight", Flag = "fly", CurrentValue = S.fly, Callback = function(v) S.fly = v flyToggleBtn.Text = v and "FLY ON" or "FLY OFF" syncFly() scheduleSave() end })
        FlyBox:CreateToggle({ Name = "Car Fly", Desc = "Fly seated in vehicle", Flag = "carFly", CurrentValue = S.carFly, Callback = function(v) S.carFly = v syncCarFly() scheduleSave() end })
        FlyBox:CreateSlider({ Name = "Car Speed", Desc = "Vehicle speed", Min = 20, Max = 400, Default = S.carSpd, Callback = function(v) S.carSpd = v scheduleSave() end })

        local TPBox = PlayerTab:CreateGroupbox({ Name = "Teleport" })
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
            TPBox:CreateButton({ Name = t[1], Desc = "TP to " .. t[1], Callback = function() tpTo(t[2], t[3], t[4], t[1]) end })
        end
        TPBox:CreateButton({
            Name = "Save Position",
            Desc = "Store current location",
            Callback = function()
                local r = hrp()
                if r then
                    S.savedPos = r.CFrame
                    notify({ Title = "Saved", Content = "Location stored", Type = "success" })
                end
            end,
        })
        TPBox:CreateButton({
            Name = "TP to Saved",
            Desc = "Back to saved position",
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
    end, "PlayerTab")
end

if AvatarTab then
    safeRun(function()
        local AvBox = AvatarTab:CreateGroupbox({ Name = "Colors + Effects" })
        AvBox:CreateToggle({ Name = "Hair RGB", Desc = "Cycling hair colors", Flag = "hairRGB", CurrentValue = S.hairRGB, Callback = function(v) S.hairRGB = v scheduleSave() end })
        AvBox:CreateToggle({ Name = "Skin RGB", Desc = "Cycling body colors", Flag = "skinRGB", CurrentValue = S.skinRGB, Callback = function(v) S.skinRGB = v scheduleSave() end })
        AvBox:CreateToggle({ Name = "Auto Name Change", Desc = "Cycle Roleplay names", Flag = "autoName", CurrentValue = S.autoName, Callback = function(v) S.autoName = v scheduleSave() end })
        AvBox:CreateToggle({ Name = "Auto Fire (Self)", Desc = "Fire on character", Flag = "autoFire", CurrentValue = S.autoFire, Callback = function(v) S.autoFire = v scheduleSave() end })
        AvBox:CreateToggle({ Name = "Auto Fire (House)", Desc = "Fire on house", Flag = "autoFireHouse", CurrentValue = S.autoFireHouse, Callback = function(v) S.autoFireHouse = v scheduleSave() end })

        local InvisBox = AvatarTab:CreateGroupbox({ Name = "Invisibility" })
        InvisBox:CreateToggle({
            Name = "Invisibility (FE)",
            Desc = "Full server invisibility",
            Flag = "invis",
            CurrentValue = S.invis,
            Callback = function(v)
                S.invis = v
                if v then
                    local bodyR = getBodyInvR()
                    if bodyR then pcall(function() bodyR:InvokeServer({{ 102344834840946, 70400527171038, 0, 0, 0, 0 }}) end) end
                    local wearR = getWearR()
                    if wearR then pcall(function() wearR:InvokeServer(111858803548721) end) end
                    if char() and char():FindFirstChildOfClass("Humanoid") then
                        local desc = char().Humanoid.HumanoidDescription
                        for _, field in ipairs({ "BackAccessory", "FaceAccessory", "FrontAccessory", "NeckAccessory", "HatAccessory", "HairAccessory", "ShouldersAccessory", "WaistAccessory", "GraphicTShirt" }) do
                            local v2 = desc[field]
                            if type(v2) == "string" then
                                for id in string.gmatch(v2, "%d+") do
                                    task.spawn(function()
                                        if wearR then pcall(function() wearR:InvokeServer(tonumber(id)) end) end
                                    end)
                                end
                            end
                        end
                    end
                end
                scheduleSave()
            end,
        })

        local NameBox = AvatarTab:CreateGroupbox({ Name = "Name Repetition" })
        NameBox:CreateInput({ Name = "Name 1", Desc = "First name", Default = S.name1, Callback = function(v) S.name1 = v scheduleSave() end })
        NameBox:CreateInput({ Name = "Name 2", Desc = "Second name", Default = S.name2, Callback = function(v) S.name2 = v scheduleSave() end })
        NameBox:CreateInput({ Name = "Name 3", Desc = "Third name", Default = S.name3, Callback = function(v) S.name3 = v scheduleSave() end })
        NameBox:CreateSlider({ Name = "Repetition Speed", Desc = "Seconds between changes", Min = 0.2, Max = 5, Default = S.nameRepSpd, Callback = function(v) S.nameRepSpd = v scheduleSave() end })
        NameBox:CreateToggle({ Name = "Repetition ON", Desc = "Cycle names", Flag = "nameRep", CurrentValue = S.nameRep, Callback = function(v) S.nameRep = v scheduleSave() end })

        local SpeedBox = AvatarTab:CreateGroupbox({ Name = "Name / Bio Speed" })
        SpeedBox:CreateSlider({ Name = "Name Color Speed", Desc = "Cycling rate", Min = 0.1, Max = 5, Default = S.nameSpeed, Callback = function(v) S.nameSpeed = v scheduleSave() end })
        SpeedBox:CreateSlider({ Name = "Bio Color Speed", Desc = "Cycling rate", Min = 0.1, Max = 5, Default = S.bioSpeed, Callback = function(v) S.bioSpeed = v scheduleSave() end })
        SpeedBox:CreateToggle({ Name = "VIP Color (Name)", Desc = "Rainbow name", Flag = "vipColor", CurrentValue = S.vipColor, Callback = function(v) S.vipColor = v scheduleSave() end })
    end, "AvatarTab")
end

if VisualsTab then
    safeRun(function()
        local ESPBox = VisualsTab:CreateGroupbox({ Name = "ESP" })
        ESPBox:CreateToggle({ Name = "ESP Highlight", Desc = "Colored body", Flag = "esp", CurrentValue = S.esp, Callback = function(v) S.esp = v scheduleSave() end })
        ESPBox:CreateToggle({ Name = "ESP Name", Desc = "Name tags", Flag = "espName", CurrentValue = S.espName, Callback = function(v) S.espName = v scheduleSave() end })
        ESPBox:CreateButton({ Name = "Color: Red", Desc = "ESP color", Callback = function() S.espCol = Color3.fromRGB(255, 80, 80) scheduleSave() end })
        ESPBox:CreateButton({ Name = "Color: Green", Desc = "ESP color", Callback = function() S.espCol = Color3.fromRGB(80, 255, 80) scheduleSave() end })
        ESPBox:CreateButton({ Name = "Color: Blue", Desc = "ESP color", Callback = function() S.espCol = Color3.fromRGB(80, 130, 255) scheduleSave() end })
        ESPBox:CreateButton({ Name = "Color: Yellow", Desc = "ESP color", Callback = function() S.espCol = Color3.fromRGB(255, 255, 80) scheduleSave() end })

        local EnvBox = VisualsTab:CreateGroupbox({ Name = "Environment" })
        EnvBox:CreateToggle({
            Name = "Fullbright",
            Desc = "Bright map",
            Flag = "fullbright",
            CurrentValue = S.fullbright,
            Callback = function(v)
                S.fullbright = v
                if v then
                    pcall(function()
                        Light.Ambient = Color3.new(1, 1, 1)
                        Light.OutdoorAmbient = Color3.new(1, 1, 1)
                        Light.Brightness = 2
                        Light.ClockTime = 14
                        Light.GlobalShadows = false
                        Light.FogEnd = 1e6
                    end)
                else
                    pcall(function()
                        Light.Ambient = Color3.fromRGB(128, 128, 128)
                        Light.OutdoorAmbient = Color3.fromRGB(128, 128, 128)
                        Light.Brightness = 2
                        Light.GlobalShadows = true
                    end)
                end
                scheduleSave()
            end,
        })
        EnvBox:CreateToggle({
            Name = "Invisible (Local)",
            Desc = "Hide self locally",
            Flag = "invLocal",
            CurrentValue = S.invLocal,
            Callback = function(v)
                S.invLocal = v
                local c = char()
                if c then
                    for _, d in ipairs(c:GetDescendants()) do
                        if d:IsA("BasePart") or d:IsA("Decal") then pcall(function() d.LocalTransparencyModifier = v and 1 or 0 end) end
                    end
                end
                scheduleSave()
            end,
        })
    end, "VisualsTab")
end

if MusicTab then
    safeRun(function()
        local MusicCust = MusicTab:CreateGroupbox({ Name = "Car Music" })
        local carMusicId = ""
        MusicCust:CreateInput({ Name = "Car Music ID", Desc = "Paste asset ID", Default = "", Callback = function(v) carMusicId = v end })
        MusicCust:CreateButton({
            Name = "Play",
            Desc = "Play in car",
            Callback = function()
                if carMusicId ~= "" then
                    local r = findRAny({ "1Player1sCa1r", "PlayersCar" })
                    if r then pcall(function() r:FireServer("PickingCarMusicText", tostring(carMusicId)) end) end
                end
            end,
        })

        local HouseMusic = MusicTab:CreateGroupbox({ Name = "House Music" })
        local houseMusicId = ""
        HouseMusic:CreateInput({ Name = "House Music ID", Desc = "Paste asset ID", Default = "", Callback = function(v) houseMusicId = v end })
        HouseMusic:CreateButton({
            Name = "Play",
            Desc = "Play in house",
            Callback = function()
                if houseMusicId ~= "" then
                    local r = getHouseR()
                    if r then pcall(function() r:FireServer("PickingHouseMusicText", tostring(houseMusicId)) end) end
                end
            end,
        })

        local MusicSiren = MusicTab:CreateGroupbox({ Name = "Sirens" })
        for _, s in ipairs({ { "Sirene", "530137633" }, { "Siren Head", "5681392704" }, { "Alert", "1001651643" }, { "Nuke", "6525690145" }, { "WarGames", "4526853870" } }) do
            MusicSiren:CreateButton({
                Name = s[1],
                Desc = "Play siren",
                Callback = function()
                    local r = findRAny({ "1Player1sCa1r", "PlayersCar" })
                    if r then pcall(function() r:FireServer("PickingCarMusicText", tostring(s[2])) end) end
                end,
            })
        end

        local MusicSongs = MusicTab:CreateGroupbox({ Name = "Songs" })
        for _, s in ipairs({ { "Moskau", "135055100" }, { "Darkie", "7886361473" }, { "2 Guns", "17422075096" }, { "Bomba", "6896306675" }, { "Mafia", "6674211522" }, { "Torture", "147758746" }, { "Scary", "8325519723" }, { "CocaCola", "7944055563" }, { "Funny", "9094639541" } }) do
            MusicSongs:CreateButton({
                Name = s[1],
                Desc = "Play song",
                Callback = function()
                    local r = findRAny({ "1Player1sCa1r", "PlayersCar" })
                    if r then pcall(function() r:FireServer("PickingCarMusicText", tostring(s[2])) end) end
                end,
            })
        end
    end, "MusicTab")
end

if CarsTab then
    safeRun(function()
        local CarsBox = CarsTab:CreateGroupbox({ Name = "Spawn Vehicles" })
        for _, v in ipairs({ "RV", "FordGT", "FoodTruck", "CopSUV", "Van", "FireTruck", "Ambulance", "Bus", "CopUnderCoverSUV", "Challenger", "Jeep", "Cadillac", "GolfCart", "Horse", "SmartCar" }) do
            CarsBox:CreateButton({
                Name = v,
                Desc = "Spawn " .. v,
                Callback = function()
                    local ok = spawnVehicle(v)
                    notify({ Title = "Car", Content = ok and ("Spawned " .. v) or "Failed", Type = ok and "success" or "error" })
                end,
            })
        end
        local BoatBox = CarsTab:CreateGroupbox({ Name = "Boats + Extra" })
        BoatBox:CreateButton({ Name = "Military Boat", Desc = "Spawn boat", Callback = function() spawnBoat("MilitaryBoatFree") end })
        BoatBox:CreateButton({ Name = "Delete All Vehicles", Desc = "Clean up", Callback = function() deleteVehicles() end })
    end, "CarsTab")
end

if TrollTab then
    safeRun(function()
        local FollowBox = TrollTab:CreateGroupbox({ Name = "Follow Target" })
        flingTargetDropdown = FollowBox:CreateDropdown({
            Name = "Select Target",
            Desc = "Choose target",
            Options = buildPlayerList(),
            Default = "(none)",
            Callback = function(v)
                S.target = Players:FindFirstChild(tostring(v))
                if infoCardUpdate then pcall(function() infoCardUpdate(S.target) end) end
            end,
        })
        FollowBox:CreateButton({ Name = "Refresh List", Desc = "Reload", Callback = function() refreshAllDropdowns() notify({ Title = "List", Content = "Refreshed", Type = "success" }) end })
        FollowBox:CreateToggle({
            Name = "Glue (Follow)",
            Desc = "TP behind target",
            Flag = "glue",
            CurrentValue = false,
            Callback = function(v)
                setLoop("glue", v, RunService.Heartbeat, function()
                    local t = S.target
                    if not t or not t.Character then return end
                    local tr = t.Character:FindFirstChild("HumanoidRootPart")
                    local r = hrp()
                    if tr and r then r.CFrame = tr.CFrame * CFrame.new(0, 0, 2) end
                end)
            end,
        })
        FollowBox:CreateToggle({
            Name = "Headsit",
            Desc = "Sit on head",
            Flag = "headsit",
            CurrentValue = false,
            Callback = function(v)
                setLoop("head", v, RunService.Heartbeat, function()
                    local t = S.target
                    if not t or not t.Character then return end
                    local head = t.Character:FindFirstChild("Head")
                    local r = hrp()
                    if head and r then r.CFrame = head.CFrame * CFrame.new(0, 2.4, 0) end
                end)
            end,
        })

        local FlingBox = TrollTab:CreateGroupbox({ Name = "Fling" })
        FlingBox:CreateButton({
            Name = "Fling Couch Target",
            Desc = "Couch fling selected",
            Callback = function()
                if not S.target then notify({ Title = "Fling", Content = "Select target", Type = "warning" }) return end
                task.spawn(function() killCouchSweep(S.target) end)
            end,
        })
        FlingBox:CreateButton({
            Name = "Fling Ball Target",
            Desc = "Ball fling selected",
            Callback = function()
                if not S.target then notify({ Title = "Fling", Content = "Select target", Type = "warning" }) return end
                task.spawn(function() killBallSweep(S.target) end)
            end,
        })
        FlingBox:CreateButton({
            Name = "Fling Boat Target",
            Desc = "Boat fling selected",
            Callback = function()
                if not S.target then notify({ Title = "Fling", Content = "Select target", Type = "warning" }) return end
                task.spawn(function() killBoatFling(S.target) end)
            end,
        })
        FlingBox:CreateButton({
            Name = "Fling Bus Target",
            Desc = "Bus fling selected",
            Callback = function()
                if not S.target then notify({ Title = "Fling", Content = "Select target", Type = "warning" }) return end
                task.spawn(function() killBusFling(S.target) end)
            end,
        })
        FlingBox:CreateButton({
            Name = "Fling All - Couch",
            Desc = "Couch everyone",
            Callback = function()
                task.spawn(function()
                    for _, p in ipairs(Players:GetPlayers()) do
                        if p ~= LP and p.Character then killCouchSweep(p) task.wait(0.3) end
                    end
                end)
            end,
        })
        FlingBox:CreateButton({
            Name = "Fling All - Ball",
            Desc = "Ball everyone",
            Callback = function()
                task.spawn(function()
                    for _, p in ipairs(Players:GetPlayers()) do
                        if p ~= LP and p.Character then killBallSweep(p) task.wait(0.3) end
                    end
                end)
            end,
        })
        FlingBox:CreateButton({
            Name = "Fling All - Boat",
            Desc = "Boat everyone",
            Callback = function()
                task.spawn(function()
                    for _, p in ipairs(Players:GetPlayers()) do
                        if p ~= LP and p.Character then killBoatFling(p) task.wait(0.3) end
                    end
                end)
            end,
        })
        FlingBox:CreateButton({
            Name = "Fling All - Bus",
            Desc = "Bus everyone",
            Callback = function()
                task.spawn(function()
                    for _, p in ipairs(Players:GetPlayers()) do
                        if p ~= LP and p.Character then killBusFling(p) task.wait(0.3) end
                    end
                end)
            end,
        })
    end, "TrollTab")
end

if TagsTab then
    safeRun(function()
        local TagsBox = TagsTab:CreateGroupbox({ Name = "Job Tags" })
        local customTag = "APEX"
        local customTagId = ""
        local selectedTag = "Admin 1"
        local TAG_MAP = {
            ["Admin 1"] = "782790468", ["Admin 2"] = "105095367", ["Normal VIP"] = "1292335373",
            ["Mega VIP"] = "1255544221", ["Ultra VIP"] = "1292342698", ["VIP"] = "32578003",
            ["Moderator"] = "415986666", ["Owner"] = "2980546857", ["Creator"] = "2497143214",
            ["BH Logo"] = "6336646536", ["Pikachu"] = "1473416194", ["Hacker Face"] = "3284478282",
            ["HD"] = "2821573888", ["Old Roblox"] = "148012526", ["Diamond"] = "4424298",
        }
        local tagNames = {}
        for k in pairs(TAG_MAP) do table.insert(tagNames, k) end
        table.sort(tagNames)
        TagsBox:CreateInput({ Name = "Custom Text", Desc = "Name shown", Default = "APEX", Callback = function(v) customTag = v ~= "" and v or "APEX" end })
        TagsBox:CreateDropdown({ Name = "Select Tag", Desc = "Icon list", Options = tagNames, Default = "Admin 1", Callback = function(v) selectedTag = tostring(v) end })
        TagsBox:CreateButton({
            Name = "Apply Tag",
            Desc = "Give job tag",
            Callback = function()
                local id = TAG_MAP[selectedTag]
                if not id then return end
                local ok = giveJob(id, customTag, true)
                notify({ Title = "Tags", Content = ok and ("Applied " .. selectedTag) or "Failed", Type = ok and "success" or "error" })
            end,
        })
        TagsBox:CreateInput({ Name = "Custom Image ID", Desc = "Asset ID", Default = "", Callback = function(v) customTagId = v end })
        TagsBox:CreateButton({
            Name = "Apply Custom Tag",
            Desc = "Use custom ID",
            Callback = function()
                if customTagId == "" then return end
                local ok = giveJob(customTagId, customTag, true)
                notify({ Title = "Tags", Content = ok and "Applied" or "Failed", Type = ok and "success" or "error" })
            end,
        })
        TagsBox:CreateButton({
            Name = "Remove Tag",
            Desc = "Back to normal",
            Callback = function() giveJob("0", "Player", true) end,
        })
    end, "TagsTab")
end

if MiscTab then
    safeRun(function()
        local ProtBox = MiscTab:CreateGroupbox({ Name = "Protection" })
        ProtBox:CreateToggle({ Name = "Anti-Void", Desc = "Recover from void", Flag = "antiVoid", CurrentValue = S.antiVoid, Callback = function(v) S.antiVoid = v scheduleSave() end })
        ProtBox:CreateToggle({ Name = "Anti-Fling", Desc = "Prevent fling", Flag = "antiFling", CurrentValue = S.antiFling, Callback = function(v) S.antiFling = v scheduleSave() end })
        ProtBox:CreateToggle({ Name = "Anti-AFK", Desc = "Prevent AFK kick", Flag = "antiAfk", CurrentValue = S.antiAfk, Callback = function(v) S.antiAfk = v scheduleSave() end })

        local ServerBox = MiscTab:CreateGroupbox({ Name = "Server" })
        ServerBox:CreateButton({
            Name = "Rejoin Server",
            Desc = "Teleport same server",
            Callback = function()
                pcall(function() TS:Teleport(game.PlaceId, LP) end)
                notify({ Title = "Rejoin", Content = "Teleporting", Type = "info" })
            end,
        })
        ServerBox:CreateButton({
            Name = "Fix Movement",
            Desc = "Reset broken state",
            Callback = function()
                local h, r = hum(), hrp()
                if h then pcall(function() h.PlatformStand = false h.WalkSpeed = 16 h.UseJumpPower = true h.JumpPower = 50 h.AutoRotate = true end) end
                if r then pcall(function() r.Anchored = false end) end
                notify({ Title = "Movement", Content = "Fixed", Type = "success" })
            end,
        })
        ServerBox:CreateInput({ Name = "Spam Message", Desc = "Text to spam", Default = S.chatSpamText, Callback = function(v) S.chatSpamText = v scheduleSave() end })
        ServerBox:CreateToggle({
            Name = "Chat Spam",
            Desc = "Repeated chat",
            Flag = "chatSpam",
            CurrentValue = S.chatSpam,
            Callback = function(v)
                S.chatSpam = v
                if v then
                    task.spawn(function()
                        while S.chatSpam do
                            if S.chatSpamText ~= "" then
                                pcall(function()
                                    local evt = RS:FindFirstChild("DefaultChatSystemChatEvents")
                                    if evt then
                                        local req = evt:FindFirstChild("SayMessageRequest")
                                        if req then req:FireServer(S.chatSpamText, "All") end
                                    end
                                end)
                            end
                            task.wait(math.max(1, tonumber(S.chatSpamDelay) or 3))
                        end
                    end)
                end
            end,
        })
        ServerBox:CreateSlider({ Name = "Spam Delay", Desc = "Seconds", Min = 1, Max = 10, Default = S.chatSpamDelay, Callback = function(v) S.chatSpamDelay = v scheduleSave() end })

        local SetBox = MiscTab:CreateGroupbox({ Name = "Settings" })
        SetBox:CreateButton({
            Name = "Save Settings",
            Desc = "Save to disk",
            Callback = function()
                local ok = saveSettings()
                notify({ Title = "Settings", Content = ok and "Saved" or "Failed", Type = ok and "success" or "error" })
            end,
        })
        SetBox:CreateButton({
            Name = "Reset Settings",
            Desc = "Clear saved config",
            Callback = function()
                resetSettings()
                notify({ Title = "Settings", Content = "Cleared. Restart to apply.", Type = "warning", Duration = 8 })
            end,
        })
        SetBox:CreateButton({
            Name = "Restart (Save + Unload)",
            Desc = "Save then unload",
            Callback = function()
                saveSettings()
                if _G.ApexBH_Cleanup then pcall(_G.ApexBH_Cleanup) end
                notify({ Title = "Restart", Content = "Unloaded. Re-execute to reload.", Type = "info", Duration = 10 })
            end,
        })
        SetBox:CreateButton({
            Name = "Unload",
            Desc = "Stop script",
            Callback = function() if _G.ApexBH_Cleanup then pcall(_G.ApexBH_Cleanup) end end,
        })
    end, "MiscTab")
end

setLoop("physLoop", true, RunService.Heartbeat, function()
    local h = hum()
    if not h then return end
    if S.spdEn then h.WalkSpeed = S.spd end
    if S.jmpEn then h.UseJumpPower = true h.JumpPower = S.jmp end
    if S.gravEn then workspace.Gravity = S.gravity end
end)

setLoop("protLoop", true, RunService.Heartbeat, function()
    local r = hrp()
    if not r then return end
    if S.antiVoid and r.Position.Y < -60 and not S.killInProgress and os.clock() > (S.allowVoid or 0) then
        r.CFrame = CFrame.new(0, 65, 0)
        r.AssemblyLinearVelocity = Vector3.zero
    end
    if S.antiFling and not S.killInProgress then
        local v = r.AssemblyLinearVelocity
        if v.Magnitude > 350 then r.AssemblyLinearVelocity = v * 0.04 end
    end
end)

setLoop("hairLoop", true, RunService.Heartbeat, function()
    if not S.hairRGB then return end
    if os.clock() - timers.hair < 0.15 then return end
    timers.hair = os.clock()
    local r = getHairR()
    if r then
        S.hairIdx = S.hairIdx % 8 + 1
        pcall(function() r:FireServer("ChangeHairColor2", Color3.fromRGB(math.random(255), math.random(255), math.random(255))) end)
    end
end)

setLoop("skinLoop", true, RunService.Heartbeat, function()
    if not S.skinRGB then return end
    if os.clock() - timers.skin < 0.3 then return end
    timers.skin = os.clock()
    local r = getBodyColR()
    if r then
        local cols = { "Bright red", "Lime green", "Bright blue", "Bright yellow", "Bright cyan", "Hot pink", "Royal purple" }
        S.skinIdx = S.skinIdx % #cols + 1
        pcall(function() r:FireServer(cols[S.skinIdx]) end)
    end
end)

setLoop("nameRepLoop", true, RunService.Heartbeat, function()
    if not S.nameRep then return end
    if os.clock() - timers.nameRep < S.nameRepSpd then return end
    timers.nameRep = os.clock()
    local r = getNameR()
    if not r then return end
    local names = {}
    if S.name1 ~= "" then table.insert(names, S.name1) end
    if S.name2 ~= "" then table.insert(names, S.name2) end
    if S.name3 ~= "" then table.insert(names, S.name3) end
    if #names == 0 then return end
    S.nameIdx = ((S.nameIdx or 0) % #names) + 1
    pcall(function() r:FireServer("RolePlayName", names[S.nameIdx]) end)
end)

setLoop("autoNameLoop", true, RunService.Heartbeat, function()
    if not S.autoName then return end
    if os.clock() - timers.autoName < 0.5 then return end
    timers.autoName = os.clock()
    local r = getNameR()
    if not r then return end
    local names = {}
    if S.name1 ~= "" then table.insert(names, S.name1) end
    if S.name2 ~= "" then table.insert(names, S.name2) end
    if S.name3 ~= "" then table.insert(names, S.name3) end
    if #names == 0 then names = { "APEX", "HUB", "RP" } end
    local picked = names[math.random(1, #names)]
    pcall(function() r:FireServer("RolePlayName", picked) end)
end)

setLoop("nameColorLoop", true, RunService.Heartbeat, function()
    if not S.vipColor then return end
    if os.clock() - timers.nameCol < (tonumber(S.nameSpeed) or 0.5) then return end
    timers.nameCol = os.clock()
    local r = getNameColR()
    if r then
        pcall(function() r:FireServer("PickingRPNameColor", Color3.new(math.random(), math.random(), math.random())) end)
    end
end)

setLoop("bioColorLoop", true, RunService.Heartbeat, function()
    if not S.vipColor then return end
    if os.clock() - timers.bioCol < (tonumber(S.bioSpeed) or 0.5) then return end
    timers.bioCol = os.clock()
    local r = getNameColR()
    if r then
        local col = Color3.new(math.random(), math.random(), math.random())
        pcall(function() r:FireServer("PickingRPBioColor", col) end)
        pcall(function() r:FireServer("PickingBioColor", col) end)
    end
end)

setLoop("espLoop", true, RunService.Heartbeat, function()
    if os.clock() - timers.esp < 0.25 then return end
    timers.esp = os.clock()
    local activeChars = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character then
            activeChars[p.Character] = p
            if S.esp then
                local hl = p.Character:FindFirstChild("APEX_ESP_HL")
                if not hl then
                    hl = Instance.new("Highlight")
                    hl.Name = "APEX_ESP_HL"
                    hl.Adornee = p.Character
                    hl.FillTransparency = 0.5
                    hl.OutlineTransparency = 0
                    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    hl.Parent = p.Character
                end
                hl.FillColor = S.espCol
                hl.OutlineColor = Color3.new(1, 1, 1)
            else
                local hl = p.Character:FindFirstChild("APEX_ESP_HL")
                if hl then pcall(function() hl:Destroy() end) end
            end
            if S.espName then
                local head = p.Character:FindFirstChild("Head")
                if head and not head:FindFirstChild("APEX_ESP_NM") then
                    local bg = Instance.new("BillboardGui")
                    bg.Name = "APEX_ESP_NM"
                    bg.Size = UDim2.new(0, 140, 0, 24)
                    bg.StudsOffset = Vector3.new(0, 2.2, 0)
                    bg.AlwaysOnTop = true
                    bg.Parent = head
                    local tl = Instance.new("TextLabel")
                    tl.Size = UDim2.new(1, 0, 1, 0)
                    tl.BackgroundTransparency = 1
                    tl.TextColor3 = S.espCol
                    tl.TextStrokeTransparency = 0
                    tl.Font = Enum.Font.GothamBold
                    tl.TextSize = 13
                    tl.Text = p.Name
                    tl.Parent = bg
                end
            else
                local head = p.Character:FindFirstChild("Head")
                local bg = head and head:FindFirstChild("APEX_ESP_NM")
                if bg then pcall(function() bg:Destroy() end) end
            end
        end
    end
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Character and not activeChars[p.Character] then
            local hl = p.Character:FindFirstChild("APEX_ESP_HL")
            if hl then pcall(function() hl:Destroy() end) end
        end
    end
end)

setLoop("invLocalLoop", true, RunService.Heartbeat, function()
    if not S.invLocal then return end
    local c = char()
    if not c then return end
    for _, d in ipairs(c:GetDescendants()) do
        if d:IsA("BasePart") or d:IsA("Decal") then
            pcall(function() d.LocalTransparencyModifier = 1 end)
        end
    end
end)

setLoop("infoCardLoop", true, RunService.Heartbeat, function()
    if os.clock() - timers.info < 0.8 then return end
    timers.info = os.clock()
    if infoCardUpdate then
        pcall(function() infoCardUpdate(S.target) end)
    end
end)

setLoop("autoRefresh", true, RunService.Heartbeat, function()
    if tick() - timers.dd < 3 then return end
    timers.dd = tick()
    pcall(refreshAllDropdowns)
end)

addConn(UIS.JumpRequest:Connect(function()
    if S.infJump then
        local h = hum()
        if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end))

addConn(LP.Idled:Connect(function()
    if not S.antiAfk then return end
    pcall(function() VU:CaptureController() VU:ClickButton2(Vector2.new()) end)
end))

addConn(Players.PlayerAdded:Connect(function(p)
    if p ~= LP then task.delay(0.5, refreshAllDropdowns) end
end))
addConn(Players.PlayerRemoving:Connect(function(p)
    task.delay(0.5, refreshAllDropdowns)
end))

addConn(LP.CharacterAdded:Connect(function()
    task.wait(0.5)
    if S.noclip then
        local c = char()
        if c then
            for _, p in ipairs(c:GetDescendants()) do
                if p:IsA("BasePart") then pcall(function() p.CanCollide = false end) end
            end
        end
    end
    local h = hum()
    if h then
        if S.spdEn then h.WalkSpeed = S.spd end
        if S.jmpEn then h.UseJumpPower = true h.JumpPower = S.jmp end
    end
end))

task.spawn(function()
    task.wait(1)
    if S.fly then pcall(syncFly) end
    if S.carFly then pcall(syncCarFly) end
    if S.gravEn then workspace.Gravity = S.gravity end
end)

_G.ApexBH_Cleanup = function()
    pcall(saveSettings)
    S.fly = false S.carFly = false S.noclip = false S.antiVoid = false S.antiFling = false
    S.killInProgress = false S.autoApplyTool = false S.nameRep = false
    S.hairRGB = false S.skinRGB = false S.vipColor = false
    S.esp = false S.espName = false S.autoName = false S.invLocal = false S.chatSpam = false
    if S.noclipConn then pcall(function() S.noclipConn:Disconnect() end) S.noclipConn = nil end
    flyStop()
    setLoop("fly", false)
    if S.carRoot then
        local bv = S.carRoot:FindFirstChild("APEX_CarVel")
        if bv then pcall(function() bv:Destroy() end) end
        S.carRoot = nil
    end
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Character then
            local hl = p.Character:FindFirstChild("APEX_ESP_HL")
            if hl then pcall(function() hl:Destroy() end) end
            local head = p.Character:FindFirstChild("Head")
            local bg = head and head:FindFirstChild("APEX_ESP_NM")
            if bg then pcall(function() bg:Destroy() end) end
        end
    end
    local h = hum()
    if h then pcall(function() h.WalkSpeed = 16 h.UseJumpPower = true h.JumpPower = 50 h.AutoRotate = true h.PlatformStand = false end) end
    pcall(function() workspace.Gravity = 196.2 end)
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