-- In-memory stack counts with a total item limit.
-- Use on the server for authoritative gameplay; persistence is not included.
local Inventory = {}
Inventory.__index = Inventory

local function validQuantity(n)
	return type(n) == "number" and n >= 0 and n < math.huge and n % 1 == 0 and n <= 9007199254740991
end

local function validate(id, amount)
	assert(type(id) == "string" and #id > 0, "item id required")
	assert(validQuantity(amount) and amount > 0, "positive integer amount required")
end

function Inventory.new(capacity)
	assert(validQuantity(capacity), "non-negative integer capacity required")
	return setmetatable({ capacity = capacity, size = 0, counts = {} }, Inventory)
end

function Inventory:count(id)
	return self.counts[id] or 0
end

function Inventory:add(id, amount)
	validate(id, amount)
	if amount > self.capacity - self.size then return false end
	self.counts[id] = self:count(id) + amount
	self.size += amount
	return true
end

function Inventory:remove(id, amount)
	validate(id, amount)
	local existing = self:count(id)
	if amount > existing then return false end
	local remaining = existing - amount
	self.counts[id] = remaining > 0 and remaining or nil
	self.size -= amount
	return true
end

function Inventory:snapshot()
	return table.clone(self.counts)
end

return Inventory
