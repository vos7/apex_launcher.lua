if _G.ApexHub_Cleanup then pcall(_G.ApexHub_Cleanup) end

local Airflow = loadstring(game:HttpGet("https://raw.githubusercontent.com/bobloscript/Robly_Airflow/main/Source.luau"))()
local Players      = game:GetService("Players")
local RunService   = game:GetService("RunService")
local UIS          = game:GetService("UserInputService")
local VU           = game:GetService("VirtualUser")
local VIM          = game:GetService("VirtualInputManager")
local RS           = game:GetService("ReplicatedStorage")
local CS           = game:GetService("CollectionService")
local Light        = game:GetService("Lighting")
local TS           = game:GetService("TeleportService")
local LP           = Players.LocalPlayer

local function char() return LP.Character end
local function hrp() local c = char() return c and c:FindFirstChild("HumanoidRootPart") end
local function hum() local c = char() return c and c:FindFirstChildOfClass("Humanoid") end
local function alive() local c, h = char(), hum() return c and h and h.Health > 0 end

local Remotes = RS:FindFirstChild("Remotes")
local CommF = Remotes and Remotes:FindFirstChild("CommF_")
local Net = RS:FindFirstChild("Modules") and RS.Modules:FindFirstChild("Net")
local RegisterAttack = Net and (Net:FindFirstChild("RE/RegisterAttack") or Net:FindFirstChild("RegisterAttack"))
local RegisterHit = Net and (Net:FindFirstChild("RE/RegisterHit") or Net:FindFirstChild("RegisterHit"))
local ShootGunEvent = Remotes and Remotes:FindFirstChild("ShootGunEvent")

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
    if inst:IsA("Model") then
        local ok, piv = pcall(function() return inst:GetPivot().Position end)
        if ok and piv then return piv end
        local prim = inst.PrimaryPart
        if prim then return prim.Position end
    end
    return nil
end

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
            table.insert(list, {model = inst.Parent, part = inst})
        end
    end
    return list
end

local function getBerries()
    local list = {}
    for _, inst in ipairs(CS:GetTagged("BerryBush")) do
        local p = inst:IsA("BasePart") and inst or inst:FindFirstChildWhichIsA("BasePart")
        if p then table.insert(list, {model = inst, part = p}) end
    end
    return list
end

local function getSeaBeasts()
    local list = {}
    local folder = workspace:FindFirstChild("SeaBeasts")
    if folder then
        for _, m in ipairs(folder:GetChildren()) do
            local p = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChildWhichIsA("BasePart")
            if p then table.insert(list, {model = m, part = p, name = m.Name}) end
        end
    end
    return list
end

local FRUIT_NAMES = {
Rocket=true,Spin=true,Chop=true,Spring=true,Bomb=true,Smoke=true,Spike=true,Flame=true,Falcon=true,Ice=true,
Sand=true,Dark=true,Diamond=true,Light=true,Rubber=true,Barrier=true,Ghost=true,Magma=true,Door=true,Quake=true,
Buddha=true,Love=true,Spider=true,Sound=true,Phoenix=true,Portal=true,Rumble=true,Pain=true,Blizzard=true,
Gravity=true,Mammoth=true,["T-Rex"]=true,Dough=true,Shadow=true,Venom=true,Control=true,Spirit=true,Dragon=true,
Leopard=true,Kitsune=true,Yeti=true,Gas=true,Blade=true,Creation=true,Eagle=true
}

local function getFruits()
    local list = {}
    local folder = workspace:FindFirstChild("Fruits")
    if folder then
        for _, f in ipairs(folder:GetChildren()) do
            local p = f:FindFirstChild("Handle") or f:FindFirstChildWhichIsA("BasePart")
            if p then table.insert(list, {model = f, part = p, name = f.Name}) end
        end
    end
    for _, obj in ipairs(workspace:GetChildren()) do
        if obj:IsA("Tool") and FRUIT_NAMES[obj.Name] then
            local p = obj:FindFirstChild("Handle")
            if p then table.insert(list, {model = obj, part = p, name = obj.Name}) end
        end
    end
    return list
end

local S = {
    autoFarm=false, farmMode="Smart", autoQuest=true, autoBuso=true,
    attackDelay=0.09, farmRange=600, fastAttack=false, skipBoss=false,
    autoChest=false, autoBerry=false, autoBone=false, autoElite=false,
    autoCake=false, autoDough=false, autoMaterial=false, materialName="Ectoplasm",
    autoStats=false, statName="Melee", statPoints=1,
    silentAim=false, bringMobs=false, bringDist=120,
    espPlayers=false, espEnemies=false, espBosses=false, espFruits=false,
    espChests=false, espBerries=false, espSeaBeasts=false,
    speedVal=16, jumpVal=50, infJump=false, fly=false, flySpd=80, noclip=false,
    antiAfk=true, fullbright=false, autoRejoin=false,
    statusText="Idle", debugQuest="?", debugEnemies=0, debugAction="Idle",
    savedPos=nil, questKey="", questIdx=1,
    loops={}, conns={}, espCache={}, timers={}, hooksInstalled=false, noclipSaved={},
}

local origLight = {Ambient=Light.Ambient, OutdoorAmbient=Light.OutdoorAmbient, Brightness=Light.Brightness}

