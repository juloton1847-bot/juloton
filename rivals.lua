local REPO_RAW = "https://raw.githubusercontent.com/juloton1847-bot/rivals-private/main"
local CACHE_DIR = "rivals_gui_cache"

local function httpGet(url)
    local body = (type(httpget) == "function") and httpget(url) or game:HttpGet(url)
    assert(type(body) == "string" and #body > 8 and not body:find("^404:"), "Download failed: " .. url)
    return body
end

local function fetchFile(relPath)
    local clean = tostring(relPath or ""):gsub("^/+", "")
    local cachePath = CACHE_DIR .. "/mod_" .. clean:gsub("[^%w%-_%.]", "_")

    for _, prefix in ipairs({"rivals_studio/repo_dist/", "rivals_studio/repo/"}) do
        local p = prefix .. clean
        local okHas, has = pcall(isfile, p)
        if okHas and has then
            local okR, body = pcall(readfile, p)
            if okR and type(body) == "string" and #body > 8 then return body end
        end
    end


    if clean:sub(1, 5) == "data/" and clean ~= "data/offsets.json" then
        local okHas, has = pcall(isfile, cachePath)
        if okHas and has then
            local okR, cached = pcall(readfile, cachePath)
            if okR and type(cached) == "string" and #cached > 8 then return cached end
        end
    end


    local ok, body = pcall(httpGet, REPO_RAW .. "/" .. clean)
    if ok and type(body) == "string" and #body > 8 then
        pcall(makefolder, CACHE_DIR)
        pcall(writefile, cachePath, body)
        return body
    end


    local okHas, has = pcall(isfile, cachePath)
    if okHas and has then
        local okR, cached = pcall(readfile, cachePath)
        if okR and type(cached) == "string" and #cached > 8 then return cached end
    end

    error("Could not fetch " .. clean .. " (" .. tostring(body) .. ")")
end

_G.__RIVALS_FETCH = fetchFile

local okLoad, src = pcall(fetchFile, "ui.lua")
if not okLoad then
    warn("[Rivals Studio] " .. tostring(src))
    if type(notify) == "function" then pcall(notify, tostring(src), "Rivals Studio", 5) end
    return
end

local fn, compileErr = loadstring(src)
assert(type(fn) == "function", "Compile failed: " .. tostring(compileErr))
fn()
