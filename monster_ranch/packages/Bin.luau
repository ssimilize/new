--!strict
--[[
	Bin: the standard cleanup container. Put everything a system or object creates into one Bin and
	call Destroy() when it goes away; that is how this codebase avoids leaks.

	Accepts: RBXScriptConnection and Signal connections (Disconnect), Instances (Destroy), functions
	(called), threads (cancelled), and any table with Destroy or Disconnect. Items are cleaned in
	reverse order of adding. Memory: one array slot per item; Destroy() empties it, and the Bin can be
	reused afterwards. Remove(item) forgets an item without cleaning it, for one that ended by itself.

	local bin = Bin.new()
	bin:Add(part)   bin:Add(event:Connect(fn))   bin:Add(function() ... end)   bin:Destroy()
]]

export type Bin = {
	Add: <T>(self: Bin, item: T) -> T,
	Remove: (self: Bin, item: any) -> boolean,
	Destroy: (self: Bin) -> (),
	Count: (self: Bin) -> number,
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
		elseif type(item.Disconnect) == "function" then
			item:Disconnect()
		end
	end
end

function Bin.new(): Bin
	local items: { any } = {}
	local self = {} :: Bin

	function self:Add<T>(item: T): T
		local kind = typeof(item)
		assert(
			kind == "function"
				or kind == "thread"
				or kind == "table"
				or kind == "Instance"
				or kind == "RBXScriptConnection",
			"Bin:Add cannot clean a " .. kind
		)
		table.insert(items, item)
		return item
	end

	function self:Remove(item: any): boolean
		-- From the end: what is removed early was usually added late.
		for i = #items, 1, -1 do
			if items[i] == item then
				table.remove(items, i)
				return true
			end
		end
		return false
	end

	function self:Destroy()
		-- Clean newest first; an error in one item must not keep the rest alive.
		while #items > 0 do
			local item = table.remove(items)
			local ok, err = pcall(clean :: any, item)
			if not ok then
				warn("Bin: cleanup failed: " .. tostring(err))
			end
		end
	end

	function self:Count(): number
		return #items
	end

	return self
end

return Bin
