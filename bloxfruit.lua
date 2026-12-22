-- APEX BLOX FRUITS v2 - Single File - Sea 1/2/3 Auto Detect - Redz Paths - Airflow UI
if _G.ApexBF_Cleanup then pcall(_G.ApexBF_Cleanup) end

local Airflow = loadstring(game:HttpGet("https://raw.githubusercontent.com/bobloscript/Robly_Airflow/main/Source.luau"))()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local VU = game:GetService("VirtualUser")
local RS = game:GetService("ReplicatedStorage")
local Light = game:GetService("Lighting")
local TS = game:GetService("TeleportService")
local LP = Players.LocalPlayer

-- ============================================================================
-- OFFICIAL REDZ PATHS
-- ============================================================================
local Remotes = RS:FindFirstChild("Remotes")
local CommF = Remotes and Remotes:FindFirstChild("CommF_")
local CommE = Remotes and Remotes:FindFirstChild("CommE")

local function invokeComm(...)
    if not CommF then return nil end
    local ok, res = pcall(function() return CommF:InvokeServer(...) end)
    if ok then return res end
    return nil
end

local function fireCommE(...)
    if not CommE then return end
    pcall(function() CommE:FireServer(...) end)
end

-- ============================================================================
-- SEA DATA (Sea 1, Sea 2, Sea 3)
-- ============================================================================
local SEA_PLACE_IDS = {
    [2753915549] = 1,
    [4442272183] = 2,
    [7441598531] = 3,
}

