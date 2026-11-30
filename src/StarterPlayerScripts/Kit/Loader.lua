--[[
    pooretx loader v1.4
    by LumiNaxified
]]

local Loader = {}
Loader.Loaded = {}
Loader.Packages = {}

local loadedModules = 0

function Loader.requireModule(moduleScript)
	local success, module = xpcall(function()
		return require(moduleScript)
	end, function(err)
		return tostring(err)
	end)

	if not success then
		print(("[Loader/WARN]: Failed to require %s\n%s"):format(moduleScript.Name, module))
		return nil
	end
	
	if module then
		Loader.Loaded[moduleScript.Name] = module
		Loader.Packages[moduleScript.Name] = moduleScript
		
		loadedModules += 1
	end

	return module
end

function Loader.requireDescendants(container)
	for _, moduleScript in ipairs(container:GetChildren()) do
		if moduleScript.GetChildren and #moduleScript:GetChildren() then
			Loader.requireDescendants(moduleScript)
		end
		
		if not moduleScript:IsA("ModuleScript") then
			continue
		end

		if Loader.Loaded[moduleScript.Name] then
			print(("[Loader/WARN]: Duplicate module '%s'"):format(moduleScript.Name))
			continue
		end

		Loader.requireModule(moduleScript)
	end
end


function Loader.Init()
    for moduleName, module in next, Loader.Loaded do
        if type(module) ~= "table" or not module.Packages then
            continue
        end

        for packageName in next, module.Packages do
            local package = Loader.Get(packageName)

            if package then
                module.Packages[packageName] = package
            else
                warn(("[Loader/WARN]: Module '%s' requires missing package '%s'")
                    :format(moduleName, packageName))
            end
        end
    end

    for moduleName, module in next, Loader.Loaded do
        if type(module) ~= "table" or type(module.Init) ~= "function" then
            continue
        end

        local success, err = xpcall(function()
            module.Init()
        end, function(errorMessage)
            return tostring(errorMessage)
        end)

        if not success then
            warn(("[Loader/WARN]: Failed to init %s\n%s")
                :format(moduleName, err))
        end
    end
end


function Loader.Start()
	for moduleName, module in next, Loader.Loaded do
		if type(module) == "table" and type(module.Start) == "function" then
			task.spawn(function()
				local success, err = xpcall(function()
					module:Start()
				end, function(err)
					return tostring(err)
				end)

				if not success then
					warn(("[Loader/WARN]: Failed to start %s\n%s"):format(moduleName, err))
				end
			end)
		end
	end
end

function Loader.Get(name)
	return Loader.Loaded[name]
end

return Loader
