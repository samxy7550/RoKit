-- Compact display for HUD counters. Truncates rather than exaggerating totals.
local NumberFormat = {}
local UNITS = { "", "K", "M", "B", "T", "Qa", "Qi" }

function NumberFormat.compact(value, decimals)
	decimals = decimals == nil and 1 or decimals
	assert(type(value) == "number" and value == value and math.abs(value) < math.huge, "finite number required")
	assert(type(decimals) == "number" and decimals % 1 == 0 and decimals >= 0 and decimals <= 3, "decimals must be 0-3")
	local sign = value < 0 and "-" or ""
	local n = math.abs(value)
	local index = 1
	while n >= 1000 and index < #UNITS do
		n /= 1000
		index += 1
	end
	if index == 1 then return sign .. tostring(math.floor(n)) end
	-- For values beyond the largest suffix, avoid unsafe intermediate rounding.
	if n >= 1000 then return string.format("%.3g", value) end
	local factor = 10 ^ decimals
	local display = string.format("%." .. decimals .. "f", math.floor(n * factor) / factor)
	if decimals > 0 then
		display = display:gsub("0+$", ""):gsub("%.$", "")
	end
	return sign .. display .. UNITS[index]
end

return NumberFormat
