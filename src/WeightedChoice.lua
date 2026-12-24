-- Sample a value using non-negative relative weights.
-- Entries are a dense array of { value = ..., weight = ... }.
local WeightedChoice = {}

function WeightedChoice.pick(entries, rng)
	local total = 0
	for _, entry in ipairs(entries) do
		local weight = entry.weight
		assert(type(weight) == "number" and weight >= 0 and weight < math.huge, "invalid weight")
		assert(entry.value ~= nil, "entry value required")
		total += weight
	end
	assert(total < math.huge, "total weight too large")
	if total == 0 then return nil end

	-- Inject a Roblox Random or an object with NextNumber() for tests.
	local unit = rng and rng:NextNumber() or math.random()
	assert(unit >= 0 and unit <= 1, "invalid random sample")
	local target = unit * total
	local cumulative = 0
	local last
	for _, entry in ipairs(entries) do
		if entry.weight > 0 then
			last = entry.value
			cumulative += entry.weight
			if target < cumulative then return entry.value end
		end
	end
	-- Handles the inclusive upper endpoint and floating-point rounding.
	return last
end

return WeightedChoice
