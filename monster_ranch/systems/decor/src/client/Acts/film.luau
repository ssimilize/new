-- What the pieces of Film City do.
local Kit = require(script.Parent.Kit)

local V = Vector3.new
local TAU = 2 * math.pi

return {
	camera = {
		step = function(p, dt)
			Kit.watch(p, "head", dt, { far = 60, speed = 1.8 })
		end,
		touch = function(p, who)
			-- One, two, three: whoever is near takes a pose.
			p:Busy(3.4)
			for index = 0, 2 do
				p:After(index * 0.5, function()
					p:Kick("head", "fat", -0.06)
					p:Sound("tick", 1 + 0.2 * index)
				end)
			end
			local poses = { "proud", "cheer", "shy", "wave", "sit" }
			p:After(1.1, function()
				who:Do(poses[(p.State.n or 0) % #poses + 1], 2)
				p.State.n = (p.State.n or 0) + 1
				Kit.all(p, 34, 2, function(guest, index)
					guest:Turn(p:Spot(0, 4, 0))
					guest:Do(poses[index % #poses + 1], 1.8)
				end, 0.03)
			end)
			p:After(1.6, function()
				p:Sound("press", 1.4)
				p:Kick("head", "tilt", -10)
				p:Burst("ring", V(0, 5, 2), { size = 2 })
				p:Burst("stars", V(0, 5, 2.4), { size = 1 })
			end)
		end,
		giant = function(p, who)
			p:Kick("head", "tilt", -40)
			who:Do("proud", 2.4)
			p:After(1, function()
				p:Sound("press", 1)
				p:Burst("ring", V(0, 6, 0), { size = 5 })
				p:Kick("camera", "roll", 12) -- its knees gave in
			end)
		end,
	},
	pianola = {
		touch = function(p, who)
			-- It plays with its teeth.
			p:Busy(5)
			local tune = { 1, 1, 3, 5, 5, 3, 1, 4, 4, 6, 8, 8, 6, 5 }
			for index, note in tune do
				p:After(index * 0.3, function()
					p:Kick("teeth", "up", -0.35)
					p:Kick("teeth", "roll", if index % 2 == 0 then 5 else -5)
					p:Kick("pianola", "fat", 0.03)
					p:Note(note)
				end)
			end
			p:After(4.6, function()
				p:Goal("teeth", "up", 0.5)
				p:Sound("giggle", 0.7)
				p:After(0.6, function()
					p:Goal("teeth", "up", 0)
				end)
			end)
			who:Do("dance", 4.4)
			Kit.all(p, 30, 4.6, "dance")
		end,
		giant = function(p, who)
			p:Goal("teeth", "up", -1.5)
			for index = 1, 8 do
				p:After(index * 0.05, function()
					p:Note(9 - index)
				end)
			end
			p:Sound("bang", 0.6, 0.6)
			who:Do("shy", 1.6)
			p:After(1.6, function()
				p:Goal("teeth", "up", 0)
				p:Sound("pop", 0.9)
			end)
		end,
	},
	bananas = {
		touch = function(p, who)
			-- Everybody knows how this ends. Everybody does it anyway.
			p:Busy(3)
			local spot = p.parts.peel.rest.Position
			local to = p:Spot(spot.X + 7, 0, spot.Z + 5)
			p:Sound("slide", 1.4)
			who:Ride(
				function(share)
					local from = p:Spot(spot.X, 0.3, spot.Z)
					local s = 1 - (1 - share) ^ 2
					return p.At.Rotation * CFrame.Angles(0, share * 12, 0) + from:Lerp(to, s)
				end,
				1.3,
				{
					act = "lie",
					out = to,
					done = function(cut)
						if not cut then
							who:Do("tumble", 1.2)
							p:Sound("bump", 1.1)
							p.stage.ctx.Stage.Fx:Burst("stars", to + V(0, 3, 0), { size = 1 })
						end
					end,
				}
			)
			p:Run(1.2, function(share)
				p:Shift(
					"peel",
					CFrame.new(0, 26 * share * (1 - share), 0) * CFrame.Angles(share * 13, share * 9, 0)
				)
			end, function()
				p:Shift("peel", nil)
				p:Kick("peel", "fat", -0.5)
				p:Sound("splat", 1.4, 0.5)
			end)
			p:After(0.7, function()
				p:Kick("bananas", "roll", 14)
				p:Sound("giggle", 1.2)
			end)
		end,
		giant = function(p, who)
			-- The bigger they are ...
			p:Run(2, function(share)
				p:Shift("peel", CFrame.new(0, 90 * share * (1 - share), 0) * CFrame.Angles(share * 20, 0, 0))
			end, function()
				p:Shift("peel", nil)
				p:Sound("splat", 1.2)
			end)
			p:Sound("slide", 0.6)
			who:Do("tumble", 2)
			p:After(0.9, function()
				p:Sound("bang", 0.5, 0.7)
				p.stage.ctx.Stage.Camera:Shake(0.5, p.At.Position)
				p:Burst("dust", V(3, 0.4, 3), { size = 6 })
			end)
		end,
	},
	plunger = {
		start = function(p)
			p:Shift("flag", CFrame.new(0, -7, 0))
		end,
		touch = function(p, who)
			p:Busy(5)
			p:Goal("top", "up", -1.7)
			p:Sound("press", 0.6)
			Kit.all(p, 40, 3, "shiver", 0.02)
			who:Do("curl", 1.6)
			-- Nothing. Nothing. And then ...
			for index = 1, 3 do
				p:After(index * 0.45, function()
					p:Sound("tick", 1 + 0.1 * index)
				end)
			end
			p:After(1.9, function()
				p:Goal("top", "up", 0)
				p:Run(0.35, function(share)
					p:Shift("flag", CFrame.new(0, -7 + 7 * share, 0))
				end)
				p:Sound("pop", 0.7)
				p:Burst("confetti", V(3.8, 4, 0), { size = 1.2 })
				p:After(0.4, function()
					p:Sound("giggle", 1)
				end)
			end)
			p:After(4.4, function()
				p:Shift("flag", CFrame.new(0, -7, 0))
			end)
		end,
		giant = function(p, who)
			-- This time it does go off. With confetti.
			p:Goal("top", "up", -2)
			p:After(0.5, function()
				p:Sound("bang", 0.4, 1)
				p:Burst("confetti", V(0, 5, 0), { size = 7 })
				p:Burst("smoke", V(0, 3, 0), { size = 5 })
				who:Fling(18)
				p:Goal("top", "up", 0)
			end)
		end,
	},
	cloud = {
		step = function(p, dt)
			-- It is on its way to whoever is happiest, as far as the string allows.
			local s = p.State
			local star = if s.home then nil else p.stage.star(p, 40)
			local want = V(0, 0, 0)
			if star then
				local here = p.At:PointToObjectSpace(star)
				local flat = V(here.X, 0, here.Z)
				want = if flat.Magnitude > 12 then flat.Unit * 12 else flat
			end
			s.at = (s.at or V(0, 0, 0)):Lerp(want, math.min(1, dt * 0.7))
			p:Shift(
				"cloud",
				CFrame.new(s.at + V(0, 0.4 * math.sin(p.clock * 1.4) + s.at.Magnitude * 0.12, 0))
			)
		end,
		touch = function(p, who)
			p:Busy(3.6)
			p:Goal("cloud", "fat", -0.25)
			p:Sound("rain", 1.2, 0.5)
			for index = 0, 9 do
				p:After(index * 0.28, function()
					local at = p.State.at or V(0, 0, 0)
					p:Burst("splash", V(at.X, 4.4, at.Z), { size = 0.8 })
				end)
			end
			p:After(1.2, function()
				who:Do("shake", 1.4)
			end)
			p:After(3, function()
				p:Goal("cloud", "fat", 0)
				p:Kick("cloud", "fat", 0.3)
				local at = p.State.at or V(0, 0, 0)
				p:Burst("rare", V(at.X, 5, at.Z), { size = 1 })
			end)
		end,
		giant = function(p, who)
			-- Up her nose.
			p:Goal("cloud", "fat", -0.9)
			p:Sound("breath", 0.6)
			p:After(1, function()
				who:Do("sneeze")
				p:After(0.7, function()
					p:Goal("cloud", "fat", 0)
					p:Kick("cloud", "up", 14)
					p:Burst("splash", V(0, 7, 0), { size = 4 })
				end)
			end)
		end,
	},
	clapper = {
		idle = { arm = { nod = 0, swing = 1.5, period = 4 } },
		touch = function(p, who)
			-- Clap: nobody moves. Clap: go on.
			p:Busy(5)
			p:Goal("arm", "roll", 14)
			p:After(0.35, function()
				p:Goal("arm", "roll", -24)
				p:After(0.12, function()
					p:Sound("land", 1.8)
					p:Kick("clapper", "fat", -0.06)
					p:Say("FREEZE!")
					who:Do("proud", 3)
					Kit.all(p, 90, 3.6, function(guest, index)
						guest:Do(({ "proud", "stretch", "sit", "peek" })[index % 4 + 1], 3.2)
					end, 0)
				end)
			end)
			p:After(3.6, function()
				p:Goal("arm", "roll", 14)
				p:After(0.3, function()
					p:Goal("arm", "roll", -24)
					p:Sound("land", 2)
					p:Say("ACTION!")
					p:After(0.7, function()
						p:Goal("arm", "roll", 0)
					end)
				end)
			end)
		end,
		giant = function(p, who)
			p:Goal("arm", "roll", -24)
			p:Sound("bang", 1.2, 0.8)
			p:Say("CUT!")
			who:Do("shy", 2)
			p:After(1, function()
				p:Goal("arm", "roll", 0)
			end)
		end,
	},
	gramophone = {
		step = function(p, dt)
			local s = p.State
			s.speed = (s.speed or 0) + ((if s.on then 4 else 0.4) - (s.speed or 0)) * math.min(1, dt * 2)
			s.a = ((s.a or 0) + dt * s.speed) % TAU
			p:Shift("record", CFrame.Angles(0, -s.a, 0))
		end,
		touch = function(p, who)
			p:Busy(7)
			p.State.on = true
			local tune = { 1, 3, 5, 6, 5, 3, 1, 3, 2, 4, 6, 7, 6, 4, 2, 1 }
			for index, note in tune do
				p:After(index * 0.38, function()
					p:Kick("horn", "fat", 0.14)
					p:Kick("horn", "tilt", -5)
					p:Note(note)
					if index % 4 == 1 then
						p:Burst("ring", V(0, 7, 2), { size = 0.8 })
					end
				end)
			end
			who:Do("dance", 6)
			Kit.all(p, 60, 6.4, "dance")
			p:After(6.4, function()
				p.State.on = nil
			end)
		end,
		giant = function(p, who)
			-- She howls into the horn. It howls back.
			who:Do("cheer", 1.6)
			p:Kick("horn", "fat", 0.9)
			p:Sound("bell", 0.4)
			p:After(1, function()
				p:Kick("horn", "tilt", -40)
				p:Sound("cheer", 0.6)
				p:Burst("ring", V(0, 8, 2), { size = 5 })
			end)
		end,
	},
	spot = {
		step = function(p, dt)
			Kit.watch(p, "lamp", dt, { far = 80, speed = if p.State.on then 5 else 1.5 })
		end,
		touch = function(p, who)
			p:Busy(5)
			p.State.on = true
			local star = p.stage.star(p, 60)
			p:Sound("press", 0.8)
			p:After(0.5, function()
				p:Sound("cheer", 1.1, 0.6)
				if star then
					for index = 0, 3 do
						p:After(index * 0.7, function()
							p.stage.ctx.Stage.Fx:Burst(
								"legendary",
								(p.stage.star(p, 60) or star) + V(0, 1, 0),
								{ size = 1.2 }
							)
						end)
					end
				end
				Kit.all(p, 60, 3.4, function(guest, index)
					if index == 1 then
						guest:Do("proud", 3)
					else
						if star then
							guest:Turn(star)
						end
						guest:Do("cheer", 2.6)
					end
				end)
				who:Do("proud", 2.4)
			end)
			p:After(4.4, function()
				p.State.on = nil
			end)
		end,
		giant = function(p, who)
			p:Kick("lamp", "tilt", -60)
			p:Burst("legendary", V(0, 10, 0), { size = 6 })
			who:Do("proud", 3)
		end,
	},
	director = {
		idle = { megaphone = { sway = 2, period = 5 } },
		touch = function(p, who)
			-- "Louder! Funnier! With more feeling!" Everybody acts what the megaphone says.
			p:Busy(6)
			local n = (p.State.n or 0) % 4 + 1
			p.State.n = n
			local scenes =
				{ { "SAD!", "lie" }, { "FUNNY!", "roll" }, { "WILD!", "shake" }, { "SLOWER!", "yawn" } }
			for index = 0, 1 do
				p:After(0.2 + index * 2.6, function()
					local scene = scenes[(n + index - 1) % 4 + 1]
					p:Kick("megaphone", "tilt", 20)
					p:Kick("megaphone", "fat", 0.3)
					p:Sound("asks", 0.8)
					p:Say(scene[1])
					Kit.all(p, 60, 2.4, scene[2], 0.05)
					who:Do(scene[2], 1.8)
				end)
			end
			p:After(5.2, function()
				p:Say("BRAVO!")
				p:Sound("cheer")
				p:Burst("hearts", V(0, 7, 0), { size = 1.2 })
			end)
		end,
		giant = function(p, who)
			-- On his chair. He does not dare to say anything.
			p:Flat(0.8, 1.6)
			who:Do("sit", 1.6)
			p:After(1.7, function()
				p:Say("... perfect!")
			end)
		end,
	},
	lamp = {
		idle = { body = { sway = 2.5, period = 4 } },
		touch = function(p, who)
			-- Singing in the rain, without rain.
			p:Busy(5)
			p:Run(4.6, function(share, t)
				local big = math.sin(share * math.pi) ^ 0.4
				p:Shift(
					"body",
					CFrame.new(0, 0.5 * math.abs(math.sin(t * 5)) * big, 0)
						* CFrame.Angles(0.15 * big * math.sin(t * 2.5), t * 2, 0.3 * big * math.sin(t * 5))
				)
			end, function()
				p:Shift("body", nil)
				p:Kick("body", "tilt", 26) -- a bow
			end)
			for index = 0, 11 do
				p:After(index * 0.4, function()
					p:Sound(if index % 2 == 0 then "bump" else "clink", 1.5, 0.4)
				end)
			end
			who:Do("dance", 4.4)
			Kit.all(p, 24, 4.4, "dance")
		end,
		giant = function(p)
			p:Kick("body", "roll", 70)
			p:Sound("creak", 0.6)
			p:After(0.6, function()
				p:Sound("bell", 1.2)
				p:Burst("stars", V(0, 9, 0), { size = 2 })
			end)
		end,
	},
	train = {
		step = function(p, dt)
			local s = p.State
			s.speed = (s.speed or 0.35) + ((if s.on then 1.1 else 0.35) - (s.speed or 0.35)) * math.min(1, dt)
			s.a = ((s.a or 0) + dt * s.speed) % TAU
			for index, name in { "engine", "wagon1", "wagon2" } do
				local a = s.a - (index - 1) * 0.58
				local rest = p.parts[name].rest
				p:Shift(
					name,
					rest:Inverse()
						* CFrame.new(5.9 * math.cos(a), 0.4, -5.9 * math.sin(a))
						* CFrame.Angles(0, a + math.pi, 0)
				)
			end
			s.smoke = (s.smoke or 0) - dt * s.speed
			if s.smoke < 0 then
				s.smoke = 0.45
				p:Burst("smoke", V(5.9 * math.cos(s.a), 4.6, -5.9 * math.sin(s.a)), { size = 0.4 })
			end
		end,
		touch = function(p, who)
			p:Busy(10)
			p.State.on = true
			p:Sound("bell", 1.5)
			for index = 0, 1 do
				p:After(0.4 + index * 0.3, function()
					p:Sound("effort", 2, 0.6) -- toot, toot
					p:Kick("engine", "fat", 0.15)
				end)
			end
			local function board(guest, name)
				guest.piece = p
				Kit.sit(
					p,
					guest,
					name,
					CFrame.new(0, 1.6, 0) * CFrame.Angles(0, math.pi, 0),
					9.4,
					{ out = p:Spot(0, 0, 10) }
				)
			end
			board(who, "wagon1")
			Kit.all(p, 30, 10, function(guest, index)
				if index == 1 then
					board(guest, "wagon2")
				end
			end)
			p:After(9.4, function()
				p.State.on = nil
			end)
		end,
		giant = function(p)
			p.State.speed = 8
			p:Sound("effort", 2.4, 0.8)
			p:Kick("engine", "up", 2)
		end,
	},
	door = {
		step = function(p, dt)
			local s = p.State
			s.speed = (s.speed or 0) * math.max(0, 1 - dt * 0.7)
			if s.speed > 0.02 then
				s.a = ((s.a or 0) + dt * s.speed) % TAU
				p:Shift("wings", CFrame.Angles(0, s.a, 0))
			end
		end,
		touch = function(p, who)
			-- In as you are, out with another hat on.
			p:Busy(3)
			p.State.speed = 7
			p:Sound("whoosh", 1.1)
			p.State.n = (p.State.n or 0) % 5 + 1
			local hat = ({
				"toon/hat_chef",
				"toon/hat_crown",
				"toon/hat_mushroom",
				"toon/hat_party",
				"toon/hat_propeller",
			})[p.State.n]
			who:Ride(
				function(_, t)
					return p.At * CFrame.Angles(0, t * 5.6, 0) * CFrame.new(1.6, 0.4, 0)
				end,
				2.2,
				{
					act = "run",
					out = p:Spot(0, 0, 7.5),
					done = function(cut)
						if not cut then
							who:Hat(hat, 40)
							who:Do("proud", 1.6)
							p:Sound("ready")
						end
					end,
				}
			)
		end,
		giant = function(p, who)
			p.State.speed = 26
			p:Sound("whoosh", 0.6)
			p:Burst("dust", V(0, 1, 0), { size = 4 })
			who:Do("peek", 2)
		end,
	},
}
