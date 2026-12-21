local ObbyAPI
local UpdateService
local PlayerService
local RemoteHandler
local Constructors

local def

local defaults = {
    Damage = 10,
}

local module = {
	Packages = {
		ObbyAPI = false,
		UpdateService = false,
		PlayerService = false,
		RemoteHandler = false,
		Constructors = false,
	},
}

function module.Init()
	ObbyAPI = module.Packages.ObbyAPI
	UpdateService = module.Packages.UpdateService
	PlayerService = module.Packages.PlayerService
	RemoteHandler = module.Packages.RemoteHandler
	Constructors = module.Packages.Constructors
	
	def = Constructors.def
end

function module:Execute(obby, part, data)
	if not data then
		error("Got 'nil' for data for " .. part.Name)
	end

	local packagedData = ObbyAPI:WriteToMem(obby, "Damagers", part.Id, {
	    Damage = def(data.Damage, defaults.Damage)
	})
	
	ObbyAPI:InitConnection(obby, part, "Touched", function(hit)
	    local model = hit:FindFirstAncestorOfClass("Model")
	    
	    if (model and model.Id) == PlayerService.Character.Id then
	        RemoteHandler.Remotes.PlayerEvent:FireServer("killbrick", packagedData.Damage)
	    end
	end)
	
	return nil, part.Id
end

return module
