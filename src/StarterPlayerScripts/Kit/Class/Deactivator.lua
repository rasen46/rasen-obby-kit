local ObbyAPI
local UpdateService
local module = {
	Packages = {
		ObbyAPI = false,
		UpdateService = false,
	},
}

function module.Init()
	ObbyAPI = module.Packages.ObbyAPI
	UpdateService = module.Packages.UpdateService
end

function module:Execute(obby, part, data)
	if not data then
		error("Got 'nil' for data for " .. part.Name)
	end

	local packagedData = ObbyAPI:WriteToMem(obby, "Deactivators", part.Id, {
	    toDeactivate = data.Deactivate
	})

	local connection = UpdateService.Register(function(dt)
		if not part then
			return
		end
		
	end)

	return connection
end

return module