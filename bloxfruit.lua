if _G.ApexBF_Cleanup then pcall(_G.ApexBF_Cleanup) end

local Airflow = loadstring(game:HttpGet("https://raw.githubusercontent.com/bobloscript/Robly_Airflow/main/Source.luau"))()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local VU = game:GetService("VirtualUser")
local VIM = game:GetService("VirtualInputManager")
local RS = game:GetService("ReplicatedStorage")
local Light = game:GetService("Lighting")
local TS = game:GetService("TeleportService")
local CS = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local LP = Players.LocalPlayer

local function char() return LP.Character end
local function hrp() local c = char() return c and c:FindFirstChild("HumanoidRootPart") end
local function hum() local c = char() return c and c:FindFirstChildOfClass("Humanoid") end
local function alive()
    local c, h = char(), hum()
    return c ~= nil and h ~= nil and h.Health > 0
end

local Remotes = RS:WaitForChild("Remotes", 15)
local CommF = Remotes and Remotes:WaitForChild("CommF_", 15)
local CommE = Remotes and Remotes:FindFirstChild("CommE")
local RegisterAttack = Remotes and Remotes:FindFirstChild("RegisterAttack")
local RegisterHit = Remotes and Remotes:FindFirstChild("RegisterHit")
local ShootGunEvent = Remotes and Remotes:FindFirstChild("ShootGunEvent")

local function invokeComm(...)
    if not CommF then return nil end
    local args = {...}
    local ok, res = pcall(function() return CommF:InvokeServer(unpack(args)) end)
    if ok then return res end
    return nil
end

local function fireCommE(...)
    if not CommE then return end
    local args = {...}
    pcall(function() CommE:FireServer(unpack(args)) end)
end

local SEA_IDS = {[2753915549]=1,[4442272183]=2,[7449423635]=3,[85211729168715]=1,[79091703265657]=2,[100117331123089]=3}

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
    local v = tonumber(invokeComm("getLevel"))
    return v or 1
end

local function getBeli()
    local d = LP:FindFirstChild("Data")
    local b = d and d:FindFirstChild("Beli")
    if b and b:IsA("IntValue") then return b.Value end
    return 0
end

local function getFrags()
    local d = LP:FindFirstChild("Data")
    local f = d and d:FindFirstChild("Fragments")
    if f and f:IsA("IntValue") then return f.Value end
    return 0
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

local QUEST_NPCS = {
BanditQuest1="Bandit Quest Giver",
JungleQuest="Adventurer",
BuggyQuest1="Pirate Adventurer",
DesertQuest="Desert Adventurer",
SnowQuest="Villager",
MarineQuest2="Marine",
SkyQuest="Sky Adventurer",
PrisonerQuest="Jail Keeper",
ImpelQuest="Head Jailer",
ColosseumQuest="Colosseum Quest Giver",
MagmaQuest="The Mayor",
FishmanQuest="King Neptune",
SkyExp1Quest="Mole",
SkyExp2Quest="Sky Quest Giver 2",
FountainQuest="Freezeburg Quest Giver",
Area1Quest="Area 1 Quest Giver",
Area2Quest="Area 2 Quest Giver",
MarineQuest3="Marine Quest Giver",
ZombieQuest="Graveyard Quest Giver",
SnowMountainQuest="Snow Quest Giver",
IceSideQuest="Ice Quest Giver",
FireSideQuest="Fire Quest Giver",
ShipQuest1="Rear Crew Quest Giver",
ShipQuest2="Front Crew Quest Giver",
FrostQuest="Frost Quest Giver",
ForgottenQuest="Forgotten Quest Giver",
PiratePortQuest="Pirate Port Quest Giver",
DragonCrewQuest="Dragon Crew Quest Giver",
VenomCrewQuest="Hydra Town Quest Giver",
MarineTreeIsland="Marine Tree Quest Giver",
DeepForestIsland3="Turtle Adventure Quest Giver",
DeepForestIsland="Deep Forest Quest Giver",
DeepForestIsland2="Deep Forest Area 2 Quest Giver",
HauntedQuest1="Haunted Castle Quest Giver 1",
HauntedQuest2="Haunted Castle Quest Giver 2",
NutsIslandQuest="Peanut Quest Giver",
IceCreamIslandQuest="Ice Cream Quest Giver",
CakeQuest1="Cake Quest Giver 1",
CakeQuest2="Cake Quest Giver 2",
ChocQuest1="Chocolate Quest Giver 1",
ChocQuest2="Chocolate Quest Giver 2",
CandyQuest1="Candy Cane Quest Giver",
TikiQuest1="Tiki Quest Giver 1",
TikiQuest2="Tiki Quest Giver 2",
TikiQuest3="Tiki Quest Giver 3",
}

local BOSSES = {
{name="The Gorilla King",pos=CFrame.new(-1128,6,-451),quest="JungleQuest",lv=20},
{name="Chef",pos=CFrame.new(-1131,14,4080),quest="BuggyQuest1",lv=55},
{name="Yeti",pos=CFrame.new(1185,106,-1518),quest="SnowQuest",lv=105},
{name="Vice Admiral",pos=CFrame.new(-4807,21,4360),quest="MarineQuest2",lv=130},
{name="Warden",pos=CFrame.new(5230,4,749),quest="ImpelQuest",lv=220},
{name="Chief Warden",pos=CFrame.new(5230,4,749),quest="ImpelQuest",lv=230},
{name="Swan",pos=CFrame.new(5230,4,749),quest="ImpelQuest",lv=240},
{name="Magma Admiral",pos=CFrame.new(-5694,18,8735),quest="MagmaQuest",lv=350},
{name="Fishman Lord",pos=CFrame.new(61350,31,1095),quest="FishmanQuest",lv=425},
{name="Wysper",pos=CFrame.new(-7927,5551,-637),quest="SkyExp1Quest",lv=500},
{name="Thunder God",pos=CFrame.new(-7751,5607,-2315),quest="SkyExp2Quest",lv=575},
{name="Cyborg",pos=CFrame.new(6138,10,3939),quest="FountainQuest",lv=675},
{name="Diamond",pos=CFrame.new(-1569,199,-31),quest="Area1Quest",lv=750},
{name="Jeremy",pos=CFrame.new(2316,449,787),quest="Area2Quest",lv=850},
{name="Orbitus",pos=CFrame.new(-2086,73,-4208),quest="MarineQuest3",lv=925},
{name="Smoke Admiral",pos=CFrame.new(-5078,24,-5352),quest="IceSideQuest",lv=1150},
{name="Awakened Ice Admiral",pos=CFrame.new(6473,297,-6944),quest="FrostQuest",lv=1400},
{name="Tide Keeper",pos=CFrame.new(-3711,77,-11469),quest="ForgottenQuest",lv=1475},
{name="Stone",pos=CFrame.new(-1049,40,6791),quest="PiratePortQuest",lv=1550},
{name="Hydra Leader",pos=CFrame.new(5836,1019,-83),quest="VenomCrewQuest",lv=1675},
{name="Kilo Admiral",pos=CFrame.new(2904,509,-7349),quest="MarineTreeIsland",lv=1750},
{name="Captain Elephant",pos=CFrame.new(-13393,319,-8423),quest="DeepForestIsland",lv=1875},
{name="Beautiful Pirate",pos=CFrame.new(5370,22,-89),quest="DeepForestIsland2",lv=1950},
{name="Cake Queen",pos=CFrame.new(-710,382,-11150),quest="IceCreamIslandQuest",lv=2175},
}