local function addConn(c) table.insert(S.conns,c) return c end
local function setLoop(n,on,ev,fn)
    if on and not S.loops[n] and ev and fn then S.loops[n]=ev:Connect(fn)
    elseif not on and S.loops[n] then S.loops[n]:Disconnect() S.loops[n]=nil end
end
local function throttle(key,dt)
    local now = tick()
    if now - (S.timers[key] or 0) < dt then return false end
    S.timers[key] = now
    return true
end

local function nearestOf(list, maxDist)
    local r = hrp() if not r then return nil end
    local best, bd = nil, maxDist or math.huge
    for _, item in ipairs(list) do
        local p = item.part or item:FindFirstChild("HumanoidRootPart") or item:FindFirstChild("UpperTorso")
        if p and p.Parent then
            local d = (p.Position - r.Position).Magnitude
            if d < bd then bd = d best = item end
        end
    end
    return best, bd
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

local ISLANDS_S1 = {
    ["Starter Island"] = CFrame.new(1053,16,1518),
    ["Jungle"] = CFrame.new(-1450,45,20),
    ["Pirate Village"] = CFrame.new(-1150,45,380),
    ["Desert"] = CFrame.new(-1100,20,-350),
    ["Frozen Village"] = CFrame.new(-1250,15,-1100),
    ["Marineford"] = CFrame.new(-2000,20,-4200),
    ["Skylands"] = CFrame.new(-4800,400,-2500),
    ["Prison"] = CFrame.new(4800,20,4200),
    ["Colosseum"] = CFrame.new(-1550,25,-700),
    ["Magma Village"] = CFrame.new(-5250,20,-750),
    ["Fishman"] = CFrame.new(61100,21,1560),
    ["Fountain City"] = CFrame.new(5200,20,4200),
}

local seaNum = getSea()
local level = getLevel()
local seaLabel = "Sea " .. tostring(seaNum)

local function buildQuestListForSea(s)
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

local function findBestQuest(s, lv)
    local list = buildQuestListForSea(s)
    if #list == 0 then return nil end
    local best = nil
    for _, q in ipairs(list) do
        if lv >= q.lv then
            if not best or q.lv >= best.lv then best = q end
        end
    end
    return best or list[1]
end

local currentQuests = buildQuestListForSea(seaNum)
local bestQuest = findBestQuest(seaNum, level)
if bestQuest then
    S.questKey = bestQuest.key
    S.questIdx = bestQuest.idx
end

local function getQuestData(key, idx)
    local qs = QUESTS[key]
    if qs and qs[idx] then
        local q = qs[idx]
        return {key=key, idx=idx, lv=q[1], name=q[2], task=q[3]}
    end
    return nil
end

local function findQuestLocation(questKey)
    local wo = workspace:FindFirstChild("_WorldOrigin")
    local locs = wo and wo:FindFirstChild("Locations")
    if not locs then return nil end

    local part = locs:FindFirstChild(questKey)
    if part then
        local pos = getPos(part)
        if pos then return pos end
    end

    local noNum = questKey:gsub("%d+$", "")
    part = locs:FindFirstChild(noNum)
    if part then
        local pos = getPos(part)
        if pos then return pos end
    end

    local spaced = noNum:gsub("(%l)(%u)", "%1 %2")
    part = locs:FindFirstChild(spaced)
    if part then
        local pos = getPos(part)
        if pos then return pos end
    end

    local target = noNum:lower():gsub("%s+", "")
    for _, child in ipairs(locs:GetChildren()) do
        local cname = child.Name:lower():gsub("%s+", "")
        if cname == target or cname:find(target, 1, true) then
            local pos = getPos(child)
            if pos then return pos end
        end
    end
    return nil
end

local function findEnemySpawnLocation(questKey, idx)
    local wo = workspace:FindFirstChild("_WorldOrigin")
    local spawns = wo and wo:FindFirstChild("EnemySpawns")
    if not spawns then return nil end

    local qData = getQuestData(questKey, idx)
    if qData then
        for enemyName in pairs(qData.task) do
            local s = spawns:FindFirstChild(enemyName)
            if s then
                local pos = getPos(s)
                if pos then return pos end
            end
        end
    end

    local qs = QUESTS[questKey]
    if qs then
        for _, q in ipairs(qs) do
            for enemyName in pairs(q[3]) do
                local s = spawns:FindFirstChild(enemyName)
                if s then
                    local pos = getPos(s)
                    if pos then return pos end
                end
            end
        end
    end
    return nil
end

local function isBossEnemy(m)
    if not m then return false end
    if m:GetAttribute("IsBoss") or m:GetAttribute("RaidBoss") then return true end
    local mn = m.Name:lower()
    for _, b in ipairs(BOSSES) do
        local bn = b.name:lower()
        if mn:find(bn, 1, true) or bn:find(mn, 1, true) then return true end
    end
    return false
end

