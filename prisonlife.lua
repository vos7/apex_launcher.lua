-- APEX PRISON LIFE - Skeleton v1
-- PlaceId: 155615604

if _G.ApexPL_Cleanup then pcall(_G.ApexPL_Cleanup) end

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
local RS = game:GetService("ReplicatedStorage")
local Teams = game:GetService("Teams")
local VU = game:GetService("VirtualUser")
local TS = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local LP = Players.LocalPlayer

local HOST
do
    local ok, h = pcall(function() if type(gethui) == "function" then return gethui() end end)
    if ok and h then HOST = h end
    if not HOST then
        local ok2, cg = pcall(function() return game:GetService("CoreGui") end)
        if ok2 and cg then HOST = cg end
    end
    if not HOST then HOST = LP:WaitForChild("PlayerGui", 10) end
end

local CONFIG_FILE = "apex_pl_config.json"

local TEAM_COLORS = {
    Guards = Color3.fromRGB(80, 150, 255),
    Inmates = Color3.fromRGB(255, 160, 60),
    Criminals = Color3.fromRGB(255, 80, 80),
    Neutral = Color3.fromRGB(200, 200, 200),
}

local GUN_NAMES = {
    "AK-47", "M4A1", "FAL", "MP5",
    "Remington 870", "M700", "Revolver", "M9",
}

local S = {
    killAura = false, killAuraRange = 6,
    autoArrest = false, arrestCooldown = 5.25,
    autoShoot = false, autoShootRange = 500,
    esp = true, espName = false, espRoleColor = true,
    espCache = {},
    fly = false, flySpeed = 80, flyVel = nil, flyGyro = nil,
    noclip = false, noclipConn = nil, noclipSaved = {},
    speed = 16, jump = 50, infJump = false,
    antiFling = false, antiAFK = true,
    lastArrest = 0, lastMelee = 0, lastShot = 0,
    teamName = "?", teams = {}, criminals = {},
    conns = {}, loops = {}, log = {},
}

local function char() return LP.Character end
local function hrp() local c = char() return c and c:FindFirstChild("HumanoidRootPart") end
local function hum() local c = char() return c and c:FindFirstChildOfClass("Humanoid") end

local function log(m)
    table.insert(S.log, 1, string.format("[%s] %s", os.date("%H:%M:%S"), m))
    if #S.log > 20 then table.remove(S.log) end
    print("[APEX PL] " .. m)
end

local function addConn(c) table.insert(S.conns, c) return c end

local function setLoop(n, on, ev, fn)
    if on and not S.loops[n] and ev and fn then S.loops[n] = ev:Connect(fn)
    elseif not on and S.loops[n] then S.loops[n]:Disconnect() S.loops[n] = nil end
end

local function getPlayerTeam(p)
    if not p then return "Neutral" end
    local team = p.Team
    if team then
        local n = (team.Name or ""):lower()
        if n:find("guard") then return "Guards" end
        if n:find("inmate") or n:find("prisoner") then return "Inmates" end
        if n:find("crim") or n:find("neutral") then return "Criminals" end
    end
    local ok, tc = pcall(function() return p.TeamColor end)
    if ok and tc then
        local name = tc.Name
        if name == "Bright blue" then return "Guards" end
        if name == "Bright orange" then return "Inmates" end
        if name == "Medium stone grey" then return "Criminals" end
    end
    return "Neutral"
end

local function getRoleColor(role)
    return TEAM_COLORS[role] or TEAM_COLORS.Neutral
end

local function refreshTeams()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then
            local role = getPlayerTeam(p)
            S.teams[p] = role
            if role == "Criminals" then
                S.criminals[p] = true
            else
                S.criminals[p] = nil
            end
        end
    end
    S.teamName = getPlayerTeam(LP)
end

local function isAlive(p)
    if not p or not p.Character then return false end
    local h = p.Character:FindFirstChildOfClass("Humanoid")
    return h and h.Health > 0
end

local function findRemote(paths, classType)
    for _, path in ipairs(paths) do
        local cur = game
        for _, name in ipairs(path) do
            cur = cur and cur:FindFirstChild(name)
        end
        if cur and (not classType or cur:IsA(classType)) then return cur end
    end
    return nil
