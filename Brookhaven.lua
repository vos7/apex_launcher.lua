if _G.ApexBH_Cleanup then pcall(_G.ApexBH_Cleanup) end
if getgenv().APEX_Cleanup then pcall(getgenv().APEX_Cleanup) end

local Airflow = loadstring(game:HttpGet("https://raw.githubusercontent.com/bobloscript/Robly_Airflow/main/Source.luau"))()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Tween = game:GetService("TweenService")
local Light = game:GetService("Lighting")
local VU = game:GetService("VirtualUser")
local TS = game:GetService("TeleportService")
local RS = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer

local HOST
do
    local ok1, h = pcall(function() if type(gethui) == "function" then return gethui() end end)
    if ok1 and h then HOST = h end
    if not HOST then
        local ok2, c = pcall(function() return game:GetService("CoreGui") end)
        if ok2 and c then HOST = c end
    end
    if not HOST then HOST = LP:WaitForChild("PlayerGui", 10) end
    if not HOST then HOST = LP:FindFirstChild("PlayerGui") end
end

local C = {
    bg = Color3.fromRGB(17, 18, 22),
    bg2 = Color3.fromRGB(24, 26, 32),
    bg3 = Color3.fromRGB(13, 14, 17),
    row = Color3.fromRGB(32, 34, 42),
    accent = Color3.fromRGB(56, 189, 248),
    text = Color3.fromRGB(240, 242, 248),
    textDim = Color3.fromRGB(148, 154, 170),
    textMut = Color3.fromRGB(92, 98, 114),
    ok = Color3.fromRGB(52, 211, 153),
    bad = Color3.fromRGB(248, 113, 113),
    warn = Color3.fromRGB(251, 191, 36),
    red = Color3.fromRGB(239, 68, 68),
}

local S = {
    speed = false, spd = 16,
    jump = false, jmp = 50,
    infJump = false,
    noclip = false, noclipConn = nil,
    savedPos = nil,
    freecam = false, camSpd = 30,
    fly = false, flySpd = 80,
    padHold = { f = false, b = false, l = false, r = false, u = false, d = false },
    antiAfk = false,
    target = nil,
    inv = false, view = false, glue = false, headsit = false,
    esp = false, espCol = Color3.fromRGB(255, 80, 80),
    carFly = false, carSpd = 80, carRoot = nil,
    spam = false, spamTxt = "APEX HUB", spamD = 1,
    shaders = false, fpsBoost = false, fullbright = false,
    rainbow = false, rainT = 0,
    antiVoid = false, antiFling = false, antiSit = false, antiTP = false,
    antiRagdoll = false, antiFreeze = false, antiInvis = false, antiBring = false,
    antiCar = false, antiBug = false, antiKick = false, antiJump = false,
    antiKickHooked = false, autoUnban = false, unbanConn = nil,
    origGravity = workspace.Gravity,
    origAmbient = Light.Ambient,
    origOutdoor = Light.OutdoorAmbient,
    origBrightness = Light.Brightness,
    fpsDisabled = {}, espCache = {}, espT = 0,
    lastSafeFramePos = nil, lastSafeFrameTime = nil,
    killLog = {}, killMethod = "Self Couch + TP + Void",
    zeroPos = CFrame.new(0, 0, 0),
    voidPos = CFrame.new(505, -75, 143),
    shiftlock = false, selectedHouse = "1",
    flyPadOpen = false,
}

local conns, loops = {}, {}
local function addConn(c) table.insert(conns, c) return c end
local function setLoop(name, on, ev, fn)
    if on and not loops[name] and ev and fn then
        loops[name] = ev:Connect(fn)
    elseif not on and loops[name] then
        loops[name]:Disconnect()
        loops[name] = nil
    end
end

local function char() return LP.Character end
local function hrp() local c = char() return c and c:FindFirstChild("HumanoidRootPart") end
local function hum() local c = char() return c and c:FindFirstChildOfClass("Humanoid") end
local function isTyping() return UIS:GetFocusedTextBox() ~= nil end

task.spawn(function()
    task.wait(0.6)
    local h, r = hum(), hrp()
    if h then
        pcall(function()
            if h.PlatformStand then h.PlatformStand = false end
            if h.WalkSpeed == 0 then h.WalkSpeed = 16 end
            if h.UseJumpPower and h.JumpPower == 0 then h.JumpPower = 50 end
            if h.AutoRotate == false then h.AutoRotate = true end
        end)
    end
    if r then
        for _, n in ipairs({"APEX_Vel", "APEX_Gyro", "APEX_CarVel"}) do
            local o = r:FindFirstChild(n)
            if o then pcall(function() o:Destroy() end) end
        end
    end
    local tb = UIS:GetFocusedTextBox()
    if tb then pcall(function() tb:ReleaseFocus() end) end
end)

local remoteCache = {}
local function findRemote(name)
    local cached = remoteCache[name]
    if cached and cached.Parent then return cached end
    remoteCache[name] = nil
    local re = RS:FindFirstChild("RE")
    if re then
        local r = re:FindFirstChild(name)
        if r then remoteCache[name] = r return r end
    end
    for _, d in ipairs(RS:GetDescendants()) do
        if d.Name == name and (d:IsA("RemoteEvent") or d:IsA("RemoteFunction")) then
            remoteCache[name] = d
            return d
        end
    end
    return nil
end

local function getToolRemote() return findRemote("1Too1l") end
local function getAvatarRemote() return findRemote("1Updat1eAvata1r") end
local function getAvatarOriginRemote() return findRemote("1Avata1rOrigina1l") end
local function getHouseRemote() return findRemote("1Player1sHous1e") end
local function getHouseChoiceRemote() return findRemote("1Player1sHous1eChoic1e") end
local function getClothesRemote() return findRemote("1Clothe1s") end
local function getCarMusicRemote() return findRemote("1Player1sCa1r") end
local function getJobRemote() return findRemote("1Jo1b") end
local function getClearToolsRemote() return findRemote("1Clea1rTool1s") end
local function getPlayerTrigRemote()
    return findRemote("1Playe1rTrigge1rEven1t") or findRemote("PlayerTriggerEvent") or findRemote("1PlayerTriggerEvent")
end

local function waitForTool(name, timeout)
    local t = timeout or 1.5
    local start = tick()
    while tick() - start < t do
        local bp = LP:FindFirstChild("Backpack")
        local c = char()
        local tool = (bp and bp:FindFirstChild(name)) or (c and c:FindFirstChild(name))
        if tool and tool:IsA("Tool") then return tool end
        task.wait(0.05)
    end
    return nil
end

local function giveSelfTool(name)
    local r = getToolRemote()
    if not r then return false, "1Too1l missing" end
    local ok, err = pcall(function() r:InvokeServer("PickingTools", name) end)
    if not ok then return false, tostring(err) end
    task.wait(0.15)
    local tool = waitForTool(name, 1.2)
    if tool then return true, nil end
    return false, name .. " never appeared in backpack"
end

local function removeAllTools()
    local r = getClearToolsRemote()
    if not r then return false, "1Clea1rTool1s missing" end
    local count = 0
    local bp = LP:FindFirstChild("Backpack")
    local c = char()
    local function clear(container)
        if not container then return end
        for _, t in ipairs(container:GetChildren()) do
            if t:IsA("Tool") then
                pcall(function() r:FireServer("PlayerWantsToDeleteTool", t.Name) end)
                count = count + 1
            end
        end
    end
    clear(bp)
    clear(c)
    return true, count
end

local function wearItem(id)
    local r = getAvatarRemote()
    if not r then return false, "1Updat1eAvata1r missing" end
    local ok, err = pcall(function() r:FireServer("wear", id) end)
    if not ok then return false, tostring(err) end
    return true
end

local function setCharacterChange(parts, name)
    local r = getAvatarOriginRemote()
    if not r then return false, "1Avata1rOrigina1l missing" end
    local ok, err = pcall(function() r:FireServer("CharacterChange", parts, name or "APEX") end)
    if not ok then return false, tostring(err) end
    task.delay(0.5, function()
        local r2 = getAvatarOriginRemote()
        if r2 then pcall(function() r2:FireServer("OCA") end) end
    end)
    return true
end

local function refreshCharacter()
    local r = getAvatarOriginRemote()
    if not r then return false, "remote missing" end
    return pcall(function() r:FireServer("OCA") end)
end

local function houseAction(a)
    local r = getHouseRemote()
    if not r then return false, "1Player1sHous1e missing" end
    return pcall(function() r:FireServer(a) end)
end

local function houseChoice(a)
    local r = getHouseChoiceRemote()
    if not r then return false, "1Player1sHous1eChoic1e missing" end
    return pcall(function() r:FireServer(a) end)
end

local function clothesAction(a, v)
    local r = getClothesRemote()
    if not r then return false, "1Clothe1s missing" end
    return pcall(function() r:FireServer(a, v) end)
end

local function playCarMusic(id)
    local r = getCarMusicRemote()
    if not r then return false, "1Player1sCa1r missing" end
    return pcall(function() r:FireServer("PickingCarMusicText", tostring(id)) end)
end

local function giveJob(a, b)
    local r = getJobRemote()
    if not r then return false, "1Jo1b missing" end
    return pcall(function() r:FireServer("GiveJobUIMenu", a, b, true) end)
end

local function giveHousePermission(houseNumber)
    local trig = getPlayerTrigRemote()
    if not trig then return false, "PlayerTrigEvent missing" end
    local ok, err = pcall(function()
        trig:FireServer("GivePermissionLoopToServer", LP, houseNumber)
    end)
    if not ok then return false, tostring(err) end
    return true
end

