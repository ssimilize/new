-- What the things of Sneezy Spring do: everybody has just woken up, and everybody's nose itches.
local Kit = require(script.Parent.Kit)

local V = Vector3.new
local TAU = 2 * math.pi
local BLUSH = Color3.fromRGB(255, 150, 190)

local function smooth(x: number): number
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

-- A spot of a part, in the frame of the piece: for bursts.
local function on(p, name, x, y, z): Vector3
	return p.At:PointToObjectSpace((p:Frame(name) * CFrame.new(x, y, z)).Position)
end

-- Several parts go together, as if they were one: `way` is in the frame of the piece.
local function carry(p, names: { string }, way: CFrame?)
	for _, name in names do
		local rest = p.parts[name].rest
		p:Shift(name, if way then rest:Inverse() * way * rest else nil)
	end
end

local function hide(p, name: string, deep: number)
	p:Shift(name, CFrame.new(0, -deep, 0))
end

-- ─── The frogs ───────────────────────────────────────────────────────────────────────

local FROGS = { "frog1", "frog2", "frog3" }
local PADS = { "pad1", "pad2", "pad3", "pad4" }
local CROAK = { 0.65, 1, 1.5 }

-- Where a frog sits on a pad: on it, looking out over the visitor.
local function seat(p, pad: number): Vector3
	local at = p.parts[PADS[pad]].rest.Position
	return V(at.X, 0.6, at.Z)
end

local function leap(p, frog: number, to: number, high: number, seconds: number, done: (() -> ())?)
	local name = FROGS[frog]
	local part = p.parts[name]
	local from = p.State.pads[frog]
	local a, b = seat(p, from), seat(p, to)
	p.State.pads[frog] = to
	p:Kick(PADS[from], "up", -0.3)
	p:Sound("bounce", CROAK[frog])
	local home = part.rest.Position
	p:Run(seconds, function(share)
		local at = a:Lerp(b, smooth(share)) + V(0, 4 * high * share * (1 - share), 0)
		p:Shift(
			name,
			part.rest.Rotation:Inverse()
				* CFrame.new(at - home)
				* part.rest.Rotation
				* CFrame.Angles(0.5 * math.sin(share * TAU), 0, 0)
		)
	end, function()
		p:Kick(PADS[to], "up", -0.45)
		p:Kick(PADS[to], "roll", 14)
		p:Kick(name, "fat", -0.35)
		p:Burst("splash", b, { size = 0.4 + 0.25 * (3 - frog) })
		p:Sound("splash", 0.7 + 0.35 * frog, 0.6)
		if done then
			done()
		end
	end)
end

-- ─── The snail ───────────────────────────────────────────────────────────────────────

local GARDEN = { "snail", "carrot1", "carrot2", "carrot3", "scare" }
local CARROTS = { "carrot1", "carrot2", "carrot3" }

-- ─── The post ────────────────────────────────────────────────────────────────────────

local function stamp(p, count: number, every: number)
	for index = 1, count do
		p:After(index * every, function()
			p:Kick("bee", "up", 0.5)
			p:Kick("bee", "tilt", 16)
			p:Kick("post", "fat", -0.03)
			p:Sound("press", 0.9 + 0.15 * index)
			p:Sound("wood", 1.2, 0.5)
		end)
	end
end

-- ─── The mole ────────────────────────────────────────────────────────────────────────

local HILLS = { V(0.3, 1.3, 1.4), V(-2.9, 1.3, 0.2), V(3.2, 1.3, -0.2) }
local DEEP = 4.4