local SHOP = {
{"Buy Buso",{"BuyHaki","Buso"}},
{"Buy Geppo",{"BuyHaki","Geppo"}},
{"Buy Soru",{"BuyHaki","Soru"}},
{"Buy Ken",{"KenTalk","Buy"}},
{"Buy Black Leg",{"BuyBlackLeg"}},
{"Buy Electro",{"BuyElectro"}},
{"Buy Fishman Karate",{"BuyFishmanKarate"}},
{"Buy Superhuman",{"BuySuperhuman"}},
{"Buy Death Step",{"BuyDeathStep"}},
{"Buy Sharkman Karate",{"BuySharkmanKarate"}},
{"Buy Electric Claw",{"BuyElectricClaw"}},
{"Buy Dragon Talon",{"BuyDragonTalon"}},
{"Buy GodHuman",{"BuyGodhuman"}},
{"Buy Sanguine Art",{"BuySanguineArt"}},
{"Buy Katana",{"BuyItem","Katana"}},
{"Buy Cutlass",{"BuyItem","Cutlass"}},
{"Buy Dual Katana",{"BuyItem","Dual Katana"}},
{"Buy Iron Mace",{"BuyItem","Iron Mace"}},
{"Buy Triple Katana",{"BuyItem","Triple Katana"}},
{"Buy Pipe",{"BuyItem","Pipe"}},
{"Buy Soul Cane",{"BuyItem","Soul Cane"}},
{"Buy Bisento",{"BuyItem","Bisento"}},
{"Buy Musket",{"BuyItem","Musket"}},
{"Buy Slingshot",{"BuyItem","Slingshot"}},
{"Buy Flintlock",{"BuyItem","Flintlock"}},
{"Buy Refined Slingshot",{"BuyItem","Refined Slingshot"}},
{"Buy Dual Flintlock",{"BuyItem","Dual Flintlock"}},
{"Buy Cannon",{"BuyItem","Cannon"}},
{"Buy Kabucha",{"BlackbeardReward","Slingshot","2"}},
{"Buy Black Cape",{"BuyItem","Black Cape"}},
{"Buy Swordsman Hat",{"BuyItem","Swordsman Hat"}},
{"Buy Tomoe Ring",{"BuyItem","Tomoe Ring"}},
{"Race Reroll",{"BlackbeardReward","Reroll","2"}},
{"Reset Stats",{"BlackbeardReward","Refund","2"}},
{"Ghoul Race",{"Ectoplasm","Change",4}},
{"Cyborg Race",{"CyborgTrainer","Buy"}},
}

local CODES = {"LIGHTNINGABUSE","1LOSTADMIN","ADMINFIGHT","NOMOREHACK","BANEXPLOIT","krazydares","TRIPLEABUSE","24NOADMIN","REWARDFUN","Chandler","NEWTROLL","KITT_RESET","Sub2CaptainMaui","kittgaming","Sub2Fer999","Enyu_is_Pro","Magicbus","JCWK","Starcodeheo","Bluxxy","fudd10_v2","SUB2GAMERROBOT_EXP1","Sub2NoobMaster123","Sub2UncleKizaru","Sub2Daigrock","Axiore","TantaiGaming","StrawHatMaine","Sub2OfficialNoobie","Fudd10","Bignews","TheGreatAce","SECRET_ADMIN","SUB2GAMERROBOT_RESET1","SUB2OFFICIALNOOBIE","AXIORE","BIGNEWS","BLUXXY","CHANDLER","ENYU_IS_PRO","FUDD10","FUDD10_V2","KITTGAMING","MAGICBUS","STARCODEHEO","STRAWHATMAINE","SUB2CAPTAINMAUI","SUB2DAIGROCK","SUB2FER999","SUB2NOOBMASTER123","SUB2UNCLEKIZARU","TANTAIGAMING","THEGREATACE"}