local function copyBodyColors(target)
    if not target then return false, "no target" end
    local ok, info = pcall(function() return Players:GetCharacterAppearanceInfoAsync(target.UserId) end)
    if not ok or not info then return false, "appearance fetch failed" end
    local myChar = char()
    if not myChar then return false, "no character" end
    local myBC = myChar:FindFirstChild("BodyColors")
    if not myBC then return false, "no BodyColors" end
    local b = info.bodyColors
    if not b then return false, "no colors in info" end
    pcall(function()
        if b.headColor3 then myBC.HeadColor3 = b.headColor3 end
        if b.leftArmColor3 then myBC.LeftArmColor3 = b.leftArmColor3 end
        if b.rightArmColor3 then myBC.RightArmColor3 = b.rightArmColor3 end
        if b.leftLegColor3 then myBC.LeftLegColor3 = b.leftLegColor3 end
        if b.rightLegColor3 then myBC.RightLegColor3 = b.rightLegColor3 end
        if b.torsoColor3 then myBC.TorsoColor3 = b.torsoColor3 end
    end)
    return true
end

local function copyFullAvatar(target)
    if not target then return false, "no target" end
    local ok, info = pcall(function() return Players:GetCharacterAppearanceInfoAsync(target.UserId) end)
    if not ok or not info then return false, "appearance fetch failed" end
    local assets = info.assets
    if not assets then return false, "no assets" end
    local applied = 0
    for _, a in ipairs(assets) do
        if a.id then
            local ok2 = wearItem(a.id)
            if ok2 then applied = applied + 1 end
            task.wait(0.08)
        end
    end
    task.wait(0.3)
    refreshCharacter()
    return true, applied
end

local shellGui = Instance.new("ScreenGui")
shellGui.Name = "APEX_Shell"
shellGui.ResetOnSpawn = false
shellGui.DisplayOrder = 200
shellGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
shellGui.Parent = HOST

local activeToasts = {}
local function repositionToasts()
    for i, t in ipairs(activeToasts) do
        if t and t.Parent then
            Tween:Create(t, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Position = UDim2.new(1, -274, 0, 12 + (i - 1) * 58)
            }):Play()
        end
    end
end

local function toast(title, body, col, dur)
    local t = Instance.new("Frame")
    t.Size = UDim2.new(0, 260, 0, 52)
    t.Position = UDim2.new(1, 290, 0, 12)
    t.BackgroundColor3 = C.bg2
    t.BorderSizePixel = 0
    t.ZIndex = 30
    t.Parent = shellGui
    Instance.new("UICorner", t).CornerRadius = UDim.new(0, 10)
    local st = Instance.new("UIStroke")
    st.Color = col or C.accent
    st.Thickness = 1.2
    st.Transparency = 0.2
    st.Parent = t
    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(0, 3, 1, -14)
    bar.Position = UDim2.new(0, 7, 0, 7)
    bar.BackgroundColor3 = col or C.accent
    bar.BorderSizePixel = 0
    bar.Parent = t
    Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)
    local tl = Instance.new("TextLabel")
    tl.Size = UDim2.new(1, -28, 0, 18)
    tl.Position = UDim2.new(0, 16, 0, 6)
    tl.BackgroundTransparency = 1
    tl.Text = title or ""
    tl.TextColor3 = C.text
    tl.TextSize = 12
    tl.Font = Enum.Font.GothamBold
    tl.TextXAlignment = Enum.TextXAlignment.Left
    tl.Parent = t
    local bl = Instance.new("TextLabel")
    bl.Size = UDim2.new(1, -28, 0, 16)
    bl.Position = UDim2.new(0, 16, 0, 26)
    bl.BackgroundTransparency = 1
    bl.Text = body or ""
    bl.TextColor3 = C.textDim
    bl.TextSize = 10
    bl.Font = Enum.Font.Gotham
    bl.TextXAlignment = Enum.TextXAlignment.Left
    bl.TextTruncate = Enum.TextTruncate.AtEnd
    bl.Parent = t

    table.insert(activeToasts, 1, t)
    if #activeToasts > 5 then
        local old = table.remove(activeToasts)
        if old then pcall(function() old:Destroy() end) end
    end
    repositionToasts()

    task.delay(dur or 3.5, function()
        for i, f in ipairs(activeToasts) do
            if f == t then
                table.remove(activeToasts, i)
                break
            end
        end
        if t and t.Parent then
            Tween:Create(t, TweenInfo.new(0.18), { Position = UDim2.new(1, 290, 0, t.Position.Y.Offset) }):Play()
            task.wait(0.2)
            pcall(function() t:Destroy() end)
        end
        repositionToasts()
    end)
end

local function logKill(msg)
    table.insert(S.killLog, 1, string.format("[%s] %s", os.date("%H:%M:%S"), msg))
    if #S.killLog > 12 then table.remove(S.killLog) end
    print("[APEX] " .. msg)
end

local function killGiveCouch(target)
    if not target or not target.Character then logKill("M1: invalid target") return false end
    local tHRP = target.Character:FindFirstChild("HumanoidRootPart")
    local tHum = target.Character:FindFirstChildOfClass("Humanoid")
    if not tHRP or not tHum then logKill("M1: target no parts") return false end
    local trig = getPlayerTrigRemote()
    if not trig then logKill("M1: PlayerTrigEvent missing") return false end
    pcall(function() trig:FireServer("ToolGiveToServer", target, "Couch") end)
    task.wait(0.6)
    local startHP = tHum.Health
    local endTime = tick() + 8
    local cd
    for _, d in ipairs(target.Character:GetDescendants()) do
        if d:IsA("ClickDetector") then cd = d break end
    end
    while tick() < endTime do
        if not tHRP.Parent or tHum.Health <= 0 then
            logKill(string.format("M1 %s: %.0f->%.0f OK", target.Name, startHP, tHum.Health))
            return true
        end
        if cd then pcall(function() fireclickdetector(cd, 1, 1, tHRP.Position) end) end
        task.wait(0.15)
    end
    return false
end

local function killSelfCouchVoid(target, interval)
    if not target or not target.Character then logKill("M2: invalid target") return false end
    local tHRP = target.Character:FindFirstChild("HumanoidRootPart")
    local tHum = target.Character:FindFirstChildOfClass("Humanoid")
    if not tHRP or not tHum then logKill("M2: target no parts") return false end
    local lc = char()
    local lHRP = lc and lc:FindFirstChild("HumanoidRootPart")
    local lHum = lc and lc:FindFirstChildOfClass("Humanoid")
    if not lHRP or not lHum then logKill("M2: local parts missing") return false end
    local ok, err = giveSelfTool("Couch")
    if not ok then logKill("M2: PickingTools failed - " .. tostring(err)) return false end
    local couch = waitForTool("Couch", 1.0)
    if couch then
        pcall(function() lHum:EquipTool(couch) end)
    else
        logKill("M2: Couch not found after spawn") return false
    end
    task.wait(0.25)
    local startHP = tHum.Health
    local endTime = tick() + 8
    local sitDetected = false
    while tick() < endTime do
        if not tHRP.Parent or tHum.Health <= 0 then
            logKill(string.format("M2 %s: %.0f->%.0f (died during TP)", target.Name, startHP, tHum.Health))
            return true
        end
        pcall(function() lHRP.CFrame = tHRP.CFrame end)
        task.wait(interval or 0.03)
        if tHum.SeatPart then
            sitDetected = true
            break
        end
    end
    if not sitDetected then logKill("M2: target never sat (timeout)") return false end
    task.wait(0.05)
    pcall(function() tHRP.CFrame = S.zeroPos end)
    task.wait(0.08)
    pcall(function() tHRP.CFrame = S.voidPos end)
    task.wait(0.1)
    pcall(function() lHRP.CFrame = S.voidPos end)
    task.wait(0.5)
    if not tHRP.Parent or tHum.Health <= 0 then
        logKill(string.format("M2 %s: %.0f->%.0f OK", target.Name, startHP, tHum.Health))
        return true
    end
    return false
end

local function cleanupFly()
    local r = hrp()
    if r then
        for _, n in ipairs({"APEX_Vel", "APEX_Gyro"}) do
            local o = r:FindFirstChild(n)
            if o then pcall(function() o:Destroy() end) end
        end
    end
    local h = hum()
    if h then
        pcall(function()
            h.PlatformStand = false
            h.AutoRotate = true
        end)
    end
    for k in pairs(S.padHold) do S.padHold[k] = false end
end

