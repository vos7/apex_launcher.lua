if _G.ApexScanner_Cleanup then pcall(_G.ApexScanner_Cleanup) end

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local StarterPlayer = game:GetService("StarterPlayer")
local StarterGui = game:GetService("StarterGui")
local StarterPack = game:GetService("StarterPack")
local SoundService = game:GetService("SoundService")
local Teams = game:GetService("Teams")
local Lighting = game:GetService("Lighting")
local Marketplace = game:GetService("MarketplaceService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local LP = Players.LocalPlayer

local CONFIG_FILE = "ApexBH_Settings.json"
local AIRFLOW_CACHE = "Airflow_Cache.luau"

local S = {
    spyOnStart = false,
    testerPath = "",
    testerArgs = "",
    autoRescan = false,
    partAttrs = false,
}

local D = {
    remotes = {}, functions = {},
    attributes = {}, values = {}, tools = {}, scripts = {},
    clickDetectors = {}, proximityPrompts = {},
    workspaceTop = {}, players = {}, vulns = {},
    scanTime = 0,
    scanning = false,
    processed = 0,
}

local productName = nil
local spyEnabled = false
local spyLog = {}
local spyDirty = false
local spyHookFn = nil
local oldNamecall = nil
local testerResult = ""
local Window = nil

local conns = {}
local loops = {}

local function addConn(c)
    table.insert(conns, c)
    return c
end

local function setLoop(n, on, ev, fn)
    if on and not loops[n] and ev and fn then
        loops[n] = ev:Connect(fn)
    elseif not on and loops[n] then
        loops[n]:Disconnect()
        loops[n] = nil
    end
end

local function loadAirflow()
    local function trySource(src)
        if type(src) ~= "string" or #src < 500 then return nil end
        local fn, err = loadstring(src)
        if not fn then
            print("[APEX SCANNER] Airflow loadstring fail: " .. tostring(err))
            return nil
        end
        local ok, res = pcall(fn)
        if not ok then
            print("[APEX SCANNER] Airflow exec fail: " .. tostring(res))
            return nil
        end
        if type(res) == "table" and type(res.CreateWindow) == "function" then
            return res
        end
        local genv = (type(getgenv) == "function" and getgenv()) or _G
        if type(genv.Library) == "table" and type(genv.Library.CreateWindow) == "function" then
            return genv.Library
        end
        if type(genv.Airflow) == "table" and type(genv.Airflow.CreateWindow) == "function" then
            return genv.Airflow
        end
        print("[APEX SCANNER] Airflow returned unexpected type: " .. typeof(res))
        return nil
    end

    local urls = {
        "https://raw.githubusercontent.com/bobloscript/Robly_Airflow/main/Source.luau",
    }

    for _, u in ipairs(urls) do
        local ok, src = pcall(game.HttpGet, game, u)
        if ok and type(src) == "string" and #src > 1000 then
            local lib = trySource(src)
            if lib then
                pcall(function()
                    if type(writefile) == "function" then
                        writefile(AIRFLOW_CACHE, src)
                    end
                end)
                return lib
            end
        else
            print("[APEX SCANNER] Airflow HTTP fail: " .. tostring(u) .. " -> " .. tostring(src))
        end
    end

    if type(isfile) == "function" and isfile(AIRFLOW_CACHE) then
        local ok, src = pcall(readfile, AIRFLOW_CACHE)
        if ok and type(src) == "string" then
            local lib = trySource(src)
            if lib then
                print("[APEX SCANNER] Airflow loaded from local cache")
                return lib
            end
        end
    end

    return nil
end

local Airflow = loadAirflow()
if not Airflow then
    error("Airflow load failed - check network or Airflow_Cache.luau")
end

local function copyText(text)
    local s = tostring(text)
    local ok = pcall(function()
        if type(setclipboard) == "function" then setclipboard(s) end
    end)
    if not ok then
        pcall(function()
            if type(toclipboard) == "function" then toclipboard(s) end
        end)
    end
end

local function notify(t)
    if type(t) == "string" then
        t = { Title = "APEX SCAN", Content = t, Type = "info", Duration = 5 }
    end
    local sent = false
    pcall(function()
        if type(Airflow.Notify) == "function" then
            Airflow:Notify(t)
            sent = true
        end
    end)
    if not sent and Window then
        pcall(function()
            if type(Window.Notify) == "function" then
                Window:Notify(t)
                sent = true
            end
        end)
    end
    print("[APEX SCAN] " .. tostring(t.Title) .. ": " .. tostring(t.Content))
end

local function loadConfig()
    if type(isfile) ~= "function" or type(readfile) ~= "function" then return end
    if not isfile(CONFIG_FILE) then return end
    local ok, content = pcall(readfile, CONFIG_FILE)
    if not ok or type(content) ~= "string" or #content == 0 then return end
    local ok2, data = pcall(function() return HttpService:JSONDecode(content) end)
    if not ok2 or type(data) ~= "table" then return end
    local sc = data.scanner
    if type(sc) == "table" then
        for k, v in pairs(sc) do
            if S[k] ~= nil and type(v) == type(S[k]) then S[k] = v end
        end
    end
end

local function saveConfig()
    if type(writefile) ~= "function" then return false end
    local data = {}
    if type(isfile) == "function" and type(readfile) == "function" and isfile(CONFIG_FILE) then
        local ok, content = pcall(readfile, CONFIG_FILE)
        if ok and type(content) == "string" and #content > 0 then
            local ok2, dec = pcall(function() return HttpService:JSONDecode(content) end)
            if ok2 and type(dec) == "table" then data = dec end
        end
    end
    data.scanner = S
    return pcall(function()
        writefile(CONFIG_FILE, HttpService:JSONEncode(data))
    end)
end

local function resetConfig()
    if type(isfile) ~= "function" or type(readfile) ~= "function" or type(writefile) ~= "function" then return end
    if not isfile(CONFIG_FILE) then return end
    local ok, content = pcall(readfile, CONFIG_FILE)
    if not ok or type(content) ~= "string" then return end
    local ok2, data = pcall(function() return HttpService:JSONDecode(content) end)
    if not ok2 or type(data) ~= "table" then return end
    data.scanner = nil
    if next(data) then
        pcall(function() writefile(CONFIG_FILE, HttpService:JSONEncode(data)) end)
    elseif type(delfile) == "function" then
        pcall(delfile, CONFIG_FILE)
    end
end

loadConfig()

local KEYWORDS = {
    "fly","noclip","speed","jump","tp","teleport","aim","hit","damage",
    "kill","money","cash","admin","give","spawn","set","change","update",
    "trigger","event","action","equip","wear","house","car","vehicle",
    "job","role","name","color","rgb","music","sound","fire","ban",
    "kick","god","inf","reset","clear","remove","add","player","character",
    "health","heal","shield","aura","effect","power","boost","glue","freeze",
}

local function isInteresting(name)
    if type(name) ~= "string" then return nil end
    local ln = name:lower()
    for _, kw in ipairs(KEYWORDS) do
        if ln:find(kw, 1, true) then return kw end
    end
    return nil
end

local function getPath(inst)
    local parts = {}
    local cur = inst
    while cur and cur ~= game do
        table.insert(parts, 1, cur.Name)
        cur = cur.Parent
    end
    return table.concat(parts, "/")
end

local function getLuaPath(inst)
    local parts = {}
    local cur = inst
    while cur and cur ~= game do
        local parent = cur.Parent
        if parent == game then
            local ok, svc = pcall(function() return game:GetService(cur.ClassName) end)
            if ok and svc then
                table.insert(parts, 1, string.format('game:GetService("%s")', cur.ClassName))
            else
                table.insert(parts, 1, string.format('game:FindFirstChild(%q)', cur.Name))
            end
        else
            local key = cur.Name
            if key:match("^[%a_][%w_]*$") then
                table.insert(parts, 1, "." .. key)
            else
                table.insert(parts, 1, string.format('[%q]', key))
            end
        end
        cur = parent
    end
    return table.concat(parts)
end

local function resolvePath(path)
    if type(path) ~= "string" or path == "" then return nil end
    local cur = game
    for part in string.gmatch(path, "[^/]+") do
        local nxt
        if cur == game then
            nxt = game:FindFirstChild(part)
            if not nxt then
                local ok, svc = pcall(function() return game:GetService(part) end)
                if ok then nxt = svc end
            end
        else
            nxt = cur:FindFirstChild(part)
        end
        if not nxt then return nil end
        cur = nxt
    end
    return cur
end

local function formatValue(v)
    local t = typeof(v)
    if t == "Instance" then return getPath(v) end
    if t == "Color3" then
        return string.format("Color3(%d,%d,%d)",
            math.floor(v.R * 255), math.floor(v.G * 255), math.floor(v.B * 255))
    end
    if t == "Vector3" then
        return string.format("Vector3(%.2f,%.2f,%.2f)", v.X, v.Y, v.Z)
    end
    if t == "Vector2" then
        return string.format("Vector2(%.2f,%.2f)", v.X, v.Y)
    end
    if t == "CFrame" then return tostring(v) end
    if t == "BrickColor" then return tostring(v) end
    return tostring(v)
end

local function sortItems(items)
    table.sort(items, function(a, b)
        if a.interesting and not b.interesting then return true end
        if not a.interesting and b.interesting then return false end
        return (a.name or "") < (b.name or "")
    end)
end

local scanDoneCallbacks = {}

local function processOne(d, origin, seenTools)
    if d:IsA("RemoteEvent") or d:IsA("UnreliableRemoteEvent") then
        table.insert(D.remotes, {
            name = d.Name, path = getPath(d), lua = getLuaPath(d),
            parent = d.Parent and d.Parent.Name or "",
            class = d.ClassName, origin = origin,
            interesting = isInteresting(d.Name),
        })
    elseif d:IsA("RemoteFunction") then
        table.insert(D.functions, {
            name = d.Name, path = getPath(d), lua = getLuaPath(d),
            parent = d.Parent and d.Parent.Name or "",
            class = d.ClassName, origin = origin,
            interesting = isInteresting(d.Name),
        })
    elseif d:IsA("BindableEvent") then
        table.insert(D.remotes, {
            name = d.Name, path = getPath(d), lua = getLuaPath(d),
            parent = d.Parent and d.Parent.Name or "",
            class = d.ClassName, origin = origin,
            interesting = isInteresting(d.Name),
        })
    elseif d:IsA("BindableFunction") then
        table.insert(D.functions, {
            name = d.Name, path = getPath(d), lua = getLuaPath(d),
            parent = d.Parent and d.Parent.Name or "",
            class = d.ClassName, origin = origin,
            interesting = isInteresting(d.Name),
        })
    end

    if d:IsA("LocalScript") or d:IsA("Script") or d:IsA("ModuleScript") then
        local disabled = false
        pcall(function() disabled = d.Disabled end)
        table.insert(D.scripts, {
            name = d.Name, path = getPath(d), lua = getLuaPath(d),
            class = d.ClassName, origin = origin,
            disabled = disabled, interesting = isInteresting(d.Name),
        })
    end

    if d:IsA("ValueBase") then
        local valStr = ""
        pcall(function() valStr = formatValue(d.Value) end)
        local valKey = tostring(valStr)
        table.insert(D.values, {
            name = d.Name, path = getPath(d), lua = getLuaPath(d),
            class = d.ClassName, origin = origin, value = valKey,
            interesting = isInteresting(d.Name) or isInteresting(valKey),
        })
    end

    if d:IsA("Tool") then
        if not seenTools[d] then
            seenTools[d] = true
            table.insert(D.tools, {
                name = d.Name, path = getPath(d), lua = getLuaPath(d),
                class = d.ClassName, origin = origin,
                interesting = isInteresting(d.Name),
            })
        end
    end

    if d:IsA("ClickDetector") then
        table.insert(D.clickDetectors, {
            name = d.Name, path = getPath(d), lua = getLuaPath(d),
            parent = d.Parent and d.Parent.Name or "",
            origin = origin, maxDist = d.MaxActivationDistance,
            interesting = isInteresting(d.Name),
        })
    elseif d:IsA("ProximityPrompt") then
        table.insert(D.proximityPrompts, {
            name = d.Name, path = getPath(d), lua = getLuaPath(d),
            parent = d.Parent and d.Parent.Name or "",
            origin = origin,
            actionText = d.ActionText,
            objectText = d.ObjectText,
            holdDuration = d.HoldDuration,
            maxDist = d.MaxActivationDistance,
            interesting = isInteresting(d.Name)
                or isInteresting(d.ActionText)
                or isInteresting(d.ObjectText),
        })
    end

    if (not d:IsA("BasePart")) or S.partAttrs then
        local ok, attrs = pcall(d.GetAttributes, d)
        if ok and attrs and next(attrs) then
            local filtered = {}
            local anyI = false
            for k, v in pairs(attrs) do
                local lk = string.lower(k)
                if not lk:find("rbx", 1, true) and not lk:find("archivable", 1, true) then
                    filtered[k] = v
                    if not anyI and isInteresting(k) then anyI = true end
                end
            end
            if next(filtered) then
                table.insert(D.attributes, {
                    name = d.Name, path = getPath(d), lua = getLuaPath(d),
                    class = d.ClassName, origin = origin,
                    attrs = filtered, interesting = anyI,
                })
            end
        end
    end
end

local function scanAllAsync()
    if D.scanning then return end
    D.scanning = true
    D.processed = 0
    task.spawn(function()
        local t0 = os.clock()
        D.remotes = {}
        D.functions = {}
        D.attributes = {}
        D.values = {}
        D.tools = {}
        D.scripts = {}
        D.clickDetectors = {}
        D.proximityPrompts = {}
        D.workspaceTop = {}
        D.players = {}
        D.vulns = {}

        local seenTools = {}

        local roots = {
            { inst = RS, origin = "RS" },
            { inst = Workspace, origin = "WS" },
            { inst = StarterPlayer, origin = "SP" },
            { inst = StarterGui, origin = "SG" },
            { inst = StarterPack, origin = "STP" },
            { inst = Lighting, origin = "LT" },
            { inst = SoundService, origin = "SS" },
            { inst = Teams, origin = "TM" },
        }

        for _, root in ipairs(roots) do
            if root.inst then
                local ok, desc = pcall(root.inst.GetDescendants, root.inst)
                if ok and desc then
                    for _, d in ipairs(desc) do
                        pcall(processOne, d, root.origin, seenTools)
                        D.processed = D.processed + 1
                        if D.processed % 1500 == 0 then
                            task.wait()
                        end
                    end
                end
            end
            task.wait()
        end

        for _, c in ipairs(Workspace:GetChildren()) do
            local cc, dc = 0, 0
            pcall(function()
                cc = #c:GetChildren()
                dc = #c:GetDescendants()
            end)
            table.insert(D.workspaceTop, {
                name = c.Name, path = getPath(c), lua = getLuaPath(c),
                class = c.ClassName, origin = "WS",
                children = cc, descendants = dc,
                interesting = isInteresting(c.Name),
            })
        end

        for _, c in ipairs(RS:GetChildren()) do
            local cc, dc = 0, 0
            pcall(function()
                cc = #c:GetChildren()
                dc = #c:GetDescendants()
            end)
            table.insert(D.workspaceTop, {
                name = c.Name, path = getPath(c), lua = getLuaPath(c),
                class = c.ClassName, origin = "RS",
                children = cc, descendants = dc,
                interesting = isInteresting(c.Name),
            })
        end

        for _, p in ipairs(Players:GetPlayers()) do
            local pa, ca = {}, {}
            pcall(function() pa = p:GetAttributes() end)
            if p.Character then
                pcall(function() ca = p.Character:GetAttributes() end)
            end
            local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
            local bp = p:FindFirstChild("Backpack")
            local bpTools = {}
            if bp then
                for _, t in ipairs(bp:GetChildren()) do
                    if t:IsA("Tool") then
                        table.insert(bpTools, t.Name)
                        if not seenTools[t] then
                            seenTools[t] = true
                            table.insert(D.tools, {
                                name = t.Name, path = getPath(t), lua = getLuaPath(t),
                                class = t.ClassName, origin = "BP",
                                interesting = isInteresting(t.Name),
                            })
                        end
                    end
                end
            end

            local equipped = ""
            if p.Character then
                for _, t in ipairs(p.Character:GetChildren()) do
                    if t:IsA("Tool") then
                        equipped = t.Name
                        if not seenTools[t] then
                            seenTools[t] = true
                            table.insert(D.tools, {
                                name = t.Name, path = getPath(t), lua = getLuaPath(t),
                                class = t.ClassName, origin = "EQ",
                                interesting = isInteresting(t.Name),
                            })
                        end
                    end
                end
            end

            table.insert(D.players, {
                name = p.Name,
                path = "Players/" .. p.Name,
                lua = "Players:FindFirstChild(" .. string.format("%q", p.Name) .. ")",
                display = p.DisplayName,
                userId = p.UserId,
                team = p.Team and p.Team.Name or "None",
                attrs = pa,
                charAttrs = ca,
                health = hum and hum.Health or 0,
                maxHealth = hum and hum.MaxHealth or 0,
                state = hum and tostring(hum:GetState()) or "None",
                walkSpeed = hum and hum.WalkSpeed or 0,
                jumpPower = hum and hum.JumpPower or 0,
                seated = hum and hum.SeatPart and hum.SeatPart.Name or "",
                backpack = bpTools,
                equipped = equipped,
                isLocal = p == LP,
                interesting = next(pa) ~= nil or next(ca) ~= nil,
            })
        end

        local function addVuln(sev, title, detail, path, lua)
            table.insert(D.vulns, {
                name = title, path = path or "", lua = lua or "",
                sev = sev, title = title, detail = detail, interesting = true,
            })
        end

        for _, r in ipairs(D.remotes) do
            if r.interesting then
                addVuln("high", "RemoteEvent [" .. r.interesting .. "]", r.name, r.path, r.lua)
            end
        end
        for _, r in ipairs(D.functions) do
            if r.interesting then
                addVuln("high", "RemoteFunction [" .. r.interesting .. "]", r.name, r.path, r.lua)
            end
        end
        for _, s in ipairs(D.scripts) do
            if s.interesting then
                addVuln("medium", "Script [" .. s.interesting .. "]", s.name .. " (" .. s.class .. ")", s.path, s.lua)
            end
        end
        for _, t in ipairs(D.tools) do
            if t.interesting then
                addVuln("low", "Tool [" .. t.interesting .. "]", t.name, t.path, t.lua)
            end
        end
        for _, v in ipairs(D.values) do
            if v.interesting then
                addVuln("low", "Value [" .. tostring(v.interesting) .. "]", v.name .. " = " .. v.value, v.path, v.lua)
            end
        end

        if #D.players > 0 then
            local noA = 0
            for _, p in ipairs(D.players) do
                if not next(p.attrs) and not next(p.charAttrs) then noA = noA + 1 end
            end
            if noA == #D.players then
                addVuln("medium", "No Player Attributes",
                    "All players have no custom attributes - state is client-side or remote-driven",
                    "Players", "Players")
            end
        end

        local fpdh = Workspace.FallenPartsDestroyHeight
        if fpdh and fpdh > -500 then
            addVuln("low", "Standard Void Height",
                "FallenPartsDestroyHeight = " .. tostring(fpdh),
                "Workspace", "workspace")
        end

        for _, c in ipairs(D.clickDetectors) do
            if c.maxDist and c.maxDist > 100 then
                addVuln("medium", "High-Range ClickDetector",
                    c.name .. " dist=" .. tostring(c.maxDist), c.path, c.lua)
            end
        end

        for _, pp in ipairs(D.proximityPrompts) do
            if pp.holdDuration and pp.holdDuration <= 0.05
                and pp.maxDist and pp.maxDist >= 20 then
                addVuln("medium", "Instant Long-Range ProximityPrompt",
                    pp.name .. " hold=" .. tostring(pp.holdDuration) .. " dist=" .. tostring(pp.maxDist),
                    pp.path, pp.lua)
            end
        end

        sortItems(D.remotes)
        sortItems(D.functions)
        sortItems(D.attributes)
        sortItems(D.values)
        sortItems(D.tools)
        sortItems(D.scripts)
        sortItems(D.clickDetectors)
        sortItems(D.proximityPrompts)
        sortItems(D.workspaceTop)
        sortItems(D.players)
        sortItems(D.vulns)

        D.scanTime = os.clock() - t0
        D.scanning = false

        print(string.format(
            "[APEX SCAN] %.3fs | RE:%d RF:%d Attr:%d Val:%d Tool:%d Scr:%d CD:%d PP:%d Vulns:%d",
            D.scanTime, #D.remotes, #D.functions, #D.attributes, #D.values,
            #D.tools, #D.scripts, #D.clickDetectors, #D.proximityPrompts, #D.vulns))

        for _, cb in ipairs(scanDoneCallbacks) do
            pcall(cb)
        end
    end)
end

local function addSpyEntry(self, method, ...)
    local args = table.pack(...)
    local parts = {}
    for i = 1, args.n do
        local v = args[i]
        local tv = typeof(v)
        if tv == "Instance" then
            parts[i] = getPath(v)
        elseif type(v) == "string" then
            parts[i] = string.format("%q", v)
        elseif tv == "Color3" or tv == "Vector3" or tv == "CFrame" or tv == "BrickColor" then
            parts[i] = formatValue(v)
        elseif type(v) == "table" or type(v) == "userdata" then
            local ok, s = pcall(function() return HttpService:JSONEncode(v) end)
            parts[i] = (ok and s) and s or tostring(v)
        else
            parts[i] = tostring(v)
        end
    end
    table.insert(spyLog, 1, {
        time = os.date("%H:%M:%S"),
        name = self.Name,
        path = getPath(self),
        lua = getLuaPath(self),
        class = self.ClassName,
        method = method,
        argsText = table.concat(parts, ", "),
        interesting = isInteresting(self.Name),
    })
    if #spyLog > 200 then table.remove(spyLog) end
    spyDirty = true
end

local function startSpy()
    if spyEnabled then return true end
    local ok = pcall(function()
        if type(hookmetamethod) ~= "function" or type(getnamecallmethod) ~= "function" then
            error("no hookmetamethod")
        end
        spyHookFn = function(self, ...)
            local method = getnamecallmethod()
            if spyEnabled and (method == "FireServer" or method == "InvokeServer") then
                pcall(function()
                    if typeof(self) == "Instance"
                        and (self:IsA("RemoteEvent")
                            or self:IsA("UnreliableRemoteEvent")
                            or self:IsA("RemoteFunction")) then
                        addSpyEntry(self, method, ...)
                    end
                end)
            end
            return oldNamecall(self, ...)
        end
        oldNamecall = hookmetamethod(game, "__namecall", spyHookFn)
    end)
    if ok then
        spyEnabled = true
        return true
    end
    return false
end

local function stopSpy()
    spyEnabled = false
    if oldNamecall then
        pcall(function() hookmetamethod(game, "__namecall", oldNamecall) end)
        oldNamecall = nil
        spyHookFn = nil
    end
end

local function parseArgs(text)
    if text == nil or tostring(text):match("^%s*$") then return {} end
    local fn, err = loadstring("return " .. tostring(text))
    if not fn then return nil, tostring(err) end
    local packed = table.pack(pcall(fn))
    if not packed[1] then return nil, tostring(packed[2]) end
    local args = {}
    for i = 2, packed.n do
        table.insert(args, packed[i])
    end
    return args
end

pcall(function()
    if type(Airflow.PreloadIcons) == "function" then
        Airflow:PreloadIcons()
    end
end)

local okWin, errWin = pcall(function()
    Window = Airflow:CreateWindow({
        Name = "APEX SCANNER",
        LoadingSubtitle = LP.Name .. " - " .. tostring(game.PlaceId),
        ToggleKey = Enum.KeyCode.RightShift,
        Icon = "eye",
        Size = UDim2.fromOffset(900, 640),
    })
end)

if not okWin or not Window then
    error("CreateWindow failed: " .. tostring(errWin))
end

local function safeTab(name, icon)
    local ok, tab = pcall(function() return Window:CreateTab({ Name = name, Icon = icon }) end)
    if ok and tab then return tab end
    local ok2, tab2 = pcall(function() return Window:CreateTab({ Name = name, Icon = "info" }) end)
    if ok2 and tab2 then return tab2 end
    return nil
end

local OverviewTab = safeTab("Overview", "info")
local RemotesTab = safeTab("Remotes", "wifi")
local FuncsTab = safeTab("Functions", "code")
local AttrTab = safeTab("Attributes", "tag")
local DataTab = safeTab("Data", "database")
local ScriptsTab = safeTab("Scripts", "file")
local ClickTab = safeTab("Clickables", "mouse-pointer")
local StructTab = safeTab("Structure", "layers")
local PlayersTab = safeTab("Players", "users")
local VulnTab = safeTab("Vulnerabilities", "bug")
local LabTab = safeTab("Remote Lab", "terminal")

local function findContainerByInstance(inst)
    if typeof(inst) ~= "Instance" then return nil end
    local ok, list = pcall(function() return inst:FindFirstChildWhichIsA("UIListLayout", true) end)
    if ok and list and list.Parent then return list.Parent end
    local ok2, sf = pcall(function() return inst:FindFirstChildWhichIsA("ScrollingFrame", true) end)
    if ok2 and sf then return sf end
    if inst:IsA("Frame") or inst:IsA("ScrollingFrame") or inst:IsA("CanvasGroup") then
        return inst
    end
    return nil
end

local function extractContainer(gb)
    if not gb then return nil end
    local probeName = "APEX_PROBE_" .. tostring(math.random(100000, 999999))
    local probeObj = nil
    pcall(function()
        probeObj = gb:CreateButton({
            Name = probeName,
            Desc = "probe",
            Callback = function() end,
        })
    end)
    task.wait(0.03)

    local function getProbeInstance(obj)
        if typeof(obj) == "Instance" then return obj end
        if type(obj) ~= "table" then return nil end
        local keys = {
            "_fillHost", "Instance", "Frame", "Button", "Object",
            "Element", "Gui", "Root", "Holder", "_title"
        }
        for _, k in ipairs(keys) do
            local ok, v = pcall(function() return obj[k] end)
            if ok and typeof(v) == "Instance" then return v end
        end
        for _, v in pairs(obj) do
            if typeof(v) == "Instance" then return v end
        end
        return nil
    end

    local rowInst = getProbeInstance(probeObj)

    local function findUp(inst)
        local cur = inst
        for _ = 1, 12 do
            if not cur or not cur.Parent then break end
            local p = cur.Parent
            if p:FindFirstChildOfClass("UIListLayout")
                or p:FindFirstChildOfClass("UIGridLayout")
                or p:IsA("ScrollingFrame") then
                return p, cur
            end
            cur = p
        end
        return nil, inst
    end

    local container, destroyTarget = nil, nil
    if rowInst then
        container, destroyTarget = findUp(rowInst)
        if not container and rowInst.Parent then
            container = rowInst.Parent
            destroyTarget = rowInst
        end
    end

    if not container then
        local roots = {}
        local okH, hui = pcall(function() return gethui and gethui() end)
        if okH and hui then table.insert(roots, hui) end
        local pg = LP:FindFirstChild("PlayerGui")
        if pg then table.insert(roots, pg) end
        local cg = nil
        pcall(function() cg = game:GetService("CoreGui") end)
        if cg then table.insert(roots, cg) end

        for _, root in ipairs(roots) do
            local okD, desc = pcall(function() return root:GetDescendants() end)
            if okD and desc then
                for _, d in ipairs(desc) do
                    if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text == probeName then
                        local c, dt = findUp(d)
                        if c then
                            container = c
                            destroyTarget = dt
                            break
                        end
                    end
                end
            end
            if container then break end
        end
    end

    if destroyTarget and destroyTarget ~= container then
        pcall(function() destroyTarget:Destroy() end)
    elseif rowInst then
        pcall(function() rowInst:Destroy() end)
    end

    return container
end

local listRefreshers = {}

local function makeList(groupbox, itemsRef, formatter, placeholder, height, maxRender)
    local searchText = ""
    local pageSize = maxRender or 60
    local currentCap = pageSize

    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, -8, 0, height or 340)
    holder.LayoutOrder = -1
    holder.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
    holder.BorderSizePixel = 0

    local hc = Instance.new("UICorner")
    hc.CornerRadius = UDim.new(0, 8)
    hc.Parent = holder

    local hs = Instance.new("UIStroke")
    hs.Color = Color3.fromRGB(60, 80, 140)
    hs.Thickness = 1
    hs.Transparency = 0.5
    hs.Parent = holder

    local countLbl = Instance.new("TextLabel")
    countLbl.Size = UDim2.new(1, -16, 0, 18)
    countLbl.Position = UDim2.new(0, 8, 0, 4)
    countLbl.BackgroundTransparency = 1
    countLbl.TextColor3 = Color3.fromRGB(180, 180, 200)
    countLbl.Font = Enum.Font.Gotham
    countLbl.TextSize = 12
    countLbl.TextXAlignment = Enum.TextXAlignment.Left
    countLbl.Text = ""
    countLbl.Parent = holder

    local scroll = Instance.new("ScrollingFrame")
    scroll.Size = UDim2.new(1, -8, 1, -28)
    scroll.Position = UDim2.new(0, 4, 0, 24)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 4
    scroll.ScrollBarImageColor3 = Color3.fromRGB(80, 110, 210)
    scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scroll.Parent = holder

    local ll = Instance.new("UIListLayout")
    ll.Padding = UDim.new(0, 4)
    ll.SortOrder = Enum.SortOrder.LayoutOrder
    ll.Parent = scroll

    local render
    render = function()
        for _, c in ipairs(scroll:GetChildren()) do
            if c:IsA("TextButton") then
                pcall(function() c:Destroy() end)
            end
        end

        local items = itemsRef()
        local filtered = {}
        local q = searchText:lower()
        for _, it in ipairs(items) do
            if q == "" then
                table.insert(filtered, it)
            else
                local hay = (it.name or "") .. " " .. (it.path or "") .. " "
                    .. (it.parent or "") .. " " .. (it.class or "") .. " "
                    .. tostring(it.value or "") .. " " .. tostring(it.argsText or "")
                if hay:lower():find(q, 1, true) then
                    table.insert(filtered, it)
                end
            end
        end

        local cap = math.min(#filtered, currentCap)
        countLbl.Text = "Showing " .. cap .. " of " .. #filtered

        for i = 1, cap do
            local it = filtered[i]
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(1, 0, 0, 32)
            btn.BackgroundColor3 = Color3.fromRGB(28, 30, 40)
            btn.BorderSizePixel = 0
            btn.Text = "  " .. formatter(it, true)
            btn.TextColor3 = it.interesting
                and Color3.fromRGB(255, 200, 100)
                or Color3.fromRGB(230, 230, 240)
            btn.Font = Enum.Font.Gotham
            btn.TextSize = 12
            btn.TextXAlignment = Enum.TextXAlignment.Left
            btn.TextTruncate = Enum.TextTruncate.AtEnd
            btn.LayoutOrder = i
            btn.Parent = scroll

            local bc = Instance.new("UICorner")
            bc.CornerRadius = UDim.new(0, 6)
            bc.Parent = btn

            btn.Activated:Connect(function()
                local txt = formatter(it, false)
                copyText(txt)
                notify({ Title = "Copied", Content = txt, Type = "success", Duration = 4 })
            end)
        end

        if #filtered > cap then
            local moreBtn = Instance.new("TextButton")
            moreBtn.Size = UDim2.new(1, 0, 0, 30)
            moreBtn.BackgroundColor3 = Color3.fromRGB(35, 42, 68)
            moreBtn.BorderSizePixel = 0
            moreBtn.Text = "Load More (+" .. pageSize .. ")  [" .. cap .. " / " .. #filtered .. "]"
            moreBtn.TextColor3 = Color3.fromRGB(140, 180, 255)
            moreBtn.Font = Enum.Font.Gotham
            moreBtn.TextSize = 12
            moreBtn.LayoutOrder = cap + 1
            moreBtn.Parent = scroll

            local mc = Instance.new("UICorner")
            mc.CornerRadius = UDim.new(0, 6)
            mc.Parent = moreBtn

            moreBtn.Activated:Connect(function()
                currentCap = currentCap + pageSize
                pcall(render)
            end)
        end
    end

    groupbox:CreateInput({
        Name = "Search",
        Desc = placeholder or "Filter by name or path",
        Default = "",
        Callback = function(v)
            searchText = tostring(v or "")
            currentCap = pageSize
            pcall(render)
        end,
    })

    groupbox:CreateButton({
        Name = "Refresh",
        Desc = "Reload list from scan",
        Callback = function()
            currentCap = pageSize
            pcall(render)
            notify({ Title = "List", Content = "Refreshed", Type = "success" })
        end,
    })

    groupbox:CreateButton({
        Name = "Copy Visible",
        Desc = "Copy filtered items",
        Callback = function()
            local lines = {}
            local q = searchText:lower()
            for _, it in ipairs(itemsRef()) do
                local hay = (it.name or "") .. " " .. (it.path or "") .. " "
                    .. (it.parent or "") .. " " .. (it.class or "") .. " "
                    .. tostring(it.value or "") .. " " .. tostring(it.argsText or "")
                if q == "" or hay:lower():find(q, 1, true) then
                    table.insert(lines, formatter(it, false))
                end
            end
            copyText(table.concat(lines, "\n"))
            notify({ Title = "Copied", Content = #lines .. " items", Type = "success" })
        end,
    })

    groupbox:CreateButton({
        Name = "Copy All",
        Desc = "Copy every item",
        Callback = function()
            local lines = {}
            for _, it in ipairs(itemsRef()) do
                table.insert(lines, formatter(it, false))
            end
            copyText(table.concat(lines, "\n"))
            notify({ Title = "Copied All", Content = #lines .. " items", Type = "success" })
        end,
    })

    task.wait(0.05)
    local cont = extractContainer(groupbox)
    if cont then
        holder.Parent = cont
    else
        print("[APEX SCANNER] Warning: list container not found for " .. tostring(placeholder))
    end

    table.insert(listRefreshers, render)
    return render
end

local function fmtRemote(it, compact)
    if compact then
        local cls = "RE"
        if it.class == "RemoteFunction" then cls = "RF"
        elseif it.class == "UnreliableRemoteEvent" then cls = "URE"
        elseif it.class == "BindableEvent" then cls = "BE"
        elseif it.class == "BindableFunction" then cls = "BF" end
        return cls .. "  " .. it.name .. "  |  " .. it.parent
            .. (it.interesting and ("  [" .. it.interesting .. "]") or "")
    end
    return "PATH: " .. it.path .. "\nLUA: " .. it.lua
        .. "\nCLASS: " .. it.class .. "\nPARENT: " .. it.parent
end

local function fmtAttr(it, compact)
    if compact then
        local keys = {}
        for k in pairs(it.attrs) do table.insert(keys, k) end
        table.sort(keys)
        local ks = table.concat(keys, ", ")
        if #ks > 55 then ks = ks:sub(1, 52) .. "..." end
        return "[" .. it.class .. "] " .. it.name .. "  |  " .. ks
    end
    local lines = { "PATH: " .. it.path, "LUA: " .. it.lua, "CLASS: " .. it.class }
    for k, v in pairs(it.attrs) do
        table.insert(lines, "  " .. k .. " = " .. tostring(v))
    end
    return table.concat(lines, "\n")
end

local function fmtValue(it, compact)
    if compact then
        local v = it.value or ""
        if #v > 40 then v = v:sub(1, 37) .. "..." end
        return "[" .. it.class .. "] " .. it.name .. " = " .. v
    end
    return "PATH: " .. it.path .. "\nLUA: " .. it.lua
        .. "\nCLASS: " .. it.class .. "\nVALUE: " .. tostring(it.value)
end

local function fmtTool(it, compact)
    if compact then
        return "Tool  " .. it.name .. "  |  " .. it.origin .. "  |  " .. it.path
    end
    return "PATH: " .. it.path .. "\nLUA: " .. it.lua .. "\nORIGIN: " .. it.origin
end

local function fmtScript(it, compact)
    if compact then
        return "[" .. it.class .. "]  " .. it.name .. "  |  " .. it.origin
            .. (it.disabled and " [Disabled]" or "")
    end
    return "PATH: " .. it.path .. "\nLUA: " .. it.lua
        .. "\nCLASS: " .. it.class .. "\nORIGIN: " .. it.origin
end

local function fmtCD(it, compact)
    if compact then
        return "CD  " .. it.name .. "  |  " .. it.parent .. "  |  d=" .. tostring(it.maxDist)
    end
    return "PATH: " .. it.path .. "\nLUA: " .. it.lua .. "\nDIST: " .. tostring(it.maxDist)
end

local function fmtPP(it, compact)
    if compact then
        return "PP  " .. it.name .. "  |  " .. tostring(it.actionText)
            .. " / " .. tostring(it.objectText)
    end
    return "PATH: " .. it.path .. "\nLUA: " .. it.lua
        .. "\nACTION: " .. tostring(it.actionText)
        .. "\nOBJECT: " .. tostring(it.objectText)
        .. "\nHOLD: " .. tostring(it.holdDuration)
        .. "\nDIST: " .. tostring(it.maxDist)
end

local function fmtStruct(it, compact)
    if compact then
        return "[" .. it.origin .. " " .. it.class .. "]  " .. it.name
            .. "  |  c=" .. it.children .. " d=" .. it.descendants
    end
    return "NAME: " .. it.name .. "\nPATH: " .. it.path .. "\nLUA: " .. it.lua
        .. "\nCLASS: " .. it.class .. "\nCHILDREN: " .. it.children
        .. "\nDESCENDANTS: " .. it.descendants
end

local function fmtPlayer(it, compact)
    if compact then
        local tag = it.isLocal and " [YOU]" or ""
        return it.name .. tag .. "  |  HP " .. math.floor(it.health) .. "/"
            .. math.floor(it.maxHealth) .. "  |  Team " .. tostring(it.team)
    end
    local lines = {
        "NAME: " .. it.name,
        "DISPLAY: " .. tostring(it.display),
        "USERID: " .. it.userId,
        "TEAM: " .. tostring(it.team),
        "HEALTH: " .. it.health .. "/" .. it.maxHealth,
        "STATE: " .. tostring(it.state),
        "WALKSPEED: " .. tostring(it.walkSpeed),
        "JUMPPOWER: " .. tostring(it.jumpPower),
        "SEATED: " .. tostring(it.seated),
        "EQUIPPED: " .. tostring(it.equipped),
        "BACKPACK: " .. table.concat(it.backpack or {}, ", "),
        "PLAYER ATTRIBUTES:",
    }
    for k, v in pairs(it.attrs) do
        table.insert(lines, "  " .. k .. " = " .. tostring(v))
    end
    if next(it.charAttrs) then
        table.insert(lines, "CHARACTER ATTRIBUTES:")
        for k, v in pairs(it.charAttrs) do
            table.insert(lines, "  " .. k .. " = " .. tostring(v))
        end
    end
    return table.concat(lines, "\n")
end

local function fmtVuln(it, compact)
    if compact then
        return "[" .. it.sev:upper() .. "]  " .. it.title .. "  -  " .. it.detail
    end
    return "[" .. it.sev:upper() .. "] " .. it.title
        .. "\nDETAIL: " .. it.detail
        .. "\nPATH: " .. it.path
        .. "\nLUA: " .. it.lua
end

local function fmtSpy(it, compact)
    if compact then
        local a = it.argsText or ""
        if #a > 45 then a = a:sub(1, 42) .. "..." end
        return "[" .. it.time .. "] " .. it.method .. "  " .. it.name .. "(" .. a .. ")"
    end
    return "TIME: " .. it.time .. "\nMETHOD: " .. it.method
        .. "\nREMOTE: " .. it.name .. "\nPATH: " .. it.path
        .. "\nLUA: " .. it.lua .. "\nARGS: " .. it.argsText
end

local overviewUpdater = nil
local spyRefresh = nil

task.spawn(function()
    local ok, prod = pcall(function() return Marketplace:GetProductInfo(game.PlaceId) end)
    if ok and prod and prod.Name then productName = prod.Name end
end)

if OverviewTab then
    local gb = OverviewTab:CreateGroupbox({ Name = "Scan Summary" })

    local info = Instance.new("Frame")
    info.Size = UDim2.new(1, -8, 0, 260)
    info.LayoutOrder = -1
    info.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
    info.BorderSizePixel = 0

    local ic = Instance.new("UICorner")
    ic.CornerRadius = UDim.new(0, 8)
    ic.Parent = info

    local is_ = Instance.new("UIStroke")
    is_.Color = Color3.fromRGB(60, 80, 140)
    is_.Thickness = 1
    is_.Transparency = 0.5
    is_.Parent = info

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -16, 1, -16)
    lbl.Position = UDim2.new(0, 8, 0, 8)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = Color3.fromRGB(230, 230, 240)
    lbl.Font = Enum.Font.Code
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextYAlignment = Enum.TextYAlignment.Top
    lbl.Text = ""
    lbl.Parent = info

    overviewUpdater = function()
        local lines = {
            "Place ID: " .. tostring(game.PlaceId),
            "Job ID: " .. tostring(game.JobId),
            "Game: " .. (productName or "?"),
            "LocalPlayer: " .. LP.Name .. " (" .. tostring(LP.UserId) .. ")",
            "Scan Time: " .. string.format("%.3f s", D.scanTime),
            "State: " .. (D.scanning and ("Scanning (" .. tostring(D.processed) .. ")") or "Idle"),
            "",
            "Remotes: " .. #D.remotes,
            "Functions: " .. #D.functions,
            "Attributes: " .. #D.attributes,
            "Values: " .. #D.values,
            "Tools: " .. #D.tools,
            "Scripts: " .. #D.scripts,
            "ClickDetectors: " .. #D.clickDetectors,
            "ProximityPrompts: " .. #D.proximityPrompts,
            "Structure: " .. #D.workspaceTop,
            "Players: " .. #D.players,
            "Vulnerabilities: " .. #D.vulns,
            "Spy Log: " .. #spyLog,
        }
        lbl.Text = table.concat(lines, "\n")
    end

    overviewUpdater()
    task.wait(0.05)

    local cont = extractContainer(gb)
    if cont then
        info.Parent = cont
    else
        print("[APEX SCANNER] Warning: overview container not found")
    end

    gb:CreateToggle({
        Name = "Scan Attributes on Parts",
        Desc = "Slow on large maps",
        Flag = "partAttrs",
        CurrentValue = S.partAttrs,
        Callback = function(v)
            S.partAttrs = v
            pcall(saveConfig)
        end,
    })

    gb:CreateToggle({
        Name = "Auto Rescan on Player Join/Leave",
        Desc = "Throttled to 15 seconds - can cause lag on full servers",
        Flag = "autoRescan",
        CurrentValue = S.autoRescan,
        Callback = function(v)
            S.autoRescan = v
            pcall(saveConfig)
        end,
    })

    gb:CreateButton({
        Name = "Re-scan",
        Desc = "Run full scan again",
        Callback = function()
            if D.scanning then
                notify({ Title = "Scan", Content = "Already scanning", Type = "warning" })
                return
            end
            notify({ Title = "Scan", Content = "Scanning...", Type = "info" })
            scanAllAsync()
        end,
    })

    gb:CreateButton({
        Name = "Export JSON",
        Desc = "Write full report to file",
        Callback = function()
            local out = {
                placeId = game.PlaceId,
                jobId = game.JobId,
                scannedAt = os.date("%Y-%m-%d %H:%M:%S"),
                scanTime = D.scanTime,
                localPlayer = { name = LP.Name, userId = LP.UserId },
                remotes = D.remotes,
                functions = D.functions,
                attributes = D.attributes,
                values = D.values,
                tools = D.tools,
                scripts = D.scripts,
                clickDetectors = D.clickDetectors,
                proximityPrompts = D.proximityPrompts,
                workspaceTop = D.workspaceTop,
                players = D.players,
                vulns = D.vulns,
                spyLog = spyLog,
            }
            local ok, json = pcall(function() return HttpService:JSONEncode(out) end)
            if not ok then
                notify({ Title = "Export", Content = "Encode failed", Type = "error" })
                return
            end
            if type(writefile) == "function" then
                local ok2 = pcall(function() writefile("ApexScanner_Report.json", json) end)
                if ok2 then
                    notify({
                        Title = "Export",
                        Content = "Saved ApexScanner_Report.json (" .. #json .. " bytes)",
                        Type = "success",
                        Duration = 8,
                    })
                    return
                end
            end
            copyText(json)
            notify({ Title = "Export", Content = "Copied JSON to clipboard", Type = "success", Duration = 8 })
        end,
    })

    gb:CreateButton({
        Name = "Copy Summary",
        Desc = "Copy overview text",
        Callback = function()
            copyText(lbl.Text)
            notify({ Title = "Copied", Content = "Summary copied", Type = "success" })
        end,
    })

    gb:CreateButton({
        Name = "Print to Output",
        Desc = "Log everything to F9",
        Callback = function()
            print("=== APEX SCANNER REPORT ===")
            print("PlaceId:", game.PlaceId, "JobId:", game.JobId)
            print("RE/Events:", #D.remotes, "RF/Funcs:", #D.functions,
                "Attrs:", #D.attributes, "Values:", #D.values,
                "Tools:", #D.tools, "Scripts:", #D.scripts)
            print("--- REMOTES ---")
            for _, r in ipairs(D.remotes) do
                print("  [" .. r.class .. "] " .. r.path .. "  ->  " .. r.lua)
            end
            print("--- FUNCTIONS ---")
            for _, r in ipairs(D.functions) do
                print("  [" .. r.class .. "] " .. r.path .. "  ->  " .. r.lua)
            end
            print("--- VULNS ---")
            for _, v in ipairs(D.vulns) do
                print("  [" .. v.sev .. "] " .. v.title .. ": " .. v.detail)
            end
            print("=== END REPORT ===")
            notify({ Title = "Print", Content = "Logged to output", Type = "success" })
        end,
    })

    gb:CreateButton({
        Name = "Save Settings",
        Desc = "Save scanner config",
        Callback = function()
            local ok = saveConfig()
            notify({ Title = "Settings", Content = ok and "Saved" or "Failed", Type = ok and "success" or "error" })
        end,
    })

    gb:CreateButton({
        Name = "Reset Settings",
        Desc = "Clear scanner config keys",
        Callback = function()
            resetConfig()
            notify({ Title = "Settings", Content = "Cleared", Type = "warning" })
        end,
    })

    gb:CreateButton({
        Name = "Restart (Save + Unload)",
        Desc = "Save then unload scanner",
        Callback = function()
            pcall(saveConfig)
            if _G.ApexScanner_Cleanup then pcall(_G.ApexScanner_Cleanup) end
        end,
    })

    gb:CreateButton({
        Name = "Unload",
        Desc = "Stop scanner",
        Callback = function()
            if _G.ApexScanner_Cleanup then pcall(_G.ApexScanner_Cleanup) end
        end,
    })
end

if RemotesTab then
    local gb = RemotesTab:CreateGroupbox({ Name = "RemoteEvents and BindableEvents" })
    makeList(gb, function() return D.remotes end, fmtRemote, "Filter by name, parent, class, or path", 340, 60)
end

if FuncsTab then
    local gb = FuncsTab:CreateGroupbox({ Name = "RemoteFunctions and BindableFunctions" })
    makeList(gb, function() return D.functions end, fmtRemote, "Filter by name, parent, class, or path", 340, 60)
end

if AttrTab then
    local gb = AttrTab:CreateGroupbox({ Name = "Attributes" })
    makeList(gb, function() return D.attributes end, fmtAttr, "Filter by key, name, class, or path", 340, 60)
end

if DataTab then
    local gbV = DataTab:CreateGroupbox({ Name = "Values" })
    makeList(gbV, function() return D.values end, fmtValue, "Filter values by key or value", 240, 60)
    local gbT = DataTab:CreateGroupbox({ Name = "Tools" })
    makeList(gbT, function() return D.tools end, fmtTool, "Filter tools by name or path", 240, 60)
end

if ScriptsTab then
    local gb = ScriptsTab:CreateGroupbox({ Name = "Scripts" })
    makeList(gb, function() return D.scripts end, fmtScript, "Filter scripts by name, class, or origin", 340, 60)
end

if ClickTab then
    local gbCD = ClickTab:CreateGroupbox({ Name = "ClickDetectors" })
    makeList(gbCD, function() return D.clickDetectors end, fmtCD, "Filter ClickDetector", 220, 60)
    local gbPP = ClickTab:CreateGroupbox({ Name = "ProximityPrompts" })
    makeList(gbPP, function() return D.proximityPrompts end, fmtPP, "Filter ProximityPrompt", 220, 60)
end

if StructTab then
    local gb = StructTab:CreateGroupbox({ Name = "Workspace and ReplicatedStorage Top-Level" })
    makeList(gb, function() return D.workspaceTop end, fmtStruct, "Filter by name, origin, or class", 340, 60)
end

if PlayersTab then
    local gb = PlayersTab:CreateGroupbox({ Name = "Players" })
    makeList(gb, function() return D.players end, fmtPlayer, "Filter players by name or team", 340, 60)
end

if VulnTab then
    local gb = VulnTab:CreateGroupbox({ Name = "Heuristic Findings" })
    makeList(gb, function() return D.vulns end, fmtVuln, "Filter by severity, keyword, or detail", 340, 60)
end

if LabTab then
    local SpyBox = LabTab:CreateGroupbox({ Name = "Remote Spy" })
    SpyBox:CreateToggle({
        Name = "Enable Remote Spy",
        Desc = "Hook FireServer and InvokeServer calls",
        Flag = "spyEnabled",
        CurrentValue = S.spyOnStart,
        Callback = function(v)
            if v then
                local ok = startSpy()
                if not ok then
                    notify({ Title = "Spy", Content = "hookmetamethod not supported", Type = "error" })
                end
            else
                stopSpy()
            end
            S.spyOnStart = v
            pcall(saveConfig)
        end,
    })
    SpyBox:CreateButton({
        Name = "Clear Spy Log",
        Desc = "Remove all captured calls",
        Callback = function()
            table.clear(spyLog)
            spyDirty = true
            notify({ Title = "Spy", Content = "Cleared", Type = "success" })
        end,
    })
    SpyBox:CreateButton({
        Name = "Copy Spy Log",
        Desc = "Copy all captured calls",
        Callback = function()
            local lines = {}
            for _, e in ipairs(spyLog) do
                table.insert(lines, fmtSpy(e, false))
            end
            copyText(table.concat(lines, "\n"))
            notify({ Title = "Spy", Content = #lines .. " entries copied", Type = "success" })
        end,
    })
    spyRefresh = makeList(SpyBox, function() return spyLog end, fmtSpy, "Filter captured calls", 200, 60)

    local TesterBox = LabTab:CreateGroupbox({ Name = "Remote Tester" })
    TesterBox:CreateInput({
        Name = "Remote Path",
        Desc = "Example: ReplicatedStorage/RE/1Too1l",
        Default = S.testerPath or "",
        Callback = function(v)
            S.testerPath = tostring(v or "")
            pcall(saveConfig)
        end,
    })
    TesterBox:CreateInput({
        Name = "Args (Lua)",
        Desc = 'Example: "PickingTools", "Couch"',
        Default = S.testerArgs or "",
        Callback = function(v)
            S.testerArgs = tostring(v or "")
            pcall(saveConfig)
        end,
    })

    local resultLbl = Instance.new("TextLabel")
    resultLbl.Size = UDim2.new(1, -8, 0, 50)
    resultLbl.LayoutOrder = -1
    resultLbl.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
    resultLbl.BorderSizePixel = 0
    resultLbl.TextColor3 = Color3.fromRGB(200, 220, 255)
    resultLbl.Font = Enum.Font.Code
    resultLbl.TextSize = 11
    resultLbl.TextWrapped = true
    resultLbl.TextXAlignment = Enum.TextXAlignment.Left
    resultLbl.Text = "Result: -"

    local rlc = Instance.new("UICorner")
    rlc.CornerRadius = UDim.new(0, 6)
    rlc.Parent = resultLbl

    task.wait(0.05)
    local tcont = extractContainer(TesterBox)
    if tcont then
        resultLbl.Parent = tcont
    else
        print("[APEX SCANNER] Warning: tester result container not found")
    end

    local function runTester(mode)
        local path = S.testerPath or ""
        if path == "" then
            notify({ Title = "Tester", Content = "Enter Remote Path", Type = "warning" })
            return
        end
        local obj = resolvePath(path)
        if not obj then
            notify({ Title = "Tester", Content = "Path not found", Type = "error" })
            return
        end
        local args, err = parseArgs(S.testerArgs or "")
        if not args then
            testerResult = "ARGS ERROR: " .. tostring(err)
            resultLbl.Text = testerResult
            notify({ Title = "Tester", Content = "Args error", Type = "error" })
            return
        end

        if mode == "fire" then
            local ok, res = pcall(function()
                if obj:IsA("RemoteEvent") or obj:IsA("UnreliableRemoteEvent") then
                    obj:FireServer(unpack(args))
                    return "Fired " .. obj.Name .. " with " .. #args .. " args"
                elseif obj:IsA("BindableEvent") then
                    obj:Fire(unpack(args))
                    return "Fired bindable " .. obj.Name
                else
                    error("Not a fireable event: " .. obj.ClassName)
                end
            end)
            testerResult = ok and tostring(res) or ("ERROR: " .. tostring(res))
        else
            local ok, res = pcall(function()
                if obj:IsA("RemoteFunction") then
                    local r = obj:InvokeServer(unpack(args))
                    return "Invoked " .. obj.Name .. " -> " .. tostring(r)
                elseif obj:IsA("BindableFunction") then
                    local r = obj:Invoke(unpack(args))
                    return "Invoked bindable " .. obj.Name .. " -> " .. tostring(r)
                else
                    error("Not an invokable function: " .. obj.ClassName)
                end
            end)
            testerResult = ok and tostring(res) or ("ERROR: " .. tostring(res))
        end

        resultLbl.Text = "Result: " .. testerResult
        notify({ Title = "Tester", Content = testerResult, Type = "info", Duration = 8 })
    end

    TesterBox:CreateButton({
        Name = "Fire (RemoteEvent)",
        Desc = "FireServer with args",
        Callback = function()
            task.spawn(function() runTester("fire") end)
        end,
    })
    TesterBox:CreateButton({
        Name = "Invoke (RemoteFunction)",
        Desc = "InvokeServer with args",
        Callback = function()
            task.spawn(function() runTester("invoke") end)
        end,
    })
    TesterBox:CreateButton({
        Name = "Copy Last Result",
        Desc = "Copy tester result",
        Callback = function()
            copyText(testerResult)
            notify({ Title = "Copied", Content = "Tester result copied", Type = "success" })
        end,
    })
end

table.insert(scanDoneCallbacks, function()
    if overviewUpdater then pcall(overviewUpdater) end
    task.spawn(function()
        for _, r in ipairs(listRefreshers) do
            pcall(r)
            task.wait(0.05)
        end
    end)
    notify({
        Title = "APEX SCANNER",
        Content = "Scan complete in " .. string.format("%.3f", D.scanTime)
            .. "s  |  " .. #D.remotes .. " RE  |  " .. #D.functions
            .. " RF  |  " .. #D.vulns .. " vulns",
        Type = "success",
        Duration = 8,
    })
end)

setLoop("uiLoop", true, RunService.Heartbeat, function()
    if os.clock() - (S._lastUi or 0) < 0.7 then return end
    S._lastUi = os.clock()
    if overviewUpdater then pcall(overviewUpdater) end
    if spyDirty and spyRefresh then
        spyDirty = false
        pcall(spyRefresh)
    end
end)

local lastPlayerScan = 0
local function schedulePlayerRescan()
    if not S.autoRescan then return end
    local now = os.clock()
    if now - lastPlayerScan < 15 then return end
    lastPlayerScan = now
    if D.scanning then return end
    task.delay(1, function()
        if not D.scanning then scanAllAsync() end
    end)
end

addConn(Players.PlayerAdded:Connect(function() schedulePlayerRescan() end))
addConn(Players.PlayerRemoving:Connect(function() schedulePlayerRescan() end))

task.spawn(function()
    task.wait(1)
    if S.spyOnStart then
        local ok = startSpy()
        if not ok then
            S.spyOnStart = false
            pcall(saveConfig)
        end
    end
end)

_G.ApexScanner_Cleanup = function()
    pcall(stopSpy)
    pcall(saveConfig)
    for _, c in ipairs(conns) do
        pcall(function() c:Disconnect() end)
    end
    for _, c in pairs(loops) do
        pcall(function() c:Disconnect() end)
    end
    table.clear(conns)
    table.clear(loops)
    table.clear(listRefreshers)
    pcall(function()
        if type(Airflow.Destroy) == "function" then
            Airflow:Destroy()
        elseif type(Window.Destroy) == "function" then
            Window:Destroy()
        end
    end)
    _G.ApexScanner_Cleanup = nil
end

notify({ Title = "APEX SCANNER", Content = "Starting scan...", Type = "info", Duration = 4 })
scanAllAsync()