if _G.ApexLauncher_Cleanup then pcall(_G.ApexLauncher_Cleanup) end

local Players          = game:GetService("Players")
local TeleportService  = game:GetService("TeleportService")
local HttpService      = game:GetService("HttpService")
local TweenService     = game:GetService("TweenService")
local CoreGui          = game:GetService("CoreGui")
local GuiService       = game:GetService("GuiService")
local LP               = Players.LocalPlayer

local CONFIG = {
    AUTO_EXEC_ON_JOIN = true,
    HTTP_TIMEOUT      = 8,
}

local REPO_RAW = "https://raw.githubusercontent.com/vos7/apex_launcher.lua/main/"
local REPO_JSD = "https://cdn.jsdelivr.net/gh/vos7/apex_launcher.lua@main/"
local REPO_GHK = "https://raw.githack.com/vos7/apex_launcher.lua/main/"

local SCRIPTS = {
    {
        gameName   = "Brookhaven RP",
        scriptName = "APEX BROOKHAVEN",
        category   = "Roleplay",
        urls = {
            REPO_RAW .. "Brookhaven.lua",
            REPO_JSD .. "Brookhaven.lua",
            REPO_GHK .. "Brookhaven.lua",
        },
        placeId    = 4924922222,
        placeIds   = { 4924922222 },
        aliases    = { "brookhaven", "brookhaven rp", "bh" },
        desc       = "Kill by couch, protection, troll, fly, ESP and more",
        fingerprint = function()
            local re = game:GetService("ReplicatedStorage")
            local reFolder = re:FindFirstChild("RE")
            if reFolder then
                if reFolder:FindFirstChild("1Too1l")
                    or reFolder:FindFirstChild("1Playe1rTrigge1rEven1t")
                    or reFolder:FindFirstChild("1Avata1rOrigina1l")
                    or reFolder:FindFirstChild("1Player1sHous1e") then
                    return true
                end
            end
            if workspace:FindFirstChild("WorkspaceCom") then return true end
            local pg = LP:FindFirstChild("PlayerGui")
            if pg and (pg:FindFirstChild("PlayerHandler") or pg:FindFirstChild("ClientGameSetting")) then
                return true
            end
            return false
        end,
    },
    {
        gameName   = "Blox Fruits",
        scriptName = "APEX BLOX FRUITS",
        category   = "RPG / Grind",
        urls = {
            REPO_RAW .. "bloxfruit.lua",
            REPO_JSD .. "bloxfruit.lua",
            REPO_GHK .. "bloxfruit.lua",
        },
        placeId    = 2753915549,
        placeIds   = { 2753915549, 4442272183, 7449423635, 7441598531 },
        aliases    = { "blox fruits", "bloxfruit", "blox fruits update" },
        desc       = "Auto farm, Sea 1/2/3 detect, quests, ESP, teleport, fly",
        fingerprint = function()
            local re = game:GetService("ReplicatedStorage")
            local rem = re:FindFirstChild("Remotes")
            if rem and (rem:FindFirstChild("CommF_") or rem:FindFirstChild("CommE")) then
                return true
            end
            if workspace:FindFirstChild("SeaBeasts") or workspace:FindFirstChild("ChestModels") then
                return true
            end
            return false
        end,
    },
    {
        gameName   = "RoChess",
        scriptName = "APEX CHESS",
        category   = "Chess",
        urls = {
            REPO_RAW .. "Rochess.lua",
            REPO_JSD .. "Rochess.lua",
            REPO_GHK .. "Rochess.lua",
        },
        placeId    = 130878180532794,
        placeIds   = { 130878180532794 },
        aliases    = { "rochess", "chess" },
        desc       = "Auto play, opening book, arrows, scanner, stats",
        fingerprint = function()
            local re = game:GetService("ReplicatedStorage")
            if re:FindFirstChild("Chess") or re:FindFirstChild("ChessClient") then return true end
            return false
        end,
    },
    {
        gameName   = "Murder Mystery 2",
        scriptName = "APEX MM2",
        category   = "Round-based",
        urls = {
            REPO_RAW .. "mm2.lua",
            REPO_JSD .. "mm2.lua",
            REPO_GHK .. "mm2.lua",
        },
        placeId    = 142823291,
        placeIds   = { 142823291 },
        aliases    = { "murder mystery 2", "mm2", "murder mystery" },
        desc       = "Role ESP, silent aim, kill aura, auto farm, fly, godmode",
        fingerprint = function()
            local re = game:GetService("ReplicatedStorage")
            local remotes = re:FindFirstChild("Remotes")
            if remotes then
                local gp = remotes:FindFirstChild("Gameplay")
                if gp and (gp:FindFirstChild("RoleSelect") or gp:FindFirstChild("KillEvent") or gp:FindFirstChild("RoundStart")) then
                    return true
                end
            end
            return false
        end,
    },
}

local COL = {
    card        = Color3.fromRGB(26, 29, 36),
    cardHover   = Color3.fromRGB(32, 36, 45),
    border      = Color3.fromRGB(45, 50, 62),
    accent      = Color3.fromRGB(59, 130, 246),
    accentHover = Color3.fromRGB(79, 150, 255),
    green       = Color3.fromRGB(34, 197, 94),
    greenHover  = Color3.fromRGB(46, 213, 108),
    text        = Color3.fromRGB(242, 244, 248),
    dim         = Color3.fromRGB(156, 163, 178),
    mute        = Color3.fromRGB(98, 106, 122),
    divider     = Color3.fromRGB(42, 47, 58),
    pillBg      = Color3.fromRGB(36, 41, 52),
    err         = Color3.fromRGB(248, 113, 113),
    warn        = Color3.fromRGB(251, 191, 36),
}
local TI = { fast = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out) }