end

local function getItemHandler()
    return findRemote({
        {"Workspace", "Remote", "ItemHandler"},
    })
end

local function getMeleeRemote()
    return findRemote({
        {"ReplicatedStorage", "meleeEvent"},
        {"ReplicatedStorage", "Remotes", "meleeEvent"},
    }, "RemoteEvent")
end

local function getShootRemote()
    return findRemote({
        {"ReplicatedStorage", "GunRemotes", "ShootEvent"},
        {"ReplicatedStorage", "ShootEvent"},
    }, "RemoteEvent")
end

local function getArrestRemote()
    return findRemote({
        {"ReplicatedStorage", "Remotes", "ArrestPlayer"},
    })
end

local function getTeamChangeRemote()
    return findRemote({
        {"ReplicatedStorage", "Remotes", "RequestTeamChange"},
    }, "RemoteEvent")
end

local function getGunName()
    local c = char()
    if not c then return nil end
    for _, t in ipairs(c:GetChildren()) do
        if t:IsA("Tool") then
            local n = t.Name
            for _, g in ipairs(GUN_NAMES) do
                if n == g or n:find(g, 1, true) then return n end
            end
        end
    end
    return nil
end

local function giveGun(gunName)
    local handler = getItemHandler()
    if not handler then log("ItemHandler missing") return false end
    local items = workspace:FindFirstChild("Prison_ITEMS")
    if not items then log("Prison_ITEMS missing") return false end
    local giver = items:FindFirstChild("giver")
    if not giver then log("giver missing") return false end
    local gunGiver = giver:FindFirstChild(gunName)
    if not gunGiver then log("giver." .. gunName .. " missing") return false end
    local pickup = gunGiver:FindFirstChild("ITEMPICKUP")
    if not pickup then log(gunName .. ".ITEMPICKUP missing") return false end
    local ok, err = pcall(function() handler:InvokeServer(pickup) end)
    if ok then
        log("Gave " .. gunName)
        return true
    end
    log("Give failed: " .. tostring(err))
    return false
end

local function giveAllGuns()
    local items = workspace:FindFirstChild("Prison_ITEMS")
    if not items then return end
    local giver = items:FindFirstChild("giver")
    if not giver then return end
    local count = 0
    for _, name in ipairs(GUN_NAMES) do
        if giver:FindFirstChild(name) then
            if giveGun(name) then
                count = count + 1
                task.wait(0.15)
            end
        end
    end
    log("Gave " .. count .. " guns (server caps at 2 primary)")
end

local function killAuraStep()
    if tick() - S.lastMelee < 0.15 then return end
    local mr = hrp() if not mr then return end
    local melee = getMeleeRemote() if not melee then return end
    for p, isCrim in pairs(S.criminals) do
        if isCrim and isAlive(p) then
            local r = p.Character:FindFirstChild("HumanoidRootPart")
            if r and (r.Position - mr.Position).Magnitude <= S.killAuraRange then
                S.lastMelee = tick()
                pcall(function() melee:FireServer(p) end)
                return
            end
        end
    end
end

local function autoArrestStep()
    if S.teamName ~= "Guards" then return end
    if tick() - S.lastArrest < S.arrestCooldown then return end
    local h = hum()
    if not h or h.Health <= 0 then return end
    local mr = hrp() if not mr then return end
    local remote = getArrestRemote() if not remote then return end
    for p, isCrim in pairs(S.criminals) do
        if isCrim and isAlive(p) then
            local r = p.Character:FindFirstChild("HumanoidRootPart")
            if r and (r.Position - mr.Position).Magnitude <= 15 then
                S.lastArrest = tick()
                pcall(function()
                    if remote:IsA("RemoteFunction") then
                        remote:InvokeServer(p, 1)
                    else
                        remote:FireServer(p)
                    end
                end)
                return
            end
        end
    end
end

