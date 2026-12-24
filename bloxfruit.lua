if _G.ApexBF_Cleanup then pcall(_G.ApexBF_Cleanup) end

local AIRFLOW_CACHE = "Airflow_Cache.luau"
local function loadAirflow()
    local url = "https://raw.githubusercontent.com/bobloscript/Robly_Airflow/main/Source.luau"
    local src = nil

    local cacheOk, cacheSrc = pcall(function()
        if type(isfile) == "function" and isfile(AIRFLOW_CACHE) and type(readfile) == "function" then
            return readfile(AIRFLOW_CACHE)
        end
        return nil
    end)
    if cacheOk and type(cacheSrc) == "string" and #cacheSrc > 500 then src = cacheSrc end

    if not src then
        local httpOk, httpSrc = pcall(function() return game:HttpGet(url) end)
        if httpOk and type(httpSrc) == "string" and #httpSrc > 500 then src = httpSrc end
    end
    if not src and type(request) == "function" then
        local requestOk, response = pcall(request, {Url = url, Method = "GET", Timeout = 10})
        if requestOk and type(response) == "table" and response.StatusCode == 200 and type(response.Body) == "string" then
            src = response.Body
        end
    end
    if not src and type(http_request) == "function" then
        local requestOk, response = pcall(http_request, {Url = url, Method = "GET"})
        if requestOk and type(response) == "table" and response.StatusCode == 200 and type(response.Body) == "string" then
            src = response.Body
        end
    end
    if type(src) ~= "string" or #src < 500 then return nil end

    local fnOk, fn = pcall(loadstring, src)
    if not fnOk or type(fn) ~= "function" then return nil end
    local execOk, lib = pcall(fn)
    if not execOk or type(lib) ~= "table" or type(lib.CreateWindow) ~= "function" then return nil end

    pcall(function()
        if type(writefile) == "function" and type(src) == "string" then
            writefile(AIRFLOW_CACHE, src)
        end
    end)
    return lib
end

local Airflow = loadAirflow()
if not Airflow then error("Airflow load failed - check network or Airflow_Cache.luau") end
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local VU = game:GetService("VirtualUser")
local VIM = game:GetService("VirtualInputManager")
local RS = game:GetService("ReplicatedStorage")
local CS = game:GetService("CollectionService")
local Light = game:GetService("Lighting")
local TS = game:GetService("TeleportService")
local LP = Players.LocalPlayer

local function char() return LP.Character end
local function hrp() local c = char() return c and c:FindFirstChild("HumanoidRootPart") end
local function hum() local c = char() return c and c:FindFirstChildOfClass("Humanoid") end
local function alive() local c, h = char(), hum() return c and h and h.Health > 0 end

local Remotes = RS:FindFirstChild("Remotes")
local CommF = Remotes and Remotes:FindFirstChild("CommF_")
local Net = RS:FindFirstChild("Modules") and RS.Modules:FindFirstChild("Net")
local RegisterAttack = Net and (Net:FindFirstChild("RE/RegisterAttack") or Net:FindFirstChild("RegisterAttack"))
local RegisterHit = Net and (Net:FindFirstChild("RE/RegisterHit") or Net:FindFirstChild("RegisterHit"))

local function invokeComm(...)
    if not CommF then return nil end
    local args = {...}
    local ok, res = pcall(function() return CommF:InvokeServer(unpack(args)) end)
    return ok and res or nil
end

local SEA_IDS = {[2753915549]=1,[85211729168715]=1,[4442272183]=2,[79091703265657]=2,[7449423635]=3,[100117331123089]=3}
local function getSea()
    local pid = tonumber(game.PlaceId)
    if SEA_IDS[pid] then return SEA_IDS[pid] end
    if workspace:FindFirstChild("Port Town") or workspace:FindFirstChild("Hydra Island") or workspace:FindFirstChild("Floating Turtle") then return 3 end
    if workspace:FindFirstChild("Cafe") or workspace:FindFirstChild("Kingdom of Rose") or workspace:FindFirstChild("Green Zone") then return 2 end
    return 1
end

local function getLevel()
    local d = LP:FindFirstChild("Data")
    local l = d and d:FindFirstChild("Level")
    if l and l:IsA("IntValue") then return l.Value end
    local a = LP:GetAttribute("Level")
    if type(a) == "number" then return a end
    return tonumber(invokeComm("getLevel")) or 1
end

local function getBeli()
    local a = LP:GetAttribute("Beli")
    if type(a) == "number" then return a end
    local d = LP:FindFirstChild("Data")
    local b = d and d:FindFirstChild("Beli")
    if b and b:IsA("IntValue") then return b.Value end
    return 0
end

local function getPos(inst)
    if not inst then return nil end
    if inst:IsA("BasePart") then return inst.Position end
    local ok, piv = pcall(function() return inst:GetPivot().Position end)
    if ok and piv then return piv end
    local prim = inst:FindFirstChild("HumanoidRootPart") or inst:FindFirstChild("UpperTorso") or inst:FindFirstChild("Head") or inst.PrimaryPart
    if prim then return prim.Position end
    return nil
end

