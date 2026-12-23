-- What the pieces of Toon Meadows do.
local Kit = require(script.Parent.Kit)

local V = Vector3.new
local KEYS = { "key1", "key2", "key3", "key4", "key5", "key6", "key7" }
local HATS =
	{ "toon/hat_crown", "toon/hat_party", "toon/hat_chef", "toon/hat_mushroom", "toon/hat_propeller" }
local TUNES = { { 1, 3, 5, 6, 5, 3, 1 }, { 5, 3, 5, 3, 1, 2, 1 }, { 1, 2, 3, 5, 7, 6, 5 } }

local function boing(p, who, studs)
	p:Kick("cap", "fat", -0.45)
	p:Sound("bounce", 1.5 - 0.05 * studs)
	who:Fling(studs)
	p:Burst("stars", V(0, 5, 0), { size = 0.7 })
end

local function press(p)
	return function(name)
		p:Kick(name, "up", -0.35)
		p:Burst("ring", p.parts[name].rest.Position + V(0, 0.5, 0), { size = 0.4, normal = V(0, 1, 0) })
	end
end

return {
	bouncer = {
		idle = { cap = { breathe = 0.02 } },
		touch = function(p, who)
			-- Three in a row are three heights.
			local s = p.State
			s.row = if p.clock - (s.last or -9) < 2.6 then math.min(4, s.row + 1) else 1
			s.last = p.clock
			boing(p, who, 7 + 5 * s.row)
			if s.row == 4 then
				p:Say("Boing!")
				p:Burst("confetti", V(0, 6, 0))
			end
		end,
		pet = function(p, who)
			who:Ride(function(_, t)
				local s = t / 0.75 % 1
				return p.At * CFrame.new(0, 4.9 + 26 * s * (1 - s), 0) * CFrame.Angles(0, t * 2, 0)
			end, 4.5, { act = "stand", out = p:Spot(0, 0, 6) })
			for index = 0, 5 do
				p:After(0.05 + index * 0.75, function()
					p:Kick("cap", "fat", -0.4)
					p:Sound("bounce", 1 + 0.1 * index, 0.7)
				end)
			end
		end,
		giant = function(p, who)
			p:Flat(0.85, 0.5)
			p:After(0.5, function()
				p:Sound("bounce", 0.4, 1)
				who:Fling(14)
			end)
		end,
	},
	slide = {
		idle = { slide = { breathe = 0.012, period = 6 } },
		touch = function(p, who)
			Kit.slide(
				p,
				who,
				{ V(0, 0, -9), V(0, 5.4, -6.4), V(0, 9.6, -3), V(0, 7, -0.6) },
				{ V(0, 7, 0.2), V(0, 4.4, 2.6), V(0, 2.2, 5.6), V(0, 1.4, 8), V(0, 1.7, 9.8) },
				V(0, 0, 12.5)
			)
			p:After(2.8, function()
				p:Kick("slide", "tilt", 4)
				p:Sound("gulp", 0.7)
			end)
		end,
		giant = function(p, who)
			-- She thinks it is an ice cream.
			who:Do("eat", 1.4)
			p:Kick("all", "tilt", -12)
			p:Sound("giggle", 0.8)
			p:After(0.6, function()
				p:Kick("all", "tilt", -12)
				p:Burst("splash", V(0, 5, 4), { size = 1.4 })
			end)
		end,
	},
	piano = {
		touch = function(p, who)
			p.State.tune = (p.State.tune or 0) % #TUNES + 1
			Kit.tune(p, who, KEYS, TUNES[p.State.tune], 0.3, press(p))
		end,
		giant = function(p)
			-- All keys at once.
			for index, name in KEYS do
				p:Kick(name, "up", -0.8)
				p:Note(index)
			end
			p:Kick("all", "fat", -0.4)
			p:Sound("bang", 0.7, 0.5)
			p:After(0.3, function()
				p:Say("PLONK!")
			end)
		end,
	},
	fountain = {
		idle = { water = { breathe = 0.05, period = 1 } },
		touch = function(p, who)
			if p.State.empty then
				p:Sound("sad")
				p:Kick("fountain", "roll", 3)
				return
			end
			p:Busy(1.6)
			p:Kick("water", "fat", 0.6)
			p:Sound("splash")
			p:Burst("splash", V(0, 5, 0), { size = 1.6 })
			p:After(0.35, function()
				p:Burst("rare", V(0, 7, 0), { size = 0.5 }) -- a small rainbow in it
				who:Do("shake", 1.2)
			end)
		end,
		giant = function(p, who)
			-- She drinks it all. It takes a while until the frog has forgiven her.
			who:Turn(p:Spot(0, 1, 0))
			who:Do("eat", 2)
			p.State.empty = true
			for index = 0, 4 do
				p:After(0.3 * index + 0.3, function()
					p:Sound("gulp", 0.6)
				end)
			end
			p:Goal("water", "fat", -0.92)
			p:Run(1.8, function(share)
				p:Shift("water", CFrame.new(0, -1.6 * share, 0))
			end)
			p:After(2.2, function()
				p:Sound("burp", 0.7)
				p:Burst("bubbles", V(0, 2, 0), { size = 1.2 })
				p:Kick("fountain", "turn", 25)
			end)
			p:After(14, function()
				p.State.empty = nil
				p:Shift("water", nil)
				p:Goal("water", "fat", 0)
				p:Kick("water", "fat", 0.8)
				p:Sound("splash")
			end)
		end,
	},
	swing = {
		idle = { swing = { bob = 0.25, sway = 1.2, period = 8 }, seat = { swing = 3, period = 6 } },
		touch = function(p, who)
			Kit.swing(p, who, "seat", 7.8, V(0, 0, 0), 7)
		end,
		giant = function(p)
			-- One breath, and it rains.
			p:Kick("swing", "fat", -0.3)
			p:Sound("rain", 1, 0.5)
			for index = 0, 5 do
				p:After(index * 0.25, function()
					p:Burst("splash", V(0, 9, 0), { size = 1 })
				end)
			end
		end,
	},
	box = {
		idle = { box = { hop = 0.12, period = 8 } },
		touch = function(p, who)
			p:Busy(4.4)
			-- It waits a little too long.
			for index = 0, 2 do
				p:After(index * 0.4, function()
					p:Kick("box", "roll", if index % 2 == 0 then 4 else -4)
					p:Sound("creak", 1.2 + 0.2 * index, 0.5)
				end)
			end
			p:After(1.5, function()
				p:Goal("lid", "tilt", -110)
				p:Run(0.35, function(share)
					p:Shift("duck", CFrame.new(0, 5.4 * math.sin(share * math.pi / 2), 0))
				end)
				p:Goal("duck", "fat", 0.35)
				p:Kick("duck", "roll", 22)
				p:Sound("squeak", 1.3)
				p:Sound("bounce", 1.2)
				p:Burst("confetti", V(0, 5, 0))
				p:Say("BOO!")
				who:Do("tumble", 1.2)
			end)
			p:After(3.6, function()
				p:Goal("duck", "fat", 0)
				p:Run(0.5, function(share)
					p:Shift("duck", CFrame.new(0, 5.4 * (1 - share), 0))
				end, function()
					p:Shift("duck", nil)
				end)
				p:Goal("lid", "tilt", 0)
			end)
		end,
		giant = function(p, who)
			p:Flat(0.8, 1)
			p:After(1.1, function()
				-- What was in it is on her nose now.
				p:Say("BOO!")
				p:Burst("confetti", V(0, 5, 0), { size = 2 })
				who:Do("sneeze")
			end)
		end,
	},
	bowl = {
		touch = function(p, who)
			p:Busy(2.6)
			if who.Kind == "pet" then
				who:Turn(p:Spot(0, 1, 0))
			end
			who:Do("eat", 1.6)
			p:Goal("berries", "fat", -0.85)
			p:Sound("eat")
			p:Burst("crumbs", V(0, 2, 0))
			p:After(1.7, function()
				-- Nobody has ever seen the bottom.
				p:Goal("berries", "fat", 0)
				p:Kick("berries", "fat", 0.7)
				p:Sound("pop")
				p:Burst("hearts", V(0, 3, 0), { size = 0.6 })
			end)
		end,
		giant = function(p, who)
			who:Do("eat", 1)
			p:Kick("all", "up", 5)
			p:Goal("berries", "fat", -0.9)
			p:Sound("gulp", 0.5)
			p:After(1, function()
				p:Goal("berries", "fat", 0)
				p:Kick("berries", "fat", 1.2)
				p:Burst("crumbs", V(0, 4, 0), { size = 3 })
			end)
		end,
	},
	cannon = {
		touch = function(p, who)
			p:Busy(3)
			p.State.hat = (p.State.hat or 0) % #HATS + 1
			local hat = HATS[p.State.hat]
			p:Kick("barrel", "fat", 0.3)
			p:Sound("charge", 1.3, 0.6)
			p:After(0.9, function()
				p:Kick("barrel", "tilt", -26)
				p:Kick("cannon", "fat", -0.2)
				p:Sound("bang", 1.4, 0.7)
				p:Burst("smoke", V(0, 5.5, 3))
				p:Burst("confetti", V(0, 6, 4))
				local mouth = p:Spot(0, 5.5, 3)
				local hit = Kit.all(p, 45, 3.2, function(guest, index)
					p:Throw(HATS[(p.State.hat + index) % #HATS + 1], {
						from = mouth,
						to = guest:At() + V(0, guest.Studs, 0),
						height = 12,
						seconds = 1,
						done = function()
							guest:Hat(HATS[(p.State.hat + index) % #HATS + 1], 20)
							guest:Do("proud", 1.4)
						end,
					})
				end, 0.15)
				if who.Kind == "player" and who:Near(p) or hit == 0 then
					p:Throw(hat, {
						from = mouth,
						to = if who:Near(p) then who:At() + V(0, who.Studs, 0) else p:Spot(3, 0, 12),
						height = 16,
						seconds = 1.2,
						stay = if who:Near(p) then nil else 3,
						done = function()
							who:Hat(hat, 30)
						end,
					})
				end
			end)
		end,
		giant = function(p, who)
			-- One barrel, one giant, far too small a hat.
			p:Flat(0.6, 0.4)
			p:After(0.5, function()
				p:Sound("bang", 0.7)
				p:Burst("smoke", V(0, 4, 0), { size = 2 })
				who:Hat("toon/hat_party", 25)
				who:Do("proud", 2)
			end)
		end,
	},
	sign = {
		idle = { arrow1 = { sway = 2 }, arrow2 = { sway = 2 } },
		touch = function(p)
			p:Busy(3.2)
			p:Sound("whoosh")
			for index = 1, 3 do
				Kit.whirl(p, "arrow" .. index, (3 + index) * (if index == 2 then -1 else 1), 2 + 0.3 * index)
			end
			p:After(2.9, function()
				-- And the star of today is ...
				local star = p.stage.star(p, 60)
				if star then
					local way = p.At:VectorToObjectSpace(star - p.At.Position)
					local yaw = math.deg(math.atan2(way.X, way.Z))
					for index = 1, 3 do
						local own = p.Row.parts[index + 1][5] or 0
						p:Goal("arrow" .. index, "turn", (yaw - own - 90 + 180) % 360 - 180)
					end
					p.stage.ctx.Stage.Fx:Burst("stars", star + V(0, 3, 0), { size = 1 })
				end
				p:Sound("ready")
			end)
		end,
		giant = function(p)
			-- The arrows go round until they are quite sick.
			for index = 1, 3 do
				Kit.whirl(p, "arrow" .. index, 9, 4)
			end
			p:Kick("all", "roll", 18)
			p:Sound("creak", 0.6)
		end,
	},
	tree = {
		idle = { crown = { sway = 2.5, breathe = 0.012, period = 6 } },
		touch = function(p)
			p:Busy(4)
			p:Goal("crown", "fat", 0.18)
			p:Sound("breath", 1.2)
			p:After(0.9, function()
				p:Goal("crown", "fat", 0)
				p:Kick("crown", "fat", -0.35)
				p:Kick("crown", "tilt", 26)
				p:Sound("sneeze", 0.9)
				p:Burst("petals", V(0, 7, 2), { size = 1.6 })
				for index = 1, 6 do
					local a = index * 1.05 + p.phase * 6
					p:Throw("toon/decor_apple", {
						from = p:Spot(math.cos(a) * 2, 7, math.sin(a) * 2),
						to = p:Spot(math.cos(a) * (5 + index % 3 * 1.6), 0.4, 3 + math.sin(a) * 5),
						height = 3,
						seconds = 0.7 + 0.08 * index,
						stay = 5,
					})
				end
				p:After(0.9, function()
					Kit.all(p, 30, 1.8, "eat")
				end)
			end)
		end,
		giant = function(p, who)
			p:Kick("all", "roll", 14)
			p:Sound("rustle", 0.6)
			p:After(0.5, function()
				p:Burst("petals", V(0, 8, 0), { size = 3 })
				p:Sound("sneeze", 0.7)
				who:Do("sneeze")
			end)
		end,
	},
	hole = {
		touch = function(p, who)
			-- In at one, out at the other.
			p:Busy(1.8)
			local a, b = p.parts.a.rest.Position, p.parts.b.rest.Position
			local here = p.At:PointToObjectSpace(who:At())
			local from, to = "a", "b"
			if (here - b).Magnitude < (here - a).Magnitude then
				a, b, from, to = b, a, "b", "a"
			end
			p:Kick(from, "fat", 0.5)
			p:Sound("slide", 1.3)
			who:Ride(function(share)
				if share < 0.5 then
					local s = share * 2
					return p.At * CFrame.new(a.X, -8 * s * s, a.Z) * CFrame.Angles(0, s * 9, 0)
				end
				local s = share * 2 - 1
				return p.At
					* CFrame.new(b.X, -8 + 15 * math.sin(s * math.pi * 0.62), b.Z)
					* CFrame.Angles(0, s * 9, 0)
			end, 1.5, { act = "curl", out = p:Spot(b.X * 1.9, 0, b.Z * 1.9 + 1) })
			p:After(0.8, function()
				p:Kick(to, "fat", 0.7)
				p:Sound("pop", 0.7)
				p:Burst("dust", b, { size = 1 })
			end)
		end,
		giant = function(p, who)
			-- She steps into one, and her foot looks out of the other.
			p:Kick("a", "fat", -0.5)
			p:After(0.3, function()
				p:Kick("b", "up", 6)
				p:Sound("pop", 0.4)
				p:Burst("dust", p.parts.b.rest.Position, { size = 3 })
				who:Do("shy", 2)
			end)
		end,
	},
	snail = {
		start = function(p)
			p.State.gone = 0
		end,
		step = function(p, dt)
			-- Always on her round; nobody has seen her stop.
			local s = p.State
			s.gone += dt * (if s.quick then 2.4 else 0.5)
			local a = s.gone / 3.4
			p:Shift(
				"snail",
				CFrame.Angles(0, a, 0) * CFrame.new(2.6, 0, 0) * CFrame.new(0, 0, 0.35 * math.sin(s.gone * 4))
			)
		end,
		touch = function(p, who)
			p:Busy(9)
			p.State.quick = true
			p:Sound("bell", 1.4)
			Kit.sit(
				p,
				who,
				"snail",
				CFrame.new(0, 6.3, -1) * CFrame.Angles(0, math.pi, 0),
				8.5,
				{ out = p:Spot(0, 0, 8.5) }
			)
			p:After(8.6, function()
				p.State.quick = nil
				p:Sound("bell", 1.1)
			end)
			for index = 1, 8 do
				p:After(index, function()
					p:Burst("dust", p.At:PointToObjectSpace(p:Frame("snail").Position), { size = 0.6 })
				end)
			end
		end,
		giant = function(p)
			p:Kick("snail", "fat", -0.5)
			p.State.quick = true
			p:Sound("squeak", 1.4)
			p:After(3, function()
				p.State.quick = nil
			end)
		end,
	},
	gong = {
		idle = { sun = { sway = 1.5 } },
		touch = function(p)
			p:Busy(2.5)
			p:Kick("sun", "tilt", 34)
			p:Sound("bell", 0.5, 1)
			for index = 0, 2 do
				p:After(index * 0.22, function()
					p:Burst("wave", V(0, 0.3, 0), { size = 1.5 + index })
				end)
			end
			Kit.all(p, 200, 2.4, function(guest, index)
				guest:Do(if index % 3 == 0 then "stretch" elseif index % 3 == 1 then "hop" else "yawn", 2)
			end, 0.06)
		end,
		giant = function(p)
			p:Kick("sun", "tilt", 80)
			p:Sound("bell", 0.3, 1)
			p:Sound("bang", 0.5, 0.6)
			p.stage.ctx.Stage.Camera:Shake(0.3, p.At.Position)
			Kit.all(p, 200, 2.4, "tumble", 0.05)
		end,
	},
}
