if _G.ApexMM2_Cleanup then pcall(_G.ApexMM2_Cleanup) end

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
local CoreGui = game:GetService("CoreGui")
local RS = game:GetService("ReplicatedStorage")
local Stats = game:GetService("Stats")
local VU = game:GetService("VirtualUser")
local TS = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local LP = Players.LocalPlayer

local HOST
do
    local ok, h = pcall(function() if type(gethui) == "function" then return gethui() end end)
    if ok and h then HOST = h else HOST = CoreGui end
    if not HOST then HOST = LP:WaitForChild("PlayerGui", 10) end
end

local Octree
do
    local ok, res = pcall(function()
        return loadstring(game:HttpGet("https://raw.githubusercontent.com/Sleitnick/rbxts-octo-tree/main/src/init.lua", true))()
    end)
    if ok and res then Octree = res end
end

local S = {
    aim = false, aimPart = "Head", aimFov = 200, aimWall = true, aimPred = true,
    aimPredMode = "Ping", aimPredValue = 5,
    aimFovCircle = false, fovStyle = "Glow", fovFill = false, fovFillStrength = 12,
    fovTransparency = 20, fovAnimated = true,
    fovColor = Color3.fromRGB(120, 220, 255),
    fovLockColor = Color3.fromRGB(255, 255, 255),
    fovInstance = nil, fovConn = nil,
    autoShoot = false,
    knifeAim = false, knifeAuto = false, knifeRange = 70, knifeMax = 250, knifePred = true,
    aura = false, auraR = 20, autoKill = false, killAll = false,
    esp = true, espName = false, arrow = false, roleColor = true,
    espCache = {}, arrowBB = nil,
    coin = false, box = false, boxType = "Christmas2026Box",
    farmMode = "Normal", farmRadius = 200, farmSpeed = 35, farmReturn = true,
    coinMagnet = false, coinMagnetRange = 80,
    hitbox = false, hitboxSize = 5, hitboxTrans = 0.7,
    hitboxSaved = {},
    autoDodge = false, dodgeRange = 40, dodgePower = 80,
    antiGrief = false,
    autoWin = false,
    fly = false, flySpd = 100, flyVel = nil, flyGyro = nil,
    noclip = false, noclipConn = nil, noclipSaved = {},
    invis = false, invisHB = nil, invisReal = nil,
    bhop = false, bhopPower = 5, bhopSpd = 0, bhopG = false,
    spin = false, spinTrack = nil, spinAngle = 0, spinMode = "Helicopter",
    aaOn = false, aaPower = 5, aaDir = "Random", savedVel = nil, savedDir = nil,
    antiFling = false, antiCoin = false, god = false,
    xray = false, infJump = false, speed = 16, jump = 50,
    conns = {}, loops = {}, tracked = {},
    hookInstalled = false, namecallInstalled = false,
    lastShot = 0, lastThrow = 0, lastSwing = 0,
    log = {}, roles = {}, myRole = "?", murderer = nil,
    octree = Octree and Octree.new() or nil,
    coinContainer = nil, touchedCoins = {}, posConns = {},
    farmThread = nil,
    mapCache = nil, mapCacheT = 0,
    botActive = false, botThread = nil,
    route = nil, routeMap = nil, routeRecording = false, recSamples = {},
    autoDodgeActive = false, dodgeThread = nil,
    lastDodge = 0,
    roundTimer = 0, lastRoundCheck = 0,
}

local function char() return LP.Character end
local function hrp() local c = char() return c and c:FindFirstChild("HumanoidRootPart") end
local function hum() local c = char() return c and c:FindFirstChildOfClass("Humanoid") end
local function log(m)
    table.insert(S.log, 1, string.format("[%s] %s", os.date("%H:%M:%S"), m))
    if #S.log > 20 then table.remove(S.log) end
    print("[APEX] " .. m)
end
local function addConn(c) table.insert(S.conns, c) return c end
local function setLoop(n, on, ev, fn)
    if on and not S.loops[n] and ev and fn then S.loops[n] = ev:Connect(fn)
    elseif not on and S.loops[n] then S.loops[n]:Disconnect() S.loops[n] = nil end
