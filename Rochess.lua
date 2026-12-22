if _G.ApexChessCleanup then pcall(_G.ApexChessCleanup) end

local Airflow = loadstring(game:HttpGet("https://raw.githubusercontent.com/bobloscript/Robly_Airflow/main/Source.luau"))()

local Players = game:GetService("Players")
local VirtualInputManager = game:GetService("VirtualInputManager")
local UserInputService = game:GetService("UserInputService")
local SoundService = game:GetService("SoundService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local LocalPlayer = Players.LocalPlayer
local IS_MOBILE = UserInputService.TouchEnabled and not UserInputService.MouseEnabled

local App, gameEngine, gameBot
local modulesReady = false

local function deepFind(root, names)
    if not root then return nil end
    for _, n in ipairs(names) do
        local d = root:FindFirstChild(n, true)
        if d and d:IsA("ModuleScript") then return d end
    end
    return nil
end

local function tryLoadModules()
    if modulesReady then return true end
    if not App then
        local cc = ReplicatedStorage:FindFirstChild("ChessClient")
        local am = cc and (cc:FindFirstChild("App") or deepFind(cc, {"App"}))
        if not am then am = deepFind(ReplicatedStorage, {"App"}) end
        if am then
            local ok, mod = pcall(require, am)
            if ok and type(mod) == "table" then App = mod end
        end
    end
    local chess = ReplicatedStorage:FindFirstChild("Chess")
    if chess then
        if not gameEngine then
            local em = chess:FindFirstChild("Engine") or deepFind(chess, {"Engine", "ChessEngine"})
            if em then
                local ok, e = pcall(require, em)
                if ok and type(e) == "table" then gameEngine = e end
            end
        end
        if not gameBot then
            local bm = chess:FindFirstChild("Bot") or deepFind(chess, {"Bot", "ChessBot"})
            if bm then
                local ok, b = pcall(require, bm)
                if ok and type(b) == "table" then gameBot = b end
            end
        end
    end
    if App and gameEngine and gameBot then
        modulesReady = true
        return true
    end
    return false
end

tryLoadModules()
task.spawn(function()
    local deadline = os.clock() + 60
    while not modulesReady and os.clock() < deadline do
        task.wait(1)
        tryLoadModules()
    end
end)

local PROMO_TYPE = { q = 5, r = 4, b = 3, n = 2 }
local FILE_MAP = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6, g = 7, h = 8 }

local function fallbackAlgToIndex64(alg)
    if type(alg) ~= "string" or #alg < 2 then return nil end
    local f = FILE_MAP[string.sub(alg, 1, 1)]
    local r = tonumber(string.sub(alg, 2, 2))
    if not f or not r then return nil end
    return (r - 1) * 8 + (f - 1)
end

local function algToIdx(alg)
    if gameEngine and type(gameEngine.algToIndex64) == "function" then
        local ok, idx = pcall(gameEngine.algToIndex64, alg)
        if ok and type(idx) == "number" then return idx end
    end
    return fallbackAlgToIndex64(alg)
end

local OPENING_BOOK = {
    ["rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQ w"] = { "e2e4", "d2d4", "g1f3", "c2c4" },
    ["rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQ w"] = { "d2d4", "b1c3", "f1c4" },
    ["rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQ b"] = { "e7e5", "c7c5", "e7e6", "c7c6" },
    ["rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQ w"] = { "g1f3", "b1c3", "f1c4", "d2d4" },
    ["rnbqkbnr/pppp1ppp/8/4p3/4P3/5N2/PPPP1PPP/RNBQ b"] = { "b8c6", "g8f6", "d7d6" },
    ["r1bqkbnr/pppp1ppp/2n5/4p3/4P3/5N2/PPPP1PPP/RNBQ w"] = { "f1b5", "f1c4", "d2d4", "b1c3" },
    ["r1bqkbnr/pppp1ppp/2n5/4p3/2B1P3/5N2/PPPP1PPP/RNBQ b"] = { "g8f6", "f8c5", "d7d6" },
    ["rnbqkbnr/pppp1ppp/8/4p3/2B1P3/8/PPPP1PPP/RNBQ b"] = { "g8f6", "b8c6", "f8c5" },
    ["rnbqkbnr/pp1ppppp/8/2p5/4P3/8/PPPP1PPP/RNBQ w"] = { "g1f3", "b1c3", "d2d4", "c2c3" },
    ["rnbqkbnr/pp1ppppp/8/2p5/4P3/5N2/PPPP1PPP/RNBQ b"] = { "d7d6", "b8c6", "e7e6", "g8f6" },
    ["rnbqkbnr/pp1ppppp/8/2p5/4P3/2N5/PPPP1PPP/R1BQKBNR b"] = { "b8c6", "g8f6", "d7d6" },
    ["rnbqkbnr/pppp1ppp/4p3/8/4P3/8/PPPP1PPP/RNBQ w"] = { "d2d4", "b1c3", "f1d3", "g1f3" },
    ["rnbqkbnr/pppp1ppp/4p3/8/3PP3/8/PPP2PPP/RNBQ b"] = { "d7d5", "c7c5", "g8f6" },
    ["rnbqkbnr/pp1p1ppp/4p3/2p5/3PP3/8/PPP2PPP/RNBQ w"] = { "g1f3", "c2c3", "d4d5" },
    ["rnbqkbnr/pppppppp/8/8/3P4/8/PPP1PPPP/RNBQ b"] = { "g8f6", "d7d5", "e7e6" },
    ["rnbqkbnr/ppp1pppp/8/3p4/3P4/8/PPP1PPPP/RNBQ w"] = { "c2c4", "g1f3", "c1f4" },
    ["rnbqkbnr/ppp1pppp/8/3p4/2PP4/8/PP2PPPP/RNBQ b"] = { "e7e6", "c7c6", "d5c4" },
    ["rnbqkbnr/ppp1pppp/8/8/2pP4/8/PP2PPPP/RNBQ w"] = { "e2e3", "g1f3", "e2e4" },
    ["rnbqkbnr/pppppppp/8/8/2P5/8/PP1PPPPP/RNBQ b"] = { "g8f6", "e7e5", "c7c5" },
    ["rnbqkbnr/pp1ppppp/8/2p5/2P5/8/PP1PPPPP/RNBQ w"] = { "g1f3", "b1c3", "g2g3", "d2d4" },
    ["rnbqkbnr/pppppppp/8/8/8/5N2/PPPPPPPP/RNBQ b"] = { "g8f6", "d7d5", "c7c5" },
    ["rnbqkbnr/ppp1pppp/8/3p4/8/5N2/PPPPPPPP/RNBQ w"] = { "d2d4", "g2g3", "e2e3", "c2c4" },
    ["rnbqkbnr/pppp1ppp/8/4p3/2P5/8/PP1PPPPP/RNBQ w"] = { "g1f3", "b1c3", "d2d4" },
    ["rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w"] = { "e2e4", "d2d4", "g1f3", "c2c4" },
}

local function bookKey(fen)
    if type(fen) ~= "string" then return nil end
    local board = string.match(fen, "^([^%s]+)%s+([wb])")
    if not board then return nil end
    local side = string.match(fen, "^[^%s]+%s+([wb])")
    if not side then return nil end
    return board .. " " .. side
end

