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

function module:Execute(obby, index, part)
	if not part then
		error("Got 'nil' for when attempting to retrieve part!")
	end

	part.Parent = nil

<<<<<<< HEAD
	local packagedData = ObbyAPI:WriteToMem(obby, "Desync", part.Id, { 
	    OriginalPart = part,
	    ClientCopy = false
	})
	
	local newPart = part:Clone()
	newPart.Parent = workspace
	
	packagedData.ClientCopy = newPart
=======
	local packagedData = ObbyAPI:WriteToMem(obby, "Desync", part.Id, {
		Original = part,
	})

	local newPart = part:Clone()
	newPart.Parent = workspace
>>>>>>> 5ab01a7168fe832a19181abf922d5405710b73cd
end

return module
