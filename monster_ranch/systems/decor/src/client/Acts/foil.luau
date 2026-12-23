-- What the pieces of Foil Fair do.
local Kit = require(script.Parent.Kit)

local V = Vector3.new
local TAU = 2 * math.pi
local DISCO = { 0xFF4FA0, 0x4DB8FF, 0xFFD13D, 0x7BE04A, 0xB07BFF, 0xFF8A3A }

local function colour(hex)
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

return {
	dance = {
		step = function(p, _, beat)
			local s = p.State
			p:Shift("ball", CFrame.Angles(0, p.clock * (if s.on then 2 else 0.4), 0))
			local now = math.floor(beat)
			if now ~= s.beat then
				s.beat = now
				if s.on or now % 4 == 0 then
					for index = 1, 9 do
						p:Glow(
							"tile" .. index,
							colour(DISCO[(index * 5 + now * (if s.on then 7 else 1)) % #DISCO + 1])
						)
					end
				end
				if s.on then
					p:Kick("tile" .. now * 4 % 9 + 1, "up", 0.35)
				end
			end
		end,
		touch = function(p, who)
			p:Busy(8)
			p.State.on = true
			p:Sound("fever", 1, 0.5)
			local function floor(guest, index)
				local a = index * 2.4
				guest.piece = p
				guest:Ride(function(_, t)
					local up = math.abs(math.sin(t * math.pi)) * 0.8
					return p.At
						* CFrame.new(
							math.cos(a) * (index % 3) * 1.8,
							0.95 + up,
							math.sin(a) * (index % 3) * 1.8
						)
						* CFrame.Angles(0, t * 1.5 + index, 0)
				end, 7.4, { act = "dance", out = p:Spot(math.cos(a) * 9, 0, math.sin(a) * 9) })
			end
			floor(who, 0)
			Kit.all(p, 60, 8.2, function(guest, index)
				floor(guest, index)
			end, 0.2)
			for index = 0, 6 do
				p:After(index, function()
					p:Burst(if index % 2 == 0 then "stars" else "confetti", V(0, 8, 0), { size = 1.2 })
				end)
			end
			p:After(8, function()
				p.State.on = nil
			end)
		end,
		giant = function(p, who)
			who:Do("dance", 4)
			p.State.on = true
			p.stage.ctx.Stage.Camera:Shake(0.25, p.At.Position)
			p:Flat(0.4, 0.4)
			p:After(4, function()
				p.State.on = nil
			end)
		end,
	},
	dog = {
		step = function(p, dt)
			-- It comes along, as far as its string allows.
			local s = p.State
			local star = p.stage.me()
			local at = s.at or V(0, 0, 0)
			local want = V(0, 0, 0)
			if star then
				local here = p.At:PointToObjectSpace(star)
				if here.Magnitude < 26 then
					local flat = V(here.X, 0, here.Z)
					local far = math.max(0, math.min(11, flat.Magnitude - 4))
					want = if flat.Magnitude > 0.1 then flat.Unit * far else want
				end
			end
			local way = want - at
			local moves = way.Magnitude > 0.4
			if moves then
				at += way.Unit * math.min(way.Magnitude, dt * 9)
				s.yaw = math.atan2(way.X, way.Z)
			end
			if moves or s.at ~= at then
				s.at = at
				s.t = (s.t or 0) + dt * (if moves then 1 else 0)
				p:Shift(
					"dog",
					CFrame.new(at.X, 0.8 * math.abs(math.sin((s.t or 0) * 11)), at.Z)
						* CFrame.Angles(0, s.yaw or 0, 0)
				)
			end
		end,
		touch = function(p, who)
			p:Busy(1.6)
			p:Kick("dog", "roll", 24)
			p:Kick("dog", "fat", 0.25)
			p:Sound("squeak", 1.4)
			p:After(0.3, function()
				p:Sound("squeak", 1.7)
				p:Burst("hearts", V(0, 5, 0), { size = 0.8 })
			end)
			who:Do("pet", 1.3)
		end,
		giant = function(p, who)
			-- Whatever you think happens to balloons under giants: it only flies round and round.
			p:Busy(4)
			p:Sound("wind", 1.6, 0.5)
			local s = p.State
			local home = p.parts.dog.shift or CFrame.identity
			p:Run(2.4, function(share, t)
				p.State.at = V(home.X, 0, home.Z)
				local r = 7 * math.sin(share * math.pi)
				p:Kick("dog", "fat", -0.03)
				p:Shift(
					"dog",
					home
						* CFrame.new(math.cos(t * 9) * r, 9 * math.sin(share * math.pi), math.sin(t * 7) * r)
						* CFrame.Angles(t * 11, t * 7, 0)
				)
			end, function()
				s.at = V(home.X, 0.01, home.Z)
				p:Sound("pop", 1.2)
				p:Goal("dog", "fat", 0)
			end)
			who:Do("shy", 1.4)
		end,
	},
	popper = {
		idle = { popper = { sway = 1.5 } },
		touch = function(p)
			p:Busy(2.6)
			p:Goal("popper", "fat", -0.18)
			p:Sound("charge", 1.5, 0.5)
			p:After(0.6, function()
				p:Goal("popper", "fat", 0)
				p:Kick("popper", "tilt", -20)
				p:Kick("popper", "fat", 0.4)
				p:Sound("bang", 1.6, 0.6)
				for index = 0, 3 do
					p:Burst("confetti", V(index - 1.5, 6 + index, 3), { size = 1.6 })
				end
				p:Say("PARTY!")
				Kit.all(p, 40, 1.8, "cheer", 0.05)
			end)
		end,
		giant = function(p, who)
			p:Flat(0.7, 0.4)
			p:Sound("bang", 1.1)
			p:Burst("confetti", V(0, 6, 0), { size = 6 })
			who:Do("cheer", 2)
		end,
	},
	striker = {
		touch = function(p, who)
			-- The heavier the hitter, the higher the star; a player hits like a kitten with big plans.
			p:Busy(3.4)
			local studs = if who.Body then who.Studs else 4
			local power = math.clamp(0.28 + studs / 16 + 0.1 * math.sin(p.clock * 3), 0.25, 1)
			who:Do("hop", 0.8)
			p:After(0.35, function()
				p:Kick("striker", "fat", -0.05)
				p:Sound("land", 0.8)
				p:Burst("dust", V(0, 1, 2.4), { size = 1 })
				p:Sound("rocket", 1.4, 0.5)
				p:Run(0.5 + 0.4 * power, function(share)
					p:Shift("puck", CFrame.new(0, 11 * power * math.sin(share * math.pi / 2), 0))
				end, function()
					if power >= 0.99 then
						p:Kick("bell", "roll", 40)
						p:Sound("bell", 1)
						p:Burst("stars", V(0, 13, 0), { size = 2 })
						p:Say("DING!")
					end
					p:Run(0.7, function(share)
						p:Shift("puck", CFrame.new(0, 11 * power * (1 - share * share), 0))
					end, function()
						p:Shift("puck", nil)
						p:Kick("puck", "up", 0.6)
						p:Sound("bump")
						who:Do(if power >= 0.99 then "proud" else "shy", 1.4)
					end)
				end)
			end)
		end,
		giant = function(p, who)
			-- The bell comes back in a while.
			p:Kick("striker", "fat", -0.2)
			p:Sound("bang", 0.8)
			p:Run(0.25, function(share)
				p:Shift("puck", CFrame.new(0, 11 * share, 0))
			end, function()
				p:Sound("bell", 0.7)
				p:Burst("stars", V(0, 14, 0), { size = 4 })
				p:Say("DING!")
				p:Run(4, function(share)
					p:Shift(
						"bell",
						CFrame.new(0, 160 * share * (1 - share), 0) * CFrame.Angles(share * 40, 0, 0)
					)
				end, function()
					p:Shift("bell", nil)
					p:Kick("bell", "roll", 50)
					p:Sound("bell", 1.2)
				end)
				p:After(1, function()
					p:Shift("puck", nil)
				end)
			end)
			who:Do("proud", 3)
		end,
	},
	lift = {
		idle = { lift = { bob = 0.3, sway = 1, period = 7 } },
		touch = function(p, who)
			p:Busy(11)
			p:Sound("fire", 1.2, 0.5)
			local function high(share)
				return 26
					* math.sin(math.min(1, share * 2.4) * math.pi / 2) ^ 2
					* (
						1
						- math.clamp((share - 0.62) / 0.38, 0, 1) ^ 2 * (3 - 2 * math.clamp((share - 0.62) / 0.38, 0, 1))
					)
			end
			p:Run(10.5, function(share, t)
				p:Shift(
					"lift",
					CFrame.new(1.4 * math.sin(t * 0.8), high(share), 0) * CFrame.Angles(0, t * 0.25, 0)
				)
			end, function()
				p:Shift("lift", nil)
				p:Kick("lift", "fat", -0.08)
				p:Sound("bump")
			end)
			Kit.sit(p, who, "lift", CFrame.new(0, 0.6, 0), 10.4, { act = "stand", out = p:Spot(0, 0, 6) })
			p:After(5, function()
				who:Do("wave", 2)
			end)
		end,
		giant = function(p, who)
			-- She holds on to the basket. For a moment she really thinks so.
			p:Goal("all", "fat", 0.5)
			who:Do("hop", 1)
			p:Sound("creak", 0.5)
			p:After(1.4, function()
				p:Goal("all", "fat", 0)
				p:Kick("all", "up", 14)
				who:Do("shy", 1.5)
			end)
		end,
	},
	robot = {
		idle = { robot = { hop = 0.15, period = 4 } },
		step = function(p, dt)
			Kit.watch(p, "robot", dt, { flat = true, speed = 1.4 })
		end,
		touch = function(p, who)
			p:Busy(3)
			local n = (p.State.n or 0) % 6 + 1
			p.State.n = n
			p:Kick("robot", "tilt", 14) -- a bow
			p:Sound("ready", 1.4)
			p:After(0.5, function()
				p:Say(
					({
						"You have a great nose!",
						"Best ranch ever!",
						"Beep! I like you!",
						"Your pets love you!",
						"You smell of sunshine!",
						"Did you grow? Bravo!",
					})[n],
					{ long = true }
				)
				p:Sound("giggle", 0.8)
				p:Burst("hearts", V(0, 7, 1), { size = 1 })
				who:Do("proud", 1.8)
			end)
		end,
		giant = function(p, who)
			p:Kick("robot", "tilt", -34) -- it looks up, and up
			p:Say("You are ... very ... tall!", { long = true })
			who:Do("proud", 2.4)
			p:Burst("hearts", V(0, 7, 0), { size = 3 })
		end,
	},
	popcorn = {
		idle = {},
		touch = function(p, who)
			p:Busy(4)
			for index = 0, 15 do
				p:After(index * 0.17 - (index * index) * 0.003, function()
					local a = index * 2.4
					p:Kick("popcorn", "fat", 0.06)
					p:Kick("popcorn", "roll", if index % 2 == 0 then 3 else -3)
					p:Sound("pop", 1.2 + 0.05 * (index % 5), 0.6)
					p:Throw("foil/decor_corn", {
						from = p:Spot(0, 7.4, 0),
						to = p:Spot(math.cos(a) * (4 + index % 4), 0.4, 2 + math.sin(a) * (4 + index % 3)),
						height = 5,
						seconds = 0.8,
						stay = 5,
					})
				end)
			end
			p:After(1.6, function()
				who:Do("eat", 2)
				Kit.all(p, 34, 2.6, "eat")
			end)
		end,
		giant = function(p, who)
			p:Kick("all", "fat", -0.5)
			p:Sound("bang", 1.3, 0.6)
			p:Burst("crumbs", V(0, 7, 0), { size = 6 })
			for index = 1, 10 do
				local a = index * 0.63
				p:Throw("foil/decor_corn", {
					from = p:Spot(0, 7, 0),
					to = p:Spot(math.cos(a) * 12, 0.5, math.sin(a) * 12),
					height = 14,
					seconds = 1.4,
					scale = 2,
					stay = 4,
				})
			end
			who:Do("eat", 2)
		end,
	},
	mirror = {
		touch = function(p, who)
			p:Busy(3.4)
			local n = (p.State.n or 0) % 3 + 1
			p.State.n = n
			p:Sound("wobble", 1.2)
			p:Kick("mirror", "fat", 0.12)
			-- What the mirror shows, you are. For a moment.
			local body = who.Body
			if body and not body.gone then
				local tall = who.Studs
				if n < 3 then
					body:Resize(tall * (if n == 1 then 1.7 else 0.55), 0.35)
				end
				for index = 0, 5 do
					p:After(index * 0.4, function()
						if not body.gone then
							body:Squash(if (index + n) % 2 == 0 then 0.35 else -0.35)
						end
					end)
				end
				p:After(2.6, function()
					if not body.gone then
						body:Resize(nil, 0.35)
					end
				end)
			else
				p.stage.head(({ 2, 0.5, 1.6 })[n], 5)
			end
			who:Do("shake", 2)
			p:After(0.6, function()
				p:Sound("giggle", 1.2)
			end)
		end,
		giant = function(p, who)
			who:Do("proud", 2)
			p:After(0.8, function()
				p:Kick("mirror", "tilt", -30)
				p:Sound("surprised", 1.4)
				p:Burst("stars", V(0, 5, 1), { size = 2 })
			end)
		end,
	},
	ferris = {
		step = function(p, dt)
			local s = p.State
			s.speed = (s.speed or 0.12)
				+ ((if s.on then 0.75 else 0.12) - (s.speed or 0.12)) * math.min(1, dt)
			s.a = ((s.a or 0) + dt * s.speed) % TAU
			p:Shift("wheel", CFrame.Angles(0, 0, s.a))
			for index = 1, 6 do
				local a = (index - 1) / 6 * TAU + s.a
				local rest = p.parts["car" .. index].rest.Position
				p:Shift(
					"car" .. index,
					CFrame.new(math.cos(a) * 5.4 - rest.X, 8 + math.sin(a) * 5.4 - rest.Y, 0)
						* CFrame.Angles(0, 0, 0.12 * math.sin(p.clock * 3 + index))
				)
			end
		end,
		touch = function(p, who)
			p:Busy(12)
			p.State.on = true
			p:Sound("bell", 1.4)
			-- Into the car that is lowest just now.
			local function board(guest, nth)
				local list = {}
				for index = 1, 6 do
					table.insert(list, index)
				end
				table.sort(list, function(a, b)
					return p:Frame("car" .. a).Y < p:Frame("car" .. b).Y
				end)
				guest.piece = p
				Kit.sit(
					p,
					guest,
					"car" .. list[nth],
					CFrame.new(0, -1.6, 0) * CFrame.Angles(0, math.pi, 0),
					11,
					{ out = p:Spot(nth * 3 - 6, 0, 9) }
				)
			end
			board(who, 1)
			Kit.all(p, 40, 11.6, function(guest, index)
				if index <= 4 then
					board(guest, index + 1)
				end
			end)
			for index = 0, 10 do
				p:After(index, function()
					p:Note(({ 1, 3, 5, 3 })[index % 4 + 1])
				end)
			end
			p:After(11.4, function()
				p.State.on = nil
			end)
		end,
		giant = function(p)
			p.State.speed = 9 -- like a pinwheel
			p:Sound("whoosh", 0.7)
			p:Burst("stars", V(0, 8, 0), { size = 3 })
		end,
	},
	rockets = {
		idle = {},
		touch = function(p)
			p:Busy(6)
			for index = 1, 3 do
				p:After(index * 1 - 0.6, function()
					local name = "rocket" .. index
					p:Sound("fire", 1.4, 0.5)
					p:Burst("sparks", p.parts[name].rest.Position, { size = 0.8 })
					p:After(0.4, function()
						if index == 2 and (p.State.n or 0) % 2 == 0 then
							-- The shy one: a small pfft.
							p:Kick(name, "up", 1.4)
							p:Sound("sad", 1.8)
							p:Burst("smoke", p.parts[name].rest.Position, { size = 0.6 })
							return
						end
						p:Sound("rocket", 0.9 + 0.2 * index, 0.7)
						p:Run(1.1, function(share)
							p:Shift(
								name,
								CFrame.new(1.4 * math.sin(share * 9), 46 * share * share, 0)
									* CFrame.Angles(0, share * 14, 0)
							)
						end, function()
							local top = p.parts[name].rest.Position + V(0, 46, 0)
							p:Burst(
								({ "legendary", "rare", "rocket" })[index],
								top,
								{ size = 4, colour = colour(DISCO[index]) }
							)
							p:Burst("stars", top, { size = 6, colour = colour(DISCO[index + 3]) })
							p:Sound("bang", 1.2, 0.5)
							p:Shift(name, CFrame.new(0, -3, 0))
							p:After(2, function()
								p:Shift(name, nil)
								p:Kick(name, "up", 1)
								p:Sound("pop")
							end)
						end)
					end)
				end)
			end
			p.State.n = (p.State.n or 0) + 1
			Kit.all(p, 60, 5, function(guest)
				if guest.Body then
					guest.Body:LookAt(p:Spot(0, 40, 0))
					p:After(4.4, function()
						if not guest.Body.gone then
							guest.Body:LookAt(nil)
						end
					end)
				end
			end)
		end,
		giant = function(p, who)
			-- She sits down on the crate.
			p:Flat(0.7, 0.8)
			p:After(0.8, function()
				p:Sound("rocket", 0.6)
				p:Burst("rocket", V(0, 3, 0), { size = 4 })
				who:Fling(24)
			end)
		end,
	},
	river = {
		step = function(p, dt)
			local s = p.State
			s.wild = math.max(1, (s.wild or 1) - dt * 1.2)
			s.a = (s.a or 0) + dt * 0.45 * s.wild
			for index = 1, 3 do
				local a = s.a + (index - 1) * TAU / 3
				local name = "duck" .. index
				local at = CFrame.new(
					3.4 * math.cos(a),
					0.7 + 0.1 * math.sin(p.clock * 3 + index) * s.wild,
					-3.4 * math.sin(a)
				) * CFrame.Angles(0, a + math.pi, 0)
				p:Shift(name, p.parts[name].rest:Inverse() * at)
			end
		end,
		touch = function(p, who)
			p:Busy(1)
			p.State.wild = 6
			p:Sound("splash", 1.2)
			p:Burst("splash", V(3, 1, 0), { size = 1 })
			for index = 1, 3 do
				p:After(index * 0.2, function()
					p:Sound("squeak", 0.8 + 0.25 * index)
					p:Kick("duck" .. index, "up", 0.8)
				end)
			end
			who:Do("hop", 1)
		end,
		giant = function(p, who)
			-- She drinks. A duck is missing. It comes back.
			p:Busy(5)
			who:Do("eat", 2)
			p:Sound("gulp", 0.6)
			p:Goal("duck3", "fat", -0.9)
			p:After(3, function()
				who:Do("sneeze")
				p:After(1, function()
					p:Goal("duck3", "fat", 0)
					p:Kick("duck3", "up", 9)
					p:Sound("squeak", 1.6)
					p:Burst("splash", V(0, 2, 0), { size = 2 })
				end)
			end)
		end,
	},
	drummer = {
		idle = { head = { nod = 4, period = 1 } },
		touch = function(p)
			p:Busy(5)
			local groove = { 1, 2, 1, 1, 2, 1, 2, 2, 1, 2, 1, 1, 2, 2, 1, 2 }
			for index, arm in groove do
				p:After(index * 0.25, function()
					p:Kick("arm" .. arm, "tilt", 44)
					p:Kick("head", "tilt", 6)
					p.stage.ctx.Stage.Band:Hit(
						if index % 4 == 1 then "kick" elseif index % 4 == 3 then "snare" else "hat",
						{ gain = 0.6 }
					)
					if index == #groove then
						p:Kick("all", "up", 1.6)
						p:Sound("clink", 0.8)
						p:Burst("stars", V(0, 7, 0), { size = 1.2 })
					end
				end)
			end
			Kit.all(p, 40, 4.6, "dance")
		end,
		giant = function(p, who)
			for index = 1, 12 do
				p:After(index * 0.09, function()
					p:Kick("arm" .. index % 2 + 1, "tilt", 60)
					p:Sound("land", 0.8 + 0.08 * index, 0.7)
				end)
			end
			who:Do("dance", 2.4)
		end,
	},
}