local function findBookMove(fen)
    local key = bookKey(fen)
    if not key then return nil end
    for prefix, moves in pairs(OPENING_BOOK) do
        if string.sub(key, 1, #prefix) == prefix then return moves end
    end
    return nil
end

local Config = {
    AutoPlay = false, Depth = 14, MoveDelay = 1.2,
    ThinkTime = 3.5, MultiPV = 4,
    BookInstant = true,
    AutoRematch = false, AutoStart = false, AutoPlayAgain = false,
    AutoMatchLoop = false, ForceBotMode = true, LoopDelay = 4,
    SmartDelay = true, StopAfterLosses = 0, LossCount = 0,
    AutoResign = false, AutoResignThreshold = -12, AutoResignDuration = 6,
    ResignMinMoves = 12,
    RandomDelay = false, SoundOnTurn = false,
    OpeningBook = true, ShowBestArrow = false, ShowSecondArrow = false,
    AntiAFK = true, DebugRematch = true,
    AntiRepetition = true, EndgameBoost = true,
}

local Bot = {
    running = true, lastAttempt = 0, lastInfo = "idle", lastMove = "-",
    awaitingPly = nil, awaitingSince = 0,
    gameOverFlag = false, gameOverTime = 0, lastResult = nil,
    lastRematchAttempt = 0, lastAutoStartAt = 0, lastTurnNotified = nil,
    resignTimerStart = nil, controller = nil,
    best = nil, secondBest = nil, evalScore = 0, evalDepth = 0, evalPV = "",
    gamePhase = "opening", lastFailFen = nil, lastFailTime = 0,
    moveAttempts = {}, lastSendFen = nil, lastSendAt = 0, bookMoveUsed = false,
    sessionRef = nil, sessionStartTime = 0, currentGameMoves = 0,
    moveHistory = {}, gameHistory = {}, positionCounts = {},
    stats = { wins = 0, losses = 0, draws = 0, totalGames = 0, totalMoves = 0, streak = 0, bestStreak = 0 },
    boardCache = nil, boardCacheAt = 0, idleConn = nil,
    lastQueueAttempt = 0, lastSearchCancel = 0, botFarm = false,
}

local ArrowColors = { best = Color3.fromRGB(50, 205, 50), second = Color3.fromRGB(30, 144, 255) }

local Scanner = {
    fireLogs = {}, maxLogs = 200, hookInstalled = false,
    oldNamecall = nil, hookError = nil, totalFires = 0, paused = false,
}

local STATS_FILE = "apex_chess_stats.json"
local CONFIG_FILE = "apex_chess_config.json"

local function saveStats()
    if type(writefile) ~= "function" then return end
    pcall(function() writefile(STATS_FILE, HttpService:JSONEncode(Bot.stats)) end)
end

local function loadStats()
    if type(isfile) ~= "function" or type(readfile) ~= "function" then return end
    if not isfile(STATS_FILE) then return end
    local content = readfile(STATS_FILE)
    if type(content) ~= "string" then return end
    local ok, data = pcall(function() return HttpService:JSONDecode(content) end)
    if not ok or type(data) ~= "table" then return end
    for k, v in pairs(data) do
        if Bot.stats[k] ~= nil and type(v) == type(Bot.stats[k]) then Bot.stats[k] = v end
    end
end

local function saveConfigFile()
    if type(writefile) ~= "function" then return false end
    return pcall(function()
        writefile(CONFIG_FILE, HttpService:JSONEncode({
            AutoPlay = Config.AutoPlay, Depth = Config.Depth, MoveDelay = Config.MoveDelay,
            ThinkTime = Config.ThinkTime, MultiPV = Config.MultiPV, BookInstant = Config.BookInstant,
            AutoRematch = Config.AutoRematch, AutoStart = Config.AutoStart,
            AutoPlayAgain = Config.AutoPlayAgain, AutoMatchLoop = Config.AutoMatchLoop,
            ForceBotMode = Config.ForceBotMode, LoopDelay = Config.LoopDelay,
            SmartDelay = Config.SmartDelay, StopAfterLosses = Config.StopAfterLosses,
            AutoResign = Config.AutoResign, AutoResignThreshold = Config.AutoResignThreshold,
            AutoResignDuration = Config.AutoResignDuration, ResignMinMoves = Config.ResignMinMoves,
            RandomDelay = Config.RandomDelay, SoundOnTurn = Config.SoundOnTurn,
            OpeningBook = Config.OpeningBook, ShowBestArrow = Config.ShowBestArrow,
            ShowSecondArrow = Config.ShowSecondArrow, AntiAFK = Config.AntiAFK,
            DebugRematch = Config.DebugRematch, AntiRepetition = Config.AntiRepetition,
            EndgameBoost = Config.EndgameBoost,
        }))
    end)
end

local function loadConfigFile()
    if type(isfile) ~= "function" or type(readfile) ~= "function" then return end
    if not isfile(CONFIG_FILE) then return end
    local content = readfile(CONFIG_FILE)
    if type(content) ~= "string" then return end
    local ok, data = pcall(function() return HttpService:JSONDecode(content) end)
    if not ok or type(data) ~= "table" then return end
    for k, v in pairs(data) do
        if Config[k] ~= nil and type(v) == type(Config[k]) then Config[k] = v end
    end
    Config.Depth = math.clamp(math.floor(Config.Depth), 1, 20)
    Config.ThinkTime = math.clamp(Config.ThinkTime, 0.5, 10)
    Config.MultiPV = math.clamp(math.floor(Config.MultiPV), 1, 10)
    Config.LoopDelay = math.clamp(Config.LoopDelay, 1, 30)
    Config.ResignMinMoves = math.clamp(math.floor(Config.ResignMinMoves), 0, 50)
    Config.StopAfterLosses = math.clamp(math.floor(Config.StopAfterLosses), 0, 20)
end

local function suppressCursor()
    if not IS_MOBILE then return end
    pcall(function()
        UserInputService.MouseIconEnabled = false
        UserInputService.MouseBehavior = Enum.MouseBehavior.Default
    end)
end

local function restoreCursor()
    if not IS_MOBILE then return end
    pcall(function() UserInputService.MouseIconEnabled = true end)
end

local function wrapOnBoardMove()
    if not App or type(App.onBoardMove) ~= "function" then return end
    if App.onBoardMove.__apexWrapped then return end
    local original = App.onBoardMove
    App.onBoardMove = function(...)
        suppressCursor()
        local ok, result = pcall(original, ...)
        task.wait(0.15)
        restoreCursor()
        if not ok then error(result) end
        return result
    end
    App.onBoardMove.__apexWrapped = true
end

local BOARD_CACHE_TTL = 2
local function getBoard(force)
    if not force and Bot.boardCache then
        local valid = false
        pcall(function() valid = type(Bot.boardCache.setArrow) == "function" end)
        if valid and (os.clock() - Bot.boardCacheAt) < BOARD_CACHE_TTL then
            return Bot.boardCache
        end
    end
    if App and type(App.board) == "table" and type(App.board.setArrow) == "function" then
        Bot.boardCache = App.board
        Bot.boardCacheAt = os.clock()
        return App.board
    end
    if Bot.controller and type(Bot.controller.board) == "table" and type(Bot.controller.board.setArrow) == "function" then
        Bot.boardCache = Bot.controller.board
        Bot.boardCacheAt = os.clock()
        return Bot.controller.board
    end
    if type(getgc) == "function" then
        local ok, objs = pcall(getgc)
        if ok and type(objs) == "table" then
            for _, o in pairs(objs) do
                if type(o) == "table" and type(o.board) == "table" and type(o.board.setArrow) == "function" then
                    Bot.controller = o
                    Bot.boardCache = o.board
                    Bot.boardCacheAt = os.clock()
                    return o.board
                end
            end
        end
    end
    return nil
end

local function drawArrow(name, uci, color)
    local board = getBoard()
    if not board then return false end
    if type(uci) ~= "string" or #uci < 4 then return false end
    local fromIdx = algToIdx(string.sub(uci, 1, 2))
    local toIdx = algToIdx(string.sub(uci, 3, 4))
    if type(fromIdx) ~= "number" or type(toIdx) ~= "number" then return false end
    pcall(function()
        board:setTint(name, fromIdx, color, 0.35)
        board:setArrow(name, fromIdx, toIdx, color, 0.6)
    end)
    return true
end

local function clearArrow(name)
    local board = getBoard()
    if not board then return end
    pcall(function()
        board:setTint(name, nil)
        board:setArrow(name, nil)
    end)
end

local function clearAllArrows()
    clearArrow("best_arrow")
    clearArrow("second_best_arrow")
end

local function recordMoveFail(fen)
    if not fen then return end
    Bot.moveAttempts[fen] = (Bot.moveAttempts[fen] or 0) + 1
    local count = 0
    for _ in pairs(Bot.moveAttempts) do count = count + 1 end
    if count > 25 then Bot.moveAttempts = {} end
end

local function clearMoveFail(fen)
    if not fen then return end
    Bot.moveAttempts[fen] = nil
end

local function analyzeWithGameEngine(fen, depth, cancelledFn)
    if not (gameEngine and gameBot) then return nil, "modules missing" end
    if type(gameBot.buildEngine) ~= "function" then return nil, "buildEngine missing" end
    if type(gameBot.Search) ~= "table" or type(gameBot.Search.new) ~= "function" then
        return nil, "Search missing"
    end
    local okPos, position = pcall(function() return gameBot.buildEngine(fen, {}) end)
    if not okPos or type(position) ~= "table"
        or type(position.legalMoves) ~= "function"
        or type(position.moveToUci) ~= "function" then
        return nil, "buildEngine failed"
    end
    local okSearch, search = pcall(function() return gameBot.Search.new(position) end)
    if not okSearch or type(search) ~= "table"
        or type(search.rootScores) ~= "function" then
        return nil, "Search.new failed"
    end

    local pieces = 0
    for _ in string.gmatch(fen, "[pnbrqkPNBRQK]") do pieces = pieces + 1 end
    local useDepth = math.clamp(math.floor(depth), 1, 20)
    local useTime = Config.ThinkTime
    local useMulti = Config.MultiPV
    if Config.EndgameBoost and pieces <= 10 then
        useDepth = math.clamp(useDepth + 2, 1, 20)
        useTime = useTime + 1.0
        useMulti = math.max(2, useMulti - 1)
    elseif pieces <= 16 then
        useTime = useTime + 0.4
    end

    local sClock = App and App.session and App.session.clock
    if type(sClock) == "number" and sClock > 0 and sClock < 25000 then
        useTime = math.min(useTime, math.max(0.3, sClock / 35000))
    end

    local deadline = os.clock() + useTime
    search.deadline = deadline
    search.soft = deadline
    search.slice = 0.004
    search.sliceStart = os.clock()
    search.cancelled = cancelledFn or function() return false end
    search.multiPV = useMulti

    local scores, completedDepth = nil, 0
    for d = 1, useDepth do
        if cancelledFn and cancelledFn() then break end
        if os.clock() >= deadline then break end
        local okS, s = pcall(function() return search:rootScores(d) end)
        if not okS or type(s) ~= "table" or #s == 0 then break end
        scores = s
        completedDepth = d
        if search.stop then break end
    end

    if not scores or #scores == 0 then return nil, "no scores" end

    table.sort(scores, function(a, b)
        local sa = tonumber(a.score) or 0
        local sb = tonumber(b.score) or 0
        if sa == sb then return (a.move or 0) < (b.move or 0) end
        return sa > sb
    end)

    local moves = {}
    for i = 1, #scores do
        if #moves >= useMulti then break end
        local uci = position:moveToUci(scores[i].move)
        if type(uci) == "string" and uci ~= "" then
            table.insert(moves, {
                uci = uci,
                score = tonumber(scores[i].score) or 0,
                depth = completedDepth,
            })
        end
    end

    if #moves == 0 then return nil, "no valid moves" end

    local pvStr = ""
    if type(scores[1].pv) == "table" then
        local parts = {}
        for i, m in ipairs(scores[1].pv) do
            if i > 10 then break end
            local u = position:moveToUci(m)
            if u then table.insert(parts, u) end
        end
        pvStr = table.concat(parts, " ")
    end

    return moves, nil, { score = moves[1].score, depth = completedDepth, pv = pvStr, pieces = pieces }
end

local function sendMoveWithGameEngine(uci)
    if not App or type(App.onBoardMove) ~= "function" then return false end
    if type(uci) ~= "string" or #uci < 4 then return false end
    local fromIdx = algToIdx(string.sub(uci, 1, 2))
    local toIdx = algToIdx(string.sub(uci, 3, 4))
    local promoType = PROMO_TYPE[string.sub(uci, 5, 5)]
    if type(fromIdx) ~= "number" or type(toIdx) ~= "number" then return false end
    local ok, res = pcall(function()
        return App.onBoardMove(fromIdx, toIdx, promoType, false)
    end)
    if not ok then return false end
    if res == false then return false end
    return true
end

local function isButtonVisible(btn)
    if not btn or not btn.Visible then return false end
    local cur = btn.Parent
    while cur and cur ~= game do
        if cur:IsA("GuiObject") and not cur.Visible then return false end
        if cur:IsA("LayerCollector") and not cur.Enabled then return false end
        cur = cur.Parent
    end
    return true
end

local function clickGuiButton(btn)
    if not isButtonVisible(btn) then return false end
    if type(firesignal) == "function" then
        for _, evtName in ipairs({"Activated", "MouseButton1Down", "MouseButton1Click"}) do
            local evt = btn[evtName]
            if evt then
                local ok = pcall(firesignal, evt)
                if ok then return true end
            end
        end
    end
    if type(getconnections) == "function" then
        for _, evtName in ipairs({"Activated", "MouseButton1Down", "MouseButton1Click"}) do
            local evt = btn[evtName]
            if evt then
                local ok, conns = pcall(function() return getconnections(evt) end)
                if ok and type(conns) == "table" and #conns > 0 then
                    for _, c in pairs(conns) do
                        if c and c.Fire then
                            pcall(function() c:Fire() end)
                            return true
                        end
                    end
                end
            end
        end
    end
    pcall(function()
        local pos = btn.AbsolutePosition + btn.AbsoluteSize / 2
        if IS_MOBILE then
            VirtualInputManager:SendTouchEvent(1, Enum.UserInputState.Begin, pos.X, pos.Y)
            task.wait(0.05)
            VirtualInputManager:SendTouchEvent(1, Enum.UserInputState.End, pos.X, pos.Y)
        else
            VirtualInputManager:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 1)
            task.wait(0.05)
            VirtualInputManager:SendMouseButtonEvent(pos.X, pos.Y, 0, false, game, 1)
        end
    end)
    return true
