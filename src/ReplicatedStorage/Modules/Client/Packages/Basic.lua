const module = {}

function module.def(value, fallback)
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

return module
