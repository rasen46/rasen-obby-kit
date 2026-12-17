--!optimize 2
-- lwk i dont think this does anything; might be placebo

local entries = {}
local nextId = 0

local needsSort = false
local needsCompact = false

local table_sort = table.sort
local os_clock = os.clock

local Connection = {}
Connection.__index = Connection

@native local function byPriority(a, b)
    if a.Priority == b.Priority then
        return a.Id < b.Id
    end

    return a.Priority > b.Priority
end

@native local function fix()
    if needsCompact then
        needsCompact = false

        local write = 1
        local count = #entries

        for read = 1, count do
            local entry = entries[read]

            if entry.Active then
                entries[write] = entry
                write += 1
            end
        end

        for i = write, count do
            entries[i] = nil
        end
    end

    if needsSort then
        needsSort = false
        table_sort(entries, byPriority)
    end
end

function Connection:Disconnect()
    if not self.Active then
        return
    end

    self.Active = false
    needsCompact = true
end

function Connection:IsConnected()
    return self.Active
end

local module = {}

function module.Register(callback : () -> (), priority : number)
    if type(callback) ~= "function" then
        error("Expected callback", 2)
    end

    nextId += 1

    local entry = setmetatable({
        Callback = callback,
        Priority = priority or 0,
        Id = nextId,
        Active = true,
    }, Connection)

    entries[#entries + 1] = entry
    needsSort = true

    return entry
end

function module.Step(dt : number, osNow : number)
    if needsCompact or needsSort then
        fix()
    end

    local multiply = if dt > 0 then 1 / dt else 0

    for i = 1, #entries do
        local entry = entries[i]

        if entry.Active then
            entry.Callback(dt, osNow, multiply)
        end
    end
    
    -- print(#entries)
end

return module