local SEA_DATA = {
    [1] = {
        name = "First Sea",
        quests = {
            {label = "Bandit [Lv 1]", quest = "BanditQuest1", level = 1, enemy = "Bandit"},
            {label = "Monkey [Lv 5]", quest = "JungleQuest", level = 5, enemy = "Monkey"},
            {label = "Pirate [Lv 10]", quest = "JungleQuest", level = 10, enemy = "Pirate"},
            {label = "Brute [Lv 15]", quest = "JungleQuest", level = 15, enemy = "Brute"},
            {label = "Desert Bandit [Lv 20]", quest = "DesertQuest", level = 20, enemy = "Desert Bandit"},
            {label = "Desert Officer [Lv 30]", quest = "DesertQuest", level = 30, enemy = "Desert Officer"},
            {label = "Snow Bandit [Lv 40]", quest = "SnowQuest", level = 40, enemy = "Snow Bandit"},
            {label = "Snowman [Lv 50]", quest = "SnowQuest", level = 50, enemy = "Snowman"},
            {label = "Marine [Lv 60]", quest = "MarineQuest2", level = 60, enemy = "Marine"},
            {label = "Sky Bandit [Lv 75]", quest = "SkyQuest", level = 75, enemy = "Sky Bandit"},
            {label = "Prisoner [Lv 100]", quest = "PrisonerQuest", level = 100, enemy = "Prisoner"},
            {label = "Dangerous Prisoner [Lv 110]", quest = "PrisonerQuest", level = 110, enemy = "Dangerous Prisoner"},
            {label = "Toga Warrior [Lv 120]", quest = "ColosseumQuest", level = 120, enemy = "Toga Warrior"},
            {label = "Gladiator [Lv 130]", quest = "ColosseumQuest", level = 130, enemy = "Gladiator"},
            {label = "Military Soldier [Lv 140]", quest = "MagmaQuest", level = 140, enemy = "Military Soldier"},
            {label = "Military Spy [Lv 150]", quest = "MagmaQuest", level = 150, enemy = "Military Spy"},
            {label = "Fishman Warrior [Lv 160]", quest = "FishmanQuest", level = 160, enemy = "Fishman Warrior"},
            {label = "Fishman Commando [Lv 170]", quest = "FishmanQuest", level = 170, enemy = "Fishman Commando"},
            {label = "God's Guard [Lv 180]", quest = "GodsQuest", level = 180, enemy = "God's Guard"},
            {label = "Shanda [Lv 190]", quest = "SkyExp1Quest", level = 190, enemy = "Shanda"},
            {label = "Royal Squad [Lv 210]", quest = "SkyExp2Quest", level = 210, enemy = "Royal Squad"},
            {label = "Royal Guard [Lv 220]", quest = "SkyExp2Quest", level = 220, enemy = "Royal Guard"},
            {label = "Fighter [Lv 230]", quest = "FountainQuest", level = 230, enemy = "Fighter"},
            {label = "Thunder God [Lv 250]", quest = "FountainQuest", level = 250, enemy = "Thunder God"},
            {label = "Cyborg [Lv 260]", quest = "FountainQuest", level = 260, enemy = "Cyborg"},
        },
        islands = {
            ["Starter Island"] = CFrame.new(1053, 16, 1518),
            ["Bandit"] = CFrame.new(-1444, 45, 18),
            ["Jungle"] = CFrame.new(-1450, 45, 20),
            ["Pirate Village"] = CFrame.new(-1150, 45, 380),
            ["Desert"] = CFrame.new(-1100, 20, -350),
            ["Frozen Village"] = CFrame.new(-1250, 15, -1100),
            ["Marineford"] = CFrame.new(-2000, 20, -4200),
            ["Skylands"] = CFrame.new(-4800, 400, -2500),
            ["Prison"] = CFrame.new(4800, 20, 4200),
            ["Colosseum"] = CFrame.new(-1550, 25, -700),
            ["Magma Village"] = CFrame.new(-5250, 20, -750),
            ["Fishman"] = CFrame.new(61100, 21, 1560),
            ["Fountain City"] = CFrame.new(5200, 20, 4200),
        },
    },
    [2] = {
        name = "Second Sea",
        quests = {
            {label = "Raider [Lv 1]", quest = "Area1Quest", level = 1, enemy = "Raider"},
            {label = "Mercenary [Lv 15]", quest = "Area1Quest", level = 15, enemy = "Mercenary"},
            {label = "Raider [Lv 30]", quest = "Area2Quest", level = 30, enemy = "Raider"},
            {label = "Mercenary [Lv 40]", quest = "Area2Quest", level = 40, enemy = "Mercenary"},
            {label = "Raider [Lv 45]", quest = "Area3Quest", level = 45, enemy = "Raider"},
            {label = "Mercenary [Lv 60]", quest = "Area3Quest", level = 60, enemy = "Mercenary"},
            {label = "Raider [Lv 75]", quest = "Area4Quest", level = 75, enemy = "Raider"},
            {label = "Mercenary [Lv 90]", quest = "Area4Quest", level = 90, enemy = "Mercenary"},
            {label = "Raider [Lv 105]", quest = "Area5Quest", level = 105, enemy = "Raider"},
            {label = "Mercenary [Lv 120]", quest = "Area5Quest", level = 120, enemy = "Mercenary"},
            {label = "Raider [Lv 135]", quest = "Area6Quest", level = 135, enemy = "Raider"},
            {label = "Mercenary [Lv 150]", quest = "Area6Quest", level = 150, enemy = "Mercenary"},
        },
        islands = {
            ["Kingdom of Rose"] = CFrame.new(-100, 20, -200),
            ["Cafe"] = CFrame.new(-100, 20, -200),
            ["Green Zone"] = CFrame.new(100, 20, -200),
            ["Graveyard"] = CFrame.new(-100, 20, -500),
            ["Snow Mountain"] = CFrame.new(100, 100, -500),
            ["Hot and Cold"] = CFrame.new(100, 20, 300),
            ["Cursed Ship"] = CFrame.new(100, 20, 1000),
            ["Ice Castle"] = CFrame.new(100, 100, 1000),
            ["Forgotten Island"] = CFrame.new(100, 20, 2000),
            ["Usopp Island"] = CFrame.new(100, 20, 2000),
            ["Waterfall City"] = CFrame.new(100, 20, 2000),
        },
    },
    [3] = {
        name = "Third Sea",
        quests = {
            {label = "Pirate [Lv 1500]", quest = "PortTownQuest", level = 1500, enemy = "Pirate"},
            {label = "Soldier [Lv 1625]", quest = "PortTownQuest", level = 1625, enemy = "Soldier"},
            {label = "Raider [Lv 1650]", quest = "PortTownQuest", level = 1650, enemy = "Raider"},
            {label = "Mercenary [Lv 1675]", quest = "PortTownQuest", level = 1675, enemy = "Mercenary"},
            {label = "Raider [Lv 1700]", quest = "PortTownQuest", level = 1700, enemy = "Raider"},
            {label = "Mercenary [Lv 1725]", quest = "PortTownQuest", level = 1725, enemy = "Mercenary"},
            {label = "Raider [Lv 1750]", quest = "PortTownQuest", level = 1750, enemy = "Raider"},
            {label = "Mercenary [Lv 1775]", quest = "PortTownQuest", level = 1775, enemy = "Mercenary"},
            {label = "Raider [Lv 1800]", quest = "PortTownQuest", level = 1800, enemy = "Raider"},
        },
        islands = {
            ["Port Town"] = CFrame.new(-100, 20, -200),
            ["Hydra Island"] = CFrame.new(100, 20, 2000),
            ["Great Tree"] = CFrame.new(100, 100, 2000),
            ["Castle on the Sea"] = CFrame.new(100, 20, 3000),
            ["Haunted Castle"] = CFrame.new(100, 20, 4000),
            ["Sea of Treats"] = CFrame.new(100, 20, 5000),
            ["Tiki Outpost"] = CFrame.new(100, 20, 6000),
            ["Floating Turtle"] = CFrame.new(100, 20, 7000),
        },
    },
}

-- ============================================================================
-- AUTO SEA DETECTION
-- ============================================================================
local function detectSea()
    local pid = tonumber(game.PlaceId)
    if pid and SEA_PLACE_IDS[pid] then
        return SEA_PLACE_IDS[pid], "PlaceId"
    end
    if workspace:FindFirstChild("Port Town") or workspace:FindFirstChild("Hydra Island") or workspace:FindFirstChild("Floating Turtle") then
        return 3, "Workspace"
    end
    if workspace:FindFirstChild("Cafe") or workspace:FindFirstChild("Kingdom of Rose") or workspace:FindFirstChild("Green Zone") then
        return 2, "Workspace"
    end
    if workspace:FindFirstChild("Starter Island") or workspace:FindFirstChild("Jungle") or workspace:FindFirstChild("Marineford") then
        return 1, "Workspace"
    end
    local map = workspace:FindFirstChild("Map")
    if map then
        if map:FindFirstChild("Port Town") or map:FindFirstChild("Hydra Island") then return 3, "Map" end
        if map:FindFirstChild("Cafe") or map:FindFirstChild("Kingdom of Rose") then return 2, "Map" end
        if map:FindFirstChild("Starter Island") or map:FindFirstChild("Jungle") then return 1, "Map" end
    end
    return 1, "Default"
