-- What the pieces of Painted Forest do.
local Kit = require(script.Parent.Kit)

local V = Vector3.new
local PAINT = { 0xE8556F, 0xF28C3A, 0xF2C14E, 0x5FBF6E, 0x3E8FE0, 0x8A5FD0 }

local function colour(index)
	local hex = PAINT[(index - 1) % #PAINT + 1]
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

local function blot(p, index, at, scale, stay)
	local one = p:Loose("painted/decor_splat", { scale = scale, colour = colour(index), at = at })
	p:After(stay, one.Drop)
	return one
end

return {
	easel = {
		touch = function(p, who)
			-- It looks, it dabs, it looks again; and then: a masterpiece. Of a sort.
			p:Busy(6)
			local n = (p.State.n or 0) + 1
			p.State.n = n
			who:Turn(p:Spot(0, 3, 0))
			who:Do("proud", 3.2)
			for index = 0, 3 do
				p:After(index * 0.6, function()
					p:Kick("easel", "turn", if index % 2 == 0 then 16 else -16)
					p:Kick("canvas", "tilt", -8)
					p:Sound("splat", 1.3 + 0.1 * index, 0.5)
					p:Burst("paint", V(0, 5, 1.4), { size = 0.8, colour = colour(n + index) })
				end)
			end
			p:After(2.5, function()
				-- One big blot, two ears, two eyes: that is you, seen by an easel.
				local face = p:Frame("canvas") * CFrame.new(0, 2.6, 0.45)
				local stay = 3.2
				blot(p, n, face, 1.7, stay)
				for side = -1, 1, 2 do
					blot(
						p,
						n,
						face * CFrame.new(side * 1.2, 1.4, 0.05) * CFrame.Angles(0, 0, side * 0.5),
						0.7,
						stay
					)
					blot(p, n + 4, face * CFrame.new(side * 0.5, 0.3, 0.2), 0.3, stay)
				end
				blot(p, n + 2, face * CFrame.new(0, -0.5, 0.2) * CFrame.Angles(0, 0, 1.57), 0.4, stay)
				p:Kick("canvas", "fat", 0.12)
				p:Sound("ready")
				p:Say("That is you!")
				who:Do("cheer", 1.6)
			end)
		end,
		giant = function(p, who)
			-- She does not fit on the canvas. Only a toe.
			p:Kick("easel", "tilt", -30)
			p:After(0.8, function()
				blot(p, 2, p:Frame("canvas") * CFrame.new(0, 2.4, 0.45), 2.3, 4)
				p:Say("That is your toe!")
				p:Sound("splat", 0.7)
				who:Do("proud", 2)
			end)
		end,
	},
	puddles = {
		idle = { puddles = { breathe = 0.03, period = 3 } },
		touch = function(p, who)
			-- In, and then see where you have been.
			p:Busy(4.4)
			local n = (p.State.n or 0) + 1
			p.State.n = n
			p:Sound("splash", 1.3)
			p:Burst("paint", V(0, 0.6, 0), { size = 1.8, colour = colour(n) })
			if who.Kind == "pet" then
				who:Do("hop", 1)
			end
			for index = 1, 9 do
				p:After(0.3 + index * 0.4, function()
					if not who:Near(p) and who.Kind == "pet" then
						return
					end
					local at = who:At()
					if (at - p.At.Position).Magnitude > 45 then
						return
					end
					local side = if index % 2 == 0 then 0.5 else -0.5
					blot(
						p,
						n,
						CFrame.new(at.X + side, p.At.Y + 0.09, at.Z) * CFrame.Angles(-math.pi / 2, 0, index),
						0.4,
						6
					)
				end)
			end
		end,
		giant = function(p)
			p:Kick("all", "fat", 2)
			p:Sound("splash", 0.5)
			for index = 1, 6 do
				local a = index * 1.05
				p:Burst("paint", V(math.cos(a) * 3, 1, math.sin(a) * 3), { size = 4, colour = colour(index) })
				blot(
					p,
					index,
					p.At
						* CFrame.new(math.cos(a) * 9, 0.09, math.sin(a) * 9)
						* CFrame.Angles(-math.pi / 2, 0, a),
					2.4,
					10
				)
			end
		end,
	},
	falls = {
		idle = { falls = { breathe = 0.008, period = 2 } },
		touch = function(p, who)
			-- One colour at a time runs over you, and off again: a bath that has it all.
			p:Busy(4)
			who:Ride(
				function(_, t)
					return p.At * CFrame.new(0, 0.7, 3) * CFrame.Angles(0, t * 1.6, 0)
				end,
				3,
				{
					act = "stand",
					out = p:Spot(0, 0, 8.5),
					done = function(cut)
						if not cut then
							who:Do("shake", 1.4)
							for index = 1, 6 do
								p:Burst("paint", V(0, 2, 8.5), { size = 1, colour = colour(index) })
							end
						end
					end,
				}
			)
			for index = 1, 6 do
				p:After(index * 0.45, function()
					p:Burst("paint", V(0, 5, 2.6), { size = 1.4, colour = colour(index) })
					p:Note(index)
				end)
			end
			p:Sound("splash", 0.9)
		end,
		giant = function(p, who)
			who:Do("eat", 2)
			p:Sound("gulp", 0.5)
			p:After(2, function()
				p:Sound("burp", 0.6)
				for index = 1, 6 do
					p:Burst("paint", V((index - 3.5) * 2, 12, 2), { size = 3, colour = colour(index) })
				end
			end)
		end,
	},
	swing = {
		idle = { seat = { swing = 3, period = 6 } },
		touch = function(p, who)
			Kit.swing(p, who, "seat", 6.3, V(0, 0, 0), 7)
			-- The brushes paint the air on the way.
			for index = 1, 10 do
				p:After(index * 0.65, function()
					local at = p.At:PointToObjectSpace((p:Frame("seat") * CFrame.new(0, -6.6, 0)).Position)
					p:Burst("paint", at, { size = 0.7, colour = colour(index) })
				end)
			end
		end,
		giant = function(p)
			p:Kick("seat", "tilt", 120)
			p:Kick("swing", "roll", 12)
			p:Sound("whoosh", 0.7)
		end,
	},
	palette = {
		touch = function(p, who)
			local n = (p.State.n or 0) % 3 + 1
			p.State.n = n
			Kit.tune(
				p,
				who,
				{ "dab1", "dab2", "dab3", "dab4", "dab5", "dab6" },
				({ { 1, 2, 3, 4, 5, 6, 5, 3, 1 }, { 6, 4, 5, 3, 4, 2, 1 }, { 1, 1, 5, 5, 6, 6, 5 } })[n],
				0.6,
				function(name, note)
					p:Kick(name, "fat", -0.5)
					p:Burst("paint", p.parts[name].rest.Position, { size = 0.8, colour = colour(note) })
				end
			)
		end,
		giant = function(p, who)
			p:Flat(0.6, 0.5)
			for index = 1, 6 do
				p:Note(index)
				p:Burst(
					"paint",
					p.parts["dab" .. index].rest.Position,
					{ size = 2.6, colour = colour(index) }
				)
			end
			who:Do("hop", 1)
		end,
	},
	can = {
		start = function(p)
			p:Shift("rainbow", CFrame.Angles(0, 0, math.pi)) -- under the grass, where rainbows sleep
		end,
		touch = function(p)
			p:Busy(7)
			p:Kick("can", "fat", -0.2)
			p:Sound("charge", 1.4, 0.5)
			p:After(0.4, function()
				p:Sound("rare", 1.1, 0.6)
				p:Burst("rare", V(0, 5, 0), { size = 1.2 })
				p:Run(1.1, function(share)
					p:Shift("rainbow", CFrame.Angles(0, 0, math.pi * (1 - math.sin(share * math.pi / 2))))
				end)
				for index = 1, 6 do
					p:After(index * 0.16, function()
						p:Note(index)
					end)
				end
				Kit.all(p, 45, 2.4, "cheer")
			end)
			p:After(5.6, function()
				p:Run(0.9, function(share)
					p:Shift("rainbow", CFrame.Angles(0, 0, -math.pi * share * share))
				end, function()
					p:Shift("rainbow", CFrame.Angles(0, 0, math.pi))
					p:Sound("pop", 1.3)
				end)
			end)
		end,
		giant = function(p, who)
			-- She sneezes a rainbow.
			p:Flat(0.7, 0.6)
			who:Do("sneeze")
			p:After(0.6, function()
				p:Sound("rare", 0.8)
				p:Burst("rare", V(0, 8, 0), { size = 5 })
			end)
		end,
	},
	wall = {
		touch = function(p, who)
			-- It wants to be thrown at. It says so with its whole face.
			p:Busy(1)
			local n = (p.State.n or 0) + 1
			p.State.n = n
			local x, y = 3.2 * math.sin(n * 2.4), 3.6 + 2 * math.cos(n * 1.7)
			local goal = p.At * CFrame.new(x, y, 0.62)
			who:Turn(p:Spot(0, 3, 0))
			p:Throw("painted/decor_splat", {
				from = who:At() + V(0, who.Studs * 0.7, 0),
				to = goal.Position,
				height = 2,
				seconds = 0.4,
				scale = 0.35,
				colour = colour(n),
				done = function()
					blot(p, n, goal * CFrame.Angles(0, 0, n), 0.9 + 0.3 * (n % 3), 9)
					p:Kick("wall", "tilt", -8)
					p:Sound("splat", 0.9 + 0.1 * (n % 4))
					p:Burst("paint", V(x, y, 1), { size = 1.2, colour = colour(n) })
					if n % 4 == 0 then
						p:Sound("giggle", 1.1)
						p:Kick("wall", "roll", 5)
					end
				end,
			})
			who:Do("shove", 0.7)
		end,
		giant = function(p, who)
			who:Do("shove")
			p:After(0.4, function()
				p:Sound("splat", 0.4, 1)
				blot(p, 5, p.At * CFrame.new(0, 4, 0.7), 4, 9)
				p:Kick("wall", "tilt", -40)
				p:Burst("paint", V(0, 4, 1), { size = 5, colour = colour(5) })
			end)
		end,
	},
	swirl = {
		step = function(p, dt)
			local s = p.State
			s.speed = (s.speed or 0.5) + ((if s.on then 5 else 0.5) - (s.speed or 0.5)) * math.min(1, dt * 2)
			s.a = ((s.a or 0) + dt * s.speed) % (2 * math.pi)
			p:Shift("arm", CFrame.Angles(0, -s.a, 0))
		end,
		touch = function(p, who)
			p:Busy(5)
			p.State.on = true
			p:Sound("wind", 1.2, 0.6)
			who:Ride(function(share, t)
				local up = math.sin(share * math.pi) ^ 0.5
				return p.At
					* CFrame.Angles(0, -t * 3.4, 0)
					* CFrame.new(1.6, 0.8 + 11 * up + 0.4 * math.sin(t * 3), 0)
			end, 4.4, { act = "fly", out = p:Spot(0, 0, 8) })
			for index = 0, 4 do
				p:After(index * 0.7 + 0.3, function()
					p:Burst("stars", V(0, 3 + index * 2, 0), { size = 1, colour = colour(3) })
				end)
			end
			p:After(4, function()
				p.State.on = nil
			end)
		end,
		giant = function(p, who)
			-- It does its best. One paw leaves the ground.
			p.State.on = true
			p:Sound("effort", 1.4)
			p:Kick("arm", "up", 5)
			p:After(1, function()
				who:Do("hop", 1)
				p.State.on = nil
				p:Burst("stars", V(0, 8, 0), { size = 4 })
			end)
		end,
	},
	frame = {
		touch = function(p, who)
			p:Busy(3)
			who:Ride(function()
				return p.At * CFrame.new(0, 0.6, 0.9) * CFrame.Angles(0, math.pi, 0)
			end, 2.6, { act = "proud", out = p:Spot(0, 0, 7) })
			for index = 0, 2 do
				p:After(0.3 + index * 0.35, function()
					p:Note(1 + index * 2)
				end)
			end
			p:After(1.5, function()
				p:Kick("frame", "fat", 0.12)
				p:Sound("perfect", 1, 0.7)
				p:Burst("legendary", V(0, 6, 1), { size = 1.4 })
				p:Say("MASTERPIECE!")
				Kit.all(p, 40, 1.8, "cheer")
			end)
		end,
		giant = function(p, who)
			-- One eye fills it. It is a very good picture of an eye.
			who:Do("peek", 2.6)
			p:After(1, function()
				p:Kick("frame", "roll", 10)
				p:Say("MASTERPIECE!")
				p:Burst("legendary", V(0, 6, 1), { size = 3 })
			end)
		end,
	},
	tube = {
		touch = function(p, who)
			p:Busy(5)
			for index = 0, 2 do
				p:After(index * 0.3, function()
					p:Kick("tube", "fat", -0.12 - 0.05 * index)
					p:Sound("squeak", 0.8 + 0.2 * index, 0.6)
				end)
			end
			p:After(1, function()
				p:Sound("rocket", 1.2, 0.6)
				p:Sound("splat", 0.8)
				local function high(share)
					return 30 * 4 * share * (1 - share) * 0.9
				end
				p:Run(3.2, function(share, t)
					p:Shift(
						"tube",
						CFrame.new(1.2 * math.sin(t * 5), high(share), 0) * CFrame.Angles(0, t * 4, 0)
					)
					local s = p.State
					if share < 0.55 and t - (s.last or -1) > 0.12 then
						s.last = t
						s.n = (s.n or 0) + 1
						p:Burst("paint", V(0, high(share), 0), { size = 1.6, colour = colour(s.n) })
					end
				end, function()
					p.State.last = nil
					p:Shift("tube", nil)
					p:Kick("tube", "fat", -0.4)
					p:Sound("bump", 0.8)
					p:Burst("paint", V(0, 1, 0), { size = 2, colour = colour(1) })
				end)
			end)
			who:Ride(function()
				return p:Frame("tube") * CFrame.new(0, 7.8, 0)
			end, 4.1, { act = "sit", out = p:Spot(0, 0, 6) })
		end,
		giant = function(p, who)
			-- Stepped on in the middle, like every tube in every bathroom.
			p:Flat(0.85, 1.2)
			p:Sound("splat", 0.5, 1)
			for index = 0, 5 do
				p:After(index * 0.08, function()
					p:Burst("paint", V(0, 1, 3 + index * 2.4), { size = 3, colour = colour(1) })
				end)
			end
			who:Do("shy", 1.8)
		end,
	},
	chameleon = {
		idle = {
			skin = { breathe = 0.02, period = 5, phase = 0 },
			face = { breathe = 0.02, period = 5, phase = 0 },
		},
		touch = function(p, who)
			-- It becomes what is nearest: grass, sky, wool, you. It believes nobody can see it.
			p:Busy(3)
			local n = (p.State.n or 0) + 1
			p.State.n = n
			local from = p.State.now or Color3.fromRGB(95, 191, 110)
			local to = colour(n)
			p.State.now = to
			p:Sound("evolve", 1.6, 0.35)
			p:Run(0.8, function(share)
				p:Glow("skin", from:Lerp(to, share))
			end)
			p:After(0.9, function()
				p:Kick("skin", "fat", 0.1)
				p:Kick("face", "fat", 0.1)
				p:Say(if n % 2 == 0 then "You see nothing." else "Who? Me?", { long = true })
			end)
			who:Do("peek", 1.8)
		end,
		giant = function(p, who)
			-- Under a giant it takes all colours at once.
			p:Busy(3)
			p:Flat(0.6, 0.5)
			p:Run(2.4, function(_, t)
				local at = t * 5
				p:Glow("skin", colour(math.floor(at) + 1):Lerp(colour(math.floor(at) + 2), at % 1))
			end, function()
				p.State.now = colour(4)
				p:Glow("skin", colour(4))
			end)
			who:Do("peek", 2)
		end,
	},
	sunflowers = {
		step = function(p, dt)
			for index = 1, 3 do
				Kit.watch(p, "head" .. index, dt, { most = 0.9, speed = 1 + 0.4 * index })
			end
		end,
		idle = {
			head1 = { sway = 3, period = 4 },
			head2 = { sway = 3, period = 4, phase = 0.3 },
			head3 = { sway = 3, period = 4, phase = 0.6 },
		},
		touch = function(p)
			-- A round in three voices: each comes in a little after the last one.
			p:Busy(5)
			for voice = 1, 3 do
				for index, note in { 1, 2, 3, 1, 3, 4, 5 } do
					p:After((voice - 1) * 0.8 + index * 0.4, function()
						local name = "head" .. voice
						p:Kick(name, "fat", 0.14)
						p:Kick(name, "up", 0.35)
						p:Note(note + (voice - 1) * 2)
					end)
				end
			end
			p:After(4.6, function()
				p:Burst("petals", V(0, 8, 1), { size = 1.4 })
			end)
			Kit.all(p, 34, 4.6, "dance")
		end,
		giant = function(p, who)
			for index = 1, 3 do
				p:Goal("head" .. index, "tilt", -50) -- all three look up at her
				p:After(2, function()
					p:Goal("head" .. index, "tilt", 0)
				end)
			end
			p:Sound("surprised", 1.4)
			who:Do("sneeze")
			p:After(0.8, function()
				p:Burst("petals", V(0, 8, 0), { size = 5 })
			end)
		end,
	},
}
