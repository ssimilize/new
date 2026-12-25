--[[
	Places: how each workplace is put together, how it moves when somebody works there, and where everything lies around it. A place
	is a piece like those of decor (systems/decor World/Piece): walk into it and it plays, worked or not.

		Places.row(place) -> { id, world, size, parts, act }       for Home:Rows
		Places.of[place].strike(p, size)      one stroke of work: p = the piece; the worker's move meets it
		Places.of[place].move                 what the worker does for it (Critters: Do)
		Places.made(work id) -> row           a finished great one as a piece of the home      Places.TABLE   where a small one lies
		Places.picture(work id) -> { { recipe, at, move? } }      what one sees of a work, the body first: at = in the frame of the body
		Places.recipe(work id) -> the recipe of its body          Places.PARTS  what a picture has besides its body
		Places.swing(p)                        the net of a great hammock flies out
		Places.HEAPS                          where the goods lie, in the frame of the piece: one after the other
		Places.stand(size) -> x, z, turn      where the worker stands beside it
		p.State.pace                          0 nobody works, 1 a kitten .. 4 a hill: wheels turn with it
]]

local Works = require(game:GetService("ReplicatedStorage").Content.Works)

local V = Vector3.new
local TAU = 2 * math.pi

local Places = {}

-- Where somebody can sleep on a great one, in studs as it was drawn: roofs, cherries, the rim of a basket.
Places.TOP = {
	cake = 10,
	party = 9.7,
	pumpkin = 8.7,
	beanstalk = 8.6,
	bellows = 6.2,
	balloon = 9.2,
	spring = 7.4,
	bridge = 4.8,
	hammock = 1.6,
	island = 8,
	dinnerbell = 6.6,
	horn = 3.6,
}
-- Shapes that are not named after the work: the cap is the one the egg wears (its brim lies at y 1).
local BODIES: { [string]: any } = { cap = { recipe = "nest/cap", y = -1 } }
-- What a work has besides its body, as rows of a piece: { name, x, y, z, yaw, pitch, roll }. move = what it does by itself in a picture.
-- selene: allow(mixed_table)
Places.PARTS = {
	pinwheel = { { "top", 0, 2, 0.2, 0, 0, 0, recipe = "toon/made_pinwheel_top", move = "spin" } },
	invitation = {
		{ "wing", 1.2, 1.2, -0.08, 0, 0, 0, recipe = "toon/made_invitation_top", move = "flap" },
		{ "other", -1.2, 1.2, -0.08, 180, 0, 0, recipe = "toon/made_invitation_top", move = "flap" },
	},
	chest = { { "lid", 0, 3.75, -2.1, 0, -30, 0, recipe = "toon/made_chest_top" } },
	dinnerbell = { { "clapper", 0, 4.5, 0, 0, 0, 0, recipe = "toon/made_dinnerbell_top" } },
	hammock = { { "net", 0, 5.6, 0, 0, 0, 0, recipe = "toon/made_hammock_top" } },
} :: { [string]: { any } }
Places.TABLE = V(0.4, 0, 6.6)
-- In front on the right, low; the last two lie on top: then it is full, and looks it.
Places.HEAPS = { V(2.6, 0, 5.6), V(5.2, 0, 4.4), V(6.4, 0, 1.8), V(3.9, 1.25, 5.1), V(5.8, 1.25, 3.1) }

function Places.stand(size: number): (number, number, number)
	if size == 0 then
		return -3.4, 5, 150
	elseif size == 1 then
		return -9.5, 1.5, 100
	elseif size == 2 then
		return -7, -20, 20
	end
	return -10, -66, 10
end

local function part(place: string, name: string, x: number, y: number, z: number, tilt: number?): any
	-- selene: allow(mixed_table)
	return { name, x, y, z, 0, tilt or 0, 0, recipe = "toon/work_" .. place .. "_" .. name }
end

-- Turns by itself as quickly as somebody works; axis "y" or "z".
local function turning(name: string, axis: string, turns: number, still: number?)
	return function(p, dt)
		local want = still or 0
		if (p.State.pace or 0) > 0 then
			want = turns * (0.7 + 0.3 * p.State.pace)
		end
		local quick = p.State.quick or 0
		p.State.quick = math.max(0, quick - dt * 1.2)
		p.State.speed = (p.State.speed or 0) + (want + quick - (p.State.speed or 0)) * math.min(1, dt * 2)
		p.State.angle = ((p.State.angle or 0) + p.State.speed * dt * TAU) % TAU
		p:Shift(
			name,
			if axis == "y" then CFrame.Angles(0, p.State.angle, 0) else CFrame.Angles(0, 0, p.State.angle)
		)
	end
end