end

local function getPlayerLevel()
    local ok, lvl = pcall(function()
        local data = LP:FindFirstChild("Data")
        local level = data and data:FindFirstChild("Level")
        if level and level:IsA("IntValue") then return level.Value end
        return tonumber(invokeComm("getLevel")) or 1
    end)
    if ok and type(lvl) == "number" then return lvl end
    return 1
end

local currentSeaNum, seaDetectReason = detectSea()
local currentSea = SEA_DATA[currentSeaNum] or SEA_DATA[1]
local playerLevel = getPlayerLevel()

-- Auto-select best quest for current level
local bestQuest = currentSea.quests[1]
for _, q in ipairs(currentSea.quests) do
    if playerLevel >= q.level then
        bestQuest = q
    end
end

-- ============================================================================
-- STATE
-- ============================================================================
local S = {
    autoFarm = false,
    autoQuest = false,
    autoChest = false,
    fastAttack = false,
    autoHaki = false,
    autoStats = false,
    farmRange = 150,
    questKey = bestQuest.quest,
    questLevel = bestQuest.level,
    questEnemy = bestQuest.enemy,
    questLabel = bestQuest.label,
    statKey = "Melee",
    pointsToAdd = 1,
    speedVal = 16,
    jumpVal = 50,
    infJump = false,
    fly = false,
    flySpd = 80,
    noclip = false,
    espPlayers = false,
    espEnemies = false,
    espFruits = false,
    espChests = false,
    espSeaBeasts = false,
    fullbright = false,
    antiAfk = true,
    loops = {},
    conns = {},
    espCache = {},
    espT = 0,
    farmT = 0,
    chestT = 0,
    statsT = 0,
    hakiT = 0,
    questT = 0,
    savedPos = nil,
}

local function char() return LP.Character end
local function hrp() local c = char() return c and c:FindFirstChild("HumanoidRootPart") end
local function hum() local c = char() return c and c:FindFirstChildOfClass("Humanoid") end
local function addConn(c) table.insert(S.conns, c) return c end
local function setLoop(name, on, ev, fn)
    if on and not S.loops[name] and ev and fn then S.loops[name] = ev:Connect(fn)
    elseif not on and S.loops[name] then S.loops[name]:Disconnect() S.loops[name] = nil end
end

-- ============================================================================
-- FINDERS (Official Redz Paths)
-- ============================================================================
local function getEnemies()
    local list, seen = {}, {}
    local enemiesFolder = workspace:FindFirstChild("Enemies")
    if enemiesFolder then
        for _, m in ipairs(enemiesFolder:GetChildren()) do
            local h = m:FindFirstChildOfClass("Humanoid")
            local root = m:FindFirstChild("HumanoidRootPart")
            if h and root and h.Health > 0 then
                seen[m] = true
                table.insert(list, m)
            end
        end
        return list
    end
    -- fallback
    local chars = workspace:FindFirstChild("Characters")
    if chars then
        for _, m in ipairs(chars:GetChildren()) do
            if m:IsA("Model") and not Players:GetPlayerFromCharacter(m) then
                local h = m:FindFirstChildOfClass("Humanoid")
                local root = m:FindFirstChild("HumanoidRootPart")
                if h and root and h.Health > 0 then
                    seen[m] = true
                    table.insert(list, m)
                end
            end
        end
    end
    return list
end

local function getChests()
    local list = {}
    local folder = workspace:FindFirstChild("ChestModels")
    if folder then
        for _, m in ipairs(folder:GetChildren()) do
            if m:IsA("Model") then
                local part = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChildWhichIsA("BasePart")
                if part then table.insert(list, {model = m, part = part}) end
            end
        end
    end
    return list
end

local function getSeaBeasts()
    local list = {}
    local folder = workspace:FindFirstChild("SeaBeasts")
    if folder then
        for _, m in ipairs(folder:GetChildren()) do
            if m:IsA("Model") then
                local part = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChildWhichIsA("BasePart")
                if part then table.insert(list, {model = m, part = part, name = m.Name}) end
            end
        end
    end
    return list
end

local FRUIT_NAMES = {
    Rocket=true, Spin=true, Chop=true, Spring=true, Bomb=true, Smoke=true, Spike=true, Flame=true,
    Falcon=true, Ice=true, Sand=true, Dark=true, Diamond=true, Light=true, Rubber=true, Barrier=true,
    Ghost=true, Magma=true, Door=true, Quake=true, Buddha=true, Love=true, Spider=true, Sound=true,
    Phoenix=true, Portal=true, Rumble=true, Pain=true, Blizzard=true, Gravity=true, Mammoth=true,
    ["T-Rex"]=true, Dough=true, Shadow=true, Venom=true, Control=true, Spirit=true, Dragon=true,
    Leopard=true, Kitsune=true, Yeti=true, Gas=true
}

