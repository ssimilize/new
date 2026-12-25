--!strict
--[[
	Providers: how other systems change a number without anyone editing your rules. The system that
	owns the number publishes a Register function in its API; the others give it a function.

		local starBonus = Providers.new("StarBonus")                      -- in the owner
		function Seesaw:RegisterStarBonus(name, fn) return starBonus:Register(name, fn) end
		local bonus = starBonus:Sum(player)                               -- 0 when nobody registered

		ctx:GetSystem("Seesaw"):RegisterStarBonus("Weather", function(player) return 0.1 end)

	Register returns a function that removes the provider again. Sum starts at 0, Product at 1, List
	collects every answer that is not nil; all three ask in the order of registering. A provider that
	fails, or gives Sum or Product something that is not a finite number, is reported once and counts
	as neutral, so one broken system can never break the number for everybody.
]]

export type Providers = {
	Register: (self: Providers, name: string, fn: (...any) -> any) -> () -> (),
	Sum: (self: Providers, ...any) -> number,
	Product: (self: Providers, ...any) -> number,
	List: (self: Providers, ...any) -> { any },
}

type Entry = { name: string, fn: (...any) -> any, reported: boolean }

local Trace = require(script.Parent.Trace)

local Providers = {}

function Providers.new(label: string): Providers
	local entries: { Entry } = {}
	local self = {} :: Providers

	local function report(entry: Entry, problem: string)
		if not entry.reported then
			entry.reported = true
			warn(string.format("[Providers] %s: provider %s %s", label, entry.name, problem))
		end
	end

	-- Calls each provider; `use` gets every answer of a provider that did not fail.
	local function each(use: (Entry, any) -> (), ...: any)
		for _, entry in table.clone(entries) do
			local ok, value = xpcall(entry.fn, Trace, ...)
			if ok then
				use(entry, value)
			else
				report(entry, "failed: " .. tostring(value))
			end
		end
	end

	local function finite(entry: Entry, value: any): boolean
		if type(value) == "number" and value == value and math.abs(value) ~= math.huge then
			return true
		end
		report(entry, "gave " .. tostring(value) .. " where a number is needed")
		return false
	end

	function self:Register(name: string, fn: (...any) -> any): () -> ()
		assert(type(name) == "string" and type(fn) == "function", label .. ":Register(name, fn)")
		for _, entry in entries do
			assert(entry.name ~= name, string.format("%s: provider %s is registered twice", label, name))
		end
		local entry: Entry = { name = name, fn = fn, reported = false }
		table.insert(entries, entry)
		return function()
			local i = table.find(entries, entry)
			if i then
				table.remove(entries, i)
			end
		end
	end

	function self:Sum(...: any): number
		local total = 0
		each(function(entry, value)
			if finite(entry, value) then
				total += value
			end
		end, ...)
		return total
	end

	function self:Product(...: any): number
		local total = 1
		each(function(entry, value)
			if finite(entry, value) then
				total *= value
			end
		end, ...)
		return total
	end

	function self:List(...: any): { any }
		local list = {}
		each(function(_, value)
			if value ~= nil then
				table.insert(list, value)
			end
		end, ...)
		return list
	end

	return self
end

return Providers
