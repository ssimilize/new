-- What the pieces of Fluff Peaks do.
local Kit = require(script.Parent.Kit)

local V = Vector3.new

return {
	globe = {
		idle = {},
		touch = function(p, who)
			-- What happens in the globe happens to the ranch.
			p:Busy(5)
			for index = 0, 4 do
				p:After(index * 0.16, function()
					p:Kick("globe", "roll", if index % 2 == 0 then 12 else -12)
				end)
			end
			p:Sound("clink", 1.3)
			p.stage.ctx.Stage.Camera:Shake(0.25, p.At.Position)
			Kit.all(p, 60, 1.4, "tumble", 0.02)
			p:After(0.9, function()
				p:Burst("snow", V(0, 5, 0), { size = 1 })
				p:Sound("wind", 1.4, 0.4)
				for index = 0, 11 do
					p:After(index * 0.3, function()
						local a = index * 2.4
						p:Burst(
							"snow",
							V(math.cos(a) * (4 + index), 15, math.sin(a) * (4 + index)),
							{ size = 4 }
						)
					end)
				end
			end)
			p:After(1.6, function()
				who:Do("shiver", 1.8)
			end)
		end,
		giant = function(p, who)
			-- She looks in. In there, a very small giant is looking in.
			who:Do("peek", 3)
			p:After(1.4, function()
				p.stage.ctx.Stage.Camera:Shake(0.4, p.At.Position)
				p:Sound("surprised", 0.5)
				for index = 0, 5 do
					p:Burst("snow", V(index * 5 - 12, 18, 0), { size = 6 })
				end
			end)
		end,
	},
	pit = {
		idle = { cloud = { breathe = 0.04, bob = 0.1, period = 5 } },
		touch = function(p, who)
			-- You jump in, it jumps out.
			p:Busy(3.4)
			p:Sound("bounce", 0.7)
			p:Burst("feathers", V(0, 3, 0), { size = 1 })
			p:Run(1.6, function(share)
				p:Shift(
					"cloud",
					CFrame.new(0, 34 * share * (1 - share), 9 * share) * CFrame.Angles(share * 6.28, 0, 0)
				)
			end, function()
				p:Kick("cloud", "fat", -0.4)
				p:Sound("squeak", 0.8)
				p:After(0.6, function()
					p:Run(0.9, function(share)
						p:Shift("cloud", CFrame.new(0, 24 * share * (1 - share), 9 * (1 - share)))
					end, function()
						p:Shift("cloud", nil)
						p:Kick("cloud", "fat", -0.4)
						p:Sound("bounce", 0.8)
					end)
				end)
			end)
			who:Ride(
				function(_, t)
					return p.At * CFrame.new(0, 0.6 + 0.2 * math.sin(t * 4), 0) * CFrame.Angles(0, t, 0)
				end,
				2.6,
				{
					act = "sit",
					out = p:Spot(6, 0, 0),
					done = function(cut)
						if not cut then
							who:Do("shake", 1)
						end
					end,
				}
			)
		end,
		giant = function(p, who)
			p:Goal("cloud", "fat", -0.85)
			p:Sound("purr", 0.6)
			who:Do("lie", 2)
			p:After(2, function()
				p:Goal("cloud", "fat", 0)
				p:Kick("cloud", "up", 16)
				p:Burst("feathers", V(0, 5, 0), { size = 4 })
			end)
		end,
	},
	dryer = {
		idle = { dryer = { breathe = 0.015, period = 6 } },
		touch = function(p, who)
			-- Fluffy. Very fluffy. For a while they are too fluffy for the door.
			p:Busy(4)
			p:Goal("dryer", "fat", 0.1)
			p:Sound("breath", 0.7)
			p:After(0.7, function()
				p:Goal("dryer", "fat", 0)
				p:Kick("dryer", "tilt", 8)
				p:Sound("wind", 1.6, 0.7)
				for index = 0, 6 do
					p:After(index * 0.2, function()
						p:Burst("feathers", V(0, 3, 4 + index * 0.5), { size = 0.8 })
					end)
				end
				who:Do("shake", 1.6)
				local body = who.Body
				if body and not body.gone then
					body:Resize(who.Studs * 1.9, 0.9)
					p:After(1.5, function()
						if not body.gone then
							body:Squash(0.3)
							p:Sound("bounce", 1.3)
							who:Do("proud", 1.6)
						end
					end)
					p.stage.later(8, function()
						if not body.gone then
							body:Resize(nil, 0.5)
							p:Sound("pop", 1.2)
						end
					end)
				else
					p.stage.head(1.9, 8)
				end
			end)
		end,
		giant = function(p, who)
			-- A giant with twice the wool. We will be sweeping for days.
			p:Goal("dryer", "fat", 0.25)
			p:Sound("effort", 0.6)
			p:After(0.9, function()
				p:Goal("dryer", "fat", 0)
				p:Sound("wind", 0.8, 1)
				who:Do("shake", 2)
				p:Burst("feathers", V(0, 9, 0), { size = 7 })
			end)
		end,
	},
	yeti = {
		idle = {
			yeti = { breathe = 0.02, sway = 1, period = 5 },
			arm1 = { nod = 6, period = 5 },
			arm2 = { nod = 6, period = 5, phase = 0.5 },
		},
		touch = function(p, who)
			-- He started it. Or you did.
			p:Busy(5)
			local aim = 0
			local function fling(guest, delay, arm)
				p:After(delay, function()
					p:Goal("arm" .. arm, "tilt", -110)
					p:After(0.3, function()
						p:Goal("arm" .. arm, "tilt", 0)
						p:Kick("arm" .. arm, "tilt", 50)
						p:Sound("whoosh", 1.3, 0.5)
						p:Throw("fluff/decor_snowball", {
							from = p:Spot(if arm == 1 then -2.3 else 2.3, 7, 1),
							to = guest:At() + V(0, guest.Studs * 0.7, 0),
							height = 4,
							seconds = 0.6,
							done = function(loose)
								p.stage.ctx.Stage.Fx:Burst(
									"snow",
									loose.thing:GetPivot().Position,
									{ size = 1.2 }
								)
								p:Sound("splat", 1.5, 0.6)
								guest:Do(if aim % 2 == 0 then "tumble" else "shake", 1)
								aim += 1
							end,
						})
					end)
				end)
			end
			fling(who, 0.1, 1)
			Kit.all(p, 40, 4.6, function(guest, index)
				if index <= 4 then
					fling(guest, index * 0.6, index % 2 + 1)
				end
			end, 0)
			p:After(3.6, function()
				p:Sound("proud", 0.7)
				p:Kick("yeti", "up", 1.5)
			end)
		end,
		giant = function(p, who)
			-- One ball, as big as he can lift.
			p:Goal("arm1", "tilt", -150)
			p:Goal("arm2", "tilt", -150)
			p:Sound("effort", 0.6)
			p:After(1.2, function()
				p:Goal("arm1", "tilt", 0)
				p:Goal("arm2", "tilt", 0)
				p:Throw("fluff/decor_snowball", {
					from = p:Spot(0, 9, 1),
					to = who:At() + V(0, who.Studs * 0.8, 0),
					height = 5,
					seconds = 0.8,
					scale = 4,
					done = function()
						p.stage.ctx.Stage.Fx:Burst("snow", who:At() + V(0, who.Studs * 0.8, 0), { size = 6 })
						p:Sound("splat", 0.6)
						who:Do("sneeze")
					end,
				})
			end)
		end,
	},
	cocoa = {
		idle = {
			mallow1 = { bob = 0.12, sway = 2, period = 4 },
			mallow2 = { bob = 0.12, sway = 2, period = 5 },
			mallow3 = { bob = 0.12, sway = 2, period = 4, phase = 0.5 },
		},
		start = function(p)
			local function steam()
				p:After(1.4, function()
					p:Burst("smoke", V(math.sin(p.clock), 3.4, math.cos(p.clock * 1.3)), { size = 0.5 })
					steam()
				end)
			end
			steam()
		end,
		touch = function(p, who)
			-- One marshmallow each, chin in the cocoa.
			p:Busy(8)
			local function seat(guest, index)
				guest.piece = p
				Kit.sit(
					p,
					guest,
					"mallow" .. index,
					CFrame.new(0, 0.5, 0),
					7,
					{ out = p:Spot(index * 5 - 10, 0, 8) }
				)
			end
			seat(who, 1)
			p:Kick("mallow1", "up", -0.8)
			p:Sound("splash", 0.8)
			Kit.all(p, 40, 7.6, function(guest, index)
				if index <= 2 then
					seat(guest, index + 1)
					p:Kick("mallow" .. index + 1, "up", -0.8)
				end
			end, 0.4)
			p:After(3, function()
				p:Sound("breath", 0.9)
				p:Burst("hearts", V(0, 5, 0), { size = 1 })
			end)
		end,
		giant = function(p, who)
			-- To her it is a mug.
			who:Do("eat", 2)
			for index = 0, 3 do
				p:After(index * 0.4, function()
					p:Sound("gulp", 0.6)
					p:Kick("mallow" .. index % 3 + 1, "up", 2)
				end)
			end
			p:After(2, function()
				p:Sound("burp", 0.5)
				p:Burst("hearts", V(0, 6, 0), { size = 3 })
			end)
		end,
	},
	igloo = {
		idle = {},
		touch = function(p, who)
			-- One goes in. And another. And another. How?
			p:Busy(7)
			local door = V(0, 0.2, 5.5)
			local count = 0
			local function enter(guest, delay, last)
				p:After(delay, function()
					guest.piece = p
					count += 1
					local n = count
					guest:Ride(
						function(share)
							return p.At * CFrame.new(door:Lerp(V(0, -9, 0), share ^ 3))
						end,
						math.max(0.6, last - delay),
						{
							act = "curl",
							out = p:Spot(math.sin(n * 1.1) * 9, 0, 8 + math.cos(n * 1.1) * 4),
							done = function(cut)
								if not cut then
									guest:Do("cheer", 1.4)
								end
							end,
						}
					)
					p:After(0.4, function()
						p:Kick("igloo", "fat", 0.06 + 0.02 * n)
						p:Sound("pop", 0.7 + 0.08 * n)
					end)
				end)
			end
			enter(who, 0, 4.6)
			Kit.all(p, 60, 6.6, function(guest, index)
				enter(guest, 0, 4.6 + index * 0.16 - 0.32 * index)
			end, 0.32)
			for index = 0, 5 do
				p:After(2.6 + index * 0.3, function()
					p:Kick("igloo", "roll", if index % 2 == 0 then 6 else -6)
					p:Kick("igloo", "fat", 0.08)
					p:Sound("giggle", 0.8 + 0.1 * index, 0.5)
				end)
			end
			p:After(4.6, function()
				p:Kick("igloo", "fat", 0.4)
				p:Sound("pop", 0.5)
				p:Burst("snow", V(0, 5, 0), { size = 2 })
			end)
		end,
		giant = function(p, who)
			-- It fits as a hat.
			who:Do("peek", 1.6)
			p:After(1.2, function()
				p:Run(2.4, function(share)
					p:Shift("igloo", CFrame.new(0, who.Studs * 0.9 * math.sin(share * math.pi) ^ 0.5, 0))
				end, function()
					p:Shift("igloo", nil)
					p:Kick("igloo", "fat", -0.3)
					p:Sound("land", 0.7)
					p:Burst("snow", V(0, 1, 0), { size = 3 })
				end)
				who:Do("proud", 2)
			end)
		end,
	},
	sheep = {
		start = function(p)
			-- Over the gate, round the back, over the gate.
			local s = p.State
			local side = 1
			s.count = 0
			local function go()
				p:After(3.6 + 2 * p.phase, function()
					local a, b = -4.6 * side, 4.6 * side
					p:Run(1.6, function(share)
						local up = math.max(0, math.sin(math.clamp((share - 0.25) * 2, 0, 1) * math.pi)) * 4.6
						p:Shift(
							"sheep",
							p.parts.sheep.rest:Inverse()
								* CFrame.new(
									a + (b - a) * share,
									up + 0.3 * math.abs(math.sin(share * 12)),
									1.4
								)
								-- Body and head lie 40 and 72 degrees off in the recipe: both ways she shows her face.
								* CFrame.Angles(0, math.rad(if side > 0 then 90 else 30), 0)
						)
					end, function()
						p:Kick("sheep", "fat", -0.2)
						p:Kick("sheep", "turn", 180)
					end)
					p:After(0.8, function()
						s.count += 1
						if s.wanted then
							s.wanted = false
							p:Say(tostring(s.count))
						end
						p:Kick("gate", "roll", 2)
					end)
					side = -side
					go()
				end)
			end
			go()
		end,
		touch = function(p, who)
			-- Count with them: one ... two ... thr... zzz.
			p:Busy(8)
			local body = who.Body
			who:Turn(p:Spot(0, 2, 0))
			for index = 1, 3 do
				p:After(index * 1.1, function()
					p:Kick("sheep", "up", 3)
					p:Sound("squeak", 0.7 + 0.1 * index)
					p:Say(({ "One ...", "Two ...", "Thr... zzz" })[index])
					p:Burst("feathers", V(0, 3, 1.4), { size = 0.5 })
				end)
			end
			p:After(3.4, function()
				if body then
					who:Do("sleep", 4)
				else
					who:Do("lie", 4)
				end
				p:Sound("snore", 1, 0.5)
				Kit.all(p, 26, 4, "sleep")
			end)
		end,
		giant = function(p, who)
			-- The gate is not the problem. The giant is the gate.
			p:Kick("sheep", "up", 14)
			p:Sound("effort", 1.6)
			p:After(0.9, function()
				p:Say("One GIANT ...")
				who:Do("yawn", 2)
			end)
		end,
	},
	dandelion = {
		idle = { dandelion = { sway = 1.5, period = 6 } },
		touch = function(p, who)
			p:Busy(7)
			p:Goal("dandelion", "fat", 0.08)
			p:Sound("breath", 1.1)
			p:After(0.7, function()
				p:Goal("dandelion", "fat", 0)
				p:Kick("dandelion", "tilt", 14)
				p:Sound("wind", 1.8, 0.5)
				for index = 1, 14 do
					local a = index * 2.4
					local far = 7 + index % 4 * 2
					p:Run(3.4 + index * 0.08, function(share, t)
						p:Shift(
							"seed" .. index,
							CFrame.new(
								math.cos(a) * far * share + math.sin(t * 2 + index),
								7 * share + math.sin(t * 1.3 + index),
								math.sin(a) * far * share
							) * CFrame.Angles(0, t, 0)
						)
						p:Goal("seed" .. index, "fat", -0.9 * share ^ 4)
					end, function()
						p:Shift("seed" .. index, nil)
						p:After(0.1 * index, function()
							p:Goal("seed" .. index, "fat", 0)
							p:Sound("bubble", 1 + 0.05 * index, 0.25)
						end)
					end)
				end
				-- Hold on to one.
				who:Ride(function(share, t)
					local up = 13 * math.sin(share * math.pi) ^ 0.8
					return p.At
						* CFrame.new(1.2 * math.sin(t * 1.6), up, 7 * share)
						* CFrame.Angles(0, t * 0.7, 0)
				end, 3.6, { act = "fly", out = p:Spot(0, 0, 9) })
			end)
		end,
		giant = function(p, who)
			-- It makes her sneeze, and then it is bald.
			who:Do("sneeze")
			p:After(0.8, function()
				for index = 1, 14 do
					local a = index * 2.4
					p:Run(1.6, function(share)
						p:Shift(
							"seed" .. index,
							CFrame.new(math.cos(a) * 30 * share, 14 * share, math.sin(a) * 30 * share)
						)
					end)
					p:After(2.4 + index * 0.1, function()
						p:Shift("seed" .. index, nil)
						p:Kick("seed" .. index, "fat", 0.6)
					end)
				end
				p:Burst("feathers", V(0, 9, 0), { size = 5 })
			end)
		end,
	},
	aurora = {
		idle = {
			ray1 = { sway = 1.5, period = 5, phase = 0 },
			ray2 = { sway = 1.5, period = 5, phase = 0.15 },
			ray3 = { sway = 1.5, period = 5, phase = 0.3 },
			ray4 = { sway = 1.5, period = 5, phase = 0.45 },
			ray5 = { sway = 1.5, period = 5, phase = 0.6 },
			ray6 = { sway = 1.5, period = 5, phase = 0.75 },
		},
		touch = function(p, who)
			-- Run through and the lights ring, one after the other.
			p:Busy(3)
			local up = not p.State.up
			p.State.up = up
			for index = 1, 12 do
				p:After(index * 0.14, function()
					local n = (index - 1) % 6 + 1
					n = if up then n else 7 - n
					p:Kick("ray" .. n, "roll", 14)
					p:Kick("ray" .. n, "fat", 0.08)
					p:Note(n + (if index > 6 then 4 else 0))
					p:Burst("stars", V(n * 1.45 - 5, 4, 0), { size = 0.5 })
				end)
			end
			who:Do("dance", 2)
		end,
		giant = function(p, who)
			for index = 1, 6 do
				p:Kick("ray" .. index, "roll", 45)
				p:Note(index * 2)
			end
			p:Burst("rare", V(0, 9, 0), { size = 5 })
			who:Do("dance", 2.4)
		end,
	},
	bowling = {
		touch = function(p, who)
			-- Pets are the ball. Players push one.
			p:Busy(5)
			local n = (p.State.n or 0) + 1
			p.State.n = n
			local lane = Kit.path(p, { V(0, 0.6, 7), V(0, 0.6, -5) })
			p:Sound("slide", 0.9)
			local function hit()
				p:Sound("clink", 0.7)
				p:Sound("squeak", 1.4)
				local fallen = 0
				for index = 1, 6 do
					-- One always stays. Except on every third go.
					if n % 3 == 0 or index ~= n % 6 + 1 then
						fallen += 1
						p:After(0.05 * index, function()
							p:Goal("pin" .. index, "tilt", -88)
							p:Kick("pin" .. index, "turn", 120 * (if index % 2 == 0 then 1 else -1))
							p:Kick("pin" .. index, "up", 2 + index % 3)
						end)
					else
						p:Kick("pin" .. index, "roll", 24)
					end
				end
				p:After(0.7, function()
					p:Say(if fallen == 6 then "STRIKE!" else tostring(fallen))
					p:Sound(if fallen == 6 then "bullseye" else "ready")
					if fallen == 6 then
						p:Burst("confetti", V(0, 5, -2), { size = 1.6 })
					end
					who:Do(if fallen == 6 then "cheer" else "shy", 1.4)
				end)
				p:After(2.6, function()
					for index = 1, 6 do
						p:Goal("pin" .. index, "tilt", 0)
						p:Kick("pin" .. index, "up", 1)
					end
					p:Sound("squeak", 1.2)
				end)
			end
			if who.Kind == "pet" then
				who:Ride(function(share, t)
					return lane(share)
						* CFrame.new(0, who.Studs * 0.4, 0)
						* CFrame.Angles(-t * 14, 0, 0)
						* CFrame.new(0, -who.Studs * 0.4, 0)
				end, 0.9, { act = "curl", out = p:Spot(5, 0, -2) })
				p:After(0.75, hit)
			else
				who:Do("shove", 0.6)
				p:Throw("fluff/decor_snowball", {
					from = p:Spot(0, 1.6, 7),
					to = p:Spot(0, 1.6, -3),
					height = 0,
					seconds = 0.8,
					spin = 3,
					scale = 1.8,
					done = hit,
				})
			end
		end,
		giant = function(p, who)
			who:Do("hop", 1)
			for index = 1, 6 do
				p:Kick("pin" .. index, "up", 9 + index)
				p:Kick("pin" .. index, "tilt", 60)
			end
			p:Sound("bang", 0.7, 0.6)
			p:Say("STRIKE!")
			p:Burst("confetti", V(0, 6, 0), { size = 4 })
		end,
	},
	snowman = {
		idle = { three = { sway = 2, period = 5 }, two = { sway = 0.8, period = 5 } },
		touch = function(p, who)
			-- He falls apart, and puts himself together again. As well as he remembers.
			p:Busy(5)
			local orders = {
				{ "two", "one", "three" },
				{ "three", "one", "two" },
				{ "one", "two", "three" },
				{ "one", "three", "two" },
				{ "three", "two", "one" },
			}
			local n = (p.State.n or 3) % #orders + 1
			p.State.n = n
			p:Sound("crack", 1.2)
			p:Burst("snow", V(0, 4, 0), { size = 2 })
			who:Do("tumble", 1)
			for index, name in { "one", "two", "three" } do
				local rest = p.parts[name].rest.Position
				local from = p.parts[name].shift or CFrame.identity
				local a = index * 2.1 + n
				local out = CFrame.new(math.cos(a) * 4.5, -rest.Y, math.sin(a) * 4.5) * CFrame.Angles(0, a, 0)
				p:Run(0.7, function(share)
					p:Shift(name, from:Lerp(out, share) + V(0, 6 * share * (1 - share), 0))
				end, function()
					p:Kick(name, "fat", -0.25)
					p:Sound("bump", 1.2 - 0.2 * index, 0.6)
				end)
			end
			local tall = { one = 4.6, two = 2.6, three = 2.4 }
			local y = 0
			for step, name in orders[n] do
				local rest = p.parts[name].rest.Position
				local goal = CFrame.new(0, y - rest.Y, 0)
					* CFrame.Angles(0, if n == 3 then 0 else (step - 2) * 0.6, 0)
				y += tall[name]
				p:After(1.2 + step * 0.6, function()
					local from = p.parts[name].shift or CFrame.identity
					p:Run(0.45, function(share)
						p:Shift(name, from:Lerp(goal, share) + V(0, 10 * share * (1 - share), 0))
					end, function()
						p:Kick(name, "fat", -0.2)
						p:Sound("land", 1 + 0.2 * step, 0.6)
					end)
				end)
			end
			p:After(3.8, function()
				p:Say(if n == 3 then "Perfect!" else "Perfect?")
				p:Sound(if n == 3 then "proud" else "giggle", 1.2)
			end)
		end,
		giant = function(p, who)
			p:Flat(0.9, 1.6)
			p:Burst("snow", V(0, 2, 0), { size = 6 })
			who:Do("shy", 2)
			p:After(1.7, function()
				p:Say("I am fine!")
			end)
		end,
	},
	mammoth = {
		idle = { trunk = { nod = 5, period = 6 }, mammoth = { breathe = 0.012, period = 6 } },
		touch = function(p, who)
			p:Busy(5)
			p:Goal("trunk", "tilt", 30)
			p:Sound("breath", 0.6)
			p:After(0.9, function()
				p:Goal("trunk", "tilt", -40)
				p:Sound("wind", 1, 0.7)
				for index = 0, 9 do
					p:After(index * 0.2, function()
						p:Burst("snow", V(math.sin(index) * 1.5, 10, 7), { size = 2 })
					end)
				end
				who:Ride(
					function(_, t)
						return p.At * CFrame.new(0, 0, 7.5) * CFrame.Angles(0, t * 3, 0)
					end,
					2.4,
					{
						act = "stand",
						done = function(cut)
							if not cut then
								who:Do("shiver", 1.6)
							end
						end,
					}
				)
			end)
			p:After(3.2, function()
				p:Goal("trunk", "tilt", 0)
				p:Sound("proud", 0.5)
			end)
		end,
		giant = function(p, who)
			-- At last somebody his size.
			p:Goal("trunk", "tilt", -50)
			p:Sound("cheer", 0.5)
			who:Do("dance", 3)
			for index = 0, 5 do
				p:After(index * 0.45, function()
					p:Kick("all", "up", 1.2)
					p:Sound("land", 0.6)
				end)
			end
			p:After(3, function()
				p:Goal("trunk", "tilt", 0)
			end)
		end,
	},
}