local function equipWeapon()
    local c = char() if not c then return nil end
    local h = hum() if not h then return nil end
    local cur = c:FindFirstChildOfClass("Tool")
    if cur then
        local nm = cur.Name
        if nm ~= "Buso" and nm ~= "Geppo" and nm ~= "Soru" and nm ~= "Ken" and nm ~= "Blox Fruit" then
            return cur
        end
    end
    local bp = LP:FindFirstChild("Backpack")
    if not bp then return nil end
    local chosen, bestScore = nil, -1
    for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") then
            local tip = t.ToolTip or ""
            local score = 0
            if tip == "Sword" then score = 40
            elseif tip == "Melee" then score = 35
            elseif tip == "Blox Fruit" then score = 30
            elseif tip == "Gun" then score = 25 end
            local nm = t.Name:lower()
            if nm:find("cursed") or nm:find("bisento") or nm:find("dark blade") or nm:find("kikoku") or nm:find("shark") then
                score = score + 50
            end
            if score > bestScore then bestScore = score chosen = t end
        end
    end
    if chosen then pcall(function() h:EquipTool(chosen) end) end
    return chosen
end

local function attackEnemy(enemy)
    if not enemy then return end
    local root = hrp() if not root then return end
    local er = enemy:FindFirstChild("HumanoidRootPart")
    if not er then return end

    pcall(function()
        root.CFrame = er.CFrame * CFrame.new(0, 4, 0)
    end)

    local parts = {}
    for _, d in ipairs(enemy:GetDescendants()) do
        if d:IsA("BasePart") then
            table.insert(parts, {enemy, d})
        end
    end
    if #parts == 0 then
        parts = {{enemy, er}}
    end

    if S.fastAttack then
        if RegisterHit then pcall(function() RegisterHit:FireServer(parts) end) end
    else
        if RegisterAttack then pcall(function() RegisterAttack:FireServer(0.1) end) end
        if RegisterHit then pcall(function() RegisterHit:FireServer(parts) end) end
    end

    local tool = char():FindFirstChildOfClass("Tool") or equipWeapon()
    if tool then
        pcall(function() tool:Activate() end)
        local rem = tool:FindFirstChild("LeftClickRemote")
        if rem then
            local dir = er.Position - root.Position
            if dir.Magnitude > 0 then dir = dir.Unit end
            pcall(function() rem:FireServer(dir, 1) end)
        end
    end

    pcall(function()
        VU:CaptureController()
        VU:ClickButton1(Vector2.new(0, 0))
    end)
end

local function matchQuestEnemies(questKey, idx)
    local q = getQuestData(questKey, idx)
    local all = getEnemies()
    if not q then return all end
    local out = {}
    for _, e in ipairs(all) do
        local en = e.Name:lower()
        for name in pairs(q.task) do
            if en:find(name:lower(), 1, true) then
                table.insert(out, e)
                break
            end
        end
    end
    return out
end

local function farmTick()
    if not S.autoFarm then return end
    if not alive() then
        S.debugAction = "Not alive"
        return
    end
    if not throttle("farm_attack", S.attackDelay) then return end

    local root = hrp()
    if not root then S.debugAction = "No HRP" return end

    if S.autoBuso and throttle("buso", 1.5) then
        local c = char()
        if c and not c:FindFirstChild("HasBuso") and not c:FindFirstChild("Buso") and not c:HasTag("Buso") then
            invokeComm("Buso")
        end
    end

    local curQuest = invokeComm("GetCurrentQuest")
    S.debugQuest = tostring(curQuest or "?")

    if S.autoQuest and throttle("quest_check", 1.5) then
        if not curQuest or curQuest == "" or curQuest == "nil" then
            local qPos = findQuestLocation(S.questKey)
            if qPos then
                if (qPos - root.Position).Magnitude > 15 then
                    root.CFrame = CFrame.new(qPos + Vector3.new(0, 3, 0))
                    S.statusText = "TP to quest NPC"
                    S.debugAction = "TP NPC " .. S.questKey
                    return
                else
                    invokeComm("StartQuest", S.questKey, S.questIdx)
                    S.statusText = "Starting quest " .. S.questKey
                    S.debugAction = "StartQuest " .. S.questKey .. " #" .. S.questIdx
                    return
                end
            else
                S.statusText = "Quest loc not found: " .. S.questKey
                S.debugAction = "No quest loc"
            end
        end
    end

    local enemies = matchQuestEnemies(S.questKey, S.questIdx)
    if #enemies == 0 then enemies = getEnemies() end

    if S.skipBoss then
        local filtered = {}
        for _, e in ipairs(enemies) do
            if not isBossEnemy(e) then table.insert(filtered, e) end
        end
        enemies = filtered
    end

    S.debugEnemies = #enemies
    local target = nearestOf(enemies, S.farmRange) or nearestOf(enemies, 1e6)

    if target then
        attackEnemy(target)
        S.statusText = "Attacking: " .. target.Name
        S.debugAction = "Attack " .. target.Name
    else
        local spawnPos = findEnemySpawnLocation(S.questKey, S.questIdx) or findQuestLocation(S.questKey)
        if spawnPos then
            if (spawnPos - root.Position).Magnitude > 50 then
                root.CFrame = CFrame.new(spawnPos + Vector3.new(0, 20, 20))
                S.statusText = "TP to spawn"
                S.debugAction = "TP spawn"
            else
                S.statusText = "Waiting for spawn"
                S.debugAction = "Wait spawn"
            end
        else
            S.statusText = "No enemies, no spawn"
            S.debugAction = "No spawn info"
        end
    end