local CATEGORIES = {
CakePrince={"Head Baker","Baking Staff","Cake Guard","Cookie Crafter"},
PirateRaid={"rip_indra True Form","rip_indra","Stone","Diamond","Jeremy"},
Elite={"Deandre","Diablo","Urban"},
Bones={"Reborn Skeleton","Living Zombie","Demonic Soul","Posessed Mummy"},
Ectoplasm={"Ship Deckhand","Ship Engineer","Ship Officer","Ship Steward"},
TyrantSkies={"Sun-kissed Warrior","Skull Slayer","Isle Champion","Serpent Hunter"},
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
                local enemies = {}
                for en in pairs(q[3]) do table.insert(enemies, en) end
                local label = string.format("[Lv %d] %s #%d - %s (%s)", q[1], key, i, q[2], table.concat(enemies, ","))
                table.insert(list, {label=label, key=key, idx=i, lv=q[1], name=q[2], task=q[3], enemies=enemies})
            end
        end
    end
    return list
end

local function findBestQuest(s, lv)
    local list = buildQuestListForSea(s)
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

local S = {
    autoFarm = false,
    autoQuest = false,
    autoBoss = false,
    autoChest = false,
    autoBerry = false,
    bringMobs = false,
    bringDist = 120,
    farmMode = "Quest",
    farmRange = 300,
    attackDelay = 0.08,
    fastAttack = false,
    autoBuso = false,
    autoSkills = false,
    skills = {Z=true,X=true,C=true,V=true,F=true},
    skillDelay = 0.5,
    autoStats = false,
    statName = "Melee",
    statPoints = 1,
    silentAim = false,
    aimMode = "Gun",
    speedVal = 16,
    jumpVal = 50,
    infJump = false,
    fly = false,
    flySpd = 80,
    noclip = false,
    antiAfk = true,
    fullbright = false,
    espPlayers = false,
    espEnemies = false,
    espBosses = false,
    espFruits = false,
    espChests = false,
    espBerries = false,
    espSeaBeasts = false,
    questKey = bestQuest and bestQuest.key or "BanditQuest1",
    questIdx = bestQuest and bestQuest.idx or 1,
    questLabel = bestQuest and bestQuest.label or "",
    bossName = "",
    savedPos = nil,
    loops = {},
    conns = {},
    espCache = {},
    timers = {},
    hooksInstalled = false,
    origNamecall = nil,
}

local function addConn(c) table.insert(S.conns, c) return c end
local function setLoop(n, on, ev, fn)
    if on and not S.loops[n] and ev and fn then S.loops[n] = ev:Connect(fn)
    elseif not on and S.loops[n] then S.loops[n]:Disconnect() S.loops[n] = nil end
end
local function throttle(key, dt)
    local now = os.clock()
    if now - (S.timers[key] or 0) < dt then return false end
    S.timers[key] = now
    return true
end

local function getEnemies()
    local list, seen = {}, {}
    local ef = workspace:FindFirstChild("Enemies")
    if ef then
        for _, m in ipairs(ef:GetChildren()) do
            if not seen[m] then
                local h = m:FindFirstChildOfClass("Humanoid")
                local r = m:FindFirstChild("HumanoidRootPart")
                if h and r and h.Health > 0 then seen[m] = true table.insert(list, m) end
            end
        end
    end
    return list
end

local function isBossEnemy(m)
    if not m then return false end
    if m:GetAttribute("IsBoss") or m:GetAttribute("RaidBoss") then return true end
    for _, b in ipairs(BOSSES) do
        if b.name == m.Name then return true end
    end
    return false
end

local function getChests()
    local list, seen = {}, {}
    for _, inst in ipairs(CS:GetTagged("_ChestTagged")) do
        if not seen[inst] and inst:IsA("BasePart") then
            local model = inst.Parent
            seen[inst] = true
            table.insert(list, {model = model, part = inst})
        end
    end
    local folder = workspace:FindFirstChild("ChestModels")
    if folder then
        for _, m in ipairs(folder:GetChildren()) do
            local p = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChildWhichIsA("BasePart")
            if p and not seen[p] then seen[p] = true table.insert(list, {model = m, part = p}) end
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

local FRUIT_KEYWORDS = {"Rocket","Spin","Chop","Spring","Bomb","Smoke","Spike","Flame","Falcon","Ice","Sand","Dark","Diamond","Light","Rubber","Barrier","Ghost","Magma","Door","Quake","Buddha","Love","Spider","Sound","Phoenix","Portal","Rumble","Pain","Blizzard","Gravity","Mammoth","T-Rex","Dough","Shadow","Venom","Control","Spirit","Dragon","Leopard","Kitsune","Yeti","Gas","Blade","Creation","Eagle"}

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
        if obj:IsA("Tool") and obj.Name ~= "Blox Fruit" then
            local p = obj:FindFirstChild("Handle")
            if p then table.insert(list, {model = obj, part = p, name = obj.Name}) end
        end
    end
    return list
end

local function nearestOf(list, maxDist)
    local r = hrp() if not r then return nil end
    local best, bd = nil, maxDist or math.huge
    for _, item in ipairs(list) do
        local p = item.part or (item.model and (item.model:FindFirstChild("HumanoidRootPart") or item.model:FindFirstChild("Head")))
        if p then
            local d = (p.Position - r.Position).Magnitude
            if d < bd then bd = d best = item end
        end
    end
    return best, bd
end

local function findCharacterByName(name)
    local chars = workspace:FindFirstChild("Characters")
    if not chars then return nil end
    local exact = chars:FindFirstChild(name)
    if exact then return exact end
    local lower = name:lower()
    for _, m in ipairs(chars:GetChildren()) do
        if m:IsA("Model") and not Players:GetPlayerFromCharacter(m) and m.Name:lower():find(lower, 1, true) then
            return m
        end
    end
    return nil
end

local function findLocationPart(name)
    local wo = workspace:FindFirstChild("_WorldOrigin")
    local locs = wo and wo:FindFirstChild("Locations")
    if locs then
        local p = locs:FindFirstChild(name)
        if p then return p end
    end
    local spawns = wo and wo:FindFirstChild("EnemySpawns")
    if spawns then
        local p = spawns:FindFirstChild(name)
        if p then return p end
    end
    return nil
end

local function getQuestTaskEnemies()
    local qs = QUESTS[S.questKey]
    if not qs then return {} end
    local q = qs[S.questIdx]
    if not q then return {} end
    local list = {}
    for name in pairs(q[3]) do table.insert(list, name) end
    return list
end

local function isBlacklistedWeapon(name)
    return name == "Blox Fruit" or name == "Buso" or name == "Geppo" or name == "Soru" or name == "Ken"
end

local function equipBestTool(preferFruit)
    local c = char() if not c then return nil end
    local h = hum() if not h then return nil end
    local cur = c:FindFirstChildOfClass("Tool")
    if cur and not isBlacklistedWeapon(cur.Name) then return cur end
    local bp = LP:FindFirstChild("Backpack")
    if not bp then return nil end
    local chosen, bestScore = nil, -1
    for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") then
            local tip = t.ToolTip or ""
            local score = 0
            if preferFruit and (tip == "Blox Fruit" or tip == "Fruit") then score = 50 end
            if not preferFruit then
                if tip == "Sword" then score = 40
                elseif tip == "Melee" then score = 35
                elseif tip == "Gun" then score = 25
                elseif tip == "Blox Fruit" then score = 30 end
            end
            if t.Name:lower():find("buddha") then score += 10 end
            if score > bestScore then bestScore = score chosen = t end
        end
    end
    if chosen then pcall(function() h:EquipTool(chosen) end) end
    return chosen
end

local function isFruitTool(tool)
    if not tool then return false end
    local tip = tool.ToolTip or ""
    return tip == "Blox Fruit" or tip == "Fruit" or tool:FindFirstChild("RemoteEvent") ~= nil
end

local function sendSkillKeys()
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

local function doAttackOn(enemy)
    if not enemy then return end
    local h = hum() if not h then return end
    local root = hrp() if not root then return end
    local er = enemy:FindFirstChild("HumanoidRootPart") or enemy:FindFirstChild("UpperTorso") or enemy:FindFirstChild("Head")
    if not er then return end
    local tool = char():FindFirstChildOfClass("Tool") or equipBestTool(false)
    if not tool then return end
    if S.fastAttack then
        local part = enemy:FindFirstChild("UpperTorso") or enemy:FindFirstChild("HumanoidRootPart") or enemy:FindFirstChild("Head")
        if part then
            if RegisterAttack then pcall(function() RegisterAttack:FireServer(0.1) end) end
            if RegisterHit then pcall(function() RegisterHit:FireServer({{enemy, part}}) end) end
        end
    end
    if isFruitTool(tool) then
        local rem = tool:FindFirstChild("RemoteEvent")
        if rem then pcall(function() rem:FireServer("TAP", er.Position) end) end
    elseif tool.ToolTip == "Gun" then
        local rem = tool:FindFirstChild("RemoteEvent")
        if rem then pcall(function() rem:FireServer(er.Position, {er}) end) end
        if ShootGunEvent then pcall(function() ShootGunEvent:FireServer(er.Position, {er}) end) end
    else
        local lcr = tool:FindFirstChild("LeftClickRemote")
        if lcr then pcall(function() lcr:FireServer(Vector3.new(0, 0, -1), 0) end) end
    end
    pcall(function() tool:Activate() end)
    pcall(function()
        VU:CaptureController()
        VU:ClickButton1(Vector2.new(0, 0))
    end)
end

local function isQuestEnemy(e)
    local names = getQuestTaskEnemies()
    if #names == 0 then return true end
    local en = e.Name:lower()
    for _, n in ipairs(names) do
        if en:find(n:lower(), 1, true) then return true end
    end
    return false
end

local function filterByFarmMode(list)
    if S.farmMode == "All" then return list end
    if S.farmMode == "Quest" then
        local out = {}
        for _, e in ipairs(list) do
            if isQuestEnemy(e) then table.insert(out, e) end
        end
        return out
    end
    if S.farmMode == "Bosses" then
        local out = {}
        for _, e in ipairs(list) do
            if isBossEnemy(e) then table.insert(out, e) end
        end
        return out
    end
    local cat = CATEGORIES[S.farmMode]
    if cat then
        local out = {}
        for _, e in ipairs(list) do
            for _, n in ipairs(cat) do
                if e.Name:lower():find(n:lower(), 1, true) then table.insert(out, e) break end
            end
        end
        return out
    end
    return list
end

local function startSelectedQuest()
    local npcName = QUEST_NPCS[S.questKey]
    local npc = npcName and findCharacterByName(npcName)
    local root = hrp()
    if not root then return false end
    if npc then
        local nr = npc:FindFirstChild("HumanoidRootPart") or npc:FindFirstChild("Head")
        if nr then
            if (nr.Position - root.Position).Magnitude > 8 then
                pcall(function() root.CFrame = nr.CFrame * CFrame.new(0, 0, 3) end)
                return false
            end
        end
    end
    local cur = invokeComm("GetCurrentQuest")
    if not cur or cur == "" or cur == "nil" then
        invokeComm("StartQuest", S.questKey, S.questIdx)
        return true
    end
    return false
end

local function bringMobsTick()
    if not S.bringMobs then return end
    local root = hrp() if not root then return end
    if not throttle("bring", 0.15) then return end
    local list = getEnemies()
    for _, e in ipairs(list) do
        local er = e:FindFirstChild("HumanoidRootPart")
        if er then
            local d = (er.Position - root.Position).Magnitude
            if d <= S.bringDist and d > 6 then
                pcall(function() er.CFrame = root.CFrame * CFrame.new(math.random(-3, 3), 0, -math.random(3, 6)) end)
            end
        end
    end
end

local function farmTick()
    if not S.autoFarm then return end
    if not alive() then return end
    if not throttle("farm", S.attackDelay) then return end
    if S.autoBuso then
        local c = char()
        if c and not c:FindFirstChild("HasBuso") and not c:HasTag("Buso") then
            pcall(function() invokeComm("Buso") end)
        end
    end
    local root = hrp()
    if S.autoQuest then
        local cur = invokeComm("GetCurrentQuest")
        if not cur or cur == "" or cur == "nil" then
            startSelectedQuest()
        end
    end
    local list = filterByFarmMode(getEnemies())
    local target = nearestOf(list, S.farmRange)
    if target then
        local er = target:FindFirstChild("HumanoidRootPart")
        if er then
            pcall(function() root.CFrame = er.CFrame * CFrame.new(0, 3, 0) end)
            doAttackOn(target)
            if S.autoSkills then sendSkillKeys() end
        end
    elseif S.autoQuest then
        local qpos = findLocationPart(S.questKey)
        if qpos and root then
            if (qpos.Position - root.Position).Magnitude > 25 then
                pcall(function() root.CFrame = qpos.CFrame + Vector3.new(0, 5, 0) end)
            end
        end
    end
    bringMobsTick()
end

local function bossTick()
    if not S.autoBoss then return end
    if not alive() then return end
    if not throttle("boss", 0.2) then return end
    local enemies = getEnemies()
    local target, bd = nil, math.huge
    local root = hrp()
    for _, e in ipairs(enemies) do
        if isBossEnemy(e) then
            if S.bossName == "" or e.Name:lower():find(S.bossName:lower(), 1, true) then
                local er = e:FindFirstChild("HumanoidRootPart")
                if er then
                    local d = (er.Position - root.Position).Magnitude
                    if d < bd then bd = d target = e end
                end
            end
        end
    end
    if target then
        local er = target:FindFirstChild("HumanoidRootPart")
        if er then
            pcall(function() root.CFrame = er.CFrame * CFrame.new(0, 3, 0) end)
            doAttackOn(target)
            if S.autoSkills then sendSkillKeys() end
        end
        return
    end
    if S.bossName ~= "" then
        for _, b in ipairs(BOSSES) do
            if b.name == S.bossName and b.lv <= level + 300 then
                if (b.pos.Position - root.Position).Magnitude > 30 then
                    pcall(function() root.CFrame = b.pos end)
                end
                break
            end
        end
    end
end

local function chestTick()
    if not (S.autoChest or S.autoBerry) then return end
    if not alive() then return end
    if not throttle("chest", 0.3) then return end
    local root = hrp()
    if S.autoChest then
        local list = getChests()
        local best = nearestOf(list, 800)
        if best and best.part then
            pcall(function() root.CFrame = best.part.CFrame + Vector3.new(0, 3, 0) end)
            pcall(function()
                if firetouchinterest then
                    firetouchinterest(root, best.part, 0)
                    firetouchinterest(root, best.part, 1)
                end
            end)
            for _, d in ipairs(best.model:GetDescendants()) do
                if d:IsA("ProximityPrompt") then pcall(function() fireproximityprompt(d) end) end
            end
            return
        end
    end
    if S.autoBerry then
        local list = getBerries()
        local best = nearestOf(list, 800)
        if best and best.part then
            pcall(function() root.CFrame = best.part.CFrame + Vector3.new(0, 3, 0) end)
            pcall(function()
                if firetouchinterest then
                    firetouchinterest(root, best.part, 0)
                    firetouchinterest(root, best.part, 1)
                end
            end)
        end
    end
end

local function statsTick()
    if not S.autoStats then return end
    if not throttle("stats", 0.25) then return end
    pcall(function() invokeComm("AddPoint", S.statName, S.statPoints) end)
end

local function skillsTick()
    if not S.autoSkills then return end
    if not alive() then return end
    if not throttle("skills", S.skillDelay) then return end
    sendSkillKeys()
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
    if not throttle("esp", 0.35) then return end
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

local function installSilentAim()
    if S.hooksInstalled then return end
    if type(hookmetamethod) ~= "function" then return end
    local ok = pcall(function()
        local mt = getrawmetatable(game)
        if not mt then return end
        setreadonly(mt, false)
        local old = mt.__namecall
        S.origNamecall = old
        mt.__namecall = newcclosure(function(self, ...)
            local method = getnamecallmethod()
            if S.silentAim and string.lower(method) == "fireserver" then
                local nm = self.Name
                local args = {...}
                if nm == "ShootGunEvent" and type(args[1]) == "Vector3" then
                    local t = nearestOf(getEnemies(), 500)
                    if t then
                        local p = t.model:FindFirstChild("UpperTorso") or t.model:FindFirstChild("HumanoidRootPart") or t.model:FindFirstChild("Head")
                        if p then
                            args[1] = p.Position
                            args[2] = {p}
                            return old(self, unpack(args))
                        end
                    end
                elseif nm == "RemoteEvent" and type(args[1]) == "Vector3" then
                    local t = nearestOf(getEnemies(), 500)
                    if t then
                        local p = t.model:FindFirstChild("UpperTorso") or t.model:FindFirstChild("HumanoidRootPart") or t.model:FindFirstChild("Head")
                        if p then
                            args[1] = p.Position
                            return old(self, unpack(args))
                        end
                    end
                end
            end
            return old(self, ...)
        end)
        setreadonly(mt, true)
        S.hooksInstalled = true
    end)
    if ok then S.hooksInstalled = true end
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
        local d = Vector3.zero
        if UIS:IsKeyDown(Enum.KeyCode.W) then d += cam.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.S) then d -= cam.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.A) then d -= cam.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then d += cam.CFrame.RightVector end
        local v = 0
        if UIS:IsKeyDown(Enum.KeyCode.Space) then v += 1 end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then v -= 1 end
        if d.Magnitude > 0 then d = d.Unit end
        bv.Velocity = d * S.flySpd + Vector3.new(0, v * S.flySpd, 0)
        bg.CFrame = cam.CFrame
        h.PlatformStand = true
    end)