local function getFruits()
    local list, seen = {}, {}
    local fruitsFolder = workspace:FindFirstChild("Fruits")
    if fruitsFolder then
        for _, f in ipairs(fruitsFolder:GetChildren()) do
            local handle = f:FindFirstChild("Handle") or f:FindFirstChildWhichIsA("BasePart")
            if handle then
                seen[f] = true
                table.insert(list, {obj = f, part = handle, name = f.Name})
            end
        end
    end
    for _, obj in ipairs(workspace:GetChildren()) do
        if not seen[obj] and obj:IsA("Tool") and FRUIT_NAMES[obj.Name] then
            local handle = obj:FindFirstChild("Handle")
            if handle then
                seen[obj] = true
                table.insert(list, {obj = obj, part = handle, name = obj.Name})
            end
        end
    end
    return list
end

local function findNearest(list, getPart, maxDist)
    local root = hrp() if not root then return nil end
    local best, bd = nil, maxDist or math.huge
    for _, item in ipairs(list) do
        local part = getPart(item)
        if part then
            local d = (part.Position - root.Position).Magnitude
            if d < bd then bd = d best = item end
        end
    end
    return best, bd
end

-- ============================================================================
-- FARM ACTIONS
-- ============================================================================
local function equipBestWeapon()
    local c = char() if not c then return nil end
    local tool = c:FindFirstChildOfClass("Tool")
    if tool then return tool end
    local bp = LP:FindFirstChild("Backpack")
    if not bp then return nil end
    local chosen
    for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") then
            local n = t.Name
            if n:find("Sword") or n:find("Blox Fruit") or n:find("Melee") or n:find("Dark Blade") or n:find("Trident") or n:find("Cursed") or n:find("Katana") then
                chosen = t break
            end
        end
    end
    if not chosen then
        for _, t in ipairs(bp:GetChildren()) do
            if t:IsA("Tool") then chosen = t break end
        end
    end
    if chosen then
        local h = hum()
        if h then pcall(function() h:EquipTool(chosen) end) end
        return chosen
    end
    return nil
end

local function doAttack()
    local c = char() if not c then return end
    local tool = c:FindFirstChildOfClass("Tool") or equipBestWeapon()
    if tool then pcall(function() tool:Activate() end) end
    pcall(function()
        VU:CaptureController()
        VU:ClickButton1(Vector2.new(0, 0))
    end)
end

-- ============================================================================
-- ESP
-- ============================================================================
local function clearESPFor(inst)
    local items = S.espCache[inst]
    if items then
        for _, o in ipairs(items) do pcall(function() o:Destroy() end) end
        S.espCache[inst] = nil
    end
end

local function createESP(inst, text, color, adornee)
    clearESPFor(inst)
    if not adornee or not adornee.Parent then return end
    local bb = Instance.new("BillboardGui")
    bb.Name = "APEX_ESP"
    bb.Adornee = adornee
    bb.Size = UDim2.new(0, 120, 0, 30)
    bb.StudsOffset = Vector3.new(0, 3, 0)
    bb.AlwaysOnTop = true
    bb.Parent = adornee
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = color
    lbl.TextStrokeTransparency = 0.3
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 12
    lbl.TextScaled = true
    lbl.Parent = bb
    S.espCache[inst] = {bb}
end

local function espTick()
    if not (S.espPlayers or S.espEnemies or S.espFruits or S.espChests or S.espSeaBeasts) then
        for inst in pairs(S.espCache) do clearESPFor(inst) end
        return
    end
    local root = hrp()
    local myPos = root and root.Position

    if S.espPlayers then
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP and p.Character then
                local h = p.Character:FindFirstChild("HumanoidRootPart")
                if h then
                    local d = myPos and math.floor((h.Position - myPos).Magnitude) or 0
                    createESP(p, p.Name .. " [" .. d .. "m]", Color3.fromRGB(255, 80, 80), h)
                else clearESPFor(p) end
            else clearESPFor(p) end
        end
    end

    if S.espEnemies then
        for _, e in ipairs(getEnemies()) do
            local h = e:FindFirstChild("HumanoidRootPart")
            if h then
                local humObj = e:FindFirstChildOfClass("Humanoid")
                local hp = humObj and math.floor(humObj.Health) or 0
                createESP(e, e.Name .. " (" .. hp .. ")", Color3.fromRGB(255, 200, 0), h)
            end
        end
    end

    if S.espFruits then
        for _, f in ipairs(getFruits()) do
            createESP(f.obj, f.name, Color3.fromRGB(120, 255, 120), f.part)
        end
    end

    if S.espChests then
        for _, ch in ipairs(getChests()) do
            createESP(ch.model, "Chest", Color3.fromRGB(180, 200, 255), ch.part)
        end
    end

    if S.espSeaBeasts then
        for _, sb in ipairs(getSeaBeasts()) do
            createESP(sb.model, sb.name, Color3.fromRGB(0, 220, 255), sb.part)
        end
    end
end

-- ============================================================================
-- SAFE STARTUP
-- ============================================================================
task.spawn(function()
    task.wait(1)
    local h, r = hum(), hrp()
    if h then
        pcall(function()
            if h.PlatformStand then h.PlatformStand = false end
            if h.WalkSpeed == 0 then h.WalkSpeed = 16 end
            if h.UseJumpPower and h.JumpPower == 0 then h.JumpPower = 50 end
        end)
    end
    if r then
        for _, n in ipairs({"APEX_FlyVel", "APEX_FlyGyro"}) do
            local o = r:FindFirstChild(n)
            if o then pcall(function() o:Destroy() end) end
        end
    end
end)