end

local function findButtonByPath(pg, path)
    local cur = pg
    for _, name in ipairs(path) do
        cur = cur and cur:FindFirstChild(name)
    end
    if cur and cur:IsA("GuiButton") then return cur end
    return nil
end

local function tryClickRematch()
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if not pg then return false end
    local paths = {
        {"ChessUI", "Root", "Side", "Panel", "Body", "review", "ScrollingFrame", "Summary", "NewGame", "Face"},
        {"ChessUI", "Root", "Side", "Panel", "Body", "review", "ScrollingFrame", "Summary", "NewGame"},
        {"ChessUI", "Root", "Side", "Panel", "Body", "Game", "Actions", "Button", "Face"},
        {"ChessUI", "Root", "Side", "Panel", "Body", "Game", "Actions", "Button"},
    }
    for _, path in ipairs(paths) do
        local btn = findButtonByPath(pg, path)
        if btn and isButtonVisible(btn) then
            if clickGuiButton(btn) then return true end
        end
    end
    for _, d in ipairs(pg:GetDescendants()) do
        if d:IsA("GuiButton") and isButtonVisible(d) then
            local txt = ""
            pcall(function() txt = (d.Text or ""):lower() end)
            if txt:find("new game") or txt:find("rematch") or txt:find("play again") then
                if clickGuiButton(d) then return true end
            end
        end
    end
    return false
end

local function tryClickPlay()
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if not pg then return false end
    local btn = findButtonByPath(pg, {"ChessUI", "Root", "Nav", "Dock", "play"})
    if btn and isButtonVisible(btn) then
        clickGuiButton(btn)
        return true
    end
    for _, d in ipairs(pg:GetDescendants()) do
        if d:IsA("GuiButton") and isButtonVisible(d) then
            local txt = ""
            pcall(function() txt = (d.Text or ""):lower() end)
            if txt == "play" or txt == "new game" or txt:find("play") then
                if clickGuiButton(d) then return true end
            end
        end
    end
    return false
end

local function tryClickBot2200()
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if not pg then return false end
    for _, d in ipairs(pg:GetDescendants()) do
        if d:IsA("GuiButton") and isButtonVisible(d) then
            local txt = ""
            local nm = ""
            pcall(function()
                txt = (d.Text or ""):lower()
                nm = (d.Name or ""):lower()
            end)
            if txt:find("2200") or nm:find("2200") or txt:find("bot") or txt:find("computer") or txt:find("practice") or nm:find("bot") then
                if clickGuiButton(d) then return true end
            end
        end
    end
    return false
end

local function tryCancelSearch()
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if not pg then return false end
    if App and type(App.cancelSearch) == "function" then
        pcall(function() App.cancelSearch() end)
        return true
    end
    for _, d in ipairs(pg:GetDescendants()) do
        if d:IsA("GuiButton") and isButtonVisible(d) then
            local txt = ""
            local nm = ""
            pcall(function()
                txt = (d.Text or ""):lower()
                nm = (d.Name or ""):lower()
            end)
            if txt:find("cancel") or txt:find("stop") or nm == "cancel" or nm == "x" or nm == "close" then
                if clickGuiButton(d) then return true end
            end
        end
    end
    return false
end

local function tryClickResign()
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if not pg then return false end
    for _, d in ipairs(pg:GetDescendants()) do
        if d:IsA("GuiButton") and isButtonVisible(d) then
            local txt = ""
            pcall(function() txt = (d.Text or ""):lower() end)
            if txt:find("resign") or txt:find("surrender") or txt:find("forfeit") then
                clickGuiButton(d)
                return true
            end
        end
    end
    return false
end

local function isSearchingState()
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if not pg then return false end
    local ui = pg:FindFirstChild("ChessUI")
    if not ui then return false end
    for _, d in ipairs(ui:GetDescendants()) do
        if d:IsA("TextLabel") and d.Visible then
            local txt = ""
            pcall(function() txt = (d.Text or ""):lower() end)
            if txt:find("searching") or txt:find("waiting for") then return true end
        end
    end
    return false
end

local function determineResult(s)
    if not s or not s.over then return "unknown" end
    local mySide = s.myColor == 1 and "w" or "b"
    if s.winner ~= nil then
        local w = s.winner
        if w == 1 or w == "w" or w == "white" then
            return mySide == "w" and "win" or "loss"
        elseif w == -1 or w == "b" or w == "black" then
            return mySide == "b" and "win" or "loss"
        elseif w == 0 or w == "d" or w == "draw" then
            return "draw"
        end
    end
    if s.result then
        local r = tostring(s.result):lower()
        if r:find("white") or r:find("1%-0") then
            return mySide == "w" and "win" or "loss"
        elseif r:find("black") or r:find("0%-1") then
            return mySide == "b" and "win" or "loss"
        elseif r:find("draw") or r:find("stalemate") or r:find("repetition") then
            return "draw"
        end
    end
    return "unknown"
end