end

local function teleportTo(cf, label)
    local r = hrp()
    if r then
        r.CFrame = cf
    end
end

local function tpSea(n)
    if n == 1 then invokeComm("TravelMain")
    elseif n == 2 then invokeComm("TravelDressrosa")
    elseif n == 3 then invokeComm("TravelZou") end
end

local function redeemAllCodes()
    for _, code in ipairs(CODES) do
        pcall(function() invokeComm("Redeem", code) end)
        task.wait(0.25)
    end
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

task.spawn(function()
    task.wait(1)
    local h, r = hum(), hrp()
    if h then
        pcall(function()
            if h.PlatformStand then h.PlatformStand = false end
            if h.WalkSpeed == 0 then h.WalkSpeed = 16 end
        end)
    end
    if r then destroyFly() end
end)

local Window = Airflow:CreateWindow({
    Name = "APEX BLOX FRUITS",
    LoadingSubtitle = LP.Name .. " | " .. seaLabel .. " | Lv " .. tostring(level),
    Icon = "anchor",
    ToggleUIKeybind = "RightShift",
    ConfigurationSaving = { Enabled = false },
    Home = { Tier = "Free", Stats = { "Players", "FPS", "Ping" }, SupportedExecutors = { "Delta", "Potassium", "Codex" } },
})

