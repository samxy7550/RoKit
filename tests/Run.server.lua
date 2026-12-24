-- Run only in the test place, not a production game.
local modules = game:GetService("ReplicatedStorage"):WaitForChild("RoKit")
local count = 0
local function test(name, run)
	local ok, err = pcall(run)
	assert(ok, name .. ": " .. tostring(err))
	count += 1
	print("PASS", name)
end

test("Cooldown expires and prunes", function()
	local now = 5
	local c = require(modules.Cooldown).new(3, function() return now end)
	assert(c:tryUse("a"))
	assert(not c:tryUse("a"))
	assert(c:tryUse("b"))
	assert(c:remaining("a") == 3)
	now = 8
	c:prune()
	assert(next(c.deadlines) == nil)
	assert(c:tryUse("a"))
	c:clear("a")
	assert(c:tryUse("a"))
end)

test("WeightedChoice boundaries", function()
	local w = require(modules.WeightedChoice)
	local entries = {{value = "never", weight = 0}, {value = "a", weight = 1}, {value = "b", weight = 3}}
	local rng = { NextNumber = function() return 0 end }
	assert(w.pick(entries, rng) == "a")
	rng.NextNumber = function() return 0.25 end
	assert(w.pick(entries, rng) == "b")
	rng.NextNumber = function() return 1 end
	assert(w.pick(entries, rng) == "b")
	assert(w.pick({}) == nil)
	assert(not pcall(w.pick, {{value = "x", weight = -1}}))
end)

test("Cleanup order, errors and repeat destruction", function()
	local c = require(modules.Cleanup).new()
	local calls = {}
	c:add(function() table.insert(calls, 1) end)
	c:add(function() error("test") end)
	c:add(function() table.insert(calls, 2) end)
	local errors = c:destroy()
	assert(#errors == 1 and #calls == 2 and calls[1] == 2 and calls[2] == 1)
	assert(#c:destroy() == 0)
	c:add(function() table.insert(calls, 3) end)
	assert(calls[3] == 3)
end)

test("Cleanup instance and connection", function()
	local c = require(modules.Cleanup).new()
	local event = Instance.new("BindableEvent")
	local connection = event.Event:Connect(function() end)
	c:add(event)
	c:add(connection)
	assert(#c:destroy() == 0)
	assert(not connection.Connected)
end)

test("Inventory capacity and snapshots", function()
	local i = require(modules.Inventory).new(5)
	assert(i:add("apple", 3))
	assert(not i:add("pear", 3))
	assert(i:add("pear", 2))
	assert(not i:remove("apple", 4))
	local copy = i:snapshot()
	copy.apple = 999
	assert(i:count("apple") == 3)
	assert(i:remove("apple", 3))
	assert(i:count("apple") == 0 and i.size == 2)
	assert(not pcall(function() i:add("apple", 0.5) end))
end)

test("NumberFormat suffixes and signs", function()
	local n = require(modules.NumberFormat)
	assert(n.compact(999) == "999")
	assert(n.compact(1000) == "1K")
	assert(n.compact(12500) == "12.5K")
	assert(n.compact(-1234567, 2) == "-1.23M")
	assert(n.compact(1999, 0) == "1K")
	assert(not pcall(n.compact, math.huge))
end)

print("RoKit: " .. count .. " test groups passed")