local function recordResult(result)
    if result == "win" then
        Bot.stats.wins = Bot.stats.wins + 1
        Bot.stats.streak = Bot.stats.streak + 1
        if Bot.stats.streak > Bot.stats.bestStreak then Bot.stats.bestStreak = Bot.stats.streak end
        Config.LossCount = 0
    elseif result == "loss" then
        Bot.stats.losses = Bot.stats.losses + 1
        Bot.stats.streak = 0
        Config.LossCount = Config.LossCount + 1
    elseif result == "draw" then
        Bot.stats.draws = Bot.stats.draws + 1
        Bot.stats.streak = 0
    end
    if result == "win" or result == "loss" or result == "draw" then
        Bot.stats.totalGames = Bot.stats.totalGames + 1
        table.insert(Bot.gameHistory, {
            id = Bot.stats.totalGames,
            result = result,
            moves = Bot.currentGameMoves,
        })
        if #Bot.gameHistory > 50 then table.remove(Bot.gameHistory, 1) end
        saveStats()
    end
end

local function playTurnSound()
    if not Config.SoundOnTurn then return end
    pcall(function()
        local snd = Instance.new("Sound")
        snd.SoundId = "rbxassetid://9114461370"
        snd.Volume = 0.5
        snd.Parent = SoundService
        snd:Play()
        task.delay(2, function() if snd then snd:Destroy() end end)
    end)
end

local function scannerArgToStr(a)
    local t = typeof(a)
    if t == "Vector3" then return string.format("V3(%.0f,%.0f,%.0f)", a.X, a.Y, a.Z)
    elseif t == "CFrame" then
        local p = a.Position
        return string.format("CF(%.0f,%.0f,%.0f)", p.X, p.Y, p.Z)
    elseif t == "Instance" then
        local n = "?"
        pcall(function() n = a:GetFullName() end)
        return "I<" .. n .. ">"
    elseif t == "string" then
        if #a > 40 then return '"' .. a:sub(1, 40) .. '..."' end
        return '"' .. a .. '"'
    elseif t == "number" or t == "boolean" then return tostring(a)
    end
    return tostring(a)
end

local function scannerRecordFire(fullName, method, args)
    if Scanner.paused then return end
    local argStrs = {}
    for i = 1, #args do argStrs[i] = scannerArgToStr(args[i]) end
    local argDisplay = #argStrs > 0 and table.concat(argStrs, ", ") or ""
    local shortName = fullName:gsub("^ReplicatedStorage%.", "RS."):gsub("^Workspace%.", "W.")
    if #shortName > 45 then shortName = shortName:sub(1, 45) .. "..." end
    table.insert(Scanner.fireLogs, string.format("%s (%s) -> %s", shortName, method, argDisplay))
    Scanner.totalFires = Scanner.totalFires + 1
    if #Scanner.fireLogs > Scanner.maxLogs then table.remove(Scanner.fireLogs, 1) end
end

local function installScannerHook()
    if Scanner.hookInstalled then return true end
    if type(hookmetamethod) ~= "function" or type(newcclosure) ~= "function" or type(getnamecallmethod) ~= "function" then
        Scanner.hookError = "hook APIs missing"
        return false
    end
    local ok, fn = pcall(function()
        return newcclosure(function(self, ...)
            local m = getnamecallmethod()
            if m == "FireServer" or m == "InvokeServer" then
                local fullName = "?"
                pcall(function() fullName = self:GetFullName() end)
                pcall(scannerRecordFire, fullName, m, {...})
            end
            return Scanner.oldNamecall(self, ...)
        end)
    end)
    if not ok or not fn then Scanner.hookError = "wrap failed" return false end
    local ok2, orig = pcall(hookmetamethod, game, "__namecall", fn)
    if not ok2 or not orig then Scanner.hookError = "hookmetamethod nil" return false end
    Scanner.oldNamecall = orig
    Scanner.hookInstalled = true
    return true
end

local function removeScannerHook()
    if Scanner.hookInstalled and Scanner.oldNamecall and type(hookmetamethod) == "function" then
        pcall(function() hookmetamethod(game, "__namecall", Scanner.oldNamecall) end)
    end
    Scanner.hookInstalled = false
    Scanner.oldNamecall = nil
end

local function installAntiAFK()
    if Bot.idleConn then return end
    Bot.idleConn = LocalPlayer.Idled:Connect(function()
        if not Config.AntiAFK then return end
        pcall(function()
            local vu = game:GetService("VirtualUser")
            vu:CaptureController()
            vu:ClickButton2(Vector2.new())
        end)
    end)
end

local function removeAntiAFK()
    if Bot.idleConn then
        pcall(function() Bot.idleConn:Disconnect() end)
        Bot.idleConn = nil
    end
end

local function getSmartDelay(s)
    local base = Config.MoveDelay
    if not Config.SmartDelay then return base end
    local clock = s and s.clock
    if type(clock) == "number" and clock > 0 and clock < 15000 then
        return math.max(0.08, base * 0.25)
    end
    local ucis = s and s.ucis and #s.ucis or 0
    if ucis < 6 then
        return math.max(0.15, base * 0.45)
    end
    return base
end

loadStats()
loadConfigFile()

local Window = Airflow:CreateWindow({
    Name = "APEX CHESS",
    LoadingSubtitle = "RoChess v10 Legendary",
    Icon = "crown",
    ToggleUIKeybind = "RightShift",
    ConfigurationSaving = { Enabled = false },
    Home = { Tier = "Free", Stats = { "Players", "FPS", "Ping" }, SupportedExecutors = { "Potassium", "Delta" } },
})

local PlayTab = Window:CreateTab({ Name = "Play", Icon = "play", Desc = "Auto play and actions" })
local EngineTab = Window:CreateTab({ Name = "Engine", Icon = "brain", Desc = "Search and analysis" })
local BotFarmTab = Window:CreateTab({ Name = "2200 Farm", Icon = "trophy", Desc = "Beat 2200 ELO bot loop" })
local StatsTab = Window:CreateTab({ Name = "Stats", Icon = "bar-chart", Desc = "Session stats" })
local ScannerTab = Window:CreateTab({ Name = "Scanner", Icon = "search", Desc = "Remote spy" })
local ConfigTab = Window:CreateTab({ Name = "Config", Icon = "save", Desc = "Save and load" })

local AutoBox = PlayTab:AddLeftGroupbox({ Name = "Auto Play", Icon = "cpu" })
local ActionsBox = PlayTab:AddRightGroupbox({ Name = "Actions", Icon = "zap" })

local function trySetToggle(t, v)
    if t and type(t.Set) == "function" then pcall(function() t:Set(v) end) end
end

local AutoPlayAgainToggle = AutoBox:CreateToggle({
    Name = "AUTO PLAY AGAIN",
    Desc = "One toggle: Auto Play + Auto Rematch + Auto Start",
    Flag = "ChessAutoPlayAgain",
    CurrentValue = Config.AutoPlayAgain,
    Callback = function(on)
        Config.AutoPlayAgain = on
        if on then
            Config.AutoPlay = true
            Config.AutoRematch = true
            Config.AutoStart = true
            trySetToggle(_G.ApexChess_AutoPlayToggle, true)
            trySetToggle(_G.ApexChess_AutoRematchToggle, true)
            trySetToggle(_G.ApexChess_AutoStartToggle, true)
            Bot.lastAttempt = 0
            Bot.lastFailFen = nil
            Bot.best = nil
            if IS_MOBILE then pcall(function() UserInputService.MouseIconEnabled = false end) end
            Window:Notify({ Title = "Auto Play Again", Text = "All enabled", Type = "Success" })
        end
    end,
})

AutoBox:CreateToggle({
    Name = "Auto Match Loop",
    Desc = "Queue next game automatically",
    Flag = "ChessAutoMatchLoop",
    CurrentValue = Config.AutoMatchLoop,
    Callback = function(on)
        Config.AutoMatchLoop = on
        if on then
            Config.AutoPlayAgain = true
            Config.AutoPlay = true
            Config.AutoRematch = true
            Config.AutoStart = true
            trySetToggle(AutoPlayAgainToggle, true)
            trySetToggle(_G.ApexChess_AutoPlayToggle, true)
            trySetToggle(_G.ApexChess_AutoRematchToggle, true)
            trySetToggle(_G.ApexChess_AutoStartToggle, true)
            Window:Notify({ Title = "Auto Match Loop", Text = "Enabled", Type = "Success" })
        end
    end,
})

local AutoPlayToggle = AutoBox:CreateToggle({
    Name = "Auto Play",
    Desc = "Bot plays your moves",
    Flag = "ChessAuto",
    CurrentValue = Config.AutoPlay,
    Callback = function(on)
        Config.AutoPlay = on
        Bot.lastAttempt = 0
        Bot.lastFailFen = nil
        Bot.best = nil
        if on and IS_MOBILE then
            pcall(function() UserInputService.MouseIconEnabled = false end)
        elseif not on and IS_MOBILE then
            pcall(function() UserInputService.MouseIconEnabled = true end)
        end
    end,
})
_G.ApexChess_AutoPlayToggle = AutoPlayToggle

local AutoRematchToggle = AutoBox:CreateToggle({
    Name = "Auto Rematch",
    Desc = "Click New Game after game ends",
    Flag = "ChessRematch",
    CurrentValue = Config.AutoRematch,
    Callback = function(on) Config.AutoRematch = on end,
})
_G.ApexChess_AutoRematchToggle = AutoRematchToggle