end

local function chestTick()
    if not alive() then return end
    if not throttle("chest", 0.35) then return end
    local root = hrp() if not root then return end
    local best = nearestOf(getChests(), 1200)
    local p = best and best.part
    if p then
        root.CFrame = p.CFrame + Vector3.new(0, 3, 0)
        pcall(function()
            if firetouchinterest then
                firetouchinterest(root, p, 0)
                firetouchinterest(root, p, 1)
            end
        end)
        S.statusText = "Chest"
    end
end

local function berryTick()
    if not alive() then return end
    if not throttle("berry", 0.35) then return end
    local root = hrp() if not root then return end
    local best = nearestOf(getBerries(), 1200)
    local p = best and best.part
    if p then
        root.CFrame = p.CFrame + Vector3.new(0, 3, 0)
        pcall(function()
            if firetouchinterest then
                firetouchinterest(root, p, 0)
                firetouchinterest(root, p, 1)
            end
        end)
        S.statusText = "Berry"
    end
end

local function findEnemyByName(name)
    local low = tostring(name):lower()
    for _, e in ipairs(getEnemies()) do
        if e.Name:lower():find(low, 1, true) then return e end
    end
    return nil
end

local function boneTick()
    if not alive() then return end
    if not throttle("bone", 0.4) then return end
    local target = findEnemyByName("Reborn Skeleton") or findEnemyByName("Living Zombie") or findEnemyByName("Demonic Soul") or findEnemyByName("Posessed Mummy")
    if target then
        attackEnemy(target)
        S.statusText = "Bone: " .. target.Name
    else
        S.statusText = "Bone: waiting spawn"
    end
end

local function eliteTick()
    if not alive() then return end
    if not throttle("elite", 0.4) then return end
    local target = findEnemyByName("Diablo") or findEnemyByName("Deandre") or findEnemyByName("Urban")
    if target then
        attackEnemy(target)
        S.statusText = "Elite: " .. target.Name
    else
        if throttle("elitequest", 2) then invokeComm("EliteHunter") end
        S.statusText = "Elite: waiting"
    end
end

local function cakeTick()
    if not alive() then return end
    if not throttle("cake", 0.4) then return end
    local target = findEnemyByName("Cake Guard") or findEnemyByName("Cookie Crafter") or findEnemyByName("Baking Staff") or findEnemyByName("Head Baker")
    if target then
        attackEnemy(target)
        S.statusText = "Cake: " .. target.Name
    else
        if throttle("cakequest", 2) then invokeComm("CakePrinceSpawner") end
        S.statusText = "Cake: waiting"
    end
end

local function doughTick()
    if not alive() then return end
    if not throttle("dough", 0.4) then return end
    local target = findEnemyByName("Dough King")
    if target then
        attackEnemy(target)
        S.statusText = "Dough King"
    else
        S.statusText = "Dough King: not spawned"
    end
end

local function materialTick()
    if not alive() then return end
    if not throttle("material", 0.4) then return end
    local target = findEnemyByName(S.materialName)
    if target then
        attackEnemy(target)
        S.statusText = "Material: " .. target.Name
    else
        S.statusText = "Material: " .. S.materialName .. " not found"
    end
end

local function statsTick()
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
                    local t = nearestOf(getEnemies(), 500)
                    local p = t and t:FindFirstChild("HumanoidRootPart")
                    if p then
                        args[1] = p.Position
                        args[2] = {p}
                        return old(self, unpack(args))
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

local function espTick()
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
                    drawESP(p, p.Name .. " [" .. d .. "m]", Color3.fromRGB(255, 80, 80), h)
                else clearESP(p) end
            else clearESP(p) end
        end
    end
    if S.espEnemies or S.espBosses then
        for _, e in ipairs(getEnemies()) do
            local h = e:FindFirstChild("HumanoidRootPart")
            local hu = e:FindFirstChildOfClass("Humanoid")
            if h and hu then
                local boss = isBossEnemy(e)
                if (boss and S.espBosses) or (not boss and S.espEnemies) then
                    local d = myPos and math.floor((h.Position - myPos).Magnitude) or 0
                    local txt = (boss and "BOSS " or "") .. e.Name .. " (" .. math.floor(hu.Health) .. ") " .. d .. "m"
                    drawESP(e, txt, boss and Color3.fromRGB(255, 50, 200) or Color3.fromRGB(255, 200, 0), h)
                end
            end
        end
    end
    if S.espFruits then
        for _, f in ipairs(getFruits()) do
            drawESP(f.model, f.name, Color3.fromRGB(120, 255, 120), f.part)
        end
    end
    if S.espChests then
        for _, ch in ipairs(getChests()) do
            drawESP(ch.model, "Chest", Color3.fromRGB(180, 200, 255), ch.part)
        end
    end
    if S.espBerries then
        for _, b in ipairs(getBerries()) do
            drawESP(b.model, "Berry", Color3.fromRGB(255, 120, 200), b.part)
        end
    end
    if S.espSeaBeasts then
        for _, sb in ipairs(getSeaBeasts()) do
            drawESP(sb.model, sb.name, Color3.fromRGB(0, 220, 255), sb.part)
        end
    end
end

