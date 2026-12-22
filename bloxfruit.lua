if _G.ApexBF_Cleanup then pcall(_G.ApexBF_Cleanup) end

local Airflow = loadstring(game:HttpGet("https://raw.githubusercontent.com/bobloscript/Robly_Airflow/main/Source.luau"))()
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
    if hasQuest and S.autoQuest then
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

local Window = Airflow:CreateWindow({
    Name = "APEX BLOX FRUITS",
    LoadingSubtitle = LP.Name.." | "..seaLabel.." | Lv "..tostring(level),
    Icon = "anchor",
    ToggleUIKeybind = "RightShift",
    ConfigurationSaving = {Enabled = false},
    Home = {Tier = "Free", Stats = {"Players","FPS","Ping"}, SupportedExecutors = {"Delta","Potassium","Codex"}},
})

local FarmTab = Window:CreateTab({Name = "Farming", Icon = "sprout", Desc = "Auto farm and quests"})
local CombatTab = Window:CreateTab({Name = "Combat", Icon = "sword", Desc = "Attack and aim"})
local StatsTab = Window:CreateTab({Name = "Stats", Icon = "bar-chart", Desc = "Auto allocate stats"})
local TPTab = Window:CreateTab({Name = "Teleport", Icon = "map-pin", Desc = "Seas and world"})
local ESPTab = Window:CreateTab({Name = "ESP", Icon = "eye", Desc = "Visual overlays"})
local MoveTab = Window:CreateTab({Name = "Movement", Icon = "move", Desc = "Speed, fly, noclip"})
local MiscTab = Window:CreateTab({Name = "Misc", Icon = "settings", Desc = "Extra tools"})

local FarmL = FarmTab:AddLeftGroupbox({Name = "Auto Farm", Icon = "crosshair"})
local FarmR = FarmTab:AddRightGroupbox({Name = "Quest + Debug", Icon = "list"})

FarmL:CreateToggle({Name = "Auto Farm", Flag = "autofarm", CurrentValue = false, Callback = function(v)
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
end})

FarmL:CreateDropdown({Name = "Farm Mode", Options = {"Smart","Boss","Nearest"}, CurrentOption = {"Smart"}, Callback = function(v)
    S.farmMode = type(v) == "table" and v[1] or v
end})

FarmL:CreateToggle({Name = "Auto Quest", Flag = "autoquest", CurrentValue = true, Callback = function(v) S.autoQuest = v end})
FarmL:CreateSlider({Name = "Farm Range", Range = {100,2000}, Increment = 50, Suffix = " studs", CurrentValue = 600, Callback = function(v) S.farmRange = v end})
FarmL:CreateSlider({Name = "Attack Delay", Range = {0.05,0.5}, Increment = 0.01, Suffix = " s", CurrentValue = 0.1, Callback = function(v) S.attackDelay = v end})
FarmL:CreateToggle({Name = "Auto Buso Haki", Flag = "autobuso", CurrentValue = true, Callback = function(v) S.autoBuso = v end})

FarmL:CreateToggle({Name = "Auto Chest", Flag = "autochest", CurrentValue = false, Callback = function(v)
    S.autoChest = v
    if v then startLoop("chest", chestLoop) else stopLoop("chest") end
end})
FarmL:CreateToggle({Name = "Auto Berry", Flag = "autoberry", CurrentValue = false, Callback = function(v)
    S.autoBerry = v
    if v then startLoop("berry", berryLoop) else stopLoop("berry") end
end})
FarmL:CreateToggle({Name = "Auto Bone", Flag = "autobone", CurrentValue = false, Callback = function(v)
    S.autoBone = v
    if v then startLoop("bone", boneLoop) else stopLoop("bone") end
end})
FarmL:CreateToggle({Name = "Auto Elite", Flag = "autoelite", CurrentValue = false, Callback = function(v)
    S.autoElite = v
    if v then startLoop("elite", eliteLoop) else stopLoop("elite") end
end})
FarmL:CreateToggle({Name = "Auto Cake Prince", Flag = "autocake", CurrentValue = false, Callback = function(v)
    S.autoCake = v
    if v then startLoop("cake", cakeLoop) else stopLoop("cake") end
end})
FarmL:CreateToggle({Name = "Auto Dough King", Flag = "autodough", CurrentValue = false, Callback = function(v)
    S.autoDough = v
    if v then startLoop("dough", doughLoop) else stopLoop("dough") end
end})
FarmL:CreateToggle({Name = "Auto Material", Flag = "automaterial", CurrentValue = false, Callback = function(v)
    S.autoMaterial = v
    if v then startLoop("material", materialLoop) else stopLoop("material") end
end})
FarmL:CreateDropdown({Name = "Material", Options = {"Ectoplasm","Conjured Cocoa","Demonic Wisp","Dragon Scale","Mystic Droplet","Magma Ore","Fish Tail","Leather","Scrap Metal","Gunpowder"}, CurrentOption = {"Ectoplasm"}, Callback = function(v) S.materialName = type(v) == "table" and v[1] or v end})
FarmL:CreateToggle({Name = "Auto Fruit Sniper", Flag = "autosniper", CurrentValue = false, Callback = function(v)
    S.autoFruitSniper = v
    if v then startLoop("sniper", fruitSniperLoop) else stopLoop("sniper") end
end})

