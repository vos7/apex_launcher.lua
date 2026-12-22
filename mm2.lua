-- APEX MM2 v3 - Airflow UI + Pulse FovRenderer
-- Base: user's APEX MM2 v2
-- New from Pulse Hub (open source): FovRenderer (5 styles + smoothing + lock color)
if _G.ApexMM2_Cleanup then pcall(_G.ApexMM2_Cleanup) end

local Airflow = loadstring(game:HttpGet("https://raw.githubusercontent.com/bobloscript/Robly_Airflow/main/Source.luau"))()
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local RS = game:GetService("ReplicatedStorage")
local Stats = game:GetService("Stats")
local VU = game:GetService("VirtualUser")
local TS = game:GetService("TeleportService")
local LP = Players.LocalPlayer

local HOST
do
    local ok, h = pcall(function() if type(gethui) == "function" then return gethui() end end)
    if ok and h then HOST = h else HOST = CoreGui end
    if not HOST then HOST = LP:WaitForChild("PlayerGui", 10) end
    if not HOST then HOST = LP:FindFirstChild("PlayerGui") end
end

local S = {
    -- Aim / Sheriff
    aim = false, aimPart = "Head", aimFov = 200, aimWall = true, aimPred = true,
    aimFovCircle = false, fovObj = nil,
    fovStyle = "Glow", fovFill = false, fovFillStrength = 12,
    fovTransparency = 20, fovAnimated = true,
    fovColor = Color3.fromRGB(120, 220, 255),
    fovLockColor = Color3.fromRGB(255, 255, 255),
    fovInstance = nil, fovConn = nil,
    autoShoot = false,
    -- Murderer
    knifeAim = false, knifeAuto = false, knifeRange = 70, knifeMax = 250, knifePred = true,
    aura = false, auraR = 20, autoKill = false, killAll = false,
    -- ESP
    esp = false, chams = false, arrow = false, roleColor = true,
    espCache = {}, arrowBB = nil,
    -- Farm
    coin = false, box = false, boxType = "Christmas2026Box",
    -- Movement
    fly = false, flySpd = 100, flyVel = nil, flyGyro = nil,
    noclip = false, noclipConn = nil, noclipSaved = {},
    invis = false, invisHB = nil, invisReal = nil,
    bhop = false, bhopPower = 5, bhopSpd = 0, bhopG = false,
    spin = false, spinTrack = nil, spinAngle = 0, spinMode = "Helicopter",
    -- Anti-Aim
    aaOn = false, aaPower = 5, aaDir = "Random", savedVel = nil, savedDir = nil,
    -- Misc
    antiFling = false, antiCoin = false, god = false,
    infJump = false, speed = 16, jump = 50,
    -- Internal
    conns = {}, loops = {}, tracked = {},
    hookInstalled = false, namecallInstalled = false,
    lastShot = 0, lastThrow = 0, lastSwing = 0,
    log = {},
    roles = {}, myRole = "?", murderer = nil,
}

-- =========================================================================
-- FOV RENDERER (ported from Pulse Hub, Nova-independent)
-- =========================================================================
local FovRenderer = {}