local function nod(p, power: number?)
	p:Kick("body", "fat", 0.1 * (power or 1))
	p:Kick("body", "tilt", 3 * (power or 1))
end

local of: { [string]: any } = {
	garden = {
		move = "hop",
		icon = "leaf",
		parts = { part("garden", "plants", 0, 2.7, 0) },
		strike = function(p, size)
			nod(p)
			p:Kick("plants", "fat", 0.45)
			p:Kick("plants", "up", 0.9)
			p:Burst("petals", V(0, 3.6, 0), { size = 1 + 0.3 * size })
			p:Sound("pop", 1.1, 0.6)
		end,
		idle = { plants = { breathe = 0.03, period = 3 } },
	},
	mill = {
		move = "shake",
		icon = "turn",
		parts = { part("mill", "sails", 0, 8.2, 2.5) },
		step = turning("sails", "z", 0.22, 0.03),
		strike = function(p, size)
			p.State.quick = 1.6 + 0.4 * size
			nod(p, 0.7)
			p:Burst("dust", V(0, 1.4, 3.8), { size = 0.9 + 0.2 * size })
			p:Sound("whoosh", 1, 0.6)
		end,
	},
	fetch = {
		move = "trick",
		icon = "lasso",
		parts = { part("fetch", "rope", 0.2, 6.8, -1) },
		strike = function(p)
			-- The rope flies out over the lawn and comes back.
			p:Run(1, function(share)
				local out = math.sin(share * math.pi)
				p:Shift(
					"rope",
					CFrame.new(0, 1.5 * out, 9 * out) * CFrame.Angles(-1.4 * out, share * TAU * 2, 0)
				)
			end, function()
				p:Shift("rope", nil)
				nod(p, 1.4)
				p:Burst("dust", V(1.6, 2.6, 0.4), { size = 1 })
			end)
			p:Sound("whoosh", 1.3, 0.6)
		end,
		idle = { rope = { swing = 9, period = 3.2 } },
	},
	collector = {
		move = "stretch",
		icon = "star",
		parts = { part("collector", "swirl", 0, 6.7, 1.5, -42) },
		step = turning("swirl", "z", 0.5, 0.08),
		strike = function(p, size)
			p.State.quick = 2.5
			for index = 1, 3 do
				p:After(index * 0.12, function()
					p:Throw("toon/good_star", {
						from = p:Out(p:Spot(-7 + 5 * index, 13, 9)),
						to = p:Out(p:Spot(0, 6.4, 1)),
						height = 1,
						seconds = 0.6,
						spin = 2,
						scale = 0.35,
					})
				end)
			end
			p:After(0.75, function()
				p:Kick("body", "fat", -0.12)
				p:Burst("sparkle", V(0, 7, 1.6), { size = 1 + 0.3 * size })
				p:Sound("gulp", 1, 0.7)
			end)
		end,
	},
	post = {
		move = "hop",
		icon = "heart",
		parts = { part("post", "parcel", 3.4, 4.4, 0.6) },
		strike = function(p)
			p:Kick("body", "fat", -0.14)
			p:After(0.18, function()
				p:Kick("body", "up", 0.8)
				p:Sound("pop", 0.9, 0.7)
			end)
			p:Run(2.4, function(share)
				p:Shift("parcel", CFrame.new(2 * share, 9 * share ^ 1.6, 0) * CFrame.Angles(0, share * 3, 0))
			end, function()
				p:Shift("parcel", nil)
				p:Kick("parcel", "fat", 0.5)
			end)
		end,
		idle = { parcel = { bob = 0.35, sway = 4, period = 3.4 } },
	},
	oven = {
		move = "roll",
		icon = "flame",
		parts = { part("oven", "fire", 0, 0.75, 4.35) },
		strike = function(p, size)
			p:Kick("fire", "fat", 0.7)
			p:Kick("body", "fat", 0.14)
			p:Burst("smoke", V(1.7, 8, -1.4), { size = 1 + 0.3 * size })
			p:Sound("whoosh", 0.7, 0.6)
			p:After(0.5, function()
				p:Sound("bell", 1.3, 0.5)
			end)
		end,
		idle = { fire = { breathe = 0.1, period = 0.7 } },
	},
	press = {
		move = "jump",
		icon = "hammer",
		parts = { part("press", "stamp", 0, 3.5, 0) },
		strike = function(p, size)
			p:Run(0.75, function(share)
				local y = if share < 0.55
					then 0.6 * (share / 0.55)
					elseif share < 0.68 then 0.6 - 2 * (share - 0.55) / 0.13
					else -1.4 + 1.4 * (share - 0.68) / 0.32
				p:Shift("stamp", CFrame.new(0, y, 0))
			end, function()
				p:Shift("stamp", nil)
			end)
			p:After(0.5, function()
				p:Kick("stamp", "fat", -0.25)
				p:Kick("all", "up", 0.35)
				p:Burst("dust", V(0, 2, 2), { size = 1 + 0.3 * size })
				p:Sound("land", 0.8, 0.8)
				p:Shake(0.05)
			end)
		end,
		idle = { stamp = { bob = 0.12, period = 2.8 } },
	},
	dye = {
		move = "wave",
		icon = "drop",
		parts = { part("dye", "soup", 0, 3.35, 0), part("dye", "paddle", 1.6, 3.4, -0.4) },
		step = function(p, dt)
			local pace = p.State.pace or 0
			local quick = p.State.quick or 0
			p.State.quick = math.max(0, quick - dt * 0.8)
			p.State.angle = (p.State.angle or 0) + dt * (0.5 * pace + 5 * quick)
			local a = p.State.angle
			p:Shift(
				"paddle",
				CFrame.new(1.4 * math.cos(a) - 1.4, 0, 1.4 * math.sin(a))
					* CFrame.Angles(0.2 * math.sin(a), 0, -0.2 * math.cos(a))
			)
			p:Shift("soup", CFrame.Angles(0, -a * 0.4, 0))
		end,
		strike = function(p)
			p.State.quick = 1.4
			p.State.hue = ((p.State.hue or 0) + 0.17) % 1
			p:Glow("soup", Color3.fromHSV(p.State.hue, 0.5, 1))
			p:Kick("soup", "fat", 0.5)
			p:Burst("splash", V(0, 4, 0), { size = 1.2 })
			p:Sound("splash", 1.1, 0.5)
		end,
		start = function(p)
			p:Glow("soup", Color3.fromHSV(0.78, 0.5, 1))
		end,
	},
	rain = {
		move = "wave",
		icon = "cloud",
		parts = { part("rain", "cloud", 0, 6.4, 0) },
		strike = function(p, size)
			p:Kick("cloud", "fat", -0.35)
			for index = 0, 4 do
				p:After(index * 0.16, function()
					p:Burst("splash", V(-2 + index, 5, 0.4 * (index % 2)), { size = 0.6 + 0.2 * size })
				end)
			end
			p:Sound("splash", 1.4, 0.4)
		end,
		idle = { cloud = { bob = 0.3, sway = 3, period = 4 } },
	},
	dynamo = {
		move = "hop",
		icon = "bolt",
		parts = { part("dynamo", "wheel", 0, 4.1, 0), part("dynamo", "bulb", 4.6, 4.2, 0) },
		step = turning("wheel", "z", 0.45, 0),
		strike = function(p)
			p.State.quick = 1.2
			p:Kick("bulb", "fat", 0.35)
			p:Burst("sparkle", V(4.6, 6, 0), { size = 1.2 })
			p:Sound("charge", 1.2, 0.4)
		end,
	},
	copier = {
		move = "peek",
		icon = "twin",
		parts = { part("copier", "light", 0, 4.75, 0) },
		strike = function(p)
			nod(p, 1.5)
			p:Kick("light", "fat", 0.5)
			for side = -1, 1, 2 do
				p:After(0.4, function()
					p:Burst("sparkle", V(4.4, 1.2, side * 0.95), { size = 0.7 })
				end)
			end
			p:Sound("pop", 0.8, 0.6)
			p:After(0.16, function()
				p:Sound("pop", 0.8, 0.6)
			end)
		end,
		idle = { light = { breathe = 0.05, period = 2 } },
	},
	tower = {
		move = "proud",
		icon = "sound",
		parts = { part("tower", "horn", 0, 8, 0) },
		step = function(p, dt)
			p.State.angle = (p.State.angle or 0) + dt * (0.12 + 0.1 * (p.State.pace or 0))
			p:Shift("horn", CFrame.Angles(0, 0.9 * math.sin(p.State.angle), 0))
		end,
		strike = function(p, size)
			p:Kick("horn", "fat", 0.35)
			p:Kick("horn", "tilt", -8)
			p:Burst("stars", V(0, 9, 2.4), { size = 1 + 0.3 * size })
		end,
	},
}
Places.of = of