local AutoStartToggle = AutoBox:CreateToggle({
    Name = "Auto Start",
    Desc = "Click Play in lobby",
    Flag = "ChessStart",
    CurrentValue = Config.AutoStart,
    Callback = function(on) Config.AutoStart = on end,
})
_G.ApexChess_AutoStartToggle = AutoStartToggle

AutoBox:CreateToggle({
    Name = "Auto Resign",
    Desc = "Resign when hopeless",
    Flag = "ChessResign",
    CurrentValue = Config.AutoResign,
    Callback = function(on) Config.AutoResign = on end,
})
AutoBox:CreateSlider({
    Name = "Resign Threshold",
    Range = { -50, -2 },
    Increment = 1,
    Suffix = " pawns",
    CurrentValue = Config.AutoResignThreshold,
    Flag = "ChessResignThresh",
    Callback = function(v) Config.AutoResignThreshold = v end,
})
AutoBox:CreateSlider({
    Name = "Resign Duration",
    Range = { 2, 60 },
    Increment = 1,
    Suffix = " s",
    CurrentValue = Config.AutoResignDuration,
    Flag = "ChessResignDur",
    Callback = function(v) Config.AutoResignDuration = v end,
})
AutoBox:CreateSlider({
    Name = "Min Moves Before Resign",
    Range = { 0, 30 },
    Increment = 1,
    Suffix = " moves",
    CurrentValue = Config.ResignMinMoves,
    Flag = "ChessResignMin",
    Callback = function(v) Config.ResignMinMoves = v end,
})
AutoBox:CreateToggle({
    Name = "Opening Book",
    Desc = "Use opening moves at start",
    Flag = "ChessBook",
    CurrentValue = Config.OpeningBook,
    Callback = function(on) Config.OpeningBook = on end,
})
AutoBox:CreateToggle({
    Name = "Instant Book Move",
    Desc = "Play book move immediately",
    Flag = "ChessBookInstant",
    CurrentValue = Config.BookInstant,
    Callback = function(on) Config.BookInstant = on end,
})
AutoBox:CreateToggle({
    Name = "Anti-AFK",
    Desc = "Prevent idle kick",
    Flag = "ChessAntiAFK",
    CurrentValue = Config.AntiAFK,
    Callback = function(on)
        Config.AntiAFK = on
        if on then installAntiAFK() else removeAntiAFK() end
    end,
})
AutoBox:CreateToggle({
    Name = "Debug Rematch",
    Desc = "Print visible buttons on fail",
    Flag = "ChessDebugRematch",
    CurrentValue = Config.DebugRematch,
    Callback = function(on) Config.DebugRematch = on end,
})
AutoBox:CreateSlider({
    Name = "Loop Delay",
    Range = { 1, 20 },
    Increment = 1,
    Suffix = " s",
    CurrentValue = Config.LoopDelay,
    Flag = "ChessLoopDelay",
    Callback = function(v) Config.LoopDelay = v end,
})
AutoBox:CreateSlider({
    Name = "Stop After N Losses",
    Range = { 0, 10 },
    Increment = 1,
    Suffix = " losses",
    CurrentValue = Config.StopAfterLosses,
    Flag = "ChessStopLosses",
    Callback = function(v) Config.StopAfterLosses = v end,
})

ActionsBox:CreateButton({
    Name = "Hint",
    Desc = "Best move for current position",
    Callback = function()
        local s = App and App.session
        if not s or not s.engine then
            Window:Notify({ Title = "Hint", Text = "No live session", Type = "Warning" })
            return
        end
        local ok, fen = pcall(function() return s.engine:getFen() end)
        if not ok or not fen or fen == "" then
            Window:Notify({ Title = "Hint", Text = "No FEN", Type = "Warning" })
            return
        end
        task.spawn(function()
            local moves, err = analyzeWithGameEngine(fen, Config.Depth, nil)
            if moves and #moves > 0 then
                local best = moves[1]
                Window:Notify({
                    Title = "Hint",
                    Text = string.format("%s (%+.2f, d%d)", best.uci, (best.score or 0) / 100, best.depth or 0),
                    Type = "Success",
                })
                drawArrow("best_arrow", best.uci, ArrowColors.best)
            else
                Window:Notify({ Title = "Hint", Text = "Error: " .. tostring(err), Type = "Warning" })
            end
        end)
    end,
})
ActionsBox:CreateButton({
    Name = "Play Now",
    Desc = "Skip delay and play immediately",
    Callback = function()
        Bot.lastAttempt = 0
        Bot.lastFailFen = nil
        Bot.best = nil
    end,
})
ActionsBox:CreateButton({
    Name = "Force Retry Move",
    Desc = "Clear failed move attempts",
    Callback = function()
        Bot.moveAttempts = {}
        Bot.lastFailFen = nil
        Bot.lastFailTime = 0
        Bot.lastAttempt = 0
        Bot.best = nil
        Window:Notify({ Title = "Retry", Text = "Cleared", Type = "Info" })
    end,
})
ActionsBox:CreateButton({
    Name = "Rematch Now",
    Callback = function()
        if tryClickRematch() then
            Window:Notify({ Title = "Rematch", Text = "Clicked", Type = "Success" })
        else
            Window:Notify({ Title = "Rematch", Text = "Not found", Type = "Warning" })
        end
    end,
})
ActionsBox:CreateButton({
    Name = "Resign Now",
    Callback = function()
        if tryClickResign() then
            Window:Notify({ Title = "Resign", Text = "Clicked", Type = "Info" })
        else
            Window:Notify({ Title = "Resign", Text = "Not found", Type = "Warning" })
        end
    end,
})
ActionsBox:CreateButton({
    Name = "Copy FEN",
    Callback = function()
        local s = App and App.session
        if not s or not s.engine then
            Window:Notify({ Title = "FEN", Text = "No session", Type = "Warning" })
            return
        end
        local ok, fen = pcall(function() return s.engine:getFen() end)
        if ok and fen and fen ~= "" then
            pcall(function() setclipboard(fen) end)
            Window:Notify({ Title = "FEN", Text = fen:sub(1, 32) .. "...", Type = "Success" })
        else
            Window:Notify({ Title = "FEN", Text = "Failed", Type = "Warning" })
        end
    end,
})
ActionsBox:CreateButton({
    Name = "Clear Arrows",
    Callback = function()
        clearAllArrows()
        Window:Notify({ Title = "Arrows", Text = "Cleared", Type = "Info" })
    end,
})

local SearchBox = EngineTab:AddLeftGroupbox({ Name = "Search", Icon = "search" })
local ArrowsBox = EngineTab:AddRightGroupbox({ Name = "Arrows", Icon = "eye" })

SearchBox:CreateSlider({
    Name = "Depth",
    Desc = "Higher = stronger",
    Range = { 1, 18 },
    Increment = 1,
    Suffix = " ply",
    CurrentValue = Config.Depth,
    Flag = "ChessDepth",
    Callback = function(v) Config.Depth = v end,
})
SearchBox:CreateSlider({
    Name = "Think Time",
    Range = { 0.5, 10 },
    Increment = 0.5,
    Suffix = " s",
    CurrentValue = Config.ThinkTime,
    Flag = "ChessThinkTime",
    Callback = function(v) Config.ThinkTime = v end,
})
SearchBox:CreateSlider({
    Name = "MultiPV",
    Desc = "Lines to analyze",
    Range = { 1, 10 },
    Increment = 1,
    CurrentValue = Config.MultiPV,
    Flag = "ChessMultiPV",
    Callback = function(v) Config.MultiPV = v end,
})
SearchBox:CreateToggle({
    Name = "Endgame Boost",
    Desc = "Deep search under 10 pieces",
    Flag = "ChessEndgame",
    CurrentValue = Config.EndgameBoost,
    Callback = function(on) Config.EndgameBoost = on end,
})
SearchBox:CreateToggle({
    Name = "Anti Repetition",
    Desc = "Avoid loops when not winning",
    Flag = "ChessAntiRep",
    CurrentValue = Config.AntiRepetition,
    Callback = function(on) Config.AntiRepetition = on end,
})
SearchBox:CreateSlider({
    Name = "Move Delay",
    Range = { 0, 10 },
    Increment = 0.5,
    Suffix = " s",
    CurrentValue = Config.MoveDelay,
    Flag = "ChessDelay",
    Callback = function(v) Config.MoveDelay = v end,
})
SearchBox:CreateToggle({
    Name = "Smart Delay",
    Desc = "Faster in bullet/low time",
    Flag = "ChessSmartDelay",
    CurrentValue = Config.SmartDelay,
    Callback = function(on) Config.SmartDelay = on end,
})
SearchBox:CreateToggle({
    Name = "Random Delay",
    Flag = "ChessRandDelay",
    CurrentValue = Config.RandomDelay,
    Callback = function(on) Config.RandomDelay = on end,
})
SearchBox:CreateToggle({
    Name = "Sound on Turn",
    Flag = "ChessSound",
    CurrentValue = Config.SoundOnTurn,
    Callback = function(on) Config.SoundOnTurn = on end,
})