local function autoShootStep()
    if tick() - S.lastShot < 0.1 then return end
    local c = char() if not c then return end
    local gunName = getGunName() if not gunName then return end
    local shoot = getShootRemote() if not shoot then return end
    local mr = hrp() if not mr then return end
    local head = c:FindFirstChild("Head") or mr
    local target = nil
    local closestDist = math.huge
    for p, isCrim in pairs(S.criminals) do
        if isCrim and isAlive(p) then
            local tHead = p.Character:FindFirstChild("Head")
            local tRoot = p.Character:FindFirstChild("HumanoidRootPart")
            if tHead and tRoot then
                local d = (tRoot.Position - mr.Position).Magnitude
                if d < closestDist and d <= S.autoShootRange then
                    closestDist = d
                    target = tHead
                end
            end
        end
    end
    if not target then return end
    S.lastShot = tick()
    local bulletTable = {
        { Cframe = CFrame.new(head.Position, target.Position), Distance = S.autoShootRange }
    }
    pcall(function() shoot:FireServer(bulletTable, gunName) end)
end

local function espRemove(p)
    local e = S.espCache[p]
    if e then
        for _, o in ipairs(e) do
            pcall(function() if o and o.Parent then o:Destroy() end end)
        end
        S.espCache[p] = nil
    end
end

local function removeAllESP()
    for p in pairs(S.espCache) do espRemove(p) end
end

local function espAdd(p)
    if p == LP then return end
    espRemove(p)
    if not isAlive(p) then return end
    local c = p.Character if not c then return end
    local head = c:FindFirstChild("Head") if not head then return end
    local role = S.teams[p] or "Neutral"
    local col = S.espRoleColor and getRoleColor(role) or Color3.fromRGB(255, 100, 100)
    local items = {}
    if S.esp then
        local hl = Instance.new("Highlight")
        hl.FillColor = col
        hl.OutlineColor = col
        hl.FillTransparency = 0.55
        hl.OutlineTransparency = 0
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.Adornee = c
        pcall(function() hl.Parent = HOST end)
        table.insert(items, hl)
        items.hl = hl
    end
    if S.espName then
        local bb = Instance.new("BillboardGui")
        bb.Size = UDim2.new(0, 150, 0, 20)
        bb.StudsOffset = Vector3.new(0, 3, 0)
        bb.AlwaysOnTop = true
        bb.Adornee = head
        pcall(function() bb.Parent = HOST end)
        local nl = Instance.new("TextLabel")
        nl.Size = UDim2.new(1, 0, 1, 0)
        nl.BackgroundTransparency = 1
        nl.Text = p.Name .. " | " .. role
        nl.TextColor3 = col
        nl.Font = Enum.Font.GothamBold
        nl.TextSize = 12
        nl.TextStrokeTransparency = 0.5
        nl.Parent = bb
        table.insert(items, bb)
        items.nl = nl
        items.bb = bb
    end
    S.espCache[p] = items
end

local function espUpdate()
    local toRemove = {}
    for p, e in pairs(S.espCache) do
        if not isAlive(p) then
            table.insert(toRemove, p)
        else
            local c = p.Character
            local root = c and c:FindFirstChild("HumanoidRootPart")
            local role = S.teams[p] or "Neutral"
            local col = S.espRoleColor and getRoleColor(role) or Color3.fromRGB(255, 100, 100)
            if e.hl then e.hl.FillColor, e.hl.OutlineColor = col, col end
            if e.nl and root then
                local mr = hrp()
                local d = mr and math.floor((root.Position - mr.Position).Magnitude) or 0
                e.nl.Text = p.Name .. " | " .. role .. " | " .. d .. "m"
                e.nl.TextColor3 = col
            end
        end
    end
    for _, p in ipairs(toRemove) do espRemove(p) end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and not S.espCache[p] and isAlive(p) then
            if S.esp or S.espName then espAdd(p) end
        end
    end
end

local function destroyFly()
    if S.flyVel then pcall(function() S.flyVel:Destroy() end) S.flyVel = nil end
    if S.flyGyro then pcall(function() S.flyGyro:Destroy() end) S.flyGyro = nil end
end