-- ============================================================================
-- WINDOW / TABS
-- ============================================================================
local Window = Airflow:CreateWindow({
    Name = "APEX BLOX FRUITS",
    LoadingSubtitle = LP.Name .. " | " .. currentSea.name .. " | Lv " .. playerLevel,
    Icon = "anchor",
    ToggleUIKeybind = "RightShift",
    ConfigurationSaving = { Enabled = false },
    Home = { Tier = "Free", Stats = { "Players", "FPS", "Ping" }, SupportedExecutors = { "Delta", "Potassium", "Codex" } },
})

local FarmTab = Window:CreateTab({ Name = "Farm", Icon = "sprout", Desc = "Sea 1/2/3 farm + quests" })
local StatsTab = Window:CreateTab({ Name = "Stats", Icon = "bar-chart", Desc = "Auto allocate points" })
local TPTab = Window:CreateTab({ Name = "Teleport", Icon = "map-pin", Desc = "Islands, fruits, chests" })
local ESPTab = Window:CreateTab({ Name = "ESP", Icon = "eye", Desc = "Players, enemies, fruits, chests" })
local MoveTab = Window:CreateTab({ Name = "Move", Icon = "move", Desc = "Speed, fly, noclip" })
local MiscTab = Window:CreateTab({ Name = "Misc", Icon = "settings", Desc = "Haki, server, anti-afk" })

-- ============================================================================
-- FARM TAB
-- ============================================================================
local FBox1 = FarmTab:AddLeftGroupbox({ Name = "Auto Farm", Icon = "crosshair" })
local FBox2 = FarmTab:AddRightGroupbox({ Name = "Quest + Extras", Icon = "list" })

FBox2:CreateLabel({
    Text = "Sea Info",
    UpdateRate = 2,
    Update = function()
        return "Sea: " .. currentSea.name .. " (" .. seaDetectReason .. ") | Level: " .. tostring(playerLevel)
    end,
})

FBox1:CreateToggle({
    Name = "Auto Farm Enemies",
    Flag = "autofarm",
    CurrentValue = false,
    Callback = function(v)
        S.autoFarm = v
        if v then
            setLoop("autofarm", true, RunService.Heartbeat, function()
                if not S.autoFarm then return end
                if os.clock() - S.farmT < 0.06 then return end
                S.farmT = os.clock()

                local root = hrp() if not root then return end
                local list = getEnemies()
                if #list == 0 then return end

                local target = nil
                if S.autoQuest and S.questEnemy and S.questEnemy ~= "" then
                    local filtered = {}
                    for _, e in ipairs(list) do
                        if e.Name:lower():find(S.questEnemy:lower(), 1, true) then
                            table.insert(filtered, e)
                        end
                    end
                    target = findNearest(filtered, function(m) return m:FindFirstChild("HumanoidRootPart") end, S.farmRange)
                end
                if not target then
                    target = findNearest(list, function(m) return m:FindFirstChild("HumanoidRootPart") end, S.farmRange)
                end
                if target then
                    local eRoot = target:FindFirstChild("HumanoidRootPart")
                    if eRoot then
                        pcall(function()
                            root.CFrame = eRoot.CFrame * CFrame.new(0, 2.5, -4)
                        end)
                        doAttack()
                    end
                end
            end)
        else
            setLoop("autofarm", false)
        end
    end,
})

FBox1:CreateSlider({
    Name = "Farm Range",
    Range = { 30, 400 },
    Increment = 10,
    Suffix = " studs",
    CurrentValue = 150,
    Callback = function(v) S.farmRange = v end,
})

FBox1:CreateToggle({
    Name = "Fast Attack",
    Flag = "fastatk",
    CurrentValue = false,
    Callback = function(v)
        S.fastAttack = v
        if v then
            setLoop("fastatk", true, RunService.Heartbeat, function()
                if not S.fastAttack then return end
                doAttack()
            end)
        else
            setLoop("fastatk", false)
        end
    end,
})

FBox1:CreateToggle({
    Name = "Auto Haki (Buso)",
    Flag = "autohaki",
    CurrentValue = false,
    Callback = function(v)
        S.autoHaki = v
        if v then
            setLoop("autohaki", true, RunService.Heartbeat, function()
                if not S.autoHaki then return end
                if os.clock() - S.hakiT < 0.5 then return end
                S.hakiT = os.clock()
                local h = hum()
                if h and h.Health > 0 then
                    pcall(function() invokeComm("Buso") end)
                end
            end)
        else
            setLoop("autohaki", false)
        end
    end,
})

FBox2:CreateToggle({
    Name = "Auto Quest (Current Sea)",
    Flag = "autoquest",
    CurrentValue = false,
    Callback = function(v)
        S.autoQuest = v
        if v then
            setLoop("autoquest", true, RunService.Heartbeat, function()
                if not S.autoQuest then return end
                if os.clock() - S.questT < 1.5 then return end
                S.questT = os.clock()
                local cur = invokeComm("GetCurrentQuest")
                if not cur or cur == "" or cur == "nil" then
                    invokeComm("StartQuest", S.questKey, S.questLevel)
                end
            end)
        else
            setLoop("autoquest", false)
        end
    end,
})