function FovRenderer.render(context, item, radius, color, lockColor, locked, filled, fillStrength, style, animated, delta, opacity, rotation)
    local environment = context.environment
    local math = environment.math
    radius = math.max(2, radius)
    local smoothing = 1 - math.exp(-delta * 16)
    item.radius = item.radius or radius
    item.radius += (radius - item.radius) * smoothing
    radius = item.radius
    local target = locked and 1 or 0
    item.lock += (target - item.lock) * smoothing

    if rotation ~= nil then item.spin = rotation end
    if rotation == nil and animated then item.spin = (item.spin + delta * 75) % 360 end

    local currentColor = color:Lerp(lockColor, item.lock * 0.42)
    local diameter = radius * 2
    local coreThickness = 1.6 + item.lock * 0.77
    local gradient = style == "Gradient"
    local glow = style == "Glow" or gradient
    local dashed = style == "Dashed"
    local classic = style == "Classic"
    local white = environment.Color3.new(1, 1, 1)
    local black = environment.Color3.new(0, 0, 0)

    item.fill.Visible = filled and true or false
    if filled then
        local strength = math.clamp((environment.tonumber(fillStrength) or 10) / 100 * (1 + item.lock * 0.35), 0, 0.9)
        local keypoint = environment.NumberSequenceKeypoint.new
        item.fill.Size = environment.UDim2.fromOffset(diameter, diameter)
        item.fill.BackgroundColor3 = currentColor
        item.fill.BackgroundTransparency = 0
        item.fillGradient.Rotation = 90
        item.fillGradient.Transparency = environment.NumberSequence.new({
            keypoint(0, 1 - strength * 0.55), keypoint(0.5, 1 - strength), keypoint(1, 1 - strength * 0.55),
        })
    end

    item.base.Visible = style ~= "Glow"
    item.base.Size = environment.UDim2.fromOffset(diameter, diameter)
    item.baseStroke.Color = currentColor
    item.baseStroke.Thickness = classic and 1.5 or 1
    item.baseStroke.Transparency = 1 - opacity * (classic and 1 or (dashed and 0.18 or 0.3))

    item.shade.Visible = not (classic or dashed)
    item.shade.Size = environment.UDim2.fromOffset(math.max(2, diameter - coreThickness - 2), math.max(2, diameter - coreThickness - 2))
    item.shadeStroke.Color = black
    item.shadeStroke.Thickness = coreThickness + 2
    item.shadeStroke.Transparency = 1 - opacity * (gradient and 0.14 or 0.26)

    item.core.Visible = not (classic or dashed)
    item.core.Size = environment.UDim2.fromOffset(math.max(2, diameter - coreThickness), math.max(2, diameter - coreThickness))
    item.coreStroke.Color = white
    item.coreStroke.Thickness = coreThickness
    item.coreStroke.Transparency = 1 - opacity
    local colorPoint = environment.ColorSequenceKeypoint.new
    local middleColor = gradient and environment.Color3.new(0.12, 0.55, 1) or currentColor:Lerp(white, 0.55)
    item.coreGradient.Color = environment.ColorSequence.new({colorPoint(0, currentColor), colorPoint(0.5, middleColor), colorPoint(1, currentColor)})
    item.coreGradient.Rotation = item.spin
    if gradient then
        local numberPoint = environment.NumberSequenceKeypoint.new
        item.coreGradient.Transparency = environment.NumberSequence.new({numberPoint(0, 0), numberPoint(0.5, 0.92), numberPoint(1, 0)})
    else
        item.coreGradient.Transparency = environment.NumberSequence.new(0)
    end

    FovRenderer._renderGlow(context, item, diameter, currentColor, opacity, glow, gradient)
    FovRenderer._renderDashes(context, item, radius, currentColor, opacity, dashed)
end

function FovRenderer._renderGlow(context, item, diameter, color, opacity, visible, gradient)
    local environment = context.environment
    local intensity = opacity * (gradient and 0.55 or 1) * (1 + item.lock * 0.63)
    for _, layer in ipairs(item.glow) do
        layer.frame.Visible = visible
        if not visible then continue end
        local size = environment.math.max(2, diameter + layer.inset * 2)
        layer.frame.Size = environment.UDim2.fromOffset(size, size)
        layer.stroke.Color = color
        layer.stroke.Thickness = layer.thickness * (1 + item.lock * 0.42)
        layer.stroke.Transparency = environment.math.clamp(1 - (1 - layer.alpha) * intensity, 0, 1)
    end
end

function FovRenderer._renderDashes(context, item, radius, color, opacity, visible)
    local environment = context.environment
    local math = environment.math
    local count = visible and math.clamp(math.floor(2 * math.pi * radius / 16), 12, 72) or 0
    while #item.dashes < count do
        local dash = context.create("Frame", {
            AnchorPoint = environment.Vector2.new(0.5, 0.5), BorderSizePixel = 0, ZIndex = 4,
        }, item.holder)
        context.create("UICorner", {CornerRadius = environment.UDim.new(1, 0)}, dash)
        table.insert(item.dashes, dash)
    end
    for index, dash in ipairs(item.dashes) do
        dash.Visible = index <= count
        if index > count then continue end
        local angle = (index - 1) * math.pi * 2 / count + math.rad(item.spin * 0.35)
        dash.Size = environment.UDim2.fromOffset(math.max(3, math.pi * radius / count), 2 + item.lock * 0.77)
        dash.Position = environment.UDim2.fromOffset(math.cos(angle) * radius, math.sin(angle) * radius)
        dash.Rotation = math.deg(angle) + 90
        dash.BackgroundColor3 = color
        dash.BackgroundTransparency = 1 - opacity * 0.96
    end
end

