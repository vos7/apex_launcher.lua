-- APEX HUB v5 - Orion UI + Fixed Kill + Copy Avatar + Open Source Ideas
-- Loaded from: shlexware/Orion (official)
if _G.ApexBH_Cleanup then pcall(_G.ApexBH_Cleanup) end
if getgenv().APEX_Cleanup then pcall(getgenv().APEX_Cleanup) end

local OrionLib = loadstring(game:HttpGet("https://raw.githubusercontent.com/shlexware/Orion/main/source"))()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Light = game:GetService("Lighting")
local VU = game:GetService("VirtualUser")
local TS = game:GetService("TeleportService")
local RS = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer

local function char() return LP.Character end
local function hrp() local c = char() return c and c:FindFirstChild("HumanoidRootPart") end
local function hum() local c = char() return c and c:FindFirstChildOfClass("Humanoid") end
local function isTyping() return UIS:GetFocusedTextBox() ~= nil end

-- ============================================================
-- NOTIFY
-- ============================================================
local function notify(title, content, time)
    pcall(function()
        OrionLib:MakeNotification({Name = title, Content = content, Image = "rbxassetid://4483345998", Time = time or 4})
    end)
end

-- ============================================================
-- SAFE STARTUP (fix "can't move")
-- ============================================================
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

-- ============================================================
-- REMOTE FINDER (memoized)
-- ============================================================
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
            remoteCache[name] = d return d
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

-- ============================================================
-- REMOTE WRAPPERS (with real verification)
-- ============================================================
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
    clear(bp) clear(c)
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
    local r = getHouseRemote() if not r then return false, "1Player1sHous1e missing" end
    return pcall(function() r:FireServer(a) end)
end

local function houseChoice(a)
    local r = getHouseChoiceRemote() if not r then return false, "1Player1sHous1eChoic1e missing" end
    return pcall(function() r:FireServer(a) end)
end

local function clothesAction(a, v)
    local r = getClothesRemote() if not r then return false, "1Clothe1s missing" end
    return pcall(function() r:FireServer(a, v) end)
end

local function playCarMusic(id)
    local r = getCarMusicRemote() if not r then return false, "1Player1sCa1r missing" end
    return pcall(function() r:FireServer("PickingCarMusicText", tostring(id)) end)
end

local function giveJob(a, b)
    local r = getJobRemote() if not r then return false, "1Jo1b missing" end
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

-- ============================================================
-- COPY AVATAR (full body colors + items)
-- ============================================================
local function copyBodyColors(target)
    if not target then return false, "no target" end
    local ok, info = pcall(function()
        return Players:GetCharacterAppearanceInfoAsync(target.UserId)
    end)
    if not ok or not info then return false, "appearance fetch failed" end
    local myChar = char() if not myChar then return false, "no character" end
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
    local ok, info = pcall(function()
        return Players:GetCharacterAppearanceInfoAsync(target.UserId)
    end)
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

-- ============================================================
-- STATE
-- ============================================================
local S = {
    speed = false, spd = 16, jump = false, jmp = 50,
    infJump = false, noclip = false, noclipConn = nil,
    savedPos = nil,
    freecam = false, camSpd = 30, fly = false, flySpd = 80,
    padHold = { f = false, b = false, l = false, r = false, u = false, d = false },
    antiAfk = false, target = nil,
    inv = false, view = false, glue = false, headsit = false,
    esp = false, espCol = Color3.fromRGB(255, 80, 80),
    carFly = false, carSpd = 80, carRoot = nil,
    spam = false, spamTxt = "APEX HUB", spamD = 1,
    shaders = false, fpsBoost = false, fullbright = false,
    rainbow = false, rainT = 0,
    antiVoid = false, antiFling = false, antiSit = false, antiTP = false,
    antiRagdoll = false, antiFreeze = false, antiInvis = false, antiBring = false,
    antiCar = false, antiBug = false, antiKick = false, antiJump = false,
    antiKickHooked = false,
    autoUnban = false, unbanConn = nil,
    origGravity = workspace.Gravity,
    origAmbient = Light.Ambient,
    origOutdoor = Light.OutdoorAmbient,
    origBrightness = Light.Brightness,
    fpsDisabled = {}, espCache = {}, espT = 0,
    lastSafeFramePos = nil, lastSafeFrameTime = nil,
    killLog = {},
    killMethod = "Self Couch + TP + Void",
    voidPos = CFrame.new(505, -75, 143),
    shiftlock = false,
    selectedHouse = "1",
}

local conns, loops = {}, {}
local function addConn(c) table.insert(conns, c) return c end
local function setLoop(name, on, ev, fn)
    if on and not loops[name] and ev and fn then loops[name] = ev:Connect(fn)
    elseif not on and loops[name] then loops[name]:Disconnect() loops[name] = nil end
end

-- ============================================================
-- WINDOW (Orion)
-- ============================================================
local Window = OrionLib:MakeWindow({
    Name = "APEX HUB",
    HidePremium = false,
    SaveConfig = false,
    ConfigFolder = "APEXHub",
    IntroEnabled = false,
    Icon = "rbxassetid://4483345998",
})

local PlayerTab = Window:MakeTab({ Name = "Player", Icon = "rbxassetid://4483345998" })
local TeleportTab = Window:MakeTab({ Name = "Teleport", Icon = "rbxassetid://4483345998" })
local VisualsTab = Window:MakeTab({ Name = "Visuals", Icon = "rbxassetid://4483345998" })
local TrollTab = Window:MakeTab({ Name = "Troll", Icon = "rbxassetid://4483345998" })
local KillTab = Window:MakeTab({ Name = "Kill", Icon = "rbxassetid://4483345998" })
local AvatarTab = Window:MakeTab({ Name = "Avatar", Icon = "rbxassetid://7743876054" })
local HouseTab = Window:MakeTab({ Name = "House", Icon = "rbxassetid://10723407389" })
local MusicTab = Window:MakeTab({ Name = "Music", Icon = "rbxassetid://4483345998" })
local ProtectionTab = Window:MakeTab({ Name = "Protection", Icon = "rbxassetid://4483345998" })
local MiscTab = Window:MakeTab({ Name = "Misc", Icon = "rbxassetid://4483345998" })

-- ============================================================
-- PLAYER TAB
-- ============================================================
local MoveSec = PlayerTab:AddSection({ Name = "Movement" })

MoveSec:AddSlider({ Name = "Speed", Min = 16, Max = 250, Default = 16, Increment = 1, ValueName = "studs",
    Callback = function(v) S.spd = v S.speed = true
        setLoop("phys", true, RunService.Heartbeat, function()
            local h = hum() if h then h.WalkSpeed = S.spd end
        end)
    end })
