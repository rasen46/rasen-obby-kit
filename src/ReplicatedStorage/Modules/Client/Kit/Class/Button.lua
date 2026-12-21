local ObbyAPI
local UpdateService
local TweeningService
local TimerService
local UIService
local PlayerService
local Constructors

local def, merge, setupTween
local setupGui, executeGuis
local initTargetTweens, updateTweens

local defaults = {
    Duration = 1,
    
    ActivateOnPlayer = true,
	ActivateOnPart = true,
	ActivateOnClick = false,
	ActivateOnKey = false,
	
	ActivateOnKeyDistance = 10,
    
	Tweens = {
		Duration = 0.2,
		EasingDirection = "out",
		EasingExponent = 2,
		Settings = {
			ApplyNonFloatsNow = false,
		}
	},
}

local timerOverrides = {
	BillboardGui = { AlwaysOnTop = true },
}

const module = {
	Packages = {
		ObbyAPI = false,
		UpdateService = false,
		TweeningService = false,
		TimerService = false,
		UIService = false,
		PlayerService = false,
		Constructors = false,
	},
}

function module.Init()
	ObbyAPI = module.Packages.ObbyAPI
	UpdateService = module.Packages.UpdateService
	TweeningService = module.Packages.TweeningService
	TimerService = module.Packages.TimerService
	UIService = module.Packages.UIService
	PlayerService = module.Packages.PlayerService
	Constructors = module.Packages.Constructors

	def = Constructors.def
	merge = Constructors.merge
	setupTween = Constructors.setupTween

	setupGui = TimerService.setupGui
	executeGuis = TimerService.executeGuis

	initTargetTweens = TweeningService.initTargetTweens
	updateTweens = TweeningService.updateTweens
end

function module:Execute(obby, part, data)
	if not data then
		error(`Got 'nil' for data for {part.Name}`)
	end

	local packagedData = ObbyAPI:WriteToMem(obby, "Button", part.Id, {
		Duration = def(data.Duration, defaults.Duration),
		
	    ActivateOnPlayer = def(data.ActivateOnPlayer, defaults.ActivateOnPlayer),
		ActivateOnPart = def(data.ActivateOnPart, defaults.ActivateOnPart),
		ActivateOnClick = def(data.ActivateOnClick, defaults.ActivateOnClick),
		ActivateOnKey = def(data.ActivateOnKey, defaults.ActivateOnKey),
		
		ActivateOnKeyDistance = def(data.ActivateOnKeyDistance, defaults.ActivateOnKeyDistance),

		TweenIn = setupTween(data.TweenIn, data.Tween),
		TweenOut = setupTween(data.TweenOut, data.Tween),

		Tweens = data.Tweens,

		ScreenGui = setupGui(data.ScreenGui, 1, part, timerOverrides),
		SurfaceGui = setupGui(data.SurfaceGui, 2, part, timerOverrides),
		BillboardGui = setupGui(data.BillboardGui, 3, part, timerOverrides),

		TargetParts = {},
		OriginalProperties = {},
		
		_update = false,

		OnActivate = data.OnActivate,
		OnDeactivate = data.OnDeactivate,

		TimerThread = false,

		Active = false,
		Destroyed = false,
	})
	
	for targetPart, config in pairs(data.TargetParts or {}) do
		packagedData.TargetParts[targetPart] = config
		packagedData.OriginalProperties[targetPart] = {}

		for property in pairs(config) do
			packagedData.OriginalProperties[targetPart][property] = targetPart[property]
		end
	end
	
	ObbyAPI:InitConnection(obby, part, "Touched", function(hit)
		if packagedData.Active or packagedData.Destroyed then
			return
		end
		
		if packagedData.Destroyed then
		    ObbyAPI:DisconnectConnection(obby, part.Id, tID)
		    return 
		end
		
		local partModel = hit:FindFirstAncestorOfClass("Model")
		
		if packagedData.ActivateOnPlayer then
	        if (partModel and partModel.Id) ~= PlayerService.Character.Id and not packagedData.ActivateOnPart then
	            return 
	        end
	    elseif packagedData.ActivateOnPart then
	        if (partModel and partModel.Id) == PlayerService.Character.Id and not packagedData.ActivateOnPlayer then
	            return
	        end
	    end

		self:Activate(obby, part, packagedData)
        packagedData._update = module.Update(obby, ObbyAPI:GetFromMem(obby, "Button", part.Id), part)
	end)
	
	return packagedData._update, part.Id
end

function module.Update(obby, cfg, part)
    return UpdateService.Register(function(dt, t)
        if not (cfg.Active or cfg.PropertyTweens) then
            cfg._update:Disconnect()
            return
        end
        
        if not (part and part.Parent) then
            cfg.Destroyed = true
            cfg._update:Disconnect()
            ObbyAPI:DisconnectConnections(obby, part.Id)
            
            return
        end
        
        cfg.PropertyTweens = updateTweens(cfg.PropertyTweens, t)

        if cfg.TimerThread and not cfg.TimerThread(t, false) then
            cfg.TimerThread = false
        end

        if cfg.Duration ~= 0 and cfg.ActivateTime and t - cfg.ActivateTime >= cfg.Duration then
            module:Deactivate(obby, part, cfg)
        end
    end)
end

function module:Activate(obby, part, data)
	if data.Active or data.Destroyed then
		return
	end

	data.Active = true
	data.ActivateTime = os.clock()

	initTargetTweens(data, false)
	data.TimerThread = executeGuis(data, data.ActivateTime)

	if data.OnActivate then
		data.OnActivate(obby, part, data)
	end
end

function module:Deactivate(obby, part, data)
	if not data.Active or data.Destroyed then
		return
	end

	data.Active = false
	data.ActivateTime = nil

	initTargetTweens(data, true)

	if data.OnDeactivate then
		data.OnDeactivate(obby, part, data)
	end
end

return module