local QUESTS = {
    BanditQuest1={{0,"Bandits",{Bandit=5}}},
    JungleQuest={{10,"Monkeys",{Monkey=6}},{15,"Gorillas",{Gorilla=8}},{20,"Gorilla King",{["The Gorilla King"]=1}}},
    BuggyQuest1={{30,"Pirates",{Pirate=8}},{40,"Brute",{Brute=8}},{55,"Bobby",{Bobby=1}}},
    DesertQuest={{60,"Desert Bandit",{["Desert Bandit"]=8}},{75,"Desert Officer",{["Desert Officer"]=6}}},
    SnowQuest={{90,"Snow Bandit",{["Snow Bandit"]=7}},{100,"Snowman",{Snowman=8}},{105,"Yeti",{Yeti=1}}},
    MarineQuest2={{120,"Chief Petty Officer",{["Chief Petty Officer"]=8}},{130,"Vice Admiral",{["Vice Admiral"]=1}}},
    SkyQuest={{150,"Sky Bandit",{["Sky Bandit"]=7}},{175,"Dark Master",{["Dark Master"]=8}}},
    PrisonerQuest={{190,"Prisoner",{Prisoner=8}},{210,"Dangerous Prisoner",{["Dangerous Prisoner"]=8}}},
    ImpelQuest={{220,"Warden",{Warden=1}},{230,"Chief Warden",{["Chief Warden"]=1}},{240,"Swan",{Swan=1}}},
    ColosseumQuest={{250,"Toga Warrior",{["Toga Warrior"]=7}},{275,"Gladiator",{Gladiator=8}}},
    MagmaQuest={{300,"Mil. Soldier",{["Military Soldier"]=7}},{325,"Mil. Spy",{["Military Spy"]=8}},{350,"Magma Admiral",{["Magma Admiral"]=1}}},
    FishmanQuest={{375,"Fishman Warrior",{["Fishman Warrior"]=8}},{400,"Fishman Commando",{["Fishman Commando"]=7}},{425,"Fishman Lord",{["Fishman Lord"]=1}}},
    SkyExp1Quest={{450,"God's Guard",{["God's Guard"]=7}},{475,"Shanda",{Shanda=9}},{500,"Wysper",{Wysper=1}}},
    SkyExp2Quest={{525,"Royal Squad",{["Royal Squad"]=8}},{550,"Royal Soldier",{["Royal Soldier"]=8}},{575,"Thunder God",{["Thunder God"]=1}}},
    FountainQuest={{625,"Galley Pirate",{["Galley Pirate"]=8}},{650,"Galley Captain",{["Galley Captain"]=9}},{675,"Cyborg",{Cyborg=1}}},
    Area1Quest={{700,"Raider",{Raider=8}},{725,"Mercenary",{Mercenary=8}},{750,"Diamond",{Diamond=1}}},
    Area2Quest={{775,"Swan Pirate",{["Swan Pirate"]=8}},{800,"Factory Staff",{["Factory Staff"]=8}},{850,"Jeremy",{Jeremy=1}}},
    MarineQuest3={{875,"Marine Lieutenant",{["Marine Lieutenant"]=8}},{900,"Marine Captain",{["Marine Captain"]=9}},{925,"Fajita",{Fajita=1}}},
    ZombieQuest={{950,"Zombie",{Zombie=8}},{975,"Vampire",{Vampire=8}}},
    SnowMountainQuest={{1000,"Snow Trooper",{["Snow Trooper"]=8}},{1050,"Winter Warrior",{["Winter Warrior"]=9}}},
    IceSideQuest={{1100,"Lab Subordinate",{["Lab Subordinate"]=8}},{1125,"Horned Warrior",{["Horned Warrior"]=9}},{1150,"Smoke Admiral",{["Smoke Admiral"]=1}}},
    FireSideQuest={{1175,"Magma Ninja",{["Magma Ninja"]=8}},{1200,"Lava Pirate",{["Lava Pirate"]=8}}},
    ShipQuest1={{1250,"Ship Deckhand",{["Ship Deckhand"]=8}},{1275,"Ship Engineer",{["Ship Engineer"]=8}}},
    ShipQuest2={{1300,"Ship Steward",{["Ship Steward"]=8}},{1325,"Ship Officer",{["Ship Officer"]=8}}},
    FrostQuest={{1350,"Arctic Warrior",{["Arctic Warrior"]=8}},{1375,"Snow Lurker",{["Snow Lurker"]=8}},{1400,"Ice Admiral",{["Awakened Ice Admiral"]=1}}},
    ForgottenQuest={{1425,"Sea Soldier",{["Sea Soldier"]=8}},{1450,"Water Fighter",{["Water Fighter"]=8}},{1475,"Tide Keeper",{["Tide Keeper"]=1}}},
    PiratePortQuest={{1500,"Pirate Millionaire",{["Pirate Millionaire"]=8}},{1525,"Pistol Billionaire",{["Pistol Billionaire"]=8}},{1550,"Stone",{Stone=1}}},
    DragonCrewQuest={{1575,"Dragon Crew Warrior",{["Dragon Crew Warrior"]=8}},{1600,"Dragon Crew Archer",{["Dragon Crew Archer"]=8}}},
    VenomCrewQuest={{1625,"Hydra Enforcer",{["Hydra Enforcer"]=8}},{1650,"Venomous Assailant",{["Venomous Assailant"]=8}},{1675,"Hydra Leader",{["Hydra Leader"]=1}}},
    MarineTreeIsland={{1700,"Marine Commodore",{["Marine Commodore"]=8}},{1725,"Marine Rear Admiral",{["Marine Rear Admiral"]=8}},{1750,"Kilo Admiral",{["Kilo Admiral"]=1}}},
    DeepForestIsland3={{1775,"Fishman Raider",{["Fishman Raider"]=8}},{1800,"Fishman Captain",{["Fishman Captain"]=8}}},
    DeepForestIsland={{1825,"Forest Pirate",{["Forest Pirate"]=8}},{1850,"Mythological Pirate",{["Mythological Pirate"]=8}},{1875,"Captain Elephant",{["Captain Elephant"]=1}}},
    DeepForestIsland2={{1900,"Jungle Pirate",{["Jungle Pirate"]=8}},{1925,"Musketeer Pirate",{["Musketeer Pirate"]=8}},{1950,"Beautiful Pirate",{["Beautiful Pirate"]=1}}},
    HauntedQuest1={{1975,"Reborn Skeleton",{["Reborn Skeleton"]=8}},{2000,"Living Zombie",{["Living Zombie"]=8}}},
    HauntedQuest2={{2025,"Demonic Soul",{["Demonic Soul"]=8}},{2050,"Posessed Mummy",{["Posessed Mummy"]=8}}},
    NutsIslandQuest={{2075,"Peanut Scout",{["Peanut Scout"]=8}},{2100,"Peanut President",{["Peanut President"]=8}}},
    IceCreamIslandQuest={{2125,"Ice Cream Chef",{["Ice Cream Chef"]=8}},{2150,"Ice Cream Commander",{["Ice Cream Commander"]=8}},{2175,"Cake Queen",{["Cake Queen"]=1}}},
    CakeQuest1={{2200,"Cookie Crafter",{["Cookie Crafter"]=8}},{2225,"Cake Guard",{["Cake Guard"]=8}}},
    CakeQuest2={{2250,"Baking Staff",{["Baking Staff"]=8}},{2275,"Head Baker",{["Head Baker"]=8}}},
    ChocQuest1={{2300,"Cocoa Warrior",{["Cocoa Warrior"]=8}},{2325,"Chocolate Bar Battler",{["Chocolate Bar Battler"]=8}}},
    ChocQuest2={{2350,"Sweet Thief",{["Sweet Thief"]=8}},{2375,"Candy Rebel",{["Candy Rebel"]=8}}},
    CandyQuest1={{2400,"Candy Pirate",{["Candy Pirate"]=8}},{2425,"Snow Demon",{["Snow Demon"]=8}}},
    TikiQuest1={{2450,"Isle Outlaw",{["Isle Outlaw"]=8}},{2475,"Island Boy",{["Island Boy"]=8}}},
    TikiQuest2={{2500,"Sun-kissed Warrior",{["Sun-kissed Warrior"]=8}},{2525,"Isle Champion",{["Isle Champion"]=8}}},
    TikiQuest3={{2550,"Serpent Hunter",{["Serpent Hunter"]=8}},{2575,"Skull Slayer",{["Skull Slayer"]=8}}},
}

local SEA_QUESTS = {
    [1]={"BanditQuest1","JungleQuest","BuggyQuest1","DesertQuest","SnowQuest","MarineQuest2","SkyQuest","PrisonerQuest","ImpelQuest","ColosseumQuest","MagmaQuest","FishmanQuest","SkyExp1Quest","SkyExp2Quest","FountainQuest"},
    [2]={"Area1Quest","Area2Quest","MarineQuest3","ZombieQuest","SnowMountainQuest","IceSideQuest","FireSideQuest","ShipQuest1","ShipQuest2","FrostQuest","ForgottenQuest"},
    [3]={"PiratePortQuest","DragonCrewQuest","VenomCrewQuest","MarineTreeIsland","DeepForestIsland3","DeepForestIsland","DeepForestIsland2","HauntedQuest1","HauntedQuest2","NutsIslandQuest","IceCreamIslandQuest","CakeQuest1","CakeQuest2","ChocQuest1","ChocQuest2","CandyQuest1","TikiQuest1","TikiQuest2","TikiQuest3"},
}

local BOSSES = {
    {name="The Gorilla King",pos=CFrame.new(-1128,6,-451),lv=20},
    {name="Chef",pos=CFrame.new(-1131,14,4080),lv=55},
    {name="Yeti",pos=CFrame.new(1185,106,-1518),lv=105},
    {name="Vice Admiral",pos=CFrame.new(-4807,21,4360),lv=130},
    {name="Warden",pos=CFrame.new(5230,4,749),lv=220},
    {name="Chief Warden",pos=CFrame.new(5230,4,749),lv=230},
    {name="Swan",pos=CFrame.new(5230,4,749),lv=240},
    {name="Magma Admiral",pos=CFrame.new(-5694,18,8735),lv=350},
    {name="Fishman Lord",pos=CFrame.new(61350,31,1095),lv=425},
    {name="Wysper",pos=CFrame.new(-7927,5551,-637),lv=500},
    {name="Thunder God",pos=CFrame.new(-7751,5607,-2315),lv=575},
    {name="Cyborg",pos=CFrame.new(6138,10,3939),lv=675},
    {name="Diamond",pos=CFrame.new(-1569,199,-31),lv=750},
    {name="Jeremy",pos=CFrame.new(2316,449,787),lv=850},
    {name="Orbitus",pos=CFrame.new(-2086,73,-4208),lv=925},
    {name="Smoke Admiral",pos=CFrame.new(-5078,24,-5352),lv=1150},
    {name="Awakened Ice Admiral",pos=CFrame.new(6473,297,-6944),lv=1400},
    {name="Tide Keeper",pos=CFrame.new(-3711,77,-11469),lv=1475},
    {name="Stone",pos=CFrame.new(-1049,40,6791),lv=1550},
    {name="Hydra Leader",pos=CFrame.new(5836,1019,-83),lv=1675},
    {name="Kilo Admiral",pos=CFrame.new(2904,509,-7349),lv=1750},
    {name="Captain Elephant",pos=CFrame.new(-13393,319,-8423),lv=1875},
    {name="Beautiful Pirate",pos=CFrame.new(5370,22,-89),lv=1950},
    {name="Cake Queen",pos=CFrame.new(-710,382,-11150),lv=2175},
}

