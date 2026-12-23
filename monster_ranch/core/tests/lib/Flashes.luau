--[[
	Flashes: counts what flashes while a world plays. The rule of the house: at most three a second over a large part of the
	picture, and none at all with reduced motion (Prefs.Motion off).

		local flashes = require("../../../core/tests/lib/Flashes")(c)      before the flight
		flashes.Step()                                                      after every frame
		local worst, all, what = flashes.Stop()       the most in one second, all of them, and what they were

	Counted: Fx:Flash, bursts and waves with a bright disc of LARGE studs or more, and every lamp (Neon part) that gets
	brighter by a tenth or more. Bursts in the same moment are one flash. What a picture shows is measured by tools/flashes.py.
]]
local LARGE = 12
local SAME = 0.1 -- seconds

return function(c)
	local Stage = c.kernel.Core.Stage
	local Effects, Curves = c:require(c.core.Stage.Effects), c:require(c.core.Stage.Curves)
	local fx, workspace = Stage.Fx, c.world.workspace
	local now, times, names, lamps, bright = 0, {}, {}, {}, {}
	local burst, flash = fx.Burst, fx.Flash

	local function light(name: string)
		if now - (times[#times] or -1) > SAME then
			table.insert(times, now)
			table.insert(names, string.format("%s %.1f", name, now))
		end
	end
	fx.Burst = function(self, name, where, options)
		for _, element in Effects[name] or {} do
			local size = 0
			for _, key in if type(element.size) == "table" then element.size else {} do
				size = math.max(size, if type(key) == "table" then key[2] else 0)
			end
			if element.see == Curves.FLASH and size * ((options or {}).size or 1) >= LARGE then
				light(name)
				break
			end
		end
		return burst(self, name, where, options)
	end
	fx.Flash = function(self, ...)
		light("flash")
		return flash(self, ...)
	end

	-- The most of a sorted list within one second.
	local function most(list: { number }): number
		local worst, from = 0, 1
		for index, at in list do
			while at - list[from] >= 1 do
				from += 1
			end
			worst = math.max(worst, index - from + 1)
		end
		return worst
	end

	local flashes = {}
	function flashes.Step(dt: number?)
		now += dt or 1 / 30
		for _, part in workspace:GetDescendants() do
			if part:IsA("BasePart") and part.Material == c.globals.Enum.Material.Neon then
				local colour = part.Color
				local value = (colour.R * 0.21 + colour.G * 0.72 + colour.B * 0.07) * (1 - part.Transparency)
				if bright[part] and value - bright[part] >= 0.1 then
					lamps[part] = lamps[part] or {}
					table.insert(lamps[part], now)
				end
				bright[part] = value
			end
		end
	end
	function flashes.Stop(): (number, number, string)
		fx.Burst, fx.Flash = burst, flash
		local worst, all = most(times), #times
		for part, list in lamps do
			worst = math.max(worst, most(list))
			all += #list
			table.insert(names, part:GetFullName() .. " x" .. #list)
		end
		return worst, all, table.concat(names, ", ")
	end
	return flashes
end
