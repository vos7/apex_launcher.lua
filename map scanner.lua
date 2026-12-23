if _G.ApexScanner_Cleanup then pcall(_G.ApexScanner_Cleanup) end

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
local RS = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local StarterPlayer = game:GetService("StarterPlayer")
local StarterGui = game:GetService("StarterGui")
local Marketplace = game:GetService("MarketplaceService")
local HttpService = game:GetService("HttpService")
local LP = Players.LocalPlayer

local D = {
    remotes = {}, functions = {}, bindables = {},
    attributes = {}, scripts = {}, clickDetectors = {},
    proximityPrompts = {}, workspaceTop = {}, players = {}, vulns = {},
    scanTime = 0,
}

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

local function copyText(text)
    return pcall(function()
        if type(setclipboard) == "function" then setclipboard(tostring(text)) end
    end)
end

local function notify(t)
    if type(t) == "string" then t = { Title = "APEX SCAN", Content = t, Type = "info", Duration = 5 } end
    if type(Airflow.Notify) == "function" then
        local ok = pcall(function() Airflow:Notify(t) end)
        if ok then return end
    end
    print("[APEX SCAN] " .. tostring(t.Title) .. ": " .. tostring(t.Content))
end

local function sortItems(items)
    table.sort(items, function(a, b)
        if a.interesting and not b.interesting then return true end
        if not a.interesting and b.interesting then return false end
        return (a.name or "") < (b.name or "")
    end)
end

