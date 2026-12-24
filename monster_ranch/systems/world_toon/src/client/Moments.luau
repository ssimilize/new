--[[
	Moments of Toon Meadows, in the order in which a climb meets them. Everything follows the course clock (`since` =
	seconds until the flyer is there, negative before), so it is always in the right place when the flyer comes, also after
	a pause. 22 studs around the way stay free. Each of the three acts has two plays; the flight decides which one.
]]

local More = require(script.Parent.More)

type Any = any

local TAU = 2 * math.pi

-- Seven geese practise a ring in the air: a rainbow, seen from below, where white ones are only grey. Then somebody comes.
local GEESE = 7
local COATS = {
	Color3.fromRGB(255, 104, 116),
	Color3.fromRGB(255, 164, 66),
	Color3.fromRGB(255, 222, 84),
	Color3.fromRGB(134, 226, 112),
	Color3.fromRGB(98, 204, 255),
	Color3.fromRGB(158, 146, 255),
	Color3.fromRGB(255, 142, 214),
}
local geese = {
	name = "geese",
	at = 0.2,
	build = function(place: Any, _: Any, at: Any)
		at.data.flock = {}
		for index = 1, GEESE do
			local how = { scale = 1.25, shadow = false, colour = COATS[index] }
			at.data.flock[index] = {
				body = place:Put("toon/goose", at.cframe, how),
				left = place:Put("toon/goose_wing", at.cframe, how),
				right = place:Put("toon/goose_wing", at.cframe, how),
			}
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since > 3 or since < -7 then
			return
		end
		place:Say(at, since, -3, "honk", { volume = 0.6 })
		place:Say(at, since, -0.55, "honk", { pitch = 1.25 })
		place:Say(at, since, -0.35, "flap")
		local fright = math.max(0, since + 0.55)
		for index, goose in at.data.flock do
			local a = index / GEESE * TAU + beat * 0.16
			local wild = index * 2.4
			local radius = 25 + 3 * math.sin(beat * math.pi / 2) + 46 * fright
			-- In formation they fly around the ring; frightened ones tumble head over heels.
			local cframe = at.cframe
				* CFrame.Angles(0, 0, a)
				* CFrame.new(radius, 0, math.sin(wild) * 26 * fright)
				* CFrame.Angles(math.rad(-90) + fright * (5 + index % 3), 0, fright * wild)
			goose.body:PivotTo(cframe)
			local flap = math.sin((beat * (1 + math.min(fright, 1) * 3) + index * 0.2) * TAU) * 0.7
			goose.right:PivotTo(cframe * CFrame.new(2.2, 0.8, 0) * CFrame.Angles(0, 0, flap))
			goose.left:PivotTo(
				cframe * CFrame.new(-2.2, 0.8, 0) * CFrame.Angles(0, math.pi, 0) * CFrame.Angles(0, 0, flap)
			)
		end
	end,
}

-- The windmill whose nose is its hub. Its sails sweep over the way; when the flyer comes there is just a gap.
local ARM = 58 -- from the way to the hub
local mill = {
	name = "windmill",
	at = 0.5,
	build = function(place: Any, _: Any, at: Any)
		local look = at.cframe.LookVector
		local flat = Vector3.new(look.X, 0, look.Z).Unit
		-- Level, square to the way, on the side of the tower.
		local side = look:Cross(Vector3.yAxis).Unit
		if side:Dot(at.cframe.Position) > 0 then
			side = -side
		end
		local hub = at.cframe.Position + side * ARM
		-- No island stands in its way.
		for _, isle in place.Data.isles or {} do
			if (isle.at - hub).Magnitude < 100 then
				place:Clear(isle.at, 26)
			end
		end
		-- It bends down to whoever comes: its front looks along the way.
		at.data.hub = CFrame.lookAt(hub, hub + look:Lerp(flat, 0.15))
		place:Put("toon/mill", at.data.hub, {})
		at.data.sails = place:Put("toon/mill_sails", at.data.hub, { shadow = false })
	end,
	step = function(place: Any, at: Any, since: number)
		if since < 5 and since > -9 then
			-- A sail goes past the way every two seconds.
			place:Say(at, since, -3, "sweep")
			place:Say(at, since, -1, "sweep")
			place:Say(at, since, 1, "sweep")
			at.data.sails:PivotTo(
				at.data.hub * CFrame.new(0, 0, 4) * CFrame.Angles(0, 0, math.pi / 4 + since * math.pi / 4)
			)
		end
	end,
}

-- The washing of a giant. One flies in at a leg and out at the waist.
local laundry = {
	name = "underpants",
	at = 0.78,
	build = function(place: Any, _: Any, at: Any)
		at.data.pants = place:Put("toon/pants", at.cframe, { shadow = false })
		at.data.line = at.cframe * CFrame.new(31, 47, -30)
		place:Put("toon/laundry", at.data.line, { shadow = false })
		for side = -1, 1, 2 do
			place:Put(
				"toon/puffy",
				CFrame.new((at.data.line * CFrame.new(side * 92, 8, 0)).Position),
				{ shadow = false }
			)
		end
	end,
	step = function(place: Any, at: Any, since: number, beat: number)
		if since < 5 and since > -9 then
			place:Say(at, since, -1.4, "flap", { pitch = 0.7 })
			place:Say(at, since, 0, "bounce", { pitch = 0.7 })
			local wind = math.sin(beat * math.pi / 2)
			at.data.pants:PivotTo(
				at.cframe * CFrame.Angles(0.03 * wind, 0.04 * math.sin(beat * 1.1), 0.03 * wind)
			)
		end
	end,
}

-- ─── Which one ──────────────────────────────────────────────────────────────────────

-- Force = 1 or 2: always that one (specs and pictures).
local Moments = { Force = nil :: number? }

-- Every flight goes to another height; whoever watches from below sees the same as the flyer.
function Moments.Pick(way: Any, act: number, count: number): number
	local n = math.floor((way.Top or 0) * 997 + 0.5) + act * 5
	return (n * 31 // 7 + n) % count + 1
end

local function act(number: number, list: { Any }): Any
	local function choice(way: Any): Any
		return list[Moments.Force or Moments.Pick(way, number, #list)]
	end
	return {
		name = "act " .. number,
		at = function(way: Any): number
			return choice(way).at
		end,
		build = function(place: Any, way: Any, at: Any)
			at.data.play = choice(way)
			at.data.play.build(place, way, at)
		end,
		step = function(place: Any, at: Any, since: number, beat: number)
			at.data.play.step(place, at, since, beat)
		end,
	}
end

Moments.List = {
	act(1, { geese, More.sheep }),
	act(2, { mill, More.train }),
	act(3, { laundry, More.sunflowers }),
} :: { Any }

return Moments
