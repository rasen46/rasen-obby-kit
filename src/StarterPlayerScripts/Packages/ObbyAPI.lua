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

	local connections = loadedObby._Connections[partId]
	if not connections then
		return
	end

	for _, connection in pairs(connections) do
		connection:Disconnect()
	end

	loadedObby._Connections[partId] = {}
end

function module:DisconnectConnection(obby, partId, connectionId)
	local loadedObby = Main._LoadedObbies[obby]
	if not loadedObby then
		return
	end

	local connections = loadedObby._Connections[partId]
	local connection = connections and connections[connectionId]

	if connection then
		connection:Disconnect()
		connections[connectionId] = nil
	end
end

function module:WriteToMem(obby, class, partId, value)
    local loadedObby = Main._LoadedObbies[obby]
    if not loadedObby then
        return
    end

    loadedObby._mem[class] = loadedObby._mem[class] or {}
    loadedObby._mem[class][partId] = value

    return loadedObby._mem[class][partId]
end

function module:GetFromMem(obby, class, partId)
	local loadedObby = Main._LoadedObbies[obby]
	if not loadedObby then
		return nil
	end

	local classMem = loadedObby._mem[class]
	return classMem and classMem[partId]
end

return module