local FarmTab = Window:CreateTab({ Name = "Farm", Icon = "sprout", Desc = "Auto farm, quests, bosses, chests, stats" })
local CombatTab = Window:CreateTab({ Name = "Combat", Icon = "sword", Desc = "Fast attack, skills, aim, bring" })
local TPTab = Window:CreateTab({ Name = "Teleport", Icon = "map-pin", Desc = "Seas, islands, bosses, fruits" })
local ESPTab = Window:CreateTab({ Name = "ESP", Icon = "eye", Desc = "Players, enemies, bosses, fruits, chests" })
local ShopTab = Window:CreateTab({ Name = "Shop", Icon = "shopping-bag", Desc = "Haki, styles, swords, guns, race" })
local MoveTab = Window:CreateTab({ Name = "Move", Icon = "move", Desc = "Speed, jump, fly, noclip" })
local MiscTab = Window:CreateTab({ Name = "Misc", Icon = "settings", Desc = "Fullbright, codes, server, unload" })

local FarmL = FarmTab:AddLeftGroupbox({ Name = "Auto Farm", Icon = "crosshair" })
local FarmR = FarmTab:AddRightGroupbox({ Name = "Quest + Extras", Icon = "list" })

FarmR:CreateLabel({
    Text = "Sea Info",
    UpdateRate = 2,
    Update = function()
        return seaLabel .. " | Lv " .. tostring(level) .. " | Beli " .. tostring(getBeli())
    end,
})

