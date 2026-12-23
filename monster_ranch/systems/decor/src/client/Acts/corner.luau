-- What the three of the shop corner do: Hermann in his caravan, the chest, the mirror. A finger opens what they keep.
local V = Vector3.new

local CALLS = { "Hats! Big hats! Tiny hats!", "Fresh carrots!", "Everything fits everybody!", "Come closer!" }
local PRAISE = { "You look great!", "What hair!", "Again! Turn around!", "A star!" }
local MUTTER = { "Mmh. Tasty bench.", "I have room for more!", "I ate your fountain.", "Tickles!" }
local HIM = { "keeper", "eye1", "eye2", "claw" }
-- From where he stands into his shell; the claw has to be folded in.
local INSIDE =
	{ keeper = V(2.9, 0, -4.4), eye1 = V(2.9, 0, -4.4), eye2 = V(2.9, 0, -4.4), claw = V(-0.2, 0.2, -5) }

local function one(p, list)
	p.State.word = (p.State.word or 0) % #list + 1
	return list[p.State.word]
end

-- A step seen from the piece, not from the part.
local function step(p, name: string, by: Vector3)
	local rest = p.parts[name].rest
	p:Shift(name, if by.Magnitude < 0.01 then nil else rest:Inverse() * CFrame.new(by) * rest)
end

local function go(p, names, from: number, to: number, seconds: number, done)
	p:Run(seconds, function(share)
		local s = from + (to - from) * share * share * (3 - 2 * share)
		for _, name in names do
			step(p, name, INSIDE[name] * s + V(0, math.abs(math.sin(share * math.pi * 3)) * 0.35, 0))
		end
	end, function()
		for _, name in names do
			step(p, name, INSIDE[name] * to)
		end
		if done then
			done()
		end
	end)
end

local function wave(p)
	for index = 0, 2 do
		p:After(index * 0.26, function()
			p:Kick("claw", "roll", 26)
			p:Sound("clink", 1.2 + 0.1 * index, 0.4)
		end)
	end
end

-- Opens a screen of somebody else, if he is there.
local function open(p, who: string, ...: any): boolean
	local system = p.stage.ctx:Get(who)
	if not system or not system.Open or p.stage.away() then
		return false
	end
	local more = table.pack(...)
	p:After(0.35, function()
		if not p.stage.away() then
			system:Open(table.unpack(more, 1, more.n))
		end
	end)
	return true
end