local rows: { [string]: any } = {}

function Places.row(place: string): any
	local mine = of[place]
	if not mine then
		return nil
	end
	if not rows[place] then
		-- selene: allow(mixed_table)
		local parts = { { "body", 0, 0, 0, recipe = "toon/work_" .. place } }
		table.move(mine.parts, 1, #mine.parts, 2, parts)
		rows[place] = {
			id = "work_" .. place,
			world = "toon",
			size = 5,
			parts = parts,
			act = {
				idle = mine.idle,
				start = mine.start,
				step = mine.step,
				touch = function(p)
					p:Busy(1)
					mine.strike(p, 0)
				end,
			},
		}
	end
	return rows[place]
end

function Places.recipe(id: string): string
	local other = BODIES[id]
	return if other then other.recipe else "toon/made_" .. id
end

function Places.picture(id: string): { any }
	local other = BODIES[id]
	local list: { any } =
		{ { recipe = Places.recipe(id), at = CFrame.new(0, if other then other.y else 0, 0) } }
	for _, part in Places.PARTS[id] or {} do
		local turned = CFrame.fromEulerAnglesYXZ(math.rad(part[6]), math.rad(part[5]), math.rad(part[7]))
		table.insert(
			list,
			{ recipe = part.recipe, at = CFrame.new(part[2], part[3], part[4]) * turned, move = part.move }
		)
	end
	return list
end

function Places.swing(p: any)
	p:Busy(1.6)
	p:Run(1.6, function(share)
		p:Shift("net", CFrame.Angles(0.8 * math.sin(share * TAU * 2) * (1 - share), 0, 0))
	end, function()
		p:Shift("net", nil)
	end)
	p:Sound("whoosh", 0.8, 0.5)
end

-- What a great one does in the yard. An island keeps still: whatever home has put on it does not move with its breath.
local ACTS: { [string]: any } = {
	chest = {
		idle = { lid = { swing = 3, period = 4.2 } },
		touch = function(p) -- it is a beast: it snaps
			p:Busy(1)
			p:Run(1, function(share)
				p:Shift(
					"lid",
					CFrame.Angles(-0.7 * math.abs(math.sin(share * TAU * 1.5)) * (1 - share), 0, 0)
				)
			end, function()
				p:Shift("lid", nil)
			end)
			p:Burst("stars", V(0, 5, 2), { size = 1.2 })
			p:Sound("gulp", 0.8, 0.8)
		end,
	},
	camp = {
		idle = { body = { breathe = 0.015, period = 5 } },
		touch = function(p)
			p:Busy(1)
			nod(p, 1)
			p:Burst("dust", V(0, 1, 0), { size = 2 })
			p:Sound("pop", 0.7, 0.7)
		end,
	},
	dinnerbell = {
		idle = { clapper = { swing = 7, period = 3.6 } },
		touch = function(p)
			p:Busy(1.4)
			p:Run(1.4, function(share)
				p:Shift("clapper", CFrame.Angles(0, 0, 0.6 * math.sin(share * TAU * 3) * (1 - share)))
			end, function()
				p:Shift("clapper", nil)
			end)
			p:Burst("stars", V(0, 7, 2), { size = 1.4 })
			p:Sound("bell", 0.6, 0.8)
		end,
	},
	horn = {
		idle = { body = { breathe = 0.012, period = 3 } },
		touch = function(p)
			p:Busy(1)
			nod(p, 1)
			p:Burst("stars", V(4.6, 6.5, 0), { size = 2 })
			p:Sound("charge", 0.5, 0.8)
		end,
	},
	hammock = {
		idle = { net = { nod = 9, period = 3.8 } },
		touch = function(p)
			Places.swing(p)
		end,
	},
	fountain = {
		idle = { body = { breathe = 0.02, period = 1.6 } },
		touch = function(p)
			p:Busy(1)
			p:Kick("body", "fat", 0.12)
			p:Burst("splash", V(0, 9, 0), { size = 2 })
			p:Sound("splash", 0.9, 0.7)
		end,
	},
	island = {
		idle = {},
		touch = function(p)
			p:Busy(1)
			p:Burst("sparkle", V(0, 9, 0), { size = 1.4 })
			p:Sound("pop", 0.9, 0.6)
		end,
	},
}

-- A great one: its picture as it was made, and what turns on it by itself.
function Places.made(id: string): any
	local name = "made_" .. id
	if not Works.ById[id] then
		return nil
	end
	if not rows[name] then
		-- selene: allow(mixed_table)
		local parts = { { "body", 0, 0, 0, recipe = "toon/" .. name } }
		for _, part in Places.PARTS[id] or {} do
			table.insert(parts, part)
		end
		rows[name] = {
			id = name,
			world = "toon",
			size = 6,
			parts = parts,
			act = ACTS[id] or {
				idle = { body = { breathe = 0.012, period = 4 } },
				touch = function(p)
					p:Busy(1)
					nod(p, 0.8)
					p:Burst("sparkle", V(0, 8, 0), { size = 1.4 })
					p:Sound("pop", 0.9, 0.6)
				end,
			},
		}
	end
	return rows[name]
end

return Places
