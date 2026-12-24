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
local PAGE_SIZE = 30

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
local spyRefreshFn = nil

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
        return nil
    end

    print("[APEX SCANNER] Stage 1: network")
    local url = "https://raw.githubusercontent.com/bobloscript/Robly_Airflow/main/Source.luau"
    local src = nil

    local ok, s = pcall(game.HttpGet, game, url)
    if ok and type(s) == "string" then
        src = s
        print("[APEX SCANNER] Fetched via HttpGet()")
    end

    if not src and type(request) == "function" then
        local ok2, r = pcall(request, { Url = url, Method = "GET", Timeout = 10 })
        if ok2 and type(r) == "table" and r.StatusCode == 200 and type(r.Body) == "string" then
            src = r.Body
            print("[APEX SCANNER] Fetched via request()")
        end
    end

    if not src and type(http_request) == "function" then
        local ok2, r = pcall(http_request, { Url = url, Method = "GET" })
        if ok2 and type(r) == "table" and r.StatusCode == 200 and type(r.Body) == "string" then
            src = r.Body
            print("[APEX SCANNER] Fetched via http_request()")
        end
    end

    if not src and type(syn) == "table" and type(syn.request) == "function" then
        local ok2, r = pcall(syn.request, { Url = url, Method = "GET" })
        if ok2 and type(r) == "table" and r.StatusCode == 200 and type(r.Body) == "string" then
            src = r.Body
            print("[APEX SCANNER] Fetched via syn.request()")
        end
    end

    if src and #src > 1000 then
        local lib = trySource(src)
        if lib then
            pcall(function()
                if type(writefile) == "function" then
                    writefile(AIRFLOW_CACHE, src)
                end
            end)
            print("[APEX SCANNER] Loaded from GitHub")
            return lib
        end
    end
    print("[APEX SCANNER] Stage 2: cache fallback")
    if type(isfile) == "function" and isfile(AIRFLOW_CACHE) then
        local ok, cached = pcall(readfile, AIRFLOW_CACHE)
        if ok and type(cached) == "string" and #cached > 500 then
            local lib = trySource(cached)
            if lib then
                print("[APEX SCANNER] Loaded from cache (" .. #cached .. " bytes)")
                return lib
            end
        end
    else
        print("[APEX SCANNER] No cache file")
    end

    print("[APEX SCANNER] Airflow load FAILED")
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

print("[APEX SCANNER] Creating window...")

local function createNativeWindow(title)
    local guiRoot = nil
    pcall(function()
        if type(gethui) == "function" then guiRoot = gethui() end
    end)
    if not guiRoot then
        pcall(function() guiRoot = game:GetService("CoreGui") end)
    end

    local old = nil
    pcall(function()
        old = guiRoot:FindFirstChild("ApexScannerNative")
        if old then old:Destroy() end
    end)

    local gui = Instance.new("ScreenGui")
    gui.Name = "ApexScannerNative"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 20
    pcall(function() gui.Parent = guiRoot end)
    if not gui.Parent then
        local pg = LP and LP:FindFirstChild("PlayerGui")
        if pg then gui.Parent = pg end
    end

    local root = Instance.new("Frame")
    root.Name = "Root"
    root.Size = UDim2.fromOffset(900, 640)
    root.Position = UDim2.new(0.5, -450, 0.5, -320)
    root.BackgroundColor3 = Color3.fromRGB(18, 21, 28)
    root.BorderSizePixel = 0
    root.Parent = gui
    local rootCorner = Instance.new("UICorner")
    rootCorner.CornerRadius = UDim.new(0, 10)
    rootCorner.Parent = root

    local titleBar = Instance.new("TextLabel")
    titleBar.Size = UDim2.new(1, 0, 0, 44)
    titleBar.BackgroundColor3 = Color3.fromRGB(28, 32, 42)
    titleBar.BorderSizePixel = 0
    titleBar.Text = "  " .. title
    titleBar.TextColor3 = Color3.fromRGB(242, 244, 248)
    titleBar.Font = Enum.Font.GothamBold
    titleBar.TextSize = 16
    titleBar.TextXAlignment = Enum.TextXAlignment.Left
    titleBar.Parent = root

    local sidebar = Instance.new("ScrollingFrame")
    sidebar.Size = UDim2.new(0, 180, 1, -44)
    sidebar.Position = UDim2.new(0, 0, 0, 44)
    sidebar.BackgroundColor3 = Color3.fromRGB(24, 28, 36)
    sidebar.BorderSizePixel = 0
    sidebar.ScrollBarThickness = 4
    sidebar.CanvasSize = UDim2.new(0, 0, 0, 0)
    sidebar.AutomaticCanvasSize = Enum.AutomaticSize.Y
    sidebar.Parent = root
    local sidebarLayout = Instance.new("UIListLayout")
    sidebarLayout.Padding = UDim.new(0, 4)
    sidebarLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    sidebarLayout.Parent = sidebar
    local sidebarPad = Instance.new("UIPadding")
    sidebarPad.PaddingTop = UDim.new(0, 8)
    sidebarPad.PaddingBottom = UDim.new(0, 8)
    sidebarPad.Parent = sidebar

    local content = Instance.new("Frame")
    content.Size = UDim2.new(1, -180, 1, -44)
    content.Position = UDim2.new(0, 180, 0, 44)
    content.BackgroundColor3 = Color3.fromRGB(18, 21, 28)
    content.BorderSizePixel = 0
    content.ClipsDescendants = true
    content.Parent = root

    local tabs = {}
    local currentPage = nil
    local native = {}

    function native:CreateTab(opts)
        local tab = {}
        local page = Instance.new("ScrollingFrame")
        page.Name = tostring(opts.Name or "Tab")
        page.Size = UDim2.fromScale(1, 1)
        page.BackgroundColor3 = Color3.fromRGB(18, 21, 28)
        page.BorderSizePixel = 0
        page.ScrollBarThickness = 5
        page.CanvasSize = UDim2.new(0, 0, 0, 0)
        page.AutomaticCanvasSize = Enum.AutomaticSize.Y
        page.Visible = false
        page.Parent = content

        local layout = Instance.new("UIListLayout")
        layout.Padding = UDim.new(0, 8)
        layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
        layout.Parent = page
        local pad = Instance.new("UIPadding")
        pad.PaddingLeft = UDim.new(0, 10)
        pad.PaddingRight = UDim.new(0, 10)
        pad.PaddingTop = UDim.new(0, 10)
        pad.PaddingBottom = UDim.new(0, 10)
        pad.Parent = page

        local button = Instance.new("TextButton")
        button.Size = UDim2.new(1, -16, 0, 38)
        button.BackgroundColor3 = Color3.fromRGB(34, 39, 49)
        button.BorderSizePixel = 0
        button.Text = "  " .. tostring(opts.Name or "Tab")
        button.TextColor3 = Color3.fromRGB(220, 224, 232)
        button.Font = Enum.Font.Gotham
        button.TextSize = 13
        button.TextXAlignment = Enum.TextXAlignment.Left
        button.Parent = sidebar
        local buttonCorner = Instance.new("UICorner")
        buttonCorner.CornerRadius = UDim.new(0, 6)
        buttonCorner.Parent = button

        local function show()
            if currentPage then currentPage.Visible = false end
            currentPage = page
            page.Visible = true
            for _, item in ipairs(tabs) do
                item.button.BackgroundColor3 = item == tab and Color3.fromRGB(59, 130, 246) or Color3.fromRGB(34, 39, 49)
            end
        end
        button.Activated:Connect(show)
        tab.button = button
        table.insert(tabs, tab)
        if not currentPage then show() end

        function tab:CreateGroupbox(opts2)
            local group = {}
            local box = Instance.new("Frame")
            box.Name = tostring(opts2.Name or "Group")
            box.Size = UDim2.new(1, 0, 0, 10)
            box.AutomaticSize = Enum.AutomaticSize.Y
            box.BackgroundColor3 = Color3.fromRGB(28, 32, 42)
            box.BorderSizePixel = 0
            box.Parent = page
            local boxCorner = Instance.new("UICorner")
            boxCorner.CornerRadius = UDim.new(0, 8)
            boxCorner.Parent = box
            local boxPad = Instance.new("UIPadding")
            boxPad.PaddingTop = UDim.new(0, 8)
            boxPad.PaddingBottom = UDim.new(0, 8)
            boxPad.PaddingLeft = UDim.new(0, 8)
            boxPad.PaddingRight = UDim.new(0, 8)
            boxPad.Parent = box
            local boxLayout = Instance.new("UIListLayout")
            boxLayout.Padding = UDim.new(0, 5)
            boxLayout.Parent = box

            local heading = Instance.new("TextLabel")
            heading.Size = UDim2.new(1, 0, 0, 24)
            heading.BackgroundTransparency = 1
            heading.Text = tostring(opts2.Name or "")
            heading.TextColor3 = Color3.fromRGB(242, 244, 248)
            heading.Font = Enum.Font.GothamBold
            heading.TextSize = 14
            heading.TextXAlignment = Enum.TextXAlignment.Left
            heading.Parent = box

            function group:CreateButton(opts3)
                local btn = {}
                local host = Instance.new("TextButton")
                host.Size = UDim2.new(1, 0, 0, 36)
                host.BackgroundColor3 = Color3.fromRGB(59, 130, 246)
                host.BorderSizePixel = 0
                host.Text = tostring(opts3.Name or "Button")
                host.TextColor3 = Color3.fromRGB(255, 255, 255)
                host.Font = Enum.Font.GothamSemibold
                host.TextSize = 13
                host.Parent = box
                local corner = Instance.new("UICorner")
                corner.CornerRadius = UDim.new(0, 6)
                corner.Parent = host
                host.Activated:Connect(function()
                    if type(opts3.Callback) == "function" then
                        task.spawn(opts3.Callback)
                    end
                end)
                btn._title = host
                btn._fillHost = host
                function btn:SetTitle(text)
                    host.Text = tostring(text)
                end
                function btn:Destroy()
                    host:Destroy()
                end
                return btn
            end

            function group:CreateInput(opts3)
                local boxInput = Instance.new("TextBox")
                boxInput.Size = UDim2.new(1, 0, 0, 36)
                boxInput.BackgroundColor3 = Color3.fromRGB(38, 43, 54)
                boxInput.BorderSizePixel = 0
                boxInput.Text = tostring(opts3.Default or "")
                boxInput.PlaceholderText = tostring(opts3.Name or "Enter value")
                boxInput.TextColor3 = Color3.fromRGB(242, 244, 248)
                boxInput.PlaceholderColor3 = Color3.fromRGB(156, 163, 178)
                boxInput.Font = Enum.Font.Gotham
                boxInput.TextSize = 13
                boxInput.ClearTextOnFocus = false
                boxInput.Parent = box
                local corner = Instance.new("UICorner")
                corner.CornerRadius = UDim.new(0, 6)
                corner.Parent = boxInput
                boxInput.FocusLost:Connect(function()
                    if type(opts3.Callback) == "function" then
                        task.spawn(opts3.Callback, boxInput.Text)
                    end
                end)
                return boxInput
            end

            function group:CreateToggle(opts3)
                local state = opts3.CurrentValue == true
                local host = Instance.new("TextButton")
                host.Size = UDim2.new(1, 0, 0, 36)
                host.BackgroundColor3 = state and Color3.fromRGB(34, 197, 94) or Color3.fromRGB(38, 43, 54)
                host.BorderSizePixel = 0
                host.Text = "  " .. tostring(opts3.Name or "Toggle")
                host.TextColor3 = Color3.fromRGB(242, 244, 248)
                host.Font = Enum.Font.GothamSemibold
                host.TextSize = 13
                host.TextXAlignment = Enum.TextXAlignment.Left
                host.Parent = box
                local corner = Instance.new("UICorner")
                corner.CornerRadius = UDim.new(0, 6)
                corner.Parent = host
                host.Activated:Connect(function()
                    state = not state
                    host.BackgroundColor3 = state and Color3.fromRGB(34, 197, 94) or Color3.fromRGB(38, 43, 54)
                    if type(opts3.Callback) == "function" then
                        task.spawn(opts3.Callback, state)
                    end
                end)
                local toggle = { _title = host, _fillHost = host }
                function toggle:SetTitle(text)
                    host.Text = "  " .. tostring(text)
                end
                function toggle:Destroy()
                    host:Destroy()
                end
                return toggle
            end

            return group
        end
        return tab
    end

    function native:Notify(opts)
        print("[APEX SCAN] " .. tostring(opts.Title or "Notice") .. ": " .. tostring(opts.Content or ""))
    end
    function native:Destroy()
        if gui then gui:Destroy() end
    end

    return native
end

local okWin, errWin = pcall(function()
    Window = Airflow:CreateWindow({
        Name = "APEX SCANNER",
        LoadingSubtitle = LP.Name .. " - " .. tostring(game.PlaceId),
        ToggleUIKeybind = Enum.KeyCode.RightShift,
        Keybind = Enum.KeyCode.RightShift,
        Size = UDim2.fromOffset(900, 640),
        Loading = false,
    })
end)

if not okWin or not Window then
    print("[APEX SCANNER] CreateWindow full params failed: " .. tostring(errWin))
    print("[APEX SCANNER] Trying minimal CreateWindow...")
    local ok2, w = pcall(function()
        return Airflow:CreateWindow({ Name = "APEX SCANNER", Loading = false })
    end)
    if ok2 and w then
        Window = w
        print("[APEX SCANNER] Minimal CreateWindow OK")
    else
        print("[APEX SCANNER] FATAL: minimal CreateWindow failed too: " .. tostring(w))
        return
    end
end

if type(Window) ~= "table" or type(Window.CreateTab) ~= "function" then
    print("[APEX SCANNER] Airflow tab API unavailable, using native UI")
    Window = createNativeWindow("APEX SCANNER")
end

print("[APEX SCANNER] Window created, building tabs...")

local function safeTab(name, icon)
    local function compatTab(tab)
        if type(tab) ~= "table" then return nil end
        if type(tab.CreateGroupbox) ~= "function" then
            pcall(function()
                tab.CreateGroupbox = function(_, opts)
                    local group = {}
                    function group:CreateButton(btnOpts)
                        if type(tab.CreateButton) == "function" then
                            return tab:CreateButton(btnOpts)
                        end
                        return nil
                    end
                    function group:CreateToggle(toggleOpts)
                        if type(tab.CreateToggle) == "function" then
                            return tab:CreateToggle(toggleOpts)
                        end
                        return nil
                    end
                    function group:CreateInput(inputOpts)
                        local inputName = tostring(inputOpts.Name or "Input")
                        local inputDefault = tostring(inputOpts.Default or "")
                        if type(tab.CreateButton) == "function" then
                            return tab:CreateButton({
                                Name = inputName .. ": " .. inputDefault,
                                Desc = inputOpts.Desc,
                                Callback = function()
                                    if type(inputOpts.Callback) == "function" then
                                        inputOpts.Callback(inputDefault)
                                    end
                                end,
                            })
                        end
                        return nil
                    end
                    if type(tab.CreateButton) == "function" then
                        pcall(function()
                            tab:CreateButton({
                                Name = "-- " .. tostring(opts.Name or "Group") .. " --",
                                Desc = "",
                                Callback = function() end,
                            })
                        end)
                    end
                    return group
                end
            end)
        end
        return tab
    end

    local ok, tab = pcall(function() return Window:CreateTab({ Name = name, Icon = icon }) end)
    if ok and tab then
        tab = compatTab(tab)
        if tab then return tab end
    end
    local ok2, tab2 = pcall(function() return Window:CreateTab({ Name = name, Icon = "info" }) end)
    if ok2 and tab2 then
        tab2 = compatTab(tab2)
        if tab2 then return tab2 end
    end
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

local function setBtnTitle(btn, text)
    if type(btn) ~= "table" then return end
    pcall(function()
        if type(btn.SetTitle) == "function" then
            btn:SetTitle(text)
            return
        end
        if btn._title and typeof(btn._title) == "Instance" then
            if btn._title:IsA("TextLabel") or btn._title:IsA("TextButton") then
                btn._title.Text = text
            else
                local lbl = btn._title:FindFirstChildWhichIsA("TextLabel", true)
                if lbl then lbl.Text = text end
            end
        end
    end)
end

local function destroyBtn(btn)
    if type(btn) ~= "table" then return end
    pcall(function()
        if type(btn.Destroy) == "function" then
            local ok = pcall(function() btn:Destroy() end)
            if ok then return end
        end
        local host = btn._fillHost
        if host and typeof(host) == "Instance" and host.Parent then
            local par = host.Parent
            local childCount = #par:GetChildren()
            if childCount <= 4 then
                par:Destroy()
            else
                host:Destroy()
            end
        end
    end)
end

local listRefreshers = {}

local function makeList(groupbox, itemsRef, formatter, placeholder)
    local searchText = ""
    local currentCap = PAGE_SIZE
    local itemButtons = {}
    local moreBtn = nil

    local function getFiltered()
        local items = itemsRef()
        if searchText == "" then return items end
        local q = searchText:lower()
        local filtered = {}
        for _, it in ipairs(items) do
            local hay = (it.name or "") .. "|" .. (it.path or "") .. "|" ..
                (it.parent or "") .. "|" .. (it.class or "") .. "|" ..
                tostring(it.value or "") .. "|" .. tostring(it.argsText or "")
            if hay:lower():find(q, 1, true) then
                table.insert(filtered, it)
            end
        end
        return filtered
    end

    local refresh
    refresh = function()
        for _, b in ipairs(itemButtons) do
            destroyBtn(b)
        end
        table.clear(itemButtons)

        local filtered = getFiltered()
        local cap = math.min(#filtered, currentCap)

        for i = 1, cap do
            local it = filtered[i]
            local label = formatter(it, true)
            if #label > 75 then label = label:sub(1, 72) .. "..." end

            local btn = groupbox:CreateButton({
                Name = label,
                Desc = "Tap to copy full info",
                Callback = function()
                    local txt = formatter(it, false)
                    copyText(txt)
                    notify({ Title = "Copied", Content = txt, Type = "success", Duration = 3 })
                end,
            })
            table.insert(itemButtons, btn)
        end

        if moreBtn then
            setBtnTitle(moreBtn, "Load More  [" .. cap .. " / " .. #filtered .. "]")
        end
    end

    groupbox:CreateInput({
        Name = "Search",
        Desc = placeholder or "Filter items",
        Default = "",
        Callback = function(v)
            searchText = tostring(v or "")
            currentCap = PAGE_SIZE
            refresh()
        end,
    })

    moreBtn = groupbox:CreateButton({
        Name = "Load More  [0 / 0]",
        Desc = "Show next page",
        Callback = function()
            currentCap = currentCap + PAGE_SIZE
            refresh()
        end,
    })

    groupbox:CreateButton({
        Name = "Refresh",
        Desc = "Reload current tab",
        Callback = function()
            currentCap = PAGE_SIZE
            refresh()
        end,
    })

    groupbox:CreateButton({
        Name = "Copy Visible",
        Desc = "Copy filtered to clipboard",
        Callback = function()
            local filtered = getFiltered()
            local lines = {}
            for _, it in ipairs(filtered) do
                table.insert(lines, formatter(it, false))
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

    table.insert(listRefreshers, refresh)
    return refresh
end

local function fmtRemote(it, compact)
    if compact then
        local cls = "RE"
        if it.class == "RemoteFunction" then cls = "RF"
        elseif it.class == "UnreliableRemoteEvent" then cls = "URE"
        elseif it.class == "BindableEvent" then cls = "BE"
        elseif it.class == "BindableFunction" then cls = "BF" end
        return cls .. " | " .. it.name .. " | " .. it.parent
            .. (it.interesting and (" [" .. it.interesting .. "]") or "")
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
        if #ks > 50 then ks = ks:sub(1, 47) .. "..." end
        return "[" .. it.class .. "] " .. it.name .. " | " .. ks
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
        if #v > 35 then v = v:sub(1, 32) .. "..." end
        return "[" .. it.class .. "] " .. it.name .. " = " .. v
    end
    return "PATH: " .. it.path .. "\nLUA: " .. it.lua
        .. "\nCLASS: " .. it.class .. "\nVALUE: " .. tostring(it.value)
end

local function fmtTool(it, compact)
    if compact then
        return "Tool | " .. it.name .. " | " .. it.origin .. " | " .. it.path
    end
    return "PATH: " .. it.path .. "\nLUA: " .. it.lua .. "\nORIGIN: " .. it.origin
end

local function fmtScript(it, compact)
    if compact then
        return "[" .. it.class .. "] " .. it.name .. " | " .. it.origin
            .. (it.disabled and " [Disabled]" or "")
    end
    return "PATH: " .. it.path .. "\nLUA: " .. it.lua
        .. "\nCLASS: " .. it.class .. "\nORIGIN: " .. it.origin
end

local function fmtCD(it, compact)
    if compact then
        return "CD | " .. it.name .. " | " .. it.parent .. " | d=" .. tostring(it.maxDist)
    end
    return "PATH: " .. it.path .. "\nLUA: " .. it.lua .. "\nDIST: " .. tostring(it.maxDist)
end

local function fmtPP(it, compact)
    if compact then
        return "PP | " .. it.name .. " | " .. tostring(it.actionText)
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
        return "[" .. it.origin .. " " .. it.class .. "] " .. it.name
            .. " | c=" .. it.children .. " d=" .. it.descendants
    end
    return "NAME: " .. it.name .. "\nPATH: " .. it.path .. "\nLUA: " .. it.lua
        .. "\nCLASS: " .. it.class .. "\nCHILDREN: " .. it.children
        .. "\nDESCENDANTS: " .. it.descendants
end

local function fmtPlayer(it, compact)
    if compact then
        local tag = it.isLocal and " [YOU]" or ""
        return it.name .. tag .. " | HP " .. math.floor(it.health) .. "/"
            .. math.floor(it.maxHealth) .. " | Team " .. tostring(it.team)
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
        return "[" .. it.sev:upper() .. "] " .. it.title .. " - " .. it.detail
    end
    return "[" .. it.sev:upper() .. "] " .. it.title
        .. "\nDETAIL: " .. it.detail
        .. "\nPATH: " .. it.path
        .. "\nLUA: " .. it.lua
end

local function fmtSpy(it, compact)
    if compact then
        local a = it.argsText or ""
        if #a > 35 then a = a:sub(1, 32) .. "..." end
        return "[" .. it.time .. "] " .. it.method .. " " .. it.name .. "(" .. a .. ")"
    end
    return "TIME: " .. it.time .. "\nMETHOD: " .. it.method
        .. "\nREMOTE: " .. it.name .. "\nPATH: " .. it.path
        .. "\nLUA: " .. it.lua .. "\nARGS: " .. it.argsText
end

local overviewRefresh = nil

task.spawn(function()
    local ok, prod = pcall(function() return Marketplace:GetProductInfo(game.PlaceId) end)
    if ok and prod and prod.Name then productName = prod.Name end
end)

if OverviewTab then
    local gb = OverviewTab:CreateGroupbox({ Name = "Scan Summary" })

    local statRows = {
        {"PlaceID", function() return tostring(game.PlaceId) end},
        {"JobID", function() return tostring(game.JobId) end},
        {"Game", function() return productName or "?" end},
        {"Player", function() return LP.Name .. " (" .. tostring(LP.UserId) .. ")" end},
        {"ScanTime", function() return string.format("%.3f s", D.scanTime) end},
        {"State", function() return D.scanning and ("Scanning " .. tostring(D.processed)) or "Idle" end},
        {"Remotes", function() return tostring(#D.remotes) end},
        {"Functions", function() return tostring(#D.functions) end},
        {"Attributes", function() return tostring(#D.attributes) end},
        {"Values", function() return tostring(#D.values) end},
        {"Tools", function() return tostring(#D.tools) end},
        {"Scripts", function() return tostring(#D.scripts) end},
        {"ClickDetectors", function() return tostring(#D.clickDetectors) end},
        {"ProximityPrompts", function() return tostring(#D.proximityPrompts) end},
        {"Structure", function() return tostring(#D.workspaceTop) end},
        {"Players", function() return tostring(#D.players) end},
        {"Vulnerabilities", function() return tostring(#D.vulns) end},
        {"SpyLog", function() return tostring(#spyLog) end},
    }

    local statBtns = {}
    for _, row in ipairs(statRows) do
        local lbl, getter = row[1], row[2]
        local btn = gb:CreateButton({
            Name = lbl .. ": -",
            Desc = "Tap to copy",
            Callback = function()
                local v = getter()
                copyText(v)
                notify({ Title = "Copied", Content = lbl .. ": " .. v, Type = "success", Duration = 3 })
            end,
        })
        table.insert(statBtns, { btn = btn, name = lbl, getter = getter })
    end

    overviewRefresh = function()
        for _, st in ipairs(statBtns) do
            setBtnTitle(st.btn, st.name .. ": " .. st.getter())
        end
    end
    overviewRefresh()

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
        Name = "Auto Rescan on Join/Leave",
        Desc = "Throttled 15s",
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
        Name = "Copy Summary",
        Desc = "Copy summary text",
        Callback = function()
            local lines = {}
            for _, st in ipairs(statBtns) do
                table.insert(lines, st.name .. ": " .. st.getter())
            end
            copyText(table.concat(lines, "\n"))
            notify({ Title = "Copied", Content = "Summary copied", Type = "success" })
        end,
    })

    gb:CreateButton({
        Name = "Export JSON",
        Desc = "Save full report to file",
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
        Desc = "Clear scanner config",
        Callback = function()
            resetConfig()
            notify({ Title = "Settings", Content = "Cleared", Type = "warning" })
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
    local gb = RemotesTab:CreateGroupbox({ Name = "Remote Events and Bindable Events" })
    makeList(gb, function() return D.remotes end, fmtRemote, "Filter remotes")
end

if FuncsTab then
    local gb = FuncsTab:CreateGroupbox({ Name = "Remote Functions and Bindable Functions" })
    makeList(gb, function() return D.functions end, fmtRemote, "Filter functions")
end

if AttrTab then
    local gb = AttrTab:CreateGroupbox({ Name = "Attributes" })
    makeList(gb, function() return D.attributes end, fmtAttr, "Filter attributes")
end

if DataTab then
    local gbV = DataTab:CreateGroupbox({ Name = "Values" })
    makeList(gbV, function() return D.values end, fmtValue, "Filter values")
    local gbT = DataTab:CreateGroupbox({ Name = "Tools" })
    makeList(gbT, function() return D.tools end, fmtTool, "Filter tools")
end

if ScriptsTab then
    local gb = ScriptsTab:CreateGroupbox({ Name = "Scripts" })
    makeList(gb, function() return D.scripts end, fmtScript, "Filter scripts")
end

if ClickTab then
    local gbCD = ClickTab:CreateGroupbox({ Name = "ClickDetectors" })
    makeList(gbCD, function() return D.clickDetectors end, fmtCD, "Filter ClickDetectors")
    local gbPP = ClickTab:CreateGroupbox({ Name = "ProximityPrompts" })
    makeList(gbPP, function() return D.proximityPrompts end, fmtPP, "Filter ProximityPrompts")
end

if StructTab then
    local gb = StructTab:CreateGroupbox({ Name = "Workspace and ReplicatedStorage Top-Level" })
    makeList(gb, function() return D.workspaceTop end, fmtStruct, "Filter structure")
end

if PlayersTab then
    local gb = PlayersTab:CreateGroupbox({ Name = "Players" })
    makeList(gb, function() return D.players end, fmtPlayer, "Filter players")
end

if VulnTab then
    local gb = VulnTab:CreateGroupbox({ Name = "Heuristic Findings" })
    makeList(gb, function() return D.vulns end, fmtVuln, "Filter findings")
end

if LabTab then
    local SpyBox = LabTab:CreateGroupbox({ Name = "Remote Spy" })
    SpyBox:CreateToggle({
        Name = "Enable Remote Spy",
        Desc = "Hook FireServer and InvokeServer",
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
    spyRefreshFn = makeList(SpyBox, function() return spyLog end, fmtSpy, "Filter captured calls")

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

    local resultBtn = TesterBox:CreateButton({
        Name = "Last Result: -",
        Desc = "Tap to copy result",
        Callback = function()
            copyText(testerResult)
            notify({ Title = "Copied", Content = testerResult ~= "" and testerResult or "(empty)", Type = "success" })
        end,
    })

    local function setResult(txt)
        testerResult = tostring(txt)
        setBtnTitle(resultBtn, "Last Result: " .. testerResult)
    end

    local function runTester(mode)
        local path = S.testerPath or ""
        if path == "" then
            setResult("Enter Remote Path")
            notify({ Title = "Tester", Content = "Enter Remote Path", Type = "warning" })
            return
        end
        local obj = resolvePath(path)
        if not obj then
            setResult("Path not found")
            notify({ Title = "Tester", Content = "Path not found", Type = "error" })
            return
        end
        local args, err = parseArgs(S.testerArgs or "")
        if not args then
            setResult("ARGS ERROR: " .. tostring(err))
            notify({ Title = "Tester", Content = "Args error", Type = "error" })
            return
        end
        if mode == "fire" then
            local ok, res = pcall(function()
                if obj:IsA("RemoteEvent") or obj:IsA("UnreliableRemoteEvent") then
                    obj:FireServer(unpack(args))
                    return "Fired " .. obj.Name .. " (" .. #args .. " args)"
                elseif obj:IsA("BindableEvent") then
                    obj:Fire(unpack(args))
                    return "Fired bindable " .. obj.Name
                else
                    error("Not a fireable event: " .. obj.ClassName)
                end
            end)
            setResult(ok and tostring(res) or ("ERROR: " .. tostring(res)))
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
            setResult(ok and tostring(res) or ("ERROR: " .. tostring(res)))
        end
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
    if overviewRefresh then pcall(overviewRefresh) end
    task.spawn(function()
        for _, r in ipairs(listRefreshers) do
            pcall(r)
            task.wait(0.15)
        end
    end)
    notify({
        Title = "APEX SCANNER",
        Content = "Scan complete: " .. #D.remotes .. " RE, " .. #D.functions
            .. " RF, " .. #D.vulns .. " vulns (in " .. string.format("%.2f", D.scanTime) .. "s)",
        Type = "success",
        Duration = 8,
    })
end)

setLoop("uiLoop", true, RunService.Heartbeat, function()
    if os.clock() - (S._lastUi or 0) < 0.7 then return end
    S._lastUi = os.clock()
    if overviewRefresh then pcall(overviewRefresh) end
    if spyDirty and spyRefreshFn then
        spyDirty = false
        pcall(spyRefreshFn)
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