local function toggleFly(on)
    S.fly = on
    if not on then
        setLoop("fly", false)
        destroyFly()
        local h = hum() if h then pcall(function() h.PlatformStand = false end) end
        return
    end
    if not hrp() then S.fly = false return end
    setLoop("fly", true, RunService.Heartbeat, function()
        if not S.fly then return end
        local r = hrp() local h = hum()
        if not r or not h then destroyFly() return end
        local cam = workspace.CurrentCamera
        local mv = Vector3.zero
        if UIS:IsKeyDown(Enum.KeyCode.W) then mv += cam.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.S) then mv -= cam.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.A) then mv -= cam.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then mv += cam.CFrame.RightVector end
        local v = 0
        if UIS:IsKeyDown(Enum.KeyCode.Space) then v += 1 end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then v -= 1 end
        local dir = mv.Magnitude > 0 and mv.Unit or Vector3.zero
        if not S.flyVel or S.flyVel.Parent ~= r then
            destroyFly()
            S.flyVel = Instance.new("BodyVelocity")
            S.flyVel.MaxForce = Vector3.new(9e9, 9e9, 9e9)
            S.flyVel.Parent = r
            S.flyGyro = Instance.new("BodyGyro")
            S.flyGyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
            S.flyGyro.P = 90000
            S.flyGyro.Parent = r
        end
        S.flyVel.Velocity = dir * S.flySpeed + Vector3.new(0, v * S.flySpeed, 0)
        S.flyGyro.CFrame = cam.CFrame
        h.PlatformStand = true
    end)
end

local function toggleNoclip(on)
    S.noclip = on
    if S.noclipConn then pcall(function() S.noclipConn:Disconnect() end) S.noclipConn = nil end
    if not on then
        for part, o in pairs(S.noclipSaved) do
            if part.Parent then pcall(function() part.CanCollide = o end) end
        end
        table.clear(S.noclipSaved)
        return
    end
    S.noclipConn = RunService.Stepped:Connect(function()
        if not S.noclip then return end
        local c = char() if not c then return end
        for _, part in ipairs(c:GetDescendants()) do
            if part:IsA("BasePart") then
                if S.noclipSaved[part] == nil then S.noclipSaved[part] = part.CanCollide end
                if part.CanCollide then pcall(function() part.CanCollide = false end) end
            end
        end
    end)
    addConn(S.noclipConn)
end

local function toggleAntiFling(on)
    S.antiFling = on
    if on then
        setLoop("antiFling", true, RunService.Heartbeat, function()
            if not S.antiFling then return end
            local r = hrp() if not r then return end
            local v = r.AssemblyLinearVelocity
            if v.Magnitude > 350 then r.AssemblyLinearVelocity = v * 0.04 end
        end)
    else
        setLoop("antiFling", false)
    end
end

local function saveConfig()
    if type(writefile) ~= "function" then return false end
    local keys = {
        "killAura","killAuraRange","autoArrest","arrestCooldown","autoShoot","autoShootRange",
        "esp","espName","espRoleColor","fly","flySpeed","noclip","speed",
        "jump","infJump","antiFling","antiAFK",
    }
    local data = {}
    for _, k in ipairs(keys) do data[k] = S[k] end
    return pcall(function()
        writefile(CONFIG_FILE, HttpService:JSONEncode(data))
    end)
end

local function loadConfig()
    if type(isfile) ~= "function" or type(readfile) ~= "function" then return end
    if not isfile(CONFIG_FILE) then return end
    local content = readfile(CONFIG_FILE)
    if type(content) ~= "string" then return end
    local ok, data = pcall(function() return HttpService:JSONDecode(content) end)
    if not ok or type(data) ~= "table" then return end
    for k, v in pairs(data) do
        if S[k] ~= nil and type(v) == type(S[k]) then S[k] = v end
    end
end

loadConfig()
refreshTeams()

local Window = Airflow:CreateWindow({
    Name = "APEX PRISON LIFE",
    LoadingSubtitle = LP.Name .. " | " .. tostring(game.PlaceId),
    ToggleKey = Enum.KeyCode.RightShift,
    Icon = "lock",
    Size = UDim2.fromOffset(860, 640),
})

local function safeTab(name, icon)
    local ok, tab = pcall(function() return Window:CreateTab({ Name = name, Icon = icon }) end)
    if ok and tab then return tab end
    local ok2, tab2 = pcall(function() return Window:CreateTab({ Name = name, Icon = "settings" }) end)
    if ok2 and tab2 then return tab2 end
    return nil