MoveSec:AddSlider({ Name = "JumpPower", Min = 50, Max = 400, Default = 50, Increment = 1, ValueName = "studs",
    Callback = function(v) S.jmp = v S.jump = true
        setLoop("physj", true, RunService.Heartbeat, function()
            local h = hum() if h then h.UseJumpPower = true h.JumpPower = S.jmp end
        end)
    end })
MoveSec:AddToggle({ Name = "Infinite Jump", Default = false, Flag = "infjump",
    Callback = function(v) S.infJump = v end })
MoveSec:AddToggle({ Name = "Noclip", Default = false, Flag = "noclip",
    Callback = function(v)
        S.noclip = v
        if S.noclipConn then pcall(function() S.noclipConn:Disconnect() end) S.noclipConn = nil end
        if not v then
            local c = char()
            if c then for _, p in ipairs(c:GetDescendants()) do
                if p:IsA("BasePart") then pcall(function() p.CanCollide = true end) end
            end end
            return
        end
        S.noclipConn = RunService.Stepped:Connect(function()
            if not S.noclip then return end
            local c = char() if not c then return end
            for _, p in ipairs(c:GetDescendants()) do
                if p:IsA("BasePart") and p.CanCollide then pcall(function() p.CanCollide = false end) end
            end
        end)
        addConn(S.noclipConn)
    end })
MoveSec:AddToggle({ Name = "Anti-AFK", Default = false, Flag = "antiafk",
    Callback = function(v) S.antiAfk = v end })
MoveSec:AddButton({ Name = "Reset Movement", Callback = function()
    S.speed = false S.jump = false S.spd = 16 S.jmp = 50
    setLoop("phys", false) setLoop("physj", false)
    local h = hum() if h then h.WalkSpeed = 16 h.UseJumpPower = true h.JumpPower = 50 end
    notify("Reset", "Movement restored", 3)
end })

local FlySec = PlayerTab:AddSection({ Name = "Fly / Camera" })
FlySec:AddSlider({ Name = "Fly Speed", Min = 10, Max = 250, Default = 80, Increment = 1, ValueName = "studs",
    Callback = function(v) S.flySpd = v end })
FlySec:AddToggle({ Name = "Fly Mode", Default = false, Flag = "fly",
    Callback = function(v)
        S.fly = v
        if not v then
            setLoop("fly", false)
            local r = hrp()
            if r then for _, n in ipairs({"APEX_Vel", "APEX_Gyro"}) do
                local o = r:FindFirstChild(n) if o then o:Destroy() end
            end end
            for k in pairs(S.padHold) do S.padHold[k] = false end
            local h = hum() if h then pcall(function() h.PlatformStand = false end) end
            return
        end
        if not hrp() then notify("Fly", "Character not ready", 3) S.fly = false return end
        setLoop("fly", true, RunService.Heartbeat, function()
            if not S.fly then return end
            local r = hrp() if not r then return end
            local bv, bg = r:FindFirstChild("APEX_Vel"), r:FindFirstChild("APEX_Gyro")
            if not bv or not bg then
                bv = Instance.new("BodyVelocity") bv.Name = "APEX_Vel"
                bv.MaxForce = Vector3.new(1e5, 1e5, 1e5) bv.Parent = r
                bg = Instance.new("BodyGyro") bg.Name = "APEX_Gyro"
                bg.MaxTorque = Vector3.new(1e5, 1e5, 1e5) bg.P = 1e4 bg.Parent = r
            end
            local cam = workspace.CurrentCamera
            local d = Vector3.zero
            if not isTyping() then
                if UIS:IsKeyDown(Enum.KeyCode.W) or S.padHold.f then d += cam.CFrame.LookVector end
                if UIS:IsKeyDown(Enum.KeyCode.S) or S.padHold.b then d -= cam.CFrame.LookVector end
                if UIS:IsKeyDown(Enum.KeyCode.A) or S.padHold.l then d -= cam.CFrame.RightVector end
                if UIS:IsKeyDown(Enum.KeyCode.D) or S.padHold.r then d += cam.CFrame.RightVector end
                if UIS:IsKeyDown(Enum.KeyCode.Space) or S.padHold.u then d += Vector3.new(0, 1, 0) end
                if UIS:IsKeyDown(Enum.KeyCode.LeftControl) or S.padHold.d then d -= Vector3.new(0, 1, 0) end
            end
            if d.Magnitude > 0 then d = d.Unit end
            bv.Velocity = d * S.flySpd
            bg.CFrame = cam.CFrame
        end)
        notify("Fly", "WASD + Space/Ctrl", 3)
    end })
FlySec:AddToggle({ Name = "Car Fly", Default = false, Flag = "carfly",
    Callback = function(v)
        S.carFly = v
        if not v then
            if S.carRoot then
                local bv = S.carRoot:FindFirstChild("APEX_CarVel")
                if bv then pcall(function() bv:Destroy() end) end
                S.carRoot = nil
            end
            setLoop("carfly", false) return
        end
        setLoop("carfly", true, RunService.Heartbeat, function()
            if not S.carFly then return end
            local c = char() if not c then return end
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
            local root = seat.AssemblyRootPart if not root then return end
            S.carRoot = root
            local bv = root:FindFirstChild("APEX_CarVel")
            if not bv then
                bv = Instance.new("BodyVelocity") bv.Name = "APEX_CarVel"
                bv.MaxForce = Vector3.new(1e5, 1e5, 1e5) bv.Parent = root
            end
            local cam = workspace.CurrentCamera
            local d = Vector3.zero
            if not isTyping() then
                if UIS:IsKeyDown(Enum.KeyCode.W) or S.padHold.f then d += cam.CFrame.LookVector end
                if UIS:IsKeyDown(Enum.KeyCode.S) or S.padHold.b then d -= cam.CFrame.LookVector end
                if UIS:IsKeyDown(Enum.KeyCode.A) or S.padHold.l then d -= cam.CFrame.RightVector end
                if UIS:IsKeyDown(Enum.KeyCode.D) or S.padHold.r then d += cam.CFrame.RightVector end
                if UIS:IsKeyDown(Enum.KeyCode.Space) or S.padHold.u then d += Vector3.new(0, 1, 0) end
                if UIS:IsKeyDown(Enum.KeyCode.LeftControl) or S.padHold.d then d -= Vector3.new(0, 1, 0) end
            end
            if d.Magnitude > 0 then d = d.Unit end
            bv.Velocity = d * S.carSpd
        end)
    end })
FlySec:AddSlider({ Name = "Car Speed", Min = 20, Max = 250, Default = 80, Increment = 1, ValueName = "studs",
    Callback = function(v) S.carSpd = v end })