local function rawHttpFn()
    if type(request) == "function" then return request end
    if type(http_request) == "function" then return http_request end
    if type(syn) == "table" and type(syn.request) == "function" then return syn.request end
    if type(http) == "table" and type(http.request) == "function" then return http.request end
    return nil
end

local function safeRequest(opts)
    local fn = rawHttpFn()
    if not fn then return nil, "no http function" end
    local result, finished = nil, false
    task.spawn(function()
        local ok, res = pcall(fn, opts)
        if ok and type(res) == "table" then result = res end
        finished = true
    end)
    local t0 = tick()
    while not finished and (tick() - t0) < CONFIG.HTTP_TIMEOUT do
        task.wait(0.1)
    end
    if not finished then return nil, "timeout" end
    if not result then return nil, "request failed" end
    return result
end

local function safeHttpGet(url)
    local res, err = safeRequest({ Url = url, Method = "GET" })
    if res and type(res.Body) == "string" and #res.Body > 0 then
        return res.Body
    end
    local ok, body = pcall(function() return game:HttpGet(url) end)
    if ok and type(body) == "string" and #body > 0 then
        return body
    end
    return nil, err or tostring(body)
end

local function loadAirflow()
    local src, err = safeHttpGet("https://raw.githubusercontent.com/bobloscript/Robly_Airflow/main/Source.luau")
    if not src then
        error("Airflow load failed: " .. tostring(err))
    end
    return loadstring(src)()
end

local Airflow = loadAirflow()

local function getGuiRoots()
    local roots = {}
    local okH, hui = pcall(function() if type(gethui) == "function" then return gethui() end end)
    if okH and hui then table.insert(roots, hui) end
    table.insert(roots, CoreGui)
    local okP, pg = pcall(function() return LP:FindFirstChild("PlayerGui") end)
    if okP and pg then table.insert(roots, pg) end
    return roots
end

local universeCache = {}
local function resolveUniverseId(placeId)
    if universeCache[placeId] then return universeCache[placeId] end
    local body = safeHttpGet("https://apis.roblox.com/universes/v1/places/" .. tostring(placeId) .. "/universe")
    if body then
        local okD, data = pcall(function() return HttpService:JSONDecode(body) end)
        if okD and type(data) == "table" and data.universeId then
            universeCache[placeId] = data.universeId
            return data.universeId
        end
    end
    return nil
end

local function applyGameIcon(imgLabel, placeId)
    pcall(function()
        imgLabel.Image = "rbxthumb://type=GameIcon&id=" .. tostring(placeId) .. "&w=150&h=150"
    end)
    task.spawn(function()
        local uid = resolveUniverseId(placeId)
        if uid then
            pcall(function()
                imgLabel.Image = "rbxthumb://type=GameIcon&id=" .. tostring(uid) .. "&w=150&h=150"
            end)
        end
    end)
end

local function buildChevronIcon(parent, color, size)
    size = size or 12
    local root = Instance.new("Frame")
    root.Size = UDim2.new(0, size, 0, size)
    root.BackgroundTransparency = 1
    root.Parent = parent

    local b1 = Instance.new("Frame")
    b1.Size = UDim2.new(0, math.floor(size * 0.42), 0, 2)
    b1.Position = UDim2.new(0, math.floor(size * 0.28), 0, math.floor(size * 0.30))
    b1.AnchorPoint = Vector2.new(0.5, 0.5)
    b1.Rotation = 45
    b1.BackgroundColor3 = color
    b1.BorderSizePixel = 0
    b1.Parent = root

    local b2 = Instance.new("Frame")
    b2.Size = UDim2.new(0, math.floor(size * 0.42), 0, 2)
    b2.Position = UDim2.new(0, math.floor(size * 0.28), 0, math.floor(size * 0.70))
    b2.AnchorPoint = Vector2.new(0.5, 0.5)
    b2.Rotation = -45
    b2.BackgroundColor3 = color
    b2.BorderSizePixel = 0
    b2.Parent = root
    return root
end

local function normalize(str)
    str = tostring(str):lower()
    str = str:gsub("[^%w%s]", " ")
    str = str:gsub("%s+", " ")
    str = str:gsub("^%s+", "")
    str = str:gsub("%s+$", "")
    return str
end

local function scriptMatchesGame(script)
    local pidCur = tostring(game.PlaceId)
    if script.placeId and pidCur == tostring(script.placeId) then return true, "PlaceId" end
    if script.placeIds then
        for _, id in ipairs(script.placeIds) do
            if pidCur == tostring(id) then return true, "PlaceId(sea)" end
        end
    end
    if script.fingerprint then
        local ok, res = pcall(script.fingerprint)
        if ok and res then return true, "Fingerprint" end
    end
    local gname = normalize(game.Name)
    if gname ~= "ugc" and gname ~= "unknown" and gname ~= "" then
        local targets = { script.gameName }
        if script.aliases then
            for _, a in ipairs(script.aliases) do table.insert(targets, a) end
        end
        for _, t in ipairs(targets) do
            local nt = normalize(t)
            if nt ~= "" and (gname == nt or gname:find(nt, 1, true)) then
                return true, "Name"
            end
        end
    end
    return false, nil
end

local function isExactPlace(script)
    local pidCur = tostring(game.PlaceId)
    if script.placeId and pidCur == tostring(script.placeId) then return true end
    if script.placeIds then
        for _, id in ipairs(script.placeIds) do
            if pidCur == tostring(id) then return true end
        end
    end
    return false
end

local function detectCurrentScript()
    for _, s in ipairs(SCRIPTS) do
        local ok, reason = scriptMatchesGame(s)
        if ok then return s, reason end
    end
    return nil, nil
end