return {
	pond = {
		idle = {
			pad1 = { bob = 0.05, sway = 2, period = 3.4, phase = 0 },
			pad2 = { bob = 0.05, sway = 2, period = 3.9, phase = 0.3 },
			pad3 = { bob = 0.05, sway = 3, period = 3.1, phase = 0.6 },
			pad4 = { bob = 0.05, sway = 2, period = 4.2, phase = 0.8 },
			lily = { bob = 0.05, sway = 3, period = 4.2, phase = 0.8 },
			frog1 = { breathe = 0.03, bob = 0.05, period = 3.4 },
			frog2 = { breathe = 0.03, bob = 0.05, period = 3.9, phase = 0.3 },
			frog3 = { breathe = 0.04, bob = 0.05, period = 3.1, phase = 0.6 },
		},
		start = function(p)
			p.State.pads = { 1, 2, 3 }
		end,
		touch = function(p, who)
			-- Everybody one pad on, over the one in front. When the big one lands, the small ones are airborne again.
			p:Busy(6.8)
			local free = 10 - p.State.pads[1] - p.State.pads[2] - p.State.pads[3]
			if who:Near(p) then
				-- The free pad is for the visitor. It is not made for visitors.
				who:Ride(
					function()
						return p:Frame(PADS[free]) * CFrame.new(0, 0.15, 0)
					end,
					5.6,
					{
						out = p:Spot(0, 0, 7.4),
						done = function(cut)
							if not cut then
								who:Do("cheer", 1.4)
							end
						end,
					}
				)
				p:Kick(PADS[free], "up", -0.5)
				p:Burst("splash", seat(p, free), { size = 0.8 })
			end
			p:Say("Mind your heads!")
			for round = 0, 2 do
				p:After(0.5 + round * 1.7, function()
					local pads = table.clone(p.State.pads)
					for index = 3, 1, -1 do
						p:After((3 - index) * 0.28, function()
							leap(
								p,
								index,
								pads[index % 3 + 1],
								3 + 1.2 * index,
								0.8,
								if index == 1
									then function()
										-- Plop.
										p:Burst("wave", seat(p, pads[2]), { size = 1.6 })
										for _, small in { 2, 3 } do
											p:Kick(FROGS[small], "up", 1.8)
											p:Kick(FROGS[small], "turn", 60)
										end
										p:Kick("lily", "up", 0.8)
										p:Sound("giggle", 1.5, 0.6)
									end
									else nil
							)
						end)
					end
				end)
			end
		end,
		giant = function(p, who)
			-- One foot in the pond, three frogs in the sky.
			p:Sound("splash", 0.45)
			p:Burst("splash", V(0, 0.6, 0), { size = 5 })
			for index = 1, 4 do
				p:Kick(PADS[index], "up", 2.4)
				p:Kick(PADS[index], "roll", 50)
			end
			for index = 1, 3 do
				leap(p, index, p.State.pads[index], 7 + 4 * index, 1.4 + 0.25 * index)
			end
			p:After(1, function()
				p:Say("AGAIN! AGAIN!")
			end)
			who:Do("shake", 1.6)
		end,
	},

	snail = {
		idle = {
			scare = { sway = 4, period = 3 },
			carrot1 = { sway = 4, period = 2.6 },
			carrot2 = { sway = 2, period = 3.8 },
			carrot3 = { sway = 4, period = 2.9, phase = 0.5 },
		},
		step = function(p, _, _)
			-- Whoever comes near might be hungry. Down with the heads.
			local star = p.stage.star(p, 13)
			local shy = star ~= nil and p.busy <= p.clock
			if shy ~= (p.State.shy or false) then
				p.State.shy = shy
				for index, name in CARROTS do
					p:After(index * 0.12, function()
						-- The middle one has seen worse.
						p:Goal(name, "up", if p.State.shy and index ~= 2 then -1.25 else 0)
						p:Sound("pop", if p.State.shy then 0.9 else 1.3 + 0.1 * index, 0.35)
					end)
				end
			end
		end,
		touch = function(p, who)
			-- A round of the garden, at full speed. It takes a while.
			p:Busy(8.4)
			p:Sound("effort", 1.2)
			p:Say("Hold on to the parsley!")
			for _, name in CARROTS do
				p:Goal(name, "up", 0)
			end
			local wide = 1.7
			p:Run(7.6, function(share, t)
				local a = smooth(share) * TAU
				local push = 0.12 * math.sin(t * 5) * math.min(1, share * 9, (1 - share) * 9)
				carry(
					p,
					GARDEN,
					CFrame.new(
						wide * math.sin(a) + push,
						0.05 * math.abs(math.sin(t * 5)),
						wide * (1 - math.cos(a))
					) * CFrame.Angles(0, 0.35 * math.sin(a), 0.03 * math.sin(t * 5))
				)
			end, function()
				carry(p, GARDEN, nil)
				p:Kick("snail", "fat", 0.12)
				p:Sound("proud", 1.1)
				p:Say("New record!")
				p:Burst("confetti", on(p, "scare", 0, 2, 0), { size = 0.8 })
			end)
			for index = 0, 5 do
				p:After(0.4 + index * 1.2, function()
					p:Kick("scare", "roll", if index % 2 == 0 then 22 else -22)
					p:Kick(CARROTS[index % 3 + 1], "up", 0.6)
					p:Sound("squeak", 1.2 + 0.1 * (index % 3), 0.35)
				end)
			end
			if who.Kind == "pet" then
				-- One is given away. It was the one that volunteered.
				p:After(2.4, function()
					local from = p:Frame("carrot2").Position
					p:Goal("carrot2", "up", -3.4)
					p:Sound("pop", 1.2)
					p:Throw("spring/decor_snail_carrot_calm", {
						from = from,
						to = who:At() + V(0, who.Studs * 0.5, 0),
						height = 4,
						seconds = 0.9,
						spin = 1,
						scale = 0.8,
						done = function()
							who:Do("eat", 1.8)
							p:Sound("eat", 1.1)
							p:Sound("gulp", 1.1, 0.6)
						end,
					})
				end)
				p:After(6, function()
					p:Goal("carrot2", "up", 0)
					p:Sound("pop", 1.6)
				end)
			else
				who:Do("wave", 1.6)
			end
		end,
		giant = function(p, who)
			-- Everything in the bed is a missile.
			p:Goal("snail", "fat", -0.45)
			p:Sound("squeak", 0.6)
			for index, name in { "carrot1", "carrot2", "carrot3", "scare" } do
				p:Run(1.3 + 0.2 * index, function(share)
					p:Shift(
						name,
						CFrame.new(0, (28 + 7 * index) * share * (1 - share), 0)
							* CFrame.Angles(smooth(share) * TAU * (if index % 2 == 0 then 1 else -1), 0, 0)
					)
				end, function()
					p:Shift(name, nil)
					p:Kick(name, "fat", -0.3)
					p:Sound("pop", 0.9 + 0.15 * index)
				end)
			end
			p:After(1.1, function()
				p:Goal("snail", "fat", 0)
				p:Kick("snail", "fat", 0.3)
				p:Say("Harvest!")
			end)
			who:Do("shy", 1.6)
		end,
	},

	cloud = {
		idle = {
			cloud = { bob = 0.16, sway = 3, period = 4.4 },
			string = { sway = 1.5, period = 4.4 },
			daisy = { sway = 6, period = 2.4 },
		},
		start = function(p)
			hide(p, "rainbow", 6.6)
			hide(p, "bolt", 9.6)
			hide(p, "drops", 9.6)
		end,
		touch = function(p, who)
			-- It rains on whoever is there. Then its nose itches, and that is the end of the bad mood.
			p:Busy(9)
			p:Say("Grrrumble.")
			p:Sound("purr", 0.5)
			p:Kick("cloud", "fat", 0.14)
			if who:Near(p) then
				who:Leap(p:Spot(0.4, 0, 1.4), 2, 0.5, function()
					who:Do("shiver", 2.4)
				end)
			end
			p:After(0.6, function()
				p:Sound("rain", 1)
				p:Run(3.2, function(_, t)
					local fall = t * 2.1 % 1
					p:Shift(
						"drops",
						CFrame.new(0, 1 - 5 * fall * fall, 0) * CFrame.Angles(0, math.floor(t * 2.1) * 1.9, 0)
					)
				end, function()
					hide(p, "drops", 9.6)
				end)
				for index = 1, 6 do
					p:After(index * 0.48, function()
						p:Burst(
							"splash",
							V(0.7 + 1.3 * math.sin(index * 2.4), 0.3, 0.4 + 1.1 * math.cos(index * 2.4)),
							{ size = 0.4 }
						)
						p:Kick("daisy", "roll", if index % 2 == 0 then 24 else -24)
						p:Kick("daisy", "up", 0.4)
					end)
				end
			end)
			p:After(3.9, function()
				p:Say("Ha ... ha ...")
				p:Goal("cloud", "fat", 0.3)
				p:Goal("cloud", "tilt", -14)
				p:Sound("breath", 1.2)
			end)
			p:After(5, function()
				p:Goal("cloud", "fat", 0)
				p:Goal("cloud", "tilt", 0)
				p:Kick("cloud", "tilt", 50)
				p:Kick("cloud", "fat", -0.4)
				p:Sound("sneeze", 1.3)
				p:Say("TSHOO!")
				p:Run(0.5, function(share)
					p:Shift(
						"bolt",
						CFrame.new(0, -1.6 - 2.8 * share, 1) * CFrame.Angles(0, 0, 0.3 * math.sin(share * 40))
					)
				end, function()
					hide(p, "bolt", 9.6)
					p:Burst("sparks", V(0.7, 0.4, 0.8), { size = 1.4 })
					p:Sound("crack", 1.5, 0.6)
				end)
				who:Do("tumble", 1.2)
			end)
			p:After(6, function()
				p:Say("Oh. Better!")
				p:Sound("rare", 1)
				p:Run(2.8, function(share)
					local out = smooth(share * 6) * smooth((1 - share) * 6)
					p:Shift("rainbow", CFrame.new(0, -6.6 * (1 - out), 0))
				end, function()
					hide(p, "rainbow", 6.6)
				end)
				p:Burst("stars", V(0.7, 6, 0), { size = 1.6 })
				Kit.all(p, 34, 1.6, "cheer", 0.15)
			end)
		end,
		giant = function(p, who)
			-- Eye to eye with the giant's nose. Somebody has to sneeze.
			p:Goal("cloud", "fat", -0.5)
			p:Sound("squeak", 0.7)
			who:Do("sneeze", 1.6)
			p:After(0.8, function()
				p:Goal("cloud", "fat", 0)
				p:Kick("cloud", "roll", 60)
				p:Kick("cloud", "up", 2.4)
				p:Sound("sneeze", 0.6)
				p:Say("Bless you!")
				p:Burst("splash", V(0.7, 6.4, 0), { size = 3 })
				p:Kick("daisy", "roll", 60)
				p:Kick("post", "roll", 10)
			end)
		end,
	},

	bee = {
		idle = {
			bee = { hop = 0.12, sway = 3, period = 1.9 },
			beetle1 = { sway = 3, breathe = 0.02, period = 2.8 },
			beetle2 = { nod = 5, breathe = 0.04, period = 4.6 },
		},
		touch = function(p, who)
			-- Stamp, stamp, and out it goes. Next, please.
			p:Busy(6.4)
			p:Say("Next, please!")
			stamp(p, 3, 0.36)
			p:After(1.5, function()
				p:Kick("flap", "tilt", -80)
				p:Sound("open", 1.3)
				local rest = p.parts.letter.rest
				local home = p.At:PointToObjectSpace(who:At())
				local centre = if who:Near(p) and home.Magnitude < 26 then home else V(0, 0, 4)
				local top = (if who:Near(p) then who.Studs else 4) + 0.6
				p:Run(3.4, function(share, t)
					-- Out of the slot, three times round the head of the visitor, and down onto it.
					local a = share * 3 * TAU
					local far = 2.6 * smooth((1 - share) * 4)
					local ring = centre
						+ V(
							math.cos(a) * far,
							top + 1.4 * (1 - share) + 0.2 * math.sin(t * 9),
							math.sin(a) * far
						)
					local at = rest.Position:Lerp(ring, smooth(share * 5))
					p:Shift(
						"letter",
						rest:Inverse() * CFrame.new(at) * CFrame.Angles(0.3 * math.sin(t * 9), -a, 0.3)
					)
				end, function()
					p:Burst("hearts", centre + V(0, top + 0.6, 0), { size = 1.2 })
					p:Sound("coin", 1.2)
					p:Say("With love!")
					who:Do("cheer", 1.4)
					p:Shift("letter", CFrame.new(0, 0, -1.4))
					p:After(0.8, function()
						-- The next one slides into the slot.
						p:Shift("letter", nil)
						p:Kick("letter", "up", 0.4)
						p:Sound("rustle", 1.4, 0.6)
					end)
				end)
				p:Sound("whoosh", 1.2, 0.6)
			end)
			p:After(4.4, function()
				-- One place forward. That is what queues are for.
				p:Kick("beetle1", "up", 0.6)
				p:Sound("wood", 0.9, 0.4)
				p:After(0.5, function()
					p:Kick("beetle2", "up", 1.2)
					p:Kick("beetle2", "turn", 50)
					p:Sound("surprised", 1.3, 0.6)
				end)
			end)
		end,
		giant = function(p, who)
			-- Overweight. The whole house gets a stamp.
			p:Kick("post", "fat", -0.35)
			p:Kick("bee", "up", 4)
			p:Sound("press", 0.5)
			p:Burst("dust", V(0, 0.4, 2), { size = 3 })
			for index = 1, 2 do
				p:Run(1.2 + 0.2 * index, function(share)
					p:Shift(
						"beetle" .. index,
						CFrame.new(0, 30 * share * (1 - share), 0) * CFrame.Angles(0, 0, smooth(share) * TAU)
					)
				end, function()
					p:Shift("beetle" .. index, nil)
					p:Kick("beetle" .. index, "fat", -0.4)
					p:Sound("bump", 1.2 + 0.1 * index)
				end)
			end
			p:After(1, function()
				p:Say("That costs extra!")
				stamp(p, 5, 0.18)
			end)
			who:Do("shy", 1.8)
		end,
	},

	cherry = {
		idle = {
			blossom = { breathe = 0.014, sway = 1.2, period = 4.6 },
			bird = { hop = 0.1, nod = 5, period = 2.6 },
		},
		touch = function(p, who)
			-- Somebody looked at it.
			p:Busy(5)
			p:Glow("blossom", BLUSH)
			p:Kick("blossom", "fat", 0.12)
			p:Say("Oh! Me?")
			p:Sound("surprised", 1.2)
			for index = 0, 5 do
				p:After(0.3 + index * 0.55, function()
					p:Burst(
						"petals",
						V(3 * math.cos(index * 2.4), 6.4, 3 * math.sin(index * 2.4)),
						{ size = 1.2 }
					)
					p:Kick("blossom", "roll", if index % 2 == 0 then 4 else -4)
				end)
			end
			p:After(1.6, function()
				p:Kick("bird", "up", 1.2)
				p:Kick("bird", "turn", 90)
				p:Sound("squeak", 1.7, 0.6)
			end)
			p:After(3.2, function()
				p:Sound("giggle", 0.8)
			end)
			p:After(4.6, function()
				p:Glow("blossom", nil)
				p:Kick("blossom", "fat", 0.06)
			end)
			who:Do("shy", 2)
		end,
		pet = function(p, who)
			-- A hug. It laughs until it is bald, and then grows all of it again.
			p:Busy(6.6)
			who:Leap(p:Spot(0, 0, 2.6), 2, 0.6, function()
				who:Turn(p:Spot(0, 2, 0))
				who:Do("pet", 2.6)
			end)
			p:After(0.8, function()
				p:Glow("blossom", BLUSH)
				p:Sound("giggle", 0.7)
				p:Say("That tickles!")
				for index = 1, 6 do
					p:After(index * 0.26, function()
						p:Kick("trunk", "roll", if index % 2 == 0 then 5 else -5)
						p:Kick("blossom", "roll", if index % 2 == 0 then 12 else -12)
						p:Burst(
							"petals",
							V(2 * math.cos(index * 2), 6, 2 * math.sin(index * 2)),
							{ size = 1.4 }
						)
					end)
				end
			end)
			p:After(2.6, function()
				p:Goal("blossom", "fat", -0.93)
				p:Goal("blossom", "up", 1.2)
				p:Burst("petals", V(0, 7, 0), { size = 4 })
				p:Sound("rustle", 0.7)
				who:Do("shake", 1.4)
			end)
			p:After(4, function()
				p:Say("... Oh.")
				p:Sound("sad", 1.4, 0.6)
			end)
			p:After(5, function()
				p:Glow("blossom", nil)
				p:Goal("blossom", "up", 0)
				p:Goal("blossom", "fat", 0)
				p:Kick("blossom", "fat", 0.4)
				p:Sound("evolve", 1.3, 0.7)
				p:Burst("stars", V(0, 8, 0), { size = 2 })
				who:Do("cheer", 1.4)
			end)
		end,
		giant = function(p, who)
			-- Worn as a hat for a moment, and proud of it.
			p:Kick("blossom", "fat", -0.5)
			p:Kick("trunk", "fat", -0.2)
			p:Sound("rustle", 0.5)
			p:Burst("petals", V(0, 7, 0), { size = 5 })
			p:Glow("blossom", BLUSH)
			p:Run(1.6, function(share)
				p:Shift(
					"bird",
					CFrame.new(0, 44 * share * (1 - share), 0) * CFrame.Angles(0, share * TAU * 2, 0)
				)
			end, function()
				p:Shift("bird", nil)
				p:Kick("bird", "fat", -0.3)
				p:Sound("squeak", 1.6)
			end)
			p:After(1.8, function()
				p:Glow("blossom", nil)
			end)
			who:Do("shy", 1.8)
		end,
	},

	mole = {
		idle = { mole = { sway = 3, breathe = 0.02, period = 3.4 } },
		touch = function(p, who)
			-- Another hill each time, and always the wrong way first.
			p:Busy(5)
			local from = p.State.hill or 1
			local to = from % #HILLS + 1
			p.State.hill = to
			local rest = p.parts.mole.rest
			local function stand(hill: number, down: number, turn: number)
				p:Shift(
					"mole",
					rest:Inverse()
						* CFrame.new(HILLS[hill] - V(0, down, 0))
						* rest.Rotation
						* CFrame.Angles(0, turn, 0)
				)
			end
			p:Sound("whoosh", 0.8, 0.5)
			p:Run(0.4, function(share)
				stand(from, DEEP * smooth(share), 0)
			end, function()
				p:Burst("dust", HILLS[from], { size = 0.7 })
			end)
			for index = 1, 3 do
				p:After(0.4 + index * 0.2, function()
					local way = HILLS[from]:Lerp(HILLS[to], index / 4)
					p:Burst("dust", V(way.X, 0.2, way.Z), { size = 0.5 })
					p:Sound("bump", 0.8 + 0.1 * index, 0.4)
				end)
			end
			p:After(1.3, function()
				p:Sound("pop", 0.9)
				p:Burst("crumbs", HILLS[to] + V(0, 0.4, 0), { size = 1 })
				p:Run(3.5, function(share, t)
					local up = 1 - (1 - math.min(1, t * 3)) ^ 3
					local turn = math.pi * (1 - smooth((t - 1.6) * 2.2))
					stand(to, DEEP * (1 - up), turn)
					return share
				end, function()
					stand(to, 0, 0)
				end)
				p:After(0.5, function()
					p:Say("Hello!")
					p:Sound("asks", 1)
				end)
				p:After(1.8, function()
					p:Sound("surprised", 1.1)
					p:Kick("mole", "fat", 0.12)
				end)
				p:After(2.2, function()
					p:Say("There you are! Hello!", { long = true })
					p:Burst("hearts", HILLS[to] + V(0, 3.4, 0.6), { size = 0.8 })
					who:Do("wave", 1.6)
				end)
			end)
		end,
		giant = function(p, who)
			-- The first mole to see the ranch from above, without his glasses quite in place.
			local hill = HILLS[p.State.hill or 1]
			local rest = p.parts.mole.rest
			p:Sound("bounce", 0.6)
			p:Burst("dust", hill, { size = 3 })
			p:Run(2.4, function(share)
				p:Shift(
					"mole",
					rest:Inverse()
						* CFrame.new(hill + V(0, 60 * share * (1 - share), 0))
						* rest.Rotation
						* CFrame.Angles(smooth(share) * TAU, 0, 0)
				)
			end, function()
				p:Shift("mole", rest:Inverse() * CFrame.new(hill) * rest.Rotation)
				p:Kick("mole", "fat", -0.4)
				p:Burst("crumbs", hill, { size = 1.4 })
				p:Sound("thud", 1.2)
			end)
			p:After(1, function()
				p:Say("Hello, bird!")
				p:Sound("cheer", 1.2)
			end)
			who:Do("peek", 2)
		end,
	},
}