-- Build quest options for all seas with current sea highlighted
local questOptions = {}
for seaNum = 1, 3 do
    local sd = SEA_DATA[seaNum]
    for _, q in ipairs(sd.quests) do
        table.insert(questOptions, "[Sea " .. seaNum .. "] " .. q.label)
    end
end
local defaultQuestLabel = "[Sea " .. currentSeaNum .. "] " .. bestQuest.label

FBox2:CreateDropdown({
    Name = "Quest Target",
    Options = questOptions,
    CurrentOption = { defaultQuestLabel },
    Callback = function(v)
        local chosen = type(v) == "table" and v[1] or v
        if not chosen then return end
        for seaNum = 1, 3 do
            local sd = SEA_DATA[seaNum]
            for _, q in ipairs(sd.quests) do
                local lbl = "[Sea " .. seaNum .. "] " .. q.label
                if lbl == chosen then
                    S.questKey = q.quest
                    S.questLevel = q.level
                    S.questEnemy = q.enemy
                    S.questLabel = q.label
                    return
                end
            end
        end
    end,
})

FBox2:CreateToggle({
    Name = "Auto Collect Chests",
    Flag = "autochest",
    CurrentValue = false,
    Callback = function(v)
        S.autoChest = v
        if v then
            setLoop("autochest", true, RunService.Heartbeat, function()
                if not S.autoChest then return end
                if os.clock() - S.chestT < 0.4 then return end
                S.chestT = os.clock()
                local root = hrp() if not root then return end
                local chests = getChests()
                if #chests == 0 then return end
                local nearest = findNearest(chests, function(c) return c.part end, 500)
                if nearest and nearest.part then
                    pcall(function()
                        root.CFrame = nearest.part.CFrame + Vector3.new(0, 3, 0)
                    end)
                    pcall(function()
                        if firetouchinterest then
                            firetouchinterest(root, nearest.part, 0)
                            firetouchinterest(root, nearest.part, 1)
                        end
                    end)
                    for _, d in ipairs(nearest.model:GetDescendants()) do
                        if d:IsA("ProximityPrompt") then
                            pcall(function() fireproximityprompt(d) end)
                        end
                    end
                end
            end)
        else
            setLoop("autochest", false)
        end
    end,
})

-- ============================================================================
-- STATS TAB
-- ============================================================================
local StBox = StatsTab:AddLeftGroupbox({ Name = "Auto Allocate", Icon = "bar-chart" })
StBox:CreateToggle({
    Name = "Auto Allocate Points",
    Flag = "autostats",
    CurrentValue = false,
    Callback = function(v)
        S.autoStats = v
        if v then
            setLoop("autostats", true, RunService.Heartbeat, function()
                if not S.autoStats then return end
                if os.clock() - S.statsT < 0.25 then return end
                S.statsT = os.clock()
                pcall(function() invokeComm("AddPoint", S.statKey, S.pointsToAdd) end)
            end)
        else
            setLoop("autostats", false)
        end
    end,
})
StBox:CreateDropdown({
    Name = "Stat",
    Options = { "Melee", "Defense", "Sword", "Gun", "Blox Fruit" },
    CurrentOption = { "Melee" },
    Callback = function(v) S.statKey = type(v) == "table" and v[1] or v end,
})
StBox:CreateSlider({
    Name = "Points per tick",
    Range = { 1, 10 },
    Increment = 1,
    CurrentValue = 1,
    Callback = function(v) S.pointsToAdd = v end,
})
StBox:CreateButton({
    Name = "Allocate 1 Point Now",
    Callback = function() invokeComm("AddPoint", S.statKey, 1) end,
})

-- ============================================================================
-- TELEPORT TAB
-- ============================================================================
local TP1 = TPTab:AddLeftGroupbox({ Name = "Islands (All Seas)", Icon = "map-pin" })
local TP2 = TPTab:AddRightGroupbox({ Name = "Dynamic TP", Icon = "target" })

local function tpCFrame(cf, name)
    local root = hrp()
    if root then
        root.CFrame = cf
        Window:Notify({ Title = "TP", Text = name, Type = "Info" })
    end
end

-- Build all islands list across seas, default to current sea first island
local islandOptions = {}
local defaultIslandLabel = nil
for seaNum = 1, 3 do
    local sd = SEA_DATA[seaNum]
    local names = {}
    for n in pairs(sd.islands) do table.insert(names, n) end
    table.sort(names)
    for _, n in ipairs(names) do
        local lbl = "[Sea " .. seaNum .. "] " .. n
        table.insert(islandOptions, lbl)
        if seaNum == currentSeaNum and not defaultIslandLabel then
            defaultIslandLabel = lbl
        end
    end
end

local selectedIslandLabel = defaultIslandLabel or islandOptions[1]

TP1:CreateDropdown({
    Name = "Select Island",
    Options = islandOptions,
    CurrentOption = { selectedIslandLabel },
    Callback = function(v)
        selectedIslandLabel = type(v) == "table" and v[1] or v
    end,
})

