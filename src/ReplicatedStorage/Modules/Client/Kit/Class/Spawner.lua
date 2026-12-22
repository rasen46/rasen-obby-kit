local ObbyAPI
local UpdateService
local PlayerService
local TweeningService

local Basic
local def, merge, setupTween

local defaults = {
    Duration = 0,
    
    ActivateOnPlayer = true,
	ActivateOnPart = true,
	ActivateOnClick = false,
	ActivateOnKey = false,
	
	StickyActivate = true,
    
    TargetProperties = {
        Size = Vector3.new(4,4,4), 
        Color = Color3.fromRGB(255, 255, 255),
        Material = Enum.Material.Smooth,
        Shape = Enum.PartType.Block,
        Truss = false,
        CanCollide = true,
        CanTouch = true,
        CanQuery = true,
        CastShadow = true,
        Anchored = false, 
    },
    
    ShowOnionskin = true,
    OnionskinProperties = {
        Transparency = 0.5,
        CanCollide = false,
        CanTouch = false,
        CanQuery = false,
        CastShadow = false,
        Anchored = true,
    },
    
    Tweens = {
        Duration = 0.5,
        EasingDirection = "out",
        EasingExponent = 2
    },
}

local module = {
	Packages = {
		ObbyAPI = false,
		UpdateService = false,
		PlayerService = false,
		TweeningService = false,
		Basic = false,
	},
}

function module.Init()
    local packages = module.Packages
	ObbyAPI = packages.ObbyAPI
	UpdateService = packages.UpdateService
	PlayerService = packages.PlayerService
	TweeningService = packages.TweeningService

	Basic = module.Packages.Basic

	def = Basic.def
	merge = Basic.merge
	setupTween = TweeningService.setupTween
end

function module:Execute(obby, part, data)
	if not data then
		error("Got 'nil' for data for " .. part.Name)
	end
	
	local packagedData = ObbyAPI:WriteToMem(obby, "Spawners", part.Id, {
	    ActivateOnPlayer = def(data.ActivateOnPlayer, true),
		ActivateOnPart = def(data.ActivateOnPart, true),
		ActivateOnClick = def(data.ActivateOnClick, false),
		ActivateOnKey = def(data.ActivateOnKey, false),
		
	    TargetPosition = data.TargetPosition or part,
	    TargetProperties = data.TargetProperties and merge(defaults.TargetProperties, data.TargetProperties) or defaults.TargetProperties,
	    Duration = data.Duration or defaults.Duration,
	    
	    ShowOnionskin = def(data.ShowOnionskin, true),
	    OnionskinProperties = merge(data.TargetProperties or {}, def(defaults.OnionskinProperties, data.OnionskinProperties)),
	    
		TweenIn = setupTween(data.TweenIn, data.Tween, nil, defaults.Tweens),
		TweenOut = setupTween(data.TweenOut, data.Tween, nil, defaults.Tweens),
		
		CurrentInstance = false,
		
		Tweens = {}
	})
	
	if packagedData.ShowOnionskin then
	    local newPart = Instance.new("Part")
	    
	    local partProps = merge(packagedData.TargetProperties, packagedData.OnionskinProperties)
	    
        for propName, value in pairs(partProps) do
            newPart[propName] = value
        end
        
        newPart.CFrame = packagedData.TargetPosition.CFrame
        newPart.Parent = workspace
	end
	
	local lastHit
	ObbyAPI:InitConnection(obby, part, "Touched", function(hit)
		const hPar = hit:FindFirstAncestorOfClass("Model")
		if packagedData.ActivateOnPlayer and (hPar and hPar.Id) == PlayerService.Character.Id then
			lasthit = hit
			self:Activate(packagedData)
		elseif packagedData.ActivateOnPart then
			if not packagedData.ActivateOnPlayer or (hPar and hPar.Id) ~= PlayerService.Character.Id then
				lasthit = hit
				self:Activate(packagedData)
			end
		end
	end)

	ObbyAPI:InitConnection(obby, part, "TouchEnded", function(hit) 
		if hit == lastHit then
			-- self:Deactivate(packagedData)
		end
	end)

	return nil, part.Id
end

function module:Activate(cfg)
    self:Deactivate(cfg)
    
    local newPart = Instance.new("Part")
    
    for propName, value in pairs(cfg.TargetProperties) do
        newPart[propName] = value
    end
    
    newPart.Position = cfg.TargetPosition.Position
    newPart.Parent = workspace
    cfg.CurrentInstance = newPart
    
    if cfg.Duration > 0 then
        
    end
end

function module:Deactivate(cfg)
    if cfg.CurrentInstance and cfg.CurrentInstance:IsA("Part") then
        cfg.CurrentInstance:Destroy()
        cfg.CurrentInstance = false
    end
end

return module