local S = {
    autoFarm=false, farmMode="Smart", autoQuest=true, autoBuso=true,
    attackDelay=0.1, farmRange=600,
    fastAttack=false, targetOnly=true,
    autoChest=false, autoBerry=false, autoBone=false,
    autoElite=false, autoCake=false, autoDough=false,
    autoMaterial=false, materialName="Ectoplasm",
    bossName="", autoFruitSniper=false,
    killAura=false, killAuraRange=30,
    silentAim=false, silentAimFOV=300,
    bringMobs=false, bringDist=120,
    autoSkills=false, skills={Z=true,X=true,C=true,V=true,F=true},
    skillDelay=0.5,
    autoStats=false, statName="Melee", statPoints=1,
    espPlayers=false, espEnemies=false, espBosses=false,
    espFruits=false, espChests=false, espBerries=false, espSeaBeasts=false,
    speedVal=16, jumpVal=50, infJump=false,
    fly=false, flySpd=80, noclip=false,
    antiAfk=true, fullbright=false,
    questKey="", questIdx=1,
    savedPos=nil,
    statusText="Idle", debugAction="Idle", debugQuest="?", debugEnemies=0,
    running={}, conns={}, espCache={}, timers={}, noclipSaved={},
    hooksInstalled=false,
}

local origLight = {Ambient=Light.Ambient, OutdoorAmbient=Light.OutdoorAmbient, Brightness=Light.Brightness}

local function throttle(key, dt)
    local now = tick()
    if now - (S.timers[key] or 0) < dt then return false end
    S.timers[key] = now
    return true
end

local function addConn(c) table.insert(S.conns, c) return c end

local loops = {}

local function setLoop(name, on, event, fn)
    if on and not loops[name] and event and fn then
        local ok, conn = pcall(function() return event:Connect(fn) end)
        if ok then loops[name] = conn end
    elseif not on and loops[name] then
        pcall(function() loops[name]:Disconnect() end)
        loops[name] = nil
    end
end

local function startLoop(name, fn)
    if S.running[name] then return end
    S.running[name] = true
    task.spawn(function()
        while S.running[name] do
            local ok, err = pcall(fn)
            if not ok then warn("[APEX] "..name..": "..tostring(err)) end
            task.wait(0.1)
        end
    end)
end

local function stopLoop(name) S.running[name] = false end

local function getEnemies()
    local list = {}
    local ef = workspace:FindFirstChild("Enemies")
    if ef then
        for _, m in ipairs(ef:GetChildren()) do
            local h = m:FindFirstChildOfClass("Humanoid")
            local r = m:FindFirstChild("HumanoidRootPart")
            if h and r and h.Health > 0 then table.insert(list, m) end
        end
    end
    return list
end

local function getChests()
    local list, seen = {}, {}
    for _, inst in ipairs(CS:GetTagged("_ChestTagged")) do
        if not seen[inst] and inst:IsA("BasePart") then
            seen[inst] = true
            table.insert(list, {model=inst.Parent, part=inst})
        end
    end
    return list
end

local function getBerries()
    local list = {}
    for _, inst in ipairs(CS:GetTagged("BerryBush")) do
        local p = inst:IsA("BasePart") and inst or inst:FindFirstChildWhichIsA("BasePart")
        if p then table.insert(list, {model=inst, part=p}) end
    end
    return list
end

local function getSeaBeasts()
    local list = {}
    local folder = workspace:FindFirstChild("SeaBeasts")
    if folder then
        for _, m in ipairs(folder:GetChildren()) do
            local p = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChildWhichIsA("BasePart")
            if p then table.insert(list, {model=m, part=p, name=m.Name}) end
        end
    end
    return list
end

local FRUIT_NAMES = {Rocket=true,Spin=true,Chop=true,Spring=true,Bomb=true,Smoke=true,Spike=true,Flame=true,Falcon=true,Ice=true,Sand=true,Dark=true,Diamond=true,Light=true,Rubber=true,Barrier=true,Ghost=true,Magma=true,Door=true,Quake=true,Buddha=true,Love=true,Spider=true,Sound=true,Phoenix=true,Portal=true,Rumble=true,Pain=true,Blizzard=true,Gravity=true,Mammoth=true,["T-Rex"]=true,Dough=true,Shadow=true,Venom=true,Control=true,Spirit=true,Dragon=true,Leopard=true,Kitsune=true,Yeti=true,Gas=true,Blade=true,Creation=true,Eagle=true}

local function getFruits()
    local list = {}
    local folder = workspace:FindFirstChild("Fruits")
    if folder then
        for _, f in ipairs(folder:GetChildren()) do
            local p = f:FindFirstChild("Handle") or f:FindFirstChildWhichIsA("BasePart")
            if p then table.insert(list, {model=f, part=p, name=f.Name}) end
        end
    end
    for _, obj in ipairs(workspace:GetChildren()) do
        if obj:IsA("Tool") and FRUIT_NAMES[obj.Name] then
            local p = obj:FindFirstChild("Handle")
            if p then table.insert(list, {model=obj, part=p, name=obj.Name}) end
        end
    end
    return list
end

local function nearestOf(list, maxDist)
    local r = hrp() if not r then return nil end
    local best, bd = nil, maxDist or math.huge
    for _, item in ipairs(list) do
        local p = item.part or item:FindFirstChild("HumanoidRootPart")
        if p and p.Parent then
            local d = (p.Position - r.Position).Magnitude
            if d < bd then bd = d best = item end
        end
    end
    return best, bd
end

local function findSpawn(name)
    local wo = workspace:FindFirstChild("_WorldOrigin")
    local spawns = wo and wo:FindFirstChild("EnemySpawns")
    if not spawns then return nil end
    local s = spawns:FindFirstChild(name)
    return s and getPos(s) or nil
end

local function findEnemySpawnPos(questKey, idx)
    local qs = QUESTS[questKey]
    if not qs then return nil end
    local q = qs[idx]
    if q then
        for name in pairs(q[3]) do
            local p = findSpawn(name)
            if p then return p end
        end
    end
    for _, q2 in ipairs(qs) do
        for name in pairs(q2[3]) do
            local p = findSpawn(name)
            if p then return p end
        end
    end
    return nil
end

local function findQuestNPCPos(questKey)
    local wo = workspace:FindFirstChild("_WorldOrigin")
    local locs = wo and wo:FindFirstChild("Locations")
    if not locs then return nil end
    local p = locs:FindFirstChild(questKey)
    if p then
        local pos = getPos(p)
        if pos then return pos end
    end
    local base = questKey:gsub("%d+$", "")
    p = locs:FindFirstChild(base)
    if p then
        local pos = getPos(p)
        if pos then return pos end
    end
    return nil
end

local function equipWeapon()
    local c = char() if not c then return nil end
    local h = hum() if not h then return nil end
    local cur = c:FindFirstChildOfClass("Tool")
    if cur and cur.ToolTip ~= "Blox Fruit" and cur.ToolTip ~= "Fruit" then
        if cur.Name ~= "Buso" and cur.Name ~= "Geppo" and cur.Name ~= "Soru" and cur.Name ~= "Ken" then
            return cur
        end
    end
    local bp = LP:FindFirstChild("Backpack")
    if not bp then return nil end
    for _, tip in ipairs({"Sword","Melee","Gun"}) do
        for _, t in ipairs(bp:GetChildren()) do
            if t:IsA("Tool") and t.ToolTip == tip then
                pcall(function() h:EquipTool(t) end)
                return t
            end
        end
    end
    return nil
end