TP1:CreateButton({
    Name = "Teleport to Selected Island",
    Callback = function()
        if not selectedIslandLabel then return end
        for seaNum = 1, 3 do
            local sd = SEA_DATA[seaNum]
            for n, cf in pairs(sd.islands) do
                if ("[Sea " .. seaNum .. "] " .. n) == selectedIslandLabel then
                    tpCFrame(cf, n .. " (Sea " .. seaNum .. ")")
                    return
                end
            end
        end
    end,
})

TP2:CreateButton({
    Name = "TP to Nearest Fruit",
    Callback = function()
        local fruits = getFruits()
        if #fruits == 0 then
            Window:Notify({ Title = "Fruit", Text = "No fruit found", Type = "Warning" })
            return
        end
        local best = findNearest(fruits, function(f) return f.part end, 99999)
        if best and best.part then
            tpCFrame(best.part.CFrame + Vector3.new(0, 3, 0), best.name)
        end
    end,
})

TP2:CreateButton({
    Name = "TP to Nearest Chest",
    Callback = function()
        local chests = getChests()
        if #chests == 0 then
            Window:Notify({ Title = "Chest", Text = "No chest found", Type = "Warning" })
            return
        end
        local best = findNearest(chests, function(c) return c.part end, 99999)
        if best and best.part then
            tpCFrame(best.part.CFrame + Vector3.new(0, 3, 0), "Chest")
        end
    end,
})

TP2:CreateButton({
    Name = "TP to Nearest Sea Beast",
    Callback = function()
        local sbs = getSeaBeasts()
        if #sbs == 0 then
            Window:Notify({ Title = "Sea Beast", Text = "No sea beast found", Type = "Warning" })
            return
        end
        local best = findNearest(sbs, function(s) return s.part end, 99999)
        if best and best.part then
            tpCFrame(best.part.CFrame + Vector3.new(0, 10, 0), best.name)
        end
    end,
})

TP2:CreateButton({
    Name = "Save Current Position",
    Callback = function()
        local root = hrp()
        if root then
            S.savedPos = root.CFrame
            Window:Notify({ Title = "Saved", Text = "Position stored", Type = "Info" })
        end
    end,
})

TP2:CreateButton({
    Name = "TP to Saved",
    Callback = function()
        if S.savedPos then
            tpCFrame(S.savedPos, "Saved Position")
        else
            Window:Notify({ Title = "TP", Text = "No saved position", Type = "Warning" })
        end
    end,
})

-- ============================================================================
-- ESP TAB
-- ============================================================================
local EBox = ESPTab:AddLeftGroupbox({ Name = "ESP Targets", Icon = "eye" })
local EBox2 = ESPTab:AddRightGroupbox({ Name = "World", Icon = "sun" })

EBox:CreateToggle({ Name = "Players", Flag = "espp", CurrentValue = false, Callback = function(v) S.espPlayers = v end })
EBox:CreateToggle({ Name = "Enemies", Flag = "espe", CurrentValue = false, Callback = function(v) S.espEnemies = v end })
EBox:CreateToggle({ Name = "Fruits", Flag = "espf", CurrentValue = false, Callback = function(v) S.espFruits = v end })
EBox:CreateToggle({ Name = "Chests", Flag = "espc", CurrentValue = false, Callback = function(v) S.espChests = v end })
EBox:CreateToggle({ Name = "Sea Beasts", Flag = "espsb", CurrentValue = false, Callback = function(v) S.espSeaBeasts = v end })

EBox2:CreateToggle({
    Name = "Fullbright",
    Flag = "fb",
    CurrentValue = false,
    Callback = function(v)
        S.fullbright = v
        if v then
            pcall(function()
                Light.Ambient = Color3.new(1, 1, 1)
                Light.OutdoorAmbient = Color3.new(1, 1, 1)
                Light.Brightness = 2
            end)
        end
    end,
})

-- ============================================================================
-- MOVE TAB
-- ============================================================================
local M1 = MoveTab:AddLeftGroupbox({ Name = "Speed / Jump", Icon = "move" })
local M2 = MoveTab:AddRightGroupbox({ Name = "Fly / Noclip", Icon = "wind" })

M1:CreateSlider({
    Name = "WalkSpeed",
    Range = { 16, 250 },
    Increment = 1,
    Suffix = " studs",
    CurrentValue = 16,
    Callback = function(v)
        S.speedVal = v
        setLoop("speed", true, RunService.Heartbeat, function()
            local h = hum()
            if h then h.WalkSpeed = S.speedVal end
        end)
    end,
})

M1:CreateSlider({
    Name = "JumpPower",
    Range = { 50, 500 },
    Increment = 1,
    Suffix = " studs",
    CurrentValue = 50,
    Callback = function(v)
        S.jumpVal = v
        setLoop("jump", true, RunService.Heartbeat, function()
            local h = hum()
            if h then h.UseJumpPower = true h.JumpPower = S.jumpVal end
        end)
    end,
})

M1:CreateToggle({
    Name = "Infinite Jump",
    Flag = "infjump",
    CurrentValue = false,
    Callback = function(v) S.infJump = v end,
})

M2:CreateToggle({
    Name = "Noclip",
    Flag = "noclip",
    CurrentValue = false,
    Callback = function(v)
        S.noclip = v
        setLoop("noclip", v, RunService.Stepped, function()
            local c = char() if not c then return end
            for _, p in ipairs(c:GetDescendants()) do
                if p:IsA("BasePart") and p.CanCollide then
                    pcall(function() p.CanCollide = false end)
                end
            end
        end)
    end,
})