FarmR:CreateLabel({Text = "Status", UpdateRate = 0.5, Update = function() return "Action: "..S.debugAction end})
FarmR:CreateLabel({Text = "Quest", UpdateRate = 1, Update = function() return "Live: "..S.debugQuest end})
FarmR:CreateLabel({Text = "Enemies", UpdateRate = 1, Update = function() return "Visible: "..tostring(S.debugEnemies) end})
FarmR:CreateLabel({Text = "Profile", UpdateRate = 2, Update = function() return "Lv "..tostring(level).." | "..seaLabel.." | "..tostring(getBeli()).." Beli" end})

local questLabels = {}
for _, q in ipairs(currentQuests) do table.insert(questLabels, q.label) end
if #questLabels == 0 then questLabels = {"(no quests)"} end
local initialLabel = (bestQuest and bestQuest.label) or questLabels[1]

FarmR:CreateDropdown({Name = "Quest", Options = questLabels, CurrentOption = {initialLabel}, Callback = function(v)
    local chosen = type(v) == "table" and v[1] or v
    for _, q in ipairs(currentQuests) do
        if q.label == chosen then
            S.questKey = q.key
            S.questIdx = q.idx
            return
        end
    end
end})

FarmR:CreateButton({Name = "Force Start Selected Quest", Callback = function()
    if S.questKey ~= "" then task.spawn(tryStartQuest) end
end})

FarmR:CreateButton({Name = "Refresh Sea + Level", Callback = function()
    seaNum = getSea()
    level = getLevel()
    seaLabel = "Sea "..tostring(seaNum)
    currentQuests = buildQuestsForSea(seaNum)
    bestQuest = bestForLevel(seaNum, level)
    if bestQuest then S.questKey = bestQuest.key S.questIdx = bestQuest.idx end
    Window:Notify({Title = "Refreshed", Text = seaLabel.." | Lv "..tostring(level), Type = "Info"})
end})

local bossLabels = {"(none)"}
for _, b in ipairs(BOSSES) do table.insert(bossLabels, string.format("[Lv %d] %s", b.lv, b.name)) end

FarmR:CreateDropdown({Name = "Boss", Options = bossLabels, CurrentOption = {"(none)"}, Callback = function(v)
    local chosen = type(v) == "table" and v[1] or v
    if chosen == "(none)" then S.bossName = ""
    else S.bossName = chosen:gsub("^%[Lv %d+%] ", "") end
end})

local CombL = CombatTab:AddLeftGroupbox({Name = "Attack", Icon = "zap"})
local CombR = CombatTab:AddRightGroupbox({Name = "Aim + Utility", Icon = "target"})

CombL:CreateToggle({Name = "Auto Skills", Flag = "autoskills", CurrentValue = false, Callback = function(v)
    S.autoSkills = v
    if v then startLoop("skills", skillsLoop) else stopLoop("skills") end
end})
CombL:CreateSlider({Name = "Skill Delay", Range = {0.1,2}, Increment = 0.1, Suffix = " s", CurrentValue = 0.5, Callback = function(v) S.skillDelay = v end})
CombL:CreateToggle({Name = "Kill Aura", Flag = "killaura", CurrentValue = false, Callback = function(v)
    S.killAura = v
    if v then startLoop("killaura", killAuraLoop) else stopLoop("killaura") end
end})
CombL:CreateSlider({Name = "Kill Aura Range", Range = {10,200}, Increment = 5, Suffix = " studs", CurrentValue = 30, Callback = function(v) S.killAuraRange = v end})

CombR:CreateToggle({Name = "Silent Aim", Flag = "silentaim", CurrentValue = false, Callback = function(v)
    S.silentAim = v
    if v then installSilentAim() end
end})
CombR:CreateSlider({Name = "Silent Aim FOV", Range = {50,1000}, Increment = 25, Suffix = " studs", CurrentValue = 300, Callback = function(v) S.silentAimFOV = v end})
CombR:CreateToggle({Name = "Bring Mobs", Flag = "bringmobs", CurrentValue = false, Callback = function(v)
    S.bringMobs = v
    if v then startLoop("bring", bringMobsLoop) else stopLoop("bring") end
end})
CombR:CreateSlider({Name = "Bring Distance", Range = {30,400}, Increment = 10, Suffix = " studs", CurrentValue = 120, Callback = function(v) S.bringDist = v end})