local function destroyFly()
    local r = hrp() if not r then return end
    for _, n in ipairs({"APEX_FlyVel", "APEX_FlyGyro"}) do
        local o = r:FindFirstChild(n)
        if o then pcall(function() o:Destroy() end) end
    end
end

local function syncFly(on)
    S.fly = on
    if not on then
        setLoop("fly", false)
        destroyFly()
        local h = hum() if h then pcall(function() h.PlatformStand = false end) end
        return
    end
    setLoop("fly", true, RunService.Heartbeat, function()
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
        local d = Vector3.new(0, 0, 0)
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
    end)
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
    if not sb then return end
    local ok, data = pcall(function() return sb:InvokeServer(1) end)
    if ok and type(data) == "table" then
        for jobId, info in pairs(data) do
            if jobId ~= game.JobId then
                pcall(function() TS:TeleportToPlaceInstance(game.PlaceId, jobId, LP) end)
                return
            end
        end
    end
end

local Window = Airflow:CreateWindow({
    Name = "APEX BLOX FRUITS",
    LoadingSubtitle = LP.Name .. " | " .. seaLabel .. " | Lv " .. tostring(level),
    Icon = "anchor",
    ToggleUIKeybind = "RightShift",
    ConfigurationSaving = { Enabled = false },
    Home = { Tier = "Free", Stats = { "Players", "FPS", "Ping" }, SupportedExecutors = { "Delta", "Potassium", "Codex" } },
})

local FarmTab = Window:CreateTab({ Name = "Farming", Icon = "sprout", Desc = "Auto farm, quests, chests, berries, bosses" })
local CombatTab = Window:CreateTab({ Name = "Combat", Icon = "sword", Desc = "Attack, aim, skills, bring mobs" })
local TPTab = Window:CreateTab({ Name = "Teleport", Icon = "map-pin", Desc = "Seas, islands, bosses, fruits, chests" })
local ESPTab = Window:CreateTab({ Name = "ESP", Icon = "eye", Desc = "Players, enemies, bosses, fruits, chests, berries" })
local MoveTab = Window:CreateTab({ Name = "Movement", Icon = "move", Desc = "Speed, jump, fly, noclip, infinite jump" })
local MiscTab = Window:CreateTab({ Name = "Misc", Icon = "settings", Desc = "Server hop, fullbright, anti-afk, stats, unload" })

local FarmL = FarmTab:AddLeftGroupbox({ Name = "Auto Farm", Icon = "crosshair" })
local FarmR = FarmTab:AddRightGroupbox({ Name = "Quest + Debug", Icon = "list" })

FarmL:CreateToggle({ Name = "Auto Farm", Flag = "autofarm", CurrentValue = false, Callback = function(v)
    S.autoFarm = v
    setLoop("farm", v, RunService.Heartbeat, farmTick)
    if v then
        S.statusText = "Auto Farm Started"
        print("[APEX] AutoFarm ON | quest=" .. S.questKey .. "#" .. S.questIdx)
    else
        S.statusText = "Idle"
    end
end })

FarmL:CreateDropdown({ Name = "Farm Mode", Options = { "Smart", "Quest", "Nearest" }, CurrentOption = { "Smart" }, Callback = function(v) S.farmMode = type(v) == "table" and v[1] or v end })
FarmL:CreateToggle({ Name = "Auto Quest", Flag = "autoquest", CurrentValue = true, Callback = function(v) S.autoQuest = v end })
FarmL:CreateToggle({ Name = "Skip Boss", Flag = "skipboss", CurrentValue = false, Callback = function(v) S.skipBoss = v end })
FarmL:CreateSlider({ Name = "Farm Range", Range = { 100, 2000 }, Increment = 25, Suffix = " studs", CurrentValue = 600, Callback = function(v) S.farmRange = v end })
FarmL:CreateSlider({ Name = "Attack Delay", Range = { 0.02, 0.5 }, Increment = 0.01, Suffix = " s", CurrentValue = 0.09, Callback = function(v) S.attackDelay = v end })
FarmL:CreateToggle({ Name = "Auto Buso Haki", Flag = "autobuso", CurrentValue = true, Callback = function(v) S.autoBuso = v end })
FarmL:CreateToggle({ Name = "Auto Chest", Flag = "autochest", CurrentValue = false, Callback = function(v)
    S.autoChest = v
    setLoop("chest", v, RunService.Heartbeat, chestTick)
end })
FarmL:CreateToggle({ Name = "Auto Berry", Flag = "autoberry", CurrentValue = false, Callback = function(v)
    S.autoBerry = v
    setLoop("berry", v, RunService.Heartbeat, berryTick)
end })
FarmL:CreateToggle({ Name = "Auto Bone", Flag = "autobone", CurrentValue = false, Callback = function(v)
    S.autoBone = v
    setLoop("bone", v, RunService.Heartbeat, boneTick)
end })
FarmL:CreateToggle({ Name = "Auto Elite", Flag = "autoelite", CurrentValue = false, Callback = function(v)
    S.autoElite = v
    setLoop("elite", v, RunService.Heartbeat, eliteTick)
end })
FarmL:CreateToggle({ Name = "Auto Cake Prince", Flag = "autocake", CurrentValue = false, Callback = function(v)
    S.autoCake = v
    setLoop("cake", v, RunService.Heartbeat, cakeTick)
end })
FarmL:CreateToggle({ Name = "Auto Dough King", Flag = "autodough", CurrentValue = false, Callback = function(v)
    S.autoDough = v
    setLoop("dough", v, RunService.Heartbeat, doughTick)
end })
FarmL:CreateToggle({ Name = "Auto Material", Flag = "automaterial", CurrentValue = false, Callback = function(v)
    S.autoMaterial = v
    setLoop("material", v, RunService.Heartbeat, materialTick)
end })
FarmL:CreateDropdown({ Name = "Material", Options = { "Ectoplasm", "Conjured Cocoa", "Demonic Wisp", "Dragon Scale", "Mystic Droplet", "Magma Ore", "Fish Tail", "Leather", "Scrap Metal", "Gunpowder" }, CurrentOption = { "Ectoplasm" }, Callback = function(v) S.materialName = type(v) == "table" and v[1] or v end })