local detectedScript, detectedReason = detectCurrentScript()
print(string.format("[APEX LAUNCHER v10.2] Game: %s | PlaceId: %s | Detected: %s (%s)",
    game.Name, tostring(game.PlaceId),
    detectedScript and detectedScript.scriptName or "NONE",
    tostring(detectedReason)))

local function isBadHttpBody(data)
    if type(data) ~= "string" then return true end
    if #data < 30 then return true end
    local t = data:gsub("^%s+", "")
    if t:find("^404:") or t:find("^<!DOCTYPE") or t:find("^<html") or t:find("^<HTML")
        or t:find("^Couldn't find") or t:find("^Could not find") or t:find('^"message"')
        or t:find("^%s*{") or t:find("^%s*%[") then
        return true
    end
    return false
end

local function cleanLuaSource(data)
    if type(data) ~= "string" then return nil end
    data = data:gsub("^\239\187\191", "")
    local t = data:gsub("^%s+", "")
    if t:sub(1, 6) == "```lua" or t:sub(1, 3) == "```" then
        data = data:gsub("^%s*```[%w]*%s*", "")
        data = data:gsub("%s*```%s*$", "")
    end
    return data
end

local function fetchFirstWorking(urls)
    if type(urls) == "string" then urls = { urls } end
    local lastErr = "no urls"
    for _, url in ipairs(urls or {}) do
        local data, err = safeHttpGet(url)
        if data then
            if isBadHttpBody(data) then
                lastErr = "HTTP 404/invalid body: " .. tostring(url)
                print("[APEX LAUNCHER] Skip bad body: " .. tostring(url))
            else
                data = cleanLuaSource(data)

                local chunk, cerr = loadstring(data, "@APEX_URL")
                if type(chunk) == "function" then
                    return data, url, chunk
                end

                local wrapped = "(function(...)\n" .. data .. "\nend)()"
                local wchunk, werr = loadstring(wrapped, "@APEX_WRAPPED")
                if type(wchunk) == "function" then
                    print("[APEX LAUNCHER] Wrapped code in vararg function for " .. tostring(url))
                    return wrapped, url, wchunk
                end

                lastErr = "syntax: " .. tostring(cerr)
                print("[APEX LAUNCHER] Compile failed from " .. tostring(url) .. " -> " .. tostring(cerr))
            end
        else
            lastErr = "request failed: " .. tostring(url) .. " (" .. tostring(err) .. ")"
            print("[APEX LAUNCHER] Request failed: " .. tostring(url) .. " -> " .. tostring(err))
        end
    end
    return nil, lastErr
end

local function queueAutoExec(urls)
    if not CONFIG.AUTO_EXEC_ON_JOIN then return false, "disabled by config" end
    local list = type(urls) == "string" and { urls } or urls
    if not list or #list == 0 then return false, "no url" end

    local qfunc = nil
    if type(queue_on_teleport) == "function" then
        qfunc = queue_on_teleport
    elseif type(getgenv) == "function" then
        local g = getgenv()
        if g and type(g.queue_on_teleport) == "function" then
            qfunc = g.queue_on_teleport
        end
    end
    if not qfunc and type(syn) == "table" and type(syn.queue_on_teleport) == "function" then
        qfunc = syn.queue_on_teleport
    end
    if not qfunc then return false, "queue_on_teleport not supported" end

    local quoted = {}
    for _, u in ipairs(list) do table.insert(quoted, '"' .. tostring(u) .. '"') end

    local code = 'task.wait(5) pcall(function() '
        .. 'local urls = {' .. table.concat(quoted, ",") .. '} '
        .. 'local src for _,u in ipairs(urls) do '
        .. 'local ok,d = pcall(function() return game:HttpGet(u) end) '
        .. 'if ok and type(d)=="string" and #d>30 then '
        .. 'local t=d:gsub("^%s+","") '
        .. 'if not t:find("^404:") and not t:find("^<!DOCTYPE") and not t:find("^<html") then '
        .. 'local f=loadstring(d) if type(f)=="function" then src=d break end end end end '
        .. 'if src then local f=loadstring(src) if type(f)=="function" then f() end end '
        .. 'end)'

    local ok, err = pcall(qfunc, code)
    if ok then return true, "queue_on_teleport" end
    return false, tostring(err)
end

local function fetchJobId(placeId)
    local body = safeHttpGet("https://games.roblox.com/v1/games/" .. tostring(placeId) .. "/servers/Public?limit=10&sortOrder=Asc")
    if body then
        local okD, data = pcall(function() return HttpService:JSONDecode(body) end)
        if okD and type(data) == "table" and data.data and data.data[1] and data.data[1].id then
            return data.data[1].id
        end
    end
    return nil
end