FlySec:AddToggle({ Name = "Freecam", Default = false, Flag = "freecam",
    Callback = function(v)
        S.freecam = v
        local cam = workspace.CurrentCamera
        if not v then setLoop("freecam", false)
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
            if UIS:IsKeyDown(Enum.KeyCode.W) then mv += cf.LookVector end
            if UIS:IsKeyDown(Enum.KeyCode.S) then mv -= cf.LookVector end
            if UIS:IsKeyDown(Enum.KeyCode.A) then mv -= cf.RightVector end
            if UIS:IsKeyDown(Enum.KeyCode.D) then mv += cf.RightVector end
            if UIS:IsKeyDown(Enum.KeyCode.Space) then mv += Vector3.new(0, 1, 0) end
            if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then mv -= Vector3.new(0, 1, 0) end
            cf = cf + mv * S.camSpd * dt
            cam.CFrame = cf
        end)
    end })
FlySec:AddSlider({ Name = "Freecam Speed", Min = 5, Max = 150, Default = 30, Increment = 1, ValueName = "studs",
    Callback = function(v) S.camSpd = v end })

-- ============================================================
-- TELEPORT TAB
-- ============================================================
local function tpTo(x, y, z, name)
    local r = hrp()
    if r then
        r.CFrame = CFrame.new(x, y, z)
        notify("TP", name or "Done", 2)
    end
end

local TPLoc = TeleportTab:AddSection({ Name = "Locations" })
TPLoc:AddButton({ Name = "Spawn", Callback = function() tpTo(4, 4, 2, "Spawn") end })
TPLoc:AddButton({ Name = "Hospital", Callback = function() tpTo(-309, 4, 71, "Hospital") end })
TPLoc:AddButton({ Name = "Criminal Base", Callback = function() tpTo(-119, -28, 235, "Criminal") end })
TPLoc:AddButton({ Name = "Agency Base", Callback = function() tpTo(178, 3, -427, "Agency") end })
TPLoc:AddButton({ Name = "Portal Agency", Callback = function() tpTo(672, 4, -296, "Portal") end })
TPLoc:AddButton({ Name = "Brookhaven Electric", Callback = function() tpTo(236, 4, 829, "Electric") end })
TPLoc:AddButton({ Name = "House Abandoned", Callback = function() tpTo(986, 4, 63, "Abandoned") end })
TPLoc:AddButton({ Name = "Above School", Callback = function() tpTo(-370, 50, 173, "School") end })
TPLoc:AddButton({ Name = "Above Hotel", Callback = function() tpTo(233, 38, 214, "Hotel") end })
TPLoc:AddButton({ Name = "Inside Apartment", Callback = function() tpTo(-8, 20, -161, "Apartment") end })
TPLoc:AddButton({ Name = "Top of Mall", Callback = function() tpTo(144, 41, -148, "Mall") end })
TPLoc:AddButton({ Name = "Cemetery", Callback = function() tpTo(-483, 4, 51, "Cemetery") end })
TPLoc:AddButton({ Name = "Mountain", Callback = function() tpTo(-670, 251, 765, "Mountain") end })
TPLoc:AddButton({ Name = "See Entire City", Callback = function() tpTo(-157, 137, 124, "City") end })
TPLoc:AddButton({ Name = "Bank Interior", Callback = function() tpTo(-6, 18, 269, "Bank") end })

local TPSec = TeleportTab:AddSection({ Name = "Secrets" })
TPSec:AddButton({ Name = "Secret Location (Void)", Callback = function() tpTo(505, -75, 143, "Void") end })
TPSec:AddButton({ Name = "Secret 1", Callback = function() tpTo(223, -38, -153, "S1") end })
TPSec:AddButton({ Name = "Secret 2 (Mansion)", Callback = function() tpTo(-350, 45, -124, "Mansion") end })
TPSec:AddButton({ Name = "Secret 3 (Police)", Callback = function() tpTo(-151, 22, 8, "Police") end })
TPSec:AddButton({ Name = "Secret Workshop", Callback = function() tpTo(0, 4, -495, "Workshop") end })
TPSec:AddButton({ Name = "Secret Room 2", Callback = function() tpTo(-343, 4, -613, "Room2") end })
TPSec:AddButton({ Name = "Limbo Platform", Callback = function() tpTo(17, -28, -61, "Limbo") end })
TPSec:AddButton({ Name = "Under Boat", Callback = function() tpTo(-108, 0, 873, "Boat") end })
TPSec:AddButton({ Name = "Under Start", Callback = function() tpTo(-26, -8, 14, "Start") end })
TPSec:AddButton({ Name = "Billboard 1", Callback = function() tpTo(-242, 89, -549, "BB1") end })
TPSec:AddButton({ Name = "Billboard 2", Callback = function() tpTo(-630, 26, 365, "BB2") end })
TPSec:AddButton({ Name = "Billboard 3", Callback = function() tpTo(447, 64, 510, "BB3") end })

local TPPlayerSec = TeleportTab:AddSection({ Name = "Player TP" })
local targetDropdown = TPPlayerSec:AddDropdown({
    Name = "Target Player",
    Options = {},
    Default = "",
    Callback = function(name)
        S.target = Players:FindFirstChild(name)
    end,
})
local function refreshTargetDropdown()
    if not targetDropdown then return end
    local opts = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then table.insert(opts, p.Name) end
    end
    if #opts == 0 then opts = {"(no players)"} end
    pcall(function() targetDropdown:Refresh(opts, true) end)
end
refreshTargetDropdown()
addConn(Players.PlayerAdded:Connect(function() task.delay(0.5, refreshTargetDropdown) end))
addConn(Players.PlayerRemoving:Connect(function(p)
    if S.target == p then S.target = nil end
    task.delay(0.5, refreshTargetDropdown)
end))

TPPlayerSec:AddButton({ Name = "TP to Target", Callback = function()
    local t = S.target
    local r, tr = hrp(), t and t.Character and t.Character:FindFirstChild("HumanoidRootPart")
    if r and tr then r.CFrame = tr.CFrame * CFrame.new(0, 0, 4) notify("TP", "To " .. t.Name, 2)
    else notify("TP", "Select target first", 3) end
end })
TPPlayerSec:AddButton({ Name = "Save Position", Callback = function()
    local r = hrp()
    if r then S.savedPos = r.CFrame notify("Saved", "Position stored", 2) end
end })
TPPlayerSec:AddButton({ Name = "TP to Saved", Callback = function()
    local r = hrp()
    if r and S.savedPos then r.CFrame = S.savedPos notify("TP", "Back to saved", 2)
    else notify("TP", "No saved position", 3) end
end })