FarmR:CreateLabel({ Text = "Status", UpdateRate = 0.4, Update = function() return "Action: " .. S.debugAction end })
FarmR:CreateLabel({ Text = "Quest Live", UpdateRate = 1, Update = function() return "Current: " .. S.debugQuest end })
FarmR:CreateLabel({ Text = "Enemies", UpdateRate = 1, Update = function() return "Visible: " .. tostring(S.debugEnemies) end })
FarmR:CreateLabel({ Text = "Progress", UpdateRate = 2, Update = function() return "Lv " .. tostring(level) .. " | " .. seaLabel .. " | " .. tostring(getBeli()) .. " Beli" end })

local questLabels = {}
for _, q in ipairs(currentQuests) do table.insert(questLabels, q.label) end
if #questLabels == 0 then questLabels = { "(no quests)" } end
local initialQuestLabel = (bestQuest and bestQuest.label) or questLabels[1]

FarmR:CreateDropdown({ Name = "Quest", Options = questLabels, CurrentOption = { initialQuestLabel }, Callback = function(v)
    local chosen = type(v) == "table" and v[1] or v
    for _, q in ipairs(currentQuests) do
        if q.label == chosen then
            bestQuest = q
            S.questKey = q.key
            S.questIdx = q.idx
            print("[APEX] Quest set: " .. q.key .. " #" .. q.idx)
            return
        end
    end
end })

FarmR:CreateButton({ Name = "Force Start Selected Quest", Callback = function()
    local qPos = findQuestLocation(S.questKey)
    if qPos then
        teleportTo(CFrame.new(qPos + Vector3.new(0, 3, 0)))
        task.wait(0.5)
        invokeComm("StartQuest", S.questKey, S.questIdx)
        Window:Notify({ Title = "Quest", Text = "Started " .. S.questKey .. " #" .. S.questIdx, Type = "Info" })
    else
        Window:Notify({ Title = "Quest", Text = "Location not found: " .. S.questKey, Type = "Warning" })
    end
end })

FarmR:CreateButton({ Name = "Refresh Sea + Level", Callback = function()
    seaNum = getSea()
    level = getLevel()
    seaLabel = "Sea " .. tostring(seaNum)
    currentQuests = buildQuestListForSea(seaNum)
    bestQuest = findBestQuest(seaNum, level)
    if bestQuest then
        S.questKey = bestQuest.key
        S.questIdx = bestQuest.idx
    end
    Window:Notify({ Title = "Refreshed", Text = seaLabel .. " | Lv " .. tostring(level), Type = "Info" })
end })

local CombL = CombatTab:AddLeftGroupbox({ Name = "Attack", Icon = "zap" })
local CombR = CombatTab:AddRightGroupbox({ Name = "Aim + Bring", Icon = "sword" })

CombL:CreateToggle({ Name = "Fast Attack (no RegisterAttack)", Flag = "fastatk", CurrentValue = false, Callback = function(v) S.fastAttack = v end })
CombL:CreateToggle({ Name = "Auto Buso", Flag = "autobuso2", CurrentValue = true, Callback = function(v) S.autoBuso = v end })
CombL:CreateToggle({ Name = "Bring Mobs", Flag = "bringmobs", CurrentValue = false, Callback = function(v) S.bringMobs = v end })
CombL:CreateSlider({ Name = "Bring Distance", Range = { 30, 400 }, Increment = 10, Suffix = " studs", CurrentValue = 120, Callback = function(v) S.bringDist = v end })

CombR:CreateToggle({ Name = "Silent Aim (Guns)", Flag = "silentaim", CurrentValue = false, Callback = function(v)
    S.silentAim = v
    if v then installSilentAim() end
end })

local TPL = TPTab:AddLeftGroupbox({ Name = "Seas", Icon = "waves" })
local TPR = TPTab:AddRightGroupbox({ Name = "World TP", Icon = "map-pin" })

TPL:CreateButton({ Name = "Sea 1 (Main)", Callback = function() tpSea(1) end })
TPL:CreateButton({ Name = "Sea 2 (Dressrosa)", Callback = function() tpSea(2) end })
TPL:CreateButton({ Name = "Sea 3 (Zou)", Callback = function() tpSea(3) end })

local locationMap = {}
local locationLabels = {}