function FovRenderer.make(environment, create, parent)
    local center = environment.Vector2.new(0.5, 0.5)
    local position = environment.UDim2.fromScale(0.5, 0.5)
    local holder = create("Frame", {
        AnchorPoint = center, Position = position, Size = environment.UDim2.fromOffset(0, 0),
        BackgroundTransparency = 1, BorderSizePixel = 0,
    }, parent)
    local fill = create("Frame", {AnchorPoint = center, Position = position, BorderSizePixel = 0, ZIndex = 1}, holder)
    create("UICorner", {CornerRadius = environment.UDim.new(1, 0)}, fill)
    local fillGradient = create("UIGradient", {}, fill)
    local glow = {}
    for _, settings in ipairs({{3, 0.72, 0}, {7, 0.87, 0}, {13, 0.945, 0}, {3, 0.8, -3}, {8, 0.925, -8}}) do
        local frame, stroke = FovRenderer._circle(environment, create, holder, 2)
        table.insert(glow, {frame = frame, stroke = stroke, thickness = settings[1], alpha = settings[2], inset = settings[3]})
    end
    local shade, shadeStroke = FovRenderer._circle(environment, create, holder, 3)
    local base, baseStroke = FovRenderer._circle(environment, create, holder, 3)
    local core, coreStroke = FovRenderer._circle(environment, create, holder, 4)
    local coreGradient = create("UIGradient", {}, coreStroke)
    return {holder = holder, fill = fill, fillGradient = fillGradient, glow = glow,
        base = base, baseStroke = baseStroke, shade = shade, shadeStroke = shadeStroke,
        core = core, coreStroke = coreStroke, coreGradient = coreGradient, dashes = {}, spin = 0, lock = 0}
end

