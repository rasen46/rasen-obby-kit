local ObbyAPI
local UpdateService
local TweeningService
local TimerService
local UIService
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

local function isProperty(prop, target, breakScript)
	local ok, err = xpcall(function()
		target[prop] = target[prop]
	end, function(err)
		return tostring(err) or "error"
	end)

	if not ok and breakScript then
		error(err)
	end

	return ok
end

local module = {
	Packages = {
		ObbyAPI = false,
		UpdateService = false,
		TweeningService = false,
		TimerService = false,
		UIService = false,
		Constructors = false,
	},
}

function module.Init()
	ObbyAPI = module.Packages.ObbyAPI
	UpdateService = module.Packages.UpdateService
	TweeningService = module.Packages.TweeningService
	TimerService = module.Packages.TimerService
	UIService = module.Packages.UIService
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

	local targetProps, originals = {}, {}

	for prop, value in pairs(data.TargetProperties or {}) do
		if isProperty(prop, part) then
			targetProps[prop] = value
			originals[prop] = part[prop]
		else
			warn(`got unknown property: {prop}`)
		end
	end

	local packagedData = ObbyAPI:WriteToMem(obby, "OnTouch", part.Id, {
	    ActivateOnPlayer = def(data.ActivateOnPlayer, defaults.ActivateOnPlayer),
		ActivateOnPart = def(data.ActivateOnPart, defaults.ActivateOnPart),
		ActivateOnClick = def(data.ActivateOnClick, defaults.ActivateOnClick),
		ActivateOnKey = def(data.ActivateOnKey, defaults.ActivateOnKey),
		
		ActivateOnKeyDistance = def(data.ActivateOnKeyDistance, defaults.ActivateOnKeyDistance),
		
		Duration = def(data.Duration, defaults.Duration),

		TweenIn = setupTween(data.TweenIn, data.Tween),
		TweenOut = setupTween(data.TweenOut, data.Tween),

		Tweens = data.Tweens,

		ScreenGui = setupGui(data.ScreenGui, 1, part),
		SurfaceGui = setupGui(data.SurfaceGui, 2, part),
		BillboardGui = setupGui(data.BillboardGui, 3, part),
		
		TargetParts = { [part] = targetProps },
		OriginalProperties = { [part] = originals },

		OnActivate = data.OnActivate,
		OnDeactivate = data.OnDeactivate,

		TimerThread = false,
		_update = false,

		Active = false,
		Destroyed = false,
	})
	
	ObbyAPI:InitConnection(obby, part, "Touched", function(hit)
		if packagedData.Active or packagedData.Destroyed then
			return
		end
		if packagedData.Destroyed then
		    ObbyAPI:DisconnectConnection(obby, part.Id, tID)
		    return 
		end

		self:Activate(obby, part, packagedData)
		packagedData._update = module.Update(obby, ObbyAPI:GetFromMem(obby, "OnTouch", part.Id), part)
	end)
    
	return packagedData._update, part.Id
end

function module.Update(obby, cfg, part)
    return UpdateService.Register(function(dt, t)
		if not (cfg.Active or cfg.PropertyTweens) then
		    cfg._update:Disconnect()
			return
		end

		if not part or not part.Parent then
		    cfg.Destroyed = true
		    cfg._update:Disconnect()
		    ObbyAPI:DisconnectConnection(obby, part.Id, tID)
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
