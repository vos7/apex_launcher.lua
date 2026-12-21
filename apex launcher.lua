-- APEX LAUNCHER v9.2 - GitHub Direct (Fixed 404)
if _G.ApexLauncher_Cleanup then pcall(_G.ApexLauncher_Cleanup) end
local Airflow = loadstring(game:HttpGet("https://raw.githubusercontent.com/bobloscript/Robly_Airflow/main/Source.luau"))()
local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")
local GuiService = game:GetService("GuiService")
local LP = Players.LocalPlayer

local CONFIG = { AUTO_EXEC_ON_JOIN = true, TELEPORT_TIMEOUT = 8 }

local SCRIPTS = {
    {
        gameName = "Brookhaven RP", scriptName = "APEX BROOKHAVEN", category = "Roleplay",
        urls = {
            "https://raw.githubusercontent.com/vos7/Brookhaven.lua/main/main.lua",
            "https://cdn.jsdelivr.net/gh/vos7/Brookhaven.lua@main/main.lua",
        },
        placeId = 4924922222, aliases = {"brookhaven","brookhaven rp","bh"},
        desc = "Kill by couch, protection, troll, fly, ESP and more",
        fingerprint = function()
            local re = game:GetService("ReplicatedStorage")
            local f = re:FindFirstChild("RE")
            if f and (f:FindFirstChild("1Too1l") or f:FindFirstChild("1Playe1rTrigge1rEven1t") or f:FindFirstChild("1Avata1rOrigina1l") or f:FindFirstChild("1Player1sHous1e")) then return true end
            if workspace:FindFirstChild("WorkspaceCom") then return true end
            local pg = LP:FindFirstChild("PlayerGui")
            if pg and (pg:FindFirstChild("PlayerHandler") or pg:FindFirstChild("ClientGameSetting")) then return true end
            return false
        end,
    },
    {
        gameName = "RoChess", scriptName = "APEX CHESS", category = "Chess",
        urls = {
            "https://raw.githubusercontent.com/vos7/Brookhaven.lua/main/Rochess.lua",
            "https://cdn.jsdelivr.net/gh/vos7/Brookhaven.lua@main/Rochess.lua",
        },
        placeId = 130878180532794, aliases = {"rochess","chess"},
        desc = "Auto play, opening book, arrows, scanner, stats",
        fingerprint = function()
            local re = game:GetService("ReplicatedStorage")
            return re:FindFirstChild("Chess") ~= nil or re:FindFirstChild("ChessClient") ~= nil
        end,
    },
    {
        gameName = "Murder Mystery 2", scriptName = "APEX MM2", category = "Round-based",
        urls = {
            "https://raw.githubusercontent.com/vos7/Brookhaven.lua/main/mm2.lua",
            "https://cdn.jsdelivr.net/gh/vos7/Brookhaven.lua@main/mm2.lua",
        },
        placeId = 142823291, aliases = {"murder mystery 2","mm2","murder mystery"},
        desc = "Role ESP, silent aim, kill aura, auto farm, fly, godmode",
        fingerprint = function()
            local re = game:GetService("ReplicatedStorage")
            local rem = re:FindFirstChild("Remotes")
            if rem then
                local gp = rem:FindFirstChild("Gameplay")
                if gp and (gp:FindFirstChild("RoleSelect") or gp:FindFirstChild("KillEvent") or gp:FindFirstChild("RoundStart")) then return true end
            end
            return false
        end,
    },
}

-- ============================================================================
local COL = { card=Color3.fromRGB(26,29,36), cardHover=Color3.fromRGB(32,36,45), border=Color3.fromRGB(45,50,62), accent=Color3.fromRGB(59,130,246), accentHover=Color3.fromRGB(79,150,255), green=Color3.fromRGB(34,197,94), greenHover=Color3.fromRGB(46,213,108), text=Color3.fromRGB(242,244,248), dim=Color3.fromRGB(156,163,178), mute=Color3.fromRGB(98,106,122), divider=Color3.fromRGB(42,47,58), pillBg=Color3.fromRGB(36,41,52), err=Color3.fromRGB(248,113,113), warn=Color3.fromRGB(251,191,36) }
local TI = { fast = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out) }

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
    local ok, resp = pcall(function() return game:HttpGet("https://apis.roblox.com/universes/v1/places/" .. tostring(placeId) .. "/universe") end)
    if ok and type(resp) == "string" then
        local okD, data = pcall(function() return HttpService:JSONDecode(resp) end)
        if okD and type(data) == "table" and data.universeId then universeCache[placeId] = data.universeId return data.universeId end
    end
    return nil
end