end

local CombatTab = safeTab("Combat", "sword")
local ESPTab = safeTab("ESP", "eye")
local GunsTab = safeTab("Guns", "target")
local TeamTab = safeTab("Team", "users")
local MoveTab = safeTab("Move", "move")
local MiscTab = safeTab("Misc", "settings")

if CombatTab then
    local KillBox = CombatTab:CreateGroupbox({ Name = "Kill Aura" })
    local ArrestBox = CombatTab:CreateGroupbox({ Name = "Auto Arrest" })
    local ShootBox = CombatTab:CreateGroupbox({ Name = "Auto Shoot" })

    KillBox:CreateToggle({
        Name = "Kill Aura",
        Desc = "Melee nearby Criminals (within stud threshold)",
        Flag = "killAura",
        CurrentValue = S.killAura,
        Callback = function(v)
            S.killAura = v
            if v then
                setLoop("killAura", true, RunService.Heartbeat, function() pcall(killAuraStep) end)
            else
                setLoop("killAura", false)
            end
        end,
    })
    KillBox:CreateSlider({
        Name = "Range",
        Range = { 2, 6 }, Increment = 0.5, Suffix = " studs",
        CurrentValue = S.killAuraRange,
        Flag = "killAuraRange",
        Callback = function(v) S.killAuraRange = v end,
    })
    KillBox:CreateLabel({ Text = "meleeEvent is honeypotted - fires Criminals only. Innocents immune (Nov 2025)." })

    ArrestBox:CreateToggle({
        Name = "Auto Arrest",
        Desc = "Arrests nearby Criminals (Guards only)",
        Flag = "autoArrest",
        CurrentValue = S.autoArrest,
        Callback = function(v)
            S.autoArrest = v
            if v then
                setLoop("autoArrest", true, RunService.Heartbeat, function() pcall(autoArrestStep) end)
            else
                setLoop("autoArrest", false)
            end
        end,
    })
    ArrestBox:CreateSlider({
        Name = "Cooldown",
        Range = { 5.5, 10 }, Increment = 0.25, Suffix = " s",
        CurrentValue = S.arrestCooldown,
        Flag = "arrestCooldown",
        Callback = function(v) S.arrestCooldown = v end,
    })
    ArrestBox:CreateLabel({ Text = "5.25s+ enforced. Dead cops blocked (Late 2025)." })

    ShootBox:CreateToggle({
        Name = "Auto Shoot",
        Desc = "Fires at closest Criminal (needs gun equipped)",
        Flag = "autoShoot",
        CurrentValue = S.autoShoot,
        Callback = function(v)
            S.autoShoot = v
            if v then
                setLoop("autoShoot", true, RunService.Heartbeat, function() pcall(autoShootStep) end)
            else
                setLoop("autoShoot", false)
            end
        end,
    })
    ShootBox:CreateSlider({
        Name = "Range",
        Range = { 50, 1000 }, Increment = 25, Suffix = " studs",
        CurrentValue = S.autoShootRange,
        Flag = "autoShootRange",
        Callback = function(v) S.autoShootRange = v end,
    })
end

if ESPTab then
    local MainBox = ESPTab:CreateGroupbox({ Name = "Player ESP" })
    local InfoBox = ESPTab:CreateGroupbox({ Name = "Info" })

    MainBox:CreateToggle({
        Name = "ESP Body",
        Flag = "esp",
        CurrentValue = S.esp,
        Callback = function(v) S.esp = v removeAllESP() end,
    })
    MainBox:CreateToggle({
        Name = "ESP Name",
        Flag = "espName",
        CurrentValue = S.espName,
        Callback = function(v) S.espName = v removeAllESP() end,
    })
    MainBox:CreateToggle({
        Name = "Role Color",
        Desc = "Blue=Guards, Orange=Inmates, Red=Criminals",
        Flag = "espRoleColor",
        CurrentValue = S.espRoleColor,
        Callback = function(v) S.espRoleColor = v end,
    })

    InfoBox:CreateLabel({
        Text = "Your Team",
        UpdateRate = 1,
        Update = function() return "Team: " .. tostring(S.teamName) end,
    })
    InfoBox:CreateLabel({
        Text = "Criminals",
        UpdateRate = 1,
        Update = function()
            local count = 0
            for _ in pairs(S.criminals) do count = count + 1 end
            return "Criminals tracked: " .. count
        end,
    })