ArrowsBox:CreateToggle({
    Name = "Show Best Arrow",
    Flag = "ChessShowBest",
    CurrentValue = Config.ShowBestArrow,
    Callback = function(on)
        Config.ShowBestArrow = on
        if not on then clearArrow("best_arrow") end
    end,
})
ArrowsBox:CreateToggle({
    Name = "Show Second Arrow",
    Flag = "ChessShowSecond",
    CurrentValue = Config.ShowSecondArrow,
    Callback = function(on)
        Config.ShowSecondArrow = on
        if not on then clearArrow("second_best_arrow") end
    end,
})

EngineTab:CreateLabel({
    Text = "Info",
    UpdateRate = 1,
    Update = function()
        local eng = (gameEngine and gameBot) and "OK" or "loading"
        local ctrl = getBoard() and "OK" or "no"
        local s = App and App.session
        local sk = s and s.kind or "-"
        return string.format("%s | eng:%s board:%s sess:%s", Bot.lastInfo, eng, ctrl, sk)
    end,
})
EngineTab:CreateLabel({
    Text = "Mode",
    UpdateRate = 0.5,
    Update = function()
        return string.format("Loop:%s | PlayAgain:%s | AP:%s AR:%s AS:%s",
            Config.AutoMatchLoop and "Y" or "n",
            Config.AutoPlayAgain and "Y" or "n",
            Config.AutoPlay and "Y" or "n",
            Config.AutoRematch and "Y" or "n",
            Config.AutoStart and "Y" or "n")
    end,
})
EngineTab:CreateLabel({
    Text = "Eval",
    UpdateRate = 1,
    Update = function()
        return string.format("%+.2f | d%d | %s", (Bot.evalScore or 0) / 100, Bot.evalDepth or 0, Bot.gamePhase or "-")
    end,
})
EngineTab:CreateLabel({
    Text = "Moves",
    UpdateRate = 1,
    Update = function()
        local b = Bot.best and Bot.best.uci or "-"
        local sb = Bot.secondBest and Bot.secondBest.uci or "-"
        return "Best: " .. b .. " | 2nd: " .. sb
    end,
})

local FarmBox = BotFarmTab:AddLeftGroupbox({ Name = "2200 ELO Farm", Icon = "trophy" })
local FarmInfo = BotFarmTab:AddRightGroupbox({ Name = "Farm Info", Icon = "info" })

FarmBox:CreateButton({
    Name = "START 2200 BOT FARM",
    Desc = "Auto play, rematch, bot mode, beat 2200",
    Callback = function()
        Bot.botFarm = true
        Config.ForceBotMode = true
        Config.AutoPlay = true
        Config.AutoRematch = true
        Config.AutoStart = true
        Config.AutoPlayAgain = true
        Config.AutoMatchLoop = true
        Config.OpeningBook = true
        Config.BookInstant = true
        Config.Depth = 14
        Config.ThinkTime = 3.5
        Config.MultiPV = 4
        Config.EndgameBoost = true
        Config.AntiRepetition = true
        Config.LossCount = 0
        trySetToggle(AutoPlayAgainToggle, true)
        trySetToggle(AutoPlayToggle, true)
        trySetToggle(AutoRematchToggle, true)
        trySetToggle(AutoStartToggle, true)
        if IS_MOBILE then pcall(function() UserInputService.MouseIconEnabled = false end) end
        Window:Notify({ Title = "2200 Farm", Text = "Legendary mode ON", Type = "Success" })
    end,
})

FarmBox:CreateButton({
    Name = "STOP 2200 FARM",
    Callback = function()
        Bot.botFarm = false
        Config.AutoPlay = false
        Config.AutoMatchLoop = false
        Config.AutoPlayAgain = false
        Config.AutoStart = false
        Config.AutoRematch = false
        trySetToggle(AutoPlayAgainToggle, false)
        trySetToggle(AutoPlayToggle, false)
        trySetToggle(AutoRematchToggle, false)
        trySetToggle(AutoStartToggle, false)
        if IS_MOBILE then pcall(function() UserInputService.MouseIconEnabled = true end) end
        Window:Notify({ Title = "2200 Farm", Text = "Stopped", Type = "Info" })
    end,
})

FarmBox:CreateButton({
    Name = "Force 2200 Bot Button",
    Callback = function()
        if tryClickBot2200() then
            Window:Notify({ Title = "2200 Bot", Text = "Clicked Bot", Type = "Success" })
        else
            Window:Notify({ Title = "2200 Bot", Text = "Not found", Type = "Warning" })
        end
    end,
})

FarmBox:CreateButton({
    Name = "Cancel Search / Queue",
    Callback = function()
        if tryCancelSearch() then
            Window:Notify({ Title = "Search", Text = "Canceled", Type = "Info" })
        elseif App and type(App.newGame) == "function" then
            pcall(function() App.newGame() end)
            Window:Notify({ Title = "Search", Text = "New game", Type = "Info" })
        else
            Window:Notify({ Title = "Search", Text = "No cancel btn", Type = "Warning" })
        end
    end,
})

FarmBox:CreateButton({
    Name = "Reset Loss Counter",
    Callback = function()
        Config.LossCount = 0
        Window:Notify({ Title = "Farm", Text = "Loss count reset", Type = "Success" })
    end,
})

FarmInfo:CreateLabel({
    Text = "Farm Status",
    UpdateRate = 1,
    Update = function()
        return string.format("Farm:%s | Searching:%s | LossStreak:%d/%d",
            Bot.botFarm and "ON" or "off",
            isSearchingState() and "YES" or "no",
            Config.LossCount,
            Config.StopAfterLosses)
    end,
})
FarmInfo:CreateLabel({
    Text = "Bot Profile",
    UpdateRate = 1,
    Update = function()
        local s = App and App.session
        local kind = s and s.kind or "-"
        local clock = s and s.clock and math.floor(s.clock / 1000) .. "s" or "-"
        local turn = s and s:isMyTurn() and "ME" or "op"
        return string.format("kind:%s | clock:%s | turn:%s", kind, clock, turn)
    end,
})
FarmInfo:CreateLabel({
    Text = "Settings",
    UpdateRate = 1,
    Update = function()
        return string.format("d%d | t%.1fs | multi%d | book:%s",
            Config.Depth, Config.ThinkTime, Config.MultiPV, Config.OpeningBook and "Y" or "n")
    end,
})

local StatsBox = StatsTab:AddLeftGroupbox({ Name = "Session Stats", Icon = "trophy" })
local ManualBox = StatsTab:AddRightGroupbox({ Name = "Manual Override", Icon = "edit" })

local function addStat(parent, title, icon, updateFn)
    if type(parent.CreateParagraph) == "function" then
        local ok, r = pcall(function()
            return parent:CreateParagraph({
                Title = title,
                Content = "0",
                Icon = icon,
                UpdateRate = 1,
                Update = updateFn,
            })
        end)
        if ok and r then return r end
    end
    if type(parent.CreateLabel) == "function" then
        local ok, r = pcall(function()
            return parent:CreateLabel({
                Text = title,
                UpdateRate = 1,
                Update = updateFn,
            })
        end)
        if ok then return r end
    end
    return nil
end

addStat(StatsBox, "Wins", "trophy", function() return tostring(Bot.stats.wins) end)
addStat(StatsBox, "Losses", "x-circle", function() return tostring(Bot.stats.losses) end)
addStat(StatsBox, "Draws", "minus-circle", function() return tostring(Bot.stats.draws) end)
addStat(StatsBox, "Total", "target", function() return tostring(Bot.stats.totalGames) end)
addStat(StatsBox, "Win Rate", "trending-up", function()
    local wr = Bot.stats.totalGames > 0 and math.floor((Bot.stats.wins / Bot.stats.totalGames) * 100) or 0
    return wr .. "%"
end)
addStat(StatsBox, "Streak", "flame", function()
    return Bot.stats.streak .. " / " .. Bot.stats.bestStreak
end)
addStat(StatsBox, "Moves", "move", function() return tostring(Bot.stats.totalMoves) end)
addStat(StatsBox, "Last", "clock", function()
    return Bot.lastResult and Bot.lastResult:upper() or "-"
end)