local function attemptJoin(script, onError, onSuccess, onLog)
    if isExactPlace(script) then
        onError("Already in this game - press EXECUTE")
        return
    end

    local queued, qsrc = queueAutoExec(script.urls or script.url)
    if onLog then
        onLog(queued and ("Auto-exec queued (" .. tostring(qsrc) .. ")") or ("Auto-exec: " .. tostring(qsrc)))
    end

    task.spawn(function()
        local left = false
        local function checkLeft() return isExactPlace(script) end
        local function waitOrLeave(sec)
            local t0 = os.clock()
            while os.clock() - t0 < sec do
                if checkLeft() then left = true return true end
                task.wait(0.15)
            end
            return checkLeft()
        end

        if not left and TeleportService.TeleportAsync then
            local ok = pcall(function()
                local opts = Instance.new("TeleportOptions")
                opts.ShouldTeleportToPrivateServer = false
                TeleportService:TeleportAsync(script.placeId, { LP }, opts)
            end)
            if ok then
                if onLog then onLog("Tried TeleportAsync...") end
                if waitOrLeave(2.0) then left = true end
            else
                if onLog then onLog("TeleportAsync blocked - trying next") end
            end
        end

        if not left then
            local ok = pcall(function() TeleportService:Teleport(script.placeId, LP) end)
            if ok then
                if onLog then onLog("Tried Teleport...") end
                if waitOrLeave(2.0) then left = true end
            else
                if onLog then onLog("Teleport blocked - trying next") end
            end
        end

        if not left then
            local jobId = fetchJobId(script.placeId)
            if jobId then
                local ok = pcall(function()
                    TeleportService:TeleportToPlaceInstance(script.placeId, jobId, LP)
                end)
                if ok then
                    if onLog then onLog("Tried TeleportToPlaceInstance...") end
                    if waitOrLeave(2.0) then left = true end
                end
            else
                if onLog then onLog("No public jobId - trying Deep Link") end
            end
        end

        if not left then
            local uris = {
                "roblox://placeId=" .. tostring(script.placeId),
                "roblox://experiences/start?placeId=" .. tostring(script.placeId),
            }
            for _, uri in ipairs(uris) do
                if left then break end
                local ok = pcall(function() GuiService:OpenUrl(uri) end)
                if ok then
                    if onLog then onLog("Tried OpenUrl: " .. uri) end
                    if waitOrLeave(1.5) then left = true end
                end
            end
        end

        if left then
            if onSuccess then onSuccess("Joined") end
        else
            if onError then onError("All teleport methods failed. Disable Auto-Exec or join manually.") end
        end
    end)
end

local function executeScript(script, onError, onSuccess)
    task.spawn(function()
        local src, used, chunk = fetchFirstWorking(script.urls or script.url)
        if not src then
            print("[APEX LAUNCHER] Load error (" .. script.scriptName .. "): " .. tostring(used))
            onError("All URLs failed: " .. tostring(used))
            return
        end

        print("[APEX LAUNCHER] Loaded " .. script.scriptName .. " from " .. tostring(used))

        local fn = chunk
        if type(fn) ~= "function" then
            local cErr
            fn, cErr = loadstring(src, "@" .. tostring(script.scriptName))
            if type(fn) ~= "function" then
                print("[APEX LAUNCHER] Compile error (" .. script.scriptName .. "): " .. tostring(cErr))
                onError("loadstring failed: " .. tostring(cErr))
                return
            end
        end

        local runtimeErr = nil
        task.spawn(function()
            local ok, err = pcall(fn)
            if not ok then runtimeErr = tostring(err) end
        end)
        task.wait(0.35)

        if runtimeErr then
            print("[APEX LAUNCHER] Runtime error (" .. script.scriptName .. "): " .. runtimeErr)
            onError(runtimeErr)
            return
        end

        if onSuccess then onSuccess(used) end
        task.delay(0.2, function()
            if _G.ApexLauncher_Cleanup then pcall(_G.ApexLauncher_Cleanup) end
        end)
    end)
end

local Window = Airflow:CreateWindow({
    Name = "APEX LAUNCHER",
    LoadingSubtitle = LP.Name,
    Icon = "rocket",
    ToggleUIKeybind = "RightShift",
    ConfigurationSaving = { Enabled = false },
    Home = {
        Tier = "Free",
        Stats = { "Players", "FPS", "Ping" },
        SupportedExecutors = { "Potassium", "Delta", "Codex" },
    },
})

local ScriptsTab = Window:CreateTab({
    Name = "Scripts",
    Icon = "list",
    Desc = "My scripts",
})

local gameInfoText = string.format("Game: %s | PlaceId: %s", game.Name, tostring(game.PlaceId))
local anchorBox = ScriptsTab:AddLeftGroupbox({ Name = "Scripts", Icon = "list" })
anchorBox:CreateLabel({ Text = gameInfoText, UpdateRate = 9999 })

local launcherScreenGui = nil

local function findLabelByText(root, text)
    for _, d in ipairs(root:GetDescendants()) do
        if d:IsA("TextLabel") and d.Text == text then return d end
    end
    return nil
end

local function findPageContainer()
    local deadline = os.clock() + 6
    while os.clock() < deadline do
        for _, root in ipairs(getGuiRoots()) do
            if root then
                for _, sg in ipairs(root:GetChildren()) do
                    if sg:IsA("ScreenGui") then
                        local lbl = findLabelByText(sg, gameInfoText)
                        if lbl then
                            launcherScreenGui = sg
                            local cur = lbl
                            local fallback = nil
                            for _ = 1, 14 do
                                cur = cur and cur.Parent
                                if not cur or cur == sg then break end
                                if cur:IsA("ScrollingFrame") then
                                    return cur, sg, false
                                end
                                if not fallback and cur:IsA("Frame") and cur.AbsoluteSize.X > 280 and cur.AbsoluteSize.Y > 200 then
                                    fallback = cur
                                end
                            end
                            if fallback then
                                return fallback, sg, true
                            end
                        end
                    end
                end
            end
        end
        task.wait(0.15)
    end
    return nil, nil, false
end

local function prepareScroller(container, isFallbackFrame)
    if not container then return nil end
    local scroller = container
    if isFallbackFrame or not container:IsA("ScrollingFrame") then
        for _, ch in ipairs(container:GetChildren()) do
            if ch:IsA("ScrollingFrame") or ch:IsA("Frame") or ch:IsA("CanvasGroup") then
                pcall(function() ch:Destroy() end)
            end
        end
        local sf = Instance.new("ScrollingFrame")
        sf.Name = "APEX_CustomScroller"
        sf.Size = UDim2.new(1, 0, 1, 0)
        sf.Position = UDim2.new(0, 0, 0, 0)
        sf.BackgroundTransparency = 1
        sf.BorderSizePixel = 0
        sf.Parent = container
        scroller = sf
    end
    return scroller
