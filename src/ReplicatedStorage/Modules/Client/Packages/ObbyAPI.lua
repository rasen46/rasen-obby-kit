local Main
local conId = 0

local module = {
    Packages = {
        Main = false,
    },
}

function module.Init()
    Main = module.Packages.Main
end

function module:InitConnection(obby, part, connection, func)
    local loadedObby = Main._LoadedObbies[obby]
    if not loadedObby then
        return nil
    end

    local connections = loadedObby._Connections
    if not connections then
        connections = {}
        loadedObby._Connections = connections
    end

    local partId = part.Id

    connections[partId] = connections[partId] or {}

    conId += 1

    local connectionId = "C_" .. conId
    local connectionObject = part[connection]:Connect(func)

    connections[partId][connectionId] = connectionObject

    return connectionId
end

function module:DisconnectConnections(obby, partId)
    local loadedObby = Main._LoadedObbies[obby]
    if not loadedObby then
        return
    end

    local connections = loadedObby._Connections
    if not connections or not connections[partId] then
        return
    end

    for connectionId, connection in pairs(connections[partId]) do
        connection:Disconnect()
        connections[partId][connectionId] = nil
    end

    connections[partId] = nil
end

function module:DisconnectConnection(obby, partId, connectionId)
    local loadedObby = Main._LoadedObbies[obby]
    if not loadedObby then
        return
    end

    local connections = loadedObby._Connections
    if not connections then
        return
    end

    local partConnections = connections[partId]
    if not partConnections then
        return
    end

    local connection = partConnections[connectionId]

    if connection then
        connection:Disconnect()
        partConnections[connectionId] = nil
    end

    if next(partConnections) == nil then
        connections[partId] = nil
    end
end

function module:WriteToMem(obby, class, partId, value)
    local loadedObby = Main._LoadedObbies[obby]
    if not loadedObby then
        return nil
    end

    loadedObby._mem = loadedObby._mem or {}
    loadedObby._mem[class] = loadedObby._mem[class] or {}
    loadedObby._mem[class][partId] = value

    return value
end

function module:GetFromMem(obby, class, partId)
    local loadedObby = Main._LoadedObbies[obby]

    if not loadedObby or not loadedObby._mem then
        return nil
    end

    local class = loadedObby._mem[class]
    if not class then
        return nil
    end

    return class[partId]
end

function module:MemDirectoryExists(obby, class, partId)
    local loadedObby = Main._LoadedObbies[obby]

    return not not (
        loadedObby
        and loadedObby._mem
        and loadedObby._mem[class]
        and loadedObby._mem[class][partId] ~= nil
    )
end

return module