local function syncPlayerFly()
    if not S.fly then
        setLoop("fly", false)
        cleanupFly()
        return
    end
    setLoop("fly", true, RunService.Heartbeat, function()
        if not S.fly then return end
        local r, h = hrp(), hum()
        if not r or not h then return end
        local bv = r:FindFirstChild("APEX_Vel")
        local bg = r:FindFirstChild("APEX_Gyro")
        if not bv then
            bv = Instance.new("BodyVelocity")
            bv.Name = "APEX_Vel"
            bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
            bv.Parent = r
        end
        if not bg then
            bg = Instance.new("BodyGyro")
            bg.Name = "APEX_Gyro"
            bg.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
            bg.P = 1e4
            bg.Parent = r
        end
        local dir = Vector3.zero
        if not isTyping() then
            local md = h.MoveDirection
            if md and md.Magnitude > 0.05 then
                dir = Vector3.new(md.X, 0, md.Z)
                if dir.Magnitude > 0 then dir = dir.Unit end
            end
            local cam = workspace.CurrentCamera
            if dir.Magnitude < 0.05 and cam then
                if UIS:IsKeyDown(Enum.KeyCode.W) or S.padHold.f then dir = dir + cam.CFrame.LookVector end
                if UIS:IsKeyDown(Enum.KeyCode.S) or S.padHold.b then dir = dir - cam.CFrame.LookVector end
                if UIS:IsKeyDown(Enum.KeyCode.A) or S.padHold.l then dir = dir - cam.CFrame.RightVector end
                if UIS:IsKeyDown(Enum.KeyCode.D) or S.padHold.r then dir = dir + cam.CFrame.RightVector end
                if dir.Magnitude > 0 then dir = Vector3.new(dir.X, 0, dir.Z) end
                if dir.Magnitude > 0 then dir = dir.Unit end
            end
        end
        local vy = 0
        if not isTyping() then
            if UIS:IsKeyDown(Enum.KeyCode.Space) or S.padHold.u then vy = vy + 1 end
            if UIS:IsKeyDown(Enum.KeyCode.LeftControl) or S.padHold.d then vy = vy - 1 end
        end
        bv.Velocity = dir * S.flySpd + Vector3.new(0, vy * S.flySpd, 0)
        local cam = workspace.CurrentCamera
        if cam then bg.CFrame = CFrame.new(Vector3.zero, Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)) + cam.CFrame.Position - cam.CFrame.Position end
        if cam then bg.CFrame = CFrame.lookAt(r.Position, r.Position + Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)) end
        h.PlatformStand = false
        h.AutoRotate = false
    end)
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
        local c = char()
        if not c then return end
        local h = c:FindFirstChildOfClass("Humanoid")
        local seat = h and h.SeatPart
        if not seat then
            if S.carRoot then
                local bv = S.carRoot:FindFirstChild("APEX_CarVel")
                if bv then pcall(function() bv:Destroy() end) end
                S.carRoot = nil
            end
            return
        end
        local root = seat.AssemblyRootPart or seat.Parent
        if not root or not root:IsA("BasePart") then
            root = seat
        end
        S.carRoot = root
        local bv = root:FindFirstChild("APEX_CarVel")
        if not bv then
            bv = Instance.new("BodyVelocity")
            bv.Name = "APEX_CarVel"
            bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
            bv.Parent = root
        end
        local dir = Vector3.zero
        local cam = workspace.CurrentCamera
        if not isTyping() then
            local th = 0
            local st = 0
            pcall(function()
                th = seat.ThrottleFloat ~= 0 and seat.ThrottleFloat or (seat.Throttle or 0)
                st = seat.SteerFloat ~= 0 and seat.SteerFloat or (seat.Steer or 0)
            end)
            if math.abs(th) > 0.05 or math.abs(st) > 0.05 then
                if cam then
                    local fwd = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
                    local right = Vector3.new(cam.CFrame.RightVector.X, 0, cam.CFrame.RightVector.Z)
                    if fwd.Magnitude > 0 then fwd = fwd.Unit end
                    if right.Magnitude > 0 then right = right.Unit end
                    dir = fwd * th + right * st
                end
            else
                local md = h and h.MoveDirection
                if md and md.Magnitude > 0.05 then
                    dir = Vector3.new(md.X, 0, md.Z)
                end
                if dir.Magnitude < 0.05 then
                    local vel = root.AssemblyLinearVelocity
                    local flat = Vector3.new(vel.X, 0, vel.Z)
                    if flat.Magnitude > 3 and cam then
                        local look = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
                        if look.Magnitude > 0 then
                            look = look.Unit
                            local dot = flat.Unit:Dot(look)
                            if math.abs(dot) > 0.2 then
                                dir = flat.Unit
                            end
                        end
                    end
                end
            end
            if dir.Magnitude > 0 then dir = dir.Unit end
        end
        local vy = 0
        if not isTyping() then
            if UIS:IsKeyDown(Enum.KeyCode.Space) or S.padHold.u then vy = vy + 1 end
            if UIS:IsKeyDown(Enum.KeyCode.LeftControl) or S.padHold.d then vy = vy - 1 end
        end
        bv.Velocity = dir * S.carSpd + Vector3.new(0, vy * S.carSpd, 0)
    end)
end

local function buildFlyPad()
    if S.flyPadGui and S.flyPadGui.Parent then
        S.flyPadGui:Destroy()
    end
    local gui = Instance.new("ScreenGui")
    gui.Name = "APEX_FlyPad"
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 190
    gui.Parent = HOST
    S.flyPadGui = gui

    local root = Instance.new("Frame")
    root.Name = "Pad"
    root.Size = UDim2.new(0, 210, 0, 110)
    root.Position = UDim2.new(0, 20, 0.5, -150)
    root.BackgroundColor3 = Color3.fromRGB(18, 18, 20)
    root.BorderSizePixel = 0
    root.Active = true
    root.Draggable = true
    root.Visible = false
    root.Parent = gui
    Instance.new("UICorner", root).CornerRadius = UDim.new(0, 4)
    local st = Instance.new("UIStroke")
    st.Color = Color3.fromRGB(55, 55, 62)
    st.Thickness = 1
    st.Parent = root

    local grid = Instance.new("UIGridLayout")
    grid.CellSize = UDim2.new(0.2, -2, 0.32, -2)
    grid.CellPadding = UDim2.new(0, 2, 0, 2)
    grid.SortOrder = Enum.SortOrder.LayoutOrder
    grid.Parent = root

    local function mkBtn(order, text, col, fn)
        local b = Instance.new("TextButton")
        b.LayoutOrder = order
        b.BackgroundColor3 = Color3.fromRGB(28, 28, 32)
        b.BorderSizePixel = 0
        b.Text = text
        b.TextColor3 = col or C.red
        b.TextSize = 16
        b.Font = Enum.Font.GothamBold
        b.AutoButtonColor = true
        b.Parent = root
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 4)
        b.MouseButton1Click:Connect(function() pcall(fn) end)
        return b
    end

    local function mkSpan(order, span, text, col)
        local f = Instance.new("Frame")
        f.LayoutOrder = order
        f.BackgroundColor3 = Color3.fromRGB(24, 24, 28)
        f.BorderSizePixel = 0
        f.Parent = root
        Instance.new("UICorner", f).CornerRadius = UDim.new(0, 4)
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, 0, 1, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = text
        lbl.TextColor3 = col or C.red
        lbl.TextSize = 12
        lbl.Font = Enum.Font.GothamBold
        lbl.TextScaled = true
        lbl.Parent = f
        return f, lbl
    end

    mkBtn(1, "X", C.red, function()
        S.fly = false
        S.carFly = false
        syncPlayerFly()
        syncCarFly()
    end)
    mkBtn(2, "-", C.red, function()
        S.flySpd = math.max(10, S.flySpd - 10)
        S.carSpd = math.max(10, S.carSpd - 10)
        S.speedText = tostring(math.floor(S.flySpd / 10))
    end)
    local nameLbl = Instance.new("TextLabel")
    nameLbl.LayoutOrder = 3
    nameLbl.Size = UDim2.new(0.6, -4, 0.32, -2)
    nameLbl.BackgroundTransparency = 1
    nameLbl.Text = "APEX Fly"
    nameLbl.TextColor3 = C.red
    nameLbl.TextSize = 11
    nameLbl.Font = Enum.Font.GothamBold
    nameLbl.TextScaled = true
    nameLbl.Parent = root

    mkBtn(4, "↑", C.red, function() S.padHold.u = true task.delay(0.25, function() S.padHold.u = false end) end)
    mkBtn(5, "+", C.red, function()
        S.flySpd = math.min(300, S.flySpd + 10)
        S.carSpd = math.min(300, S.carSpd + 10)
        S.speedText = tostring(math.floor(S.flySpd / 10))
    end)
    mkBtn(6, "↓", C.red, function() S.padHold.d = true task.delay(0.25, function() S.padHold.d = false end) end)
    mkBtn(7, "-", C.red, function()
        S.flySpd = math.max(10, S.flySpd - 10)
        S.carSpd = math.max(10, S.carSpd - 10)
        S.speedText = tostring(math.floor(S.flySpd / 10))
    end)
    local spdBox, spdLbl = mkSpan(8, 1, tostring(math.floor(S.flySpd / 10)), C.red)
    S.flyPadSpeedLbl = spdLbl
    local flyBtn = mkBtn(9, "Fly", C.accent, function()
        S.fly = not S.fly
        syncPlayerFly()
        if S.fly then
            S.flyPadSpeedLbl.Text = tostring(math.floor(S.flySpd / 10))
        end
    end)
    flyBtn.TextColor3 = C.accent

    local gridFix = Instance.new("UIGridLayout")
    gridFix.CellSize = UDim2.new(0.19, -1, 0.3, -1)
    gridFix.CellPadding = UDim2.new(0, 2, 0, 2)
    gridFix.SortOrder = Enum.SortOrder.LayoutOrder
    grid:Destroy()
    gridFix.Parent = root
    nameLbl.Size = UDim2.new(0, 0, 0, 0)
    nameLbl.Visible = false
end

buildFlyPad()

local Window = Airflow:CreateWindow({
    Name = "APEX HUB",
    LoadingSubtitle = LP.Name,
    Icon = "crown",
    ToggleUIKeybind = "RightShift",
    ConfigurationSaving = { Enabled = false },
    Home = { Tier = "Free", Stats = { "Players", "FPS", "Ping" }, SupportedExecutors = { "Potassium", "Delta", "Codex" } },
})

