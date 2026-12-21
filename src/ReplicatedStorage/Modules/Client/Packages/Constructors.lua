const module = {}

local defaults = {
	Tweens = {
		Duration = 0.2,
		EasingDirection = "out",
		EasingExponent = 2,
		Settings = {
			ApplyNonFloatsNow = false,
		},
	},
}

local function def(value, fallback)
	if value == nil then
		return fallback
	end

	return value
end

function module.merge(t, override)
	local r = table.clone(t)

	if override then
		for i, v in pairs(override) do
			r[i] = v
		end
	end

	return r
end

function module.setupTween(settings, shared, fallback, defCfg)
	settings = settings or {}
	shared = shared or {}
	fallback = fallback or {}

	local cDef = defCfg or defaults.Tweens

	return {
		Duration = def(settings.Duration, def(shared.Duration, def(fallback.Duration, cDef.Duration))),
		EasingDirection = def(
			settings.EasingDirection,
			def(shared.EasingDirection, def(fallback.EasingDirection, cDef.EasingDirection))
		),
		
		EasingExponent = def(settings.EasingExponent, def(shared.EasingExponent, cDef.EasingExponent)),
		EasingStyle = def(settings.EasingStyle, fallback.EasingStyle),
		Settings = def(settings.Settings, fallback.Settings),
	}
end

module.def = def

return module