function FovRenderer._circle(environment, create, parent, zIndex)
    local frame = create("Frame", {
        AnchorPoint = environment.Vector2.new(0.5, 0.5), Position = environment.UDim2.fromScale(0.5, 0.5),
        BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = zIndex,
    }, parent)
    create("UICorner", {CornerRadius = environment.UDim.new(1, 0)}, frame)
    local stroke = create("UIStroke", {
        ApplyStrokeMode = environment.Enum.ApplyStrokeMode.Border,
        LineJoinMode = environment.Enum.LineJoinMode.Round,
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
local fovRenderer = FovRenderer.create(fovEnv, fovCreate)

-- =========================================================================
-- HELPERS
-- =========================================================================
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

local RC = {
    Murderer = Color3.fromRGB(255, 50, 50),
    Sheriff = Color3.fromRGB(80, 150, 255),
    Hero = Color3.fromRGB(255, 215, 0),
    Innocent = Color3.fromRGB(220, 220, 220),
    Dead = Color3.fromRGB(120, 120, 120),
}
local function rcol(r) return RC[r] or RC.Innocent end

-- =========================================================================
-- ROLE SYSTEM
-- =========================================================================
local function initRoles()
    local rem = RS:FindFirstChild("Remotes")
    local gp = rem and rem:FindFirstChild("Gameplay")
    if not gp then
        task.spawn(function()
            local t = 0
            while not gp and t < 60 do
                task.wait(1) t = t + 1
                rem = RS:FindFirstChild("Remotes")
                gp = rem and rem:FindFirstChild("Gameplay")
            end
            if gp then initRoles() end
        end)
        return
    end
    local rs = gp:FindFirstChild("RoleSelect")
    if rs then
        addConn(rs.OnClientEvent:Connect(function(...)
            for _, arg in ipairs({...}) do
                if type(arg) == "table" then
                    for pl, r in pairs(arg) do
                        local p = typeof(pl) == "Instance" and pl:IsA("Player") and pl
                            or (type(pl) == "string" and Players:FindFirstChild(pl))
                        if p then
                            local rs2 = type(r) == "table" and tostring(r.Role or r) or tostring(r)
                            S.roles[p] = rs2
                            if p == LP then S.myRole = rs2 end
                            if rs2 == "Murderer" and S.murderer ~= p then
                                S.murderer = p
                                log("Murderer: " .. p.Name)
                            end
                        end
                    end
                end
            end
        end))
    end
    local ks = gp:FindFirstChild("KillEvent")
    if ks then
        addConn(ks.OnClientEvent:Connect(function(_, role, _, pname)
            if type(pname) == "string" and pname ~= "" then
                local p = Players:FindFirstChild(pname)
                if p then
                    if role and role ~= "" then S.roles[p] = tostring(role) end
                    task.delay(0.3, function() S.roles[p] = "Dead" end)
                end
            end
        end))
    end
    local rst = gp:FindFirstChild("RoundStart")
    if rst then
        addConn(rst.OnClientEvent:Connect(function()
            S.roles = {} S.myRole = "?" S.murderer = nil
        end))
    end
end

local function findTool(c, ...)
    if not c then return nil end
    local names = {...}
    local first = c:FindFirstChild(names[1])
    if first then return first end
    for _, t in ipairs(c:GetChildren()) do
        if t:IsA("Tool") then
            local ln = t.Name:lower()
            for _, n in ipairs(names) do
                if ln:find(n) then return t end
            end
        end
    end
    return nil
end

local function myRole()
    local c = char() local bp = LP:FindFirstChildOfClass("Backpack")
    if findTool(c, "Knife", "knife") or findTool(bp, "Knife", "knife") then return "Murderer" end
    if findTool(c, "Gun", "gun", "revolver") or findTool(bp, "Gun", "gun", "revolver") then return "Sheriff" end
    return "Innocent"
end

local function getMurderer()
    if S.murderer and S.murderer.Parent then
        local h = S.murderer.Character and S.murderer.Character:FindFirstChildOfClass("Humanoid")
        if h and h.Health > 0 and S.roles[S.murderer] ~= "Dead" then return S.murderer end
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
        if p ~= LP and p.Character and S.roles[p] ~= "Dead" then
            local h = p.Character:FindFirstChildOfClass("Humanoid")
            if h and h.Health > 0 and (not filterFn or filterFn(p)) then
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

-- =========================================================================
-- SILENT AIM
-- =========================================================================
local function aimPart(p)
    if not p or not p.Character then return nil end
    return p.Character:FindFirstChild(S.aimPart)
        or p.Character:FindFirstChild("Head")
        or p.Character:FindFirstChild("HumanoidRootPart")
end

local function resolveAim()
    if not S.aim then return nil end
    local c = char() if not c or not c:FindFirstChild("Gun") then return nil end
    local t = closest(S.aimFov / 10 * 3) if not t then return nil end
    local part = aimPart(t) if not part then return nil end
    if S.aimWall then
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = { c, t.Character }
        local head = c:FindFirstChild("Head")
        if head then
            local hit = workspace:Raycast(head.Position, part.Position - head.Position, params)
            if hit and hit.Instance.Transparency < 0.9 then return nil end
        end
    end
    local pos = part.Position
    if S.aimPred then
        local root = t.Character:FindFirstChild("HumanoidRootPart")
        if root then
            pos = pos + root.AssemblyLinearVelocity * (getPing() + 0.05)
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
                    if head then
                        setargs(1, CFrame.new(head.Position, p), CFrame.new(p))
                    end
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
    local t = closest(S.aimFov / 10 * 3)
    local pos
    if t and t.Character then
        local p = aimPart(t)
        if p then
            pos = p.Position
            if S.aimPred then
                local tr = t.Character:FindFirstChild("HumanoidRootPart")
                if tr then pos = pos + tr.AssemblyLinearVelocity * (getPing() + 0.05) end
            end
        end
    end
    if not pos then pos = head.Position + head.CFrame.LookVector * 500 end
    pcall(function() shoot:FireServer(CFrame.new(head.Position, pos), CFrame.new(pos)) end)
    return true
end

-- =========================================================================
-- FOV RENDERER MANAGEMENT (replaces old updateFOV)
-- =========================================================================
local function startFovRenderer()
    if S.fovInstance then return end
    S.fovInstance = fovRenderer.make(HOST)
    S.fovConn = RunService.RenderStepped:Connect(function(delta)
        if not S.fovInstance or not S.aimFovCircle or not S.aim then return end
        local locked = false
        if S.aim then
            local t = closest(S.aimFov / 10 * 3)
            locked = t ~= nil
        end
        fovRenderer.render(
            S.fovInstance,
            S.aimFov / 2,
            S.fovColor,
            S.fovLockColor,
            locked,
            S.fovFill,
            S.fovFillStrength,
            S.fovStyle,
            S.fovAnimated,
            delta,
            1 - S.fovTransparency / 100,
            nil
        )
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

-- =========================================================================
-- KNIFE
-- =========================================================================
local function equipKnife()
    local c = char() if not c then return nil end
    local k = findTool(c, "Knife", "knife")
    if k then return k end
    local bp = LP:FindFirstChildOfClass("Backpack")
    k = findTool(bp, "Knife", "knife")
    if k and k:IsA("Tool") then
        local h = c:FindFirstChildOfClass("Humanoid")
        if h then pcall(function() h:EquipTool(k) end) end
        return findTool(c, "Knife", "knife")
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
    local k = findTool(c, "Knife", "knife")
    local handle = k and k:FindFirstChild("Handle")
    local origin = handle and handle.Position or r.Position
    local best, bs, bp, bd
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character and S.roles[p] ~= "Dead" then
            local tr = p.Character:FindFirstChild("HumanoidRootPart")
            local h = p.Character:FindFirstChildOfClass("Humanoid")
            if tr and h and h.Health > 0 then
                local d = (tr.Position - origin).Magnitude
                if d <= S.knifeMax and d > 2 then
                    local s = -d
                    if S.roles[p] == "Sheriff" or S.roles[p] == "Hero" then s = s + 50 end
                    if not bs or s > bs then
                        local pos = tr.Position
                        if S.knifePred then
                            pos = pos + tr.AssemblyLinearVelocity * (d / 96 + getPing() * 0.5)
                        end
                        best, bs, bp, bd = p, s, pos, d
                    end
                end
            end
        end
    end
    if best then return best, bp, bd end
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

-- =========================================================================
-- ESP
-- =========================================================================
local function espRemove(p)
    local e = S.espCache[p]
    if e then
        for _, o in ipairs(e) do pcall(function() if o and o.Parent then o:Destroy() end end) end
        S.espCache[p] = nil
    end
end

local function espAdd(p)
    if p == LP then return end
    espRemove(p)
    local c = p.Character if not c then return end
    local head = c:FindFirstChild("Head")
    local root = c:FindFirstChild("HumanoidRootPart")
    if not head or not root then return end
    local role = S.roles[p] or "Innocent"
    local col = S.roleColor and rcol(role) or Color3.fromRGB(255, 80, 80)
    local items = {}

    if S.chams then
        local hl = Instance.new("Highlight")
        hl.FillColor, hl.OutlineColor = col, col
        hl.FillTransparency, hl.OutlineTransparency = 0.5, 0
        hl.Adornee = c
        hl.Parent = CoreGui
        table.insert(items, hl)
        items.hl = hl
    end

    if S.esp then
        local bb = Instance.new("BillboardGui")
        bb.Size = UDim2.new(0, 60, 0, 60)
        bb.AlwaysOnTop = true
        bb.Adornee = head
        bb.Parent = CoreGui
        table.insert(items, bb)
        items.bb = bb

        local function corner(pos, anchor)
            local f = Instance.new("Frame")
            f.BackgroundTransparency = 1
            f.Size = UDim2.new(0, 12, 0, 12)
            f.Position = pos
            f.AnchorPoint = anchor
            f.Parent = bb
            local st = Instance.new("UIStroke")
            st.Color = col
            st.Thickness = 2
            st.Parent = f
            return f
        end
        local c1 = corner(UDim2.new(0, 0, 0, 0), Vector2.new(0, 0))
        local c2 = corner(UDim2.new(1, 0, 0, 0), Vector2.new(1, 0))
        local c3 = corner(UDim2.new(0, 0, 1, 0), Vector2.new(0, 1))
        local c4 = corner(UDim2.new(1, 0, 1, 0), Vector2.new(1, 1))
        items.corners = { c1, c2, c3, c4 }

        local nl = Instance.new("TextLabel")
        nl.Size = UDim2.new(1, 0, 0, 16)
        nl.Position = UDim2.new(0, 0, 0, -18)
        nl.BackgroundTransparency = 1
        nl.Text = p.Name .. " | " .. role
        nl.TextColor3 = col
        nl.Font = Enum.Font.GothamBold
        nl.TextSize = 10
        nl.TextStrokeTransparency = 0.5
        nl.Parent = bb
        items.nl = nl
    end
    S.espCache[p] = items
end

local function espUpdate()
    for p, e in pairs(S.espCache) do
        local c = p.Character
        if not c then espRemove(p) continue end
        local h = c:FindFirstChildOfClass("Humanoid")
        local root = c:FindFirstChild("HumanoidRootPart")
        if not h or not root then continue end
        local role = S.roles[p] or "Innocent"
        local col = S.roleColor and rcol(role) or Color3.fromRGB(255, 80, 80)
        if e.hl then e.hl.FillColor, e.hl.OutlineColor = col, col end
        if e.corners then
            for _, f in ipairs(e.corners) do
                local st = f:FindFirstChildOfClass("UIStroke")
                if st then st.Color = col end
            end
        end
        if e.nl then
            local mr = hrp()
            local d = mr and math.floor((root.Position - mr.Position).Magnitude) or 0
            e.nl.Text = p.Name .. " | " .. role .. " | " .. d .. "m"
            e.nl.TextColor3 = col
        end
    end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character and not S.espCache[p] then
            if S.esp or S.chams then espAdd(p) end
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
        bb.Parent = CoreGui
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

-- =========================================================================
-- FARM
-- =========================================================================
local function farmCoin()
    if not S.coin then return end
    local mr = hrp() if not mr then return end
    for _, map in ipairs(workspace:GetChildren()) do
        local cc = map:FindFirstChild("CoinContainer")
        if cc then
            local best, bd
            for _, coin in ipairs(cc:GetChildren()) do
                if coin:IsA("BasePart") and not coin:GetAttribute("Collected") then
                    local d = (coin.Position - mr.Position).Magnitude
                    if not bd or d < bd then bd = d best = coin end
                end
            end
            if best and bd > 4 then
                mr.CFrame = CFrame.new(best.Position + Vector3.new(0, 3, 0))
                mr.AssemblyLinearVelocity = Vector3.zero
            end
            return
        end
    end
end

local function boxOpen()
    local rem = RS:FindFirstChild("Remotes")
    local shop = rem and rem:FindFirstChild("Shop")
    local open = shop and shop:FindFirstChild("OpenCrate")
    if not open then return end
    pcall(function() open:InvokeServer(S.boxType, "MysteryBox", "SnowTokens2026") end)
end

-- =========================================================================
-- MOVEMENT (unchanged from v2)
-- =========================================================================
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

-- =========================================================================
-- ANTI-AIM
-- =========================================================================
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

-- =========================================================================
-- MISC
-- =========================================================================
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

-- =========================================================================
-- WINDOW / TABS
-- =========================================================================
local Window = Airflow:CreateWindow({
    Name = "APEX MM2",
    LoadingSubtitle = LP.Name,
    Icon = "knife",
    ToggleUIKeybind = "RightShift",
    ConfigurationSaving = { Enabled = false },
    Home = {
        Tier = "Free",
        Stats = { "Players", "FPS", "Ping" },
        SupportedExecutors = { "Delta", "Potassium", "Codex" },
    },
})

local SheriffTab = Window:CreateTab({ Name = "Sheriff", Icon = "shield", Desc = "Silent aim, FOV, auto shoot" })
local MurderTab = Window:CreateTab({ Name = "Murderer", Icon = "sword", Desc = "Kill aura, knife" })
local ESPTab = Window:CreateTab({ Name = "ESP", Icon = "eye", Desc = "Box, chams, arrow" })
local FarmTab = Window:CreateTab({ Name = "Farm", Icon = "coins", Desc = "Coin, box" })
local MoveTab = Window:CreateTab({ Name = "Move", Icon = "move", Desc = "Fly, noclip, invis" })
local AATab = Window:CreateTab({ Name = "Anti-Aim", Icon = "shield", Desc = "Desync" })
local MiscTab = Window:CreateTab({ Name = "Misc", Icon = "settings", Desc = "Protection, log" })

-- =========================================================================
-- SHERIFF TAB
-- =========================================================================
local ABox = SheriffTab:AddLeftGroupbox({ Name = "Silent Aim", Icon = "crosshair" })
local FovBox = SheriffTab:AddLeftGroupbox({ Name = "FOV Circle", Icon = "circle" })
local SBox = SheriffTab:AddRightGroupbox({ Name = "Auto Shoot", Icon = "zap" })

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
    CurrentOption = { "Head" },
    Callback = function(v) S.aimPart = v[1] end,
})
ABox:CreateSlider({
    Name = "FOV (Aim Radius)", Range = { 50, 800 }, Increment = 10, Suffix = " px",
    CurrentValue = S.aimFov,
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

-- FOV Renderer controls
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
    CurrentOption = { "Glow" },
    Callback = function(v) S.fovStyle = v[1] end,
})
FovBox:CreateSlider({
    Name = "Transparency", Range = { 0, 100 }, Increment = 1, Suffix = " %",
    CurrentValue = S.fovTransparency,
    Callback = function(v) S.fovTransparency = v end,
})
FovBox:CreateToggle({
    Name = "Fill", Flag = "ff", CurrentValue = S.fovFill,
    Callback = function(v) S.fovFill = v end,
})
FovBox:CreateSlider({
    Name = "Fill Strength", Range = { 0, 100 }, Increment = 1, Suffix = " %",
    CurrentValue = S.fovFillStrength,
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
SBox:CreateLabel({
    Text = "Role", UpdateRate = 1,
    Update = function() return "Role: " .. S.myRole end,
})
SBox:CreateLabel({
    Text = "Murderer", UpdateRate = 1,
    Update = function()
        local m = getMurderer()
        return "Murderer: " .. (m and m.Name or "None")
    end,
})

-- =========================================================================
-- MURDERER TAB
-- =========================================================================
local KBox = MurderTab:AddLeftGroupbox({ Name = "Kill", Icon = "skull" })
local NBox = MurderTab:AddRightGroupbox({ Name = "Knife", Icon = "sword" })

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
                    if p ~= LP and p.Character and S.roles[p] ~= "Dead" then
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
    Name = "Aura Range", Range = { 5, 100 }, Increment = 1, Suffix = " st",
    CurrentValue = S.auraR,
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
                    if p ~= LP and p.Character and S.roles[p] ~= "Dead" then
                        local h = p.Character:FindFirstChildOfClass("Humanoid")
                        if h and h.Health > 0 then
                            S.lastSwing = os.clock()
                            hitKnife(p)
                            break
                        end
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
                findKnifeTarget()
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
    Name = "Auto Range", Range = { 20, 200 }, Increment = 5, Suffix = " st",
    CurrentValue = S.knifeRange,
    Callback = function(v) S.knifeRange = v end,
})
NBox:CreateSlider({
    Name = "Max Distance", Range = { 30, 400 }, Increment = 10, Suffix = " st",
    CurrentValue = S.knifeMax,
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

-- =========================================================================
-- ESP TAB
-- =========================================================================
local EBox = ESPTab:AddLeftGroupbox({ Name = "Player ESP", Icon = "eye" })
local CBox = ESPTab:AddRightGroupbox({ Name = "Extras", Icon = "sparkles" })

EBox:CreateToggle({
    Name = "ESP Box", Flag = "eb", CurrentValue = S.esp,
    Callback = function(v)
        S.esp = v
        if not v then for p in pairs(S.espCache) do espRemove(p) end end
    end,
})
EBox:CreateToggle({
    Name = "Chams", Flag = "ch", CurrentValue = S.chams,
    Callback = function(v)
        S.chams = v
        if not v then for p in pairs(S.espCache) do espRemove(p) end end
    end,
})
EBox:CreateToggle({
    Name = "Role Color", Flag = "rc", CurrentValue = S.roleColor,
    Callback = function(v) S.roleColor = v end,
})
CBox:CreateToggle({
    Name = "Arrow to Murderer", Flag = "ar", CurrentValue = S.arrow,
    Callback = function(v) S.arrow = v end,
})

-- =========================================================================
-- FARM TAB
-- =========================================================================
local FBox = FarmTab:AddLeftGroupbox({ Name = "Coin Farm", Icon = "coins" })
local BoxBox = FarmTab:AddRightGroupbox({ Name = "Box Farm", Icon = "package" })

FBox:CreateToggle({
    Name = "Auto Coin Farm", Flag = "cf", CurrentValue = S.coin,
    Callback = function(v) S.coin = v end,
})
FBox:CreateLabel({
    Text = "Status", UpdateRate = 1,
    Update = function() return S.coin and "Farming..." or "Idle" end,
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
    CurrentOption = { "Christmas2026Box" },
    Callback = function(v) S.boxType = v[1] end,
})

-- =========================================================================
-- MOVE TAB
-- =========================================================================
local MBox = MoveTab:AddLeftGroupbox({ Name = "Movement", Icon = "move" })
local StBox = MoveTab:AddRightGroupbox({ Name = "Stealth", Icon = "ghost" })

MBox:CreateToggle({
    Name = "Fly", Flag = "fl", CurrentValue = S.fly,
    Callback = function(v) toggleFly(v) end,
})
MBox:CreateSlider({
    Name = "Fly Speed", Range = { 50, 300 }, Increment = 10, Suffix = " st",
    CurrentValue = S.flySpd,
    Callback = function(v) S.flySpd = v end,
})
MBox:CreateToggle({
    Name = "Infinite Jump", Flag = "ij", CurrentValue = S.infJump,
    Callback = function(v) S.infJump = v end,
})
MBox:CreateSlider({
    Name = "Speed", Range = { 16, 200 }, Increment = 1, Suffix = " st",
    CurrentValue = S.speed,
    Callback = function(v)
        S.speed = v
        local h = hum() if h then h.WalkSpeed = v end
    end,
})
MBox:CreateSlider({
    Name = "Jump", Range = { 50, 500 }, Increment = 1, Suffix = " st",
    CurrentValue = S.jump,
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
    Name = "Bhop Power", Range = { 1, 10 }, Increment = 1,
    CurrentValue = S.bhopPower,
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
    CurrentOption = { "Helicopter" },
    Callback = function(v)
        S.spinMode = v[1]
        if S.spin then toggleSpin(false) toggleSpin(true) end
    end,
})

-- =========================================================================
-- ANTI-AIM TAB
-- =========================================================================
local AABox = AATab:AddLeftGroupbox({ Name = "Desync", Icon = "shield" })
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
    CurrentOption = { "Random" },
    Callback = function(v) S.aaDir = v[1] end,
})
AABox:CreateSlider({
    Name = "Strength", Range = { 1, 10 }, Increment = 1,
    CurrentValue = S.aaPower,
    Callback = function(v) S.aaPower = v end,
})
AABox:CreateLabel({
    Text = "Info", UpdateRate = 1,
    Update = function() return S.aaOn and "Active" or "Off" end,
})

-- =========================================================================
-- MISC TAB
-- =========================================================================
local PBox = MiscTab:AddLeftGroupbox({ Name = "Protection", Icon = "shield" })
local LBox = MiscTab:AddRightGroupbox({ Name = "Server", Icon = "globe" })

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

LBox:CreateButton({
    Name = "Rejoin",
    Callback = function() pcall(function() TS:Teleport(game.PlaceId, LP) end) end,
})
LBox:CreateButton({
    Name = "Unload",
    Callback = function() if _G.ApexMM2_Cleanup then pcall(_G.ApexMM2_Cleanup) end end,
})
LBox:CreateLabel({
    Text = "Log", UpdateRate = 1,
    Update = function()
        if #S.log == 0 then return "(no events)" end
        local t = {}
        for i = math.max(1, #S.log - 3), #S.log do table.insert(t, S.log[i]) end
        local s = table.concat(t, "\n")
        if #s > 250 then s = s:sub(1, 250) .. "..." end
        return s
    end,
})

-- =========================================================================
-- LOOPS
-- =========================================================================
setLoop("espL", true, RunService.Heartbeat, function()
    if os.clock() - (S.espT or 0) < 0.15 then return end
    S.espT = os.clock()
    pcall(espUpdate)
    pcall(arrowUpdate)
end)

setLoop("farmL", true, RunService.Heartbeat, function()
    if not S.coin then return end
    pcall(farmCoin)
end)

setLoop("roleDet", true, RunService.Heartbeat, function()
    if os.clock() - (S.roleT or 0) < 1 then return end
    S.roleT = os.clock()
    if S.myRole == "?" then
        local r = myRole()
        if r ~= "Innocent" then S.myRole = r end
    end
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

initRoles()
task.spawn(function()
    task.wait(2)
    local r = myRole()
    if S.myRole == "?" and r ~= "Innocent" then S.myRole = r end
end)

-- =========================================================================
-- CLEANUP
-- =========================================================================
_G.ApexMM2_Cleanup = function()
    S.aim = false S.autoShoot = false S.aimFovCircle = false
    stopFovRenderer()
    S.aura = false S.autoKill = false S.killAll = false
    S.knifeAim = false S.knifeAuto = false
    S.esp = false S.chams = false S.arrow = false
    for p in pairs(S.espCache) do espRemove(p) end
    if S.arrowBB then pcall(function() S.arrowBB:Destroy() end) S.arrowBB = nil end
    S.coin = false S.box = false
    S.fly = false toggleFly(false)
    toggleNoclip(false)
    toggleInvis(false)
    toggleBhop(false)
    toggleSpin(false)
    if S.spinTrack then pcall(function() S.spinTrack:Stop(0.2) end) end
    S.antiFling = false S.antiCoin = false S.god = false
    setLoop("antiFling", false) setLoop("antiCoin", false) setLoop("god", false)
    setLoop("aa", false) S.aaOn = false
    for _, c in ipairs(S.conns) do pcall(function() c:Disconnect() end) end
    for _, c in pairs(S.loops) do pcall(function() c:Disconnect() end) end
    table.clear(S.conns) table.clear(S.loops)
    local h = hum()
    if h then pcall(function() h.WalkSpeed = 16 h.UseJumpPower = true h.JumpPower = 50 h.AutoRotate = true end) end
    if Window and Window.Destroy then pcall(function() Window:Destroy() end) end
    _G.ApexMM2_Cleanup = nil
end

log("APEX MM2 v3 loaded (Airflow + Pulse FovRenderer)")
Window:Notify({ Title = "APEX MM2 v3", Text = "Pulse FovRenderer integrated", Type = "Info" })