FarmL:CreateToggle({
    Name = "Auto Farm",
    Flag = "autofarm",
    CurrentValue = false,
    Callback = function(v)
        S.autoFarm = v
        setLoop("farm", v, RunService.Heartbeat, farmTick)
    end,
})

FarmL:CreateDropdown({
    Name = "Farm Mode",
    Options = { "Quest", "All", "Bosses", "CakePrince", "PirateRaid", "Elite", "Bones", "Ectoplasm", "TyrantSkies" },
    CurrentOption = { "Quest" },
    Callback = function(v)
        S.farmMode = type(v) == "table" and v[1] or v
    end,
})

FarmL:CreateSlider({
    Name = "Farm Range",
    Range = { 50, 1000 },
    Increment = 25,
    Suffix = " studs",
    CurrentValue = 300,
    Callback = function(v) S.farmRange = v end,
})

FarmL:CreateSlider({
    Name = "Attack Delay",
    Range = { 0.02, 0.5 },
    Increment = 0.02,
    Suffix = " s",
    CurrentValue = 0.08,
    Callback = function(v) S.attackDelay = v end,
})

FarmL:CreateToggle({
    Name = "Auto Buso Haki",
    Flag = "autobuso",
    CurrentValue = false,
    Callback = function(v) S.autoBuso = v end,
})

FarmR:CreateToggle({
    Name = "Auto Quest",
    Flag = "autoquest",
    CurrentValue = false,
    Callback = function(v) S.autoQuest = v end,
})

local questLabels = {}
for _, q in ipairs(currentQuests) do table.insert(questLabels, q.label) end

FarmR:CreateDropdown({
    Name = "Quest",
    Options = questLabels,
    CurrentOption = { S.questLabel },
    Callback = function(v)
        local chosen = type(v) == "table" and v[1] or v
        for _, q in ipairs(currentQuests) do
            if q.label == chosen then
                S.questKey = q.key
                S.questIdx = q.idx
                S.questLabel = q.label
                return
            end
        end
    end,
})

FarmR:CreateButton({
    Name = "Start Selected Quest Now",
    Callback = function()
        local npcName = QUEST_NPCS[S.questKey]
        local npc = npcName and findCharacterByName(npcName)
        local root = hrp()
        if npc and root then
            local nr = npc:FindFirstChild("HumanoidRootPart") or npc:FindFirstChild("Head")
            if nr then pcall(function() root.CFrame = nr.CFrame * CFrame.new(0, 0, 3) end) end
        end
        task.wait(0.2)
        invokeComm("StartQuest", S.questKey, S.questIdx)
    end,
})

FarmR:CreateToggle({
    Name = "Auto Boss",
    Flag = "autoboss",
    CurrentValue = false,
    Callback = function(v)
        S.autoBoss = v
        setLoop("boss", v, RunService.Heartbeat, bossTick)
    end,
})

local bossLabels = { "Any Boss" }
for _, b in ipairs(BOSSES) do
    table.insert(bossLabels, string.format("[Lv %d] %s", b.lv, b.name))
end

FarmR:CreateDropdown({
    Name = "Boss Target",
    Options = bossLabels,
    CurrentOption = { "Any Boss" },
    Callback = function(v)
        local chosen = type(v) == "table" and v[1] or v
        if chosen == "Any Boss" then S.bossName = ""
        else
            S.bossName = chosen:gsub("^%[Lv %d+%] ", "")
        end
    end,
})

FarmR:CreateToggle({
    Name = "Auto Chests",
    Flag = "autochest",
    CurrentValue = false,
    Callback = function(v)
        S.autoChest = v
        setLoop("chest", S.autoChest or S.autoBerry, RunService.Heartbeat, chestTick)
    end,
})

FarmR:CreateToggle({
    Name = "Auto Berries",
    Flag = "autoberry",
    CurrentValue = false,
    Callback = function(v)
        S.autoBerry = v
        setLoop("chest", S.autoChest or S.autoBerry, RunService.Heartbeat, chestTick)
    end,
})

local StatsBox = FarmTab:AddLeftGroupbox({ Name = "Auto Stats", Icon = "bar-chart" })
StatsBox:CreateToggle({
    Name = "Auto Allocate Points",
    Flag = "autostats",
    CurrentValue = false,
    Callback = function(v)
        S.autoStats = v
        setLoop("stats", v, RunService.Heartbeat, statsTick)
    end,
})
StatsBox:CreateDropdown({
    Name = "Stat",
    Options = { "Melee", "Defense", "Sword", "Gun", "Demon Fruit" },
    CurrentOption = { "Melee" },
    Callback = function(v) S.statName = type(v) == "table" and v[1] or v end,
})
StatsBox:CreateSlider({
    Name = "Points Per Tick",
    Range = { 1, 10 },
    Increment = 1,
    CurrentValue = 1,
    Callback = function(v) S.statPoints = v end,
})

local CombL = CombatTab:AddLeftGroupbox({ Name = "Attack", Icon = "zap" })
local CombR = CombatTab:AddRightGroupbox({ Name = "Skills + Aim", Icon = "sword" })

CombL:CreateToggle({
    Name = "Fast Attack (RegisterHit)",
    Flag = "fastatk",
    CurrentValue = false,
    Callback = function(v) S.fastAttack = v end,
})

CombL:CreateToggle({
    Name = "Auto Skills",
    Flag = "autoskills",
    CurrentValue = false,
    Callback = function(v)
        S.autoSkills = v
        setLoop("skills", v, RunService.Heartbeat, skillsTick)
    end,
})