local function freezeEnemy(enemy)
    if not enemy or not enemy.Parent then return end
    local er = enemy:FindFirstChild("HumanoidRootPart")
    local eh = enemy:FindFirstChildOfClass("Humanoid")
    if er then
        pcall(function()
            er.CanCollide = false
            er.Size = Vector3.new(60, 60, 60)
            er.Transparency = 1
        end)
    end
    if eh then
        pcall(function()
            eh.JumpPower = 0
            eh.WalkSpeed = 0
        end)
    end
end

local function attackEnemy(enemy)
    if not enemy or not enemy.Parent then return end
    local er = enemy:FindFirstChild("HumanoidRootPart")
    if not er then return end
    local root = hrp() if not root then return end

    freezeEnemy(enemy)

    pcall(function()
        root.CFrame = er.CFrame * CFrame.new(0, 1.5, 0)
    end)

    if RegisterAttack then pcall(function() RegisterAttack:FireServer(0.1) end) end
    if RegisterHit then pcall(function() RegisterHit:FireServer({{enemy, er}}) end) end

    local tool = char():FindFirstChildOfClass("Tool") or equipWeapon()
    if tool then
        pcall(function() tool:Activate() end)
        local lcr = tool:FindFirstChild("LeftClickRemote")
        if lcr then
            local dir = er.Position - root.Position
            if dir.Magnitude > 0 then dir = dir.Unit end
            pcall(function() lcr:FireServer(dir, 1) end)
        end
    end

    pcall(function()
        VU:CaptureController()
        VU:ClickButton1(Vector2.new(0, 0))
    end)
end

local function matchQuestEnemies(questKey, idx)
    local qs = QUESTS[questKey]
    if not qs then return {} end
    local q = qs[idx]
    if not q then return {} end
    local out = {}
    for _, e in ipairs(getEnemies()) do
        local en = e.Name:lower()
        for name in pairs(q[3]) do
            if en == name:lower() then
                table.insert(out, e)
                break
            end
        end
    end
    return out
end

local function tryStartQuest()
    if S.questKey == "" then return end
    local root = hrp() if not root then return end
    local npcPos = findQuestNPCPos(S.questKey)
    if not npcPos then
        S.debugAction = "No NPC pos for "..S.questKey
        return
    end
    if (npcPos - root.Position).Magnitude > 10 then
        root.CFrame = CFrame.new(npcPos + Vector3.new(0, 3, 0))
        task.wait(0.4)
    end
    invokeComm("StartQuest", S.questKey, S.questIdx)
    S.debugAction = "StartQuest "..S.questKey.." #"..S.questIdx
end

local function farmLoop()
    if not S.autoFarm then return end
    if not alive() then S.debugAction = "Dead" return end
    if not throttle("farm", S.attackDelay) then return end

    if S.autoBuso and throttle("buso", 1.5) then
        local c = char()
        if c and not c:FindFirstChild("HasBuso") and not c:FindFirstChild("Buso") and not c:HasTag("Buso") then
            invokeComm("Buso")
        end
    end

    local curQ = invokeComm("GetCurrentQuest")
    local hasQuest = false
    if type(curQ) == "string" and curQ ~= "" and curQ ~= "nil" then hasQuest = true end
    if type(curQ) == "table" and #curQ > 0 then hasQuest = true end

    S.debugQuest = hasQuest and "active" or "none"

    if S.autoQuest and not hasQuest then
        if throttle("startq", 1.5) then tryStartQuest() end
        return
    end

    local root = hrp() if not root then return end
    local enemies = getEnemies()
    if S.targetOnly and hasQuest and S.autoQuest then
        local qE = matchQuestEnemies(S.questKey, S.questIdx)
        if #qE > 0 then enemies = qE end
    end

    S.debugEnemies = #enemies

    if S.farmMode == "Boss" then
        local bosses = {}
        for _, e in ipairs(getEnemies()) do
            local isB = e:GetAttribute("IsBoss") or e:GetAttribute("RaidBoss")
            for _, b in ipairs(BOSSES) do
                if e.Name:lower():find(b.name:lower(), 1, true) then isB = true break end
            end
            if isB and (S.bossName == "" or e.Name:lower():find(S.bossName:lower(), 1, true)) then
                table.insert(bosses, e)
            end
        end
        if #bosses > 0 then enemies = bosses
        else
            if S.bossName ~= "" then
                for _, b in ipairs(BOSSES) do
                    if b.name == S.bossName then
                        if (b.pos.Position - root.Position).Magnitude > 30 then
                            root.CFrame = b.pos
                        end
                        S.debugAction = "TP boss "..b.name
                        break
                    end
                end
            end
            enemies = {}
        end
    end

    local target = nearestOf(enemies, S.farmRange) or nearestOf(enemies, 1e6)
    if target then
        attackEnemy(target)
        S.debugAction = "Attack "..target.Name
        S.statusText = "Farming "..target.Name
    else
        local spawnPos = findEnemySpawnPos(S.questKey, S.questIdx)
        if spawnPos and (spawnPos - root.Position).Magnitude > 50 then
            root.CFrame = CFrame.new(spawnPos + Vector3.new(0, 15, 15))
            S.debugAction = "TP spawn"
        else
            S.debugAction = "Wait spawn"
        end
    end
end

local function chestLoop()
    if not S.autoChest or not alive() then return end
    if not throttle("chest", 0.4) then return end
    local root = hrp() if not root then return end
    local best = nearestOf(getChests(), 1500)
    if best and best.part then
        root.CFrame = best.part.CFrame + Vector3.new(0, 3, 0)
        pcall(function()
            if firetouchinterest then
                firetouchinterest(root, best.part, 0)
                firetouchinterest(root, best.part, 1)
            end
        end)
        S.debugAction = "Chest"
    end
end

local function berryLoop()
    if not S.autoBerry or not alive() then return end
    if not throttle("berry", 0.4) then return end
    local root = hrp() if not root then return end
    local best = nearestOf(getBerries(), 1500)
    if best and best.part then
        root.CFrame = best.part.CFrame + Vector3.new(0, 3, 0)
        pcall(function()
            if firetouchinterest then
                firetouchinterest(root, best.part, 0)
                firetouchinterest(root, best.part, 1)
            end
        end)
        S.debugAction = "Berry"
    end
end

local function findByName(names)
    local set = {}
    for _, n in ipairs(names) do set[n:lower()] = true end
    for _, e in ipairs(getEnemies()) do
        if set[e.Name:lower()] then return e end
    end
    return nil
end

local function boneLoop()
    if not S.autoBone or not alive() then return end
    if not throttle("bone", 0.4) then return end
    local t = findByName({"Reborn Skeleton","Living Zombie","Demonic Soul","Posessed Mummy"})
    if t then attackEnemy(t) S.debugAction = "Bone "..t.Name end
end

local function eliteLoop()
    if not S.autoElite or not alive() then return end
    if not throttle("elite", 0.4) then return end
    local t = findByName({"Diablo","Deandre","Urban"})
    if t then attackEnemy(t) S.debugAction = "Elite "..t.Name
    elseif throttle("eliteq", 2) then invokeComm("EliteHunter") end
end

local function cakeLoop()
    if not S.autoCake or not alive() then return end
    if not throttle("cake", 0.4) then return end
    local t = findByName({"Cake Guard","Cookie Crafter","Baking Staff","Head Baker"})
    if t then attackEnemy(t) S.debugAction = "Cake "..t.Name
    elseif throttle("cakeq", 2) then invokeComm("CakePrinceSpawner") end
end

local function doughLoop()
    if not S.autoDough or not alive() then return end
    if not throttle("dough", 0.4) then return end
    local t = findByName({"Dough King"})
    if t then attackEnemy(t) S.debugAction = "Dough King" end
end

local function materialLoop()
    if not S.autoMaterial or not alive() then return end
    if not throttle("mat", 0.4) then return end
    local t = findByName({S.materialName})
    if t then attackEnemy(t) S.debugAction = "Material "..t.Name end
end

