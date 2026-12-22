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

                -- المحاولة الأولى: ترجمة الكود كما هو
                local chunk, cerr = loadstring(data, "@APEX_URL")
                if type(chunk) == "function" then
                    return data, url, chunk
                end

                -- المحاولة الثانية: تغليف الكود في دالة vararg
                local wrapped = "return function(...)\n" .. data .. "\nend"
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