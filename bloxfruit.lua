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

local Remotes = RS:FindFirstChild("Remotes")
local CommF_ = Remotes and Remotes:FindFirstChild("CommF_")
local CommE = Remotes and Remotes:FindFirstChild("CommE")

local function invokeComm(...)
    if not CommF_ then return nil end
    local args = {...}
    local ok, res = pcall(function()
        return CommF_:InvokeServer(unpack(args))
    end)
    if ok then return res end
    return nil
end

local function fireCommE(...)
    if not CommE then return end
    local args = {...}
    pcall(function()
        CommE:FireServer(unpack(args))
    end)
end

local function char() return LP.Character end
local function hrp() local c = char() return c and c:FindFirstChild("HumanoidRootPart") end
local function hum() local c = char() return c and c:FindFirstChildOfClass("Humanoid") end

local SEA_PLACE_IDS = {
    [2753915549] = 1,
    [4442272183] = 2,
    [7441598531] = 3,
}

local QUESTS = {
    [1] = {
        {label = "Bandit Lv 1", quest = "BanditQuest1", level = 1, enemy = "Bandit", posName = "BanditQuest1"},
        {label = "Monkey Lv 5", quest = "JungleQuest", level = 5, enemy = "Monkey", posName = "JungleQuest"},
        {label = "Pirate Lv 10", quest = "JungleQuest", level = 10, enemy = "Pirate", posName = "JungleQuest"},
        {label = "Brute Lv 15", quest = "JungleQuest", level = 15, enemy = "Brute", posName = "JungleQuest"},
        {label = "Desert Bandit Lv 20", quest = "DesertQuest", level = 20, enemy = "Desert Bandit", posName = "DesertQuest"},
        {label = "Desert Officer Lv 30", quest = "DesertQuest", level = 30, enemy = "Desert Officer", posName = "DesertQuest"},
        {label = "Snow Bandit Lv 40", quest = "SnowQuest", level = 40, enemy = "Snow Bandit", posName = "SnowQuest"},
        {label = "Snowman Lv 50", quest = "SnowQuest", level = 50, enemy = "Snowman", posName = "SnowQuest"},
        {label = "Marine Lv 60", quest = "MarineQuest2", level = 60, enemy = "Marine", posName = "MarineQuest2"},
        {label = "Sky Bandit Lv 75", quest = "SkyQuest", level = 75, enemy = "Sky Bandit", posName = "SkyQuest"},
        {label = "Prisoner Lv 100", quest = "PrisonerQuest", level = 100, enemy = "Prisoner", posName = "PrisonerQuest"},
        {label = "Dangerous Prisoner Lv 110", quest = "PrisonerQuest", level = 110, enemy = "Dangerous Prisoner", posName = "PrisonerQuest"},
        {label = "Toga Warrior Lv 120", quest = "ColosseumQuest", level = 120, enemy = "Toga Warrior", posName = "ColosseumQuest"},
        {label = "Gladiator Lv 130", quest = "ColosseumQuest", level = 130, enemy = "Gladiator", posName = "ColosseumQuest"},
        {label = "Military Soldier Lv 140", quest = "MagmaQuest", level = 140, enemy = "Military Soldier", posName = "MagmaQuest"},
        {label = "Military Spy Lv 150", quest = "MagmaQuest", level = 150, enemy = "Military Spy", posName = "MagmaQuest"},
        {label = "Fishman Warrior Lv 160", quest = "FishmanQuest", level = 160, enemy = "Fishman Warrior", posName = "FishmanQuest"},
        {label = "Fishman Commando Lv 170", quest = "FishmanQuest", level = 170, enemy = "Fishman Commando", posName = "FishmanQuest"},
        {label = "Gods Guard Lv 180", quest = "GodsQuest", level = 180, enemy = "God's Guard", posName = "GodsQuest"},
        {label = "Shanda Lv 190", quest = "SkyExp1Quest", level = 190, enemy = "Shanda", posName = "SkyExp1Quest"},
        {label = "Royal Squad Lv 210", quest = "SkyExp2Quest", level = 210, enemy = "Royal Squad", posName = "SkyExp2Quest"},
        {label = "Royal Guard Lv 220", quest = "SkyExp2Quest", level = 220, enemy = "Royal Guard", posName = "SkyExp2Quest"},
        {label = "Fighter Lv 230", quest = "FountainQuest", level = 230, enemy = "Fighter", posName = "FountainQuest"},
        {label = "Thunder God Lv 250", quest = "FountainQuest", level = 250, enemy = "Thunder God", posName = "FountainQuest"},
        {label = "Cyborg Lv 260", quest = "FountainQuest", level = 260, enemy = "Cyborg", posName = "FountainQuest"},
    },
    [2] = {
        {label = "Raider Lv 1", quest = "Area1Quest", level = 1, enemy = "Raider", posName = "Area1Quest"},
        {label = "Mercenary Lv 15", quest = "Area1Quest", level = 15, enemy = "Mercenary", posName = "Area1Quest"},
        {label = "Raider Lv 30", quest = "Area2Quest", level = 30, enemy = "Raider", posName = "Area2Quest"},
        {label = "Mercenary Lv 40", quest = "Area2Quest", level = 40, enemy = "Mercenary", posName = "Area2Quest"},
        {label = "Raider Lv 45", quest = "Area3Quest", level = 45, enemy = "Raider", posName = "Area3Quest"},
        {label = "Mercenary Lv 60", quest = "Area3Quest", level = 60, enemy = "Mercenary", posName = "Area3Quest"},
        {label = "Raider Lv 75", quest = "Area4Quest", level = 75, enemy = "Raider", posName = "Area4Quest"},
        {label = "Mercenary Lv 90", quest = "Area4Quest", level = 90, enemy = "Mercenary", posName = "Area4Quest"},
        {label = "Raider Lv 105", quest = "Area5Quest", level = 105, enemy = "Raider", posName = "Area5Quest"},
        {label = "Mercenary Lv 120", quest = "Area5Quest", level = 120, enemy = "Mercenary", posName = "Area5Quest"},
        {label = "Raider Lv 135", quest = "Area6Quest", level = 135, enemy = "Raider", posName = "Area6Quest"},
        {label = "Mercenary Lv 150", quest = "Area6Quest", level = 150, enemy = "Mercenary", posName = "Area6Quest"},
    },
    [3] = {
        {label = "Pirate Lv 1500", quest = "PortTownQuest", level = 1500, enemy = "Pirate", posName = "PortTownQuest"},
        {label = "Soldier Lv 1625", quest = "PortTownQuest", level = 1625, enemy = "Soldier", posName = "PortTownQuest"},
        {label = "Raider Lv 1650", quest = "PortTownQuest", level = 1650, enemy = "Raider", posName = "PortTownQuest"},
        {label = "Mercenary Lv 1675", quest = "PortTownQuest", level = 1675, enemy = "Mercenary", posName = "PortTownQuest"},
        {label = "Jungle Pirate Lv 1725", quest = "DockQuest", level = 1725, enemy = "Jungle Pirate", posName = "DockQuest"},
        {label = "Fishman Raider Lv 1750", quest = "DockQuest", level = 1750, enemy = "Fishman Raider", posName = "DockQuest"},
        {label = "Forest Pirate Lv 1775", quest = "MansionQuest", level = 1775, enemy = "Forest Pirate", posName = "MansionQuest"},
        {label = "Mythological Pirate Lv 1800", quest = "MansionQuest", level = 1800, enemy = "Mythological Pirate", posName = "MansionQuest"},
        {label = "Jungle Pirate Lv 1850", quest = "CastleQuest", level = 1850, enemy = "Jungle Pirate", posName = "CastleQuest"},
        {label = "Musketeer Pirate Lv 1875", quest = "CastleQuest", level = 1875, enemy = "Musketeer Pirate", posName = "CastleQuest"},
        {label = "Reborn Skeleton Lv 1900", quest = "HauntedQuest1", level = 1900, enemy = "Reborn Skeleton", posName = "HauntedQuest1"},
        {label = "Living Zombie Lv 1925", quest = "HauntedQuest1", level = 1925, enemy = "Living Zombie", posName = "HauntedQuest1"},
        {label = "Demonic Soul Lv 1950", quest = "HauntedQuest2", level = 1950, enemy = "Demonic Soul", posName = "HauntedQuest2"},
        {label = "Posessed Mummy Lv 1975", quest = "HauntedQuest2", level = 1975, enemy = "Posessed Mummy", posName = "HauntedQuest2"},
        {label = "Peanut Scout Lv 2000", quest = "NutQuest", level = 2000, enemy = "Peanut Scout", posName = "NutQuest"},
        {label = "Peanut President Lv 2025", quest = "NutQuest", level = 2025, enemy = "Peanut President", posName = "NutQuest"},
        {label = "Ice Cream Chef Lv 2050", quest = "IceCreamQuest", level = 2050, enemy = "Ice Cream Chef", posName = "IceCreamQuest"},
        {label = "Star Diamond Lv 2075", quest = "IceCreamQuest", level = 2075, enemy = "Star Diamond", posName = "IceCreamQuest"},
    },
}

