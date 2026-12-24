-- Keyed cooldowns. Supply a clock (seconds) for deterministic tests.
local Cooldown = {}
Cooldown.__index = Cooldown

function Cooldown.new(duration, clock)
	assert(type(duration) == "number" and duration >= 0 and duration < math.huge, "invalid duration")
	return setmetatable({ duration = duration, clock = clock or os.clock, deadlines = {} }, Cooldown)
end

function Cooldown:remaining(key)
	local deadline = self.deadlines[key]
	if deadline == nil then return 0 end
	local remaining = deadline - self.clock()
	if remaining <= 0 then
		self.deadlines[key] = nil
		return 0
	end
	return remaining
end

function Cooldown:tryUse(key)
	assert(key ~= nil, "key required")
	if self:remaining(key) > 0 then return false end
	self.deadlines[key] = self.clock() + self.duration
	return true
end

function Cooldown:clear(key)
	self.deadlines[key] = nil
end

function Cooldown:prune()
	local now = self.clock()
	for key, deadline in pairs(self.deadlines) do
		if deadline <= now then self.deadlines[key] = nil end
	end
end

return Cooldown
