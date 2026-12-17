--[[
            /$$$$$$  /$$   /$$
           /$$__  $$| $$  /$$/
  /$$$$$$ | $$  \ $$| $$ /$$/ 
 /$$__  $$| $$  | $$| $$$$$/  
| $$  \__/| $$  | $$| $$  $$  
| $$      | $$  | $$| $$\  $$ 
| $$      |  $$$$$$/| $$ \  $$
|__/       \______/ |__/  \__/
rasen's obby kit (main initalizer)
v1.2 - stable

]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Loader
local UpdateService
local PlayerService
local ObbyAPI
local Debugger

local function execute(folderName)
	local folder = ReplicatedStorage.Modules.Client:FindFirstChild(folderName)

	if not folder then 
	    error("Failed to retrieve folder: " .. folderName) 
	end

	for _, child in ipairs(folder:GetChildren()) do
		if child:IsA("ModuleScript") then
			local success, result = pcall(require, child)

			if not success then
				warn("[ObbyKit] Failed to load", child.Name, result)
			elseif type(result) == "table" and type(result.execute) == "function" then
				local ok, err = pcall(result.execute)

				if not ok then
					warn("[ObbyKit] Failed to execute", child.Name, err)
				end
			end
		end
	end
end

local module = {
	_LoadedObbies = {},

	_KitDetails = {
		Version = "1.0.0 alpha (private)",
	},

	Packages = {
		PlayerService = false,
		UpdateService = false, 
		Debugger = false,
		ObbyAPI = false,
	},

	_Booted = false,
	_Connections = {},
}

function module.Init()
	local Packages = module.Packages
	UpdateService = Packages.UpdateService
	PlayerService = Packages.PlayerService
	Debugger = Packages.Debugger
	ObbyAPI = Packages.ObbyAPI
end

function module.Boot(ModuleLoader)
	if module._Booted then
		return
	end

	module._Booted = true

	execute("Packages")
	execute("Tools")
	
	local os_clock = os.clock
	local rem
	
	table.insert(
		module._Connections,
        RunService.RenderStepped:Connect(function(dt)
            rem = os_clock()
            
            UpdateService.Step(dt, rem)
            
            if #Debugger.KitData < 50 then table.insert(Debugger.KitData, (os_clock() - rem) * 1e6) end
        end)
	)

	Loader = ModuleLoader
end

function module:InitNew(obbyData)
    print(`[ROK/Main/INFO] attempting to boot {obbyData._meta.Name} with kit version {module._KitDetails.Version}`)
    
    if type(obbyData) ~= "table" then
        return error("[ROK/Main] Invalid obby data")
    elseif type(obbyData._meta) ~= "table" then
        return error("[ROK/Main] Obby is missing _meta")
    elseif type(obbyData.src) ~= "table" then
        return error("[ROK/Main] Obby is missing src")
    elseif type(obbyData._meta.Name) ~= "string" or obbyData._meta.Name == "" then
        return error("[ROK/Main] Obby metadata requires a valid Name")
    end

	local metadata = obbyData._meta
	local obbyName = metadata.Name

	if metadata.WarnIncompatitbility and metadata.BuildVersion ~= module._KitDetails.Version then
		warn(`[ROK/Main/WARN] {obbyName} expects version {tostring(metadata.BuildVersion)}, got {module._KitDetails.Version}`)
		warn("[ROK/Main/WARN] pls do not report any bugs, as you are running mismatched versions!")
	end
	
	print("[ROK/Main/INFO] data architecture check complete")

	if module._LoadedObbies[obbyName] then
		warn(`[ROK/Main/WARN] Duplicate obby loaded: {obbyName}, haulting further execution`)
		return false
	end

	module._LoadedObbies[obbyName] = {
		ObbyData = obbyData.src,
		Metadata = metadata,
		FFlags = metadata.FFlags or {},
		_mem = {},
		_Connections = {},
	}
	
	local function registerClass(cM, oN, p, at)
	    if cM.Execute and typeof(cM.Execute) == "function" then
	        local updateConnection, partId = cM:Execute(oN, p, at)

            module._LoadedObbies[obbyName]._Connections[#module._LoadedObbies[obbyName]._Connections + 1] = {
                UpdateConnection = updateConnection,
                PartId = partId,
            }
	    end
    end

	local success, result = xpcall(function()
		for _, CEntries in obbyData.src do
			for CClassId, CAttributes in CEntries do
				local ClassModule = Loader.Get(CClassId)
				local shouldExecute = ClassModule and ClassModule.Execute

				if shouldExecute then
					for PartReference, PartAttributes in CAttributes do
						registerClass(ClassModule, obbyName, PartReference, PartAttributes)
					end
				end
			end
		end
	end, function(err)
		return tostring(err) or "error was thrown during initalization, unknown error"
	end)

	if not success then
	    warn(`[ROK/Main/ERROR] Failed to run initialization for a kit entry, got error message:`)
        self:Deinit(obbyName)
        return error(result)
    end
    
    print("[ROK/Main/INFO] all requirements passed and no errors appeared during initalization; glhf!")

	return true
end

function module:Deinit(obbyName)
    local loaded = self._LoadedObbies[obbyName]

    if not loaded then
        return false
    end

    for _, entry in ipairs(loaded._Connections) do
        local updateConnection = entry.UpdateConnection
        local partId = entry.PartId

        if updateConnection then
            updateConnection:Disconnect()
        end

        if partId then
            ObbyAPI:DisconnectConnections(obbyName, partId)
        end
    end

    table.clear(loaded._Connections)
    table.clear(loaded._mem)

    self._LoadedObbies[obbyName] = nil

    return true
end

return module