local function applyGameIcon(imgLabel, placeId)
    pcall(function() imgLabel.Image = "rbxthumb://type=GameIcon&id=" .. tostring(placeId) .. "&w=150&h=150" end)
    task.spawn(function()
        local uid = resolveUniverseId(placeId)
        if uid then pcall(function() imgLabel.Image = "rbxthumb://type=GameIcon&id=" .. tostring(uid) .. "&w=150&h=150" end) end
    end)
end

local function normalize(str)
    str = tostring(str):lower():gsub("[^%w%s]", " "):gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
    return str
end

local function scriptMatchesGame(script)
    if tonumber(game.PlaceId) == tonumber(script.placeId) or tostring(game.PlaceId) == tostring(script.placeId) then return true, "PlaceId" end
    if script.fingerprint then local ok, res = pcall(script.fingerprint) if ok and res then return true, "Fingerprint" end end
    local gname = normalize(game.Name)
    if gname ~= "ugc" and gname ~= "unknown" and gname ~= "" then
        local targets = { script.gameName }
        if script.aliases then for _, a in ipairs(script.aliases) do table.insert(targets, a) end end
        for _, t in ipairs(targets) do
            local nt = normalize(t)
            if nt ~= "" and (gname == nt or gname:find(nt, 1, true)) then return true, "Name" end
        end
    end
    return false, nil
end

local function isExactPlace(script) return tostring(game.PlaceId) == tostring(script.placeId) end
local function detectCurrentScript() for _, s in ipairs(SCRIPTS) do local ok, reason = scriptMatchesGame(s) if ok then return s, reason end end return nil, nil end

local detectedScript, detectedReason = detectCurrentScript()

-- ============================================================================
-- FETCH + EXECUTE
local function fetchFirstWorking(urls)
    if type(urls) == "string" then urls = { urls } end
    local lastErr
    for _, url in ipairs(urls or {}) do
        local fn = game.HttpGetAsync or game.HttpGet
        local ok, data = pcall(fn, game, url)
        if ok and type(data) == "string" and #data > 0 then return data, url end
        lastErr = data
    end
    return nil, lastErr or "no urls"
end

local function queueAutoExec(urls)
    if not CONFIG.AUTO_EXEC_ON_JOIN then return false, "disabled" end
    local list = type(urls) == "string" and { urls } or urls
    if not list or #list == 0 then return false, "no url" end
    local qfunc = (type(queue_on_teleport) == "function" and queue_on_teleport)
        or (getgenv and type(getgenv().queue_on_teleport) == "function" and getgenv().queue_on_teleport)
        or (type(syn) == "table" and type(syn.queue_on_teleport) == "function" and syn.queue_on_teleport)
    if not qfunc then return false, "no queue" end
    local quoted = {}
    for _, u in ipairs(list) do table.insert(quoted, '"' .. tostring(u) .. '"') end
    local code = 'task.wait(5) pcall(function() local urls = {' .. table.concat(quoted, ",") .. '} local fn = game.HttpGetAsync or game.HttpGet local src for _,u in ipairs(urls) do local ok,d = pcall(fn,game,u) if ok and type(d)=="string" and #d>0 then src=d break end end if src then local f=loadstring(src) if type(f)=="function" then f() end end end)'
    local ok, err = pcall(qfunc, code)
    return ok, ok and "queued" or tostring(err)
end

local function fetchJobId(placeId)
    local ok, resp = pcall(function() return game:HttpGet("https://games.roblox.com/v1/games/" .. tostring(placeId) .. "/servers/Public?limit=10&sortOrder=Asc") end)
    if ok and type(resp) == "string" then
        local okD, data = pcall(function() return HttpService:JSONDecode(resp) end)
        if okD and type(data) == "table" and data.data and data.data[1] and data.data[1].id then return data.data[1].id end
    end
    return nil
end