return {
	wagon = {
		idle = {
			keeper = { breathe = 0.02, period = 3 },
			lantern = { swing = 6, period = 4 },
			awning = { nod = 1.5, period = 6 },
			claw = { sway = 4, period = 5 },
		},
		start = function(p)
			p.State.blink, p.State.smoke = 2, 1
		end,
		step = function(p, dt)
			local s = p.State
			s.blink -= dt
			s.smoke -= dt
			if s.blink <= 0 then
				s.blink = 1.6 + 4 * math.noise(p.clock * 3.7, 0.4) ^ 2 + (p.clock * 7 % 2)
				p:Kick("eye1", "fat", -0.35)
				p:Kick("eye2", "fat", -0.35)
			end
			if s.smoke <= 0 then
				s.smoke = 2.6
				p:Burst("smoke", V(2.7, 14.2, -0.8), { size = 0.5 })
			end
			-- His eyes go with whoever is there, each a little on its own.
			local at = p.stage.star(p, 34)
			for index, name in { "eye1", "eye2" } do
				local turn, tilt = if s.shy then 40 * math.sin(p.clock * 3) else 0, 0
				if at and not s.shy then
					local way = (p.At * p.parts[name].rest):PointToObjectSpace(at)
					turn = math.clamp(math.deg(math.atan2(way.X, way.Z)), -55, 55)
					tilt = math.clamp(-way.Y / math.max(4, way.Magnitude) * 40, -14, 20)
				end
				p:Goal(name, "turn", turn + (index * 2 - 3) * 3)
				p:Goal(name, "tilt", tilt)
			end
		end,
		touch = function(p)
			p:Busy(1.6)
			p:Kick("keeper", "up", 0.8)
			wave(p)
			p:Say(one(p, CALLS), { long = true })
		end,
		tap = function(p)
			p:Busy(0.8)
			p:Kick("keeper", "up", 1.1)
			p:Kick("eye1", "up", 0.9)
			p:Kick("eye2", "up", 0.7)
			p:Kick("awning", "tilt", -14)
			p:Kick("lantern", "roll", 30)
			p:Kick("claw", "roll", 34)
			p:Sound("bell", 1.5)
			if not open(p, "Toys", "hat") then
				p:Say(one(p, CALLS), { long = true })
			end
		end,
		-- Something to eat, on the house. It is his house.
		pet = function(p, who)
			p:Busy(4)
			wave(p)
			p:After(0.5, function()
				p:Kick("claw", "roll", 50)
				p:Sound("whoosh", 1.3, 0.6)
				p:Throw("toon/food_apple", {
					from = p:Frame("claw") * V(1.6, 2.5, 0.6),
					to = who:At() + V(0, who.Studs * 0.5, 0),
					height = 5,
					seconds = 0.8,
					scale = math.clamp(who.Studs * 0.3, 0.5, 2),
					done = function()
						who:Do("eat", 1.6)
						p:Say("On the house!")
					end,
				})
			end)
		end,
		-- In with him, and the door shut. After a while one eye has a look.
		giant = function(p)
			p:Busy(6.4)
			p.State.shy = true
			p:Kick("all", "up", 2.4)
			p:Kick("all", "fat", -0.22)
			p:Kick("lantern", "roll", 60)
			p:Kick("awning", "tilt", 40)
			p:Sound("surprised", 1.5)
			go(p, HIM, 0, 1, 0.22, function()
				p:Sound("thud", 1.4)
				p:Kick("wheel1", "roll", 40)
				p:Say("Closed!")
			end)
			p:After(2.4, function()
				go(p, { "eye1" }, 1, 0.35, 0.5)
				p:Sound("creak", 1.6, 0.5)
			end)
			p:After(4.4, function()
				p.State.shy = false
				go(p, { "eye1" }, 0.35, 0, 0.4)
				go(p, { "keeper", "eye2", "claw" }, 1, 0, 0.4, function()
					p:Kick("keeper", "fat", 0.3)
					p:Sound("pop", 0.9)
					p:Say("Open!")
					wave(p)
				end)
			end)
		end,
	},

	chest = {
		idle = { lid = { nod = 4, period = 3 }, chest = { breathe = 0.015, period = 3 } },
		touch = function(p)
			p:Busy(1.4)
			for index = 0, 2 do
				p:After(index * 0.2, function()
					p:Kick("lid", "tilt", 22)
					p:Sound("wood", 1.1 + 0.15 * index, 0.7)
				end)
			end
			p:Say(one(p, MUTTER), { long = true })
		end,
		tap = function(p)
			p:Busy(1)
			p:Goal("lid", "tilt", -34)
			p:Kick("chest", "fat", 0.25)
			p:Sound("open", 1)
			p:Sound("creak", 1.2, 0.5)
			p:Burst("stars", V(0, 4, 0), { size = 1 })
			open(p, "Decor")
			p:After(1.2, function()
				p:Goal("lid", "tilt", 0)
				p:Sound("wood", 0.9)
			end)
		end,
		-- In, shut, a burp, out again.
		pet = function(p, who)
			p:Busy(5)
			local from = who:At()
			local out = p:Spot(0, 0, 7)
			p:Goal("lid", "tilt", -30)
			who:Ride(function(_, t)
				if t < 0.6 then
					local s = t / 0.6
					local at = from:Lerp(p:Spot(0, 2.6, 0), s) + V(0, 20 * s * (1 - s), 0)
					return CFrame.new(at) * p.At.Rotation
				elseif t < 3 then
					return p.At * CFrame.new(0, 2.6 - 2.2 * math.min(1, (t - 0.6) * 4), 0)
				end
				local s = math.min(1, (t - 3) / 0.7)
				return CFrame.new(p:Spot(0, 2.6, 0):Lerp(out, s) + V(0, 24 * s * (1 - s), 0))
					* p.At.Rotation
					* CFrame.Angles(s * math.pi * 2, 0, 0)
			end, 3.7, { act = "sit", out = out })
			p:After(0.7, function()
				p:Goal("lid", "tilt", 30)
				p:Sound("gulp", 0.9)
			end)
			for index = 0, 3 do
				p:After(1.1 + index * 0.4, function()
					p:Kick("chest", "fat", 0.16)
					p:Kick("all", "roll", if index % 2 == 0 then 5 else -5)
					p:Sound("wobble", 1.2, 0.5)
				end)
			end
			p:After(3, function()
				p:Goal("lid", "tilt", -30)
				p:Sound("burp", 1.1)
				p:Burst("stars", V(0, 4, 1), { size = 1.2 })
			end)
			p:After(4, function()
				p:Goal("lid", "tilt", 0)
			end)
		end,
	},

	mirror = {
		touch = function(p)
			p:Busy(1.6)
			p:Kick("mirror", "tilt", -7)
			p:Sound("star", 1.3)
			p:Burst("stars", V(0, 5, 0.6), { size = 0.9 })
			p:Say(one(p, PRAISE), { long = true })
		end,
		tap = function(p, who)
			p:Busy(0.8)
			p:Kick("mirror", "fat", 0.1)
			p:Sound("star", 1.5)
			p:Burst("stars", V(0, 5, 0.6), { size = 1.2 })
			if not open(p, "HeroStudio") then
				who:Do("proud", 1.5)
				p:Say(one(p, PRAISE), { long = true })
			end
		end,
		pet = function(p, who)
			p:Busy(3)
			who:Do("proud", 2.4)
			p:After(0.7, function()
				p:Kick("mirror", "tilt", -7)
				p:Burst("hearts", V(0, 5, 0.6), { size = 0.9 })
				p:Say("So fluffy!")
			end)
		end,
		giant = function(p, who)
			p:Busy(3)
			p:Kick("mirror", "tilt", -34)
			p:Sound("surprised", 1.4)
			who:Do("proud", 2)
			p:After(0.9, function()
				p:Say("I need a bigger me!", { long = true })
			end)
		end,
	},
}
