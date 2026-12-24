-- Counts the seconds in which the picture shows nothing (design/wild/CAMERA.md), four looks a second, for every spec that plays a film.
--   local eyes = require("../../../core/tests/BlindHelp")(c)     c = the ClientHarness
--   eyes.look(dt) after every step
--   eyes.seconds, eyes.all      blind seconds, seconds in all        eyes.why[name .. ": " .. reason] = seconds, eyes.first[the same] = when
--   eyes.walls("toon")          the things of a land are walls, when the spec runs without the client of mount (which says so itself)
--   eyes.good()                 fails with the list when more than one second in sixty is blind
return function(c)
	local EVERY = 0.25
	local eyes =
		{ seconds = 0, all = 0, why = {} :: { [string]: number }, first = {} :: { [string]: number } }
	local since = EVERY
	function eyes.look(dt: number)
		eyes.all += dt
		since += dt
		if since < EVERY then
			return
		end
		since -= EVERY
		local why, name = c.kernel.Core.Stage.Camera:Blind()
		if why then
			local key = tostring(name) .. ": " .. why
			eyes.seconds += EVERY
			eyes.why[key] = (eyes.why[key] or 0) + EVERY
			eyes.first[key] = eyes.first[key] or eyes.all
		end
	end
	function eyes.walls(id: string)
		local Solids = c:require(c.globals.game:GetService("ReplicatedStorage").Systems.Mount.Solids)
		local Land, solids = c.kernel:Get("Land"), Solids.new()
		for i, row in if Land.Rows then Land:Rows(id) else Land:All(id) do
			local shape = Solids.Shape(row.recipe)
			if shape and math.abs(row.pitch or 0) + math.abs(row.roll or 0) < 0.35 then
				local place, scale = Land:Place(row, 1), row.scale or 1
				local _, yaw = place:ToOrientation()
				solids:Set(
					id .. i,
					row.recipe,
					place.X,
					place.Y + shape.foot * scale,
					place.Z,
					yaw,
					scale,
					row
				)
			end
		end
		c.kernel.Core.Stage.Camera:Solids(function(from, way, far, fat, fn)
			solids:Cast(from, way, far, fat, fn)
		end)
	end
	function eyes.good()
		if eyes.seconds > math.max(eyes.all / 60, EVERY) then
			local list = {}
			for key, n in eyes.why do
				table.insert(list, string.format("%.2f s %s (first at %.1f s)", n, key, eyes.first[key]))
			end
			table.sort(list)
			error(
				string.format(
					"blind for %.1f of %.0f s: %s",
					eyes.seconds,
					eyes.all,
					table.concat(list, "; ")
				),
				2
			)
		end
	end
	return eyes
end