M2:CreateToggle({
    Name = "Fly",
    Flag = "fly",
    CurrentValue = false,
    Callback = function(v)
        S.fly = v
        if not v then
            setLoop("fly", false)
            local r = hrp()
            if r then
                for _, n in ipairs({"APEX_FlyVel", "APEX_FlyGyro"}) do
                    local o = r:FindFirstChild(n)
                    if o then pcall(function() o:Destroy() end) end
                end
            end
            local h = hum() if h then pcall(function() h.PlatformStand = false end) end
            return
        end
        setLoop("fly", true, RunService.Heartbeat, function()
            if not S.fly then return end
            local r = hrp() if not r then return end
            local h = hum() if not h then return end
            local cam = workspace.CurrentCamera
            local bv = r:FindFirstChild("APEX_FlyVel")
            local bg = r:FindFirstChild("APEX_FlyGyro")
            if not bv or not bg then
                bv = Instance.new("BodyVelocity")
                bv.Name = "APEX_FlyVel"
                bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
                bv.Parent = r
                bg = Instance.new("BodyGyro")
                bg.Name = "APEX_FlyGyro"
                bg.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
                bg.P = 1e4
                bg.Parent = r
            end
            local dir = Vector3.zero
            if UIS:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
            if UIS:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
            if UIS:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
            if UIS:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
            local vert = 0
            if UIS:IsKeyDown(Enum.KeyCode.Space) then vert += 1 end
            if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then vert -= 1 end
            if dir.Magnitude > 0 then dir = dir.Unit end
            bv.Velocity = dir * S.flySpd + Vector3.new(0, vert * S.flySpd, 0)
            bg.CFrame = cam.CFrame
            h.PlatformStand = true
        end)
    end,
})

M2:CreateSlider({
    Name = "Fly Speed",
    Range = { 20, 300 },
    Increment = 5,
    Suffix = " studs",
    CurrentValue = 80,
    Callback = function(v) S.flySpd = v end,
})

-- ============================================================================
-- MISC TAB
-- ============================================================================
local Misc1 = MiscTab:AddLeftGroupbox({ Name = "Server", Icon = "globe" })
Misc1:CreateToggle({
    Name = "Anti-AFK",
    Flag = "antiafk",
    CurrentValue = true,
    Callback = function(v) S.antiAfk = v end,
})
Misc1:CreateButton({
    Name = "Rejoin Server",
    Callback = function() pcall(function() TS:Teleport(game.PlaceId, LP) end) end,
})
Misc1:CreateButton({
    Name = "Unload Script",
    Callback = function()
        if _G.ApexBF_Cleanup then pcall(_G.ApexBF_Cleanup) end
    end,
})

-- ============================================================================
-- EVENTS + LOOPS
-- ============================================================================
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

addConn(LP.CharacterAdded:Connect(function()
    task.wait(0.5)
    if S.noclip then
        setLoop("noclip", true, RunService.Stepped, function()
            local c = char() if not c then return end
            for _, p in ipairs(c:GetDescendants()) do
                if p:IsA("BasePart") and p.CanCollide then
                    pcall(function() p.CanCollide = false end)
                end
            end
        end)
    end
end))

setLoop("espLoop", true, RunService.Heartbeat, function()
    if os.clock() - S.espT < 0.5 then return end
    S.espT = os.clock()
    pcall(espTick)
end)

-- ============================================================================
-- CLEANUP
-- ============================================================================
_G.ApexBF_Cleanup = function()
    S.autoFarm = false S.autoQuest = false S.autoChest = false
    S.fastAttack = false S.autoHaki = false S.autoStats = false
    S.fly = false S.noclip = false S.infJump = false
    S.espPlayers = false S.espEnemies = false S.espFruits = false S.espChests = false S.espSeaBeasts = false

    for _, c in pairs(S.loops) do pcall(function() c:Disconnect() end) end
    for _, c in ipairs(S.conns) do pcall(function() c:Disconnect() end) end
    table.clear(S.loops) table.clear(S.conns)

    for inst in pairs(S.espCache) do clearESPFor(inst) end

    local r = hrp()
    if r then
        for _, n in ipairs({"APEX_FlyVel", "APEX_FlyGyro"}) do
            local o = r:FindFirstChild(n)
            if o then pcall(function() o:Destroy() end) end
        end
    end
    local h = hum()
    if h then
        pcall(function()
            h.WalkSpeed = 16 h.UseJumpPower = true h.JumpPower = 50 h.PlatformStand = false
        end)
    end
    pcall(function() Light.Ambient = Color3.fromRGB(137, 137, 137) end)
    if Window and Window.Destroy then pcall(function() Window:Destroy() end) end
    _G.ApexBF_Cleanup = nil
end

-- Notify user about auto-detected sea and quest
Window:Notify({
    Title = "Sea Detected",
    Text = currentSea.name .. " (" .. seaDetectReason .. ") | Lv " .. tostring(playerLevel) .. " | Quest: " .. bestQuest.label,
    Type = "Info",
})
Window:Notify({
    Title = "APEX BLOX FRUITS v2",
    Text = "Loaded - " .. LP.Name,
    Type = "Info",
})