local function fruitSniperLoop()
    if not S.autoFruitSniper or not alive() then return end
    if not throttle("sniper", 0.5) then return end
    local root = hrp() if not root then return end
    local best = nearestOf(getFruits(), 1e6)
    if best and best.part then
        root.CFrame = best.part.CFrame + Vector3.new(0, 3, 0)
        pcall(function()
            if firetouchinterest then
                firetouchinterest(root, best.part, 0)
                firetouchinterest(root, best.part, 1)
            end
        end)
        S.debugAction = "Fruit "..best.name
    end
end

local function killAuraLoop()
    if not S.killAura or not alive() then return end
    local root = hrp() if not root then return end
    for _, e in ipairs(getEnemies()) do
        local er = e:FindFirstChild("HumanoidRootPart")
        if er and (er.Position - root.Position).Magnitude <= S.killAuraRange then
            attackEnemy(e)
        end
    end
end

local function bringMobsLoop()
    if not S.bringMobs or not alive() then return end
    if not throttle("bring", 0.2) then return end
    local root = hrp() if not root then return end
    for _, e in ipairs(getEnemies()) do
        local er = e:FindFirstChild("HumanoidRootPart")
        if er and er.Parent then
            local d = (er.Position - root.Position).Magnitude
            if d <= S.bringDist and d > 6 then
                pcall(function() er.CFrame = root.CFrame * CFrame.new(math.random(-3,3), 0, -math.random(3,6)) end)
            end
        end
    end
end

local function skillsLoop()
    if not S.autoSkills or not alive() then return end
    if not throttle("skills", S.skillDelay) then return end
    local keys = {}
    if S.skills.Z then table.insert(keys, Enum.KeyCode.Z) end
    if S.skills.X then table.insert(keys, Enum.KeyCode.X) end
    if S.skills.C then table.insert(keys, Enum.KeyCode.C) end
    if S.skills.V then table.insert(keys, Enum.KeyCode.V) end
    if S.skills.F then table.insert(keys, Enum.KeyCode.F) end
    for _, k in ipairs(keys) do
        pcall(function()
            VIM:SendKeyEvent(true, k, false, game)
            VIM:SendKeyEvent(false, k, false, game)
        end)
    end
end

local function statsLoop()
    if not S.autoStats then return end
    if not throttle("stats", 0.3) then return end
    pcall(function() invokeComm("AddPoint", S.statName, S.statPoints) end)
end

local function installSilentAim()
    if S.hooksInstalled then return end
    if type(hookmetamethod) ~= "function" then return end
    local ok = pcall(function()
        local mt = getrawmetatable(game)
        if not mt then return end
        setreadonly(mt, false)
        local old = mt.__namecall
        mt.__namecall = newcclosure(function(self, ...)
            local method = getnamecallmethod()
            if S.silentAim and string.lower(method) == "fireserver" then
                local nm = self.Name
                local args = {...}
                if nm == "ShootGunEvent" and type(args[1]) == "Vector3" then
                    local r = hrp()
                    if r then
                        local target = nil
                        local bestD = S.silentAimFOV
                        for _, e in ipairs(getEnemies()) do
                            local er = e:FindFirstChild("HumanoidRootPart")
                            if er then
                                local d = (er.Position - r.Position).Magnitude
                                if d < bestD then bestD = d target = er end
                            end
                        end
                        if target then
                            args[1] = target.Position
                            args[2] = {target}
                            return old(self, unpack(args))
                        end
                    end
                end
            end
            return old(self, ...)
        end)
        setreadonly(mt, true)
    end)
    if ok then S.hooksInstalled = true end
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
    bb.Size = UDim2.new(0, 140, 0, 32)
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
    if not (S.espPlayers or S.espEnemies or S.espBosses or S.espFruits or S.espChests or S.espBerries or S.espSeaBeasts) then
        for inst in pairs(S.espCache) do clearESP(inst) end
        return
    end
    if not throttle("esp", 0.4) then return end
    local root = hrp()
    local myPos = root and root.Position
    if S.espPlayers then
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP and p.Character then
                local h = p.Character:FindFirstChild("HumanoidRootPart")
                if h then
                    local d = myPos and math.floor((h.Position - myPos).Magnitude) or 0
                    drawESP(p, p.Name.." ["..d.."m]", Color3.fromRGB(255,80,80), h)
                else clearESP(p) end
            else clearESP(p) end
        end
    end
    if S.espEnemies or S.espBosses then
        for _, e in ipairs(getEnemies()) do
            local h = e:FindFirstChild("HumanoidRootPart")
            local hu = e:FindFirstChildOfClass("Humanoid")
            if h and hu then
                local isB = e:GetAttribute("IsBoss") or e:GetAttribute("RaidBoss")
                for _, b in ipairs(BOSSES) do
                    if e.Name:lower():find(b.name:lower(), 1, true) then isB = true break end
                end
                if (isB and S.espBosses) or (not isB and S.espEnemies) then
                    local d = myPos and math.floor((h.Position - myPos).Magnitude) or 0
                    local txt = (isB and "BOSS " or "")..e.Name.." ("..math.floor(hu.Health)..") "..d.."m"
                    drawESP(e, txt, isB and Color3.fromRGB(255,50,200) or Color3.fromRGB(255,200,0), h)
                end
            end
        end
    end
    if S.espFruits then
        for _, f in ipairs(getFruits()) do drawESP(f.model, f.name, Color3.fromRGB(120,255,120), f.part) end
    end
    if S.espChests then
        for _, ch in ipairs(getChests()) do drawESP(ch.model, "Chest", Color3.fromRGB(180,200,255), ch.part) end
    end
    if S.espBerries then
        for _, b in ipairs(getBerries()) do drawESP(b.model, "Berry", Color3.fromRGB(255,120,200), b.part) end
    end
    if S.espSeaBeasts then
        for _, sb in ipairs(getSeaBeasts()) do drawESP(sb.model, sb.name, Color3.fromRGB(0,220,255), sb.part) end
    end
end

local function destroyFly()
    local r = hrp() if not r then return end
    for _, n in ipairs({"APEX_FlyVel","APEX_FlyGyro"}) do
        local o = r:FindFirstChild(n)
        if o then pcall(function() o:Destroy() end) end
    end
end

local function flyLoop()
    if not S.fly then return end
    local r, h = hrp(), hum()
    if not r or not h then return end
    local cam = workspace.CurrentCamera
    local bv = r:FindFirstChild("APEX_FlyVel")
    local bg = r:FindFirstChild("APEX_FlyGyro")
    if not bv or not bg then
        destroyFly()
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
    local d = Vector3.new(0,0,0)
    if UIS:IsKeyDown(Enum.KeyCode.W) then d = d + cam.CFrame.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.S) then d = d - cam.CFrame.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.A) then d = d - cam.CFrame.RightVector end
    if UIS:IsKeyDown(Enum.KeyCode.D) then d = d + cam.CFrame.RightVector end
    local v = 0
    if UIS:IsKeyDown(Enum.KeyCode.Space) then v = v + 1 end
    if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then v = v - 1 end
    if d.Magnitude > 0 then d = d.Unit end
    bv.Velocity = d * S.flySpd + Vector3.new(0, v * S.flySpd, 0)
    bg.CFrame = cam.CFrame
    h.PlatformStand = true
end

local function noclipLoop()
    if not S.noclip then return end
    local c = char() if not c then return end
    for _, p in ipairs(c:GetDescendants()) do
        if p:IsA("BasePart") then
            if S.noclipSaved[p] == nil then S.noclipSaved[p] = p.CanCollide end
            if p.CanCollide then pcall(function() p.CanCollide = false end) end
        end
    end
end

local function speedLoop()
    local h = hum()
    if h then h.WalkSpeed = S.speedVal end
end

local function jumpLoop()
    local h = hum()
    if h then h.UseJumpPower = true h.JumpPower = S.jumpVal end
end

local function teleportTo(cf)
    local r = hrp()
    if r then r.CFrame = cf end
end

local function tpSea(n)
    if n == 1 then invokeComm("TravelMain")
    elseif n == 2 then invokeComm("TravelDressrosa")
    elseif n == 3 then invokeComm("TravelZou") end
end

