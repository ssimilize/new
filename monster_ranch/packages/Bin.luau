--!strict
--[[
	Bin: the standard cleanup container. Put everything a system or object creates into one Bin and
	call destroy() when it goes away; that is how this codebase avoids leaks.

	Accepts: RBXScriptConnection and Signal connections (Disconnect/disconnect), Instances
	(Destroy), functions (called), threads (cancelled), and any table with Destroy/destroy.
	Items are cleaned in reverse order of adding. Memory: one array slot per item; destroy()
	empties it, and the Bin can be reused afterwards.

	local bin = Bin.new()
	bin:add(part)   bin:add(event:Connect(fn))   bin:add(function() ... end)   bin:destroy()
]]

export type Bin = {
	add: <T>(self: Bin, item: T) -> T,
	destroy: (self: Bin) -> (),
	count: (self: Bin) -> number,
}

local Bin = {}

local function clean(item: any)
	local kind = typeof(item)
	if kind == "function" then
		item()
	elseif kind == "thread" then
		-- task.cancel in Roblox (also stops task.wait/task.delay threads); coroutine.close elsewhere.
		local cancel = if typeof(task) == "table" then task.cancel else coroutine.close
		pcall(cancel :: any, item)
	elseif kind == "RBXScriptConnection" then
		item:Disconnect()
	elseif kind == "Instance" then
		item:Destroy()
	elseif kind == "table" then
		if type(item.Destroy) == "function" then
			item:Destroy()
		elseif type(item.destroy) == "function" then
			item:destroy()
		elseif type(item.Disconnect) == "function" then
			item:Disconnect()
		elseif type(item.disconnect) == "function" then
			item:disconnect()
		end
	end
end

function Bin.new(): Bin
	local items: { any } = {}
	local self = {} :: Bin

	function self:add<T>(item: T): T
		local kind = typeof(item)
		assert(
			kind == "function"
				or kind == "thread"
				or kind == "table"
				or kind == "Instance"
				or kind == "RBXScriptConnection",
			"Bin:add cannot clean a " .. kind
		)
		table.insert(items, item)
		return item
	end

	function self:destroy()
		-- Clean newest first; an error in one item must not keep the rest alive.
		while #items > 0 do
			local item = table.remove(items)
			local ok, err = pcall(clean :: any, item)
			if not ok then
				warn("Bin: cleanup failed: " .. tostring(err))
			end
		end
	end

	function self:count(): number
		return #items
	end

	return self
end

return Bin
