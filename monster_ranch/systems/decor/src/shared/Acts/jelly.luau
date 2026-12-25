-- What the pieces of Jelly Lagoon do.
local Kit = require(script.Parent.Kit)

local V = Vector3.new
local TAU = 2 * math.pi
local POPS = { "pop1", "pop2", "pop3", "pop4", "pop5", "pop6" }

local function wobble(p, name, power)
	p:Kick(name, "roll", power)
	p:Kick(name, "fat", -0.02 * power)
	p:After(0.16, function()
		p:Kick(name, "tilt", power * 0.8)
	end)
end

return {
	pudding = {
		idle = {
			pudding = { sway = 2, breathe = 0.02, period = 3 },
			cherry = { sway = 4, bob = 0.15, period = 3 },
		},
		touch = function(p, who)
			p:Busy(0.5)
			wobble(p, "pudding", 16)
			p:Kick("cherry", "up", 3)
			p:Kick("cherry", "roll", 40)
			p:Sound("bounce", 0.8)
			who:Fling(9)
			p:After(0.8, function()
				p:Sound("splat", 1.2, 0.5)
			end)
		end,
		giant = function(p, who)
			p:Flat(0.75, 0.6)
			p:Sound("splat", 0.6)
			p:Burst("splash", V(0, 2, 0), { size = 3 })
			who:Do("eat", 1.6)
			p:After(1, function()
				wobble(p, "pudding", 40)
			end)
		end,
	},
	whale = {
		idle = { whale = { breathe = 0.02, sway = 1.5, period = 6 } },
		touch = function(p, who)
			p:Busy(3)
			p:Goal("whale", "fat", 0.16)
			p:Sound("breath", 0.6)
			p:After(0.7, function()
				p:Goal("whale", "fat", 0)
				p:Kick("whale", "fat", -0.25)
				p:Sound("bubble", 0.8)
				for index = 0, 7 do
					p:After(index * 0.16, function()
						p:Burst("bubbles", V(0, 7 + index * 0.4, -1), { size = 1.6 })
					end)
				end
				-- Inside the biggest one is whoever blew too close.
				who:Ride(
					function(share, t)
						return p.At
							* CFrame.new(math.sin(t * 1.4) * 1.5, 7 + 9 * math.sin(share * math.pi), 0)
							* CFrame.Angles(0, t, 0)
					end,
					4,
					{
						act = "curl",
						out = p:Spot(0, 0, 8),
						done = function()
							p:Sound("pop", 1.4)
						end,
					}
				)
			end)
		end,
	},
	carousel = {
		step = function(p, dt)
			local s = p.State
			s.speed = (s.speed or 0.25)
				+ ((if s.on then 1.7 else 0.25) - (s.speed or 0.25)) * math.min(1, dt * 1.2)
			s.a = ((s.a or 0) + dt * s.speed) % TAU
			p:Shift(
				"top",
				CFrame.new(0, 0.35 * math.sin(p.clock * 2) * s.speed, 0) * CFrame.Angles(0, s.a, 0)
			)
		end,
		touch = function(p, who)
			p:Busy(9)
			p.State.on = true
			p:Sound("unlock")
			for index = 0, 13 do
				p:After(index * 0.6, function()
					p:Note(({ 1, 3, 5, 3, 2, 4, 6, 4, 3, 5, 7, 5, 2, 1 })[index + 1])
				end)
			end
			local function seat(guest, index)
				local a = (index - 0.5) * math.pi / 2
				Kit.sit(
					p,
					guest,
					"top",
					CFrame.new(math.cos(a) * 3.9, -5.4, math.sin(a) * 3.9) * CFrame.Angles(0, -a + math.pi, 0),
					8.5,
					{ out = p:Spot(math.cos(a) * 9, 0, math.sin(a) * 9) }
				)
			end
			seat(who, 1)
			Kit.all(p, 40, 9.4, function(guest, index)
				if index <= 3 then
					guest.piece = p
					seat(guest, index + 1)
				end
			end)
			p:After(8.6, function()
				p.State.on = nil
			end)
		end,
		giant = function(p)
			p.State.speed = 7 -- one flick of a paw
			p:Sound("whoosh", 0.6)
			p:Kick("top", "tilt", 12)
		end,
	},
	choir = {
		idle = {
			bear1 = { sway = 4, period = 4, phase = 0 },
			bear2 = { sway = 4, period = 4, phase = 0.5 },
			bear3 = { sway = 4, period = 4, phase = 0 },
			bear4 = { sway = 4, period = 4, phase = 0.5 },
		},
		touch = function(p)
			p:Busy(5)
			for index, chord in { { 1, 3, 5, 8 }, { 2, 4, 6, 8 }, { 3, 5, 7, 10 }, { 1, 3, 5, 8 } } do
				for bear, note in chord do
					p:After((index - 1) * 1.05 + (bear - 1) * 0.09, function()
						p:Kick("bear" .. bear, "fat", 0.22)
						p:Kick("bear" .. bear, "tilt", -7)
						p:Note(note)
					end)
				end
			end
			p:After(4.4, function()
				p:Burst("hearts", V(0, 5, 0), { size = 1.4 })
				-- The small one always comes in too late.
				p:Kick("bear4", "fat", 0.3)
				p:Note(8)
			end)
			Kit.all(p, 45, 4.6, "dance")
		end,
		giant = function(p, who)
			for index = 1, 4 do
				p:Kick("bear" .. index, "up", 4 + index)
				p:Kick("bear" .. index, "fat", -0.5)
				p:After(0.12 * index, function()
					p:Sound("squeak", 0.7 + 0.2 * index)
				end)
			end
			who:Do("shy", 1.5)
		end,
	},
	soda = {
		idle = { soda = { breathe = 0.01, period = 2 } },
		touch = function(p, who)
			p:Busy(4)
			for index = 0, 2 do
				p:After(index * 0.55, function()
					p:Kick("soda", "up", 1 + index)
					p:Kick("soda", "fat", -0.12 * (index + 1))
					p:Sound("burp", 1.6 - 0.2 * index, 0.7)
				end)
			end
			p:After(1.8, function()
				p:Sound("splash", 0.7)
				p:Kick("soda", "fat", -0.4)
				for index = 0, 9 do
					p:After(index * 0.14, function()
						p:Burst(
							"splash",
							V(0, 7 + index, 0),
							{ size = 2, colour = Color3.fromRGB(255, 150, 205) }
						)
						p:Burst("bubbles", V(0, 9 + index, 0), { size = 1.4 })
					end)
				end
				who:Ride(function(share, t)
					local up = math.sin(share * math.pi) ^ 0.6
					return p.At
						* CFrame.new(0, 7 + 13 * up + 0.5 * math.sin(t * 9), 0)
						* CFrame.Angles(0, t * 3, 0)
				end, 2.4, { act = "stand", out = p:Spot(0, 0, 7) })
			end)
		end,
		giant = function(p, who)
			p:Flat(0.7, 0.8)
			p:After(0.4, function()
				p:Burst("splash", V(0, 5, 0), { size = 5, colour = Color3.fromRGB(255, 150, 205) })
				who:Do("sneeze") -- it went up her nose
			end)
		end,
	},
	xylo = {
		idle = {},
		touch = function(p, who)
			Kit.tune(
				p,
				who,
				POPS,
				({ { 1, 2, 3, 5, 6, 5, 3 }, { 6, 5, 3, 2, 3, 1, 1 } })[(p.State.n or 0) % 2 + 1],
				4.6,
				function(name)
					p:Kick(name, "roll", 16)
					p:Kick(name, "fat", -0.12)
					p:Burst("stars", p.parts[name].rest.Position + V(0, 4, 0), { size = 0.5 })
				end
			)
			p.State.n = (p.State.n or 0) + 1
		end,
		giant = function(p)
			-- A tail along all of them.
			for index, name in POPS do
				p:After(index * 0.07, function()
					p:Kick(name, "tilt", 40)
					p:Note(index)
				end)
			end
		end,
	},
	slime = {
		idle = { slime = { breathe = 0.01, period = 6 } },
		touch = function(p, who)
			local slope = {}
			for index = 0, 14 do
				local v = index / 14
				local a = 0.95 + v * 1.72 * math.pi
				slope[index + 1] = V(math.sin(a) * 4, 7.6 * (1 - v) ^ 1.15 + 0.9, math.cos(a) * 4)
			end
			local last = slope[#slope]
			Kit.slide(
				p,
				who,
				{ V(0.5, 0, -6), V(0.5, 7.9, -2.2), slope[1] },
				slope,
				V(last.X * 1.9, 0, last.Z * 1.9 + 1)
			)
			p:After(2.8, function()
				p:Sound("splat", 1.1)
				p:Burst("splash", V(last.X, 1, last.Z), { size = 1.6, colour = Color3.fromRGB(150, 235, 80) })
			end)
		end,
	},
	aqua = {
		step = function(p)
			-- They swim their rounds, and all of them look at whoever stands at the glass.
			local fright = p.State.fright and math.max(0, 1 - (p.clock - p.State.fright) / 3) or 0
			for index = 1, 3 do
				local a = p.clock * (0.5 + 0.13 * index) * (if index == 2 then -1 else 1) * (1 + 4 * fright)
					+ index * 2
				local r = 1.2 + 0.35 * index
				local spot = V(
					math.cos(a) * r,
					3.4 + 0.75 * index + 0.4 * math.sin(p.clock * 1.3 + index),
					math.sin(a) * r
				)
				local way = if index == 2 then a + math.pi else a
				local rest = p.parts["fish" .. index].rest
				p:Shift(
					"fish" .. index,
					rest:Inverse()
						* CFrame.new(spot)
						* CFrame.Angles(0, -way, math.rad(8) * math.sin(p.clock * 6))
				)
			end
		end,
		touch = function(p, who)
			p:Busy(1)
			p.State.fright = p.clock
			p:Sound("bubble", 1.3)
			p:Burst("bubbles", V(0, 6, 0), { size = 1.2 })
			who:Do("peek", 2)
		end,
		giant = function(p, who)
			p.State.fright = p.clock
			p:Kick("all", "roll", 16)
			p:Sound("bubble", 0.6)
			who:Do("peek", 3)
		end,
	},
	gumball = {
		idle = {},
		touch = function(p, who)
			p:Busy(2.6)
			p:Sound("jar")
			p:Kick("gumball", "roll", 7)
			local n = (p.State.n or 0) + 1
			p.State.n = n
			local many = n % 5 == 0
			p:After(0.6, function()
				p:Sound("pop", 0.8)
				p:Kick("gum", "up", 2)
				p:Burst("stars", V(0, 1.4, 3.4), { size = 0.7 })
				local colours = { 0xFF4FA0, 0x4DB8FF, 0xFFD13D, 0x7BE04A, 0xB07BFF }
				if many then
					p:Say("GUM STORM!")
					p:Sound("cheer")
				end
				for index = 1, if many then 14 else 1 do
					p:After(index * 0.06, function()
						local a = index * 2.4
						if index > 1 then
							p:Sound("pop", 0.7 + index * 0.06, 0.5) -- each a tone higher
						end
						p:Throw("jelly/decor_gum", {
							from = p:Spot(0, 1, 3),
							to = if many
								then p:Spot(math.cos(a) * 7, 0.6, 4 + math.sin(a) * 5)
								else who:At() + V(0, who.Studs * 0.7, 0),
							colour = Color3.fromHex(string.format("%06x", colours[(n + index) % 5 + 1])),
							height = 5,
							seconds = 0.7,
							stay = if many then 4 else nil,
						})
					end)
				end
				p:After(0.8, function()
					who:Do("eat", 1.4)
					p:Sound("bubble", 1.5)
				end)
			end)
		end,
		giant = function(p, who)
			p:Kick("all", "up", 8)
			p:Sound("coin", 0.6)
			p:Burst("bubbles", V(0, 8, 0), { size = 4 })
			who:Do("eat", 1.4)
		end,
	},
	arch = {
		idle = { arch = { sway = 1.6, period = 5 } },
		touch = function(p, who)
			p:Busy(1.4)
			wobble(p, "arch", 14)
			p:Sound("wobble")
			if who.Body then
				for index = 0, 5 do
					p:After(index * 0.22, function()
						if not who.Body.gone then
							who.Body:Squash(if index % 2 == 0 then 0.3 else -0.25)
						end
					end)
				end
			else
				who:Do("dance", 1.6)
			end
		end,
		giant = function(p)
			wobble(p, "all", 38)
			p:Sound("wobble", 0.5)
		end,
	},
	octo = {
		idle = {
			octo = { breathe = 0.02, period = 4 },
			arm1 = { nod = 5, period = 5 },
			arm2 = { nod = 5, period = 6 },
			arm3 = { nod = 5, period = 5 },
			arm4 = { nod = 5, period = 7 },
			arm5 = { nod = 5, period = 6 },
			arm6 = { nod = 5, period = 5 },
		},
		touch = function(p, who)
			-- Everybody gets a hug. Nobody is asked.
			p:Busy(3.2)
			who:Ride(function()
				return p.At * CFrame.new(0, 1.2 + 0.3 * math.sin(p.clock * 5), 4.4)
			end, 2.6, { act = "stand", out = p:Spot(0, 0, 9) })
			for index = 1, 6 do
				p:Goal("arm" .. index, "tilt", -58)
				p:Goal("arm" .. index, "turn", if index <= 3 then -30 else 30)
			end
			p:After(0.6, function()
				p:Kick("octo", "fat", 0.12)
				p:Sound("purr", 0.8)
				p:Burst("hearts", V(0, 6, 3), { size = 1.4 })
				who:Do("pet", 1.8)
			end)
			p:After(2.4, function()
				for index = 1, 6 do
					p:Goal("arm" .. index, "tilt", 0)
					p:Goal("arm" .. index, "turn", 0)
				end
				p:Sound("pop", 0.8)
			end)
		end,
		giant = function(p, who)
			-- She tries.
			for index = 1, 6 do
				p:Goal("arm" .. index, "tilt", -70)
			end
			p:Kick("octo", "fat", 0.5)
			p:Burst("hearts", V(0, 9, 0), { size = 3 })
			who:Do("pet", 2.4)
			p:After(2.4, function()
				for index = 1, 6 do
					p:Goal("arm" .. index, "tilt", 0)
				end
			end)
		end,
	},
	clam = {
		idle = { pearl = { bob = 0.12, period = 3 } },
		start = function(p)
			-- Hiccups come when they come.
			local function hic()
				p:After(5 + 4 * p.phase, function()
					p:Kick("clam", "up", 0.6)
					p:Kick("lid", "tilt", -16)
					p:Sound("surprised", 1.6, 0.4)
					hic()
				end)
			end
			hic()
		end,
		touch = function(p, who)
			p:Busy(3.4)
			p:Goal("lid", "tilt", 36)
			p:Sound("slide", 0.8)
			p:After(0.5, function()
				p:Sound("land", 1.4, 0.6)
				p:Kick("all", "fat", -0.15)
			end)
			p:After(1.8, function()
				p:Goal("lid", "tilt", -22)
				p:Kick("clam", "up", 2.4)
				p:Sound("surprised", 1.2)
				p:Throw("jelly/decor_pearl", {
					from = p:Spot(0, 3, 1),
					to = p:Spot(0, 3, 1),
					height = 9,
					seconds = 1.1,
				})
				p:Burst("stars", V(0, 7, 1))
				who:Do("cheer", 1.2)
			end)
			p:After(3, function()
				p:Goal("lid", "tilt", 0)
				p:Sound("gulp")
			end)
		end,
		giant = function(p, who)
			-- It bites her toe. Very gently.
			p:Goal("lid", "tilt", 30)
			p:Sound("pop", 0.6)
			who:Do("hop", 1)
			p:After(1.2, function()
				p:Goal("lid", "tilt", 0)
				p:Sound("giggle", 1.2)
			end)
		end,
	},
}