local StatL = StatsTab:AddLeftGroupbox({Name = "Auto Stats", Icon = "bar-chart"})

StatL:CreateToggle({Name = "Auto Allocate", Flag = "autostats", CurrentValue = false, Callback = function(v)
    S.autoStats = v
    if v then startLoop("stats", statsLoop) else stopLoop("stats") end
end})
StatL:CreateDropdown({Name = "Stat", Options = {"Melee","Defense","Sword","Gun","Demon Fruit"}, CurrentOption = {"Melee"}, Callback = function(v) S.statName = type(v) == "table" and v[1] or v end})
StatL:CreateSlider({Name = "Points Per Tick", Range = {1,10}, Increment = 1, CurrentValue = 1, Callback = function(v) S.statPoints = v end})

local TPL = TPTab:AddLeftGroupbox({Name = "Seas", Icon = "waves"})
local TPR = TPTab:AddRightGroupbox({Name = "World TP", Icon = "map-pin"})

TPL:CreateButton({Name = "Sea 1 (Main)", Callback = function() tpSea(1) end})
TPL:CreateButton({Name = "Sea 2 (Dressrosa)", Callback = function() tpSea(2) end})
TPL:CreateButton({Name = "Sea 3 (Zou)", Callback = function() tpSea(3) end})

local locationMap = {}
local locationLabels = {}

local function rebuildLocations()
    table.clear(locationMap)
    table.clear(locationLabels)
    for _, b in ipairs(BOSSES) do
        locationMap[b.name] = b.pos
        table.insert(locationLabels, b.name)
    end
    local wo = workspace:FindFirstChild("_WorldOrigin")
    if wo then
        local locs = wo:FindFirstChild("Locations")
        if locs then
            for _, p in ipairs(locs:GetChildren()) do
                if p.Name ~= "" and not locationMap[p.Name] then
                    local pos = getPos(p)
                    if pos then
                        locationMap[p.Name] = CFrame.new(pos)
                        table.insert(locationLabels, p.Name)
                    end
                end
            end
        end
    end
    table.sort(locationLabels)
end

rebuildLocations()
local selectedLoc = locationLabels[1] or "Warden"

TPL:CreateDropdown({Name = "Location", Options = locationLabels, CurrentOption = {selectedLoc}, Callback = function(v) selectedLoc = type(v) == "table" and v[1] or v end})
TPL:CreateButton({Name = "TP to Location", Callback = function()
    local cf = locationMap[selectedLoc]
    if cf then teleportTo(cf + Vector3.new(0, 5, 0)) end
end})
TPL:CreateButton({Name = "Refresh Locations", Callback = function() rebuildLocations() end})

TPR:CreateButton({Name = "TP to Nearest Fruit", Callback = function()
    local best = nearestOf(getFruits(), 1e6)
    if best and best.part then teleportTo(best.part.CFrame + Vector3.new(0, 3, 0)) end
end})
TPR:CreateButton({Name = "TP to Nearest Chest", Callback = function()
    local best = nearestOf(getChests(), 1e6)
    if best and best.part then teleportTo(best.part.CFrame + Vector3.new(0, 3, 0)) end
end})
TPR:CreateButton({Name = "TP to Nearest Sea Beast", Callback = function()
    local best = nearestOf(getSeaBeasts(), 1e6)
    if best and best.part then teleportTo(best.part.CFrame + Vector3.new(0, 10, 0)) end
end})
TPR:CreateButton({Name = "Save Position", Callback = function()
    local r = hrp()
    if r then S.savedPos = r.CFrame end
end})
TPR:CreateButton({Name = "TP to Saved", Callback = function()
    if S.savedPos then teleportTo(S.savedPos) end
end})

local EL = ESPTab:AddLeftGroupbox({Name = "ESP Targets", Icon = "eye"})
local ER = ESPTab:AddRightGroupbox({Name = "World", Icon = "sun"})

EL:CreateToggle({Name = "Players", Flag = "espp", CurrentValue = false, Callback = function(v)
    S.espPlayers = v
    if v then startLoop("esp", espLoop) end
end})
EL:CreateToggle({Name = "Enemies", Flag = "espe", CurrentValue = false, Callback = function(v)
    S.espEnemies = v
    if v then startLoop("esp", espLoop) end
end})
EL:CreateToggle({Name = "Bosses", Flag = "espb", CurrentValue = false, Callback = function(v)
    S.espBosses = v
    if v then startLoop("esp", espLoop) end
end})
EL:CreateToggle({Name = "Fruits", Flag = "espf", CurrentValue = false, Callback = function(v)
    S.espFruits = v
    if v then startLoop("esp", espLoop) end
end})
EL:CreateToggle({Name = "Chests", Flag = "espc", CurrentValue = false, Callback = function(v)
    S.espChests = v
    if v then startLoop("esp", espLoop) end
end})
EL:CreateToggle({Name = "Berries", Flag = "espbr", CurrentValue = false, Callback = function(v)
    S.espBerries = v
    if v then startLoop("esp", espLoop) end
end})
EL:CreateToggle({Name = "Sea Beasts", Flag = "espsb", CurrentValue = false, Callback = function(v)
    S.espSeaBeasts = v
    if v then startLoop("esp", espLoop) end
end})