end

if GunsTab then
    local GiveBox = GunsTab:CreateGroupbox({ Name = "Give Guns" })
    local ListBox = GunsTab:CreateGroupbox({ Name = "Quick Give" })

    GiveBox:CreateButton({
        Name = "Give All Guns",
        Desc = "Server caps at 2 primary weapons",
        Callback = function() task.spawn(giveAllGuns) end,
    })
    GiveBox:CreateLabel({ Text = "Uses ItemHandler:InvokeServer(ITEMPICKUP)" })

    for _, gun in ipairs(GUN_NAMES) do
        ListBox:CreateButton({
            Name = "Give " .. gun,
            Callback = function() task.spawn(function() giveGun(gun) end) end,
        })
    end
end

if TeamTab then
    local Box = TeamTab:CreateGroupbox({ Name = "Team Switch" })
    local InfoBox = TeamTab:CreateGroupbox({ Name = "Diagnostics" })

    Box:CreateButton({
        Name = "Switch to Guards",
        Desc = "Via RequestTeamChange",
        Callback = function()
            local rem = getTeamChangeRemote()
            if not rem then
                Window:Notify({ Title = "Team", Text = "RequestTeamChange not found", Type = "Warning" })
                return
            end
            pcall(function() rem:FireServer("Guards") end)
            log("Switch to Guards requested")
        end,
    })
    Box:CreateButton({
        Name = "Switch to Inmates",
        Desc = "Via RequestTeamChange",
        Callback = function()
            local rem = getTeamChangeRemote()
            if not rem then
                Window:Notify({ Title = "Team", Text = "RequestTeamChange not found", Type = "Warning" })
                return
            end
            pcall(function() rem:FireServer("Inmates") end)
            log("Switch to Inmates requested")
        end,
    })
    Box:CreateLabel({ Text = "TeamEvent is HONEYPOTTED (Feb 2026) - do not use." })

    InfoBox:CreateButton({
        Name = "Check Available Remotes",
        Callback = function()
            local found = {}
            if getItemHandler() then table.insert(found, "ItemHandler") end
            if getMeleeRemote() then table.insert(found, "meleeEvent") end
            if getShootRemote() then table.insert(found, "ShootEvent") end
            if getArrestRemote() then table.insert(found, "ArrestPlayer") end
            if getTeamChangeRemote() then table.insert(found, "RequestTeamChange") end
            local txt = #found > 0 and table.concat(found, ", ") or "none"
            Window:Notify({ Title = "Remotes", Text = txt, Type = "Info", Duration = 8 })
            print("[APEX PL] Remotes found: " .. txt)
        end,
    })
end

if MoveTab then
    local MainBox = MoveTab:CreateGroupbox({ Name = "Movement" })
    local StealthBox = MoveTab:CreateGroupbox({ Name = "Stealth" })

    MainBox:CreateToggle({
        Name = "Fly",
        Flag = "fly",
        CurrentValue = S.fly,
        Callback = function(v) toggleFly(v) end,
    })
    MainBox:CreateSlider({
        Name = "Fly Speed",
        Range = { 30, 300 }, Increment = 10, Suffix = " studs/s",
        CurrentValue = S.flySpeed,
        Flag = "flySpeed",
        Callback = function(v) S.flySpeed = v end,
    })
    MainBox:CreateToggle({
        Name = "Infinite Jump",
        Flag = "infJump",
        CurrentValue = S.infJump,
        Callback = function(v) S.infJump = v end,
    })
    MainBox:CreateSlider({
        Name = "Walk Speed",
        Range = { 16, 200 }, Increment = 2,
        CurrentValue = S.speed,
        Flag = "speed",
        Callback = function(v)
            S.speed = v
            local h = hum() if h then h.WalkSpeed = v end
        end,
    })
    MainBox:CreateSlider({
        Name = "Jump Power",
        Range = { 50, 500 }, Increment = 10,
        CurrentValue = S.jump,
        Flag = "jump",
        Callback = function(v)
            S.jump = v
            local h = hum()
            if h then h.UseJumpPower = true h.JumpPower = v end
        end,
    })

    StealthBox:CreateToggle({
        Name = "Noclip",
        Flag = "noclip",
        CurrentValue = S.noclip,
        Callback = function(v) toggleNoclip(v) end,
    })