local function serverHop()
    local sb = RS:FindFirstChild("__ServerBrowser")
    if not sb then
        pcall(function() TS:Teleport(game.PlaceId) end)
        return
    end
    local ok, data = pcall(function() return sb:InvokeServer(1) end)
    if ok and type(data) == "table" then
        for jobId in pairs(data) do
            if jobId ~= game.JobId then
                pcall(function() TS:TeleportToPlaceInstance(game.PlaceId, jobId, LP) end)
                return
            end
        end
    end
    pcall(function() TS:Teleport(game.PlaceId) end)
end

local seaNum = getSea()
local level = getLevel()
local seaLabel = "Sea "..tostring(seaNum)

local function buildQuestsForSea(s)
    local list = {}
    for _, key in ipairs(SEA_QUESTS[s] or {}) do
        local qs = QUESTS[key]
        if qs then
            for i, q in ipairs(qs) do
                local label = string.format("[Lv %d] %s #%d - %s", q[1], key, i, q[2])
                table.insert(list, {label=label, key=key, idx=i, lv=q[1], name=q[2], task=q[3]})
            end
        end
    end
    return list
end

local function bestForLevel(s, lv)
    local list = buildQuestsForSea(s)
    if #list == 0 then return nil end
    local best = nil
    for _, q in ipairs(list) do
        if lv >= q.lv then
            if not best or q.lv >= best.lv then best = q end
        end
    end
    return best or list[1]
end

local currentQuests = buildQuestsForSea(seaNum)
local bestQuest = bestForLevel(seaNum, level)
if bestQuest then
    S.questKey = bestQuest.key
    S.questIdx = bestQuest.idx
end

local cleanedUp = false

local Window = nil
local okWin, winResult = pcall(function()
    return Airflow:CreateWindow({
        Name = "APEX BLOX FRUITS",
        LoadingSubtitle = LP.Name .. " | " .. seaLabel .. " | Lv " .. tostring(level),
        ToggleUIKeybind = Enum.KeyCode.RightShift,
        Keybind = Enum.KeyCode.RightShift,
        Size = UDim2.fromOffset(900, 640),
        Loading = false,
    })
end)
if okWin and winResult then
    Window = winResult
else
    local okMinimal, minimalWindow = pcall(function()
        return Airflow:CreateWindow({Name = "APEX BLOX FRUITS", Loading = false})
    end)
    if okMinimal then Window = minimalWindow end
end
if not Window then error("APEX BLOX FRUITS: CreateWindow failed") end

local function safeTab(name, icon)
    local ok, tab = pcall(function()
        return Window:CreateTab({Name = name, Icon = icon})
    end)
    if ok and tab then return tab end
    local fallbackOk, fallbackTab = pcall(function()
        return Window:CreateTab({Name = name, Icon = "info"})
    end)
    if fallbackOk then return fallbackTab end
    return nil
end

local function notify(title, content, typeName)
    pcall(function()
        if type(Airflow.Notify) == "function" then
            Airflow:Notify({
                Title = title,
                Content = content,
                Type = typeName or "info",
                Duration = 5,
            })
        elseif type(Window.Notify) == "function" then
            Window:Notify({
                Title = title,
                Content = content,
                Type = typeName or "info",
                Duration = 5,
            })
        end
    end)
end

local function setBtnTitle(btn, text)
    if type(btn) ~= "table" then return end
    pcall(function()
        if type(btn.SetTitle) == "function" then
            btn:SetTitle(text)
        elseif btn._title and typeof(btn._title) == "Instance" then
            if btn._title:IsA("TextLabel") or btn._title:IsA("TextButton") then
                btn._title.Text = text
            end
        end
    end)
end

local function numberInput(value)
    local n = tonumber(tostring(value or ""):match("^%s*([+-]?[%d%.]+)"))
    return n
end

local FarmTab = safeTab("Farming", "sprout")
local CombatTab = safeTab("Combat", "sword")
local StatsTab = safeTab("Stats", "bar-chart")
local TPTab = safeTab("Teleport", "map-pin")
local ESPTab = safeTab("ESP", "eye")
local MoveTab = safeTab("Movement", "move")
local MiscTab = safeTab("Misc", "settings")

if FarmTab then
    local autoGroup = FarmTab:CreateGroupbox({Name = "Auto Farm"})
    autoGroup:CreateToggle({
        Name = "Auto Farm",
        Desc = "Smart farm, quest, and enemy targeting",
        Flag = "autofarm",
        CurrentValue = false,
        Callback = function(v)
            S.autoFarm = v
            if v then
                if S.questKey == "" then
                    local bq = bestForLevel(getSea(), getLevel())
                    if bq then S.questKey = bq.key S.questIdx = bq.idx end
                end
                startLoop("farm", farmLoop)
                S.statusText = "Auto Farm ON"
            else
                stopLoop("farm")
                S.statusText = "Idle"
            end
        end,
    })
    autoGroup:CreateInput({
        Name = "Farm Mode",
        Desc = "Smart, Boss, or Nearest",
        Default = "Smart",
        Callback = function(v)
            local mode = tostring(v or "")
            if mode == "Boss" or mode == "Nearest" or mode == "Smart" then S.farmMode = mode end
        end,
    })
    autoGroup:CreateToggle({
        Name = "Auto Quest",
        Desc = "Accept and track the selected quest",
        Flag = "autoquest",
        CurrentValue = true,
        Callback = function(v) S.autoQuest = v end,
    })
    autoGroup:CreateInput({
        Name = "Farm Range",
        Desc = "100 to 2000 studs",
        Default = "600",
        Callback = function(v)
            local n = numberInput(v)
            if n then S.farmRange = math.clamp(n, 100, 2000) end
        end,
    })
    autoGroup:CreateInput({
        Name = "Attack Delay",
        Desc = "0.05 to 0.5 seconds",
        Default = "0.1",
        Callback = function(v)
            local n = numberInput(v)
            if n then S.attackDelay = math.clamp(n, 0.05, 0.5) end
        end,
    })
    autoGroup:CreateToggle({
        Name = "Auto Buso Haki",
        Desc = "Enable Buso while farming",
        Flag = "autobuso",
        CurrentValue = true,
        Callback = function(v) S.autoBuso = v end,
    })

    local collectGroup = FarmTab:CreateGroupbox({Name = "Resources"})
    collectGroup:CreateToggle({Name = "Auto Chest", Desc = "Collect nearby chests", Flag = "autochest", CurrentValue = false, Callback = function(v) S.autoChest = v if v then startLoop("chest", chestLoop) else stopLoop("chest") end end})
    collectGroup:CreateToggle({Name = "Auto Berry", Desc = "Collect berry bushes", Flag = "autoberry", CurrentValue = false, Callback = function(v) S.autoBerry = v if v then startLoop("berry", berryLoop) else stopLoop("berry") end end})
    collectGroup:CreateToggle({Name = "Auto Bone", Desc = "Farm bone enemies", Flag = "autobone", CurrentValue = false, Callback = function(v) S.autoBone = v if v then startLoop("bone", boneLoop) else stopLoop("bone") end end})
    collectGroup:CreateToggle({Name = "Auto Elite", Desc = "Farm elite hunter enemies", Flag = "autoelite", CurrentValue = false, Callback = function(v) S.autoElite = v if v then startLoop("elite", eliteLoop) else stopLoop("elite") end end})
    collectGroup:CreateToggle({Name = "Auto Cake Prince", Desc = "Farm cake prince enemies", Flag = "autocake", CurrentValue = false, Callback = function(v) S.autoCake = v if v then startLoop("cake", cakeLoop) else stopLoop("cake") end end})
    collectGroup:CreateToggle({Name = "Auto Dough King", Desc = "Farm Dough King", Flag = "autodough", CurrentValue = false, Callback = function(v) S.autoDough = v if v then startLoop("dough", doughLoop) else stopLoop("dough") end end})
    collectGroup:CreateToggle({Name = "Auto Material", Desc = "Farm the selected material", Flag = "automaterial", CurrentValue = false, Callback = function(v) S.autoMaterial = v if v then startLoop("material", materialLoop) else stopLoop("material") end end})
    collectGroup:CreateInput({Name = "Material Name", Desc = "Example: Ectoplasm", Default = "Ectoplasm", Callback = function(v) S.materialName = tostring(v or "Ectoplasm") end})
    collectGroup:CreateToggle({Name = "Auto Fruit Sniper", Desc = "Move to nearest fruits", Flag = "autosniper", CurrentValue = false, Callback = function(v) S.autoFruitSniper = v if v then startLoop("sniper", fruitSniperLoop) else stopLoop("sniper") end end})

    local questGroup = FarmTab:CreateGroupbox({Name = "Quest and Status"})
    questGroup:CreateInput({
        Name = "Quest Key",
        Desc = "Example: JungleQuest",
        Default = tostring(S.questKey),
        Callback = function(v)
            local key = tostring(v or "")
            if QUESTS[key] then S.questKey = key else notify("Quest", "Unknown quest key", "error") end
        end,
    })
    questGroup:CreateInput({
        Name = "Quest Index",
        Desc = "Quest step number",
        Default = tostring(S.questIdx),
        Callback = function(v)
            local n = numberInput(v)
            if n then S.questIdx = math.max(1, math.floor(n)) end
        end,
    })
    questGroup:CreateButton({Name = "Force Start Selected Quest", Desc = "Start quest now", Callback = function() if S.questKey ~= "" then task.spawn(tryStartQuest) end end})
    questGroup:CreateButton({
        Name = "Refresh Sea and Level",
        Desc = "Refresh current profile",
        Callback = function()
            seaNum = getSea()
            level = getLevel()
            seaLabel = "Sea " .. tostring(seaNum)
            currentQuests = buildQuestsForSea(seaNum)
            bestQuest = bestForLevel(seaNum, level)
            if bestQuest then S.questKey = bestQuest.key S.questIdx = bestQuest.idx end
            notify("Refreshed", seaLabel .. " | Lv " .. tostring(level), "success")
        end,
    })
    questGroup:CreateInput({
        Name = "Boss Name",
        Desc = "Leave empty for all bosses",
        Default = "",
        Callback = function(v) S.bossName = tostring(v or "") end,
    })

    local statusAction = questGroup:CreateButton({Name = "Action: Idle", Desc = "Live status", Callback = function() notify("Status", S.statusText, "info") end})
    local statusQuest = questGroup:CreateButton({Name = "Quest: none", Desc = "Live quest status", Callback = function() notify("Quest", S.debugQuest, "info") end})
    local statusEnemies = questGroup:CreateButton({Name = "Enemies: 0", Desc = "Visible enemies", Callback = function() notify("Enemies", tostring(S.debugEnemies), "info") end})
    setLoop("statusLoop", true, RunService.Heartbeat, function()
        if tick() - (S.timers.statusUi or 0) < 0.7 then return end
        S.timers.statusUi = tick()
        setBtnTitle(statusAction, "Action: " .. S.debugAction)
        setBtnTitle(statusQuest, "Quest: " .. S.debugQuest)
        setBtnTitle(statusEnemies, "Enemies: " .. tostring(S.debugEnemies))
    end)