-- ============================================================
-- VISUALS TAB
-- ============================================================
local ESPSec = VisualsTab:AddSection({ Name = "ESP" })
local function clearESP()
    for p, b in pairs(S.espCache) do pcall(function() b:Destroy() end) end
    table.clear(S.espCache)
end
local function syncESP()
    if not S.esp then clearESP() setLoop("esp", false) return end
    setLoop("esp", true, RunService.Heartbeat, function()
        if os.clock() - S.espT < 0.3 then return end
        S.espT = os.clock()
        local r = hrp() local pos = r and r.Position
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP and p.Character then
                local hd = p.Character:FindFirstChild("Head")
                local b = S.espCache[p]
                if b and (not b.Parent or b.Adornee ~= hd) then
                    pcall(function() b:Destroy() end)
                    S.espCache[p] = nil b = nil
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
                    card.BackgroundColor3 = Color3.fromRGB(24, 26, 32)
                    card.BackgroundTransparency = 0.15
                    card.BorderSizePixel = 0
                    card.Parent = bb
                    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 6)
                    local st = Instance.new("UIStroke")
                    st.Color = S.espCol st.Thickness = 1.2 st.Parent = card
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
                    if l then l.Text = p.Name .. "  ·  " .. d .. "m" end
                end
            end
        end
    end)
end

ESPSec:AddToggle({ Name = "ESP Players", Default = false, Flag = "esp",
    Callback = function(v) S.esp = v syncESP() end })
ESPSec:AddColorpicker({ Name = "ESP Color", Default = Color3.fromRGB(255, 80, 80),
    Callback = function(v)
        S.espCol = v
        if S.esp then clearESP() syncESP() end
    end })