local function scanAll()
    local t0 = os.clock()
    D.remotes = {} D.functions = {} D.bindables = {} D.attributes = {}
    D.scripts = {} D.clickDetectors = {} D.proximityPrompts = {}
    D.workspaceTop = {} D.players = {} D.vulns = {}

    local function processRemote(d, origin)
        if d:IsA("RemoteEvent") then
            table.insert(D.remotes, { name = d.Name, path = getPath(d), parent = d.Parent and d.Parent.Name or "", origin = origin, interesting = isInteresting(d.Name) })
        elseif d:IsA("RemoteFunction") then
            table.insert(D.functions, { name = d.Name, path = getPath(d), parent = d.Parent and d.Parent.Name or "", origin = origin, interesting = isInteresting(d.Name) })
        elseif d:IsA("BindableEvent") then
            table.insert(D.bindables, { name = d.Name, path = getPath(d), parent = d.Parent and d.Parent.Name or "", origin = origin })
        end
    end

    for _, d in ipairs(RS:GetDescendants()) do pcall(processRemote, d, "RS") end
    for _, d in ipairs(Workspace:GetDescendants()) do pcall(processRemote, d, "WS") end

    local function processAttrs(d, origin)
        local ok, attrs = pcall(function() return d:GetAttributes() end)
        if not ok or not attrs then return end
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
            table.insert(D.attributes, { name = d.Name, path = getPath(d), class = d.ClassName, origin = origin, attrs = filtered, interesting = anyI })
        end
    end

    for _, d in ipairs(RS:GetDescendants()) do pcall(processAttrs, d, "RS") end
    for _, d in ipairs(Workspace:GetDescendants()) do pcall(processAttrs, d, "WS") end

    local function processScript(d, origin)
        if d:IsA("LocalScript") or d:IsA("Script") or d:IsA("ModuleScript") then
            table.insert(D.scripts, { name = d.Name, path = getPath(d), class = d.ClassName, origin = origin, interesting = isInteresting(d.Name) })
        end
    end

    for _, d in ipairs(RS:GetDescendants()) do pcall(processScript, d, "RS") end
    for _, d in ipairs(StarterPlayer:GetDescendants()) do pcall(processScript, d, "SP") end
    for _, d in ipairs(StarterGui:GetDescendants()) do pcall(processScript, d, "SG") end

    local function processClick(d)
        if d:IsA("ClickDetector") then
            table.insert(D.clickDetectors, { name = d.Name, path = getPath(d), parent = d.Parent and d.Parent.Name or "", maxDist = d.MaxActivationDistance, interesting = false })
        elseif d:IsA("ProximityPrompt") then
            table.insert(D.proximityPrompts, { name = d.Name, path = getPath(d), actionText = d.ActionText, objectText = d.ObjectText, holdDuration = d.HoldDuration, parent = d.Parent and d.Parent.Name or "", interesting = false })
        end
    end

    for _, d in ipairs(Workspace:GetDescendants()) do pcall(processClick, d) end

    for _, c in ipairs(Workspace:GetChildren()) do
        local cc, dc = 0, 0
        pcall(function() cc = #c:GetChildren() dc = #c:GetDescendants() end)
        table.insert(D.workspaceTop, { name = c.Name, path = getPath(c), class = c.ClassName, children = cc, descendants = dc, interesting = false })
    end

    for _, p in ipairs(Players:GetPlayers()) do
        local pa, ca = {}, {}
        pcall(function() pa = p:GetAttributes() end)
        if p.Character then pcall(function() ca = p.Character:GetAttributes() end) end
        local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
        table.insert(D.players, {
            name = p.Name, path = "Players/" .. p.Name,
            display = p.DisplayName, userId = p.UserId,
            attrs = pa, charAttrs = ca,
            health = hum and hum.Health or 0, maxHealth = hum and hum.MaxHealth or 0,
            isLocal = p == LP,
            interesting = next(pa) ~= nil or next(ca) ~= nil,
        })
    end

    local function addVuln(sev, title, detail, path)
        table.insert(D.vulns, { name = title, path = path or "", sev = sev, title = title, detail = detail, interesting = true })
    end

    for _, r in ipairs(D.remotes) do
        if r.interesting then addVuln("high", "RemoteEvent [" .. r.interesting .. "]", r.name, r.path) end
    end
    for _, r in ipairs(D.functions) do
        if r.interesting then addVuln("high", "RemoteFunction [" .. r.interesting .. "]", r.name, r.path) end
    end
    if #D.players > 0 then
        local noA = 0
        for _, p in ipairs(D.players) do
            if not next(p.attrs) and not next(p.charAttrs) then noA = noA + 1 end
        end
        if noA == #D.players then
            addVuln("medium", "No Player Attributes", "All players have no custom attributes - state is client-side", "Players")
        end
    end
    local fpdh = Workspace.FallenPartsDestroyHeight
    if fpdh and fpdh > -500 then
        addVuln("low", "Standard Void Height", "FallenPartsDestroyHeight = " .. tostring(fpdh), "Workspace")
    end
    for _, c in ipairs(D.clickDetectors) do
        if c.maxDist and c.maxDist > 100 then
            addVuln("medium", "High-Range ClickDetector", c.name .. " dist=" .. tostring(c.maxDist), c.path)
        end
    end

    sortItems(D.remotes)
    sortItems(D.functions)
    sortItems(D.bindables)
    sortItems(D.attributes)
    sortItems(D.scripts)
    sortItems(D.clickDetectors)
    sortItems(D.proximityPrompts)
    sortItems(D.players)

    D.scanTime = os.clock() - t0
    print(string.format("[APEX SCAN] %.3fs | RE:%d RF:%d BE:%d Attr:%d Scr:%d CD:%d PP:%d Vulns:%d",
        D.scanTime, #D.remotes, #D.functions, #D.bindables, #D.attributes,
        #D.scripts, #D.clickDetectors, #D.proximityPrompts, #D.vulns))
end

scanAll()

pcall(function() if type(Airflow.PreloadIcons) == "function" then Airflow:PreloadIcons() end end)

local Window = Airflow:CreateWindow({
    Name = "APEX SCANNER",
    LoadingSubtitle = LP.Name .. " - " .. tostring(game.PlaceId),
    ToggleKey = Enum.KeyCode.RightShift,
    Icon = "search",
    Size = UDim2.fromOffset(900, 640),
})

local function safeTab(name, icon)
    local ok, tab = pcall(function() return Window:CreateTab({ Name = name, Icon = icon }) end)
    if ok and tab then return tab end
    local ok2, tab2 = pcall(function() return Window:CreateTab({ Name = name, Icon = "settings" }) end)
    if ok2 and tab2 then return tab2 end
end

local OverviewTab = safeTab("Overview", "home")
local RemotesTab = safeTab("Remotes", "wifi")
local FuncsTab = safeTab("Functions", "code")
local AttrTab = safeTab("Attributes", "tag")
local ScriptsTab = safeTab("Scripts", "file")
local ClickTab = safeTab("Clickables", "mouse-pointer")
local StructTab = safeTab("Structure", "layers")
local PlayersTab = safeTab("Players", "users")
local VulnTab = safeTab("Vulnerabilities", "alert-triangle")

local function findGroupContainer(gb)
    if not gb then return nil end
    local cand = gb.Frame or gb.Container or gb.Content or gb.Body or gb.UIElements or gb
    if cand then
        for _, d in ipairs(cand:GetDescendants()) do
            if d:IsA("Frame") and d:FindFirstChildOfClass("UIListLayout") then return d end
        end
        for _, d in ipairs(cand:GetDescendants()) do
            if d:IsA("ScrollingFrame") then return d end
        end
        if cand:IsA("Frame") or cand:IsA("ScrollingFrame") then return cand end
    end
    return nil
end

local listRefreshers = {}

local function makeList(groupbox, itemsRef, formatter, placeholder)
    local searchText = ""
    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, -8, 0, 340)
    holder.LayoutOrder = 100
    holder.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
    holder.BorderSizePixel = 0
    local hc = Instance.new("UICorner") hc.CornerRadius = UDim.new(0, 8) hc.Parent = holder
    local hs = Instance.new("UIStroke") hs.Color = Color3.fromRGB(60, 80, 140) hs.Thickness = 1 hs.Transparency = 0.5 hs.Parent = holder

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
            if c:IsA("TextButton") then pcall(function() c:Destroy() end) end
        end
        local items = itemsRef()
        local filtered = {}
        local q = searchText:lower()
        for _, it in ipairs(items) do
            if q == "" then
                table.insert(filtered, it)
            else
                local hay = (it.name or "") .. " " .. (it.path or "") .. " " .. (it.parent or "")
                if hay:lower():find(q, 1, true) then table.insert(filtered, it) end
            end
        end
        local cap = 400
        countLbl.Text = "Showing " .. math.min(#filtered, cap) .. " of " .. #filtered
        local lim = math.min(#filtered, cap)
        for i = 1, lim do
            local it = filtered[i]
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(1, 0, 0, 32)
            btn.BackgroundColor3 = Color3.fromRGB(28, 30, 40)
            btn.BorderSizePixel = 0
            btn.Text = "  " .. formatter(it, true)
            btn.TextColor3 = it.interesting and Color3.fromRGB(255, 200, 100) or Color3.fromRGB(230, 230, 240)
            btn.Font = Enum.Font.Gotham
            btn.TextSize = 12
            btn.TextXAlignment = Enum.TextXAlignment.Left
            btn.TextTruncate = Enum.TextTruncate.AtEnd
            btn.LayoutOrder = i
            btn.Parent = scroll
            local bc = Instance.new("UICorner") bc.CornerRadius = UDim.new(0, 6) bc.Parent = btn
            btn.MouseButton1Click:Connect(function()
                local txt = formatter(it, false)
                copyText(txt)
                notify({ Title = "Copied", Content = txt, Type = "success", Duration = 4 })
            end)
        end
    end

    groupbox:CreateInput({
        Name = "Search",
        Desc = placeholder or "Filter by name or path",
        Default = "",
        Callback = function(v)
            searchText = tostring(v or "")
            pcall(render)
        end,
    })

    groupbox:CreateButton({
        Name = "Refresh",
        Desc = "Reload from scan",
        Callback = function() pcall(render) notify({ Title = "List", Content = "Refreshed", Type = "success" }) end,
    })

    groupbox:CreateButton({
        Name = "Copy Visible",
        Desc = "Copy filtered items",
        Callback = function()
            local lines = {}
            local items = itemsRef()
            local q = searchText:lower()
            for _, it in ipairs(items) do
                if q == "" or ((it.name or "") .. " " .. (it.path or "")):lower():find(q, 1, true) then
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
            for _, it in ipairs(itemsRef()) do table.insert(lines, formatter(it, false)) end
            copyText(table.concat(lines, "\n"))
            notify({ Title = "Copied All", Content = #lines .. " items", Type = "success" })
        end,
    })

    task.wait(0.1)
    local cont = findGroupContainer(groupbox)
    if cont then holder.Parent = cont end

    pcall(render)
    table.insert(listRefreshers, render)
    return render
end

local function fmtRemote(it, compact)
    if compact then
        return it.name .. "  |  " .. it.parent .. (it.interesting and ("  [" .. it.interesting .. "]") or "")
    end
    return it.path
end

local function fmtAttr(it, compact)
    if compact then
        local keys = {}
        for k in pairs(it.attrs) do table.insert(keys, k) end
        table.sort(keys)
        local ks = table.concat(keys, ", ")
        if #ks > 55 then ks = ks:sub(1, 52) .. "..." end
        return "[" .. it.class .. "] " .. ks
    end
    local lines = { "PATH: " .. it.path }
    for k, v in pairs(it.attrs) do
        table.insert(lines, "  " .. k .. " = " .. tostring(v))
    end
    return table.concat(lines, "\n")
end

local function fmtScript(it, compact)
    if compact then
        return "[" .. it.class .. "]  " .. it.name .. "  |  " .. it.origin
    end
    return it.path
end

local function fmtCD(it, compact)
    if compact then return "CD  " .. it.name .. "  |  " .. it.parent .. "  |  d=" .. tostring(it.maxDist) end
    return it.path .. "  (dist=" .. tostring(it.maxDist) .. ")"
end

local function fmtPP(it, compact)
    if compact then return "PP  " .. it.name .. "  |  " .. tostring(it.actionText) .. " / " .. tostring(it.objectText) end
    return it.path .. "  (action=" .. tostring(it.actionText) .. ", object=" .. tostring(it.objectText) .. ", hold=" .. tostring(it.holdDuration) .. ")"
end

local function fmtStruct(it, compact)
    if compact then return "[" .. it.class .. "]  " .. it.name .. "  |  c=" .. it.children .. " d=" .. it.descendants end
    return it.name .. "  (" .. it.class .. ", children=" .. it.children .. ", descendants=" .. it.descendants .. ")"
end

local function fmtPlayer(it, compact)
    if compact then
        local tag = it.isLocal and " [YOU]" or ""
        return it.name .. tag .. "  |  HP " .. math.floor(it.health) .. "/" .. math.floor(it.maxHealth)
    end
    local lines = {
        "Name: " .. it.name,
        "Display: " .. tostring(it.display),
        "UserId: " .. it.userId,
        "Health: " .. it.health .. "/" .. it.maxHealth,
        "Player Attributes:",
    }
    for k, v in pairs(it.attrs) do table.insert(lines, "  " .. k .. " = " .. tostring(v)) end
    if next(it.charAttrs) then
        table.insert(lines, "Character Attributes:")
        for k, v in pairs(it.charAttrs) do table.insert(lines, "  " .. k .. " = " .. tostring(v)) end
    end
    return table.concat(lines, "\n")
end

local function fmtVuln(it, compact)
    if compact then return "[" .. it.sev:upper() .. "]  " .. it.title .. "  -  " .. it.detail end
    return "[" .. it.sev:upper() .. "] " .. it.title .. "\nDETAIL: " .. it.detail .. "\nPATH: " .. it.path
end

if OverviewTab then
    local gb = OverviewTab:CreateGroupbox({ Name = "Scan Summary" })

    local info = Instance.new("Frame")
    info.Size = UDim2.new(1, -8, 0, 220)
    info.LayoutOrder = 50
    info.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
    info.BorderSizePixel = 0
    local ic = Instance.new("UICorner") ic.CornerRadius = UDim.new(0, 8) ic.Parent = info
    local is_ = Instance.new("UIStroke") is_.Color = Color3.fromRGB(60, 80, 140) is_.Thickness = 1 is_.Transparency = 0.5 is_.Parent = info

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

    local function updateInfo()
        local gameName = "?"
        pcall(function()
            local ok, prod = pcall(function() return Marketplace:GetProductInfo(game.PlaceId) end)
            if ok and prod and prod.Name then gameName = prod.Name end
        end)
        local lines = {
            "Place ID: " .. tostring(game.PlaceId),
            "Game: " .. gameName,
            "LocalPlayer: " .. LP.Name .. " (" .. tostring(LP.UserId) .. ")",
            "Scan Time: " .. string.format("%.3f s", D.scanTime),
            "",
            "RemoteEvents: " .. #D.remotes,
            "RemoteFunctions: " .. #D.functions,
            "BindableEvents: " .. #D.bindables,
            "Attributes (filtered): " .. #D.attributes,
            "Scripts: " .. #D.scripts,
            "ClickDetectors: " .. #D.clickDetectors,
            "ProximityPrompts: " .. #D.proximityPrompts,
            "Workspace Top-Level: " .. #D.workspaceTop,
            "Players: " .. #D.players,
            "Vulnerabilities: " .. #D.vulns,
        }
        lbl.Text = table.concat(lines, "\n")
    end

    updateInfo()
    task.wait(0.1)
    local cont = findGroupContainer(gb)
    if cont then info.Parent = cont end

    gb:CreateButton({
        Name = "Re-scan",
        Desc = "Run full scan again",
        Callback = function()
            scanAll()
            updateInfo()
            for _, r in ipairs(listRefreshers) do pcall(r) end
            notify({ Title = "Scan", Content = "Complete in " .. string.format("%.3f", D.scanTime) .. "s", Type = "success", Duration = 6 })
        end,
    })

    gb:CreateButton({
        Name = "Export JSON",
        Desc = "Write report to file",
        Callback = function()
            local out = {
                placeId = game.PlaceId,
                jobId = game.JobId,
                scannedAt = os.date("%Y-%m-%d %H:%M:%S"),
                scanTime = D.scanTime,
                localPlayer = { name = LP.Name, userId = LP.UserId },
                remotes = D.remotes,
                functions = D.functions,
                bindables = D.bindables,
                attributes = D.attributes,
                scripts = D.scripts,
                clickDetectors = D.clickDetectors,
                proximityPrompts = D.proximityPrompts,
                workspaceTop = D.workspaceTop,
                players = D.players,
                vulns = D.vulns,
            }
            local ok, json = pcall(function() return HttpService:JSONEncode(out) end)
            if not ok then notify({ Title = "Export", Content = "Encode failed", Type = "error" }) return end
            if type(writefile) == "function" then
                local ok2 = pcall(function() writefile("ApexScanner_Report.json", json) end)
                if ok2 then
                    notify({ Title = "Export", Content = "Saved ApexScanner_Report.json (" .. #json .. " bytes)", Type = "success", Duration = 8 })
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
            print("PlaceId:", game.PlaceId)
            print("RE:", #D.remotes, "RF:", #D.functions, "BE:", #D.bindables)
            print("--- REMOTES ---")
            for _, r in ipairs(D.remotes) do print("  " .. r.path) end
            print("--- FUNCTIONS ---")
            for _, r in ipairs(D.functions) do print("  " .. r.path) end
            print("--- VULNS ---")
            for _, v in ipairs(D.vulns) do print("  [" .. v.sev .. "] " .. v.title .. ": " .. v.detail) end
            print("=== END REPORT ===")
            notify({ Title = "Print", Content = "Logged to output", Type = "success" })
        end,
    })
end

if RemotesTab then
    local gb = RemotesTab:CreateGroupbox({ Name = "RemoteEvents" })
    makeList(gb, function() return D.remotes end, fmtRemote, "Filter by name, parent, or path")
end

if FuncsTab then
    local gb = FuncsTab:CreateGroupbox({ Name = "RemoteFunctions" })
    makeList(gb, function() return D.functions end, fmtRemote, "Filter by name, parent, or path")
end

if AttrTab then
    local gb = AttrTab:CreateGroupbox({ Name = "Attributes" })
    makeList(gb, function() return D.attributes end, fmtAttr, "Filter by key, class, or path")
end

if ScriptsTab then
    local gb = ScriptsTab:CreateGroupbox({ Name = "Scripts" })
    makeList(gb, function() return D.scripts end, fmtScript, "Filter by name, class, or path")
end

if ClickTab then
    local gbCD = ClickTab:CreateGroupbox({ Name = "ClickDetectors" })
    makeList(gbCD, function() return D.clickDetectors end, fmtCD, "Filter ClickDetector")
    local gbPP = ClickTab:CreateGroupbox({ Name = "ProximityPrompts" })
    makeList(gbPP, function() return D.proximityPrompts end, fmtPP, "Filter ProximityPrompt")
end

if StructTab then
    local gb = StructTab:CreateGroupbox({ Name = "Workspace Top-Level" })
    makeList(gb, function() return D.workspaceTop end, fmtStruct, "Filter by name or class")
end

if PlayersTab then
    local gb = PlayersTab:CreateGroupbox({ Name = "Players" })
    makeList(gb, function() return D.players end, fmtPlayer, "Filter by name or userId")
end

if VulnTab then
    local gb = VulnTab:CreateGroupbox({ Name = "Heuristic Findings" })
    makeList(gb, function() return D.vulns end, fmtVuln, "Filter by severity or keyword")
end

_G.ApexScanner_Cleanup = function()
    for _, r in ipairs(listRefreshers) do listRefreshers[r] = nil end
    table.clear(listRefreshers)
    pcall(function()
        if type(Airflow.Destroy) == "function" then Airflow:Destroy()
        elseif type(Window.Destroy) == "function" then Window:Destroy() end
    end)
    _G.ApexScanner_Cleanup = nil
end

notify({ Title = "APEX SCANNER", Content = "Scan complete in " .. string.format("%.3f", D.scanTime) .. "s  |  " .. #D.remotes .. " RE  |  " .. #D.functions .. " RF  |  " .. #D.vulns .. " vulns", Type = "success", Duration = 8 })