StatsBox:CreateLabel({
    Text = "Recent Games",
    UpdateRate = 2,
    Update = function()
        if #Bot.gameHistory == 0 then return "No games yet" end
        local parts = {}
        for i = math.max(1, #Bot.gameHistory - 4), #Bot.gameHistory do
            local g = Bot.gameHistory[i]
            local r = g.result == "win" and "W" or g.result == "loss" and "L" or g.result == "draw" and "D" or "?"
            table.insert(parts, "#" .. g.id .. ":" .. r .. "/" .. (g.moves or 0) .. "m")
        end
        return table.concat(parts, "  ")
    end,
})

ManualBox:CreateButton({
    Name = "Record Win",
    Callback = function()
        recordResult("win")
        Window:Notify({ Title = "Stats", Text = "WIN", Type = "Success" })
    end,
})
ManualBox:CreateButton({
    Name = "Record Loss",
    Callback = function()
        recordResult("loss")
        Window:Notify({ Title = "Stats", Text = "LOSS", Type = "Info" })
    end,
})
ManualBox:CreateButton({
    Name = "Record Draw",
    Callback = function()
        recordResult("draw")
        Window:Notify({ Title = "Stats", Text = "DRAW", Type = "Info" })
    end,
})
ManualBox:CreateButton({
    Name = "Reset Stats",
    Callback = function()
        Bot.stats = { wins = 0, losses = 0, draws = 0, totalGames = 0, totalMoves = 0, streak = 0, bestStreak = 0 }
        Bot.gameHistory = {}
        Bot.lastResult = nil
        Config.LossCount = 0
        saveStats()
        Window:Notify({ Title = "Stats", Text = "Reset", Type = "Success" })
    end,
})

local HookBox = ScannerTab:AddLeftGroupbox({ Name = "Hook Control", Icon = "plug" })
local LogBox = ScannerTab:AddRightGroupbox({ Name = "Live Log", Icon = "terminal" })

HookBox:CreateLabel({
    Text = "Status",
    UpdateRate = 1,
    Update = function()
        if Scanner.hookInstalled then return "Hook: installed" end
        if Scanner.hookError then return "Hook: " .. Scanner.hookError end
        return "Hook: not installed"
    end,
})
HookBox:CreateLabel({
    Text = "Fires",
    UpdateRate = 1,
    Update = function() return "Total: " .. Scanner.totalFires .. " | Logged: " .. #Scanner.fireLogs end,
})
HookBox:CreateButton({
    Name = "Install Hook",
    Callback = function()
        if Scanner.hookInstalled then
            Window:Notify({ Title = "Scanner", Text = "Already installed", Type = "Info" })
            return
        end
        if installScannerHook() then
            Window:Notify({ Title = "Scanner", Text = "Installed", Type = "Success" })
        else
            Window:Notify({ Title = "Scanner", Text = "Failed: " .. tostring(Scanner.hookError), Type = "Warning" })
        end
    end,
})
HookBox:CreateButton({
    Name = "Remove Hook",
    Callback = function()
        removeScannerHook()
        Window:Notify({ Title = "Scanner", Text = "Removed", Type = "Info" })
    end,
})
HookBox:CreateButton({
    Name = "Test Hook",
    Callback = function()
        if not Scanner.hookInstalled then
            Window:Notify({ Title = "Scanner", Text = "Install first", Type = "Warning" })
            return
        end
        local before = Scanner.totalFires
        local test = Instance.new("RemoteEvent")
        test.Name = "APEX_Test_" .. math.random(1000, 9999)
        test.Parent = workspace
        task.wait(0.05)
        pcall(function() test:FireServer("test", 123) end)
        task.wait(0.15)
        pcall(function() test:Destroy() end)
        if Scanner.totalFires > before then
            Window:Notify({ Title = "Scanner", Text = "Hook works", Type = "Success" })
        else
            Window:Notify({ Title = "Scanner", Text = "Not capturing", Type = "Warning" })
        end
    end,
})
HookBox:CreateButton({
    Name = "Pause / Resume",
    Callback = function()
        Scanner.paused = not Scanner.paused
        Window:Notify({ Title = "Scanner", Text = Scanner.paused and "PAUSED" or "RESUMED", Type = "Info" })
    end,
})
HookBox:CreateButton({
    Name = "Clear Log",
    Callback = function()
        Scanner.fireLogs = {}
        Scanner.totalFires = 0
        Window:Notify({ Title = "Scanner", Text = "Cleared", Type = "Success" })
    end,
})

LogBox:CreateLabel({
    Text = "Log",
    UpdateRate = 0.5,
    Update = function()
        if #Scanner.fireLogs == 0 then return "Waiting..." end
        local lines = {}
        for i = math.max(1, #Scanner.fireLogs - 7), #Scanner.fireLogs do
            table.insert(lines, Scanner.fireLogs[i])
        end
        local txt = table.concat(lines, "\n")
        if #txt > 500 then txt = txt:sub(1, 500) .. "..." end
        return txt
    end,
})

local ConfigBox = ConfigTab:AddLeftGroupbox({ Name = "Config", Icon = "save" })
local InfoBox = ConfigTab:AddRightGroupbox({ Name = "Info", Icon = "info" })

ConfigBox:CreateButton({
    Name = "Save Config",
    Callback = function()
        if saveConfigFile() then
            Window:Notify({ Title = "Config", Text = "Saved", Type = "Success" })
        else
            Window:Notify({ Title = "Config", Text = "Save failed", Type = "Warning" })
        end
    end,
})
ConfigBox:CreateButton({
    Name = "Load Config",
    Callback = function()
        loadConfigFile()
        Window:Notify({ Title = "Config", Text = "Loaded", Type = "Info" })
    end,
})

InfoBox:CreateLabel({
    Text = "Info",
    UpdateRate = 2,
    Update = function()
        return "v10 Legendary | " .. STATS_FILE .. " | " .. CONFIG_FILE
    end,
})

if Config.AntiAFK then installAntiAFK() end

local function resetGameState()
    Bot.lastFailFen = nil
    Bot.best = nil
    Bot.secondBest = nil
    Bot.moveHistory = {}
    Bot.positionCounts = {}
    Bot.lastTurnNotified = nil
    Bot.bookMoveUsed = false
    Bot.sessionStartTime = os.clock()
    Bot.currentGameMoves = 0
    Bot.resignTimerStart = nil
    Bot.lastAttempt = 0
    Bot.awaitingPly = nil
    Bot.awaitingSince = 0
    Bot.moveAttempts = {}
    Bot.lastSendFen = nil
    Bot.lastSendAt = 0
    clearAllArrows()
end

local function pickBestMove(moves, fen, myColor, currentEval)
    if not moves or #moves == 0 then return nil end
    if not Config.AntiRepetition then return moves[1] end
    local bestScore = moves[1].score or 0
    if bestScore < 50 then
        for i = 2, #moves do
            local m = moves[i]
            local key = fen .. "|" .. m.uci
            local cnt = Bot.positionCounts[key] or 0
            if cnt < 2 and math.abs((m.score or 0) - bestScore) <= 25 then
                return m
            end
        end
    end
    return moves[1]
end

local function tickLive(s)
    if Bot.sessionRef ~= s then
        Bot.sessionRef = s
        resetGameState()
    end

    if s.over then
        Bot.lastInfo = "game over"
        Bot.awaitingPly = nil
        if not Bot.gameOverFlag then
            Bot.gameOverFlag = true
            Bot.gameOverTime = os.clock()
            Bot.lastRematchAttempt = 0
            Bot.resignTimerStart = nil
            local result = determineResult(s)
            if result ~= "unknown" then
                Bot.lastResult = result
                recordResult(result)
                Window:Notify({
                    Title = "Game Over",
                    Text = result:upper(),
                    Type = result == "win" and "Success" or "Info",
                })
            end
            if Config.StopAfterLosses > 0 and Config.LossCount >= Config.StopAfterLosses and Bot.botFarm then
                Bot.botFarm = false
                Config.AutoPlay = false
                Config.AutoRematch = false
                Config.AutoStart = false
                Config.AutoPlayAgain = false
                Config.AutoMatchLoop = false
                Window:Notify({
                    Title = "Stopped",
                    Text = "Reached " .. Config.StopAfterLosses .. " losses",
                    Type = "Warning",
                })
            end
        end
        if os.clock() - Bot.gameOverTime > 1.2 and os.clock() - Bot.lastRematchAttempt > 2 then
            Bot.lastRematchAttempt = os.clock()
            if Config.AutoRematch then
                if tryClickRematch() then Bot.lastInfo = "clicked rematch" end
            end
        end
        return
    end

    if Bot.gameOverFlag then
        Bot.gameOverFlag = false
        Bot.lastInfo = "new game"
        Bot.lastRematchAttempt = 0
        Bot.lastTurnNotified = nil
        Bot.awaitingPly = nil
        Bot.awaitingSince = 0
        Bot.resignTimerStart = nil
        Bot.currentGameMoves = 0
        Bot.moveAttempts = {}
        Bot.positionCounts = {}
        Bot.lastSendFen = nil
        Bot.lastSendAt = 0
    end

    local ucis = s.ucis or {}
    if Bot.awaitingPly then
        if #ucis >= Bot.awaitingPly then
            if Bot.lastSendFen then clearMoveFail(Bot.lastSendFen) end
            Bot.awaitingPly = nil
        elseif os.clock() - (Bot.awaitingSince or 0) > 6 then
            Bot.awaitingPly = nil
            Bot.lastInfo = "move timeout"
            if Bot.lastSendFen then
                recordMoveFail(Bot.lastSendFen)
            end
            Bot.best = nil
        else
            return
        end
    end

    local fen
    if s.engine and type(s.engine.getFen) == "function" then
        local ok, f = pcall(function() return s.engine:getFen() end)
        if ok and type(f) == "string" and f ~= "" then fen = f end
    end
    if not fen then return end

    local ok, myTurn = pcall(function() return s:isMyTurn() end)
    if not ok or type(myTurn) ~= "boolean" then
        local side = string.match(fen, "^[^ ]+%s+([wb])")
        local sideVal = side == "w" and 1 or side == "b" and -1 or nil
        myTurn = sideVal ~= nil and sideVal == s.myColor
    end
    if not myTurn then return end

    if #ucis > 0 and Bot.lastTurnNotified ~= #ucis then
        Bot.lastTurnNotified = #ucis
        if Config.SoundOnTurn then playTurnSound() end
    end

    local needsArrows = Config.ShowBestArrow or Config.ShowSecondArrow
    local needsPlay = Config.AutoPlay
    if not (needsArrows or needsPlay) then return end

    if Bot.lastFailFen == fen and os.clock() - Bot.lastFailTime > 5 then
        Bot.lastFailFen = nil
    end

    local cachedValid = Bot.best and Bot.best.fen == fen
    local failedThisFen = Bot.lastFailFen == fen

    if not cachedValid and not failedThisFen then
        local shouldAnalyze = needsArrows or
            (needsPlay and os.clock() - Bot.lastAttempt >= Config.MoveDelay)

        if shouldAnalyze then
            if needsPlay and Config.OpeningBook and not Bot.bookMoveUsed then
                local bookMoves = findBookMove(fen)
                if bookMoves and #bookMoves > 0 then
                    local chosen = bookMoves[math.random(1, #bookMoves)]
                    Bot.lastInfo = "book:" .. chosen
                    local d = Config.BookInstant and 0.15 or getSmartDelay(s)
                    if Config.RandomDelay and not Config.BookInstant then
                        d = d * (0.7 + math.random() * 0.6)
                    end
                    if d > 0 then
                        local t0 = os.clock()
                        while os.clock() - t0 < d do
                            if not Bot.running or not Config.AutoPlay then return end
                            if App.session ~= s or s.over then return end
                            task.wait(0.05)
                        end
                    end
                    if not Bot.running or not Config.AutoPlay then return end
                    if App.session ~= s then return end
                    if sendMoveWithGameEngine(chosen) then
                        Bot.bookMoveUsed = true
                        Bot.lastMove = chosen
                        Bot.lastAttempt = os.clock()
                        Bot.lastSendFen = fen
                        Bot.lastSendAt = os.clock()
                        Bot.best = { fen = fen, uci = chosen }
                        Bot.secondBest = nil
                        Bot.awaitingPly = #ucis + 1
                        Bot.awaitingSince = os.clock()
                        Bot.stats.totalMoves = Bot.stats.totalMoves + 1
                        Bot.currentGameMoves = Bot.currentGameMoves + 1
                        if Config.ShowBestArrow then drawArrow("best_arrow", chosen, ArrowColors.best) end
                        return
                    end
                end
            end

            Bot.lastInfo = "thinking d" .. Config.Depth
            local moves, err, info = analyzeWithGameEngine(fen, Config.Depth,
                function() return not Bot.running end)

            if not moves or #moves == 0 then
                Bot.lastInfo = "no move: " .. tostring(err)
                Bot.lastFailFen = fen
                Bot.lastFailTime = os.clock()
                return
            end

            local chosen = pickBestMove(moves, fen, s.myColor, 0)
            local best = chosen or moves[1]
            Bot.best = { fen = fen, uci = best.uci, score = best.score }
            Bot.secondBest = moves[2] and { fen = fen, uci = moves[2].uci } or nil
            Bot.evalScore = best.score or 0
            Bot.evalDepth = best.depth or Config.Depth
            Bot.evalPV = info and info.pv or ""
            Bot.lastFailFen = nil

            local pieces = info and info.pieces or 32
            if pieces > 24 then
                Bot.gamePhase = "opening"
            elseif pieces > 12 then
                Bot.gamePhase = "midgame"
            else
                Bot.gamePhase = "endgame"
            end

            cachedValid = true
        end
    end

    if cachedValid and Bot.best then
        if Config.ShowBestArrow then drawArrow("best_arrow", Bot.best.uci, ArrowColors.best) end
        if Config.ShowSecondArrow and Bot.secondBest and Bot.secondBest.fen == fen then
            drawArrow("second_best_arrow", Bot.secondBest.uci, ArrowColors.second)
        end
    end

    if needsPlay and cachedValid and Bot.best then
        local attempts = Bot.moveAttempts[fen] or 0
        if attempts >= 3 then
            Bot.lastInfo = "fen skipped (3 failed sends)"
            return
        end

        if os.clock() - Bot.lastAttempt < Config.MoveDelay then return end

        if Config.AutoResign and Bot.evalScore and Bot.currentGameMoves >= Config.ResignMinMoves then
            local scoreForMe = s.myColor == 1 and Bot.evalScore or -Bot.evalScore
            local evalPawns = scoreForMe / 100
            if evalPawns <= Config.AutoResignThreshold then
                if not Bot.resignTimerStart then
                    Bot.resignTimerStart = os.clock()
                elseif os.clock() - Bot.resignTimerStart >= Config.AutoResignDuration then
                    Bot.resignTimerStart = nil
                    if tryClickResign() then
                        Bot.lastInfo = "resigned"
                        return
                    end
                end
            else
                Bot.resignTimerStart = nil
            end
        else
            Bot.resignTimerStart = nil
        end

        local d = getSmartDelay(s)
        if Config.RandomDelay then d = d * (0.7 + math.random() * 0.6) end
        if d > 0 then
            local t0 = os.clock()
            while os.clock() - t0 < d do
                if not Bot.running or not Config.AutoPlay then return end
                if App.session ~= s or s.over then return end
                task.wait(0.08)
            end
        end
        if not Bot.running or not Config.AutoPlay then return end
        if App.session ~= s then return end

        local scoreForMe = s.myColor == 1 and Bot.evalScore or -Bot.evalScore
        Bot.lastInfo = string.format("play %s %+.2f", Bot.best.uci, scoreForMe / 100)

        if sendMoveWithGameEngine(Bot.best.uci) then
            Bot.lastMove = Bot.best.uci
            Bot.lastAttempt = os.clock()
            Bot.lastSendFen = fen
            Bot.lastSendAt = os.clock()
            Bot.awaitingPly = #ucis + 1
            Bot.awaitingSince = os.clock()
            Bot.stats.totalMoves = Bot.stats.totalMoves + 1
            Bot.currentGameMoves = Bot.currentGameMoves + 1
            local key = fen .. "|" .. Bot.best.uci
            Bot.positionCounts[key] = (Bot.positionCounts[key] or 0) + 1
        else
            Bot.lastInfo = "send failed"
            Bot.lastAttempt = os.clock() + 3
        end
    end
end

local function handleLobby()
    local searching = isSearchingState()
    if searching then
        if Bot.botFarm or Config.ForceBotMode then
            if os.clock() - Bot.lastSearchCancel > 3 then
                Bot.lastSearchCancel = os.clock()
                if tryCancelSearch() then
                    Bot.lastInfo = "canceled search"
                elseif tryClickBot2200() then
                    Bot.lastInfo = "clicked 2200 bot"
                elseif App and type(App.newGame) == "function" then
                    pcall(function() App.newGame() end)
                    Bot.lastInfo = "newGame"
                end
            end
        elseif Config.AutoStart and os.clock() - Bot.lastAutoStartAt > 4 then
            Bot.lastAutoStartAt = os.clock()
            tryClickPlay()
        end
        return
    end

    if Bot.botFarm or Config.AutoMatchLoop then
        if os.clock() - Bot.lastQueueAttempt > Config.LoopDelay then
            Bot.lastQueueAttempt = os.clock()
            if Config.ForceBotMode and tryClickBot2200() then
                Bot.lastInfo = "started 2200 bot"
            elseif App and type(App.newGame) == "function" then
                pcall(function() App.newGame() end)
                Bot.lastInfo = "queued newGame"
            elseif tryClickPlay() then
                Bot.lastInfo = "clicked play"
            end
        end
    elseif Config.AutoStart and os.clock() - Bot.lastAutoStartAt > 4 then
        Bot.lastAutoStartAt = os.clock()
        tryClickPlay()
    end
end

local function botLoop()
    task.wait(1)
    while Bot.running do
        pcall(function()
            if not modulesReady then tryLoadModules() end
            if not modulesReady then return end

            local s = App and App.session
            if s and (s.kind == "online" or s.kind == "bot") then
                tickLive(s)
            else
                handleLobby()
            end
        end)
        task.wait(0.35)
    end
end

task.spawn(function()
    local deadline = os.clock() + 30
    while not modulesReady and os.clock() < deadline do
        task.wait(0.5)
        tryLoadModules()
    end
    wrapOnBoardMove()
end)

task.spawn(botLoop)

_G.ApexChess = {
    Bot = Bot,
    Config = Config,
    App = App,
    engine = gameEngine,
    bot = gameBot,
    Scanner = Scanner,
}
_G.ApexChessCleanup = function()
    Bot.running = false
    if IS_MOBILE then pcall(function() UserInputService.MouseIconEnabled = true end) end
    removeAntiAFK()
    removeScannerHook()
    clearAllArrows()
    pcall(function() Window:Destroy() end)
    _G.ApexChessCleanup = nil
end

print("[APEX CHESS] v10 Legendary loaded")