local ISLANDS = {
    [1] = {
        ["Starter Island"] = CFrame.new(1053, 16, 1518),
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
    [2] = {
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
    [3] = {
        ["Port Town"] = CFrame.new(-100, 20, -200),
        ["Hydra Island"] = CFrame.new(100, 20, 2000),
        ["Great Tree"] = CFrame.new(100, 100, 2000),
        ["Castle on the Sea"] = CFrame.new(100, 20, 3000),
        ["Haunted Castle"] = CFrame.new(100, 20, 4000),
        ["Sea of Treats"] = CFrame.new(100, 20, 5000),
        ["Tiki Outpost"] = CFrame.new(100, 20, 6000),
        ["Floating Turtle"] = CFrame.new(100, 20, 7000),
    },
}

local BOSSES = {
    [1] = {
        {"Gorilla King", CFrame.new(-1250, 25, -250)},
        {"Tiki", CFrame.new(-1450, 45, 80)},
        {"Bao", CFrame.new(-1500, 45, 120)},
        {"Cyborg", CFrame.new(5200, 20, 4200)},
    },
    [2] = {
        {"Diamond", CFrame.new(-100, 20, -200)},
        {"Jeremy", CFrame.new(100, 20, 200)},
        {"Fajita", CFrame.new(100, 20, -200)},
        {"Don Swan", CFrame.new(100, 20, 500)},
        {"Smoker", CFrame.new(100, 20, 1000)},
        {"Rayleigh", CFrame.new(100, 20, 2000)},
    },
    [3] = {
        {"Stone", CFrame.new(-100, 20, -200)},
        {"Hydra Leader", CFrame.new(100, 20, 2000)},
        {"Kilo Admiral", CFrame.new(100, 20, 3000)},
        {"Captain Elephant", CFrame.new(100, 20, 4000)},
        {"Beautiful Pirate", CFrame.new(100, 20, 5000)},
        {"Long Ma", CFrame.new(100, 20, 6000)},
        {"Soul Reaper", CFrame.new(100, 20, 7000)},
    },
}

local function detectSea()
    local pid = tonumber(game.PlaceId)
    if pid and SEA_PLACE_IDS[pid] then return SEA_PLACE_IDS[pid], "PlaceId" end
    if workspace:FindFirstChild("Port Town") or workspace:FindFirstChild("Hydra Island") or workspace:FindFirstChild("Floating Turtle") then return 3, "Workspace" end
    if workspace:FindFirstChild("Cafe") or workspace:FindFirstChild("Kingdom of Rose") or workspace:FindFirstChild("Green Zone") then return 2, "Workspace" end
    if workspace:FindFirstChild("Starter Island") or workspace:FindFirstChild("Jungle") or workspace:FindFirstChild("Marineford") then return 1, "Workspace" end
    return 1, "Default"
end

local function getLevel()
    local ok, lvl = pcall(function()
        local data = LP:FindFirstChild("Data")
        local level = data and data:FindFirstChild("Level")
        if level and level:IsA("IntValue") then return level.Value end
        return tonumber(invokeComm("getLevel")) or 1
    end)
    if ok and type(lvl) == "number" then return lvl end
    return 1
end

local seaNum, seaReason = detectSea()
local seaName = "Sea " .. tostring(seaNum)
local level = getLevel()
local seaQuests = QUESTS[seaNum] or QUESTS[1]

local bestQ = seaQuests[1]
for _, q in ipairs(seaQuests) do
    if level >= q.level then bestQ = q end
end

local S = {
    autoFarm = false,
    autoQuest = false,
    autoBoss = false,
    bringMobs = false,
    autoChest = false,
    fastAttack = false,
    autoBuso = false,
    autoSkills = false,
    skillMode = "All",
    autoStats = false,
    statKey = "Melee",
    points = 1,
    farmRange = 200,
    questKey = bestQ.quest,
    questLevel = bestQ.level,
    questEnemy = bestQ.enemy,
    questPosName = bestQ.posName,
    questLabel = bestQ.label,
    speed = 16,
    jump = 50,
    infJump = false,
    fly = false,
    flySpd = 80,
    noclip = false,
    espPlayers = false,
    espEnemies = false,
    espBosses = false,
    espFruits = false,
    espChests = false,
    espSeaBeasts = false,
    fullbright = false,
    antiAfk = true,
    savedPos = nil,
    loops = {},
    conns = {},
    espCache = {},
    espT = 0,
    farmT = 0,
    questT = 0,
    bossT = 0,
    chestT = 0,
    statsT = 0,
    hakiT = 0,
    skillT = 0,
}

local function addConn(c) table.insert(S.conns, c) return c end
local function setLoop(name, on, ev, fn)
    if on and not S.loops[name] and ev and fn then S.loops[name] = ev:Connect(fn)
    elseif not on and S.loops[name] then S.loops[name]:Disconnect() S.loops[name] = nil end
end

local function getEnemies()
    local list = {}
    local folder = workspace:FindFirstChild("Enemies")
    if folder then
        for _, m in ipairs(folder:GetChildren()) do
            local h = m:FindFirstChildOfClass("Humanoid")
            local root = m:FindFirstChild("HumanoidRootPart")
            if h and root and h.Health > 0 then
                table.insert(list, m)
            end
        end
    end
    return list
end

local function getBosses()
    local list = {}
    local folder = workspace:FindFirstChild("Bosses") or workspace:FindFirstChild("Enemies")
    if folder then
        for _, m in ipairs(folder:GetChildren()) do
            local h = m:FindFirstChildOfClass("Humanoid")
            local root = m:FindFirstChild("HumanoidRootPart")
            if h and root and h.Health > 0 and (m.Name:lower():find("boss") or m:GetAttribute("Boss") or m:FindFirstChild("Boss") or h.MaxHealth > 1500) then
                table.insert(list, m)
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
            local part = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChildWhichIsA("BasePart")
            if part then table.insert(list, {model = m, part = part}) end
        end
    end
    return list
end

local function getSeaBeasts()
    local list = {}
    local folder = workspace:FindFirstChild("SeaBeasts")
    if folder then
        for _, m in ipairs(folder:GetChildren()) do
            local part = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChildWhichIsA("BasePart")
            if part then table.insert(list, {model = m, part = part, name = m.Name}) end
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
    local folder = workspace:FindFirstChild("Fruits")
    if folder then
        for _, f in ipairs(folder:GetChildren()) do
            local h = f:FindFirstChild("Handle") or f:FindFirstChildWhichIsA("BasePart")
            if h then
                seen[f] = true
                table.insert(list, {obj = f, part = h, name = f.Name})
            end
        end
    end
    for _, obj in ipairs(workspace:GetChildren()) do
        if not seen[obj] and obj:IsA("Tool") and FRUIT_NAMES[obj.Name] then
            local h = obj:FindFirstChild("Handle")
            if h then
                seen[obj] = true
                table.insert(list, {obj = obj, part = h, name = obj.Name})
            end
        end
    end
    return list
end

local function nearestFrom(list, getPart, maxDist)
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

local function equipBest()
    local c = char() if not c then return nil end
    local tool = c:FindFirstChildOfClass("Tool")
    if tool then return tool end
    local bp = LP:FindFirstChild("Backpack")
    if not bp then return nil end
    local chosen
    for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") then
            local n = t.Name
            if n:find("Sword") or n:find("Blox Fruit") or n:find("Melee") or n:find("Dark Blade") or n:find("Trident") or n:find("Cursed") or n:find("Katana") or n:find("Buddy") then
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
    local tool = c:FindFirstChildOfClass("Tool") or equipBest()
    if tool then pcall(function() tool:Activate() end) end
    pcall(function()
        VU:CaptureController()
        VU:ClickButton1(Vector2.new(0, 0))
    end)
end

local function doSkills()
    local mode = S.skillMode
    local function key(kc)
        pcall(function()
            VU:CaptureController()
            VU:ClickButton1(Vector2.new(0, 0))
            keypress(kc)
            task.wait(0.05)
            keyrelease(kc)
        end)
    end
    if mode == "All" or mode == "Z" then key(Enum.KeyCode.Z) end
    if mode == "All" or mode == "X" then key(Enum.KeyCode.X) end
    if mode == "All" or mode == "C" then key(Enum.KeyCode.C) end
    if mode == "All" or mode == "V" then key(Enum.KeyCode.V) end
    if mode == "All" or mode == "F" then key(Enum.KeyCode.F) end
end

local function getQuestPos()
    local wo = workspace:FindFirstChild("_WorldOrigin")
    local locs = wo and wo:FindFirstChild("Locations")
    if locs then
        return locs:FindFirstChild(S.questPosName) or locs:FindFirstChild(S.questEnemy)
    end
    return nil
end

local function clearESP(inst)
    local items = S.espCache[inst]
    if items then
        for _, o in ipairs(items) do pcall(function() o:Destroy() end) end
        S.espCache[inst] = nil
    end
end

local function drawESP(inst, text, color, adornee)
    clearESP(inst)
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

local function espLoop()
    if not (S.espPlayers or S.espEnemies or S.espBosses or S.espFruits or S.espChests or S.espSeaBeasts) then
        for inst in pairs(S.espCache) do clearESP(inst) end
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
                    drawESP(p, p.Name .. " [" .. d .. "m]", Color3.fromRGB(255, 80, 80), h)
                else clearESP(p) end
            else clearESP(p) end
        end
    end
    if S.espEnemies then
        for _, e in ipairs(getEnemies()) do
            local h = e:FindFirstChild("HumanoidRootPart")
            if h then
                local hu = e:FindFirstChildOfClass("Humanoid")
                local hp = hu and math.floor(hu.Health) or 0
                drawESP(e, e.Name .. " (" .. hp .. ")", Color3.fromRGB(255, 200, 0), h)
            end
        end
    end
    if S.espBosses then
        for _, b in ipairs(getBosses()) do
            local h = b:FindFirstChild("HumanoidRootPart")
            if h then
                local hu = b:FindFirstChildOfClass("Humanoid")
                local hp = hu and math.floor(hu.Health) or 0
                drawESP(b, "BOSS " .. b.Name .. " (" .. hp .. ")", Color3.fromRGB(255, 50, 200), h)
            end
        end
    end
    if S.espFruits then
        for _, f in ipairs(getFruits()) do
            drawESP(f.obj, f.name, Color3.fromRGB(120, 255, 120), f.part)
        end
    end
    if S.espChests then
        for _, ch in ipairs(getChests()) do
            drawESP(ch.model, "Chest", Color3.fromRGB(180, 200, 255), ch.part)
        end
    end
    if S.espSeaBeasts then
        for _, sb in ipairs(getSeaBeasts()) do
            drawESP(sb.model, sb.name, Color3.fromRGB(0, 220, 255), sb.part)
        end
    end
end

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

local Window = Airflow:CreateWindow({
    Name = "APEX BLOX FRUITS",
    LoadingSubtitle = LP.Name .. " | " .. seaName .. " | Lv " .. tostring(level),
    Icon = "anchor",
    ToggleUIKeybind = "RightShift",
    ConfigurationSaving = { Enabled = false },
    Home = { Tier = "Free", Stats = { "Players", "FPS", "Ping" }, SupportedExecutors = { "Delta", "Potassium", "Codex" } },
})

local FarmTab = Window:CreateTab({ Name = "Farm", Icon = "sprout", Desc = "Auto Farm, Quest, Boss, Chest" })
local CombatTab = Window:CreateTab({ Name = "Combat", Icon = "sword", Desc = "Skills, Fast Attack, Buso, Bring" })
local StatsTab = Window:CreateTab({ Name = "Stats", Icon = "bar-chart", Desc = "Auto Allocate" })
local TPTab = Window:CreateTab({ Name = "Teleport", Icon = "map-pin", Desc = "Islands, Bosses, Fruits, Chests" })
local ESPTab = Window:CreateTab({ Name = "ESP", Icon = "eye", Desc = "Players, Enemies, Bosses, Fruits" })
local MoveTab = Window:CreateTab({ Name = "Move", Icon = "move", Desc = "Speed, Jump, Fly, Noclip" })
local MiscTab = Window:CreateTab({ Name = "Misc", Icon = "settings", Desc = "Fullbright, Anti-AFK, Rejoin" })

local FarmL = FarmTab:AddLeftGroupbox({ Name = "Auto Farm", Icon = "crosshair" })
local FarmR = FarmTab:AddRightGroupbox({ Name = "Quest + Chest", Icon = "list" })

FarmR:CreateLabel({
    Text = "Sea",
    UpdateRate = 2,
    Update = function()
        return seaName .. " (" .. seaReason .. ") | Lv " .. tostring(level)
    end,
})

FarmL:CreateToggle({
    Name = "Auto Farm",
    Flag = "autofarm",
    CurrentValue = false,
    Callback = function(v)
        S.autoFarm = v
        if v then
            setLoop("autofarm", true, RunService.Heartbeat, function()
                if not S.autoFarm then return end
                if os.clock() - S.farmT < 0.08 then return end
                S.farmT = os.clock()
                local root = hrp() if not root then return end
                local list = getEnemies()
                local target = nil
                if S.autoQuest and S.questEnemy and S.questEnemy ~= "" then
                    local filtered = {}
                    for _, e in ipairs(list) do
                        if e.Name:lower():find(S.questEnemy:lower(), 1, true) then
                            table.insert(filtered, e)
                        end
                    end
                    target = nearestFrom(filtered, function(m) return m:FindFirstChild("HumanoidRootPart") end, S.farmRange)
                end
                if not target then
                    target = nearestFrom(list, function(m) return m:FindFirstChild("HumanoidRootPart") end, S.farmRange)
                end
                if target then
                    local eRoot = target:FindFirstChild("HumanoidRootPart")
                    if eRoot then
                        pcall(function()
                            root.CFrame = eRoot.CFrame * CFrame.new(0, 30, 0)
                        end)
                        if not char():FindFirstChild("HasBuso") then
                            pcall(function() invokeComm("Buso") end)
                        end
                        doAttack()
                    end
                elseif S.autoQuest then
                    local qPos = getQuestPos()
                    if qPos and (qPos.Position - root.Position).Magnitude > 20 then
                        pcall(function() root.CFrame = qPos.CFrame end)
                    end
                end
            end)
        else
            setLoop("autofarm", false)
        end
    end,
})

FarmL:CreateSlider({
    Name = "Farm Range",
    Range = { 30, 400 },
    Increment = 10,
    Suffix = " studs",
    CurrentValue = 200,
    Callback = function(v) S.farmRange = v end,
})

FarmR:CreateToggle({
    Name = "Auto Quest",
    Flag = "autoquest",
    CurrentValue = false,
    Callback = function(v)
        S.autoQuest = v
        if v then
            setLoop("autoquest", true, RunService.Heartbeat, function()
                if not S.autoQuest then return end
                if os.clock() - S.questT < 2 then return end
                S.questT = os.clock()
                local pg = LP:FindFirstChild("PlayerGui")
                local main = pg and pg:FindFirstChild("Main")
                local qUI = main and main:FindFirstChild("Quest")
                if not (qUI and qUI.Visible) then
                    local root = hrp()
                    local qPos = getQuestPos()
                    if root and qPos then
                        if (qPos.Position - root.Position).Magnitude <= 5 then
                            invokeComm("StartQuest", S.questKey, S.questLevel)
                        else
                            pcall(function() root.CFrame = qPos.CFrame end)
                        end
                    end
                end
            end)
        else
            setLoop("autoquest", false)
        end
    end,
})

local qOptions = {}
for s = 1, 3 do
    for _, q in ipairs(QUESTS[s]) do
        table.insert(qOptions, "[Sea " .. s .. "] " .. q.label)
    end
end
local defaultQLabel = "[Sea " .. seaNum .. "] " .. bestQ.label

FarmR:CreateDropdown({
    Name = "Quest Target",
    Options = qOptions,
    CurrentOption = { defaultQLabel },
    Callback = function(v)
        local chosen = type(v) == "table" and v[1] or v
        if not chosen then return end
        for s = 1, 3 do
            for _, q in ipairs(QUESTS[s]) do
                if ("[Sea " .. s .. "] " .. q.label) == chosen then
                    S.questKey = q.quest
                    S.questLevel = q.level
                    S.questEnemy = q.enemy
                    S.questPosName = q.posName
                    S.questLabel = q.label
                    return
                end
            end
        end
    end,
})

FarmR:CreateToggle({
    Name = "Auto Boss",
    Flag = "autoboss",
    CurrentValue = false,
    Callback = function(v)
        S.autoBoss = v
        if v then
            setLoop("autoboss", true, RunService.Heartbeat, function()
                if not S.autoBoss then return end
                if os.clock() - S.bossT < 0.15 then return end
                S.bossT = os.clock()
                local root = hrp() if not root then return end
                local list = getBosses()
                if #list == 0 then return end
                local target = nearestFrom(list, function(m) return m:FindFirstChild("HumanoidRootPart") end, 1500)
                if target then
                    local br = target:FindFirstChild("HumanoidRootPart")
                    if br then
                        pcall(function() root.CFrame = br.CFrame * CFrame.new(0, 30, 0) end)
                        if not char():FindFirstChild("HasBuso") then pcall(function() invokeComm("Buso") end) end
                        doAttack()
                    end
                end
            end)
        else
            setLoop("autoboss", false)
        end
    end,
})

FarmR:CreateToggle({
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
                local nearest = nearestFrom(chests, function(c) return c.part end, 600)
                if nearest and nearest.part then
                    pcall(function() root.CFrame = nearest.part.CFrame + Vector3.new(0, 3, 0) end)
                    pcall(function()
                        if firetouchinterest then
                            firetouchinterest(root, nearest.part, 0)
                            firetouchinterest(root, nearest.part, 1)
                        end
                    end)
                    for _, d in ipairs(nearest.model:GetDescendants()) do
                        if d:IsA("ProximityPrompt") then pcall(function() fireproximityprompt(d) end) end
                    end
                end
            end)
        else
            setLoop("autochest", false)
        end
    end,
})

local CombL = CombatTab:AddLeftGroupbox({ Name = "Attack", Icon = "zap" })
local CombR = CombatTab:AddRightGroupbox({ Name = "Skills + Bring", Icon = "sword" })

CombL:CreateToggle({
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

CombL:CreateToggle({
    Name = "Auto Buso Haki",
    Flag = "autobuso",
    CurrentValue = false,
    Callback = function(v)
        S.autoBuso = v
        if v then
            setLoop("autobuso", true, RunService.Heartbeat, function()
                if not S.autoBuso then return end
                if os.clock() - S.hakiT < 0.5 then return end
                S.hakiT = os.clock()
                local h = hum()
                if h and h.Health > 0 then pcall(function() invokeComm("Buso") end) end
            end)
        else
            setLoop("autobuso", false)
        end
    end,
})

CombL:CreateToggle({
    Name = "Auto Skills",
    Flag = "autoskills",
    CurrentValue = false,
    Callback = function(v)
        S.autoSkills = v
        if v then
            setLoop("autoskills", true, RunService.Heartbeat, function()
                if not S.autoSkills then return end
                if os.clock() - S.skillT < 0.12 then return end
                S.skillT = os.clock()
                doSkills()
            end)
        else
            setLoop("autoskills", false)
        end
    end,
})

CombR:CreateDropdown({
    Name = "Skill Mode",
    Options = { "All", "Z", "X", "C", "V", "F" },
    CurrentOption = { "All" },
    Callback = function(v) S.skillMode = type(v) == "table" and v[1] or v end,
})

CombR:CreateToggle({
    Name = "Bring Mobs",
    Flag = "bringmobs",
    CurrentValue = false,
    Callback = function(v)
        S.bringMobs = v
        if v then
            setLoop("bringmobs", true, RunService.Heartbeat, function()
                if not S.bringMobs then return end
                local root = hrp() if not root then return end
                local list = getEnemies()
                local target = nearestFrom(list, function(m) return m:FindFirstChild("HumanoidRootPart") end, 500)
                if target then
                    local er = target:FindFirstChild("HumanoidRootPart")
                    if er then pcall(function() er.CFrame = root.CFrame * CFrame.new(0, 2, -5) end) end
                end
            end)
        else
            setLoop("bringmobs", false)
        end
    end,
})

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
                pcall(function() invokeComm("AddPoint", S.statKey, S.points) end)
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
    Name = "Points Per Tick",
    Range = { 1, 10 },
    Increment = 1,
    CurrentValue = 1,
    Callback = function(v) S.points = v end,
})

StBox:CreateButton({
    Name = "Allocate 1 Point",
    Callback = function() invokeComm("AddPoint", S.statKey, 1) end,
})

local TPL = TPTab:AddLeftGroupbox({ Name = "Islands", Icon = "map-pin" })
local TPR = TPTab:AddRightGroupbox({ Name = "Bosses + Dynamic", Icon = "target" })

local function doTP(cf, label)
    local root = hrp()
    if root then
        root.CFrame = cf
        Window:Notify({ Title = "Teleport", Text = label, Type = "Info" })
    end
end

local islandOptions = {}
local defIsland = nil
for s = 1, 3 do
    local names = {}
    for n in pairs(ISLANDS[s]) do table.insert(names, n) end
    table.sort(names)
    for _, n in ipairs(names) do
        local lbl = "[Sea " .. s .. "] " .. n
        table.insert(islandOptions, lbl)
        if s == seaNum and not defIsland then defIsland = lbl end
    end
end
local selIsland = defIsland or islandOptions[1]

TPL:CreateDropdown({
    Name = "Select Island",
    Options = islandOptions,
    CurrentOption = { selIsland },
    Callback = function(v) selIsland = type(v) == "table" and v[1] or v end,
})

TPL:CreateButton({
    Name = "Teleport to Island",
    Callback = function()
        for s = 1, 3 do
            for n, cf in pairs(ISLANDS[s]) do
                if ("[Sea " .. s .. "] " .. n) == selIsland then
                    doTP(cf, n .. " Sea " .. s)
                    return
                end
            end
        end
    end,
})

local bossOptions = {}
local defBoss = nil
for s = 1, 3 do
    for _, b in ipairs(BOSSES[s]) do
        local lbl = "[Sea " .. s .. "] " .. b[1]
        table.insert(bossOptions, lbl)
        if s == seaNum and not defBoss then defBoss = lbl end
    end
end
local selBoss = defBoss or bossOptions[1]

TPR:CreateDropdown({
    Name = "Select Boss",
    Options = bossOptions,
    CurrentOption = { selBoss },
    Callback = function(v) selBoss = type(v) == "table" and v[1] or v end,
})

TPR:CreateButton({
    Name = "Teleport to Boss",
    Callback = function()
        for s = 1, 3 do
            for _, b in ipairs(BOSSES[s]) do
                if ("[Sea " .. s .. "] " .. b[1]) == selBoss then
                    doTP(b[2], "Boss " .. b[1])
                    return
                end
            end
        end
    end,
})

TPR:CreateButton({
    Name = "TP Nearest Fruit",
    Callback = function()
        local fruits = getFruits()
        if #fruits == 0 then Window:Notify({ Title = "Fruit", Text = "No fruit found", Type = "Warning" }) return end
        local best = nearestFrom(fruits, function(f) return f.part end, 99999)
        if best and best.part then doTP(best.part.CFrame + Vector3.new(0, 3, 0), best.name) end
    end,
})

TPR:CreateButton({
    Name = "TP Nearest Chest",
    Callback = function()
        local chests = getChests()
        if #chests == 0 then Window:Notify({ Title = "Chest", Text = "No chest found", Type = "Warning" }) return end
        local best = nearestFrom(chests, function(c) return c.part end, 99999)
        if best and best.part then doTP(best.part.CFrame + Vector3.new(0, 3, 0), "Chest") end
    end,
})

TPR:CreateButton({
    Name = "TP Nearest Sea Beast",
    Callback = function()
        local sbs = getSeaBeasts()
        if #sbs == 0 then Window:Notify({ Title = "Sea Beast", Text = "No sea beast found", Type = "Warning" }) return end
        local best = nearestFrom(sbs, function(s) return s.part end, 99999)
        if best and best.part then doTP(best.part.CFrame + Vector3.new(0, 10, 0), best.name) end
    end,
})

TPR:CreateButton({
    Name = "Save Position",
    Callback = function()
        local root = hrp()
        if root then S.savedPos = root.CFrame Window:Notify({ Title = "Saved", Text = "Position stored", Type = "Info" }) end
    end,
})

TPR:CreateButton({
    Name = "TP to Saved",
    Callback = function()
        if S.savedPos then doTP(S.savedPos, "Saved Position")
        else Window:Notify({ Title = "TP", Text = "No saved position", Type = "Warning" }) end
    end,
})

local EL = ESPTab:AddLeftGroupbox({ Name = "ESP Targets", Icon = "eye" })
local ER = ESPTab:AddRightGroupbox({ Name = "World", Icon = "sun" })

EL:CreateToggle({ Name = "Players", Flag = "espp", CurrentValue = false, Callback = function(v) S.espPlayers = v end })
EL:CreateToggle({ Name = "Enemies", Flag = "espe", CurrentValue = false, Callback = function(v) S.espEnemies = v end })
EL:CreateToggle({ Name = "Bosses", Flag = "espb", CurrentValue = false, Callback = function(v) S.espBosses = v end })
EL:CreateToggle({ Name = "Fruits", Flag = "espf", CurrentValue = false, Callback = function(v) S.espFruits = v end })
EL:CreateToggle({ Name = "Chests", Flag = "espc", CurrentValue = false, Callback = function(v) S.espChests = v end })
EL:CreateToggle({ Name = "Sea Beasts", Flag = "espsb", CurrentValue = false, Callback = function(v) S.espSeaBeasts = v end })

ER:CreateToggle({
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

local ML = MoveTab:AddLeftGroupbox({ Name = "Speed / Jump", Icon = "move" })
local MR = MoveTab:AddRightGroupbox({ Name = "Fly / Noclip", Icon = "wind" })

ML:CreateSlider({
    Name = "WalkSpeed",
    Range = { 16, 250 },
    Increment = 1,
    Suffix = " studs",
    CurrentValue = 16,
    Callback = function(v)
        S.speed = v
        setLoop("speed", true, RunService.Heartbeat, function()
            local h = hum()
            if h then h.WalkSpeed = S.speed end
        end)
    end,
})

ML:CreateSlider({
    Name = "JumpPower",
    Range = { 50, 500 },
    Increment = 1,
    Suffix = " studs",
    CurrentValue = 50,
    Callback = function(v)
        S.jump = v
        setLoop("jump", true, RunService.Heartbeat, function()
            local h = hum()
            if h then h.UseJumpPower = true h.JumpPower = S.jump end
        end)
    end,
})

ML:CreateToggle({ Name = "Infinite Jump", Flag = "infjump", CurrentValue = false, Callback = function(v) S.infJump = v end })

MR:CreateToggle({
    Name = "Noclip",
    Flag = "noclip",
    CurrentValue = false,
    Callback = function(v)
        S.noclip = v
        setLoop("noclip", v, RunService.Stepped, function()
            local c = char() if not c then return end
            for _, p in ipairs(c:GetDescendants()) do
                if p:IsA("BasePart") and p.CanCollide then pcall(function() p.CanCollide = false end) end
            end
        end)
    end,
})

MR:CreateToggle({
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

MR:CreateSlider({
    Name = "Fly Speed",
    Range = { 20, 300 },
    Increment = 5,
    Suffix = " studs",
    CurrentValue = 80,
    Callback = function(v) S.flySpd = v end,
})

local ML2 = MiscTab:AddLeftGroupbox({ Name = "Server", Icon = "globe" })
ML2:CreateToggle({ Name = "Anti-AFK", Flag = "antiafk", CurrentValue = true, Callback = function(v) S.antiAfk = v end })
ML2:CreateButton({ Name = "Rejoin Server", Callback = function() pcall(function() TS:Teleport(game.PlaceId, LP) end) end })
ML2:CreateButton({ Name = "Unload Script", Callback = function() if _G.ApexBF_Cleanup then pcall(_G.ApexBF_Cleanup) end end })

addConn(UIS.JumpRequest:Connect(function()
    if S.infJump then
        local h = hum()
        if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end))

addConn(LP.Idled:Connect(function()
    if S.antiAfk then pcall(function() VU:CaptureController() VU:ClickButton2(Vector2.new()) end) end
end))

addConn(LP.CharacterAdded:Connect(function()
    task.wait(0.5)
    if S.noclip then
        setLoop("noclip", true, RunService.Stepped, function()
            local c = char() if not c then return end
            for _, p in ipairs(c:GetDescendants()) do
                if p:IsA("BasePart") and p.CanCollide then pcall(function() p.CanCollide = false end) end
            end
        end)
    end
end))

setLoop("espLoop", true, RunService.Heartbeat, function()
    if os.clock() - S.espT < 0.5 then return end
    S.espT = os.clock()
    pcall(espLoop)
end)

_G.ApexBF_Cleanup = function()
    S.autoFarm = false S.autoQuest = false S.autoBoss = false S.bringMobs = false
    S.autoChest = false S.fastAttack = false S.autoBuso = false S.autoSkills = false S.autoStats = false
    S.fly = false S.noclip = false S.infJump = false
    S.espPlayers = false S.espEnemies = false S.espBosses = false S.espFruits = false S.espChests = false S.espSeaBeasts = false
    for _, c in pairs(S.loops) do pcall(function() c:Disconnect() end) end
    for _, c in ipairs(S.conns) do pcall(function() c:Disconnect() end) end
    table.clear(S.loops) table.clear(S.conns)
    for inst in pairs(S.espCache) do clearESP(inst) end
    local r = hrp()
    if r then
        for _, n in ipairs({"APEX_FlyVel", "APEX_FlyGyro"}) do
            local o = r:FindFirstChild(n)
            if o then pcall(function() o:Destroy() end) end
        end
    end
    local h = hum()
    if h then pcall(function() h.WalkSpeed = 16 h.UseJumpPower = true h.JumpPower = 50 h.PlatformStand = false end) end
    pcall(function() Light.Ambient = Color3.fromRGB(137, 137, 137) end)
    if Window and Window.Destroy then pcall(function() Window:Destroy() end) end
    _G.ApexBF_Cleanup = nil
end

Window:Notify({ Title = "Sea Detected", Text = seaName .. " (" .. seaReason .. ") | Lv " .. tostring(level) .. " | " .. bestQ.label, Type = "Info" })
Window:Notify({ Title = "APEX BLOX FRUITS", Text = "Loaded - " .. LP.Name, Type = "Info" })