end

local cardWrappers = {}
local bannerRefs = {}

local function updateBanner()
    if not bannerRefs.banner or not bannerRefs.banner.Parent then return end
    local curDet, curReason = detectCurrentScript()
    if curDet then
        detectedScript, detectedReason = curDet, curReason
    end
    bannerRefs.name.Text = game.Name .. "  |  PlaceId: " .. tostring(game.PlaceId)
    bannerRefs.status.Text = detectedScript and ("Detected: " .. detectedScript.scriptName) or "Detected: None"
    bannerRefs.status.TextColor3 = detectedScript and COL.green or COL.warn
    bannerRefs.reason.Text = detectedScript and ("Match: " .. tostring(detectedReason) .. " | READY") or "No script matched"
    bannerRefs.reason.TextColor3 = detectedScript and COL.dim or COL.mute
    if bannerRefs.autoBtnLbl then
        bannerRefs.autoBtnLbl.Text = "Auto-Exec: " .. (CONFIG.AUTO_EXEC_ON_JOIN and "ON" or "OFF")
        bannerRefs.autoBtn.BackgroundColor3 = CONFIG.AUTO_EXEC_ON_JOIN and COL.green or COL.mute
    end
end

local function updateAllCards()
    updateBanner()
    for _, item in ipairs(cardWrappers) do
        local script = item.script
        local inGame = scriptMatchesGame(script)
        item.inGame = inGame
        if detectedScript == script then item.inGame = true end

        item.statusTxt.Text = item.inGame and "READY" or "JOIN TO USE"
        item.statusTxt.TextColor3 = item.inGame and COL.green or COL.accent
        item.statusDot.BackgroundColor3 = item.inGame and COL.green or COL.accent
        item.statusPill.BackgroundColor3 = item.inGame and Color3.fromRGB(22, 60, 40) or Color3.fromRGB(28, 45, 74)

        if not item.busy then
            item.btnLbl.Text = item.inGame and "EXECUTE" or "JOIN"
            item.btn.BackgroundColor3 = item.inGame and COL.green or COL.accent
            item.btnStroke.Color = item.inGame and COL.greenHover or COL.accentHover
        end
    end
end

local function buildBanner(scroller)
    local banner = Instance.new("Frame")
    banner.Name = "DetectedBanner"
    banner.Size = UDim2.new(1, -8, 0, 62)
    banner.Position = UDim2.new(0, 4, 0, 0)
    banner.BackgroundColor3 = Color3.fromRGB(20, 23, 29)
    banner.BorderSizePixel = 0
    banner.LayoutOrder = 0
    banner.Parent = scroller
    Instance.new("UICorner", banner).CornerRadius = UDim.new(0, 10)

    local bStroke = Instance.new("UIStroke")
    bStroke.Color = COL.border
    bStroke.Thickness = 1
    bStroke.Transparency = 0.3
    bStroke.Parent = banner

    local bTitle = Instance.new("TextLabel")
    bTitle.Size = UDim2.new(0, 110, 0, 14)
    bTitle.Position = UDim2.new(0, 12, 0, 7)
    bTitle.BackgroundTransparency = 1
    bTitle.Text = "CURRENT GAME"
    bTitle.TextColor3 = COL.mute
    bTitle.TextSize = 9
    bTitle.Font = Enum.Font.GothamBold
    bTitle.TextXAlignment = Enum.TextXAlignment.Left
    bTitle.Parent = banner

    local bName = Instance.new("TextLabel")
    bName.Size = UDim2.new(1, -250, 0, 18)
    bName.Position = UDim2.new(0, 12, 0, 23)
    bName.BackgroundTransparency = 1
    bName.Text = game.Name .. "  |  PlaceId: " .. tostring(game.PlaceId)
    bName.TextColor3 = COL.text
    bName.TextSize = 12
    bName.Font = Enum.Font.GothamBold
    bName.TextXAlignment = Enum.TextXAlignment.Left
    bName.TextTruncate = Enum.TextTruncate.AtEnd
    bName.Parent = banner

    local autoBtn = Instance.new("TextButton")
    autoBtn.Size = UDim2.new(0, 95, 0, 20)
    autoBtn.Position = UDim2.new(1, -107, 0, 36)
    autoBtn.BackgroundColor3 = CONFIG.AUTO_EXEC_ON_JOIN and COL.green or COL.mute
    autoBtn.Text = ""
    autoBtn.AutoButtonColor = false
    autoBtn.Parent = banner
    Instance.new("UICorner", autoBtn).CornerRadius = UDim.new(0, 6)

    local autoBtnLbl = Instance.new("TextLabel")
    autoBtnLbl.Size = UDim2.new(1, 0, 1, 0)
    autoBtnLbl.BackgroundTransparency = 1
    autoBtnLbl.Text = "Auto-Exec: " .. (CONFIG.AUTO_EXEC_ON_JOIN and "ON" or "OFF")
    autoBtnLbl.TextColor3 = COL.text
    autoBtnLbl.TextSize = 9
    autoBtnLbl.Font = Enum.Font.GothamBold
    autoBtnLbl.Parent = autoBtn

    autoBtn.MouseButton1Click:Connect(function()
        CONFIG.AUTO_EXEC_ON_JOIN = not CONFIG.AUTO_EXEC_ON_JOIN
        updateBanner()
        Window:Notify({
            Title = "Auto-Exec",
            Text = CONFIG.AUTO_EXEC_ON_JOIN and "Enabled (queues script on teleport)" or "Disabled (prevents kick after teleport)",
            Type = "Info",
        })
    end)

    local bStatus = Instance.new("TextLabel")
    bStatus.Size = UDim2.new(0, 200, 0, 16)
    bStatus.Position = UDim2.new(1, -212, 0, 6)
    bStatus.BackgroundTransparency = 1
    bStatus.Text = detectedScript and ("Detected: " .. detectedScript.scriptName) or "Detected: None"
    bStatus.TextColor3 = detectedScript and COL.green or COL.warn
    bStatus.TextSize = 10
    bStatus.Font = Enum.Font.GothamBold
    bStatus.TextXAlignment = Enum.TextXAlignment.Right
    bStatus.Parent = banner

    local bReason = Instance.new("TextLabel")
    bReason.Size = UDim2.new(0, 200, 0, 16)
    bReason.Position = UDim2.new(1, -212, 0, 21)
    bReason.BackgroundTransparency = 1
    bReason.Text = detectedScript and ("Match: " .. tostring(detectedReason) .. " | READY") or "No script matched"
    bReason.TextColor3 = detectedScript and COL.dim or COL.mute
    bReason.TextSize = 9
    bReason.Font = Enum.Font.Gotham
    bReason.TextXAlignment = Enum.TextXAlignment.Right
    bReason.Parent = banner

    bannerRefs = {
        banner = banner,
        name = bName,
        status = bStatus,
        reason = bReason,
        autoBtn = autoBtn,
        autoBtnLbl = autoBtnLbl,
    }
