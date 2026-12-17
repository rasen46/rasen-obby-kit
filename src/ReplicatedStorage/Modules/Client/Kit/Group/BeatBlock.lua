<<<<<<< HEAD
local ObbyAPI
local UpdateService
local TweeningService

local floor = math.floor
local min = math.min

local module = {
	Packages = {
		ObbyAPI = false,
		UpdateService = false,
		TweeningService = false,
	},
}

function module.Init()
	ObbyAPI = module.Packages.ObbyAPI
	UpdateService = module.Packages.UpdateService
	TweeningService = module.Packages.TweeningService
end

local function clearTweens(tweens, part, properties)
	local partTweens = tweens[part]

	if not partTweens then
		return
	end

	for property in pairs(properties) do
		partTweens[property] = nil
	end

	if not next(partTweens) then
		tweens[part] = nil
	end
end

local function tweenParts(data, parts, propertyData, index)
	if not parts then
		return
	end

	local defaults = propertyData.Default
	local overrides = propertyData[index]
	local tweens = data._tweens

	for i = 1, #parts do
		local part = parts[i]
		local partOverrides = overrides and overrides[part]
		local properties = {}

		if defaults then
			for property, value in pairs(defaults) do
				if property ~= "Tween" then
					properties[property] = value
				end
			end
		end

		if partOverrides then
			for property, value in pairs(partOverrides) do
				if property ~= "Tween" then
					properties[property] = value
				end
			end
		end

		if not next(properties) then
			continue
		end

		clearTweens(tweens, part, properties)

		local tweenConfig = partOverrides and partOverrides.Tween or (defaults and defaults.Tween)
		local duration = tweenConfig and tweenConfig.Duration

		if not duration or duration <= 0 then
			for property, value in pairs(properties) do
				part[property] = value
			end

			continue
		end

		local easing = TweeningService.makeEase(tweenConfig.EasingDirection, tweenConfig.EasingExponent)
		local partTweens = {}

		for property, target in pairs(properties) do
			local current = part[property]

			if typeof(current) == typeof(target) and TweeningService.lerp(current, target, 0) ~= false then
				partTweens[property] = {
					Start = current,
					Target = target,
					Elapsed = 0,
					Duration = duration,
					Easing = easing,
				}
			else
				part[property] = target
			end
		end

		if next(partTweens) then
			tweens[part] = tweens[part] or {}

			for property, tween in pairs(partTweens) do
				tweens[part][property] = tween
			end
		end
	end
end

local function updateTweens(data, dt)
	local tweens = data._tweens

	for part, partTweens in pairs(tweens) do
		for property, tween in pairs(partTweens) do
			local elapsed = tween.Elapsed + dt
			tween.Elapsed = elapsed

			local alpha = min(elapsed / tween.Duration, 1)
			local newAlpha = tween.Easing(alpha)
			local value = TweeningService.lerp(tween.Start, tween.Target, newAlpha)

			if value ~= false then
				part[property] = value
			end

			if alpha >= 1 then
				part[property] = tween.Target
				partTweens[property] = nil
			end
		end

		if not next(partTweens) then
			tweens[part] = nil
		end
	end
end

local function applyBeat(data, index, active)
	tweenParts(data, data.BeatBlocks[index], active and data.ActiveBeatBlocks or data.InactiveBeatBlocks, index)
end

function module:Execute(obby, groupName, groupData)
	if not groupData then
		error(`got nil for groupData in {groupName} (BeatBlock), breaking from thread`)
	elseif type(groupData.BeatInterval) ~= "number" and groupData.BeatInterval <= 0 then
		error(
			`got an invalid type (should be datatype 'number/float/integer') for BeatInterval in {groupName} (BeatBlock), breaking from thread`
		)
	elseif type(groupData.BeatBlocks) ~= "table" then
		error(
			`got invalid type (should be datatype 'table') for BeatBlocks in {groupName} (BeatBlock), breaking from thread`
		)
	end

	local packagedData = ObbyAPI:WriteToMem(obby, "BeatBlocks", groupName, {
		BeatInterval = groupData.BeatInterval,
		BeatBlocks = groupData.BeatBlocks,

		ActiveBeatBlocks = groupData.ActiveBeatBlocks or {},
		InactiveBeatBlocks = groupData.InactiveBeatBlocks or {},

		_elapsed = 0,
		_index = 1,
		_tweens = {},
	})

	applyBeat(packagedData, 1, true)
	
	return UpdateService.Register(function(dt)
		updateTweens(packagedData, dt)

		packagedData._elapsed += dt

		local bCount = if next(packagedData.BeatBlocks) then #packagedData.BeatBlocks else false
		local interval = packagedData.BeatInterval

		if not bCount or packagedData._elapsed < interval then
			return
		end

		local bPassed = floor(packagedData._elapsed / interval)
		local cIndex = packagedData._index
		local nIndex = ((cIndex - 1 + bPassed) % bCount) + 1

		packagedData._elapsed -= bPassed * interval

		if cIndex == nIndex then
			return
		end

		packagedData._index = nIndex

		applyBeat(packagedData, cIndex, false)
		applyBeat(packagedData, nIndex, true)
	end)