end

if CombatTab then
    local attack = CombatTab:CreateGroupbox({Name = "Attack"})
    attack:CreateToggle({Name = "Auto Skills", Desc = "Press Z, X, C, V, F", Flag = "autoskills", CurrentValue = false, Callback = function(v) S.autoSkills = v if v then startLoop("skills", skillsLoop) else stopLoop("skills") end end})
    attack:CreateToggle({Name = "Fast Attack", Desc = "Reduce attack timing and cycle frequency", Flag = "fastattack", CurrentValue = false, Callback = function(v)
        S.fastAttack = v
        if v then S.attackDelay = math.min(S.attackDelay, 0.05) else S.attackDelay = math.max(S.attackDelay, 0.1) end
    end})
    attack:CreateToggle({Name = "Only Attack Quest Target", Desc = "Ignore enemies outside the active quest", Flag = "targetonly", CurrentValue = true, Callback = function(v) S.targetOnly = v end})
    attack:CreateInput({Name = "Skill Delay", Desc = "0.1 to 2 seconds", Default = "0.5", Callback = function(v) local n = numberInput(v) if n then S.skillDelay = math.clamp(n, 0.1, 2) end end})
    attack:CreateToggle({Name = "Kill Aura", Desc = "Attack enemies in range", Flag = "killaura", CurrentValue = false, Callback = function(v) S.killAura = v if v then startLoop("killaura", killAuraLoop) else stopLoop("killaura") end end})
    attack:CreateInput({Name = "Kill Aura Range", Desc = "10 to 200 studs", Default = "30", Callback = function(v) local n = numberInput(v) if n then S.killAuraRange = math.clamp(n, 10, 200) end end})

    local utility = CombatTab:CreateGroupbox({Name = "Aim and Utility"})
    utility:CreateToggle({Name = "Silent Aim", Desc = "Redirect gun shots", Flag = "silentaim", CurrentValue = false, Callback = function(v) S.silentAim = v if v then installSilentAim() end end})
    utility:CreateInput({Name = "Silent Aim FOV", Desc = "50 to 1000 studs", Default = "300", Callback = function(v) local n = numberInput(v) if n then S.silentAimFOV = math.clamp(n, 50, 1000) end end})
    utility:CreateToggle({Name = "Bring Mobs", Desc = "Move nearby enemies closer", Flag = "bringmobs", CurrentValue = false, Callback = function(v) S.bringMobs = v if v then startLoop("bring", bringMobsLoop) else stopLoop("bring") end end})
    utility:CreateInput({Name = "Bring Distance", Desc = "30 to 400 studs", Default = "120", Callback = function(v) local n = numberInput(v) if n then S.bringDist = math.clamp(n, 30, 400) end end})
end

if StatsTab then
    local stats = StatsTab:CreateGroupbox({Name = "Auto Stats"})
    stats:CreateToggle({Name = "Auto Allocate", Desc = "Automatically spend stat points", Flag = "autostats", CurrentValue = false, Callback = function(v) S.autoStats = v if v then startLoop("stats", statsLoop) else stopLoop("stats") end end})
    stats:CreateInput({Name = "Stat", Desc = "Melee, Defense, Sword, Gun, or Demon Fruit", Default = "Melee", Callback = function(v) S.statName = tostring(v or "Melee") end})
    stats:CreateInput({Name = "Points Per Tick", Desc = "1 to 10 points", Default = "1", Callback = function(v) local n = numberInput(v) if n then S.statPoints = math.clamp(math.floor(n), 1, 10) end end})
end

if TPTab then
    local seas = TPTab:CreateGroupbox({Name = "Seas"})
    seas:CreateButton({Name = "Sea 1 (Main)", Desc = "Travel to Sea 1", Callback = function() tpSea(1) end})
    seas:CreateButton({Name = "Sea 2 (Dressrosa)", Desc = "Travel to Sea 2", Callback = function() tpSea(2) end})
    seas:CreateButton({Name = "Sea 3 (Zou)", Desc = "Travel to Sea 3", Callback = function() tpSea(3) end})

    local locations = TPTab:CreateGroupbox({Name = "World Teleport"})
    local locationMap = {}
    local locationNames = {}
    for _, b in ipairs(BOSSES) do
        locationMap[b.name] = b.pos
        table.insert(locationNames, b.name)
    end
    local selectedLoc = locationNames[1] or "Warden"
    locations:CreateInput({Name = "Location", Desc = "Boss or world location name", Default = selectedLoc, Callback = function(v) selectedLoc = tostring(v or "") end})
    locations:CreateButton({Name = "Teleport to Location", Desc = "Teleport to entered location", Callback = function()
        local cf = locationMap[selectedLoc]
        if cf then
            teleportTo(cf + Vector3.new(0, 5, 0))
        else
            local wo = workspace:FindFirstChild("_WorldOrigin")
            local locs = wo and wo:FindFirstChild("Locations")
            local inst = locs and locs:FindFirstChild(selectedLoc)
            local pos = inst and getPos(inst)
            if pos then teleportTo(CFrame.new(pos + Vector3.new(0, 5, 0))) end
        end
    end})
    locations:CreateButton({Name = "Nearest Fruit", Desc = "Teleport to nearest fruit", Callback = function() local best = nearestOf(getFruits(), 1e6) if best and best.part then teleportTo(best.part.CFrame + Vector3.new(0, 3, 0)) end end})
    locations:CreateButton({Name = "Nearest Chest", Desc = "Teleport to nearest chest", Callback = function() local best = nearestOf(getChests(), 1e6) if best and best.part then teleportTo(best.part.CFrame + Vector3.new(0, 3, 0)) end end})
    locations:CreateButton({Name = "Nearest Sea Beast", Desc = "Teleport to nearest sea beast", Callback = function() local best = nearestOf(getSeaBeasts(), 1e6) if best and best.part then teleportTo(best.part.CFrame + Vector3.new(0, 10, 0)) end end})
    locations:CreateButton({Name = "Save Position", Desc = "Save current position", Callback = function() local r = hrp() if r then S.savedPos = r.CFrame notify("Saved", "Position saved", "success") end end})
    locations:CreateButton({Name = "Teleport to Saved", Desc = "Return to saved position", Callback = function() if S.savedPos then teleportTo(S.savedPos) else notify("Teleport", "No position saved", "warning") end end})
