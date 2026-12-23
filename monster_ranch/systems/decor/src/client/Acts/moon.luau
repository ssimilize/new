-- What the pieces of the Moon do.
local Kit = require(script.Parent.Kit)

local V = Vector3.new
local TAU = 2 * math.pi

return {
	float = {
		idle = { float = { bob = 0.12, period = 5 } },
		touch = function(p, who)
			-- Slowly up, once over, slowly down. No hurry on the Moon.
			p:Busy(6)
			p:Sound("whoosh", 0.5, 0.6)
			p:Kick("float", "up", -0.6)
			who:Ride(function(share, t)
				local up = 12 * math.sin(share * math.pi)
				local half = who.Studs / 2
				return p.At
					* CFrame.new(0, 1.1 + up, 0)
					* CFrame.Angles(0, t * 0.4, 0)
					* CFrame.new(0, half, 0)
					* CFrame.Angles(-math.clamp(share * 1.4 - 0.2, 0, 1) * TAU, 0, 0)
					* CFrame.new(0, -half, 0)
			end, 5.4, { act = "fly", out = p:Spot(0, 0, 8) })
			for index = 0, 4 do
				p:After(index, function()
					p:Burst("stars", V(0, 2 + index * 2, 0), { size = 0.7 })
				end)
			end
		end,
		giant = function(p, who)
			-- For once she weighs nothing. She remembers it for a long time.
			p:Kick("float", "fat", -0.6)
			p:Sound("charge", 0.6)
			who:Fling(40)
			p:After(1, function()
				p:Burst("stars", V(0, 12, 0), { size = 5 })
			end)
		end,
	},
	rocket = {
		touch = function(p, who)
			-- Three, two, one: wobble.
			p:Busy(6)
			local seat = CFrame.new(0, 6.6, 0) * CFrame.Angles(0, math.pi, 0)
			for index = 3, 1, -1 do
				p:After((3 - index) * 0.6, function()
					p:Say(tostring(index))
					p:Sound("tick", 1.6 - 0.2 * index)
				end)
			end
			p:Run(5.4, function(_, t)
				local big = if t < 1.8 then 0 else math.sin((t - 1.8) / 3.6 * math.pi) ^ 0.5
				p:Shift(
					"rocket",
					CFrame.new(0, 0.8 * big * math.sin(t * 9), 0)
						* CFrame.Angles(0.24 * big * math.sin(t * 5), 0, 0.2 * big * math.cos(t * 4))
				)
			end, function()
				p:Shift("rocket", nil)
			end)
			p:After(1.8, function()
				p:Sound("rocket", 1.5, 0.5)
				p:Burst("rocket", V(0, 1, 0), { size = 1.4 })
				p:Kick("spring", "fat", 0.3)
			end)
			Kit.sit(p, who, "rocket", seat, 5.4, { out = p:Spot(0, 0, 6) })
			p:After(5.4, function()
				p:Say("Moon! Again!")
				p:Sound("bump")
			end)
		end,
		giant = function(p, who)
			-- Pressed down so far that the spring does the rest.
			p:Goal("all", "fat", -0.8)
			p:Sound("creak", 0.5)
			p:After(1, function()
				p:Goal("all", "fat", 0)
				p:Sound("rocket", 0.8)
				p:Run(3.6, function(share)
					p:Shift(
						"rocket",
						CFrame.new(0, 200 * share * (1 - share), 0) * CFrame.Angles(0, share * 20, 0)
					)
				end, function()
					p:Shift("rocket", nil)
					p:Kick("spring", "fat", -0.6)
					p:Kick("rocket", "up", -1)
					p:Sound("bounce", 0.6)
				end)
				who:Do("cheer", 2)
			end)
		end,
	},
	scope = {
		step = function(p, dt)
			Kit.watch(p, "tube", dt, { far = 80, speed = 1.2 })
		end,
		touch = function(p, who)
			-- It looks at you. You look into it. Both step back.
			p:Busy(3.4)
			local n = (p.State.n or 0) % 5 + 1
			p.State.n = n
			who:Turn(p:Spot(0, 4, 0))
			who:Do("peek", 1.6)
			p:Kick("tube", "turn", 40)
			p:Sound("asks", 1.2)
			p:After(0.9, function()
				p:Say(
					({
						"I see ... a nose!",
						"I see a star. It is you!",
						"I see ... crumbs.",
						"I see you seeing me.",
						"I see a very small house!",
					})[n],
					{ long = true }
				)
				p:Kick("tube", "fat", 0.3)
				p:Sound("surprised", 1)
				p:Burst("stars", V(0, 6, 1), { size = 0.8 })
			end)
		end,
		giant = function(p, who)
			who:Do("peek", 2)
			p:After(0.6, function()
				p:Say("Too much! TOO MUCH!")
				p:Kick("tube", "tilt", -60)
				p:Sound("surprised", 0.7)
			end)
		end,
	},
	craters = {
		start = function(p)
			for index = 1, 3 do
				p:Shift("alien" .. index, CFrame.new(0, -1.6, 0))
			end
			local function look()
				p:After(2.4 + 2 * p.phase, function()
					local name = "alien" .. math.floor(p.clock * 1.3) % 3 + 1
					p:Run(1.6, function(share)
						p:Shift(name, CFrame.new(0, -1.6 + 1.6 * math.sin(share * math.pi) ^ 0.4, 0))
					end)
					look()
				end)
			end
			look()
		end,
		touch = function(p, who)
			p:Busy(3.4)
			for index = 1, 3 do
				p:After(index * 0.35, function()
					local name = "alien" .. index
					p:Say(({ "Hello!", "Hello?", "Hellooo!" })[index], { at = name })
					p:Sound("squeak", 0.8 + 0.3 * index)
					p:Kick(name, "roll", 20)
					p:Run(2, function(share)
						p:Shift(name, CFrame.new(0, -1.6 + 2.4 * math.sin(share * math.pi) ^ 0.3, 0))
					end, function()
						p:Shift(name, CFrame.new(0, -1.6, 0))
					end)
				end)
			end
			who:Do("wave", 2)
		end,
		giant = function(p, who)
			for index = 1, 3 do
				p:Run(1.8, function(share)
					p:Shift(
						"alien" .. index,
						CFrame.new(0, -1.6 + 34 * share * (1 - share), 0) * CFrame.Angles(share * TAU, 0, 0)
					)
				end, function()
					p:Shift("alien" .. index, CFrame.new(0, -1.6, 0))
				end)
			end
			p:Say("HELLO DOWN HERE!")
			p:Sound("squeak", 1.6)
			who:Do("wave", 2)
		end,
	},
	echo = {
		touch = function(p)
			-- It remembers every note since you came, plays them all, and then once more, further away.
			local s = p.State
			s.notes = s.notes or {}
			if #s.notes >= 8 then
				s.notes = {}
			end
			table.insert(s.notes, (#s.notes * 5 + math.floor(p.clock * 3)) % 4 + 1)
			local notes = table.clone(s.notes)
			local beat = 0.3
			p:Busy(beat * (#notes * 2 + 2))
			for round = 0, 1 do
				for index, note in notes do
					p:After(beat * (index + round * (#notes + 1)), function()
						local name = "crystal" .. note
						p:Kick(name, "fat", if round == 0 then 0.25 else 0.1)
						p:Kick(name, "up", if round == 0 then 0.6 else 0.2)
						p:Note(note * 2 - 1 + round * 7)
						p:Burst(
							"stars",
							p.parts[name].rest.Position + V(0, 3, 0),
							{ size = 0.7 - 0.3 * round }
						)
					end)
				end
			end
			if #notes == 8 then
				p:After(beat * 18, function()
					p:Burst("legendary", V(0, 5, 0), { size = 1.6 })
					p:Sound("duet", 1.2, 0.6)
				end)
			end
		end,
		giant = function(p, who)
			for index = 1, 4 do
				p:Kick("crystal" .. index, "up", 3)
				p:Note(index * 2 - 1)
			end
			who:Do("cheer", 1.4)
			for index = 1, 4 do
				p:After(0.7 + index * 0.6, function()
					p:Sound("cheer", 0.8 + 0.25 * index, 0.8 / index) -- her own voice, smaller and smaller
				end)
			end
		end,
	},
	ufo = {
		idle = {
			ufo = { bob = 0.4, sway = 2, period = 6, phase = 0 },
			beam = { bob = 0.4, period = 6, phase = 0 },
		},
		touch = function(p, who)
			-- They only want to know what you had for lunch.
			p:Busy(9)
			p:Sound("evolve", 0.7, 0.5)
			local function path(t)
				local s = math.clamp((t - 2) / 4.4, 0, 1)
				local a = s * s * (3 - 2 * s) * TAU
				return CFrame.new(9 * math.sin(a), 4 * math.sin(s * math.pi), 9 - 9 * math.cos(a))
			end
			p:Run(6.6, function(_, t)
				local at = path(t)
				p:Shift("ufo", at * CFrame.Angles(0, t * 2, 0))
				p:Shift("beam", at)
			end, function()
				p:Shift("ufo", nil)
				p:Shift("beam", nil)
			end)
			who:Ride(
				function(_, t)
					local up = if t < 2 then t / 2 elseif t > 6.4 then math.max(0, 1 - (t - 6.4) / 1.4) else 1
					up = up * up * (3 - 2 * up)
					return p.At
						* path(t)
						* CFrame.new(0, 0.4 + up * 6.6, 0)
						* CFrame.Angles(0, t * 2.4 * (1 - up) + t, 0)
				end,
				7.8,
				{
					act = "fly",
					out = p:Spot(0, 0, 7),
					done = function(cut)
						if not cut then
							who:Hat("moon/decor_helmet", 20)
							who:Do("wave", 1.6)
							p:Say("Bye-bye!")
							p:Sound("squeak", 1.7)
						end
					end,
				}
			)
		end,
		giant = function(p, who)
			-- They try. The saucer comes down instead.
			p:Sound("effort", 1.6)
			p:Run(2.6, function(share)
				p:Shift("ufo", CFrame.new(0.3 * math.sin(share * 90), -5 * math.sin(share * math.pi), 0))
			end, function()
				p:Shift("ufo", nil)
				p:Kick("ufo", "up", 4)
				p:Sound("pop", 0.8)
				p:Say("Too heavy!")
			end)
			who:Do("proud", 2.6)
		end,
	},
	rover = {
		step = function(p, dt)
			-- Rounds, and a stop now and then to look at a stone.
			local s = p.State
			s.gone = (s.gone or 0) + dt * (if s.on then 1.3 elseif p.clock % 9 < 2 then 0 else 0.45)
			local a = s.gone
			local r = if s.on then 6 else 3
			s.r = (s.r or 3) + (r - (s.r or 3)) * math.min(1, dt)
			p:Shift(
				"rover",
				CFrame.new(math.cos(a) * s.r - 0, 0.12 * math.abs(math.sin(a * 9)), -math.sin(a) * s.r)
					* CFrame.Angles(0, a + math.pi, 0)
			)
		end,
		touch = function(p, who)
			p:Busy(8)
			p.State.on = true
			p:Sound("ready", 0.8)
			Kit.sit(
				p,
				who,
				"rover",
				CFrame.new(0, 2.6, -0.4) * CFrame.Angles(0, math.pi, 0),
				7.4,
				{ out = p:Spot(0, 0, 9) }
			)
			p:After(3.6, function()
				p:Say(
					({ "A stone! I call it Bob.", "A stone! I call it Bob, too." })[(p.State.n or 0) % 2 + 1],
					{ long = true }
				)
				p.State.n = (p.State.n or 0) + 1
				p:Sound("squeak", 1.2)
			end)
			p:After(7.4, function()
				p.State.on = nil
			end)
		end,
		giant = function(p, who)
			p:Flat(0.6, 0.8)
			p:After(0.9, function()
				p:Say("A mountain! I call it Bob.", { long = true })
				who:Do("proud", 1.6)
			end)
		end,
	},
	cheese = {
		idle = { mouse = { hop = 0.3, period = 3 } },
		touch = function(p, who)
			-- The mouse is not amused.
			p:Busy(4)
			who:Turn(p:Spot(0, 1, 0))
			who:Do("eat", 1.8)
			for index = 0, 2 do
				p:After(index * 0.5 + 0.2, function()
					p:Goal("cheese", "fat", -0.2 * (index + 1))
					p:Sound("eat", 1 + 0.1 * index)
					p:Burst("crumbs", V(1, 2, 1), { size = 1 })
				end)
			end
			p:After(0.5, function()
				p:Goal("mouse", "up", 1.4)
				p:Kick("mouse", "turn", 160)
				p:Sound("squeak", 1.8)
				p:Say("Mine! Mine!")
			end)
			p:After(3, function()
				p:Goal("cheese", "fat", 0)
				p:Kick("cheese", "fat", 0.3)
				p:Goal("mouse", "up", 0)
				p:Sound("pop", 0.8)
			end)
		end,
		giant = function(p, who)
			-- One bite. The mouse sits on the plate.
			who:Do("eat", 1.4)
			p:Goal("cheese", "fat", -0.9)
			p:Goal("mouse", "up", -2.4)
			p:Sound("gulp", 0.5)
			p:After(1, function()
				p:Say("... mine?")
			end)
			p:After(3, function()
				p:Goal("cheese", "fat", 0)
				p:Goal("mouse", "up", 0)
				p:Kick("mouse", "up", 4)
				p:Sound("pop", 0.7)
			end)
		end,
	},
	catcher = {
		idle = { star = { sway = 6, bob = 0.2, period = 4 } },
		touch = function(p, who)
			-- One star out, one star in.
			p:Busy(4)
			p:Kick("catcher", "tilt", -14)
			p:Sound("whoosh", 1.3)
			p:Run(0.8, function(share)
				p:Shift(
					"star",
					CFrame.new(-26 * share, 40 * share, -20 * share) * CFrame.Angles(0, 0, share * 20)
				)
			end)
			p:After(1.5, function()
				p:Sound("whoosh", 1)
				p:Run(0.9, function(share)
					local s = 1 - share
					p:Shift("star", CFrame.new(28 * s, 44 * s * s, 14 * s) * CFrame.Angles(0, 0, s * 20))
				end, function()
					p:Shift("star", nil)
					p:Kick("star", "fat", 0.5)
					p:Kick("catcher", "tilt", 22)
					p:Sound("star", 1.1)
					p:Burst("legendary", V(0, 9, 0), { size = 1.4 })
					who:Do("cheer", 1.6)
				end)
			end)
		end,
		giant = function(p, who)
			-- She catches it herself.
			p:Run(1, function(share)
				p:Shift("star", CFrame.new(0, 14 * math.sin(share * math.pi), 0))
			end, function()
				p:Shift("star", nil)
				p:Burst("legendary", V(0, 10, 0), { size = 4 })
			end)
			who:Do("hop", 1)
			p:Sound("star", 0.8)
		end,
	},
	orbit = {
		step = function(p, dt)
			local s = p.State
			s.speed = (s.speed or 0.3)
				+ ((if s.on then 2.2 else 0.3) - (s.speed or 0.3)) * math.min(1, dt * 0.9)
			s.a = ((s.a or 0) + dt * s.speed) % TAU
			p:Shift("arms", CFrame.new(0, 0.5 * s.speed, 0) * CFrame.Angles(0, s.a, 0))
		end,
		touch = function(p, who)
			p:Busy(9)
			p.State.on = true
			p:Sound("whoosh", 0.8)
			local function seat(guest, index)
				guest.piece = p
				local a = (index - 1) / 3 * TAU
				Kit.sit(
					p,
					guest,
					"arms",
					CFrame.new(math.cos(a) * 4.4, -3.7, math.sin(a) * 4.4) * CFrame.Angles(0, -a, 0),
					8,
					{ out = p:Spot(math.cos(a) * 9, 0, math.sin(a) * 9) }
				)
			end
			seat(who, 1)
			Kit.all(p, 36, 8.6, function(guest, index)
				if index <= 2 then
					seat(guest, index + 1)
				end
			end, 0.4)
			for index = 0, 6 do
				p:After(index * 1.1, function()
					p:Burst("stars", V(0, 6, 0), { size = 0.8 })
					p:Note(({ 1, 5, 3, 6, 4, 8, 5 })[index + 1])
				end)
			end
			p:After(7, function()
				p.State.on = nil
			end)
		end,
		giant = function(p)
			p.State.speed = 14
			p:Sound("whoosh", 0.5)
			p:Burst("stars", V(0, 6, 0), { size = 4 })
		end,
	},
	dish = {
		step = function(p, dt)
			Kit.watch(p, "head", dt, { far = 40, speed = 0.9 })
		end,
		touch = function(p, who)
			-- A small sound in. A very big one out.
			p:Busy(4)
			who:Do("cheer", 1)
			p:Sound("squeak", 1.5, 0.5)
			for index = 0, 2 do
				p:After(0.6 + index * 0.25, function()
					p:Burst("ring", V(0, 5 - index, 4 - index), { size = 1.4 - 0.4 * index })
				end)
			end
			p:After(1.7, function()
				p:Kick("head", "fat", 0.4)
				p:Kick("head", "tilt", -16)
				p:Sound("squeak", 0.45, 1)
				p:Say("SQUEAK!")
				p:Burst("wave", V(0, 3, 4), { size = 3 })
				p.stage.ctx.Stage.Camera:Shake(0.2, p.At.Position)
				Kit.all(p, 45, 1.6, "tumble", 0.03)
			end)
		end,
		giant = function(p, who)
			-- A giant sound in. A squeak out.
			who:Do("cheer", 1.4)
			p:Kick("head", "tilt", -50)
			p:After(1.6, function()
				p:Sound("squeak", 2)
				p:Say("squeak")
			end)
		end,
	},
	helmets = {
		idle = { helmet1 = { sway = 1.5, period = 5 }, helmet3 = { sway = 1.5, period = 5, phase = 0.5 } },
		touch = function(p, who)
			p:Busy(2)
			local n = (p.State.n or 0) % 3 + 1
			p.State.n = n
			local name = "helmet" .. n
			p:Kick(name, "up", 2)
			p:Sound("pop", 1.1)
			who:Hat("moon/decor_helmet", 30)
			who:Do("proud", 1.6)
			p:Goal(name, "fat", -0.9)
			p:After(0.5, function()
				p:Sound("breath", 1.6) -- how it sounds in there
			end)
			p:After(4, function()
				p:Goal(name, "fat", 0)
				p:Kick(name, "fat", 0.3)
			end)
		end,
		giant = function(p, who)
			-- One on each ear, one on the nose.
			for index = 1, 3 do
				p:Kick("helmet" .. index, "up", 5 + index)
				p:Kick("helmet" .. index, "roll", 90)
				p:After(0.12 * index, function()
					p:Sound("clink", 0.7 + 0.2 * index)
				end)
			end
			who:Hat("moon/decor_helmet", 25)
			who:Do("proud", 2)
		end,
	},
}