end

if MiscTab then
    local ProtBox = MiscTab:CreateGroupbox({ Name = "Protection" })
    local ServerBox = MiscTab:CreateGroupbox({ Name = "Server" })

    ProtBox:CreateToggle({
        Name = "Anti-Fling",
        Flag = "antiFling",
        CurrentValue = S.antiFling,
        Callback = function(v) toggleAntiFling(v) end,
    })

    ServerBox:CreateButton({
        Name = "Save Config",
        Callback = function()
            if saveConfig() then
                Window:Notify({ Title = "Config", Text = "Saved", Type = "Success" })
            else
                Window:Notify({ Title = "Config", Text = "Save failed", Type = "Warning" })
            end
        end,
    })
    ServerBox:CreateButton({
        Name = "Load Config",
        Callback = function()
            loadConfig()
            Window:Notify({ Title = "Config", Text = "Loaded", Type = "Info" })
        end,
    })
    ServerBox:CreateButton({
        Name = "Rejoin",
        Callback = function() pcall(function() TS:Teleport(game.PlaceId, LP) end) end,
    })
    ServerBox:CreateButton({
        Name = "Unload",
        Callback = function() if _G.ApexPL_Cleanup then pcall(_G.ApexPL_Cleanup) end end,
    })
end

setLoop("espL", true, RunService.Heartbeat, function()
    if tick() - (S.espT or 0) < 0.15 then return end
    S.espT = tick()
    pcall(espUpdate)
end)

setLoop("teamL", true, RunService.Heartbeat, function()
    if tick() - (S.teamT or 0) < 0.5 then return end
    S.teamT = tick()
    pcall(refreshTeams)
end)

addConn(UIS.JumpRequest:Connect(function()
    if S.infJump then
        local h = hum()
        if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end))

addConn(LP.Idled:Connect(function()
    if not S.antiAFK then return end
    pcall(function() VU:CaptureController() VU:ClickButton2(Vector2.new()) end)
end))

addConn(Players.PlayerRemoving:Connect(function(p)
    espRemove(p)
    S.teams[p] = nil
    S.criminals[p] = nil
end))

addConn(Players.PlayerAdded:Connect(function()
    task.delay(0.5, refreshTeams)
end))

addConn(LP.CharacterAdded:Connect(function()
    task.wait(0.5)
    if S.noclip then toggleNoclip(true) end
    local h = hum()
    if h then
        if S.speed ~= 16 then h.WalkSpeed = S.speed end
        if S.jump ~= 50 then h.UseJumpPower = true h.JumpPower = S.jump end
    end
end))

_G.ApexPL_Cleanup = function()
    S.killAura = false
    S.autoArrest = false
    S.autoShoot = false
    S.esp = false
    S.espName = false
    removeAllESP()
    toggleFly(false)
    toggleNoclip(false)
    toggleAntiFling(false)
    for _, c in ipairs(S.conns) do pcall(function() c:Disconnect() end) end
    for _, c in pairs(S.loops) do pcall(function() c:Disconnect() end) end
    table.clear(S.conns)
    table.clear(S.loops)
    local h = hum()
    if h then pcall(function() h.WalkSpeed = 16 h.UseJumpPower = true h.JumpPower = 50 end) end
    pcall(function() if Window and Window.Destroy then Window:Destroy() end end)
    _G.ApexPL_Cleanup = nil
end

log("APEX Prison Life skeleton loaded")
pcall(function()
    Airflow:Notify({
        Title = "APEX PRISON LIFE",
        Content = "Skeleton loaded - " .. LP.Name,
        Type = "success",
        Duration = 4,
    })
end)