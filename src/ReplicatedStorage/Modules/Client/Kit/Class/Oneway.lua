local ObbyAPI
local UpdateService
local PlayerService

local defaults = {
    InactiveProperties = {
        CanCollide = false,
    },
    ActiveProperties = {
        CanCollide = true,
    },
}

local function def(value, fallback)
	if value == nil then
		return fallback
	end

	return value
end

local function merge(ref, override)
	local result = table.clone(ref)
	for i, v in pairs(override or {}) do
		result[i] = v
	end

	return result
end

local module = {
	Packages = {
		ObbyAPI = false,
		UpdateService = false,
		PlayerService = false
	},
}

function module.Init()
	ObbyAPI = module.Packages.ObbyAPI
	UpdateService = module.Packages.UpdateService
	PlayerService = module.Packages.PlayerService
end

function module:Execute(obby, part, data)
	if not part then
		error("Got 'nil' for when attempting to retrieve part!")
	end
	
	local packagedData = ObbyAPI:WriteToMem(obby, "Oneways", part.Id, {
	    InactiveProperties = merge(defaults.InactiveProperties, def(data.InactiveProperties, {})),
	    ActiveProperties = merge(defaults.ActiveProperties, def(data.ActiveProperties, {}))
	})
	
	local lastCheck
	
	return UpdateService.Register(function()
	    local above = PlayerService.HRP.Position.Y > part.Position.Y and true or false
	    
	    if lastCheck ~= above then
	        lastCheck = above
	        if above then
	            for prop, value in pairs(packagedData.ActiveProperties) do
	                part[prop] = value
	            end
            else
                for prop, value in pairs(packagedData.InactiveProperties) do
	                part[prop] = value
	            end
    	    end
	    end
	end)
end

return module