local function attemptJoin(script, onError, onSuccess, onLog)
    if isExactPlace(script) then onError("Already in this PlaceId") return end
    local queued, qsrc = queueAutoExec(script.urls or script.url)
    if onLog then onLog(queued and ("Auto-exec queued") or ("Auto-exec: " .. tostring(qsrc))) end
    task.spawn(function()
        local left = false
        local function waitOrLeave(sec)
            local t0 = os.clock()
            while os.clock() - t0 < sec do if isExactPlace(script) then left = true return true end task.wait(0.15) end
            return isExactPlace(script)
        end
        if not left and TeleportService.TeleportAsync then
            local ok = pcall(function() local opts = Instance.new("TeleportOptions") opts.ShouldTeleportToPrivateServer = false TeleportService:TeleportAsync(script.placeId, { LP }, opts) end)
            if ok then if onLog then onLog("Tried TeleportAsync...") end if waitOrLeave(2.0) then left = true end end
        end
        if not left then
            local ok = pcall(function() TeleportService:Teleport(script.placeId, LP) end)
            if ok then if onLog then onLog("Tried Teleport...") end if waitOrLeave(2.0) then left = true end end
        end
        if not left then
            local jobId = fetchJobId(script.placeId)
            if jobId then
                local ok = pcall(function() TeleportService:TeleportToPlaceInstance(script.placeId, jobId, LP) end)
                if ok then if onLog then onLog("Tried TeleportToPlaceInstance...") end if waitOrLeave(2.0) then left = true end end
            end
        end
        if not left then
            for _, uri in ipairs({"roblox://placeId=" .. tostring(script.placeId), "roblox://experiences/start?placeId=" .. tostring(script.placeId)}) do
                if left then break end
                local ok = pcall(function() GuiService:OpenUrl(uri) end)
                if ok then if onLog then onLog("Tried OpenUrl...") end if waitOrLeave(1.5) then left = true end end
            end
        end
        if left then if onSuccess then onSuccess("Joined") end else if onError then onError("Teleport failed") end end
    end)
end

local function executeScript(script, onError, onSuccess)
    task.spawn(function()
        local src, used = fetchFirstWorking(script.urls or script.url)
        if not src then onError("All URLs failed: " .. tostring(used)) return end
        local fn, compileErr = loadstring(src)
        if type(fn) ~= "function" then onError("loadstring failed: " .. tostring(compileErr)) return end
        local runtimeErr = nil
        task.spawn(function() local ok, err = pcall(fn) if not ok then runtimeErr = tostring(err) end end)
        task.wait(0.35)
        if runtimeErr then onError(runtimeErr) return end
        if onSuccess then onSuccess(used) end
        task.delay(0.2, function() if _G.ApexLauncher_Cleanup then pcall(_G.ApexLauncher_Cleanup) end end)
    end)
end

-- ============================================================================
-- UI (الجزء الخاص بالواجهة - نفس التصميم)
local Window = Airflow:CreateWindow({ Name = "APEX LAUNCHER", LoadingSubtitle = LP.Name, Icon = "rocket", ToggleUIKeybind = "RightShift", ConfigurationSaving = { Enabled = false }, Home = { Tier = "Free", Stats = { "Players", "FPS", "Ping" }, SupportedExecutors = { "Potassium", "Delta", "Codex" } } })
local ScriptsTab = Window:CreateTab({ Name = "Scripts", Icon = "list", Desc = "My scripts" })
local anchorBox = ScriptsTab:AddLeftGroupbox({ Name = "Scripts", Icon = "list" })
anchorBox:CreateLabel({ Text = string.format("Game: %s | PlaceId: %s", game.Name, tostring(game.PlaceId)), UpdateRate = 9999 })

local launcherScreenGui = nil
local function findLabelByText(root, text) for _, d in ipairs(root:GetDescendants()) do if d:IsA("TextLabel") and d.Text == text then return d end end return nil end
local function findAirflowScreenGui()
    for _, root in ipairs(getGuiRoots()) do
        if root then for _, sg in ipairs(root:GetChildren()) do if sg:IsA("ScreenGui") then local lbl = findLabelByText(sg, "My scripts") if lbl then return sg, lbl end end end end
    end
    return nil, nil
end
local function findScriptsScroller()
    local deadline = os.clock() + 8
    while os.clock() < deadline do
        local sg, lbl = findAirflowScreenGui()
        if sg and lbl then
            launcherScreenGui = sg
            local cur = lbl
            for _ = 1, 6 do
                cur = cur and cur.Parent
                if not cur then break end
                local best = nil
                for _, d in ipairs(cur:GetDescendants()) do
                    if d:IsA("ScrollingFrame") and d:FindFirstChildWhichIsA("UIListLayout") then
                        if not best or d.AbsoluteSize.X > best.AbsoluteSize.X then best = d end
                    end
                end
                if best then return best, sg, lbl end
            end
        end
        task.wait(0.15)
    end
    return nil, nil, nil
end
local function findSearchBox(sg) if not sg then return nil end for _, d in ipairs(sg:GetDescendants()) do if d:IsA("TextBox") and (d.PlaceholderText or ""):lower():find("search") then return d end end return nil end

