local WORKER_URL = "https://rivals-studio-proxy.julo1847-rivals.workers.dev"
local ACCESS_KEY = "rivals-studio-2026"

local function urlEncode(s)
    return (tostring(s or ""):gsub("([^%w%-_%.~])", function(c)
        return string.format("%%%02X", string.byte(c))
    end))
end

local function getDeviceHwid()
    if type(gethwid) == "function" then
        local ok, hw = pcall(gethwid)
        if ok and type(hw) == "string" and #hw > 0 then return hw end
    end
    return ""
end

local function fetchFile(relPath)
    if WORKER_URL ~= "" then
        local base = WORKER_URL:gsub("/+$", "")
        local url = base .. "/?file=" .. urlEncode(relPath)
            .. "&key=" .. urlEncode(ACCESS_KEY)
            .. "&hwid=" .. urlEncode(getDeviceHwid())
        local body = (type(httpget) == "function") and httpget(url) or game:HttpGet(url)
        assert(type(body) == "string" and #body > 8 and body ~= "Forbidden" and body ~= "Not Found",
            "Access denied or file unavailable: " .. tostring(relPath))
        return body
    end
    for _, prefix in ipairs({"rivals_studio/repo_dist/", "rivals_studio/repo/", "rivals_studio/"}) do
        local p = prefix .. relPath
        local okHas, has = pcall(isfile, p)
        if okHas and has then
            local okR, body = pcall(readfile, p)
            if okR and type(body) == "string" and #body > 8 then return body end
        end
    end
    error("Could not load " .. tostring(relPath) .. " (set WORKER_URL or copy rivals_studio/ into Matcha workspace).")
end

_G.__RIVALS_FETCH = fetchFile

local okLoad, src = pcall(fetchFile, "ui.lua")
if not okLoad then
    warn("[Rivals Loader] " .. tostring(src))
    if type(notify) == "function" then pcall(notify, tostring(src), "Rivals Loader", 5) end
    return
end

local fn, compileErr = loadstring(src)
assert(type(fn) == "function", "Compile failed: " .. tostring(compileErr))
fn()