CombL:CreateSlider({
    Name = "Skill Delay",
    Range = { 0.1, 1.5 },
    Increment = 0.05,
    Suffix = " s",
    CurrentValue = 0.5,
    Callback = function(v) S.skillDelay = v end,
})

CombR:CreateToggle({ Name = "Use Z", Flag = "skz", CurrentValue = true, Callback = function(v) S.skills.Z = v end })
CombR:CreateToggle({ Name = "Use X", Flag = "skx", CurrentValue = true, Callback = function(v) S.skills.X = v end })
CombR:CreateToggle({ Name = "Use C", Flag = "skc", CurrentValue = true, Callback = function(v) S.skills.C = v end })
CombR:CreateToggle({ Name = "Use V", Flag = "skv", CurrentValue = true, Callback = function(v) S.skills.V = v end })
CombR:CreateToggle({ Name = "Use F", Flag = "skf", CurrentValue = true, Callback = function(v) S.skills.F = v end })

CombR:CreateToggle({
    Name = "Silent Aim (Gun/Skills)",
    Flag = "silentaim",
    CurrentValue = false,
    Callback = function(v)
        S.silentAim = v
        if v then installSilentAim() end
    end,
})

CombR:CreateToggle({
    Name = "Bring Mobs",
    Flag = "bringmobs",
    CurrentValue = false,
    Callback = function(v) S.bringMobs = v end,
})

CombR:CreateSlider({
    Name = "Bring Distance",
    Range = { 30, 400 },
    Increment = 10,
    Suffix = " studs",
    CurrentValue = 120,
    Callback = function(v) S.bringDist = v end,
})

local TPL = TPTab:AddLeftGroupbox({ Name = "Seas + Islands", Icon = "map-pin" })
local TPR = TPTab:AddRightGroupbox({ Name = "Dynamic TP", Icon = "target" })

TPL:CreateButton({ Name = "Travel to Sea 1 (Main)", Callback = function() tpSea(1) end })
TPL:CreateButton({ Name = "Travel to Sea 2 (Dressrosa)", Callback = function() tpSea(2) end })
TPL:CreateButton({ Name = "Travel to Sea 3 (Zou)", Callback = function() tpSea(3) end })

local locationMap = {}
local locationLabels = {}