ER:CreateToggle({Name = "Fullbright", Flag = "fb", CurrentValue = false, Callback = function(v)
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
end})

local ML = MoveTab:AddLeftGroupbox({Name = "Speed / Jump", Icon = "move"})
local MR = MoveTab:AddRightGroupbox({Name = "Fly / Noclip", Icon = "wind"})

ML:CreateSlider({Name = "WalkSpeed", Range = {16,250}, Increment = 1, Suffix = " studs", CurrentValue = 16, Callback = function(v)
    S.speedVal = v
    if not S.running["speed"] then startLoop("speed", speedLoop) end
end})
ML:CreateSlider({Name = "JumpPower", Range = {50,500}, Increment = 1, Suffix = " studs", CurrentValue = 50, Callback = function(v)
    S.jumpVal = v
    if not S.running["jump"] then startLoop("jump", jumpLoop) end
end})
ML:CreateToggle({Name = "Infinite Jump", Flag = "infjump", CurrentValue = false, Callback = function(v) S.infJump = v end})

MR:CreateToggle({Name = "Noclip", Flag = "noclip", CurrentValue = false, Callback = function(v)
    S.noclip = v
    if v then
        startLoop("noclip", noclipLoop)
    else
        stopLoop("noclip")
        for p, state in pairs(S.noclipSaved) do
            pcall(function() if p and p.Parent then p.CanCollide = state end end)
        end
        table.clear(S.noclipSaved)
    end
end})

MR:CreateToggle({Name = "Fly", Flag = "fly", CurrentValue = false, Callback = function(v)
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
MR:CreateSlider({Name = "Fly Speed", Range = {20,300}, Increment = 5, Suffix = " studs", CurrentValue = 80, Callback = function(v) S.flySpd = v end})

local MisL = MiscTab:AddLeftGroupbox({Name = "Server", Icon = "globe"})

MisL:CreateToggle({Name = "Anti-AFK", Flag = "antiafk", CurrentValue = true, Callback = function(v) S.antiAfk = v end})
MisL:CreateButton({Name = "Rejoin Server", Callback = function() pcall(function() TS:Teleport(game.PlaceId, LP) end) end})
MisL:CreateButton({Name = "Server Hop", Callback = function() serverHop() end})
MisL:CreateButton({Name = "Unload Script", Callback = function() if _G.ApexBF_Cleanup then pcall(_G.ApexBF_Cleanup) end end})

addConn(UIS.JumpRequest:Connect(function()
    if S.infJump then
        local h = hum()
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

task.spawn(function()
    while true do
        task.wait(5)
        local newSea = getSea()
        local newLevel = getLevel()
        if newSea ~= seaNum then
            seaNum = newSea
            seaLabel = "Sea "..tostring(seaNum)
            currentQuests = buildQuestsForSea(seaNum)
            bestQuest = bestForLevel(seaNum, newLevel)
            if bestQuest then S.questKey = bestQuest.key S.questIdx = bestQuest.idx end
            Window:Notify({Title = "Sea Changed", Text = seaLabel.." | Lv "..tostring(newLevel), Type = "Info"})
        end
        if newLevel ~= level then level = newLevel end
    end
end)

_G.ApexBF_Cleanup = function()
    for name in pairs(S.running) do S.running[name] = false end
    for _, c in ipairs(S.conns) do pcall(function() c:Disconnect() end) end
    table.clear(S.conns)
    for inst in pairs(S.espCache) do clearESP(inst) end
    for p, state in pairs(S.noclipSaved) do
        pcall(function() if p and p.Parent then p.CanCollide = state end end)
    end
    table.clear(S.noclipSaved)
    destroyFly()
    local h = hum()
    if h then pcall(function() h.WalkSpeed=16 h.UseJumpPower=true h.JumpPower=50 h.PlatformStand=false end) end
    pcall(function()
        Light.Ambient = origLight.Ambient
        Light.OutdoorAmbient = origLight.OutdoorAmbient
        Light.Brightness = origLight.Brightness
    end)
    if Window and Window.Destroy then pcall(function() Window:Destroy() end) end
    _G.ApexBF_Cleanup = nil
end

Window:Notify({Title = "APEX BLOX FRUITS", Text = seaLabel.." | Lv "..tostring(level).." | v4.0", Type = "Info"})