local EnvSec = VisualsTab:AddSection({ Name = "Environment" })
EnvSec:AddToggle({ Name = "Fullbright", Default = false, Flag = "fullbright",
    Callback = function(v)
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
EnvSec:AddToggle({ Name = "Shaders", Default = false, Flag = "shaders",
    Callback = function(v)
        S.shaders = v
        local cc = Light:FindFirstChild("APEX_CC")
        local bl = Light:FindFirstChild("APEX_BL")
        if v then
            if not cc then cc = Instance.new("ColorCorrectionEffect") cc.Name = "APEX_CC" cc.Parent = Light end
            cc.Contrast = 0.25 cc.Saturation = 0.25 cc.Brightness = 0.04
            if not bl then bl = Instance.new("BloomEffect") bl.Name = "APEX_BL" bl.Parent = Light end
            bl.Intensity = 0.6 bl.Size = 24
        else
            if cc then cc:Destroy() end
            if bl then bl:Destroy() end
        end
    end })
EnvSec:AddToggle({ Name = "FPS Booster", Default = false, Flag = "fpsboost",
    Callback = function(v)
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
            pcall(function() Light.GlobalShadows = false
                settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
        else
            for inst, prop in pairs(S.fpsDisabled) do
                pcall(function() if inst and inst.Parent then inst.Enabled = prop end end)
            end
            table.clear(S.fpsDisabled)
            pcall(function() Light.GlobalShadows = true
                settings().Rendering.QualityLevel = Enum.QualityLevel.Automatic end)
        end
    end })
EnvSec:AddToggle({ Name = "Invisible (Local)", Default = false, Flag = "inv",
    Callback = function(v)
        S.inv = v
        local c = char() if not c then return end
        for _, d in ipairs(c:GetDescendants()) do
            if d:IsA("BasePart") or d:IsA("Decal") then
                pcall(function() d.LocalTransparencyModifier = v and 1 or 0 end)
            end
        end
    end })
EnvSec:AddToggle({ Name = "Rainbow Self", Default = false, Flag = "rainbow",
    Callback = function(v)
        S.rainbow = v
        setLoop("rainbow", v, RunService.Heartbeat, function()
            local c = char() if not c then return end
            if os.clock() - S.rainT < 0.1 then return end
            S.rainT = os.clock()
            local col = Color3.fromHSV((os.clock() * 0.3) % 1, 1, 1)
            for _, d in ipairs(c:GetDescendants()) do
                if d:IsA("BasePart") then pcall(function() d.Color = col end) end
            end
        end)
    end })

-- ============================================================
-- TROLL TAB
-- ============================================================
local FollowSec = TrollTab:AddSection({ Name = "Follow" })
FollowSec:AddToggle({ Name = "View Target", Default = false, Flag = "view",
    Callback = function(v)
        S.view = v
        if v then
            setLoop("view", true, RunService.Heartbeat, function()
                local cam = workspace.CurrentCamera
                local t = S.target
                local th = t and t.Character and t.Character:FindFirstChildOfClass("Humanoid")
                if th and cam and cam.CameraSubject ~= th then
                    cam.CameraSubject = th cam.CameraType = Enum.CameraType.Custom
                end
            end)
        else
            setLoop("view", false)
            local cam = workspace.CurrentCamera local h = hum()
            if cam and h then pcall(function() cam.CameraType = Enum.CameraType.Custom cam.CameraSubject = h end) end
        end
    end })
FollowSec:AddToggle({ Name = "Glue (Follow)", Default = false, Flag = "glue",
    Callback = function(v)
        S.glue = v
        setLoop("glue", v, RunService.Heartbeat, function()
            local t = S.target
            if not t or not t.Character then return end
            local tr = t.Character:FindFirstChild("HumanoidRootPart")
            local r = hrp()
            if tr and r then r.CFrame = tr.CFrame * CFrame.new(0, 0, 2) end
        end)
    end })
FollowSec:AddToggle({ Name = "Headsit", Default = false, Flag = "headsit",
    Callback = function(v)
        S.headsit = v
        setLoop("head", v, RunService.Heartbeat, function()
            local t = S.target
            if not t or not t.Character then return end
            local head = t.Character:FindFirstChild("Head")
            local r = hrp()
            if head and r then r.CFrame = head.CFrame * CFrame.new(0, 2.4, 0) end
        end)
    end })

local SizeSec = TrollTab:AddSection({ Name = "Size (Sander X)" })
SizeSec:AddButton({ Name = "Stay Small", Callback = function()
    clothesAction("CharacterSizeDown", 4) notify("Size", "Small", 2)
end })
SizeSec:AddButton({ Name = "Back to Size", Callback = function()
    clothesAction("CharacterSizeUp", 1) notify("Size", "Normal", 2)
end })

local ToolSec = TrollTab:AddSection({ Name = "Tools / House Permission" })
ToolSec:AddButton({ Name = "Remove All Tools", Callback = function()
    local ok, n = removeAllTools()
    if ok then notify("Tools", "Removed " .. tostring(n) .. " tools", 3)
    else notify("Tools", tostring(n), 3) end
end })
ToolSec:AddDropdown({
    Name = "House Number",
    Options = {"1","2","3","4","5","6","7","11","12","13","14","15","16","17","18","19","20","21","22","23","24","28","29","30","31","32","33","34","35","36","37"},
    Default = "1",
    Callback = function(v) S.selectedHouse = v end,
})
ToolSec:AddButton({ Name = "Give House Permission", Callback = function()
    local ok, err = giveHousePermission(S.selectedHouse)
    if ok then notify("House", "Permission granted for #" .. S.selectedHouse, 3)
    else notify("House", tostring(err), 3) end
end })

-- ============================================================
-- KILL TAB
-- ============================================================
local function logKill(msg)
    table.insert(S.killLog, 1, string.format("[%s] %s", os.date("%H:%M:%S"), msg))
    if #S.killLog > 12 then table.remove(S.killLog) end
    print("[APEX] " .. msg)
end

local function giveCouchToTarget(target)
    local trig = getPlayerTrigRemote()
    if not trig then return false, "PlayerTrigEvent missing" end
    if not target then return false, "Invalid target" end
    local ok1 = pcall(function() trig:FireServer("ToolGiveToServer", target, "Couch") end)
    if ok1 then return true end
    local ok2 = pcall(function()
        if target.Character then trig:FireServer("ToolGiveToServer", target.Character, "Couch") end
    end)
    return ok2, ok2 and nil or "both attempts failed"
end

local function killGiveCouch(target)
    if not target or not target.Character then logKill("M1: invalid target") return false end
    local tHRP = target.Character:FindFirstChild("HumanoidRootPart")
    local tHum = target.Character:FindFirstChildOfClass("Humanoid")
    if not tHRP or not tHum then logKill("M1: target no parts") return false end
    logKill("M1: giving Couch to " .. target.Name)
    local ok, err = giveCouchToTarget(target)
    if not ok then logKill("M1: give failed - " .. tostring(err)) return false end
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
            notify("Kill", target.Name .. " killed", 3)
            return true
        end
        if cd then pcall(function() fireclickdetector(cd, 1, 1, tHRP.Position) end) end
        task.wait(0.15)
    end
    logKill(string.format("M1 %s: %.0f->%.0f FAILED", target.Name, startHP, tHum.Health))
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
    logKill("M2: Couch spawned")
    local couch = waitForTool("Couch", 1.0)
    if couch then
        pcall(function() lHum:EquipTool(couch) end)
        logKill("M2: Couch equipped")
    else
        logKill("M2: Couch not found after spawn")
        return false
    end
    task.wait(0.25)
    local startHP = tHum.Health
    local endTime = tick() + 8
    local sitDetected = false
    while tick() < endTime do
        if not tHRP.Parent or tHum.Health <= 0 then
            logKill(string.format("M2 %s: %.0f->%.0f (died during TP)", target.Name, startHP, tHum.Health))
            notify("Kill", target.Name .. " killed", 3)
            return true
        end
        pcall(function() lHRP.CFrame = tHRP.CFrame end)
        task.wait(interval or 0.03)
        if tHum.SeatPart then
            sitDetected = true
            logKill("M2: target sat - voiding")
            break
        end
    end
    if not sitDetected then logKill("M2: target never sat (timeout)") return false end
    task.wait(0.05)
    pcall(function() tHRP.CFrame = S.voidPos end)
    task.wait(0.1)
    pcall(function() lHRP.CFrame = S.voidPos end)
    task.wait(0.5)
    if not tHRP.Parent or tHum.Health <= 0 then
        logKill(string.format("M2 %s: %.0f->%.0f OK", target.Name, startHP, tHum.Health))
        notify("Kill", target.Name .. " killed (Void)", 3)
        return true
    end
    logKill(string.format("M2 %s: %.0f->%.0f FAILED", target.Name, startHP, tHum.Health))
    return false
end

local function killTarget(target, method)
    if not target then return false end
    if method == "Give Couch to Target" then return killGiveCouch(target)
    elseif method == "Self Couch + TP + Void" then return killSelfCouchVoid(target, 0.03)
    elseif method == "Self Couch + TP + Void (Fast)" then return killSelfCouchVoid(target, 0.01)
    else return killSelfCouchVoid(target, 0.03) end
end

local KillSec = KillTab:AddSection({ Name = "Kill Control" })
KillSec:AddDropdown({
    Name = "Kill Method",
    Options = {"Self Couch + TP + Void", "Self Couch + TP + Void (Fast)", "Give Couch to Target"},
    Default = "Self Couch + TP + Void",
    Callback = function(v) S.killMethod = v logKill("Method: " .. v) end,
})
KillSec:AddButton({ Name = "Kill Target", Callback = function()
    local t = S.target
    if not t then notify("Kill", "Select target first", 3) return end
    killTarget(t, S.killMethod)
end })
KillSec:AddButton({ Name = "Kill All", Callback = function()
    local n = 0
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character then
            n = n + 1
            task.spawn(function() killTarget(p, S.killMethod) end)
            task.wait(0.5)
        end
    end
    if n > 0 then notify("Kill All", n .. " targets", 3) end
end })
KillSec:AddButton({ Name = "Void Target", Callback = function()
    local t = S.target
    if not t then notify("Void", "Select target first", 3) return end
    killSelfCouchVoid(t, 0.03)
end })
KillSec:AddButton({ Name = "Bring Target", Callback = function()
    local t = S.target
    if not t or not t.Character then notify("Bring", "Invalid target", 3) return end
    local tHRP = t.Character:FindFirstChild("HumanoidRootPart")
    local tHum = t.Character:FindFirstChildOfClass("Humanoid")
    if not tHRP or not tHum then notify("Bring", "Target no character", 3) return end
    local savedCF = tHRP.CFrame
    logKill("Bring " .. t.Name)
    task.spawn(function()
        giveSelfTool("Couch")
        task.wait(0.4)
        local lc = char()
        local lHum = lc and lc:FindFirstChildOfClass("Humanoid")
        local couch = waitForTool("Couch", 1.0)
        if couch and lHum then pcall(function() lHum:EquipTool(couch) end) end
        task.wait(0.3)
        local lHRP = hrp() if not lHRP then return end
        local endTime = tick() + 8
        local sat = false
        while tick() < endTime do
            if tHum.Sit then sat = true break end
            if not tHRP.Parent then break end
            pcall(function() lHRP.CFrame = tHRP.CFrame end)
            task.wait(0.05)
        end
        if sat then
            logKill("Bring: " .. t.Name .. " sat")
            notify("Bring", t.Name .. " sat", 3)
            task.wait(0.5)
            pcall(function() tHum.Sit = false tHum:ChangeState(Enum.HumanoidStateType.Jumping) end)
            task.wait(0.3)
            if tHRP.Parent then
                pcall(function() tHRP.CFrame = savedCF end)
                logKill("Bring: returned")
            end
        else logKill("Bring: did not sit") end
    end)
end })

local KillDebug = KillTab:AddSection({ Name = "Debug" })
KillDebug:AddButton({ Name = "Test Remotes", Callback = function()
    local results = {}
    for _, n in ipairs({"1Too1l","1Avata1rOrigina1l","1Updat1eAvata1r","1Playe1rTrigge1rEven1t","1Player1sHous1e","1Clea1rTool1s","1Jo1b"}) do
        local r = findRemote(n)
        table.insert(results, n .. ": " .. (r and "OK" or "MISSING"))
    end
    notify("Remotes", table.concat(results, " | "), 8)
end })
KillDebug:AddLabel("PlayerTrigEvent: checking...")
task.delay(1, function()
    local trig = getPlayerTrigRemote()
    -- Orion labels are static; notify instead
    if not trig then notify("Remotes", "PlayerTrigEvent MISSING", 5) end
end)

-- ============================================================
-- AVATAR TAB
-- ============================================================
local AvRefresh = AvatarTab:AddSection({ Name = "Refresh / Copy" })
AvRefresh:AddButton({ Name = "Refresh Character", Callback = function()
    local ok, err = refreshCharacter()
    if ok then notify("Avatar", "Refreshed", 2)
    else notify("Avatar", tostring(err), 3) end
end })
AvRefresh:AddButton({ Name = "Copy Body Colors", Callback = function()
    local t = S.target
    if not t then notify("Avatar", "Select target first (Teleport tab)", 3) return end
    local ok, err = copyBodyColors(t)
    if ok then notify("Avatar", "Colors from " .. t.Name, 3)
    else notify("Avatar", tostring(err), 3) end
end })
AvRefresh:AddButton({ Name = "Copy Full Avatar", Callback = function()
    local t = S.target
    if not t then notify("Avatar", "Select target first", 3) return end
    local ok, res = copyFullAvatar(t)
    if ok then notify("Avatar", "Copied " .. tostring(res) .. " assets from " .. t.Name, 4)
    else notify("Avatar", tostring(res), 3) end
end })

local AvItems = AvatarTab:AddSection({ Name = "Items" })
local function itemBtn(label, id)
    AvItems:AddButton({ Name = label, Callback = function()
        local ok, err = wearItem(id)
        if ok then notify("Avatar", label, 2)
        else notify("Avatar", tostring(err), 3) end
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

local AvChars = AvatarTab:AddSection({ Name = "Characters" })
local function charBtn(label, parts, name)
    local ok, err = setCharacterChange(parts, name or "APEX")
    if ok then notify("Avatar", label, 2)
    else notify("Avatar", tostring(err), 3) end
end
AvChars:AddButton({ Name = "Headless", Callback = function() charBtn("Headless", {1,1,1,1,1,134082579}) end })
AvChars:AddButton({ Name = "The Overseer", Callback = function() charBtn("Overseer", {81725326,81725366,81725392,1,1,1}) end })
AvChars:AddButton({ Name = "French Fries Gang", Callback = function() charBtn("Fries Gang", {5392155773,5392150804,5392146467,5392152751,5392148570,1}) end })
AvChars:AddButton({ Name = "Korblox", Callback = function() charBtn("Korblox", {139607770,139607625,139607570,139607718,139607673,1}) end })
AvChars:AddButton({ Name = "Ice Knight", Callback = function() charBtn("Ice Knight", {1,139572697,139572600,139572888,139572789,139572973}) end })
AvChars:AddButton({ Name = "Small Men (Troll)", Callback = function()
    charBtn("Small Men", {14731377941,14731377894,14731377875,14731384498,14731377938,0}, "Stick Bug")
    wearItem(6564572490)
    local h = hum() if h then h.WalkSpeed = 90 end
end })

local AvHorror = AvatarTab:AddSection({ Name = "Horror Skins" })
local function horrorBtn(label, id)
    AvHorror:AddButton({ Name = label, Callback = function()
        local ok = wearItem(id)
        if ok then notify("Avatar", label, 2) end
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

-- ============================================================
-- HOUSE TAB
-- ============================================================
local HouseCtl = HouseTab:AddSection({ Name = "House Controls" })
HouseCtl:AddButton({ Name = "Curtains (Open/Close)", Callback = function()
    houseAction("Curtains") notify("House", "Curtains", 2)
end })
HouseCtl:AddButton({ Name = "Lock/Unlock Doors", Callback = function()
    houseAction("LockDoors") notify("House", "Doors", 2)
end })
HouseCtl:AddButton({ Name = "Garage Door", Callback = function()
    houseAction("GarageDoor") notify("House", "Garage", 2)
end })
HouseCtl:AddButton({ Name = "Fire ON", Callback = function()
    houseAction("PlayerWantsFireOnFirePassNotShowingAnyone") notify("House", "Fire", 3)
end })

local HouseAct = HouseTab:AddSection({ Name = "House Actions" })
HouseAct:AddButton({ Name = "Sell House", Callback = function()
    houseChoice("PlayerSellHouse") notify("House", "Sold", 2)
end })
local function tryUnbanHouse()
    local re, choice = getHouseRemote(), getHouseChoiceRemote()
    local attempts = {
        {remote = re, args = {"UnbanHouse"}}, {remote = re, args = {"RemoveHouseBan"}},
        {remote = re, args = {"Unban"}}, {remote = choice, args = {"UnbanHouse"}},
        {remote = choice, args = {"RemoveHouseBan"}},
    }
    for _, a in ipairs(attempts) do
        if a.remote then pcall(function() a.remote:FireServer(unpack(a.args)) end) end
    end
end
HouseAct:AddButton({ Name = "Remove House Ban (Try)", Callback = function()
    tryUnbanHouse() notify("House", "Unban attempt sent", 2)
end })
HouseAct:AddToggle({ Name = "Auto Unban House", Default = false, Flag = "autounban",
    Callback = function(v)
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

-- ============================================================
-- MUSIC TAB
-- ============================================================
local MusicCust = MusicTab:AddSection({ Name = "Custom ID" })
local musicId = ""
MusicCust:AddTextbox({ Name = "Music ID", Default = "", TextDisappear = false,
    Callback = function(v) musicId = v end })
MusicCust:AddButton({ Name = "Play Music", Callback = function()
    if musicId ~= "" then playCarMusic(musicId) notify("Music", "Playing " .. musicId, 2)
    else notify("Music", "Enter ID first", 3) end
end })

local MusicSiren = MusicTab:AddSection({ Name = "Sirens" })
local function musicBtn(sec, label, id)
    sec:AddButton({ Name = label, Callback = function() playCarMusic(id) notify("Music", label, 2) end })
end
musicBtn(MusicSiren, "Sirene", "530137633")
musicBtn(MusicSiren, "Siren Head", "5681392704")
musicBtn(MusicSiren, "Siren Head Alert", "5681392074")
musicBtn(MusicSiren, "Alert", "1001651643")
musicBtn(MusicSiren, "Nuke Siren", "6525690145")
musicBtn(MusicSiren, "WarGames Alarm", "4526853870")

local MusicSongs = MusicTab:AddSection({ Name = "Songs" })
musicBtn(MusicSongs, "Moskau", "135055100")
musicBtn(MusicSongs, "Darkie", "7886361473")
musicBtn(MusicSongs, "2 Guns", "17422075096")
musicBtn(MusicSongs, "Bomba", "6896306675")
musicBtn(MusicSongs, "Mafia", "6674211522")

local MusicScary = MusicTab:AddSection({ Name = "Scary / Funny" })
musicBtn(MusicScary, "Torture Scream", "147758746")
musicBtn(MusicScary, "Scary Scream", "8325519723")
musicBtn(MusicScary, "Kira Laugh", "6189662330")
musicBtn(MusicScary, "Demon Song", "3441003140")
musicBtn(MusicScary, "Coca Cola ESTUNA", "7944055563")
musicBtn(MusicScary, "Funny Scream", "9094639541")

-- ============================================================
-- PROTECTION TAB
-- ============================================================
local function syncProtect()
    local anyOn = S.antiVoid or S.antiFling or S.antiSit or S.antiTP
        or S.antiRagdoll or S.antiFreeze or S.antiInvis or S.antiBring
        or S.antiCar or S.antiBug or S.antiKick
    setLoop("protect", anyOn, RunService.Heartbeat, function()
        local r = hrp() if not r then return end
        local h = hum()
        local now = os.clock()
        if S.antiVoid and r.Position.Y < -60 then
            r.CFrame = CFrame.new(0, 65, 0) r.AssemblyLinearVelocity = Vector3.zero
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
            if c then for _, d in ipairs(c:GetDescendants()) do
                if (d:IsA("BasePart") or d:IsA("Decal")) and d.LocalTransparencyModifier > 0.5 then
                    d.LocalTransparencyModifier = 0
                end
            end end
        end
        if S.antiCar then
            local v = r.AssemblyLinearVelocity
            if v.Magnitude > 450 then r.AssemblyLinearVelocity = Vector3.zero end
        end
        if S.antiBug and h and h.Health < h.MaxHealth * 0.5 then pcall(function() h.Health = h.MaxHealth end) end
        if S.antiKick and h and h.Health <= 0 then pcall(function() h.Health = h.MaxHealth end) end
        if S.antiTP or S.antiBring then
            if S.lastSafeFramePos and S.lastSafeFrameTime then
                local dt = now - S.lastSafeFrameTime
                if dt > 0 and dt < 0.15 then
                    local dist = (r.Position - S.lastSafeFramePos).Magnitude
                    if dist > 200 then
                        r.CFrame = CFrame.new(S.lastSafeFramePos)
                        r.AssemblyLinearVelocity = Vector3.zero
                        S.lastSafeFramePos = nil S.lastSafeFrameTime = nil
                        return
                    end
                end
            end
            S.lastSafeFramePos = r.Position S.lastSafeFrameTime = now
        else
            S.lastSafeFramePos = nil S.lastSafeFrameTime = nil
        end
    end)
end

local ProtCore = ProtectionTab:AddSection({ Name = "Core" })
ProtCore:AddToggle({ Name = "Anti-Void", Default = false, Flag = "antivoid",
    Callback = function(v) S.antiVoid = v syncProtect() end })
ProtCore:AddToggle({ Name = "Anti-Fling", Default = false, Flag = "antifling",
    Callback = function(v) S.antiFling = v syncProtect() end })
ProtCore:AddToggle({ Name = "Anti-Sit", Default = false, Flag = "antisit",
    Callback = function(v) S.antiSit = v syncProtect() end })
ProtCore:AddToggle({ Name = "Anti-Ragdoll", Default = false, Flag = "antiragdoll",
    Callback = function(v) S.antiRagdoll = v syncProtect() end })
ProtCore:AddToggle({ Name = "Anti-Freeze", Default = false, Flag = "antifreeze",
    Callback = function(v) S.antiFreeze = v syncProtect() end })
ProtCore:AddToggle({ Name = "Anti-Jump", Default = false, Flag = "antijump",
    Callback = function(v) S.antiJump = v end })
ProtCore:AddToggle({ Name = "Anti-Kick (metatable)", Default = false, Flag = "antikick",
    Callback = function(v)
        S.antiKick = v
        if S.antiKickHooked then return end
        local ok, mt = pcall(getrawmetatable, game)
        if not ok or not mt then return end
        pcall(setreadonly, mt, false)
        local oldNamecall = mt.__namecall
        mt.__namecall = newcclosure(function(self, ...)
            if S.antiKick and getnamecallmethod() == "Kick" then return nil end
            return oldNamecall(self, ...)
        end)
        S.antiKickHooked = true
        syncProtect()
    end })

local ProtAdv = ProtectionTab:AddSection({ Name = "Advanced" })
ProtAdv:AddToggle({ Name = "Anti-Car", Default = false, Flag = "anticar",
    Callback = function(v) S.antiCar = v syncProtect() end })
ProtAdv:AddToggle({ Name = "Anti-Bug (Auto-Heal)", Default = false, Flag = "antibug",
    Callback = function(v) S.antiBug = v syncProtect() end })
ProtAdv:AddToggle({ Name = "Anti-TP", Default = false, Flag = "antitp",
    Callback = function(v) S.antiTP = v syncProtect() end })
ProtAdv:AddToggle({ Name = "Anti-Bring", Default = false, Flag = "antibring",
    Callback = function(v) S.antiBring = v syncProtect() end })
ProtAdv:AddToggle({ Name = "Anti-Invisible", Default = false, Flag = "antiinvis",
    Callback = function(v) S.antiInvis = v syncProtect() end })
ProtAdv:AddButton({ Name = "Reset Character", Callback = function()
    local h = hum() if h then h.Health = 0 end
end })

-- ============================================================
-- MISC TAB
-- ============================================================
local ServerSec = MiscTab:AddSection({ Name = "Server" })
ServerSec:AddButton({ Name = "Rejoin Server", Callback = function()
    pcall(function() TS:Teleport(game.PlaceId, LP) end)
    notify("Rejoin", "Teleporting...", 3)
end })
ServerSec:AddToggle({ Name = "Chat Spam", Default = false, Flag = "spam",
    Callback = function(v)
        S.spam = v
        if v then
            task.spawn(function()
                while S.spam do
                    if S.spamTxt ~= "" then
                        pcall(function()
                            local evt = RS:FindFirstChild("DefaultChatSystemChatEvents")
                            if evt then
                                local req = evt:FindFirstChild("SayMessageRequest")
                                if req then req:FireServer(S.spamTxt, "All") return end
                            end
                        end)
                    end
                    task.wait(S.spamD)
                end
            end)
        end
    end })
ServerSec:AddSlider({ Name = "Spam Delay", Min = 1, Max = 10, Default = 1, Increment = 1, ValueName = "s",
    Callback = function(v) S.spamD = v end })
ServerSec:AddButton({ Name = "Fix Movement", Callback = function()
    local h, r = hum(), hrp()
    if h then pcall(function()
        h.PlatformStand = false h.WalkSpeed = 16 h.UseJumpPower = true h.JumpPower = 50 h.AutoRotate = true
    end) end
    if r then pcall(function()
        for _, n in ipairs({"APEX_Vel","APEX_Gyro","APEX_CarVel"}) do
            local o = r:FindFirstChild(n) if o then o:Destroy() end
        end
        r.Anchored = false
    end) end
    for k in pairs(S.padHold) do S.padHold[k] = false end
    local tb = UIS:GetFocusedTextBox()
    if tb then pcall(function() tb:ReleaseFocus() end) end
    notify("Movement", "Fixed", 2)
end })

local JobSec = MiscTab:AddSection({ Name = "Jobs / Tools" })
JobSec:AddButton({ Name = "Bank Job (Police)", Callback = function()
    giveJob("5183368649", "17441252635") notify("Job", "Bank Job", 2)
end })
JobSec:AddButton({ Name = "Get Bomb", Callback = function()
    local ok, err = giveSelfTool("Bomb")
    if ok then notify("Tool", "Bomb", 2) else notify("Tool", tostring(err), 3) end
end })
JobSec:AddButton({ Name = "Get Bank KeyCard", Callback = function()
    local ok, err = giveSelfTool("BankKeyCard")
    if ok then notify("Tool", "KeyCard", 2) else notify("Tool", tostring(err), 3) end
end })
JobSec:AddButton({ Name = "Get Couch", Callback = function()
    local ok, err = giveSelfTool("Couch")
    if ok then notify("Tool", "Couch", 2) else notify("Tool", tostring(err), 3) end
end })

local ExtraSec = MiscTab:AddSection({ Name = "Extras" })
ExtraSec:AddToggle({ Name = "Shiftlock", Default = false, Flag = "shiftlock",
    Callback = function(v)
        S.shiftlock = v
        pcall(function() LP.DevEnableMouseLock = v end)
    end })
ExtraSec:AddButton({ Name = "Unload / Destroy", Callback = function()
    if _G.ApexBH_Cleanup then pcall(_G.ApexBH_Cleanup) end
end })

-- ============================================================
-- EVENTS
-- ============================================================
addConn(UIS.JumpRequest:Connect(function()
    if S.antiJump then return end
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
    task.wait(0.4)
    if S.noclip then
        S.noclip = false
        -- re-enable via toggle logic
        local c = char()
        if c then
            S.noclip = true
            S.noclipConn = RunService.Stepped:Connect(function()
                if not S.noclip then return end
                local cc = char() if not cc then return end
                for _, p in ipairs(cc:GetDescendants()) do
                    if p:IsA("BasePart") and p.CanCollide then pcall(function() p.CanCollide = false end) end
                end
            end)
            addConn(S.noclipConn)
        end
    end
    if S.inv then
        local c = char()
        if c then for _, d in ipairs(c:GetDescendants()) do
            if d:IsA("BasePart") or d:IsA("Decal") then
                pcall(function() d.LocalTransparencyModifier = 1 end)
            end
        end end
    end
end))

-- ============================================================
-- CLEANUP
-- ============================================================
local function cleanup()
    S.spam = false S.carFly = false S.fly = false S.freecam = false S.esp = false
    S.glue = false S.headsit = false S.view = false S.inv = false
    S.rainbow = false S.speed = false S.jump = false
    S.antiVoid = false S.antiFling = false S.antiSit = false S.antiTP = false
    S.antiRagdoll = false S.antiFreeze = false S.antiInvis = false S.antiBring = false
    S.antiCar = false S.antiBug = false S.antiKick = false S.antiJump = false
    S.autoUnban = false S.noclip = false

    if S.noclipConn then pcall(function() S.noclipConn:Disconnect() end) S.noclipConn = nil end
    if S.unbanConn then pcall(function() S.unbanConn:Disconnect() end) S.unbanConn = nil end

    local r = hrp()
    if r then for _, n in ipairs({"APEX_Vel","APEX_Gyro"}) do
        local o = r:FindFirstChild(n) if o then pcall(function() o:Destroy() end) end
    end end
    if S.carRoot then
        local bv = S.carRoot:FindFirstChild("APEX_CarVel")
        if bv then pcall(function() bv:Destroy() end) end
        S.carRoot = nil
    end

    local h = hum()
    if h then pcall(function()
        h.WalkSpeed = 16 h.UseJumpPower = true h.JumpPower = 50
        h.AutoRotate = true h.PlatformStand = false
    end) end

    pcall(function() workspace.Gravity = S.origGravity end)
    pcall(function()
        Light.Ambient = S.origAmbient
        Light.OutdoorAmbient = S.origOutdoor
        Light.Brightness = S.origBrightness
    end)

    clearESP()
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    for _, c in pairs(loops) do pcall(function() c:Disconnect() end) end
    table.clear(conns) table.clear(loops)

    for _, ch in ipairs(workspace:GetChildren()) do
        if ch.Name:sub(1, 5) == "APEX_" then pcall(function() ch:Destroy() end) end
    end
    for _, ch in ipairs(Light:GetChildren()) do
        if ch.Name:sub(1, 5) == "APEX_" then pcall(function() ch:Destroy() end) end
    end

    pcall(function() OrionLib:Destroy() end)

    _G.ApexBH_Cleanup = nil
    getgenv().APEX_Cleanup = nil
end

_G.ApexBH_Cleanup = cleanup
getgenv().APEX_Cleanup = cleanup

-- REQUIRED at the end for Orion
OrionLib:Init()
notify("APEX HUB", "v5 Loaded - " .. LP.Name, 4)