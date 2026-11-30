local ObbyAPI
local UpdateService
local PlayerService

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
	if not data then
		error("Got 'nil' for data for " .. part.Name)
	end

	local packagedData = ObbyAPI:WriteToMem(obby, "Pusher", part.Id, {
	    UseAccelerationMethod = if part.CanCollide then false else true,
	    BasedOnRotation = data.BasedOnRotation ~= false,
	    Direction = data.Direction or Vector3.zero,
	    Speed = data.Speed or 0
	})
	
	if packagedData.UseAccelerationMethod then
	    local tID, teID, thread
	    local lastTouchedPlrPart
	    local touching = false
	    
	    tID = ObbyAPI:InitConnection(obby, part, "Touched", function(p)
	        local pModel = p:FindFirstAncestorOfClass("Model")
	        if pModel and pModel.Id == PlayerService.Character.Id then
	            lastTouchedPlrPart = p
	            touching = true
	        end
	    end)
	    teID = ObbyAPI:InitConnection(obby, part, "TouchEnded", function(p)
            local pModel = p:FindFirstAncestorOfClass("Model")
	        if pModel and pModel.Id == PlayerService.Character.Id then
	            if lastTouchedPlrPart.Id == p.Id then
	                touching = false
	            end
	        end
	    end)
	    
        local direction = packagedData.Direction

        thread = UpdateService.Register(function(dt)
            if touching then
                local cDir = direction

                if packagedData.BasedOnRotation then
                    cDir = part.CFrame.LookVector
                end

                PlayerService.Targets.TargetForce += cDir * packagedData.Speed
            end
        end)
	    
	    return tID, teID, thread
    else
        local direction = packagedData.Direction

        if packagedData.BasedOnRotation then
            direction = part.CFrame.LookVector
        end

        part.AssemblyLinearVelocity = direction * packagedData.Speed
        
        thread = UpdateService.Register(function()
            if direction ~= part.CFrame.LookVector then
                direction = part.CFrame.LookVector
            end
        end)
	end
end

return module