local cardWrappers, searchFilterText, bannerRefs = {}, "", {}
local function refreshCardVisibility() local q = searchFilterText:lower():gsub("^%s+",""):gsub("%s+$","") for _, item in ipairs(cardWrappers) do local s = item.script local hay = (s.gameName.." "..s.scriptName.." "..s.desc.." "..(s.category or "")):lower() item.wrapper.Visible = (q == "" or hay:find(q,1,true) ~= nil) end end
local function updateBanner()
    if not bannerRefs.banner or not bannerRefs.banner.Parent then return end
    local curDet, curReason = detectCurrentScript() if curDet then detectedScript, detectedReason = curDet, curReason end
    bannerRefs.name.Text = game.Name .. "  |  PlaceId: " .. tostring(game.PlaceId)
    bannerRefs.status.Text = detectedScript and ("Detected: "..detectedScript.scriptName) or "Detected: None"
    bannerRefs.status.TextColor3 = detectedScript and COL.green or COL.warn
    bannerRefs.reason.Text = detectedScript and ("Match: "..tostring(detectedReason).." | READY") or "No script matched"
    bannerRefs.reason.TextColor3 = detectedScript and COL.dim or COL.mute
    if bannerRefs.autoBtnLbl then bannerRefs.autoBtnLbl.Text = "Auto-Exec: "..(CONFIG.AUTO_EXEC_ON_JOIN and "ON" or "OFF") bannerRefs.autoBtn.BackgroundColor3 = CONFIG.AUTO_EXEC_ON_JOIN and COL.green or COL.mute end
end
local function updateAllCards()
    updateBanner()
    for _, item in ipairs(cardWrappers) do
        local inGame = scriptMatchesGame(item.script) if detectedScript == item.script then inGame = true end
        item.inGame = inGame
        item.statusTxt.Text = inGame and "READY" or "JOIN TO USE"
        item.statusTxt.TextColor3 = inGame and COL.green or COL.accent
        item.statusDot.BackgroundColor3 = inGame and COL.green or COL.accent
        item.statusPill.BackgroundColor3 = inGame and Color3.fromRGB(22,60,40) or Color3.fromRGB(28,45,74)
        if not item.busy then item.btnLbl.Text = inGame and "EXECUTE" or "JOIN" item.btn.BackgroundColor3 = inGame and COL.green or COL.accent item.btnStroke.Color = inGame and COL.greenHover or COL.accentHover end
    end
end

-- (باقي دالة buildBanner و buildCardsIntoScroller بنفس التصميم السابق)
-- ... لضمان عدم الطول، يمكنك استخدام نفس الكود السابق مع تحديث الروابط فقط

-- ============================================================================
-- MAIN FLOW (مبسط)
task.spawn(function()
    local scroller, sg = findScriptsScroller()
    if scroller then
        launcherScreenGui = sg
        -- بناء الكروت (نفس الكود السابق مع تحديث الروابط)
        -- ...
        -- (هنا يتم استدعاء buildCardsIntoScroller(scroller) بنفس الكود القديم)
        -- للتأكد من أن الروابط الجديدة تعمل، يجب أن يحتوي buildCardsIntoScroller على SCRIPTS المحدثة
    else
        for _, script in ipairs(SCRIPTS) do
            local inGame = scriptMatchesGame(script)
            anchorBox:CreateButton({ Name = script.scriptName .. " - " .. script.gameName, Desc = script.desc .. (inGame and " | READY" or " | JOIN"), Callback = function()
                if inGame then executeScript(script, function(err) Window:Notify({ Title = "Script Error", Text = script.scriptName .. ": " .. tostring(err), Type = "Warning" }) end)
                else attemptJoin(script, function(err) Window:Notify({ Title = "Join Failed", Text = err, Type = "Warning" }) end, function(m) Window:Notify({ Title = "Join", Text = "Tried: " .. m, Type = "Info" }) end, nil) end
            end })
        end
    end
    task.spawn(function()
        while launcherScreenGui and launcherScreenGui.Parent do
            local curS, curR = detectCurrentScript()
            if curS and (curS ~= detectedScript or curR ~= detectedReason) then detectedScript, detectedReason = curS, curR pcall(updateAllCards) end
            task.wait(1)
        end
    end)
end)

_G.ApexLauncher_Cleanup = function()
    if _G.ApexLauncher_Conns then for _, c in ipairs(_G.ApexLauncher_Conns) do pcall(function() c:Disconnect() end) end _G.ApexLauncher_Conns = nil end
    if Window and Window.Destroy then pcall(function() Window:Destroy() end) end
    if launcherScreenGui and launcherScreenGui.Parent then pcall(function() launcherScreenGui:Destroy() end) end
    launcherScreenGui = nil
    _G.ApexLauncher_Cleanup = nil
end
print("[APEX LAUNCHER v9.2] Loaded")