--!strict
--[[
	Over: places that have a weather of their own, whatever their land has: a small cloud over one meadow, a corner where it is always golden.
	Whoever makes such a place says it on both sides (Land:Over); Land:WeatherAt and the sky over the eye ask here first.

	  Over.new() -> over
	  over:Set(name, fn | nil)     fn(x, z) -> coat | "clear" | nil | false     nothing or false: not my place. Setting a name again replaces
	                               it where it stands; nil takes it away
	  over:At(x, z) -> coat | "clear" | nil      who came first is asked first
]]

export type Ask = (x: number, z: number) -> (string | boolean)?

local Over = {}
Over.__index = Over

function Over.new()
	return setmetatable({ _list = {} :: { { name: string, ask: Ask } } }, Over)
end

export type Over = typeof(Over.new())

function Over.Set(self: Over, name: string, ask: Ask?)
	for i, one in self._list do
		if one.name == name then
			if ask then
				one.ask = ask
			else
				table.remove(self._list, i)
			end
			return
		end
	end
	if ask then
		table.insert(self._list, { name = name, ask = ask })
	end
end

function Over.At(self: Over, x: number, z: number): string?
	for _, one in self._list do
		local coat = one.ask(x, z)
		if type(coat) == "string" then
			return coat
		end
	end
	return nil
end

return Over