end
local function getPing()
    local ok, v = pcall(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
    if ok and type(v) == "number" and v == v then return math.clamp(v / 1000, 0, 1) end
    return 0.08
end

local function getMap()
    if S.mapCache and S.mapCache.Parent and (tick() - S.mapCacheT) < 3 then return S.mapCache end
    S.mapCache = nil
    S.mapCacheT = tick()
    for _, v in ipairs(workspace:GetDescendants()) do
        if v.Name == "Spawns" and v.Parent and v.Parent.Name ~= "Lobby" then
            S.mapCache = v.Parent
            return S.mapCache
        end
    end
    local known = { "MilBase", "Hotel3", "Bank2", "BeachResort", "BioLab", "Factory", "Hospital3", "House2", "Mansion2", "Pier", "PoliceStation", "ResearchFacility", "Yacht" }
    for _, m in ipairs(known) do
        local found = workspace:FindFirstChild(m)
        if found then S.mapCache = found return found end
    end
end

local function isInGame(p)
    if not p or not p.Parent or not p.Character then return false end
    local h = p.Character:FindFirstChildOfClass("Humanoid")
    if not h or h.Health <= 0 then return false end
    if p:GetAttribute("Alive") == false then return false end
    return true
end

local RC = {
    Murderer = Color3.fromRGB(255, 50, 50),
    Sheriff = Color3.fromRGB(80, 150, 255),
    Hero = Color3.fromRGB(255, 215, 0),
    Innocent = Color3.fromRGB(80, 255, 80),
    Dead = Color3.fromRGB(120, 120, 120),
}
local function rcol(r) return RC[r] or RC.Innocent end

local KNIFE_NAMES = { "Knife", "MurdererKnife", "TheKnife" }
local GUN_NAMES = { "Gun", "SheriffGun", "Revolver", "GoldGun" }

local function findTool(c, names)
    if not c then return nil end
    for _, t in ipairs(c:GetChildren()) do
        if t:IsA("Tool") then
            local ln = t.Name:lower()
            for _, n in ipairs(names) do
                if ln:find(n:lower(), 1, true) then return t end
            end
        end
    end
    return nil
end

local function getRole(p)
    local bp = p:FindFirstChildOfClass("Backpack")
    local ch = p.Character
    if findTool(bp, KNIFE_NAMES) or findTool(ch, KNIFE_NAMES) then return "Murderer" end
    if findTool(bp, GUN_NAMES) or findTool(ch, GUN_NAMES) then return "Sheriff" end
    return "Innocent"
end

local function updateRoles()
    S.roles = {}
    S.murderer = nil
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then
            local h = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
            if h and h.Health <= 0 then
                S.roles[p] = "Dead"
            else
                local r = getRole(p)
                S.roles[p] = r
                if r == "Murderer" then S.murderer = p end
            end
        end
    end
    S.myRole = getRole(LP)
end

local function getMurderer()
    if S.murderer and S.murderer.Parent then
        local h = S.murderer.Character and S.murderer.Character:FindFirstChildOfClass("Humanoid")
        if h and h.Health > 0 then return S.murderer end
    end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and S.roles[p] == "Murderer" then
            local h = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
            if h and h.Health > 0 then S.murderer = p return p end
        end
    end
end

local function closest(maxD, filterFn)
    local mr = hrp() if not mr then return nil, math.huge end
    local best, bd = nil, maxD or math.huge
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and isInGame(p) then
            if not filterFn or filterFn(p) then
                local r = p.Character:FindFirstChild("HumanoidRootPart")
                if r then
                    local d = (r.Position - mr.Position).Magnitude
                    if d < bd then bd = d best = p end
                end
            end
        end
    end
    return best, bd
end

local function aimPart(p)
    if not p or not p.Character then return nil end
    return p.Character:FindFirstChild(S.aimPart)
        or p.Character:FindFirstChild("Head")
        or p.Character:FindFirstChild("HumanoidRootPart")
end

local function resolveAim()
    if not S.aim then return nil end
    if S.myRole ~= "Sheriff" and S.myRole ~= "Hero" then return nil end
    local c = char() if not c or not c:FindFirstChild("Gun") then return nil end
    local m = getMurderer()
    if not m or not m.Character then return nil end
    local part = aimPart(m) if not part then return nil end
    if S.aimWall then
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = { c, m.Character }
        local head = c:FindFirstChild("Head")
        if head then
            local hit = workspace:Raycast(head.Position, part.Position - head.Position, params)
            if hit and hit.Instance.Transparency < 0.9 then return nil end
        end
    end
    local pos = part.Position
    if S.aimPred then
        local root = m.Character:FindFirstChild("HumanoidRootPart")
        if root then
            local vel = root.AssemblyLinearVelocity
            local factor
            if S.aimPredMode == "Speed" then
                factor = (vel.Magnitude / 100) * (S.aimPredValue / 10)
            else
                factor = (getPing() + 0.05) * (S.aimPredValue / 5)
            end
            pos = pos + vel * factor
        end
    end
    return pos
end

local function installWeaponHook()
    if S.hookInstalled then return true end
    local ok = pcall(function()
        local cs = RS:FindFirstChild("ClientServices")
        local ws = cs and cs:FindFirstChild("WeaponService")
        if not ws then return end
        local mod = require(ws)
        if type(mod) ~= "table" then return end
        local oT, oM = mod.GetTargetPosition, mod.GetMouseTargetCFrame
        if not oT or not oM then return end
        mod.GetTargetPosition = function(self, ...)
            local p = resolveAim()
            if p then return CFrame.new(p) end
            return oT(self, ...)
        end
        mod.GetMouseTargetCFrame = function(self, ...)
            local p = resolveAim()
            if p then return CFrame.new(p) end
            return oM(self, ...)
        end
        S.hookInstalled = true
        log("Silent Aim: WeaponService hook")
    end)
    return ok and S.hookInstalled
end

local function installNamecall()
    if S.namecallInstalled then return true end
    if type(hookmetamethod) ~= "function" then return false end
    local ok = pcall(function()
        local mt = getrawmetatable(game)
        setreadonly(mt, false)
        local old = mt.__namecall
        mt.__namecall = newcclosure(function(self, ...)
            if getnamecallmethod() == "FireServer" and S.aim and self.Name == "Shoot" then
                local p = resolveAim()
                if p and type(setargs) == "function" then
                    local c = char()
                    local head = c and (c:FindFirstChild("Head") or c:FindFirstChild("HumanoidRootPart"))
                    if head then setargs(1, CFrame.new(head.Position, p), CFrame.new(p)) end
                end
            end
            return old(self, ...)
        end)
        setreadonly(mt, true)
        S.namecallInstalled = true
        log("Silent Aim: namecall hook")
    end)
    return ok and S.namecallInstalled
end

local function installAimHook()
    if installWeaponHook() then return true end
    return installNamecall()
end

local function fireGun()
    local c = char() if not c then return false end
    local gun = c:FindFirstChild("Gun") if not gun then return false end
    local shoot = gun:FindFirstChild("Shoot")
    if not shoot or not shoot:IsA("RemoteEvent") then return false end
    local root = hrp() local head = c:FindFirstChild("Head") or root
    if not root or not head then return false end
    local m = getMurderer()
    if not m or not m.Character then return false end
    local p = aimPart(m)
    if not p then return false end
    local pos = p.Position
    if S.aimPred then
        local tr = m.Character:FindFirstChild("HumanoidRootPart")
        if tr then
            local vel = tr.AssemblyLinearVelocity
            local factor = S.aimPredMode == "Speed" and (vel.Magnitude / 100) * (S.aimPredValue / 10) or (getPing() + 0.05) * (S.aimPredValue / 5)
            pos = pos + vel * factor
        end
    end
    pcall(function() shoot:FireServer(CFrame.new(head.Position, pos), CFrame.new(pos)) end)
    return true
end

local FovRenderer = {}
function FovRenderer.render(env, item, radius, color, lockColor, locked, filled, fillStrength, style, animated, delta, opacity)
    local math = env.math
    radius = math.max(2, radius)
    local smoothing = 1 - math.exp(-delta * 16)
    item.radius = item.radius or radius
    item.radius += (radius - item.radius) * smoothing
    radius = item.radius
    local target = locked and 1 or 0
    item.lock += (target - item.lock) * smoothing
    if animated then item.spin = (item.spin + delta * 75) % 360 end
    local currentColor = color:Lerp(lockColor, item.lock * 0.42)
    local diameter = radius * 2
    local coreThickness = 1.6 + item.lock * 0.77
    local gradient = style == "Gradient"
    local glow = style == "Glow" or gradient
    local dashed = style == "Dashed"
    local classic = style == "Classic"
    local white = env.Color3.new(1, 1, 1)
    local black = env.Color3.new(0, 0, 0)
    item.fill.Visible = filled and true or false
    if filled then
        local strength = math.clamp((env.tonumber(fillStrength) or 10) / 100 * (1 + item.lock * 0.35), 0, 0.9)
        local keypoint = env.NumberSequenceKeypoint.new
        item.fill.Size = env.UDim2.fromOffset(diameter, diameter)
        item.fill.BackgroundColor3 = currentColor
        item.fill.BackgroundTransparency = 0
        item.fillGradient.Rotation = 90
        item.fillGradient.Transparency = env.NumberSequence.new({
            keypoint(0, 1 - strength * 0.55), keypoint(0.5, 1 - strength), keypoint(1, 1 - strength * 0.55),
        })
    end
    item.base.Visible = style ~= "Glow"
    item.base.Size = env.UDim2.fromOffset(diameter, diameter)
    item.baseStroke.Color = currentColor
    item.baseStroke.Thickness = classic and 1.5 or 1
    item.baseStroke.Transparency = 1 - opacity * (classic and 1 or (dashed and 0.18 or 0.3))
    item.shade.Visible = not (classic or dashed)
    item.shade.Size = env.UDim2.fromOffset(math.max(2, diameter - coreThickness - 2), math.max(2, diameter - coreThickness - 2))
    item.shadeStroke.Color = black
    item.shadeStroke.Thickness = coreThickness + 2
    item.shadeStroke.Transparency = 1 - opacity * (gradient and 0.14 or 0.26)
    item.core.Visible = not (classic or dashed)
    item.core.Size = env.UDim2.fromOffset(math.max(2, diameter - coreThickness), math.max(2, diameter - coreThickness))
    item.coreStroke.Color = white
    item.coreStroke.Thickness = coreThickness
    item.coreStroke.Transparency = 1 - opacity
    local colorPoint = env.ColorSequenceKeypoint.new
    local middleColor = gradient and env.Color3.new(0.12, 0.55, 1) or currentColor:Lerp(white, 0.55)
    item.coreGradient.Color = env.ColorSequence.new({colorPoint(0, currentColor), colorPoint(0.5, middleColor), colorPoint(1, currentColor)})
    item.coreGradient.Rotation = item.spin
    if gradient then
        local numberPoint = env.NumberSequenceKeypoint.new
        item.coreGradient.Transparency = env.NumberSequence.new({numberPoint(0, 0), numberPoint(0.5, 0.92), numberPoint(1, 0)})
    else
        item.coreGradient.Transparency = env.NumberSequence.new(0)
    end
    for _, layer in ipairs(item.glow) do
        layer.frame.Visible = glow
        if glow then
            local size = math.max(2, diameter + layer.inset * 2)
            layer.frame.Size = env.UDim2.fromOffset(size, size)
            layer.stroke.Color = currentColor
            layer.stroke.Thickness = layer.thickness * (1 + item.lock * 0.42)
            layer.stroke.Transparency = math.clamp(1 - (1 - layer.alpha) * opacity * (gradient and 0.55 or 1) * (1 + item.lock * 0.63), 0, 1)
        end
    end
    local count = dashed and math.clamp(math.floor(2 * math.pi * radius / 16), 12, 72) or 0
    while #item.dashes < count do
        local dash = env.create("Frame", {
            AnchorPoint = env.Vector2.new(0.5, 0.5), BorderSizePixel = 0, ZIndex = 4,
        }, item.holder)
        env.create("UICorner", {CornerRadius = env.UDim.new(1, 0)}, dash)
        table.insert(item.dashes, dash)
    end
    for index, dash in ipairs(item.dashes) do
        dash.Visible = index <= count
        if index <= count then
            local angle = (index - 1) * math.pi * 2 / count + math.rad(item.spin * 0.35)
            dash.Size = env.UDim2.fromOffset(math.max(3, math.pi * radius / count), 2 + item.lock * 0.77)
            dash.Position = env.UDim2.fromOffset(math.cos(angle) * radius, math.sin(angle) * radius)
            dash.Rotation = math.deg(angle) + 90
            dash.BackgroundColor3 = currentColor
            dash.BackgroundTransparency = 1 - opacity * 0.96
        end
    end
end

function FovRenderer._circle(env, parent, zIndex)
    local frame = env.create("Frame", {
        AnchorPoint = env.Vector2.new(0.5, 0.5), Position = env.UDim2.fromScale(0.5, 0.5),
        BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = zIndex,
    }, parent)
    env.create("UICorner", {CornerRadius = env.UDim.new(1, 0)}, frame)
    local stroke = env.create("UIStroke", {
        ApplyStrokeMode = env.Enum.ApplyStrokeMode.Border,
        LineJoinMode = env.Enum.LineJoinMode.Round,
    }, frame)
    return frame, stroke
end

local fovEnv = {
    math = math, Color3 = Color3, UDim2 = UDim2, UDim = UDim,
    Vector2 = Vector2, Instance = Instance,
    NumberSequence = NumberSequence, NumberSequenceKeypoint = NumberSequenceKeypoint,
    ColorSequence = ColorSequence, ColorSequenceKeypoint = ColorSequenceKeypoint,
    tonumber = tonumber, Enum = Enum,
}
local function fovCreate(className, properties, parent)
    local object = Instance.new(className)
    for key, value in pairs(properties) do object[key] = value end
    object.Parent = parent
    return object
end
fovEnv.create = fovCreate

local function fovMake()
    local center = Vector2.new(0.5, 0.5)
    local position = UDim2.fromScale(0.5, 0.5)
    local holder = fovCreate("Frame", {
        AnchorPoint = center, Position = position, Size = UDim2.fromOffset(0, 0),
        BackgroundTransparency = 1, BorderSizePixel = 0,
    }, HOST)
    local fill = fovCreate("Frame", {AnchorPoint = center, Position = position, BorderSizePixel = 0, ZIndex = 1}, holder)
    fovCreate("UICorner", {CornerRadius = UDim.new(1, 0)}, fill)
    local fillGradient = fovCreate("UIGradient", {}, fill)
    local glow = {}
    for _, settings in ipairs({{3, 0.72, 0}, {7, 0.87, 0}, {13, 0.945, 0}, {3, 0.8, -3}, {8, 0.925, -8}}) do
        local frame, stroke = FovRenderer._circle(fovEnv, holder, 2)
        table.insert(glow, {frame = frame, stroke = stroke, thickness = settings[1], alpha = settings[2], inset = settings[3]})
    end
    local shade, shadeStroke = FovRenderer._circle(fovEnv, holder, 3)
    local base, baseStroke = FovRenderer._circle(fovEnv, holder, 3)
    local core, coreStroke = FovRenderer._circle(fovEnv, holder, 4)
    local coreGradient = fovCreate("UIGradient", {}, coreStroke)
    return {holder = holder, fill = fill, fillGradient = fillGradient, glow = glow,
        base = base, baseStroke = baseStroke, shade = shade, shadeStroke = shadeStroke,
        core = core, coreStroke = coreStroke, coreGradient = coreGradient, dashes = {}, spin = 0, lock = 0}
end

local function startFovRenderer()
    if S.fovInstance then return end
    S.fovInstance = fovMake()
    S.fovConn = RunService.RenderStepped:Connect(function(delta)
        if not S.fovInstance or not S.aimFovCircle then return end
        local locked = false
        if S.aim then
            local m = getMurderer()
            if m and m.Character then
                local r = hrp()
                if r and m.Character:FindFirstChild("HumanoidRootPart") then
                    local dist = (m.Character.HumanoidRootPart.Position - r.Position).Magnitude
                    locked = dist < (S.aimFov / 10 * 3)
                end
            end
        end
        FovRenderer.render(fovEnv, S.fovInstance, S.aimFov / 2, S.fovColor, S.fovLockColor, locked, S.fovFill, S.fovFillStrength, S.fovStyle, S.fovAnimated, delta, 1 - S.fovTransparency / 100)
    end)
    addConn(S.fovConn)
end

local function stopFovRenderer()
    if S.fovConn then pcall(function() S.fovConn:Disconnect() end) S.fovConn = nil end
    if S.fovInstance and S.fovInstance.holder then
        pcall(function() S.fovInstance.holder:Destroy() end)
    end
    S.fovInstance = nil
end

local function equipKnife()
    local c = char() if not c then return nil end
    local k = findTool(c, KNIFE_NAMES)
    if k then return k end
    local bp = LP:FindFirstChildOfClass("Backpack")
    k = findTool(bp, KNIFE_NAMES)
    if k and k:IsA("Tool") then
        local h = c:FindFirstChildOfClass("Humanoid")
        if h then pcall(function() h:EquipTool(k) end) end
        return findTool(c, KNIFE_NAMES)
    end
    return nil
end

local function knifeThrow(pos)
    local k = equipKnife() if not k then return false end
    local handle = k:FindFirstChild("Handle")
    local ev = k:FindFirstChild("Events")
    local rem = ev and ev:FindFirstChild("KnifeThrown")
    if not handle or not rem then return false end
    pcall(function() rem:FireServer(handle.CFrame, CFrame.new(pos)) end)
    return true
end

local function findKnifeTarget()
    local c = char() local r = hrp() if not c or not r then return nil end
    local k = findTool(c, KNIFE_NAMES)
    local handle = k and k:FindFirstChild("Handle")
    local origin = handle and handle.Position or r.Position
    local best, bs, bp, bd
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and isInGame(p) then
            local tr = p.Character:FindFirstChild("HumanoidRootPart")
            local h = p.Character:FindFirstChildOfClass("Humanoid")
            if tr and h and h.Health > 0 then
                local d = (tr.Position - origin).Magnitude
                if d <= S.knifeMax and d > 2 then
                    local s = -d
                    if S.roles[p] == "Sheriff" or S.roles[p] == "Hero" then s = s + 50 end
                    if not bs or s > bs then
                        local pos = tr.Position
                        if S.knifePred then pos = pos + tr.AssemblyLinearVelocity * (d / 96 + getPing() * 0.5) end
                        best, bs, bp, bd = p, s, pos, d
                    end
                end
            end
        end
    end
    if best then return best, bp, bd end
end

local function aimAt(pos)
    local cam = workspace.CurrentCamera
    if not cam or not pos then return end
    cam.CFrame = CFrame.lookAt(cam.CFrame.Position, pos)
end

local function hitKnife(t)
    local k = equipKnife() if not k then return end
    local handle = k:FindFirstChild("Handle") or k:FindFirstChildWhichIsA("BasePart")
    if not handle or not firetouchinterest then return end
    local tc = t.Character if not tc then return end
    for _, n in ipairs({ "HumanoidRootPart", "UpperTorso", "LowerTorso", "Torso", "Head" }) do
        local part = tc:FindFirstChild(n)
        if part then
            pcall(function()
                firetouchinterest(handle, part, 0)
                firetouchinterest(handle, part, 1)
                firetouchinterest(part, handle, 0)
                firetouchinterest(part, handle, 1)
            end)
        end
    end
    pcall(function() k:Activate() end)
end

local function espRemove(p)
    local e = S.espCache[p]
    if e then
        for _, o in ipairs(e) do pcall(function() if o and o.Parent then o:Destroy() end end) end
        S.espCache[p] = nil
    end
end

local function removeAllEsp()
    for p in pairs(S.espCache) do espRemove(p) end
end

local function espAdd(p)
    if p == LP then return end
    espRemove(p)
    if not isInGame(p) then return end
    local c = p.Character if not c then return end
    local head = c:FindFirstChild("Head")
    local root = c:FindFirstChild("HumanoidRootPart")
    if not head or not root then return end
    local role = S.roles[p] or "Innocent"
    local col = S.roleColor and rcol(role) or Color3.fromRGB(255, 80, 80)
    local items = {}

    if S.esp then
        local hl = Instance.new("Highlight")
        hl.FillColor = col
        hl.OutlineColor = col
        hl.FillTransparency = 0.5
        hl.OutlineTransparency = 0
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.Adornee = c
        hl.Parent = HOST
        table.insert(items, hl)
        items.hl = hl
    end

    if S.espName then
        local bb = Instance.new("BillboardGui")
        bb.Size = UDim2.new(0, 150, 0, 20)
        bb.StudsOffset = Vector3.new(0, 3, 0)
        bb.AlwaysOnTop = true
        bb.Adornee = head
        bb.Parent = HOST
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
    for p, e in pairs(S.espCache) do
        if not isInGame(p) then
            espRemove(p)
        else
            local c = p.Character
            local root = c and c:FindFirstChild("HumanoidRootPart")
            local role = S.roles[p] or "Innocent"
            local col = S.roleColor and rcol(role) or Color3.fromRGB(255, 80, 80)
            if e.hl then e.hl.FillColor, e.hl.OutlineColor = col, col end
            if e.nl and root then
                local mr = hrp()
                local d = mr and math.floor((root.Position - mr.Position).Magnitude) or 0
                e.nl.Text = p.Name .. " | " .. role .. " | " .. d .. "m"
                e.nl.TextColor3 = col
            end
        end
    end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and not S.espCache[p] and isInGame(p) then
            if S.esp or S.espName then espAdd(p) end
        end
    end
end

local function arrowUpdate()
    if not S.arrow then
        if S.arrowBB then pcall(function() S.arrowBB:Destroy() end) S.arrowBB = nil end
        return
    end
    local m = getMurderer()
    if not m or not m.Character then
        if S.arrowBB then S.arrowBB.Enabled = false end
        return
    end
    local head = m.Character:FindFirstChild("Head")
    if not head then return end
    if not S.arrowBB or not S.arrowBB.Parent then
        local bb = Instance.new("BillboardGui")
        bb.Size = UDim2.new(0, 60, 0, 60)
        bb.StudsOffset = Vector3.new(0, 6, 0)
        bb.AlwaysOnTop = true
        bb.Parent = HOST
        local l = Instance.new("TextLabel")
        l.Size = UDim2.new(1, 0, 1, 0)
        l.BackgroundTransparency = 1
        l.Text = "v"
        l.TextColor3 = Color3.fromRGB(255, 50, 50)
        l.Font = Enum.Font.GothamBold
        l.TextSize = 40
        l.TextStrokeTransparency = 0.3
        l.Parent = bb
        S.arrowBB = bb
    end
    S.arrowBB.Adornee = head
    S.arrowBB.Enabled = true
end

local function isCoinTouched(coin) return S.touchedCoins[coin] end
local function markCoinAsTouched(coin)
    S.touchedCoins[coin] = true
    if S.octree then
        local node = S.octree:FindFirstNode(coin)
        if node then S.octree:RemoveNode(node) end
    end
end

local function setupTouchTracking(coin)
    local ti = coin:FindFirstChildWhichIsA("TouchTransmitter")
    if ti then
        local conn
        conn = ti.AncestryChanged:Connect(function(_, parent)
            if parent == nil then
                markCoinAsTouched(coin)
                if conn then conn:Disconnect() end
            end
        end)
        S.posConns[coin] = conn
    end
end

local function setupPositionTracking(coin, lastY)
    local conn
    conn = coin:GetPropertyChangedSignal("Position"):Connect(function()
        local curY = coin.Position.Y
        if lastY and lastY ~= curY then
            markCoinAsTouched(coin)
            if conn then conn:Disconnect() end
            pcall(function() coin:Destroy() end)
        end
    end)
    S.posConns[coin] = conn
end

local function populateOctree()
    if not S.octree then return end
    S.octree:ClearAllNodes()
    if not S.coinContainer then return end
    for _, d in ipairs(S.coinContainer:GetDescendants()) do
        if d:IsA("TouchTransmitter") then
            local parentCoin = d.Parent
            if not isCoinTouched(parentCoin) then
                S.octree:CreateNode(parentCoin.Position, parentCoin)
                setupTouchTracking(parentCoin)
            end
            setupPositionTracking(parentCoin, parentCoin.Position.Y)
        end
    end
end

local function moveToPositionSlowly(targetPos, duration)
    local c = char() if not c then return end
    local startPos = c.PrimaryPart and c.PrimaryPart.Position
    if not startPos then return end
    local startTime = tick()
    while true do
        local elapsed = tick() - startTime
        local alpha = math.min(elapsed / math.max(duration, 0.01), 1)
        c:PivotTo(CFrame.new(startPos:Lerp(targetPos, alpha)))
        if alpha >= 1 then task.wait(0.15) break end
        task.wait()
    end
end

local function stopFarm()
    S.coin = false
    if S.farmThread then
        pcall(function() task.cancel(S.farmThread) end)
        S.farmThread = nil
    end
    for _, conn in pairs(S.posConns) do pcall(function() conn:Disconnect() end) end
    table.clear(S.posConns)
    table.clear(S.touchedCoins)
    if S.octree then pcall(function() S.octree:ClearAllNodes() end) end
end

local function startFarm()
    if S.farmThread then return end
    if not S.octree then log("Farm: Octree not loaded") return end
    local map = getMap()
    if not map then log("Farm: map not found") return end
    S.coinContainer = map:FindFirstChild("CoinContainer")
    if not S.coinContainer then log("Farm: CoinContainer missing") return end
    S.farmThread = task.spawn(function()
        if S.farmMode == "Uninterrupted" then
            local h = hum()
            if h then pcall(function() h:ChangeState(Enum.HumanoidStateType.Dead) end) end
            LP.CharacterAdded:Wait()
            task.wait(1)
            if not S.coin then S.farmThread = nil return end
            local m = getMurderer()
            if m and m.Character and char() then char():PivotTo(m.Character:GetPivot()) end
        elseif S.farmMode == "Murderer Only" then
            if S.myRole ~= "Murderer" then log("Farm: not murderer") S.farmThread = nil S.coin = false return end
        else
            local m = getMurderer()
            if S.myRole == "Innocent" and m and m.Character and char() then
                char():PivotTo(m.Character:GetPivot())
            end
        end
        if not S.coin then S.farmThread = nil return end
        local waypoint = char() and char():GetPivot()
        populateOctree()
        while S.coin do
            local c = char()
            if not c or not c.PrimaryPart then task.wait(0.5) continue end
            if not S.octree then break end
            local nearest = S.octree:GetNearest(c.PrimaryPart.Position, S.farmRadius, 1)[1]
            if nearest then
                local coin = nearest.Object
                if coin and not isCoinTouched(coin) then
                    local dist = (c.PrimaryPart.Position - coin.Position).Magnitude
                    moveToPositionSlowly(coin.Position, dist / S.farmSpeed)
                    markCoinAsTouched(coin)
                    task.wait(0.2)
                else task.wait(0.5) end
            else task.wait(1) end
        end
        if S.farmReturn and waypoint and char() then pcall(function() char():PivotTo(waypoint) end) end
        S.farmThread = nil
    end)
end

local function instantGrab()
    local r = hrp() if not r then return end
    local count = 0
    for _, map in ipairs(workspace:GetChildren()) do
        local cc = map:FindFirstChild("CoinContainer")
        if cc then
            for _, coin in ipairs(cc:GetChildren()) do
                if coin:IsA("BasePart") then
                    pcall(function() coin.CFrame = r.CFrame end)
                    count = count + 1
                end
            end
        end
    end
    log("Grabbed " .. count .. " coins")
end

local function coinMagnetStep()
    if not S.coinMagnet then return end
    local r = hrp() if not r then return end
    for _, map in ipairs(workspace:GetChildren()) do
        local cc = map:FindFirstChild("CoinContainer")
        if cc then
            for _, coin in ipairs(cc:GetChildren()) do
                if coin:IsA("BasePart") then
                    local d = (coin.Position - r.Position).Magnitude
                    if d <= S.coinMagnetRange then
                        pcall(function() coin.CFrame = r.CFrame end)
                    end
                end
            end
        end
    end
end

local function applyHitbox()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character then
            local root = p.Character:FindFirstChild("HumanoidRootPart")
            if root and root:IsA("BasePart") then
                if S.hitbox then
                    if not S.hitboxSaved[root] then
                        S.hitboxSaved[root] = { size = root.Size, trans = root.Transparency, collide = root.CanCollide }
                    end
                    root.Size = Vector3.new(S.hitboxSize, S.hitboxSize, S.hitboxSize)
                    root.Transparency = S.hitboxTrans
                    root.CanCollide = false
                else
                    local saved = S.hitboxSaved[root]
                    if saved then
                        root.Size = saved.size
                        root.Transparency = saved.trans
                        root.CanCollide = saved.collide
                    end
                end
            end
        end
    end
    if not S.hitbox then
        for root, saved in pairs(S.hitboxSaved) do
            if root and root.Parent then
                pcall(function()
                    root.Size = saved.size
                    root.Transparency = saved.trans
                    root.CanCollide = saved.collide
                end)
            end
        end
        table.clear(S.hitboxSaved)
    end
end

local function autoDodgeStep()
    if not S.autoDodge then return end
    local m = getMurderer()
    if not m or not m.Character then return end
    local mr = hrp() if not mr then return end
    local mRoot = m.Character:FindFirstChild("HumanoidRootPart")
    if not mRoot then return end
    local dist = (mRoot.Position - mr.Position).Magnitude
    if dist <= S.dodgeRange and os.clock() - S.lastDodge > 0.5 then
        S.lastDodge = os.clock()
        local dir = (mr.Position - mRoot.Position)
        if dir.Magnitude < 0.1 then dir = Vector3.new(math.random(-1, 1), 0, math.random(-1, 1)) end
        dir = dir.Unit
        local target = mr.Position + dir * S.dodgePower
        local c = char()
        if c then
            c:PivotTo(CFrame.new(target))
            pcall(function() mr.AssemblyLinearVelocity = dir * 50 end)
        end
    end
end

local function antiGriefStep()
    if not S.antiGrief then return end
    local m = getMurderer()
    if not m or not m.Character then return end
    local mRoot = m.Character:FindFirstChild("HumanoidRootPart")
    local mr = hrp()
    if not mRoot or not mr then return end
    local dist = (mRoot.Position - mr.Position).Magnitude
    if dist < 15 then
        local c = char()
        if c then
            local dir = (mr.Position - mRoot.Position)
            if dir.Magnitude < 0.1 then dir = Vector3.new(1, 0, 0) end
            c:PivotTo(CFrame.new(mr.Position + dir.Unit * 60))
        end
    end
end

local function autoWinStep()
    if not S.autoWin then return end
    if S.myRole == "Murderer" then
        local target, d = closest(100)
        if target and d < 15 then hitKnife(target) end
    elseif S.myRole == "Sheriff" then
        local m = getMurderer()
        if m and m.Character then
            local c = char()
            if c and c:FindFirstChild("Gun") then fireGun() end
        end
    end
end

local function recordRouteStep()
    if not S.routeRecording then return end
    local r = hrp() if not r then return end
    local pos = r.Position
    local last = S.recSamples[#S.recSamples]
    if not last or (pos - Vector3.new(last.x, last.y, last.z)).Magnitude > 2 then
        table.insert(S.recSamples, { x = pos.X, y = pos.Y, z = pos.Z })
        if #S.recSamples > 500 then
            local mapName = getMap() and getMap().Name or "unknown"
            local ok = pcall(function()
                writefile("mm2_route_" .. mapName .. ".json", HttpService:JSONEncode(S.recSamples))
            end)
            if ok then log("Route saved: " .. mapName .. " (" .. #S.recSamples .. " samples)") end
            S.recSamples = {}
        end
    end
end

local function playRouteStep()
    if not S.route or not S.route[1] then return end
    local r = hrp() if not r then return end
    local bestIdx, bestD = 1, math.huge
    for i, sample in ipairs(S.route) do
        local d = (Vector3.new(sample.x, sample.y, sample.z) - r.Position).Magnitude
        if d < bestD then bestD = d bestIdx = i end
    end
    local nextIdx = bestIdx + 1
    if nextIdx > #S.route then nextIdx = 1 end
    local target = Vector3.new(S.route[nextIdx].x, S.route[nextIdx].y, S.route[nextIdx].z)
    local c = char()
    if c then c:PivotTo(CFrame.new(target)) end
end

local function loadRoute()
    local map = getMap()
    if not map then return end
    local mapName = map.Name
    if not isfile then return end
    local f = "mm2_route_" .. mapName .. ".json"
    if isfile(f) then
        local ok, data = pcall(function() return HttpService:JSONDecode(readfile(f)) end)
        if ok and type(data) == "table" and #data > 2 then
            S.route = data
            log("Route loaded: " .. mapName .. " (" .. #data .. " samples)")
        end
    end
end

local function clearRoute()
    local map = getMap()
    if not map then return end
    local f = "mm2_route_" .. map.Name .. ".json"
    if isfile and isfile(f) then pcall(function() delfile(f) end) end
    S.route = nil
    log("Route cleared")
end

local function startBot()
    if S.botActive then return end
    S.botActive = true
    loadRoute()
    S.botThread = task.spawn(function()
        while S.botActive do
            local role = S.myRole
            if role == "Murderer" then
                local target, d = closest(100)
                if target and d < 15 then
                    hitKnife(target)
                end
            elseif role == "Sheriff" then
                local m = getMurderer()
                if m and m.Character then
                    local c = char()
                    if c and not c:FindFirstChild("Gun") then
                        local bp = LP:FindFirstChildOfClass("Backpack")
                        local g = bp and bp:FindFirstChild("Gun")
                        if g then
                            local h = c:FindFirstChildOfClass("Humanoid")
                            if h then pcall(function() h:EquipTool(g) end) end
                        end
                    end
                    if c and c:FindFirstChild("Gun") then
                        if os.clock() - S.lastShot > 0.2 then
                            S.lastShot = os.clock()
                            fireGun()
                        end
                    end
                end
            else
                if S.route then
                    playRouteStep()
                else
                    local m = getMurderer()
                    if m and m.Character and char() then
                        local mr = hrp()
                        local mRoot = m.Character:FindFirstChild("HumanoidRootPart")
                        if mr and mRoot and (mRoot.Position - mr.Position).Magnitude < 60 then
                            autoDodgeStep()
                        end
                    end
                end
            end
            task.wait(0.15)
        end
    end)
end

local function stopBot()
    S.botActive = false
    if S.botThread then
        pcall(function() task.cancel(S.botThread) end)
        S.botThread = nil
    end
end

local function boxOpen()
    local rem = RS:FindFirstChild("Remotes")
    local shop = rem and rem:FindFirstChild("Shop")
    local open = shop and shop:FindFirstChild("OpenCrate")
    if not open then return end
    pcall(function() open:InvokeServer(S.boxType, "MysteryBox", "SnowTokens2026") end)
end

local function bringGun()
    local r = hrp() if not r then return end
    local gun = workspace:FindFirstChild("GunDrop")
    if gun and gun:IsA("BasePart") then
        gun.CFrame = r.CFrame
        log("Gun brought")
    else
        log("No GunDrop")
    end
end

local function destroyFly()
    if S.flyVel then pcall(function() S.flyVel:Destroy() end) S.flyVel = nil end
    if S.flyGyro then pcall(function() S.flyGyro:Destroy() end) S.flyGyro = nil end
end

local function toggleFly(on)
    S.fly = on
    if not on then
        setLoop("fly", false) destroyFly()
        local h = hum() if h then pcall(function() h.PlatformStand = false end) end
        return
    end
    if not hrp() then S.fly = false return end
    setLoop("fly", true, RunService.Heartbeat, function(dt)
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
        S.flyVel.Velocity = dir * S.flySpd + Vector3.new(0, v * S.flySpd, 0)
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

local function toggleInvis(on)
    S.invis = on
    if S.invisHB then pcall(function() S.invisHB:Disconnect() end) S.invisHB = nil end
    if on then
        S.invisHB = RunService.Heartbeat:Connect(function()
            if not S.invis then return end
            local r = hrp() if not r then return end
            S.invisReal = r.CFrame
            pcall(function() r.CFrame = S.invisReal * CFrame.new(0, -200000, 0) end)
        end)
        addConn(S.invisHB)
        pcall(function()
            RunService:BindToRenderStep("APEX_Invis", Enum.RenderPriority.Camera.Value - 1, function()
                if S.invis and S.invisReal then
                    local r = hrp()
                    if r then pcall(function() r.CFrame = S.invisReal end) end
                end
            end)
        end)
    else
        pcall(function() RunService:UnbindFromRenderStep("APEX_Invis") end)
        local r = hrp()
        if r and S.invisReal then pcall(function() r.CFrame = S.invisReal end) end
        S.invisReal = nil
    end
end

local function bombJump()
    local c = char() local r = hrp() local h = hum()
    if not c or not r or not h then return end
    local bp = LP:FindFirstChildOfClass("Backpack")
    local b = c:FindFirstChild("FakeBomb")
        or (bp and ((bp:FindFirstChild("Toys") and bp.Toys:FindFirstChild("FakeBomb")) or bp:FindFirstChild("FakeBomb")))
    if not b then return end
    pcall(function() b.Parent = c end)
    task.wait(0.1)
    b = c:FindFirstChild("FakeBomb") or b
    local rem = b:FindFirstChild("Remote")
    if rem then pcall(function() rem:FireServer(CFrame.new(r.Position - Vector3.new(0, 2.5, 0)), 50) end) end
    task.wait(0.15)
    local jp = math.max(h.JumpPower or 50, 50)
    r.AssemblyLinearVelocity = Vector3.new(r.AssemblyLinearVelocity.X, jp * 1.5, r.AssemblyLinearVelocity.Z)
    pcall(function() h:ChangeState(Enum.HumanoidStateType.Jumping) end)
end

local SPIN_IDS = { Helicopter = 10714347453, Twirl = 10714293450, Robot = 10714392151 }

local function toggleSpin(on)
    S.spin = on
    if not on then
        if S.spinTrack then pcall(function() S.spinTrack:Stop(0.2) end) S.spinTrack = nil end
        local h = hum() if h then pcall(function() h.AutoRotate = true end) end
        return
    end
    S.spinAngle = 0
    setLoop("spin", true, RunService.Heartbeat, function(dt)
        if not S.spin then return end
        local c = char() local r = hrp() local h = hum()
        if not c or not r or not h or h.Health <= 0 then return end
        h.AutoRotate = false
        S.spinAngle = S.spinAngle + dt * 2.5
        pcall(function() r.CFrame = CFrame.new(r.Position) * CFrame.Angles(0, S.spinAngle, 0) end)
        if not S.spinTrack then
            local id = SPIN_IDS[S.spinMode] or 10714347453
            local anim = Instance.new("Animation")
            anim.AnimationId = "rbxassetid://" .. id
            local a = h:FindFirstChildOfClass("Animator") or h
            local tr = a:LoadAnimation(anim)
            tr.Priority, tr.Looped = Enum.AnimationPriority.Action4, true
            tr:Play(0.2)
            S.spinTrack = tr
        end
    end)
end

local function toggleBhop(on)
    S.bhop = on
    if on then
        setLoop("bhop", true, RunService.Heartbeat, function(dt)
            if not S.bhop then return end
            local h = hum() local r = hrp()
            if not h or not r or h.Health <= 0 then return end
            local g = h.FloorMaterial ~= Enum.Material.Air
            if not g and S.bhopG and r.AssemblyLinearVelocity.Y > 0 and h.MoveDirection.Magnitude > 0.1 then
                S.bhopSpd = math.max(S.bhopSpd, h.WalkSpeed + 2 + S.bhopPower)
            elseif g then
                S.bhopSpd = math.max(S.bhopSpd - 100 * dt, 0)
                if h.MoveDirection.Magnitude < 0.1 then S.bhopSpd = 0 end
            end
            S.bhopG = g
            if S.bhopSpd > 0 and h.MoveDirection.Magnitude > 0.1 then
                local dir = Vector3.new(h.MoveDirection.X, 0, h.MoveDirection.Z).Unit
                r.AssemblyLinearVelocity = Vector3.new(dir.X * S.bhopSpd, r.AssemblyLinearVelocity.Y, dir.Z * S.bhopSpd)
            end
        end)
    else setLoop("bhop", false) S.bhopSpd = 0 end
end

local function aaStep()
    if not S.aaOn then return end
    local c = char() local r = hrp() local h = hum()
    if not c or not r or not h or h.Health <= 0 then return end
    if c:FindFirstChild("Knife") or c:FindFirstChild("Gun") then
        if S.savedVel then pcall(function() r.AssemblyLinearVelocity = S.savedVel end) S.savedVel = nil end
        if S.savedDir then pcall(function() h:Move(S.savedDir, false) end) S.savedDir = nil end
        return
    end
    if not S.savedVel then S.savedVel = r.AssemblyLinearVelocity end
    if not S.savedDir then S.savedDir = h.MoveDirection end
    local f = 32767 * math.clamp(S.aaPower, 1, 10) / 10
    local v
    if S.aaDir == "Sky" then
        v = Vector3.new(math.random() * f * 0.15, f, math.random() * f * 0.15)
    elseif S.aaDir == "Underground" then
        v = Vector3.new(math.random() * f * 0.15, -f, math.random() * f * 0.15)
    elseif S.aaDir == "Spin" then
        local a = os.clock() * 2
        v = Vector3.new(math.cos(a) * f, math.random() * f * 0.35, math.sin(a) * f)
    else
        v = Vector3.new(
            (math.random() < 0.5 and -1 or 1) * f,
            math.random() * 2 * f - f,
            (math.random() < 0.5 and -1 or 1) * f
        )
    end
    pcall(function() r.AssemblyLinearVelocity = v end)
    local a = math.random() * 2 * math.pi
    pcall(function() h:Move(Vector3.new(math.cos(a), 0, math.sin(a)), false) end)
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
    else setLoop("antiFling", false) end
end

local function toggleAntiCoin(on)
    S.antiCoin = on
    if not on then
        for _, map in ipairs(workspace:GetChildren()) do
            local cc = map:FindFirstChild("CoinContainer")
            if cc then
                for _, p in ipairs(cc:GetChildren()) do
                    if p:IsA("BasePart") then pcall(function() p.CanTouch = true end) end
                end
            end
        end
        return
    end
    setLoop("antiCoin", true, RunService.Heartbeat, function()
        if not S.antiCoin then return end
        if os.clock() - (S.antiCoinT or 0) < 0.5 then return end
        S.antiCoinT = os.clock()
        for _, map in ipairs(workspace:GetChildren()) do
            local cc = map:FindFirstChild("CoinContainer")
            if cc then
                for _, p in ipairs(cc:GetChildren()) do
                    if p:IsA("BasePart") and p.CanTouch then pcall(function() p.CanTouch = false end) end
                end
            end
        end
    end)
end

local function toggleGod(on)
    S.god = on
    if on then
        setLoop("god", true, RunService.Heartbeat, function()
            if not S.god then return end
            local h = hum()
            if h and h.Health < h.MaxHealth then pcall(function() h.Health = h.MaxHealth end) end
        end)
    else setLoop("god", false) end
end

local function toggleXray(on)
    S.xray = on
    if on then
        setLoop("xray", true, RunService.Heartbeat, function()
            if not S.xray then return end
            for _, d in ipairs(workspace:GetDescendants()) do
                if d:IsA("BasePart") and not d.Parent:FindFirstChildOfClass("Humanoid") then
                    if d.LocalTransparencyModifier < 0.75 then
                        d.LocalTransparencyModifier = 0.75
                    end
                end
            end
        end)
    else
        setLoop("xray", false)
        for _, d in ipairs(workspace:GetDescendants()) do
            if d:IsA("BasePart") then
                d.LocalTransparencyModifier = 0
            end
        end
    end
end

local Window = Airflow:CreateWindow({
    Name = "APEX MM2",
    LoadingSubtitle = LP.Name,
    ToggleKey = Enum.KeyCode.RightShift,
    Icon = "knife",
    Size = UDim2.fromOffset(860, 640),
})

local SheriffTab = Window:CreateTab({ Name = "Sheriff", Icon = "shield" })
local MurderTab = Window:CreateTab({ Name = "Murderer", Icon = "sword" })
local ESPTab = Window:CreateTab({ Name = "ESP", Icon = "eye" })
local FarmTab = Window:CreateTab({ Name = "Farm", Icon = "coins" })
local MoveTab = Window:CreateTab({ Name = "Move", Icon = "move" })
local AATab = Window:CreateTab({ Name = "Anti-Aim", Icon = "shield" })
local MiscTab = Window:CreateTab({ Name = "Misc", Icon = "settings" })
local BotTab = Window:CreateTab({ Name = "Bot", Icon = "cpu" })

local ABox = SheriffTab:CreateGroupbox({ Name = "Silent Aim", Side = "Left" })
local FovBox = SheriffTab:CreateGroupbox({ Name = "FOV Circle", Side = "Right" })
local SBox = SheriffTab:CreateGroupbox({ Name = "Auto Shoot", Side = "Left" })

ABox:CreateToggle({
    Name = "Silent Aim", Flag = "sa", CurrentValue = S.aim,
    Callback = function(v)
        S.aim = v
        if v and not installAimHook() then log("Silent Aim: no hooks available") end
    end,
})
ABox:CreateDropdown({
    Name = "Aim Part",
    Options = { "Head", "Torso", "HumanoidRootPart" },
    Default = "Head",
    Callback = function(v) S.aimPart = v end,
})
ABox:CreateSlider({
    Name = "FOV (Aim Radius)", Min = 50, Max = 800, Default = S.aimFov,
    Callback = function(v) S.aimFov = v end,
})
ABox:CreateToggle({
    Name = "Wall Check", Flag = "wc", CurrentValue = S.aimWall,
    Callback = function(v) S.aimWall = v end,
})
ABox:CreateToggle({
    Name = "Prediction", Flag = "pr", CurrentValue = S.aimPred,
    Callback = function(v) S.aimPred = v end,
})
ABox:CreateDropdown({
    Name = "Pred Mode",
    Options = { "Ping", "Speed" },
    Default = "Ping",
    Callback = function(v) S.aimPredMode = v end,
})
ABox:CreateSlider({
    Name = "Pred Value", Min = 1, Max = 10, Default = S.aimPredValue,
    Callback = function(v) S.aimPredValue = v end,
})

FovBox:CreateToggle({
    Name = "Show FOV Circle", Flag = "fc", CurrentValue = S.aimFovCircle,
    Callback = function(v)
        S.aimFovCircle = v
        if v then startFovRenderer() else stopFovRenderer() end
    end,
})
FovBox:CreateDropdown({
    Name = "Style",
    Options = { "Glow", "Gradient", "Classic", "Dashed" },
    Default = "Glow",
    Callback = function(v) S.fovStyle = v end,
})
FovBox:CreateSlider({
    Name = "Transparency", Min = 0, Max = 100, Default = S.fovTransparency,
    Callback = function(v) S.fovTransparency = v end,
})
FovBox:CreateToggle({
    Name = "Fill", Flag = "ff", CurrentValue = S.fovFill,
    Callback = function(v) S.fovFill = v end,
})
FovBox:CreateSlider({
    Name = "Fill Strength", Min = 0, Max = 100, Default = S.fovFillStrength,
    Callback = function(v) S.fovFillStrength = v end,
})
FovBox:CreateToggle({
    Name = "Animated", Flag = "fa", CurrentValue = S.fovAnimated,
    Callback = function(v) S.fovAnimated = v end,
})

SBox:CreateToggle({
    Name = "Auto Shoot", Flag = "as", CurrentValue = S.autoShoot,
    Callback = function(v)
        S.autoShoot = v
        if v then
            setLoop("autoShoot", true, RunService.Heartbeat, function()
                if not S.autoShoot then return end
                if S.myRole ~= "Sheriff" and S.myRole ~= "Hero" then return end
                local m = getMurderer() if not m or not m.Character then return end
                local c = char() if not c then return end
                if not c:FindFirstChild("Gun") then
                    local bp = LP:FindFirstChildOfClass("Backpack")
                    local g = bp and bp:FindFirstChild("Gun")
                    if g then
                        local h = c:FindFirstChildOfClass("Humanoid")
                        if h then pcall(function() h:EquipTool(g) end) end
                    end
                    return
                end
                if os.clock() - S.lastShot < 0.15 then return end
                S.lastShot = os.clock()
                fireGun()
            end)
        else setLoop("autoShoot", false) end
    end,
})

local KBox = MurderTab:CreateGroupbox({ Name = "Kill", Side = "Left" })
local NBox = MurderTab:CreateGroupbox({ Name = "Knife", Side = "Right" })

KBox:CreateToggle({
    Name = "Kill Aura", Flag = "ka", CurrentValue = S.aura,
    Callback = function(v)
        S.aura = v
        if v then
            setLoop("aura", true, RunService.Heartbeat, function()
                if not S.aura or S.myRole ~= "Murderer" then return end
                if os.clock() - S.lastSwing < 0.15 then return end
                local mr = hrp() if not mr then return end
                for _, p in ipairs(Players:GetPlayers()) do
                    if p ~= LP and isInGame(p) then
                        local r = p.Character:FindFirstChild("HumanoidRootPart")
                        if r and (r.Position - mr.Position).Magnitude <= S.auraR then
                            S.lastSwing = os.clock()
                            hitKnife(p)
                            break
                        end
                    end
                end
            end)
        else setLoop("aura", false) end
    end,
})
KBox:CreateSlider({
    Name = "Aura Range", Min = 5, Max = 100, Default = S.auraR,
    Callback = function(v) S.auraR = v end,
})
KBox:CreateToggle({
    Name = "Auto Kill", Flag = "ak", CurrentValue = S.autoKill,
    Callback = function(v)
        S.autoKill = v
        if v then
            setLoop("autoKill", true, RunService.Heartbeat, function()
                if not S.autoKill or S.myRole ~= "Murderer" then return end
                if os.clock() - S.lastSwing < 0.2 then return end
                local t, d = closest(20)
                if not t or d > 20 then return end
                S.lastSwing = os.clock()
                hitKnife(t)
            end)
        else setLoop("autoKill", false) end
    end,
})
KBox:CreateToggle({
    Name = "Kill All", Flag = "kall", CurrentValue = S.killAll,
    Callback = function(v)
        S.killAll = v
        if v then
            setLoop("killAll", true, RunService.Heartbeat, function()
                if not S.killAll or S.myRole ~= "Murderer" then return end
                if os.clock() - S.lastSwing < 0.1 then return end
                for _, p in ipairs(Players:GetPlayers()) do
                    if p ~= LP and isInGame(p) then
                        S.lastSwing = os.clock()
                        hitKnife(p)
                        break
                    end
                end
            end)
        else setLoop("killAll", false) end
    end,
})

NBox:CreateToggle({
    Name = "Knife Aim", Flag = "nai", CurrentValue = S.knifeAim,
    Callback = function(v)
        S.knifeAim = v
        if v then
            setLoop("knifeAim", true, RunService.Heartbeat, function()
                if not S.knifeAim or S.myRole ~= "Murderer" then return end
                local t, pos = findKnifeTarget()
                if not t or not pos then return end
                aimAt(pos)
            end)
        else setLoop("knifeAim", false) end
    end,
})
NBox:CreateToggle({
    Name = "Auto Throw", Flag = "nat", CurrentValue = S.knifeAuto,
    Callback = function(v)
        S.knifeAuto = v
        if v then
            setLoop("knifeAuto", true, RunService.Heartbeat, function()
                if not S.knifeAuto or S.myRole ~= "Murderer" then return end
                local k = equipKnife()
                local ts = k and tonumber(k:GetAttribute("ThrowSpeed")) or 0.7
                local cd = math.max(1.45, ts * 2 + 0.08)
                if os.clock() - S.lastThrow < cd then return end
                local t, pos, d = findKnifeTarget()
                if not t or not pos or d > S.knifeRange then return end
                S.lastThrow = os.clock()
                if knifeThrow(pos) then log("Throw at " .. t.Name) end
            end)
        else setLoop("knifeAuto", false) end
    end,
})
NBox:CreateSlider({
    Name = "Auto Range", Min = 20, Max = 200, Default = S.knifeRange,
    Callback = function(v) S.knifeRange = v end,
})
NBox:CreateSlider({
    Name = "Max Distance", Min = 30, Max = 400, Default = S.knifeMax,
    Callback = function(v) S.knifeMax = v end,
})
NBox:CreateToggle({
    Name = "Predict", Flag = "np", CurrentValue = S.knifePred,
    Callback = function(v) S.knifePred = v end,
})
NBox:CreateButton({
    Name = "Throw Now",
    Callback = function()
        local t, pos = findKnifeTarget()
        if not t or not pos then log("Throw: no target") return end
        if knifeThrow(pos) then log("Throw at " .. t.Name) end
    end,
})

local EBox = ESPTab:CreateGroupbox({ Name = "Player ESP", Side = "Left" })
local CBox = ESPTab:CreateGroupbox({ Name = "Extras", Side = "Right" })

EBox:CreateToggle({
    Name = "ESP Body", Flag = "eb", CurrentValue = S.esp,
    Callback = function(v) S.esp = v removeAllEsp() end,
})
EBox:CreateToggle({
    Name = "ESP Name", Flag = "en", CurrentValue = S.espName,
    Callback = function(v) S.espName = v removeAllEsp() end,
})
EBox:CreateToggle({
    Name = "Role Color", Flag = "rc", CurrentValue = S.roleColor,
    Callback = function(v) S.roleColor = v end,
})
CBox:CreateToggle({
    Name = "Arrow to Murderer", Flag = "ar", CurrentValue = S.arrow,
    Callback = function(v) S.arrow = v end,
})

local FBox = FarmTab:CreateGroupbox({ Name = "Coin Farm", Side = "Left" })
local BoxBox = FarmTab:CreateGroupbox({ Name = "Box Farm", Side = "Right" })

FBox:CreateToggle({
    Name = "Auto Coin Farm", Flag = "cf", CurrentValue = S.coin,
    Callback = function(v)
        S.coin = v
        if v then startFarm() else stopFarm() end
    end,
})
FBox:CreateDropdown({
    Name = "Mode",
    Options = { "Normal", "Uninterrupted", "Murderer Only" },
    Default = "Normal",
    Callback = function(v) S.farmMode = v end,
})
FBox:CreateSlider({
    Name = "Radius", Min = 50, Max = 500, Default = S.farmRadius,
    Callback = function(v) S.farmRadius = v end,
})
FBox:CreateSlider({
    Name = "Walk Speed", Min = 16, Max = 60, Default = S.farmSpeed,
    Callback = function(v) S.farmSpeed = v end,
})
FBox:CreateToggle({
    Name = "Return Point", Flag = "rp", CurrentValue = S.farmReturn,
    Callback = function(v) S.farmReturn = v end,
})
FBox:CreateButton({ Name = "Instant Grab", Callback = instantGrab })
FBox:CreateToggle({
    Name = "Coin Magnet", Flag = "cm", CurrentValue = S.coinMagnet,
    Callback = function(v)
        S.coinMagnet = v
        if v then
            setLoop("coinMagnet", true, RunService.Heartbeat, function()
                if not S.coinMagnet then return end
                pcall(coinMagnetStep)
            end)
        else setLoop("coinMagnet", false) end
    end,
})
FBox:CreateSlider({
    Name = "Magnet Range", Min = 20, Max = 200, Default = S.coinMagnetRange,
    Callback = function(v) S.coinMagnetRange = v end,
})

BoxBox:CreateToggle({
    Name = "Auto Box Open", Flag = "bo", CurrentValue = S.box,
    Callback = function(v)
        S.box = v
        if v then
            setLoop("box", true, RunService.Heartbeat, function()
                if not S.box then return end
                if os.clock() - (S.lastBox or 0) < 1 then return end
                S.lastBox = os.clock()
                boxOpen()
            end)
        else setLoop("box", false) end
    end,
})
BoxBox:CreateDropdown({
    Name = "Box Type",
    Options = { "Christmas2026Box", "Halloween2026Box", "DefaultBox" },
    Default = "Christmas2026Box",
    Callback = function(v) S.boxType = v end,
})

local MBox = MoveTab:CreateGroupbox({ Name = "Movement", Side = "Left" })
local StBox = MoveTab:CreateGroupbox({ Name = "Stealth", Side = "Right" })

MBox:CreateToggle({
    Name = "Fly", Flag = "fl", CurrentValue = S.fly,
    Callback = function(v) toggleFly(v) end,
})
MBox:CreateSlider({
    Name = "Fly Speed", Min = 50, Max = 300, Default = S.flySpd,
    Callback = function(v) S.flySpd = v end,
})
MBox:CreateToggle({
    Name = "Infinite Jump", Flag = "ij", CurrentValue = S.infJump,
    Callback = function(v) S.infJump = v end,
})
MBox:CreateSlider({
    Name = "Speed", Min = 16, Max = 200, Default = S.speed,
    Callback = function(v)
        S.speed = v
        local h = hum() if h then h.WalkSpeed = v end
    end,
})
MBox:CreateSlider({
    Name = "Jump", Min = 50, Max = 500, Default = S.jump,
    Callback = function(v)
        S.jump = v
        local h = hum()
        if h then h.UseJumpPower = true h.JumpPower = v end
    end,
})
MBox:CreateToggle({
    Name = "Bhop", Flag = "bh", CurrentValue = S.bhop,
    Callback = function(v) toggleBhop(v) end,
})
MBox:CreateSlider({
    Name = "Bhop Power", Min = 1, Max = 10, Default = S.bhopPower,
    Callback = function(v) S.bhopPower = v end,
})

StBox:CreateToggle({
    Name = "Noclip", Flag = "nc", CurrentValue = S.noclip,
    Callback = function(v) toggleNoclip(v) end,
})
StBox:CreateToggle({
    Name = "Invisibility", Flag = "iv", CurrentValue = S.invis,
    Callback = function(v) toggleInvis(v) end,
})
StBox:CreateButton({ Name = "Bomb Jump", Callback = bombJump })
StBox:CreateToggle({
    Name = "Spin", Flag = "sp", CurrentValue = S.spin,
    Callback = function(v) toggleSpin(v) end,
})
StBox:CreateDropdown({
    Name = "Dance",
    Options = { "Helicopter", "Twirl", "Robot" },
    Default = "Helicopter",
    Callback = function(v)
        S.spinMode = v
        if S.spin then toggleSpin(false) toggleSpin(true) end
    end,
})

local AABox = AATab:CreateGroupbox({ Name = "Desync", Side = "Left" })
AABox:CreateToggle({
    Name = "Anti-Aim", Flag = "aa", CurrentValue = S.aaOn,
    Callback = function(v)
        S.aaOn = v
        if v then
            setLoop("aa", true, RunService.Heartbeat, function()
                if not S.aaOn then return end
                pcall(aaStep)
            end)
        else
            setLoop("aa", false)
            local r = hrp() local h = hum()
            if r and S.savedVel then pcall(function() r.AssemblyLinearVelocity = S.savedVel end) end
            if h and S.savedDir then pcall(function() h:Move(S.savedDir, false) end) end
            S.savedVel, S.savedDir = nil, nil
        end
    end,
})
AABox:CreateDropdown({
    Name = "Direction",
    Options = { "Random", "Spin", "Underground", "Sky" },
    Default = "Random",
    Callback = function(v) S.aaDir = v end,
})
AABox:CreateSlider({
    Name = "Strength", Min = 1, Max = 10, Default = S.aaPower,
    Callback = function(v) S.aaPower = v end,
})

local PBox = MiscTab:CreateGroupbox({ Name = "Protection", Side = "Left" })
local LBox = MiscTab:CreateGroupbox({ Name = "Server", Side = "Right" })
local HBox = MiscTab:CreateGroupbox({ Name = "Hitbox", Side = "Right" })
local DBox = MiscTab:CreateGroupbox({ Name = "Defense", Side = "Left" })

PBox:CreateToggle({
    Name = "Anti-Fling", Flag = "af", CurrentValue = S.antiFling,
    Callback = function(v) toggleAntiFling(v) end,
})
PBox:CreateToggle({
    Name = "Anti-Coin", Flag = "ac", CurrentValue = S.antiCoin,
    Callback = function(v) toggleAntiCoin(v) end,
})
PBox:CreateToggle({
    Name = "Godmode", Flag = "gm", CurrentValue = S.god,
    Callback = function(v) toggleGod(v) end,
})
PBox:CreateToggle({
    Name = "Xray", Flag = "xr", CurrentValue = S.xray,
    Callback = function(v) toggleXray(v) end,
})

HBox:CreateToggle({
    Name = "Hitbox Expander", Flag = "hb", CurrentValue = S.hitbox,
    Callback = function(v) S.hitbox = v end,
})
HBox:CreateSlider({
    Name = "Size", Min = 2, Max = 20, Default = S.hitboxSize,
    Callback = function(v) S.hitboxSize = v end,
})
HBox:CreateSlider({
    Name = "Transparency", Min = 0, Max = 1, Default = S.hitboxTrans,
    Callback = function(v) S.hitboxTrans = v end,
})

DBox:CreateToggle({
    Name = "Auto Dodge", Flag = "ad", CurrentValue = S.autoDodge,
    Callback = function(v)
        S.autoDodge = v
        if v then
            setLoop("autoDodge", true, RunService.Heartbeat, function()
                if not S.autoDodge then return end
                pcall(autoDodgeStep)
            end)
        else setLoop("autoDodge", false) end
    end,
})
DBox:CreateSlider({
    Name = "Dodge Range", Min = 10, Max = 100, Default = S.dodgeRange,
    Callback = function(v) S.dodgeRange = v end,
})
DBox:CreateSlider({
    Name = "Dodge Power", Min = 20, Max = 200, Default = S.dodgePower,
    Callback = function(v) S.dodgePower = v end,
})
DBox:CreateToggle({
    Name = "Anti-Grief", Flag = "ag", CurrentValue = S.antiGrief,
    Callback = function(v)
        S.antiGrief = v
        if v then
            setLoop("antiGrief", true, RunService.Heartbeat, function()
                if not S.antiGrief then return end
                pcall(antiGriefStep)
            end)
        else setLoop("antiGrief", false) end
    end,
})

LBox:CreateButton({ Name = "Bring Gun", Callback = bringGun })
LBox:CreateButton({
    Name = "Rejoin",
    Callback = function() pcall(function() TS:Teleport(game.PlaceId, LP) end) end,
})
LBox:CreateButton({
    Name = "Unload",
    Callback = function() if _G.ApexMM2_Cleanup then pcall(_G.ApexMM2_Cleanup) end end,
})

local BBox = BotTab:CreateGroupbox({ Name = "AI Bot", Side = "Left" })
local RBox = BotTab:CreateGroupbox({ Name = "Route", Side = "Right" })

BBox:CreateToggle({
    Name = "AI Bot (Play for Me)", Flag = "bot", CurrentValue = S.botActive,
    Callback = function(v)
        if v then startBot() else stopBot() end
    end,
})
BBox:CreateToggle({
    Name = "Auto Win", Flag = "aw", CurrentValue = S.autoWin,
    Callback = function(v)
        S.autoWin = v
        if v then
            setLoop("autoWin", true, RunService.Heartbeat, function()
                if not S.autoWin then return end
                pcall(autoWinStep)
            end)
        else setLoop("autoWin", false) end
    end,
})

RBox:CreateToggle({
    Name = "Record Route", Flag = "rr", CurrentValue = S.routeRecording,
    Callback = function(v)
        S.routeRecording = v
        if v then S.recSamples = {} end
    end,
})
RBox:CreateButton({
    Name = "Save Route",
    Callback = function()
        if #S.recSamples < 3 then log("Nothing recorded") return end
        local mapName = getMap() and getMap().Name or "unknown"
        local ok = pcall(function()
            writefile("mm2_route_" .. mapName .. ".json", HttpService:JSONEncode(S.recSamples))
        end)
        if ok then log("Route saved: " .. mapName) else log("Save failed") end
        S.recSamples = {}
    end,
})
RBox:CreateButton({
    Name = "Load Route",
    Callback = function() loadRoute() end,
})
RBox:CreateButton({
    Name = "Clear Route",
    Callback = function() clearRoute() end,
})

setLoop("espL", true, RunService.Heartbeat, function()
    if os.clock() - (S.espT or 0) < 0.15 then return end
    S.espT = os.clock()
    pcall(espUpdate)
    pcall(arrowUpdate)
end)

setLoop("roleDet", true, RunService.Heartbeat, function()
    if os.clock() - (S.roleT or 0) < 0.5 then return end
    S.roleT = os.clock()
    pcall(updateRoles)
end)

setLoop("hitboxL", true, RunService.Heartbeat, function()
    if os.clock() - (S.hitboxT or 0) < 0.2 then return end
    S.hitboxT = os.clock()
    pcall(applyHitbox)
end)

setLoop("coinMagnetL", true, RunService.Heartbeat, function()
    if not S.coinMagnet then return end
    pcall(coinMagnetStep)
end)

addConn(UIS.JumpRequest:Connect(function()
    if S.infJump then
        local h = hum()
        if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end))

addConn(LP.Idled:Connect(function()
    pcall(function() VU:CaptureController() VU:ClickButton2(Vector2.new()) end)
end))

addConn(Players.PlayerRemoving:Connect(function(p) espRemove(p) end))

addConn(LP.CharacterAdded:Connect(function()
    task.wait(0.5)
    if S.noclip then toggleNoclip(true) end
    if S.invis then toggleInvis(true) end
    local h = hum()
    if h then
        if S.speed ~= 16 then h.WalkSpeed = S.speed end
        if S.jump ~= 50 then h.UseJumpPower = true h.JumpPower = S.jump end
    end
end))

addConn(Players.DescendantAdded:Connect(function(d)
    if d:IsA("Tool") and (d.Name == "Gun" or d.Name == "Knife" or d.Name == "Revolver") then
        task.delay(0.3, updateRoles)
    end
end))
addConn(Players.DescendantRemoving:Connect(function(d)
    if d:IsA("Tool") and (d.Name == "Gun" or d.Name == "Knife" or d.Name == "Revolver") then
        task.delay(0.3, updateRoles)
    end
end))
addConn(workspace.DescendantAdded:Connect(function(d)
    if d:IsA("Tool") or d.Name == "GunDrop" then
        task.delay(0.3, updateRoles)
    end
end))
addConn(workspace.DescendantRemoving:Connect(function(d)
    if d:IsA("Tool") or d.Name == "GunDrop" then
        task.delay(0.3, updateRoles)
    end
end))

task.spawn(function()
    task.wait(2)
    updateRoles()
end)

_G.ApexMM2_Cleanup = function()
    S.aim = false S.autoShoot = false S.aimFovCircle = false
    stopFovRenderer()
    S.aura = false S.autoKill = false S.killAll = false
    S.knifeAim = false S.knifeAuto = false
    S.esp = false S.espName = false S.arrow = false
    removeAllEsp()
    if S.arrowBB then pcall(function() S.arrowBB:Destroy() end) S.arrowBB = nil end
    stopFarm()
    S.coin = false S.box = false
    S.coinMagnet = false
    S.hitbox = false
    applyHitbox()
    S.autoDodge = false
    S.antiGrief = false
    S.autoWin = false
    stopBot()
    S.routeRecording = false
    S.recSamples = {}
    toggleFly(false) toggleNoclip(false) toggleInvis(false) toggleBhop(false) toggleSpin(false)
    if S.spinTrack then pcall(function() S.spinTrack:Stop(0.2) end) end
    toggleAntiFling(false) toggleAntiCoin(false) toggleGod(false) toggleXray(false)
    S.aaOn = false setLoop("aa", false)
    for _, c in ipairs(S.conns) do pcall(function() c:Disconnect() end) end
    for _, c in pairs(S.loops) do pcall(function() c:Disconnect() end) end
    table.clear(S.conns) table.clear(S.loops)
    local h = hum()
    if h then pcall(function() h.WalkSpeed = 16 h.UseJumpPower = true h.JumpPower = 50 h.AutoRotate = true end) end
    pcall(function() if Window and Window.Destroy then Window:Destroy() end end)
    _G.ApexMM2_Cleanup = nil
end

log("APEX MM2 loaded")
pcall(function() Airflow:Notify({ Title = "APEX MM2", Content = "Loaded - " .. LP.Name, Type = "success", Duration = 4 }) end)