local PlayerTab = Window:CreateTab({ Name = "Player", Icon = "user", Desc = "Movement and physics" })
local TeleportTab = Window:CreateTab({ Name = "Teleport", Icon = "map-pin", Desc = "Locations" })
local VisualsTab = Window:CreateTab({ Name = "Visuals", Icon = "eye", Desc = "ESP and shaders" })
local TrollTab = Window:CreateTab({ Name = "Troll", Icon = "smile", Desc = "Follow, size, tools" })
local KillTab = Window:CreateTab({ Name = "Kill", Icon = "target", Desc = "Kill methods" })
local AvatarTab = Window:CreateTab({ Name = "Avatar", Icon = "users", Desc = "Skins, items, copy avatar" })
local HouseTab = Window:CreateTab({ Name = "House", Icon = "home", Desc = "House controls" })
local MusicTab = Window:CreateTab({ Name = "Music", Icon = "music", Desc = "Car music" })
local ProtectionTab = Window:CreateTab({ Name = "Protection", Icon = "shield", Desc = "Anti systems" })
local MiscTab = Window:CreateTab({ Name = "Misc", Icon = "settings", Desc = "Server and jobs" })

local MoveBox = PlayerTab:AddLeftGroupbox({ Name = "Movement", Icon = "move" })
local FlyBox = PlayerTab:AddRightGroupbox({ Name = "Fly / Camera", Icon = "wind" })

MoveBox:CreateSlider({ Name = "Speed", Range = { 16, 250 }, Increment = 1, Suffix = " studs", CurrentValue = S.spd,
    Callback = function(v)
        S.spd = v
        S.speed = true
        setLoop("phys", true, RunService.Heartbeat, function()
            local h = hum()
            if h then h.WalkSpeed = S.spd end
        end)
    end })
MoveBox:CreateSlider({ Name = "JumpPower", Range = { 50, 400 }, Increment = 1, Suffix = " studs", CurrentValue = S.jmp,
    Callback = function(v)
        S.jmp = v
        S.jump = true
        if not S.antiJump then
            setLoop("physj", true, RunService.Heartbeat, function()
                local h = hum()
                if h then h.UseJumpPower = true h.JumpPower = S.jmp end
            end)
        end
    end })
MoveBox:CreateToggle({ Name = "Infinite Jump", Flag = "infjump", CurrentValue = S.infJump, Callback = function(v) S.infJump = v end })
MoveBox:CreateToggle({ Name = "Noclip", Flag = "noclip", CurrentValue = S.noclip, Callback = function(v)
    S.noclip = v
    if S.noclipConn then pcall(function() S.noclipConn:Disconnect() end) S.noclipConn = nil end
    if not v then
        local c = char()
        if c then
            for _, p in ipairs(c:GetDescendants()) do
                if p:IsA("BasePart") then pcall(function() p.CanCollide = true end) end
            end
        end
        return
    end
    S.noclipConn = RunService.Stepped:Connect(function()
        if not S.noclip then return end
        local c = char()
        if not c then return end
        for _, p in ipairs(c:GetDescendants()) do
            if p:IsA("BasePart") and p.CanCollide then pcall(function() p.CanCollide = false end) end
        end
    end)
    addConn(S.noclipConn)
end })
MoveBox:CreateToggle({ Name = "Anti-AFK", Flag = "antiafk", CurrentValue = S.antiAfk, Callback = function(v) S.antiAfk = v end })
MoveBox:CreateButton({ Name = "Reset Movement", Callback = function()
    S.speed = false
    S.jump = false
    S.spd = 16
    S.jmp = 50
    setLoop("phys", false)
    setLoop("physj", false)
    local h = hum()
    if h then h.WalkSpeed = 16 h.UseJumpPower = true h.JumpPower = 50 end
    toast("Reset", "Movement restored", C.ok)
end })

FlyBox:CreateSlider({ Name = "Fly Speed", Range = { 10, 250 }, Increment = 1, Suffix = " studs", CurrentValue = S.flySpd,
    Callback = function(v)
        S.flySpd = v
        if S.flyPadSpeedLbl then S.flyPadSpeedLbl.Text = tostring(math.floor(v / 10)) end
    end })
FlyBox:CreateToggle({ Name = "Fly Mode", Flag = "fly", CurrentValue = S.fly, Callback = function(v)
    S.fly = v
    if S.flyPadGui then
        for _, ch in ipairs(S.flyPadGui:GetChildren()) do
            if ch:IsA("Frame") then ch.Visible = v end
        end
    end
    syncPlayerFly()
    if v then toast("Fly", "Move with joystick / WASD", C.ok) end
end })
FlyBox:CreateToggle({ Name = "Car Fly", Flag = "carfly", CurrentValue = S.carFly, Callback = function(v)
    S.carFly = v
    syncCarFly()
    if v then toast("Car Fly", "Drive controls to fly car", C.ok) end
end })
FlyBox:CreateSlider({ Name = "Car Speed", Range = { 20, 250 }, Increment = 1, Suffix = " studs", CurrentValue = S.carSpd,
    Callback = function(v) S.carSpd = v end })
FlyBox:CreateButton({ Name = "Show Fly Pad", Callback = function()
    if S.flyPadGui then
        for _, ch in ipairs(S.flyPadGui:GetChildren()) do
            if ch:IsA("Frame") then ch.Visible = not ch.Visible end
        end
    end
end })
FlyBox:CreateToggle({ Name = "Freecam", Flag = "freecam", CurrentValue = S.freecam, Callback = function(v)
    S.freecam = v
    local cam = workspace.CurrentCamera
    if not v then
        setLoop("freecam", false)
        local h = hum()
        if h and cam then pcall(function() cam.CameraType = Enum.CameraType.Custom cam.CameraSubject = h end) end
        return
    end
    if not cam then return end
    cam.CameraType = Enum.CameraType.Scriptable
    local cf = cam.CFrame
    setLoop("freecam", true, RunService.Heartbeat, function(dt)
        if isTyping() then return end
        local mv = Vector3.zero
        if UIS:IsKeyDown(Enum.KeyCode.W) then mv = mv + cf.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.S) then mv = mv - cf.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.A) then mv = mv - cf.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then mv = mv + cf.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then mv = mv + Vector3.new(0, 1, 0) end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then mv = mv - Vector3.new(0, 1, 0) end
        cf = cf + mv * S.camSpd * dt
        cam.CFrame = cf
    end)
end })
FlyBox:CreateSlider({ Name = "Freecam Speed", Range = { 5, 150 }, Increment = 1, Suffix = " studs", CurrentValue = S.camSpd,
    Callback = function(v) S.camSpd = v end })

local function tpTo(x, y, z, name)
    local r = hrp()
    if r then
        r.CFrame = CFrame.new(x, y, z)
        toast("TP", name or "Done", C.ok)
    end
end

local TPLoc = TeleportTab:AddLeftGroupbox({ Name = "Locations", Icon = "map-pin" })
TPLoc:CreateButton({ Name = "Spawn", Callback = function() tpTo(4, 4, 2, "Spawn") end })
TPLoc:CreateButton({ Name = "Hospital", Callback = function() tpTo(-309, 4, 71, "Hospital") end })
TPLoc:CreateButton({ Name = "Criminal Base", Callback = function() tpTo(-119, -28, 235, "Criminal") end })
TPLoc:CreateButton({ Name = "Agency Base", Callback = function() tpTo(178, 3, -427, "Agency") end })
TPLoc:CreateButton({ Name = "Portal Agency", Callback = function() tpTo(672, 4, -296, "Portal") end })
TPLoc:CreateButton({ Name = "Brookhaven Electric", Callback = function() tpTo(236, 4, 829, "Electric") end })
TPLoc:CreateButton({ Name = "Above School", Callback = function() tpTo(-370, 50, 173, "School") end })
TPLoc:CreateButton({ Name = "Above Hotel", Callback = function() tpTo(233, 38, 214, "Hotel") end })
TPLoc:CreateButton({ Name = "Inside Apartment", Callback = function() tpTo(-8, 20, -161, "Apartment") end })
TPLoc:CreateButton({ Name = "Top of Mall", Callback = function() tpTo(144, 41, -148, "Mall") end })
TPLoc:CreateButton({ Name = "Mountain", Callback = function() tpTo(-670, 251, 765, "Mountain") end })
TPLoc:CreateButton({ Name = "Bank Interior", Callback = function() tpTo(-6, 18, 269, "Bank") end })

local TPSec = TeleportTab:AddRightGroupbox({ Name = "Secrets + Player", Icon = "key" })
TPSec:CreateButton({ Name = "Secret Location (Void)", Callback = function() tpTo(505, -75, 143, "Void") end })
TPSec:CreateButton({ Name = "Secret 1", Callback = function() tpTo(223, -38, -153, "S1") end })
TPSec:CreateButton({ Name = "Secret 2 (Mansion)", Callback = function() tpTo(-350, 45, -124, "Mansion") end })
TPSec:CreateButton({ Name = "Secret 3 (Police)", Callback = function() tpTo(-151, 22, 8, "Police") end })
TPSec:CreateButton({ Name = "Secret Workshop", Callback = function() tpTo(0, 4, -495, "Workshop") end })
TPSec:CreateButton({ Name = "Limbo Platform", Callback = function() tpTo(17, -28, -61, "Limbo") end })
TPSec:CreateButton({ Name = "Under Boat", Callback = function() tpTo(-108, 0, 873, "Boat") end })
TPSec:CreateButton({ Name = "Billboard 1", Callback = function() tpTo(-242, 89, -549, "BB1") end })
TPSec:CreateButton({ Name = "Save Position", Callback = function()
    local r = hrp()
    if r then S.savedPos = r.CFrame toast("Saved", "Position stored", C.ok) end
end })
TPSec:CreateButton({ Name = "TP to Saved", Callback = function()
    local r = hrp()
    if r and S.savedPos then r.CFrame = S.savedPos toast("TP", "Back", C.ok)
    else toast("TP", "No saved", C.warn) end
end })

local targetDropdown
local function refreshTargetDropdown()
    if not targetDropdown then return end
    local opts = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then table.insert(opts, p.Name) end
    end
    if #opts == 0 then opts = {"(none)"} end
    pcall(function()
        if targetDropdown.SetOptions then targetDropdown:SetOptions(opts) end
    end)
