-- Own the lifetime of connections, instances and cleanup callbacks.
local Cleanup = {}
Cleanup.__index = Cleanup

local function dispose(item)
	local kind = typeof(item)
	if kind == "RBXScriptConnection" then
		item:Disconnect()
	elseif kind == "Instance" then
		item:Destroy()
	elseif type(item) == "function" then
		item()
	else
		error("unsupported cleanup item: " .. kind)
	end
end

function Cleanup.new()
	return setmetatable({ items = {}, destroyed = false }, Cleanup)
end

function Cleanup:add(item)
	local kind = typeof(item)
	assert(kind == "RBXScriptConnection" or kind == "Instance" or type(item) == "function", "unsupported cleanup item")
	if self.destroyed then
		dispose(item)
	else
		table.insert(self.items, item)
	end
	return item
end

function Cleanup:destroy()
	if self.destroyed then return {} end
	self.destroyed = true
	local errors = {}
	for index = #self.items, 1, -1 do
		local ok, err = pcall(dispose, self.items[index])
		if not ok then table.insert(errors, tostring(err)) end
	end
	table.clear(self.items)
	return errors
end

return Cleanup