end

local function buildCardsIntoScroller(scroller)
    for _, ch in ipairs(scroller:GetChildren()) do
        if not ch:IsA("UIListLayout") and not ch:IsA("UIPadding") and not ch:IsA("UIGridStyleLayout") then
            ch:Destroy()
        end
    end
    local layout = scroller:FindFirstChildWhichIsA("UIListLayout")
    if not layout then
        layout = Instance.new("UIListLayout")
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout.Parent = scroller
    end
    layout.Padding = UDim.new(0, 0)
    scroller.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scroller.CanvasSize = UDim2.new(0, 0, 0, 0)
    scroller.ScrollBarThickness = 3
    scroller.ScrollBarImageColor3 = COL.accent

    buildBanner(scroller)

    local order = 0
    for idx, script in ipairs(SCRIPTS) do
        order = order + 1
        local inGame = scriptMatchesGame(script)
        if detectedScript == script then inGame = true end

        local wrapper = Instance.new("Frame")
        wrapper.Name = "ScriptCard_" .. idx
        wrapper.Size = UDim2.new(1, 0, 0, 110)
        wrapper.BackgroundTransparency = 1
        wrapper.LayoutOrder = order
        wrapper.Parent = scroller

        local card = Instance.new("Frame")
        card.Size = UDim2.new(1, -8, 0, 96)
        card.Position = UDim2.new(0, 4, 0, 0)
        card.BackgroundColor3 = COL.card
        card.BorderSizePixel = 0
        card.ClipsDescendants = true
        card.Parent = wrapper
        Instance.new("UICorner", card).CornerRadius = UDim.new(0, 12)

        local cardStroke = Instance.new("UIStroke")
        cardStroke.Color = COL.border
        cardStroke.Thickness = 1
        cardStroke.Transparency = 0.25
        cardStroke.Parent = card

        local iconBox = Instance.new("Frame")
        iconBox.Size = UDim2.new(0, 68, 0, 68)
        iconBox.Position = UDim2.new(0, 12, 0.5, -34)
        iconBox.BackgroundColor3 = Color3.fromRGB(15, 17, 22)
        iconBox.BorderSizePixel = 0
        iconBox.Parent = card
        Instance.new("UICorner", iconBox).CornerRadius = UDim.new(0, 10)

        local iconStroke = Instance.new("UIStroke")
        iconStroke.Color = COL.border
        iconStroke.Thickness = 1
        iconStroke.Transparency = 0.3
        iconStroke.Parent = iconBox

        local initialLbl = Instance.new("TextLabel")
        initialLbl.Size = UDim2.new(1, 0, 1, 0)
        initialLbl.BackgroundTransparency = 1
        initialLbl.Text = string.sub(script.gameName, 1, 1)
        initialLbl.TextColor3 = COL.mute
        initialLbl.TextSize = 24
        initialLbl.Font = Enum.Font.GothamBold
        initialLbl.Parent = iconBox

        local thumb = Instance.new("ImageLabel")
        thumb.Size = UDim2.new(1, 0, 1, 0)
        thumb.BackgroundTransparency = 1
        thumb.ScaleType = Enum.ScaleType.Crop
        thumb.Parent = iconBox
        applyGameIcon(thumb, script.placeId)

        local pillRow = Instance.new("Frame")
        pillRow.Size = UDim2.new(0, 0, 0, 18)
        pillRow.Position = UDim2.new(0, 92, 0, 10)
        pillRow.AutomaticSize = Enum.AutomaticSize.X
        pillRow.BackgroundTransparency = 1
        pillRow.Parent = card

        local pillLayout = Instance.new("UIListLayout")
        pillLayout.FillDirection = Enum.FillDirection.Horizontal
        pillLayout.Padding = UDim.new(0, 6)
        pillLayout.SortOrder = Enum.SortOrder.LayoutOrder
        pillLayout.VerticalAlignment = Enum.VerticalAlignment.Center
        pillLayout.Parent = pillRow

        local pill = Instance.new("Frame")
        pill.LayoutOrder = 1
        pill.Size = UDim2.new(0, 0, 0, 18)
        pill.AutomaticSize = Enum.AutomaticSize.X
        pill.BackgroundColor3 = COL.pillBg
        pill.BorderSizePixel = 0
        pill.Parent = pillRow
        Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

        local pillTxt = Instance.new("TextLabel")
        pillTxt.Size = UDim2.new(0, 0, 1, 0)
        pillTxt.Position = UDim2.new(0, 8, 0, 0)
        pillTxt.AutomaticSize = Enum.AutomaticSize.X
        pillTxt.BackgroundTransparency = 1
        pillTxt.Text = string.upper(script.scriptName)
        pillTxt.TextColor3 = COL.accent
        pillTxt.TextSize = 9
        pillTxt.Font = Enum.Font.GothamBold
        pillTxt.Parent = pill

        local statusPill = Instance.new("Frame")
        statusPill.LayoutOrder = 2
        statusPill.Size = UDim2.new(0, 0, 0, 18)
        statusPill.AutomaticSize = Enum.AutomaticSize.X
        statusPill.BackgroundColor3 = inGame and Color3.fromRGB(22, 60, 40) or Color3.fromRGB(28, 45, 74)
        statusPill.BorderSizePixel = 0
        statusPill.Parent = pillRow
        Instance.new("UICorner", statusPill).CornerRadius = UDim.new(1, 0)

        local statusDot = Instance.new("Frame")
        statusDot.Size = UDim2.new(0, 6, 0, 6)
        statusDot.Position = UDim2.new(0, 7, 0.5, -3)
        statusDot.BackgroundColor3 = inGame and COL.green or COL.accent
        statusDot.BorderSizePixel = 0
        statusDot.Parent = statusPill
        Instance.new("UICorner", statusDot).CornerRadius = UDim.new(1, 0)

        local statusTxt = Instance.new("TextLabel")
        statusTxt.Size = UDim2.new(0, 0, 1, 0)
        statusTxt.Position = UDim2.new(0, 18, 0, 0)
        statusTxt.AutomaticSize = Enum.AutomaticSize.X
        statusTxt.BackgroundTransparency = 1
        statusTxt.Text = inGame and "READY" or "JOIN TO USE"
        statusTxt.TextColor3 = inGame and COL.green or COL.accent
        statusTxt.TextSize = 9
        statusTxt.Font = Enum.Font.GothamBold
        statusTxt.Parent = statusPill

        local titleLbl = Instance.new("TextLabel")
        titleLbl.Size = UDim2.new(1, -190, 0, 20)
        titleLbl.Position = UDim2.new(0, 92, 0, 32)
        titleLbl.BackgroundTransparency = 1
        titleLbl.Text = script.gameName
        titleLbl.TextColor3 = COL.text
        titleLbl.TextSize = 14
        titleLbl.Font = Enum.Font.GothamBold
        titleLbl.TextXAlignment = Enum.TextXAlignment.Left
        titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
        titleLbl.Parent = card

        local descLbl = Instance.new("TextLabel")
        descLbl.Size = UDim2.new(1, -190, 0, 24)
        descLbl.Position = UDim2.new(0, 92, 0, 52)
        descLbl.BackgroundTransparency = 1
        descLbl.Text = script.desc
        descLbl.TextColor3 = COL.dim
        descLbl.TextSize = 10
        descLbl.Font = Enum.Font.Gotham
        descLbl.TextXAlignment = Enum.TextXAlignment.Left
        descLbl.TextYAlignment = Enum.TextYAlignment.Top
        descLbl.TextWrapped = true
        descLbl.TextTruncate = Enum.TextTruncate.AtEnd
        descLbl.Parent = card

        local metaLbl = Instance.new("TextLabel")
        metaLbl.Size = UDim2.new(1, -190, 0, 14)
        metaLbl.Position = UDim2.new(0, 92, 0, 76)
        metaLbl.BackgroundTransparency = 1
        metaLbl.Text = "PlaceId: " .. tostring(script.placeId) .. "  |  " .. (script.category or "Other")
        metaLbl.TextColor3 = COL.mute
        metaLbl.TextSize = 9
        metaLbl.Font = Enum.Font.Code
        metaLbl.TextXAlignment = Enum.TextXAlignment.Left
        metaLbl.Parent = card

        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 84, 0, 34)
        btn.Position = UDim2.new(1, -96, 0.5, -17)
        btn.BackgroundColor3 = inGame and COL.green or COL.accent
        btn.Text = ""
        btn.AutoButtonColor = false
        btn.Parent = card
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

        local btnStroke = Instance.new("UIStroke")
        btnStroke.Color = inGame and COL.greenHover or COL.accentHover
        btnStroke.Thickness = 1
        btnStroke.Transparency = 0.4
        btnStroke.Parent = btn

        local btnIconHolder = Instance.new("Frame")
        btnIconHolder.Size = UDim2.new(0, 12, 0, 12)
        btnIconHolder.Position = UDim2.new(0, 8, 0.5, -6)
        btnIconHolder.BackgroundTransparency = 1
        btnIconHolder.Parent = btn
        buildChevronIcon(btnIconHolder, COL.text, 12)

        local btnLbl = Instance.new("TextLabel")
        btnLbl.Size = UDim2.new(1, -26, 1, 0)
        btnLbl.Position = UDim2.new(0, 22, 0, 0)
        btnLbl.BackgroundTransparency = 1
        btnLbl.Text = inGame and "EXECUTE" or "JOIN"
        btnLbl.TextColor3 = COL.text
        btnLbl.TextSize = 10
        btnLbl.Font = Enum.Font.GothamBold
        btnLbl.TextXAlignment = Enum.TextXAlignment.Center
        btnLbl.Parent = btn

        btn.MouseEnter:Connect(function()
            TweenService:Create(btn, TI.fast, {
                BackgroundColor3 = inGame and COL.greenHover or COL.accentHover,
            }):Play()
        end)
        btn.MouseLeave:Connect(function()
            TweenService:Create(btn, TI.fast, {
                BackgroundColor3 = inGame and COL.green or COL.accent,
            }):Play()
        end)
        card.MouseEnter:Connect(function()
            TweenService:Create(card, TI.fast, { BackgroundColor3 = COL.cardHover }):Play()
            TweenService:Create(cardStroke, TI.fast, { Transparency = 0.05 }):Play()
        end)
        card.MouseLeave:Connect(function()
            TweenService:Create(card, TI.fast, { BackgroundColor3 = COL.card }):Play()
            TweenService:Create(cardStroke, TI.fast, { Transparency = 0.25 }):Play()
        end)

        local itemRef = {
            wrapper = wrapper,
            script = script,
            statusPill = statusPill,
            statusTxt = statusTxt,
            statusDot = statusDot,
            btn = btn,
            btnLbl = btnLbl,
            btnStroke = btnStroke,
            metaLbl = metaLbl,
            busy = false,
            inGame = inGame,
        }

        local function resetBtn(txt)
            itemRef.busy = false
            itemRef.btnLbl.Text = txt or (itemRef.inGame and "EXECUTE" or "JOIN")
            itemRef.btn.BackgroundColor3 = itemRef.inGame and COL.green or COL.accent
            itemRef.btnStroke.Color = itemRef.inGame and COL.greenHover or COL.accentHover
        end
        local function showMeta(txt, col)
            metaLbl.Text = txt
            metaLbl.TextColor3 = col or COL.mute
            task.delay(6, function()
                if metaLbl and metaLbl.Parent then
                    metaLbl.Text = "PlaceId: " .. tostring(script.placeId) .. "  |  " .. (script.category or "Other")
                    metaLbl.TextColor3 = COL.mute
                end
            end)
        end

        btn.MouseButton1Click:Connect(function()
            if itemRef.busy then return end

            local currentInGame, currentReason = scriptMatchesGame(script)
            if currentInGame then
                detectedScript = script
                detectedReason = currentReason
                itemRef.inGame = true
                updateAllCards()
            end

            if itemRef.inGame then
                itemRef.busy = true
                itemRef.btnLbl.Text = "LOADING..."
                executeScript(script, function(err)
                    Window:Notify({ Title = "Script Error", Text = script.scriptName .. ": " .. tostring(err), Type = "Warning" })
                    resetBtn("EXECUTE")
                end, function()
                    itemRef.btnLbl.Text = "RUNNING..."
                end)
            else
                itemRef.busy = true
                itemRef.btnLbl.Text = "JOINING..."
                Window:Notify({ Title = "Joining", Text = script.gameName, Type = "Info" })
                attemptJoin(script,
                    function(errMsg)
                        Window:Notify({ Title = "Join Failed", Text = errMsg, Type = "Warning" })
                        showMeta("ERROR: " .. errMsg, COL.err)
                        resetBtn("JOIN")
                    end,
                    function(method)
                        itemRef.btnLbl.Text = "TRIED: " .. method
                        showMeta("Teleport sent via " .. method .. " - waiting...", COL.warn)
                    end,
                    function(logMsg)
                        showMeta(logMsg, COL.dim)
                    end
                )
            end
        end)

        if idx < #SCRIPTS then
            local dividerWrap = Instance.new("Frame")
            dividerWrap.Size = UDim2.new(1, 0, 0, 12)
            dividerWrap.Position = UDim2.new(0, 0, 0, 97)
            dividerWrap.BackgroundTransparency = 1
            dividerWrap.Parent = wrapper

            local line = Instance.new("Frame")
            line.Size = UDim2.new(1, -32, 0, 1)
            line.Position = UDim2.new(0, 16, 0.5, 0)
            line.BackgroundColor3 = COL.divider
            line.BorderSizePixel = 0
            line.BackgroundTransparency = 0.2
            line.Parent = dividerWrap
        else
            wrapper.Size = UDim2.new(1, 0, 0, 98)
        end

        table.insert(cardWrappers, itemRef)
    end
    updateAllCards()