end
targetDropdown = TPSec:CreateDropdown({ Name = "Select Target", Options = {"(none)"}, CurrentOption = {"(none)"},
    Callback = function(v)
        local name = type(v) == "table" and v[1] or v
        S.target = Players:FindFirstChild(tostring(name))
    end })
refreshTargetDropdown()
addConn(Players.PlayerAdded:Connect(function() task.delay(0.5, refreshTargetDropdown) end))

TPSec:CreateButton({ Name = "TP to Target", Callback = function()
    local t = S.target
    local r, tr = hrp(), t and t.Character and t.Character:FindFirstChild("HumanoidRootPart")
    if r and tr then r.CFrame = tr.CFrame * CFrame.new(0, 0, 4) toast("TP", "To " .. t.Name, C.ok)
    else toast("TP", "Select target first", C.warn) end
end })

local clearESP
local function espRemove(p)
    local b = S.espCache[p]
    if b then pcall(function() b:Destroy() end) S.espCache[p] = nil end
end
clearESP = function()
    for p in pairs(S.espCache) do espRemove(p) end
end
local function syncESP()
    if not S.esp then clearESP() setLoop("esp", false) return end
    setLoop("esp", true, RunService.Heartbeat, function()
        if os.clock() - S.espT < 0.3 then return end
        S.espT = os.clock()
        local r = hrp()
        local pos = r and r.Position
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP and p.Character then
                local hd = p.Character:FindFirstChild("Head")
                local b = S.espCache[p]
                if b and (not b.Parent or b.Adornee ~= hd) then
                    pcall(function() b:Destroy() end)
                    S.espCache[p] = nil
                    b = nil
                end
                if hd and not b then
                    local bb = Instance.new("BillboardGui")
                    bb.Adornee = hd
                    bb.Size = UDim2.new(0, 150, 0, 32)
                    bb.StudsOffset = Vector3.new(0, 3.2, 0)
                    bb.AlwaysOnTop = true
                    bb.Parent = hd
                    local card = Instance.new("Frame")
                    card.Size = UDim2.new(1, 0, 1, 0)
                    card.BackgroundColor3 = C.bg2
                    card.BackgroundTransparency = 0.15
                    card.BorderSizePixel = 0
                    card.Parent = bb
                    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 6)
                    local st = Instance.new("UIStroke")
                    st.Color = S.espCol
                    st.Thickness = 1.2
                    st.Parent = card
                    local l = Instance.new("TextLabel")
                    l.Size = UDim2.new(1, -8, 1, 0)
                    l.Position = UDim2.new(0, 4, 0, 0)
                    l.BackgroundTransparency = 1
                    l.Text = p.Name
                    l.TextColor3 = S.espCol
                    l.TextSize = 12
                    l.Font = Enum.Font.GothamBold
                    l.TextScaled = true
                    l.Parent = card
                    S.espCache[p] = bb
                    b = bb
                end
                if b and hd and pos then
                    local d = math.floor((hd.Position - pos).Magnitude)
                    local card = b:FindFirstChildOfClass("Frame")
                    local l = card and card:FindFirstChildOfClass("TextLabel")
                    if l then l.Text = p.Name .. "  |  " .. d .. "m" end
                end
            end
        end
    end)
end

local ESPBox = VisualsTab:AddLeftGroupbox({ Name = "ESP", Icon = "eye" })
local EnvBox = VisualsTab:AddRightGroupbox({ Name = "Environment", Icon = "sun" })
ESPBox:CreateToggle({ Name = "ESP Players", Flag = "esp", CurrentValue = S.esp, Callback = function(v) S.esp = v syncESP() end })
ESPBox:CreateButton({ Name = "Color: Red", Callback = function() S.espCol = Color3.fromRGB(255, 80, 80) if S.esp then clearESP() syncESP() end end })
ESPBox:CreateButton({ Name = "Color: Green", Callback = function() S.espCol = Color3.fromRGB(80, 255, 80) if S.esp then clearESP() syncESP() end end })
ESPBox:CreateButton({ Name = "Color: Blue", Callback = function() S.espCol = Color3.fromRGB(80, 130, 255) if S.esp then clearESP() syncESP() end end })