end

if ESPTab then
    local targets = ESPTab:CreateGroupbox({Name = "ESP Targets"})
    targets:CreateToggle({Name = "Players", Desc = "Show player ESP", Flag = "espp", CurrentValue = false, Callback = function(v) S.espPlayers = v if v then startLoop("esp", espLoop) end end})
    targets:CreateToggle({Name = "Enemies", Desc = "Show enemy ESP", Flag = "espe", CurrentValue = false, Callback = function(v) S.espEnemies = v if v then startLoop("esp", espLoop) end end})
    targets:CreateToggle({Name = "Bosses", Desc = "Show boss ESP", Flag = "espb", CurrentValue = false, Callback = function(v) S.espBosses = v if v then startLoop("esp", espLoop) end end})
    targets:CreateToggle({Name = "Fruits", Desc = "Show fruit ESP", Flag = "espf", CurrentValue = false, Callback = function(v) S.espFruits = v if v then startLoop("esp", espLoop) end end})
    targets:CreateToggle({Name = "Chests", Desc = "Show chest ESP", Flag = "espc", CurrentValue = false, Callback = function(v) S.espChests = v if v then startLoop("esp", espLoop) end end})
    targets:CreateToggle({Name = "Berries", Desc = "Show berry ESP", Flag = "espbr", CurrentValue = false, Callback = function(v) S.espBerries = v if v then startLoop("esp", espLoop) end end})
    targets:CreateToggle({Name = "Sea Beasts", Desc = "Show sea beast ESP", Flag = "espsb", CurrentValue = false, Callback = function(v) S.espSeaBeasts = v if v then startLoop("esp", espLoop) end end})

    local world = ESPTab:CreateGroupbox({Name = "World"})
    world:CreateToggle({
        Name = "Fullbright",
        Desc = "Brighten the world",
        Flag = "fb",
        CurrentValue = false,
        Callback = function(v)
            S.fullbright = v
            pcall(function()
                if v then
                    Light.Ambient = Color3.new(1,1,1)
                    Light.OutdoorAmbient = Color3.new(1,1,1)
                    Light.Brightness = 2
                else
                    Light.Ambient = origLight.Ambient
                    Light.OutdoorAmbient = origLight.OutdoorAmbient
                    Light.Brightness = origLight.Brightness
                end
            end)
        end,
    })
end

if MoveTab then
    local move = MoveTab:CreateGroupbox({Name = "Movement"})
    move:CreateInput({Name = "WalkSpeed", Desc = "16 to 250", Default = "16", Callback = function(v) local n = numberInput(v) if n then S.speedVal = math.clamp(n, 16, 250) if not S.running["speed"] then startLoop("speed", speedLoop) end end end})
    move:CreateInput({Name = "JumpPower", Desc = "50 to 500", Default = "50", Callback = function(v) local n = numberInput(v) if n then S.jumpVal = math.clamp(n, 50, 500) if not S.running["jump"] then startLoop("jump", jumpLoop) end end end})
    move:CreateToggle({Name = "Infinite Jump", Desc = "Jump repeatedly while held", Flag = "infjump", CurrentValue = false, Callback = function(v) S.infJump = v end})
    move:CreateToggle({Name = "Noclip", Desc = "Disable character collision", Flag = "noclip", CurrentValue = false, Callback = function(v)
        S.noclip = v
        if v then
            startLoop("noclip", noclipLoop)
        else
            stopLoop("noclip")
            for p, state in pairs(S.noclipSaved) do pcall(function() if p and p.Parent then p.CanCollide = state end end) end
            table.clear(S.noclipSaved)
        end
    end})
    move:CreateToggle({Name = "Fly", Desc = "Mobile and keyboard fly", Flag = "fly", CurrentValue = false, Callback = function(v)
        S.fly = v
        if v then
            startLoop("fly", flyLoop)
        else
            stopLoop("fly")
            destroyFly()
            local h = hum()
            if h then pcall(function() h.PlatformStand = false end) end
        end
    end})
    move:CreateInput({Name = "Fly Speed", Desc = "20 to 300 studs", Default = "80", Callback = function(v) local n = numberInput(v) if n then S.flySpd = math.clamp(n, 20, 300) end end})
end

if MiscTab then
    local misc = MiscTab:CreateGroupbox({Name = "Server"})
    misc:CreateToggle({Name = "Anti-AFK", Desc = "Prevent idle kick", Flag = "antiafk", CurrentValue = true, Callback = function(v) S.antiAfk = v end})
    misc:CreateButton({Name = "Rejoin Server", Desc = "Rejoin this server", Callback = function() pcall(function() TS:Teleport(game.PlaceId, LP) end) end})
    misc:CreateButton({Name = "Server Hop", Desc = "Join another server", Callback = function() serverHop() end})
    misc:CreateButton({Name = "Unload Script", Desc = "Stop APEX Blox Fruits", Callback = function() if _G.ApexBF_Cleanup then pcall(_G.ApexBF_Cleanup) end end})
end

addConn(UIS.JumpRequest:Connect(function()
    if S.infJump then
        local h = hum()
        if h then pcall(function() h:ChangeState(Enum.HumanoidStateType.Jumping) end) end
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

local lastSeaCheck = 0
setLoop("seaLoop", true, RunService.Heartbeat, function()
    if cleanedUp or tick() - lastSeaCheck < 5 then return end
    lastSeaCheck = tick()
    local newSea = getSea()
    local newLevel = getLevel()
    if newSea ~= seaNum then
        seaNum = newSea
        seaLabel = "Sea " .. tostring(seaNum)
        currentQuests = buildQuestsForSea(seaNum)
        bestQuest = bestForLevel(seaNum, newLevel)
        if bestQuest then S.questKey = bestQuest.key S.questIdx = bestQuest.idx end
        notify("Sea Changed", seaLabel .. " | Lv " .. tostring(newLevel), "info")
    end
    if newLevel ~= level then level = newLevel end
end)

_G.ApexBF_Cleanup = function()
    if cleanedUp then return end
    cleanedUp = true
    for name in pairs(S.running) do S.running[name] = false end
    for _, c in ipairs(S.conns) do pcall(function() c:Disconnect() end) end
    table.clear(S.conns)
    for name in pairs(loops) do setLoop(name, false) end
    table.clear(loops)
    for inst in pairs(S.espCache) do clearESP(inst) end
    for p, state in pairs(S.noclipSaved) do
        pcall(function() if p and p.Parent then p.CanCollide = state end end)
    end
    table.clear(S.noclipSaved)
    destroyFly()
    local h = hum()
    if h then pcall(function() h.WalkSpeed = 16 h.UseJumpPower = true h.JumpPower = 50 h.PlatformStand = false end) end
    pcall(function()
        Light.Ambient = origLight.Ambient
        Light.OutdoorAmbient = origLight.OutdoorAmbient
        Light.Brightness = origLight.Brightness
    end)
    if Window and type(Window.Destroy) == "function" then pcall(function() Window:Destroy() end) end
    _G.ApexBF_Cleanup = nil
end

notify("APEX BLOX FRUITS", seaLabel .. " | Lv " .. tostring(level) .. " | v4.0", "info")