local function rebuildLocations()
    table.clear(locationMap)
    table.clear(locationLabels)
    local s1 = {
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
    for n, cf in pairs(s1) do locationMap[n] = cf table.insert(locationLabels, n) end
    local wo = workspace:FindFirstChild("_WorldOrigin")
    if wo then
        local locs = wo:FindFirstChild("Locations")
        if locs then
            for _, p in ipairs(locs:GetChildren()) do
                if p:IsA("BasePart") and p.Name ~= "" and not locationMap[p.Name] then
                    locationMap[p.Name] = p.CFrame
                    table.insert(locationLabels, p.Name)
                end
            end
        end
        local sp = wo:FindFirstChild("EnemySpawns")
        if sp then
            for _, p in ipairs(sp:GetChildren()) do
                if p:IsA("BasePart") and p.Name ~= "" and not locationMap[p.Name] then
                    locationMap[p.Name] = p.CFrame
                    table.insert(locationLabels, p.Name)
                end
            end
        end
    end
    table.sort(locationLabels)
end

rebuildLocations()

local selectedLoc = locationLabels[1] or "Starter Island"

TPL:CreateDropdown({
    Name = "Location",
    Options = locationLabels,
    CurrentOption = { selectedLoc },
    Callback = function(v) selectedLoc = type(v) == "table" and v[1] or v end,
})

TPL:CreateButton({
    Name = "Teleport to Location",
    Callback = function()
        local cf = locationMap[selectedLoc]
        if cf then teleportTo(cf + Vector3.new(0, 5, 0), selectedLoc) end
    end,
})

TPL:CreateButton({
    Name = "Refresh Locations",
    Callback = function()
        rebuildLocations()
    end,
})

TPL:CreateButton({
    Name = "TP to Selected Quest NPC",
    Callback = function()
        local npcName = QUEST_NPCS[S.questKey]
        local npc = npcName and findCharacterByName(npcName)
        if npc then
            local nr = npc:FindFirstChild("HumanoidRootPart") or npc:FindFirstChild("Head")
            if nr then teleportTo(nr.CFrame * CFrame.new(0, 0, 3), npcName) end
        end
    end,
})

TPL:CreateButton({
    Name = "TP to Raid Island",
    Callback = function()
        local wo = workspace:FindFirstChild("_WorldOrigin")
        local locs = wo and wo:FindFirstChild("Locations")
        if locs then
            for i = 5, 1, -1 do
                local p = locs:FindFirstChild("Island " .. tostring(i))
                if p and p:IsA("BasePart") then
                    teleportTo(p.CFrame + Vector3.new(0, 10, 0), "Island " .. tostring(i))
                    return
                end
            end
        end
    end,
})

TPR:CreateButton({
    Name = "TP to Selected Boss",
    Callback = function()
        if S.bossName == "" then return end
        for _, b in ipairs(BOSSES) do
            if b.name == S.bossName then
                teleportTo(b.pos + Vector3.new(0, 5, 0), b.name)
                return
            end
        end
    end,
})

TPR:CreateButton({
    Name = "TP to Nearest Fruit",
    Callback = function()
        local best = nearestOf(getFruits(), 1e6)
        if best and best.part then teleportTo(best.part.CFrame + Vector3.new(0, 3, 0), best.name) end
    end,
})

TPR:CreateButton({
    Name = "TP to Nearest Chest",
    Callback = function()
        local best = nearestOf(getChests(), 1e6)
        if best and best.part then teleportTo(best.part.CFrame + Vector3.new(0, 3, 0), "Chest") end
    end,
})

TPR:CreateButton({
    Name = "TP to Nearest Berry",
    Callback = function()
        local best = nearestOf(getBerries(), 1e6)
        if best and best.part then teleportTo(best.part.CFrame + Vector3.new(0, 3, 0), "Berry") end
    end,
})

TPR:CreateButton({
    Name = "TP to Nearest Sea Beast",
    Callback = function()
        local best = nearestOf(getSeaBeasts(), 1e6)
        if best and best.part then teleportTo(best.part.CFrame + Vector3.new(0, 10, 0), best.name) end
    end,
})

TPR:CreateButton({
    Name = "Save Position",
    Callback = function()
        local r = hrp()
        if r then S.savedPos = r.CFrame end
    end,
})

TPR:CreateButton({
    Name = "TP to Saved",
    Callback = function()
        if S.savedPos then teleportTo(S.savedPos, "Saved") end
    end,
})

local EL = ESPTab:AddLeftGroupbox({ Name = "ESP Targets", Icon = "eye" })
local ER = ESPTab:AddRightGroupbox({ Name = "World", Icon = "sun" })

EL:CreateToggle({ Name = "Players", Flag = "espp", CurrentValue = false, Callback = function(v) S.espPlayers = v setLoop("esp", true, RunService.Heartbeat, espTick) end })
EL:CreateToggle({ Name = "Enemies", Flag = "espe", CurrentValue = false, Callback = function(v) S.espEnemies = v setLoop("esp", true, RunService.Heartbeat, espTick) end })
EL:CreateToggle({ Name = "Bosses", Flag = "espb", CurrentValue = false, Callback = function(v) S.espBosses = v setLoop("esp", true, RunService.Heartbeat, espTick) end })
EL:CreateToggle({ Name = "Fruits", Flag = "espf", CurrentValue = false, Callback = function(v) S.espFruits = v setLoop("esp", true, RunService.Heartbeat, espTick) end })
EL:CreateToggle({ Name = "Chests", Flag = "espc", CurrentValue = false, Callback = function(v) S.espChests = v setLoop("esp", true, RunService.Heartbeat, espTick) end })
EL:CreateToggle({ Name = "Berries", Flag = "espbr", CurrentValue = false, Callback = function(v) S.espBerries = v setLoop("esp", true, RunService.Heartbeat, espTick) end })
EL:CreateToggle({ Name = "Sea Beasts", Flag = "espsb", CurrentValue = false, Callback = function(v) S.espSeaBeasts = v setLoop("esp", true, RunService.Heartbeat, espTick) end })

ER:CreateToggle({
    Name = "Fullbright",
    Flag = "fb",
    CurrentValue = false,
    Callback = function(v)
        S.fullbright = v
        if v then
            pcall(function()
                Light.Ambient = Color3.new(1,1,1)
                Light.OutdoorAmbient = Color3.new(1,1,1)
                Light.Brightness = 2
            end)
        end
    end,
})

local ShopL = ShopTab:AddLeftGroupbox({ Name = "Haki + Styles", Icon = "shield" })
local ShopR = ShopTab:AddRightGroupbox({ Name = "Weapons + Items", Icon = "shopping-bag" })
local ShopB = ShopTab:AddLeftGroupbox({ Name = "Race + Extras", Icon = "users" })

for _, item in ipairs(SHOP) do
    local label, args = item[1], item[2]
    local target = ShopR
    if label:find("Buso") or label:find("Geppo") or label:find("Soru") or label:find("Ken") or label:find("Leg") or label:find("Electro") or label:find("Fishman") or label:find("Superhuman") or label:find("Step") or label:find("Sharkman") or label:find("Claw") or label:find("Talon") or label:find("GodHuman") or label:find("Sanguine") then
        target = ShopL
    elseif label:find("Race") or label:find("Reroll") or label:find("Reset") then
        target = ShopB
    end
    target:CreateButton({
        Name = label,
        Callback = function()
            pcall(function() invokeComm(unpack(args)) end)
        end,
    })
end

local ML = MoveTab:AddLeftGroupbox({ Name = "Speed / Jump", Icon = "move" })
local MR = MoveTab:AddRightGroupbox({ Name = "Fly / Noclip", Icon = "wind" })

ML:CreateSlider({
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

ML:CreateSlider({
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
    Callback = function(v) syncFly(v) end,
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
local MR2 = MiscTab:AddRightGroupbox({ Name = "Codes + Tools", Icon = "key" })

ML2:CreateToggle({ Name = "Anti-AFK", Flag = "antiafk", CurrentValue = true, Callback = function(v) S.antiAfk = v end })
ML2:CreateButton({ Name = "Rejoin Server", Callback = function() pcall(function() TS:Teleport(game.PlaceId, LP) end) end })
ML2:CreateButton({ Name = "Server Hop", Callback = function() serverHop() end })
ML2:CreateButton({ Name = "Unload Script", Callback = function() if _G.ApexBF_Cleanup then pcall(_G.ApexBF_Cleanup) end end })

MR2:CreateButton({ Name = "Redeem All Codes", Callback = function() redeemAllCodes() end })
MR2:CreateButton({ Name = "Refresh Sea + Level", Callback = function()
    seaNum = getSea()
    level = getLevel()
    seaLabel = "Sea " .. tostring(seaNum)
    currentQuests = buildQuestListForSea(seaNum)
    bestQuest = findBestQuest(seaNum, level)
    Window:Notify({ Title = "Info", Text = seaLabel .. " | Lv " .. tostring(level), Type = "Info" })
end })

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

_G.ApexBF_Cleanup = function()
    S.autoFarm = false S.autoQuest = false S.autoBoss = false S.autoChest = false S.autoBerry = false
    S.fastAttack = false S.autoBuso = false S.autoSkills = false S.autoStats = false S.silentAim = false
    S.fly = false S.noclip = false S.infJump = false
    S.espPlayers = false S.espEnemies = false S.espBosses = false S.espFruits = false S.espChests = false S.espBerries = false S.espSeaBeasts = false
    for _, c in pairs(S.loops) do pcall(function() c:Disconnect() end) end
    for _, c in ipairs(S.conns) do pcall(function() c:Disconnect() end) end
    table.clear(S.loops) table.clear(S.conns)
    for inst in pairs(S.espCache) do clearESP(inst) end
    destroyFly()
    local h = hum()
    if h then pcall(function() h.WalkSpeed = 16 h.UseJumpPower = true h.JumpPower = 50 h.PlatformStand = false end) end
    pcall(function() Light.Ambient = Color3.fromRGB(137,137,137) end)
    if Window and Window.Destroy then pcall(function() Window:Destroy() end) end
    _G.ApexBF_Cleanup = nil
end

Window:Notify({ Title = "APEX BLOX FRUITS", Text = seaLabel .. " | Lv " .. tostring(level) .. " | " .. (bestQuest and bestQuest.label or ""), Type = "Info" })