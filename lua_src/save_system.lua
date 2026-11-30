-- Realm Blitz 계정 저장/불러오기 모듈 (save_system.lua)
-- love.filesystem 저장 폴더에 Lua 테이블 형태로 직렬화하여 보관합니다.
-- 코드 실행 없이 읽을 수 있도록 데이터 전용 파서로 불러옵니다(외부 파일 조작 대비).

local SaveSystem = {}

SaveSystem.FILE = "account_save.dat"
SaveSystem.VERSION = 2
SaveSystem.dirty = false
SaveSystem.autoTimer = 0

-- 저장 제외(런타임 전용) 키
local SKIP_KEYS = {}

local function isIdentifier(s)
    return type(s) == "string" and s:match("^[%a_][%w_]*$") ~= nil
end

local function serializeValue(v, indent, seen)
    local t = type(v)
    if t == "number" then
        if v ~= v or v == math.huge or v == -math.huge then return "0" end
        if math.floor(v) == v then return string.format("%d", v) end
        return string.format("%.6g", v)
    elseif t == "boolean" then
        return v and "true" or "false"
    elseif t == "string" then
        return string.format("%q", v)
    elseif t == "table" then
        if seen[v] then return "nil" end
        seen[v] = true
        local pad = string.rep("  ", indent + 1)
        local parts = { "{" }
        -- 배열 부분
        local n = #v
        for i = 1, n do
            table.insert(parts, pad .. serializeValue(v[i], indent + 1, seen) .. ",")
        end
        -- 해시 부분 (키 정렬로 저장 결과를 안정적으로 유지)
        local keys = {}
        for k in pairs(v) do
            if not (type(k) == "number" and k >= 1 and k <= n and math.floor(k) == k) and not SKIP_KEYS[k] then
                local kt = type(k)
                if kt == "string" or kt == "number" then table.insert(keys, k) end
            end
        end
        table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
        for _, k in ipairs(keys) do
            local val = v[k]
            local vt = type(val)
            if vt == "number" or vt == "string" or vt == "boolean" or vt == "table" then
                local keyStr = isIdentifier(k) and k or ("[" .. serializeValue(k, 0, seen) .. "]")
                table.insert(parts, pad .. keyStr .. " = " .. serializeValue(val, indent + 1, seen) .. ",")
            end
        end
        table.insert(parts, string.rep("  ", indent) .. "}")
        seen[v] = nil
        return table.concat(parts, "\n")
    end
    return "nil"
end

function SaveSystem.serialize(tbl)
    return serializeValue(tbl, 0, {})
end