local function rebuildLocations()
    table.clear(locationMap)
    table.clear(locationLabels)
    for n, cf in pairs(ISLANDS_S1) do locationMap[n] = cf table.insert(locationLabels, n) end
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
local selectedLoc = locationLabels[1] or "Starter Island"

TPL:CreateDropdown({ Name = "Location", Options = locationLabels, CurrentOption = { selectedLoc }, Callback = function(v) selectedLoc = type(v) == "table" and v[1] or v end })
TPL:CreateButton({ Name = "TP to Location", Callback = function()
    local cf = locationMap[selectedLoc]
    if cf then teleportTo(cf + Vector3.new(0, 5, 0)) end
end })
TPL:CreateButton({ Name = "Refresh Locations", Callback = function() rebuildLocations() end })

TPR:CreateButton({ Name = "TP to Quest NPC (Current)", Callback = function()
    local pos = findQuestLocation(S.questKey)
    if pos then teleportTo(CFrame.new(pos + Vector3.new(0, 3, 0))) end
end })
TPR:CreateButton({ Name = "TP to Quest Spawn", Callback = function()
    local pos = findEnemySpawnLocation(S.questKey, S.questIdx)
    if pos then teleportTo(CFrame.new(pos + Vector3.new(0, 20, 20))) end
end })
TPR:CreateButton({ Name = "TP to Nearest Fruit", Callback = function()
    local best = nearestOf(getFruits(), 1e6)
    if best and best.part then teleportTo(best.part.CFrame + Vector3.new(0, 3, 0)) end
end })
TPR:CreateButton({ Name = "TP to Nearest Chest", Callback = function()
    local best = nearestOf(getChests(), 1e6)
    if best and best.part then teleportTo(best.part.CFrame + Vector3.new(0, 3, 0)) end
end })
TPR:CreateButton({ Name = "TP to Nearest Sea Beast", Callback = function()
    local best = nearestOf(getSeaBeasts(), 1e6)
    if best and best.part then teleportTo(best.part.CFrame + Vector3.new(0, 10, 0)) end
end })
TPR:CreateButton({ Name = "Save Position", Callback = function()
    local r = hrp()
    if r then S.savedPos = r.CFrame end
end })
TPR:CreateButton({ Name = "TP to Saved", Callback = function()
    if S.savedPos then teleportTo(S.savedPos) end
end })

local EL = ESPTab:AddLeftGroupbox({ Name = "ESP Targets", Icon = "eye" })
local ER = ESPTab:AddRightGroupbox({ Name = "World", Icon = "sun" })

EL:CreateToggle({ Name = "Players", Flag = "espp", CurrentValue = false, Callback = function(v) S.espPlayers = v setLoop("esp", true, RunService.Heartbeat, espTick) end })
EL:CreateToggle({ Name = "Enemies", Flag = "espe", CurrentValue = false, Callback = function(v) S.espEnemies = v setLoop("esp", true, RunService.Heartbeat, espTick) end })
EL:CreateToggle({ Name = "Bosses", Flag = "espb", CurrentValue = false, Callback = function(v) S.espBosses = v setLoop("esp", true, RunService.Heartbeat, espTick) end })
EL:CreateToggle({ Name = "Fruits", Flag = "espf", CurrentValue = false, Callback = function(v) S.espFruits = v setLoop("esp", true, RunService.Heartbeat, espTick) end })
EL:CreateToggle({ Name = "Chests", Flag = "espc", CurrentValue = false, Callback = function(v) S.espChests = v setLoop("esp", true, RunService.Heartbeat, espTick) end })
EL:CreateToggle({ Name = "Berries", Flag = "espbr", CurrentValue = false, Callback = function(v) S.espBerries = v setLoop("esp", true, RunService.Heartbeat, espTick) end })
EL:CreateToggle({ Name = "Sea Beasts", Flag = "espsb", CurrentValue = false, Callback = function(v) S.espSeaBeasts = v setLoop("esp", true, RunService.Heartbeat, espTick) end })

ER:CreateToggle({ Name = "Fullbright", Flag = "fb", CurrentValue = false, Callback = function(v)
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
end })

local ML = MoveTab:AddLeftGroupbox({ Name = "Speed / Jump", Icon = "move" })
local MR = MoveTab:AddRightGroupbox({ Name = "Fly / Noclip", Icon = "wind" })

ML:CreateSlider({ Name = "WalkSpeed", Range = { 16, 250 }, Increment = 1, Suffix = " studs", CurrentValue = 16, Callback = function(v)
    S.speedVal = v
    setLoop("speed", true, RunService.Heartbeat, function()
        local h = hum()
        if h then h.WalkSpeed = S.speedVal end
    end)
end })
ML:CreateSlider({ Name = "JumpPower", Range = { 50, 500 }, Increment = 1, Suffix = " studs", CurrentValue = 50, Callback = function(v)
    S.jumpVal = v
    setLoop("jump", true, RunService.Heartbeat, function()
        local h = hum()
        if h then h.UseJumpPower = true h.JumpPower = S.jumpVal end
    end)
end })
ML:CreateToggle({ Name = "Infinite Jump", Flag = "infjump", CurrentValue = false, Callback = function(v) S.infJump = v end })