EnvBox:CreateToggle({ Name = "Fullbright", Flag = "fullbright", CurrentValue = S.fullbright, Callback = function(v)
    S.fullbright = v
    if v then
        pcall(function()
            Light.Ambient = Color3.new(1, 1, 1)
            Light.OutdoorAmbient = Color3.new(1, 1, 1)
            Light.Brightness = 2
        end)
    else
        pcall(function()
            Light.Ambient = S.origAmbient
            Light.OutdoorAmbient = S.origOutdoor
            Light.Brightness = S.origBrightness
        end)
    end
end })
EnvBox:CreateToggle({ Name = "Shaders", Flag = "shaders", CurrentValue = S.shaders, Callback = function(v)
    S.shaders = v
    local cc = Light:FindFirstChild("APEX_CC")
    local bl = Light:FindFirstChild("APEX_BL")
    if v then
        if not cc then
            cc = Instance.new("ColorCorrectionEffect")
            cc.Name = "APEX_CC"
            cc.Parent = Light
        end
        cc.Contrast = 0.25
        cc.Saturation = 0.25
        cc.Brightness = 0.04
        if not bl then
            bl = Instance.new("BloomEffect")
            bl.Name = "APEX_BL"
            bl.Parent = Light
        end
        bl.Intensity = 0.6
        bl.Size = 24
    else
        if cc then cc:Destroy() end
        if bl then bl:Destroy() end
    end
end })
EnvBox:CreateToggle({ Name = "FPS Booster", Flag = "fpsboost", CurrentValue = S.fpsBoost, Callback = function(v)
    S.fpsBoost = v
    if v then
        S.fpsDisabled = {}
        local list = workspace:GetDescendants()
        for i = 1, #list do
            local d = list[i]
            if (d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Smoke") or d:IsA("Fire") or d:IsA("Sparkles") or d:IsA("Light")) and d.Enabled then
                S.fpsDisabled[d] = true
                pcall(function() d.Enabled = false end)
            end
            if i % 500 == 0 then task.wait() end
        end
        pcall(function()
            Light.GlobalShadows = false
            settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
        end)
    else
        for inst, prop in pairs(S.fpsDisabled) do
            pcall(function() if inst and inst.Parent then inst.Enabled = prop end end)
        end
        table.clear(S.fpsDisabled)
        pcall(function()
            Light.GlobalShadows = true
            settings().Rendering.QualityLevel = Enum.QualityLevel.Automatic
        end)
    end
end })
EnvBox:CreateToggle({ Name = "Invisible (Local)", Flag = "inv", CurrentValue = S.inv, Callback = function(v)
    S.inv = v
    local c = char()
    if not c then return end
    for _, d in ipairs(c:GetDescendants()) do
        if d:IsA("BasePart") or d:IsA("Decal") then
            pcall(function() d.LocalTransparencyModifier = v and 1 or 0 end)
        end
    end
end })
EnvBox:CreateToggle({ Name = "Rainbow Self", Flag = "rainbow", CurrentValue = S.rainbow, Callback = function(v)
    S.rainbow = v
    setLoop("rainbow", v, RunService.Heartbeat, function()
        local c = char()
        if not c then return end
        if os.clock() - S.rainT < 0.1 then return end
        S.rainT = os.clock()
        local col = Color3.fromHSV((os.clock() * 0.3) % 1, 1, 1)
        for _, d in ipairs(c:GetDescendants()) do
            if d:IsA("BasePart") then pcall(function() d.Color = col end) end
        end
    end)
end })

local FollowBox = TrollTab:AddLeftGroupbox({ Name = "Follow Target", Icon = "user" })
local SizeBox = TrollTab:AddRightGroupbox({ Name = "Size + Tools", Icon = "maximize" })
FollowBox:CreateToggle({ Name = "View Target", Flag = "view", CurrentValue = S.view, Callback = function(v)
    S.view = v
    if v then
        setLoop("view", true, RunService.Heartbeat, function()
            local cam = workspace.CurrentCamera
            local t = S.target
            local th = t and t.Character and t.Character:FindFirstChildOfClass("Humanoid")
            if th and cam and cam.CameraSubject ~= th then
                cam.CameraSubject = th
                cam.CameraType = Enum.CameraType.Custom
            end
        end)
    else
        setLoop("view", false)
        local cam = workspace.CurrentCamera
        local h = hum()
        if cam and h then pcall(function() cam.CameraType = Enum.CameraType.Custom cam.CameraSubject = h end) end
    end
end })
FollowBox:CreateToggle({ Name = "Glue (Follow)", Flag = "glue", CurrentValue = S.glue, Callback = function(v)
    S.glue = v
    setLoop("glue", v, RunService.Heartbeat, function()
        local t = S.target
        if not t or not t.Character then return end
        local tr = t.Character:FindFirstChild("HumanoidRootPart")
        local r = hrp()
        if tr and r then r.CFrame = tr.CFrame * CFrame.new(0, 0, 2) end
    end)
end })
FollowBox:CreateToggle({ Name = "Headsit", Flag = "headsit", CurrentValue = S.headsit, Callback = function(v)
    S.headsit = v
    setLoop("head", v, RunService.Heartbeat, function()
        local t = S.target
        if not t or not t.Character then return end
        local head = t.Character:FindFirstChild("Head")
        local r = hrp()
        if head and r then r.CFrame = head.CFrame * CFrame.new(0, 2.4, 0) end
    end)
end })

SizeBox:CreateButton({ Name = "Stay Small", Callback = function() clothesAction("CharacterSizeDown", 4) toast("Size", "Small", C.ok) end })
SizeBox:CreateButton({ Name = "Back to Size", Callback = function() clothesAction("CharacterSizeUp", 1) toast("Size", "Normal", C.ok) end })
SizeBox:CreateButton({ Name = "Remove All Tools", Callback = function()
    local ok, n = removeAllTools()
    if ok then toast("Tools", "Removed " .. tostring(n) .. " tools", C.ok)
    else toast("Tools", tostring(n), C.bad) end
end })
SizeBox:CreateDropdown({
    Name = "House Number",
    Options = {"1","2","3","4","5","6","7","11","12","13","14","15","16","17","18","19","20","21","22","23","24","28","29","30","31","32","33","34","35","36","37"},
    CurrentOption = {"1"},
    Callback = function(v) S.selectedHouse = type(v) == "table" and v[1] or v end,
})
SizeBox:CreateButton({ Name = "Give House Permission", Callback = function()
    local ok, err = giveHousePermission(S.selectedHouse)
    if ok then toast("House", "Permission for #" .. S.selectedHouse, C.ok)
    else toast("House", tostring(err), C.bad) end
end })

local KillCtl = KillTab:AddLeftGroupbox({ Name = "Kill Control", Icon = "zap" })
local KillDbg = KillTab:AddRightGroupbox({ Name = "Debug", Icon = "terminal" })
KillCtl:CreateDropdown({
    Name = "Kill Method",
    Options = {"Self Couch + TP + Void", "Self Couch + TP + Void (Fast)", "Give Couch to Target"},
    CurrentOption = {"Self Couch + TP + Void"},
    Callback = function(v) S.killMethod = type(v) == "table" and v[1] or v logKill("Method: " .. S.killMethod) end,
})
KillCtl:CreateButton({ Name = "Kill Target", Callback = function()
    local t = S.target
    if not t then toast("Kill", "Select target first", C.warn) return end
    task.spawn(function()
        local ok
        if S.killMethod == "Give Couch to Target" then
            ok = killGiveCouch(t)
        elseif S.killMethod == "Self Couch + TP + Void (Fast)" then
            ok = killSelfCouchVoid(t, 0.01)
        else
            ok = killSelfCouchVoid(t, 0.03)
        end
        toast("Kill", ok and ("Killed " .. t.Name) or "Failed (check log)", ok and C.ok or C.bad)
    end)
end })
KillCtl:CreateButton({ Name = "Kill All", Callback = function()
    task.spawn(function()
        local fast = S.killMethod == "Self Couch + TP + Void (Fast)"
        local interval = fast and 0.01 or 0.03
        local n = 0
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP and p.Character then
                n = n + 1
                task.spawn(function()
                    if S.killMethod == "Give Couch to Target" then
                        killGiveCouch(p)
                    else
                        killSelfCouchVoid(p, interval)
                    end
                end)
                task.wait(0.5)
            end
        end
        if n > 0 then toast("Kill All", n .. " targets", C.bad) end
    end)
end })
KillCtl:CreateButton({ Name = "Void Target", Callback = function()
    local t = S.target
    if not t then toast("Void", "Select target first", C.warn) return end
    task.spawn(function() killSelfCouchVoid(t, 0.03) end)
end })
KillCtl:CreateButton({ Name = "Bring Target", Callback = function()
    local t = S.target
    if not t or not t.Character then toast("Bring", "Invalid target", C.warn) return end
    local tHRP = t.Character:FindFirstChild("HumanoidRootPart")
    local tHum = t.Character:FindFirstChildOfClass("Humanoid")
    if not tHRP or not tHum then toast("Bring", "Target no character", C.warn) return end
    local savedCF = tHRP.CFrame
    task.spawn(function()
        giveSelfTool("Couch")
        task.wait(0.4)
        local couch = waitForTool("Couch", 1.0)
        local lc = char()
        local lHum = lc and lc:FindFirstChildOfClass("Humanoid")
        if couch and lHum then pcall(function() lHum:EquipTool(couch) end) end
        task.wait(0.3)
        local lHRP = hrp()
        if not lHRP then return end
        local endTime = tick() + 8
        local sat = false
        while tick() < endTime do
            if tHum.Sit then sat = true break end
            if not tHRP.Parent then break end
            pcall(function() lHRP.CFrame = tHRP.CFrame end)
            task.wait(0.05)
        end
        if sat then
            toast("Bring", t.Name .. " sat", C.ok)
            task.wait(0.5)
            pcall(function()
                tHum.Sit = false
                tHum:ChangeState(Enum.HumanoidStateType.Jumping)
            end)
            task.wait(0.3)
            if tHRP.Parent then pcall(function() tHRP.CFrame = savedCF end) end
        else
            toast("Bring", "Did not sit", C.warn)
        end
    end)
end })
KillCtl:CreateButton({ Name = "TP to Target", Callback = function()
    local t = S.target
    local r = hrp()
    if t and t.Character and r then
        local tr = t.Character:FindFirstChild("HumanoidRootPart")
        if tr then r.CFrame = tr.CFrame * CFrame.new(0, 0, 4) end
    end
end })
KillCtl:CreateButton({ Name = "Kill Self", Callback = function()
    local h = hum()
    if h then h.Health = 0 end
end })
KillDbg:CreateButton({ Name = "Test Remotes", Callback = function()
    local results = {}
    for _, n in ipairs({"1Too1l","1Avata1rOrigina1l","1Updat1eAvata1r","1Playe1rTrigge1rEven1t","1Player1sHous1e","1Clea1rTool1s","1Jo1b"}) do
        local r = findRemote(n)
        table.insert(results, n .. ": " .. (r and "OK" or "MISSING"))
    end
    toast("Remotes", table.concat(results, " | "), C.accent, 8)
end })
KillDbg:CreateLabel({ Text = "Couch", UpdateRate = 2, Update = function()
    local bp = LP:FindFirstChild("Backpack")
    local c = char()
    local found = (bp and bp:FindFirstChild("Couch")) or (c and c:FindFirstChild("Couch"))
    return found and "Couch: in inventory" or "Couch: none"
end })
KillDbg:CreateLabel({ Text = "Log", UpdateRate = 1, Update = function()
    if #S.killLog == 0 then return "(no attempts)" end
    local lines = {}
    for i = 1, math.min(5, #S.killLog) do
        table.insert(lines, S.killLog[i])
    end
    local txt = table.concat(lines, "\n")
    if #txt > 350 then txt = txt:sub(1, 350) .. "..." end
    return txt
end })

local AvRefresh = AvatarTab:AddLeftGroupbox({ Name = "Refresh / Copy", Icon = "refresh-cw" })
local AvItems = AvatarTab:AddRightGroupbox({ Name = "Items", Icon = "shopping-bag" })
local AvChars = AvatarTab:AddLeftGroupbox({ Name = "Characters", Icon = "users" })
local AvHorror = AvatarTab:AddRightGroupbox({ Name = "Horror Skins", Icon = "ghost" })

AvRefresh:CreateButton({ Name = "Refresh Character", Callback = function()
    local ok, err = refreshCharacter()
    if ok then toast("Avatar", "Refreshed", C.ok) else toast("Avatar", tostring(err), C.bad) end
end })
AvRefresh:CreateButton({ Name = "Copy Body Colors", Callback = function()
    local t = S.target
    if not t then toast("Avatar", "Select target first (Teleport tab)", C.warn) return end
    local ok, err = copyBodyColors(t)
    if ok then toast("Avatar", "Colors from " .. t.Name, C.ok) else toast("Avatar", tostring(err), C.bad) end
end })
AvRefresh:CreateButton({ Name = "Copy Full Avatar", Callback = function()
    local t = S.target
    if not t then toast("Avatar", "Select target first", C.warn) return end
    local ok, res = copyFullAvatar(t)
    if ok then toast("Avatar", "Copied " .. tostring(res) .. " assets", C.ok)
    else toast("Avatar", tostring(res), C.bad) end
end })

local function itemBtn(label, id)
    AvItems:CreateButton({ Name = label, Callback = function()
        local ok, err = wearItem(id)
        if ok then toast("Avatar", label, C.ok) else toast("Avatar", tostring(err), C.bad) end
    end })
end
itemBtn("Dominus Frigidus", 48545806)
itemBtn("Dominus Infernus", 31101391)
itemBtn("Dominus Empyreus", 64444871)
itemBtn("Dominus Astra", 162067148)
itemBtn("Valk Violet", 1402432199)
itemBtn("Valk Emerald", 2830437685)
itemBtn("Valk Ice", 4390891467)
itemBtn("Valk Shine Time", 1180433861)

local function charBtn(label, parts, name)
    local ok, err = setCharacterChange(parts, name or "APEX")
    if ok then toast("Avatar", label, C.ok) else toast("Avatar", tostring(err), C.bad) end
end
AvChars:CreateButton({ Name = "Headless", Callback = function() charBtn("Headless", {1,1,1,1,1,134082579}) end })
AvChars:CreateButton({ Name = "The Overseer", Callback = function() charBtn("Overseer", {81725326,81725366,81725392,1,1,1}) end })
AvChars:CreateButton({ Name = "French Fries Gang", Callback = function() charBtn("Fries Gang", {5392155773,5392150804,5392146467,5392152751,5392148570,1}) end })
AvChars:CreateButton({ Name = "Korblox", Callback = function() charBtn("Korblox", {139607770,139607625,139607570,139607718,139607673,1}) end })
AvChars:CreateButton({ Name = "Ice Knight", Callback = function() charBtn("Ice Knight", {1,139572697,139572600,139572888,139572789,139572973}) end })
AvChars:CreateButton({ Name = "Small Men (Troll)", Callback = function()
    charBtn("Small Men", {14731377941,14731377894,14731377875,14731384498,14731377938,0}, "Stick Bug")
    wearItem(6564572490)
    local h = hum()
    if h then h.WalkSpeed = 90 end
end })

local function horrorBtn(label, id)
    AvHorror:CreateButton({ Name = label, Callback = function()
        local ok = wearItem(id)
        if ok then toast("Avatar", label, C.ok) end
    end })
end
horrorBtn("Jeff The Killer", 14502327402)
horrorBtn("Smile Dog", 14761007249)
horrorBtn("Mario Victim", 14732524763)
horrorBtn("Jermas Eyes", 14817978441)
horrorBtn("SCP-096", 14952594200)
horrorBtn("Scary Girl", 14567023223)
horrorBtn("Eyes", 14701936208)
horrorBtn("BackRooms", 14808582694)

local HouseBox = HouseTab:AddLeftGroupbox({ Name = "House Controls", Icon = "home" })
local HouseBuy = HouseTab:AddRightGroupbox({ Name = "House Actions", Icon = "key" })
HouseBox:CreateButton({ Name = "Curtains (Open/Close)", Callback = function() houseAction("Curtains") toast("House", "Curtains", C.ok) end })
HouseBox:CreateButton({ Name = "Lock/Unlock Doors", Callback = function() houseAction("LockDoors") toast("House", "Doors", C.ok) end })
HouseBox:CreateButton({ Name = "Garage Door", Callback = function() houseAction("GarageDoor") toast("House", "Garage", C.ok) end })
HouseBox:CreateButton({ Name = "Fire ON", Callback = function() houseAction("PlayerWantsFireOnFirePassNotShowingAnyone") toast("House", "Fire", C.warn) end })
HouseBuy:CreateButton({ Name = "Sell House", Callback = function() houseChoice("PlayerSellHouse") toast("House", "Sold", C.ok) end })
local function tryUnbanHouse()
    local re, choice = getHouseRemote(), getHouseChoiceRemote()
    local attempts = {
        {remote = re, args = {"UnbanHouse"}},
        {remote = re, args = {"RemoveHouseBan"}},
        {remote = re, args = {"Unban"}},
        {remote = choice, args = {"UnbanHouse"}},
        {remote = choice, args = {"RemoveHouseBan"}},
    }
    for _, a in ipairs(attempts) do
        if a.remote then pcall(function() a.remote:FireServer(unpack(a.args)) end) end
    end
end
HouseBuy:CreateButton({ Name = "Remove House Ban (Try)", Callback = function() tryUnbanHouse() toast("House", "Sent", C.ok) end })
HouseBuy:CreateToggle({ Name = "Auto Unban House", Flag = "autounban", CurrentValue = S.autoUnban, Callback = function(v)
    S.autoUnban = v
    if S.unbanConn then pcall(function() S.unbanConn:Disconnect() end) S.unbanConn = nil end
    if not v then return end
    S.unbanConn = RunService.Heartbeat:Connect(function()
        if not S.autoUnban then return end
        if os.clock() - (S.lastUnbanTry or 0) < 3 then return end
        S.lastUnbanTry = os.clock()
        tryUnbanHouse()
    end)
    addConn(S.unbanConn)
end })

local MusicCust = MusicTab:AddLeftGroupbox({ Name = "Custom ID", Icon = "music" })
local MusicSiren = MusicTab:AddRightGroupbox({ Name = "Sirens", Icon = "bell" })
local MusicSongs = MusicTab:AddLeftGroupbox({ Name = "Songs", Icon = "disc" })
local MusicScary = MusicTab:AddRightGroupbox({ Name = "Scary / Funny", Icon = "ghost" })
local musicId = ""
MusicCust:CreateInput({ Name = "Music ID", PlaceholderText = "Paste ID", CurrentValue = "", Callback = function(v) musicId = v end })
MusicCust:CreateButton({ Name = "Play Music", Callback = function()
    if musicId ~= "" then playCarMusic(musicId) toast("Music", "Playing " .. musicId, C.ok)
    else toast("Music", "Enter ID first", C.warn) end
end })
local function musicBtn(sec, label, id)
    sec:CreateButton({ Name = label, Callback = function() playCarMusic(id) toast("Music", label, C.ok) end })
end
musicBtn(MusicSiren, "Sirene", "530137633")
musicBtn(MusicSiren, "Siren Head", "5681392704")
musicBtn(MusicSiren, "Siren Head Alert", "5681392074")
musicBtn(MusicSiren, "Alert", "1001651643")
musicBtn(MusicSiren, "Nuke Siren", "6525690145")
musicBtn(MusicSiren, "WarGames Alarm", "4526853870")
musicBtn(MusicSongs, "Moskau", "135055100")
musicBtn(MusicSongs, "Darkie", "7886361473")
musicBtn(MusicSongs, "2 Guns", "17422075096")
musicBtn(MusicSongs, "Bomba", "6896306675")
musicBtn(MusicSongs, "Mafia", "6674211522")
musicBtn(MusicScary, "Torture Scream", "147758746")
musicBtn(MusicScary, "Scary Scream", "8325519723")
musicBtn(MusicScary, "Kira Laugh", "6189662330")
musicBtn(MusicScary, "Demon Song", "3441003140")
musicBtn(MusicScary, "Coca Cola ESTUNA", "7944055563")
musicBtn(MusicScary, "Funny Scream", "9094639541")

local function syncProtect()
    local anyOn = S.antiVoid or S.antiFling or S.antiSit or S.antiTP
        or S.antiRagdoll or S.antiFreeze or S.antiInvis or S.antiBring
        or S.antiCar or S.antiBug or S.antiKick or S.antiJump
    setLoop("protect", anyOn, RunService.Heartbeat, function()
        local r = hrp()
        if not r then return end
        local h = hum()
        local now = os.clock()
        if S.antiVoid and r.Position.Y < -60 then
            r.CFrame = CFrame.new(0, 65, 0)
            r.AssemblyLinearVelocity = Vector3.zero
        end
        if S.antiFling then
            local v = r.AssemblyLinearVelocity
            if v.Magnitude > 350 then r.AssemblyLinearVelocity = v * 0.04 end
        end
        if S.antiSit and h and h.Sit then h.Sit = false end
        if S.antiRagdoll and h and h.PlatformStand then pcall(function() h.PlatformStand = false end) end
        if S.antiFreeze and r.Anchored then r.Anchored = false end
        if S.antiInvis and not S.inv then
            local c = char()
            if c then
                for _, d in ipairs(c:GetDescendants()) do
                    if (d:IsA("BasePart") or d:IsA("Decal")) and d.LocalTransparencyModifier > 0.5 then
                        d.LocalTransparencyModifier = 0
                    end
                end
            end
        end
        if S.antiCar then
            local v = r.AssemblyLinearVelocity
            if v.Magnitude > 450 then r.AssemblyLinearVelocity = Vector3.zero end
        end
        if S.antiBug and h and h.Health < h.MaxHealth * 0.5 then pcall(function() h.Health = h.MaxHealth end) end
        if S.antiKick and h and h.Health <= 0 then pcall(function() h.Health = h.MaxHealth end) end
        if S.antiJump and h then
            pcall(function()
                h.UseJumpPower = true
                h.JumpPower = 0
            end)
        elseif S.antiJump == false and S.jump and h then
            pcall(function()
                h.UseJumpPower = true
                h.JumpPower = S.jmp
            end)
        end
        if S.antiTP or S.antiBring then
            if S.lastSafeFramePos and S.lastSafeFrameTime then
                local dt = now - S.lastSafeFrameTime
                if dt > 0 and dt < 0.15 then
                    local dist = (r.Position - S.lastSafeFramePos).Magnitude
                    if dist > 200 then
                        r.CFrame = CFrame.new(S.lastSafeFramePos)
                        r.AssemblyLinearVelocity = Vector3.zero
                        S.lastSafeFramePos = nil
                        S.lastSafeFrameTime = nil
                        return
                    end
                end
            end
            S.lastSafeFramePos = r.Position
            S.lastSafeFrameTime = now
        else
            S.lastSafeFramePos = nil
            S.lastSafeFrameTime = nil
        end
    end)
end
local ProtCore = ProtectionTab:AddLeftGroupbox({ Name = "Core", Icon = "shield" })
local ProtAdv = ProtectionTab:AddRightGroupbox({ Name = "Advanced", Icon = "lock" })
ProtCore:CreateToggle({ Name = "Anti-Void", Flag = "antivoid", CurrentValue = S.antiVoid, Callback = function(v) S.antiVoid = v syncProtect() end })
ProtCore:CreateToggle({ Name = "Anti-Fling", Flag = "antifling", CurrentValue = S.antiFling, Callback = function(v) S.antiFling = v syncProtect() end })
ProtCore:CreateToggle({ Name = "Anti-Sit", Flag = "antisit", CurrentValue = S.antiSit, Callback = function(v) S.antiSit = v syncProtect() end })
ProtCore:CreateToggle({ Name = "Anti-Ragdoll", Flag = "antiragdoll", CurrentValue = S.antiRagdoll, Callback = function(v) S.antiRagdoll = v syncProtect() end })
ProtCore:CreateToggle({ Name = "Anti-Freeze", Flag = "antifreeze", CurrentValue = S.antiFreeze, Callback = function(v) S.antiFreeze = v syncProtect() end })
ProtCore:CreateToggle({ Name = "Anti-Jump", Flag = "antijump", CurrentValue = S.antiJump, Callback = function(v)
    S.antiJump = v
    local h = hum()
    if h then
        if v then
            pcall(function() h.UseJumpPower = true h.JumpPower = 0 end)
        else
            pcall(function() h.UseJumpPower = true h.JumpPower = S.jmp end)
        end
    end
    syncProtect()
end })
ProtCore:CreateToggle({ Name = "Anti-Kick (metatable)", Flag = "antikick", CurrentValue = S.antiKick, Callback = function(v)
    S.antiKick = v
    if S.antiKickHooked or not v then
        syncProtect()
        return
    end
    local ok, mt = pcall(getrawmetatable, game)
    if not ok or not mt then
        toast("Anti-Kick", "metatable unavailable", C.warn)
        return
    end
    local okRO = pcall(setreadonly, mt, false)
    if not okRO then
        toast("Anti-Kick", "setreadonly failed", C.warn)
        return
    end
    local oldNamecall = mt.__namecall
    local okHook = pcall(function()
        mt.__namecall = newcclosure(function(self, ...)
            if S.antiKick and getnamecallmethod() == "Kick" then return nil end
            return oldNamecall(self, ...)
        end)
    end)
    pcall(setreadonly, mt, true)
    if okHook then
        S.antiKickHooked = true
        toast("Anti-Kick", "Hooked", C.ok)
    else
        toast("Anti-Kick", "Hook failed", C.bad)
    end
    syncProtect()
end })
ProtAdv:CreateToggle({ Name = "Anti-Car", Flag = "anticar", CurrentValue = S.antiCar, Callback = function(v) S.antiCar = v syncProtect() end })
ProtAdv:CreateToggle({ Name = "Anti-Bug (Auto-Heal)", Flag = "antibug", CurrentValue = S.antiBug, Callback = function(v) S.antiBug = v syncProtect() end })
ProtAdv:CreateToggle({ Name = "Anti-TP", Flag = "antitp", CurrentValue = S.antiTP, Callback = function(v) S.antiTP = v syncProtect() end })
ProtAdv:CreateToggle({ Name = "Anti-Bring", Flag = "antibring", CurrentValue = S.antiBring, Callback = function(v) S.antiBring = v syncProtect() end })
ProtAdv:CreateToggle({ Name = "Anti-Invisible", Flag = "antiinvis", CurrentValue = S.antiInvis, Callback = function(v) S.antiInvis = v syncProtect() end })
ProtAdv:CreateButton({ Name = "Reset Character", Callback = function()
    local h = hum()
    if h then h.Health = 0 end
end })

local ServerBox = MiscTab:AddLeftGroupbox({ Name = "Server", Icon = "globe" })
local JobBox = MiscTab:AddRightGroupbox({ Name = "Jobs / Tools", Icon = "briefcase" })
ServerBox:CreateButton({ Name = "Rejoin Server", Callback = function()
    pcall(function() TS:Teleport(game.PlaceId, LP) end)
    toast("Rejoin", "Teleporting...", C.accent)
end })
ServerBox:CreateToggle({ Name = "Chat Spam", Flag = "spam", CurrentValue = S.spam, Callback = function(v)
    S.spam = v
    if v then
        task.spawn(function()
            while S.spam do
                if S.spamTxt ~= "" then
                    pcall(function()
                        local evt = RS:FindFirstChild("DefaultChatSystemChatEvents")
                        if evt then
                            local req = evt:FindFirstChild("SayMessageRequest")
                            if req then
                                req:FireServer(S.spamTxt, "All")
                                return
                            end
                        end
                    end)
                end
                task.wait(S.spamD)
            end
        end)
    end
end })
ServerBox:CreateSlider({ Name = "Spam Delay", Range = { 1, 10 }, Increment = 1, Suffix = " s", CurrentValue = S.spamD, Callback = function(v) S.spamD = v end })
ServerBox:CreateButton({ Name = "Fix Movement", Callback = function()
    local h, r = hum(), hrp()
    if h then
        pcall(function()
            h.PlatformStand = false
            h.WalkSpeed = 16
            h.UseJumpPower = true
            h.JumpPower = 50
            h.AutoRotate = true
        end)
    end
    if r then
        pcall(function()
            for _, n in ipairs({"APEX_Vel","APEX_Gyro","APEX_CarVel"}) do
                local o = r:FindFirstChild(n)
                if o then o:Destroy() end
            end
            r.Anchored = false
        end)
    end
    for k in pairs(S.padHold) do S.padHold[k] = false end
    local tb = UIS:GetFocusedTextBox()
    if tb then pcall(function() tb:ReleaseFocus() end) end
    toast("Movement", "Fixed", C.ok)
end })
ServerBox:CreateToggle({ Name = "Shiftlock", Flag = "shiftlock", CurrentValue = S.shiftlock, Callback = function(v)
    S.shiftlock = v
    pcall(function() LP.DevEnableMouseLock = v end)
end })
ServerBox:CreateButton({ Name = "Unload / Destroy", Callback = function()
    if _G.ApexBH_Cleanup then pcall(_G.ApexBH_Cleanup) end
end })

JobBox:CreateButton({ Name = "Bank Job (Police)", Callback = function() giveJob("5183368649", "17441252635") toast("Job", "Bank Job", C.ok) end })
JobBox:CreateButton({ Name = "Get Bomb", Callback = function()
    local ok, err = giveSelfTool("Bomb")
    toast("Tool", ok and "Bomb" or tostring(err), ok and C.ok or C.bad)
end })
JobBox:CreateButton({ Name = "Get Bank KeyCard", Callback = function()
    local ok, err = giveSelfTool("BankKeyCard")
    toast("Tool", ok and "KeyCard" or tostring(err), ok and C.ok or C.bad)
end })
JobBox:CreateButton({ Name = "Get Couch", Callback = function()
    local ok, err = giveSelfTool("Couch")
    toast("Tool", ok and "Couch" or tostring(err), ok and C.ok or C.bad)
end })

addConn(UIS.JumpRequest:Connect(function()
    if S.antiJump then return end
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
addConn(Players.PlayerRemoving:Connect(function(pl)
    if S.target == pl then
        S.target = nil
        if S.view then
            S.view = false
            setLoop("view", false)
            local cam = workspace.CurrentCamera
            local h = hum()
            if cam and h then pcall(function() cam.CameraType = Enum.CameraType.Custom cam.CameraSubject = h end) end
        end
    end
    if S.espCache[pl] then espRemove(pl) end
    task.delay(0.5, refreshTargetDropdown)
end))
addConn(LP.CharacterAdded:Connect(function()
    task.wait(0.5)
    if S.noclip then
        local c = char()
        if c then
            S.noclipConn = RunService.Stepped:Connect(function()
                if not S.noclip then return end
                local cc = char()
                if not cc then return end
                for _, p in ipairs(cc:GetDescendants()) do
                    if p:IsA("BasePart") and p.CanCollide then pcall(function() p.CanCollide = false end) end
                end
            end)
            addConn(S.noclipConn)
        end
    end
    if S.inv then
        local c = char()
        if c then
            for _, d in ipairs(c:GetDescendants()) do
                if d:IsA("BasePart") or d:IsA("Decal") then
                    pcall(function() d.LocalTransparencyModifier = 1 end)
                end
            end
        end
    end
    if S.fly then syncPlayerFly() end
end))

_G.ApexBH_Cleanup = function()
    S.spam = false
    S.carFly = false
    S.fly = false
    S.freecam = false
    S.esp = false
    S.glue = false
    S.headsit = false
    S.view = false
    S.inv = false
    S.rainbow = false
    S.speed = false
    S.jump = false
    S.antiVoid = false
    S.antiFling = false
    S.antiSit = false
    S.antiTP = false
    S.antiRagdoll = false
    S.antiFreeze = false
    S.antiInvis = false
    S.antiBring = false
    S.antiCar = false
    S.antiBug = false
    S.antiKick = false
    S.antiJump = false
    S.autoUnban = false
    S.noclip = false
    if S.noclipConn then pcall(function() S.noclipConn:Disconnect() end) S.noclipConn = nil end
    if S.unbanConn then pcall(function() S.unbanConn:Disconnect() end) S.unbanConn = nil end
    cleanupFly()
    if S.carRoot then
        local bv = S.carRoot:FindFirstChild("APEX_CarVel")
        if bv then pcall(function() bv:Destroy() end) end
        S.carRoot = nil
    end
    local h = hum()
    if h then
        pcall(function()
            h.WalkSpeed = 16
            h.UseJumpPower = true
            h.JumpPower = 50
            h.AutoRotate = true
            h.PlatformStand = false
        end)
    end
    pcall(function() workspace.Gravity = S.origGravity end)
    pcall(function()
        Light.Ambient = S.origAmbient
        Light.OutdoorAmbient = S.origOutdoor
        Light.Brightness = S.origBrightness
    end)
    clearESP()
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    for _, c in pairs(loops) do pcall(function() c:Disconnect() end) end
    table.clear(conns)
    table.clear(loops)
    for _, ch in ipairs(workspace:GetChildren()) do
        if ch.Name:sub(1, 5) == "APEX_" then pcall(function() ch:Destroy() end) end
    end
    for _, ch in ipairs(Light:GetChildren()) do
        if ch.Name:sub(1, 5) == "APEX_" then pcall(function() ch:Destroy() end) end
    end
    if S.flyPadGui then pcall(function() S.flyPadGui:Destroy() end) S.flyPadGui = nil end
    if shellGui then pcall(function() shellGui:Destroy() end) end
    if Window and Window.Destroy then pcall(function() Window:Destroy() end) end
    _G.ApexBH_Cleanup = nil
    getgenv().APEX_Cleanup = nil
end
getgenv().APEX_Cleanup = _G.ApexBH_Cleanup

toast("APEX HUB", "v6.0 Loaded - " .. LP.Name, C.ok)