end

task.spawn(function()
    local container, sg, isFallback = findPageContainer()
    local scroller = prepareScroller(container, isFallback)
    if scroller then
        buildCardsIntoScroller(scroller)
    else
        for _, script in ipairs(SCRIPTS) do
            local inGame = scriptMatchesGame(script)
            anchorBox:CreateButton({
                Name = script.scriptName .. " - " .. script.gameName,
                Desc = script.desc .. (inGame and " | READY" or " | JOIN"),
                Callback = function()
                    if inGame then
                        executeScript(script, function(err)
                            Window:Notify({ Title = "Script Error", Text = script.scriptName .. ": " .. tostring(err), Type = "Warning" })
                        end)
                    else
                        attemptJoin(script,
                            function(err) Window:Notify({ Title = "Join Failed", Text = err, Type = "Warning" }) end,
                            function(m) Window:Notify({ Title = "Join", Text = "Tried: " .. m, Type = "Info" }) end,
                            nil)
                    end
                end,
            })
        end
    end

    task.spawn(function()
        while launcherScreenGui and launcherScreenGui.Parent do
            local curS, curR = detectCurrentScript()
            if curS and (curS ~= detectedScript or curR ~= detectedReason) then
                detectedScript, detectedReason = curS, curR
                pcall(updateAllCards)
            end
            task.wait(1)
        end
    end)
end)

_G.ApexLauncher_Cleanup = function()
    if Window and Window.Destroy then pcall(function() Window:Destroy() end) end
    if launcherScreenGui and launcherScreenGui.Parent then
        pcall(function() launcherScreenGui:Destroy() end)
    end
    launcherScreenGui = nil
    _G.ApexLauncher_Cleanup = nil
end

print("[APEX LAUNCHER v10.2] Loaded")