MR:CreateToggle({ Name = "Noclip", Flag = "noclip", CurrentValue = false, Callback = function(v)
    S.noclip = v
    if v then
        setLoop("noclip", true, RunService.Stepped, function()
            if not S.noclip then return end
            local c = char() if not c then return end
            for _, p in ipairs(c:GetDescendants()) do
                if p:IsA("BasePart") then
                    if S.noclipSaved[p] == nil then S.noclipSaved[p] = p.CanCollide end
                    if p.CanCollide then pcall(function() p.CanCollide = false end) end
                end
            end
        end)
    else
        setLoop("noclip", false)
        for p, state in pairs(S.noclipSaved) do
            pcall(function() if p and p.Parent then p.CanCollide = state end end)
        end
        table.clear(S.noclipSaved)
    end
end })

MR:CreateToggle({ Name = "Fly", Flag = "fly", CurrentValue = false, Callback = function(v) syncFly(v) end })
MR:CreateSlider({ Name = "Fly Speed", Range = { 20, 300 }, Increment = 5, Suffix = " studs", CurrentValue = 80, Callback = function(v) S.flySpd = v end })

local ML2 = MiscTab:AddLeftGroupbox({ Name = "Server", Icon = "globe" })
ML2:CreateToggle({ Name = "Anti-AFK", Flag = "antiafk", CurrentValue = true, Callback = function(v) S.antiAfk = v end })
ML2:CreateToggle({ Name = "Auto Rejoin", Flag = "autorejoin", CurrentValue = false, Callback = function(v) S.autoRejoin = v end })
ML2:CreateButton({ Name = "Rejoin Server", Callback = function() pcall(function() TS:Teleport(game.PlaceId, LP) end) end })
ML2:CreateButton({ Name = "Server Hop", Callback = function() serverHop() end })

local ML3 = MiscTab:AddRightGroupbox({ Name = "Stats + Unload", Icon = "bar-chart" })
ML3:CreateToggle({ Name = "Auto Allocate Stats", Flag = "autostats", CurrentValue = false, Callback = function(v)
    S.autoStats = v
    setLoop("stats", v, RunService.Heartbeat, statsTick)
end })
ML3:CreateDropdown({ Name = "Stat", Options = { "Melee", "Defense", "Sword", "Gun", "Demon Fruit" }, CurrentOption = { "Melee" }, Callback = function(v) S.statName = type(v) == "table" and v[1] or v end })
ML3:CreateSlider({ Name = "Points Per Tick", Range = { 1, 10 }, Increment = 1, CurrentValue = 1, Callback = function(v) S.statPoints = v end })
ML3:CreateButton({ Name = "Unload Script", Callback = function() if _G.ApexHub_Cleanup then pcall(_G.ApexHub_Cleanup) end end })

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

addConn(LP.OnTeleport:Connect(function()
    if S.autoRejoin then
        pcall(function() TS:Teleport(game.PlaceId, LP) end)
    end
end))

setLoop("bring", true, RunService.Heartbeat, function()
    if not S.bringMobs then return end
    local root = hrp() if not root then return end
    if not throttle("bring", 0.2) then return end
    for _, e in ipairs(getEnemies()) do
        local er = e:FindFirstChild("HumanoidRootPart")
        if er and er.Parent then
            local d = (er.Position - root.Position).Magnitude
            if d <= S.bringDist and d > 6 then
                pcall(function() er.CFrame = root.CFrame * CFrame.new(math.random(-3, 3), 0, -math.random(3, 6)) end)
            end
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(5)
        local newSea = getSea()
        local newLevel = getLevel()
        if newSea ~= seaNum then
            seaNum = newSea
            seaLabel = "Sea " .. tostring(seaNum)
            currentQuests = buildQuestListForSea(seaNum)
            bestQuest = findBestQuest(seaNum, newLevel)
            if bestQuest then
                S.questKey = bestQuest.key
                S.questIdx = bestQuest.idx
            end
            Window:Notify({ Title = "Sea Changed", Text = seaLabel .. " | Lv " .. tostring(newLevel), Type = "Info" })
        end
        if newLevel ~= level then level = newLevel end
    end
end)

_G.ApexHub_Cleanup = function()
    S.autoFarm=false S.autoChest=false S.autoBerry=false S.autoBone=false S.autoElite=false
    S.autoCake=false S.autoDough=false S.autoMaterial=false S.autoBuso=false S.autoStats=false
    S.fastAttack=false S.silentAim=false S.bringMobs=false S.fly=false S.noclip=false S.infJump=false
    S.espPlayers=false S.espEnemies=false S.espBosses=false S.espFruits=false S.espChests=false S.espBerries=false S.espSeaBeasts=false
    for _, c in pairs(S.loops) do pcall(function() c:Disconnect() end) end
    for _, c in ipairs(S.conns) do pcall(function() c:Disconnect() end) end
    table.clear(S.loops) table.clear(S.conns)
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
    _G.ApexHub_Cleanup = nil
end

print("[APEX HUB v2.0] Loaded | Sea=" .. seaLabel .. " | Lv=" .. tostring(level) .. " | Quest=" .. S.questKey .. "#" .. S.questIdx)
Window:Notify({ Title = "APEX BLOX FRUITS", Text = seaLabel .. " | Lv " .. tostring(level) .. " | v2.0", Type = "Info" })