end

return module
=======
local ObbyAPI
local UpdateService
local TweeningService

local floor = math.floor
local min = math.min

local module = {
	Packages = {
		ObbyAPI = false,
		UpdateService = false,
		TweeningService = false,
	},
}

function module.Init()
	ObbyAPI = module.Packages.ObbyAPI
	UpdateService = module.Packages.UpdateService
	TweeningService = module.Packages.TweeningService
end

local function clearTweens(tweens, part, properties)
	local partTweens = tweens[part]

	if not partTweens then
		return
	end

	for property in pairs(properties) do
		partTweens[property] = nil
	end

	if not next(partTweens) then
		tweens[part] = nil
	end
end

local function tweenParts(data, parts, propertyData, index)
	if not parts then
		return
	end

	local defaults = propertyData.Default
	local overrides = propertyData[index]
	local tweens = data._tweens

	for i = 1, #parts do
		local part = parts[i]
		local partOverrides = overrides and overrides[part]
		local properties = {}

		if defaults then
			for property, value in pairs(defaults) do
				if property ~= "Tween" then
					properties[property] = value
				end
			end
		end

		if partOverrides then
			for property, value in pairs(partOverrides) do
				if property ~= "Tween" then
					properties[property] = value
				end
			end
		end

		if not next(properties) then
			continue
		end

		clearTweens(tweens, part, properties)

		local tweenConfig = partOverrides and partOverrides.Tween or (defaults and defaults.Tween)
		local duration = tweenConfig and tweenConfig.Duration

		if not duration or duration <= 0 then
			for property, value in pairs(properties) do
				part[property] = value
			end

			continue
		end

		local easing = TweeningService.makeEase(tweenConfig.EasingDirection, tweenConfig.EasingExponent)
		local partTweens = {}

		for property, target in pairs(properties) do
			local current = part[property]

			if typeof(current) == typeof(target) and TweeningService.lerp(current, target, 0) ~= false then
				partTweens[property] = {
					Start = current,
					Target = target,
					Elapsed = 0,
					Duration = duration,
					Easing = easing,
				}
			else
				part[property] = target
			end
		end

		if next(partTweens) then
			tweens[part] = tweens[part] or {}

			for property, tween in pairs(partTweens) do
				tweens[part][property] = tween
			end
		end
	end
end

local function updateTweens(data, dt)
	local tweens = data._tweens

	for part, partTweens in pairs(tweens) do
		for property, tween in pairs(partTweens) do
			local elapsed = tween.Elapsed + dt
			tween.Elapsed = elapsed

			local alpha = min(elapsed / tween.Duration, 1)
			local newAlpha = tween.Easing(alpha)
			local value = TweeningService.lerp(tween.Start, tween.Target, newAlpha)

			if value ~= false then
				part[property] = value
			end

			if alpha >= 1 then
				part[property] = tween.Target
				partTweens[property] = nil
			end
		end

		if not next(partTweens) then
			tweens[part] = nil
		end
	end
end

local function applyBeat(data, index, active)
	tweenParts(data, data.BeatBlocks[index], active and data.ActiveBeatBlocks or data.InactiveBeatBlocks, index)
end

function module:Execute(obby, groupName, groupData)
	if not groupData then
		error(`got nil for groupData in {groupName} (BeatBlock), breaking from thread`)
	elseif type(groupData.BeatInterval) ~= "number" and groupData.BeatInterval <= 0 then
		error(
			`got an invalid type (should be datatype 'number/float/integer') for BeatInterval in {groupName} (BeatBlock), breaking from thread`
		)
	elseif type(groupData.BeatBlocks) ~= "table" then
		error(
			`got invalid type (should be datatype 'table') for BeatBlocks in {groupName} (BeatBlock), breaking from thread`
		)
	end

	local packagedData = ObbyAPI:WriteToMem(obby, "BeatBlocks", groupName, {
		BeatInterval = groupData.BeatInterval,
		BeatBlocks = groupData.BeatBlocks,

		ActiveBeatBlocks = groupData.ActiveBeatBlocks or {},
		InactiveBeatBlocks = groupData.InactiveBeatBlocks or {},

		_elapsed = 0,
		_index = 1,
		_tweens = {},
	})

	applyBeat(packagedData, 1, true)

	UpdateService.Register(function(dt)
		updateTweens(packagedData, dt)

		packagedData._elapsed += dt

		local bCount = if next(packagedData.BeatBlocks) then #packagedData.BeatBlocks else false
		local interval = packagedData.BeatInterval

		if not bCount or packagedData._elapsed < interval then
			return
		end

		local bPassed = floor(packagedData._elapsed / interval)
		local cIndex = packagedData._index
		local nIndex = ((cIndex - 1 + bPassed) % bCount) + 1

		packagedData._elapsed -= bPassed * interval

		if cIndex == nIndex then
			return
		end

		packagedData._index = nIndex

		applyBeat(packagedData, cIndex, false)
		applyBeat(packagedData, nIndex, true)
	end)

	return packagedData
end

return module
>>>>>>> 5ab01a7168fe832a19181abf922d5405710b73cd
