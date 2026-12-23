-- What the things of Lantern Nights do: late, warm and a little sleepy.
local Kit = require(script.Parent.Kit)

local V = Vector3.new
local TAU = 2 * math.pi
local DIM = Color3.fromRGB(112, 116, 158)

-- A part goes to a place in the frame of the piece.
local function put(p, name, frame: CFrame)
	p:Shift(name, p.parts[name].rest:Inverse() * frame)
end

-- A spot of a part, in the frame of the piece: for bursts.
local function on(p, name, x, y, z): Vector3
	return p.At:PointToObjectSpace((p:Frame(name) * CFrame.new(x, y, z)).Position)
end

-- On a circle, looking along it.
local function round(radius: number, a: number, y: number): CFrame
	return CFrame.new(math.cos(a) * radius, y, math.sin(a) * radius)
		* CFrame.Angles(0, math.atan2(-math.sin(a), math.cos(a)), 0)
end

local function smooth(x: number): number
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

local BROWN = { Color3.fromRGB(255, 226, 170), Color3.fromRGB(236, 176, 104), Color3.fromRGB(190, 120, 60) }
local SOOT = Color3.fromRGB(70, 58, 60)

return {
	tree = {
		idle = {
			lamp1 = { sway = 5, period = 4.2, phase = 0 },
			lamp2 = { sway = 4, period = 3.7, phase = 0.3 },
			lamp3 = { sway = 3, period = 5.1, phase = 0.6 },
			lamp4 = { sway = 5, period = 4.6, phase = 0.8 },
			lamp5 = { sway = 2, period = 6.3, phase = 0.1 },
			crown = { breathe = 0.012, period = 5 },
		},
		touch = function(p, who)
			-- All out. Then one after the other, each a note higher. The last one is asleep.
			p:Busy(6)
			for index = 1, 5 do
				p:Glow("lamp" .. index, DIM)
			end
			p:Sound("breath", 0.8)
			who:Do("peek", 2)
			for index = 1, 4 do
				p:After(0.2 + index * 0.5, function()
					local name = "lamp" .. index
					p:Glow(name, nil)
					p:Kick(name, "roll", if index % 2 == 0 then 24 else -24)
					p:Kick(name, "fat", 0.18)
					p:Note(index * 2 - 1)
					p:Burst("embers", on(p, name, 0, -2, 0), { size = 0.8 })
				end)
			end
			p:After(3, function()
				p:Sound("snore", 1.3)
				p:Burst("zzz", on(p, "lamp5", 0, -1.4, 0.6))
			end)
			p:After(4, function()
				p:Glow("lamp5", nil)
				p:Kick("lamp5", "up", 1.6)
				p:Kick("lamp5", "roll", 46)
				p:Kick("crown", "fat", 0.12)
				p:Note(12)
				p:Sound("surprised", 1.3)
				p:Say("I was awake!")
				p:Burst("legendary", on(p, "lamp5", 0, -2, 0), { size = 1.4 })
				who:Do("cheer", 1.4)
			end)
		end,
		giant = function(p, who)
			-- It rains stars out of its hair.
			p:Kick("crown", "fat", -0.45)
			p:Kick("crown", "up", 2)
			p:Sound("rustle", 0.7)
			for index = 1, 5 do
				p:Kick("lamp" .. index, "roll", 60 - 20 * index)
				p:Kick("lamp" .. index, "up", 1.2)
				p:After(0.12 * index, function()
					p:Note(13 - index * 2)
					p:Burst("stars", V(3 * math.cos(index * 2.4), 8, 3 * math.sin(index * 2.4)), { size = 2 })
				end)
			end
			who:Do("cheer", 1.6)
		end,
	},

	stove = {
		idle = {
			flame = { breathe = 0.07, sway = 3, period = 1.5 },
			mallow = { nod = 2, period = 3.2 },
		},
		touch = function(p, who)
			p:Busy(9.5)
			local seat = V(2.71, 1.55, 3.47)
			who:Ride(function()
				return p.At * CFrame.lookAt(seat, V(0, 1.55, 0))
			end, 7.4, { out = p:Spot(4.6, 0, 6) })
			p:Sound("fire", 1.1)
			-- It turns on its stick and has been looking forward to this all day.
			p:Run(5, function(share, t)
				p:Shift(
					"mallow",
					CFrame.Angles(0.05 * math.sin(t * 2.6), 0.05 * math.sin(t * 1.9), 0)
						* CFrame.Angles(0, 0, 0.5 * math.sin(share * TAU * 2))
				)
			end, function()
				p:Shift("mallow", nil)
			end)
			for index, word in { "Warm!", "Warmer!", "GOLDEN!" } do
				p:After(index * 1.4, function()
					p:Glow("mallow", BROWN[index])
					p:Kick("mallow", "fat", 0.1 + 0.08 * index)
					p:Kick("flame", "fat", 0.15)
					p:Say(word)
					p:Sound("giggle", 1 + 0.15 * index)
					p:Burst("embers", on(p, "flame", 0, 2.4, 0), { size = 0.8 })
				end)
			end
			if who.Kind == "pet" then
				-- Somebody has been waiting for exactly this moment.
				p:After(5.4, function()
					who:Do("eat", 1.2)
					p:Sound("gulp", 1)
					p:Goal("mallow", "fat", -0.97)
					p:Burst("crumbs", on(p, "mallow", 0, 0, 2.9), { size = 0.8 })
				end)
			else
				p:After(5.4, function()
					p:Sound("pop", 0.7)
					p:Glow("mallow", SOOT)
					p:Kick("mallow", "fat", 0.7)
					p:Burst("smoke", on(p, "mallow", 0, 0.4, 2.9), { size = 1.2 })
					p:Say("Poof. Worth it.", { long = true })
					who:Do("shy", 1.6)
				end)
			end
			p:After(8.4, function()
				p:Glow("mallow", nil)
				p:Goal("mallow", "fat", 0)
				p:Kick("mallow", "fat", 0.4)
				p:Sound("pop", 1.5)
				p:Say("Again!")
			end)
		end,
		giant = function(p, who)
			-- One breath of hers, and it is dark.
			who:Do("sneeze", 1.2)
			p:After(0.5, function()
				p:Goal("flame", "fat", -0.96)
				p:Sound("breath", 0.6)
				p:Burst("smoke", V(0, 2, 0), { size = 3 })
			end)
			p:After(1.7, function()
				p:Say("Hey!")
			end)
			p:After(2.2, function()
				p:Goal("flame", "fat", 0)
				p:Kick("flame", "fat", 0.7)
				p:Sound("fire", 0.8)
				p:Burst("embers", V(0, 3, 0), { size = 3 })
			end)
		end,
	},

	boats = {
		idle = {
			boat1 = { bob = 0.07, sway = 3, period = 3.1, phase = 0 },
			boat2 = { bob = 0.07, sway = 3, period = 3.6, phase = 0.4 },
			boat3 = { bob = 0.06, sway = 4, period = 2.7, phase = 0.7 },
		},
		touch = function(p, who)
			-- Once round the pond. The captain has read the rules and found nothing about the middle.
			local seconds = 6
			p:Busy(seconds + 1.6)
			p:Say("Ready, steady ...")
			p:Sound("ready", 1.2)
			who:Do("cheer", 1.2)
			p:After(0.9, function()
				p:Sound("bell", 1.5)
				for index = 1, 2 do
					local name = "boat" .. index
					local rest = p.parts[name].rest
					local from = math.atan2(rest.Position.Z, rest.Position.X)
					local far = (rest.Position * V(1, 0, 1)).Magnitude
					p:Run(seconds - 0.4 * index, function(share, t)
						local at = round(
							far,
							from + smooth(share) * TAU,
							rest.Position.Y + 0.05 * math.sin(t * 7)
						) * CFrame.Angles(0, 0, 0.1 * math.sin(t * 5))
						put(p, name, rest:Lerp(at, math.min(1, share * 8, (1 - share) * 8)))
					end, function()
						p:Shift(name, nil)
					end)
				end
				local rest = p.parts.boat3.rest
				local home = rest.Position
				local from, far = math.atan2(home.Z, home.X), (home * V(1, 0, 1)).Magnitude
				p:Run(4.4, function(share, t)
					local at
					if share < 0.42 then
						-- Straight through, both hands on the spoon.
						local s = smooth(share / 0.42)
						at = CFrame.new(home:Lerp(V(-home.X, home.Y, -home.Z), s))
							* CFrame.Angles(0, math.atan2(-home.X, -home.Z), 0)
					else
						at = round(far, from + math.pi + smooth((share - 0.42) / 0.58) * math.pi, home.Y)
					end
					at *= CFrame.Angles(0.12 * math.sin(t * 9), 0, 0.12 * math.sin(t * 6))
					put(p, "boat3", rest:Lerp(at, math.min(1, share * 8, (1 - share) * 8)))
				end, function()
					p:Shift("boat3", nil)
					p:Kick("boat3", "up", 1.2)
					p:Say("First! Again!")
					p:Sound("perfect", 1)
					p:Burst("confetti", on(p, "boat3", 0, 2, 0), { size = 0.9 })
				end)
				p:After(0.9, function()
					p:Say("Shortcut!")
					p:Sound("giggle", 1.2)
				end)
				for index = 0, 4 do
					p:After(index * 0.8, function()
						p:Burst("splash", on(p, "boat3", 0, 0, -1.4), { size = 0.5 })
						p:Sound("splash", 1.6, 0.4)
					end)
				end
			end)
		end,
		giant = function(p, who)
			-- A wave as high as a house.
			p:Sound("splash", 0.5)
			p:Burst("splash", V(0, 1, 0), { size = 5 })
			for index = 1, 3 do
				local name = "boat" .. index
				p:Run(1.7 + 0.2 * index, function(share)
					p:Shift(
						name,
						CFrame.new(0, (26 + 8 * index) * share * (1 - share), 0)
							* CFrame.Angles(0, 0, smooth(share) * TAU)
					)
				end, function()
					p:Shift(name, nil)
					p:Kick(name, "up", -0.4)
					p:Burst("splash", on(p, name, 0, 0, 0), { size = 0.9 })
					p:Sound("splash", 1.1 + 0.1 * index)
				end)
			end
			p:After(0.8, function()
				p:Say("A storm! I LOVE storms!", { long = true })
			end)
			who:Do("shake", 1.6)
		end,
	},

	hammock = {
		idle = { moon = { nod = 3, breathe = 0.015, period = 5 } },
		touch = function(p, who)
			-- Rocked in its sleep. It yawns, and a yawn has never stayed alone.
			p:Busy(6)
			p:Sound("creak", 0.9)
			p:Run(5.4, function(share, t)
				local wide = 0.42
					* math.sin(math.min(1, share * 5) * math.pi / 2)
					* (1 - smooth(share * 1.6 - 0.6))
				p:Shift("moon", CFrame.Angles(wide * math.sin(t * 2.3), 0, 0.12 * wide * math.sin(t * 1.4)))
			end, function()
				p:Shift("moon", nil)
			end)
			local n = (p.State.n or 0) % 4 + 1
			p.State.n = n
			p:After(1, function()
				p:Say(
					({
						"Five more minutes ...",
						"Is it night yet?",
						"No, YOU are full ...",
						"Shhh. I am working.",
					})[n],
					{ long = true }
				)
				p:Sound("yawn", 0.7)
				p:Kick("moon", "fat", 0.16)
				who:Do("yawn", 1.8)
			end)
			p:After(1.7, function()
				Kit.all(p, 40, 1.8, "yawn", 0.35)
			end)
			for index = 0, 2 do
				p:After(2.6 + index, function()
					p:Sound("snore", 0.7)
					p:Burst("zzz", on(p, "moon", 1.2, 0.4, 2))
				end)
			end
		end,
		giant = function(p, who)
			-- Up, over the trees, awake for the first time in a hundred years. And down, asleep.
			p:Sound("bounce", 0.5)
			p:Run(2.4, function(share)
				p:Shift(
					"moon",
					CFrame.new(0, 60 * share * (1 - share), 0) * CFrame.Angles(0, smooth(share) * TAU, 0)
				)
			end, function()
				p:Shift("moon", nil)
				p:Kick("moon", "up", -1.4)
				p:Kick("moon", "fat", -0.3)
				p:Sound("creak", 0.6)
				p:Sound("snore", 0.6)
				p:Burst("zzz", on(p, "moon", 1.2, 0.4, 2))
			end)
			p:After(1, function()
				p:Say("WHAT a view! Good night.", { long = true })
				p:Burst("stars", V(0, 20, 0), { size = 3 })
			end)
			who:Do("peek", 1.8)
		end,
	},

	parade = {
		start = function(p)
			p.State.a, p.State.w = 2.4, 0
		end,
		step = function(p, dt, beat)
			-- Standing it only breathes from head to tail. Dancing it runs a ring, and whoever holds on is its tail.
			local s = p.State
			s.w += ((if s.on then 1 else 0) - s.w) * math.min(1, dt * 2.4)
			if s.w < 0.002 and not s.on then
				s.w = 0
			end
			s.a = (s.a + dt * 1.15 * s.w) % TAU
			for index, name in { "head", "seg1", "seg2", "seg3", "tail" } do
				local rest = p.parts[name].rest
				local wave = beat * math.pi - index * 0.9
				local up = (0.05 + 0.75 * s.w) * math.max(0, math.sin(wave))
				local at = rest
				if s.w > 0 then
					local ring = round(4.7, s.a - (index - 1) * 0.55, 0)
					at = rest:Lerp(ring, smooth(s.w))
				end
				put(p, name, at * CFrame.new(0, up, 0) * CFrame.Angles(0, 0, 0.07 * s.w * math.cos(wave)))
			end
		end,
		touch = function(p, who)
			p:Busy(10)
			p.State.on = true
			p:Say("Hup! Hup! Hold on!")
			p:Sound("cheer", 1.3)
			local function join(guest, place)
				guest.piece = p
				guest:Ride(
					function(_, t)
						local hop = 0.7 * math.abs(math.sin(t * 5 + place))
						return p.At
							* round(4.7, p.State.a - place * 0.55 - 0.1, hop)
							* CFrame.Angles(0, math.pi, 0)
					end,
					8.4,
					{
						act = "run",
						out = p:Spot(9.5 * math.cos(place), 0, 9.5 * math.sin(place)),
						done = function(cut)
							if not cut then
								guest:Do("cheer", 1.4)
							end
						end,
					}
				)
			end
			join(who, 5)
			Kit.all(p, 40, 8.6, function(guest, index)
				if index <= 3 then
					join(guest, 5 + index)
				end
			end, 0.5)
			for index = 0, 15 do
				p:After(0.4 + index * 0.5, function()
					p:Sound(
						if index % 4 == 3 then "bell" else "wood",
						if index % 2 == 0 then 0.8 else 1.1,
						0.6
					)
					if index % 5 == 2 then
						p:Burst("confetti", on(p, "head", 0, 6, 1), { size = 1 })
					end
				end)
			end
			p:After(8.3, function()
				p.State.on = nil
			end)
			p:After(9.2, function()
				-- One pair of legs has been warning about this.
				p:Kick("seg2", "tilt", 40)
				p:Kick("seg3", "tilt", -24)
				p:Sound("bump", 1.2)
				p:Say("My shoe!")
			end)
		end,
		giant = function(p, who)
			-- Like a concertina, from the tail to the nose.
			for index, name in { "tail", "seg3", "seg2", "seg1", "head" } do
				p:After(index * 0.13, function()
					p:Goal(name, "fat", -0.75)
					p:Sound("squeak", 0.6 + 0.2 * index)
					p:Say("Ow!", { at = name })
				end)
				p:After(1.5 + index * 0.13, function()
					p:Goal(name, "fat", 0)
					p:Kick(name, "fat", 0.5)
					p:Note(index * 2)
				end)
			end
			p:Burst("dust", V(0, 0.5, 0), { size = 3 })
			who:Do("proud", 1.8)
		end,
	},

	lighthouse = {
		idle = {
			eye1 = { sway = 6, period = 3.4, phase = 0 },
			eye2 = { sway = 6, period = 3.9, phase = 0.45 },
		},
		step = function(p, dt)
			local s = p.State
			s.speed = (s.speed or 0.5)
				+ ((if s.on then 4 else 0.5) - (s.speed or 0.5)) * math.min(1, dt * 1.6)
			s.a = ((s.a or 0) + dt * s.speed) % TAU
			p:Shift("beam", CFrame.Angles(0, s.a, 0))
		end,
		touch = function(p, who)
			-- It salutes with both eyes. Everybody the light finds waves back.
			p:Busy(6)
			p.State.on = true
			local n = (p.State.n or 0) % 3 + 1
			p.State.n = n
			p:Kick("eye1", "tilt", 46)
			p:After(0.18, function()
				p:Kick("eye2", "tilt", 46)
			end)
			p:Sound("bell", 0.6)
			p:Say(
				({ "Ahoy! Land ahead!", "Ahoy! Still the same land.", "Full speed ahead!" })[n],
				{ long = true }
			)
			who:Do("wave", 1.8)
			p:After(0.8, function()
				Kit.all(p, 45, 1.6, "wave", 0.3)
			end)
			if n == 3 then
				-- Full speed is one hand's breadth.
				p:Run(4.6, function(share)
					p:Shift("all", CFrame.new(1.1 * math.sin(math.pi * smooth(share)), 0, 0))
				end, function()
					p:Shift("all", nil)
				end)
				for index = 0, 3 do
					p:After(0.4 + index * 0.8, function()
						p:Sound("effort", 1.5)
						p:Burst("dust", V(-4.4, 0.2, 0), { size = 0.5 })
					end)
				end
			end
			p:After(4.6, function()
				p.State.on = nil
			end)
		end,
		giant = function(p, who)
			-- In with the eyes. Only the lamp is still on.
			for index = 1, 2 do
				local name = "eye" .. index
				p:Goal(name, "up", -2.6)
				p:After(1.9 + index * 0.6, function()
					p:Goal(name, "up", 0)
					p:Sound("pop", 0.9 + 0.3 * index)
				end)
			end
			p:Kick("all", "fat", -0.12)
			p:Sound("squeak", 0.8)
			p:After(0.6, function()
				p:Say("Nobody home.")
			end)
			who:Do("peek", 2.2)
		end,
	},
}