-- === 데이터 전용 파서 (숫자/문자열/불리언/테이블만 허용) ===
local function parse(src)
    local pos = 1
    local len = #src

    local function skipWs()
        while pos <= len do
            local c = src:sub(pos, pos)
            if c:match("%s") then
                pos = pos + 1
            elseif src:sub(pos, pos + 1) == "--" then
                local e = src:find("\n", pos, true)
                pos = e and (e + 1) or (len + 1)
            else
                break
            end
        end
    end

    local parseValue

    local function parseString()
        local q = src:sub(pos, pos)
        pos = pos + 1
        local buf = {}
        while pos <= len do
            local c = src:sub(pos, pos)
            if c == q then
                pos = pos + 1
                return table.concat(buf)
            elseif c == "\\" then
                local n = src:sub(pos + 1, pos + 1)
                if n == "n" then table.insert(buf, "\n"); pos = pos + 2
                elseif n == "t" then table.insert(buf, "\t"); pos = pos + 2
                elseif n == "r" then table.insert(buf, "\r"); pos = pos + 2
                elseif n == "\n" then table.insert(buf, "\n"); pos = pos + 2
                elseif n:match("%d") then
                    local digits = src:match("^%d%d?%d?", pos + 1)
                    table.insert(buf, string.char(tonumber(digits) % 256))
                    pos = pos + 1 + #digits
                else
                    table.insert(buf, n); pos = pos + 2
                end
            else
                table.insert(buf, c)
                pos = pos + 1
            end
        end
        error("문자열이 닫히지 않았습니다")
    end

    local function parseTable()
        pos = pos + 1 -- '{'
        local t = {}
        local arrIdx = 1
        while true do
            skipWs()
            local c = src:sub(pos, pos)
            if c == "}" then pos = pos + 1; return t end
            if c == "" then error("테이블이 닫히지 않았습니다") end
            local key
            if c == "[" then
                pos = pos + 1
                skipWs()
                key = parseValue()
                skipWs()
                if src:sub(pos, pos) ~= "]" then error("']' 누락") end
                pos = pos + 1
                skipWs()
                if src:sub(pos, pos) ~= "=" then error("'=' 누락") end
                pos = pos + 1
            else
                local ident = src:match("^[%a_][%w_]*", pos)
                if ident and ident ~= "true" and ident ~= "false" and ident ~= "nil" then
                    local after = pos + #ident
                    local rest = src:match("^%s*=", after)
                    if rest and src:sub(after + #rest, after + #rest) ~= "=" then
                        key = ident
                        pos = after + #rest
                    end
                end
            end
            skipWs()
            local val = parseValue()
            if key ~= nil then
                t[key] = val
            else
                t[arrIdx] = val
                arrIdx = arrIdx + 1
            end
            skipWs()
            local sep = src:sub(pos, pos)
            if sep == "," or sep == ";" then pos = pos + 1 end
        end
    end

    parseValue = function()
        skipWs()
        local c = src:sub(pos, pos)
        if c == "{" then return parseTable() end
        if c == '"' or c == "'" then return parseString() end
        local num = src:match("^-?%d+%.?%d*[eE]?[-+]?%d*", pos)
        if num and #num > 0 and tonumber(num) then
            pos = pos + #num
            return tonumber(num)
        end
        if src:sub(pos, pos + 3) == "true" then pos = pos + 4; return true end
        if src:sub(pos, pos + 4) == "false" then pos = pos + 5; return false end
        if src:sub(pos, pos + 2) == "nil" then pos = pos + 3; return nil end
        error("알 수 없는 값 (위치 " .. pos .. ")")
    end

    skipWs()
    if src:sub(pos, pos + 5) == "return" then pos = pos + 6 end
    return parseValue()
end

function SaveSystem.parse(src)
    local ok, result = pcall(parse, src)
    if ok and type(result) == "table" then return result end
    return nil
end

-- 저장된 값을 기본 계정 테이블 위에 덮어씀 (새 필드는 기본값 유지)
local function mergeInto(dst, src)
    for k, v in pairs(src) do
        if type(v) == "table" and type(dst[k]) == "table" and #v == 0 and next(v) ~= nil and next(dst[k]) ~= nil and #dst[k] == 0 then
            mergeInto(dst[k], v)
        else
            dst[k] = v
        end
    end
end

function SaveSystem.load(Account)
    if not love.filesystem.getInfo(SaveSystem.FILE) then return false end
    local content = love.filesystem.read(SaveSystem.FILE)
    if not content then return false end
    local data = SaveSystem.parse(content)
    if not data then
        -- 손상된 저장 파일은 보관 후 새 계정으로 시작
        love.filesystem.write(SaveSystem.FILE .. ".broken", content)
        return false
    end
    mergeInto(Account, data)
    Account.saveVersion = SaveSystem.VERSION
    return true
end

function SaveSystem.save(Account)
    Account.saveVersion = SaveSystem.VERSION
    Account.lastSavedAt = os.time()
    local content = "return " .. SaveSystem.serialize(Account) .. "\n"
    -- 임시 파일에 먼저 쓴 뒤 교체 (저장 도중 종료 대비)
    local tmp = SaveSystem.FILE .. ".tmp"
    local ok = love.filesystem.write(tmp, content)
    if ok then
        love.filesystem.write(SaveSystem.FILE, content)
        love.filesystem.remove(tmp)
    end
    SaveSystem.dirty = false
    return ok
end

function SaveSystem.markDirty()
    SaveSystem.dirty = true
end

-- 변경사항이 있을 때 1.5초 간격으로 자동 저장
function SaveSystem.update(Account, dt)
    if not SaveSystem.dirty then return end
    SaveSystem.autoTimer = SaveSystem.autoTimer + dt
    if SaveSystem.autoTimer >= 1.5 then
        SaveSystem.autoTimer = 0
        SaveSystem.save(Account)
    end
end

function SaveSystem.reset()
    love.filesystem.remove(SaveSystem.FILE)
end

return SaveSystem
