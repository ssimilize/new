-- What the pieces of Plush Hills do.
local Kit = require(script.Parent.Kit)

local V = Vector3.new

return {
	bed = {
		idle = { bed = { breathe = 0.012, period = 8 } },
		touch = function(p, who)
			-- A yawn goes round the ranch, and then nobody is awake. Giants too.
			p:Busy(9)
			p:Sound("yawn", 0.7)
			who:Ride(function(_, t)
				return p.At
					* CFrame.new(-1.6, 3.4 + 0.08 * math.sin(t * 2), 0.6)
					* CFrame.Angles(0, math.pi, 0)
			end, 8, { act = "sleep", out = p:Spot(0, 0, 10) })
			local dark = p.stage.near(p) and p.stage.ctx.Stage.Light:Push("dark", nil, 1.4)
			Kit.all(p, 220, 7.6, function(guest)
				guest:Do("yawn", 1.2)
				p:After(1.3, function()
					guest:Do("sleep", 6)
				end)
			end, 0.09)
			for index = 1, 6 do
				p:After(index * 1.1 + 0.8, function()
					p:Burst("zzz", V(-1, 6, -2), { size = 1.4 })
					p:Kick("bed", "fat", 0.03)
				end)
			end
			p:After(8.2, function()
				if dark then
					dark:Release(1.2)
				end
				p.State.dark = nil
				p:Sound("bell", 1.6, 0.5)
			end)
			p.State.dark = dark
		end,
		stop = function(p)
			if p.State.dark then
				p.State.dark:Release(0.2)
			end
		end,
		giant = function(p, who)
			-- It is far too small. She lies down on it anyway.
			p:Goal("all", "fat", -0.6)
			who:Do("sleep", 5)
			p:After(5, function()
				p:Goal("all", "fat", 0)
				p:Kick("all", "fat", 0.5)
				p:Burst("feathers", V(0, 4, 0), { size = 4 })
			end)
		end,
	},
	tomato = {
		idle = { tomato = { breathe = 0.015, period = 4 } },
		touch = function(p, who)
			p:Busy(0.6)
			p:Kick("tomato", "fat", -0.35)
			p:Sound("bounce", 1)
			who:Fling(13)
			for index = 1, 3 do
				p:After(0.05 * index, function()
					p:Kick("pin" .. index, "up", 3 + index)
					p:Sound("clink", 1.2 + 0.2 * index, 0.4)
				end)
			end
		end,
		giant = function(p, who)
			-- Ouch. Then she sees that she is flying.
			p:Flat(0.7, 0.4)
			p:After(0.4, function()
				p:Sound("surprised", 0.6)
				who:Fling(22)
				p:Burst("stars", V(0, 5, 0), { size = 3 })
			end)
		end,
	},
	yarn = {
		touch = function(p, who)
			-- It rolls away, and whoever pushed it runs behind, or on top.
			p:Busy(3.4)
			p:Sound("bounce", 0.8)
			local r, far = 2.9, 7
			local on = who.Kind == "pet"
			if on then
				who:Ride(function(share, t)
					local out = far * math.sin(share * math.pi)
					return p.At
						* CFrame.new(0, 5.8 + 0.3 * math.abs(math.sin(t * 8)), out)
						* CFrame.Angles(0, if share < 0.5 then math.pi else 0, 0)
				end, 3.2, { act = "stand", out = p:Spot(0, 0, 6) })
			end
			p:Run(3.2, function(share)
				local out = far * math.sin(share * math.pi)
				p:Shift("yarn", CFrame.new(0, 0, out) * CFrame.Angles(out / r, 0, 0))
			end, function()
				p:Shift("yarn", nil)
			end)
		end,
		giant = function(p, who)
			-- One kick, over the house, and back.
			who:Do("shove")
			p:Sound("whoosh", 0.7)
			p:Run(2.4, function(share)
				p:Shift("yarn", CFrame.new(0, 90 * share * (1 - share), 0) * CFrame.Angles(share * 25, 0, 0))
			end, function()
				p:Shift("yarn", nil)
				p:Kick("yarn", "fat", -0.5)
				p:Sound("bounce", 0.6)
				p:Burst("dust", V(0, 0.3, 0), { size = 2 })
			end)
		end,
	},
	roo = {
		idle = { roo = { sway = 1.5, period = 4 } },
		touch = function(p, who)
			p:Busy(5)
			for index = 0, 5 do
				p:After(index * 0.75 + 0.3, function()
					p:Sound("bounce", 0.8 + 0.04 * index, 0.6)
				end)
			end
			local function hop(t)
				local s = t / 0.75 % 1
				local a = t / 4.5 * 2 * math.pi
				return CFrame.new(3 * math.sin(a), 9 * s * (1 - s), 3 - 3 * math.cos(a))
					* CFrame.Angles(0, a, 0)
			end
			p:Run(4.5, function(_, t)
				p:Shift("roo", hop(t) * CFrame.Angles(math.rad(-6) * math.cos(t / 0.75 * 6.28), 0, 0))
			end, function()
				p:Shift("roo", nil)
				p:Kick("roo", "fat", -0.1)
			end)
			Kit.sit(
				p,
				who,
				"roo",
				CFrame.new(0, 2.6, 2.3) * CFrame.Angles(0, math.pi, 0),
				4.5,
				{ out = p:Spot(0, 0, 7) }
			)
		end,
		giant = function(p, who)
			-- Room for one more? No.
			p:Goal("roo", "fat", 0.4)
			p:Sound("surprised", 0.8)
			p:After(0.7, function()
				p:Goal("roo", "fat", 0)
				p:Kick("roo", "up", 6)
				who:Do("shy", 1.6)
			end)
		end,
	},
	tunnel = {
		idle = {
			head = { sway = 1.5, period = 4 },
			ring1 = { breathe = 0.02, period = 4, phase = 0 },
			ring2 = { breathe = 0.02, period = 4, phase = 0.2 },
			ring3 = { breathe = 0.02, period = 4, phase = 0.4 },
			ring4 = { breathe = 0.02, period = 4, phase = 0.6 },
		},
		touch = function(p, who)
			-- Gulp. A bump runs along. Pop.
			p:Busy(2.8)
			p:Kick("head", "fat", 0.3)
			p:Sound("gulp", 0.8)
			who:Ride(
				function(share)
					return p.At * CFrame.new(0, 1, 7 - 14 * share)
				end,
				2.2,
				{
					act = "run",
					out = p:Spot(0, 0, -10),
					done = function(cut)
						if not cut then
							p:Sound("pop", 0.9)
							p:Burst("feathers", V(0, 2, -7))
							who:Do("cheer", 1.2)
						end
					end,
				}
			)
			for index = 1, 4 do
				p:After(0.35 + index * 0.33, function()
					p:Kick("ring" .. index, "fat", 0.35)
					p:Kick("ring" .. index, "up", 0.8)
				end)
			end
		end,
		giant = function(p, who)
			-- Only the nose fits in.
			who:Do("peek", 2)
			for index = 4, 1, -1 do
				p:After(0.1 * index, function()
					p:Kick("ring" .. index, "up", 4)
				end)
			end
			p:After(1.4, function()
				p:Kick("head", "tilt", -30)
				p:Sound("sneeze", 0.8)
			end)
		end,
	},
	music = {
		idle = {},
		touch = function(p)
			p:Busy(6.5)
			p:Run(1, function(share)
				p:Shift("key", CFrame.Angles(0, 0, share * 12))
			end, function()
				p:Shift("key", nil)
			end)
			for index = 0, 4 do
				p:After(index * 0.2, function()
					p:Sound("clink", 0.7 + 0.1 * index, 0.5)
				end)
			end
			p:After(1.1, function()
				p:Run(5, function(share, t)
					-- Slower and slower, like all of them.
					local a = 7 * (share - share * share * 0.45) * 2
					p:Shift(
						"bear",
						CFrame.new(0, 0.12 * math.abs(math.sin(t * 5)), 0) * CFrame.Angles(0, a, 0)
					)
				end, function()
					p:Shift("bear", nil)
				end)
				for index, note in { 5, 3, 3, 4, 2, 2, 1, 2, 3, 4, 5, 5, 5 } do
					p:After(index * (0.26 + index * 0.008), function()
						p:Note(note)
					end)
				end
			end)
			Kit.all(p, 26, 5.6, function(guest)
				guest:Do("sit", 5)
			end)
		end,
		giant = function(p)
			-- Wound up by a giant: far too much.
			p:Run(3, function(share)
				p:Shift(
					"bear",
					CFrame.new(0, 3 * math.sin(share * math.pi), 0) * CFrame.Angles(0, share * 60, 0)
				)
			end, function()
				p:Shift("bear", nil)
				p:Kick("bear", "roll", 30)
				p:Burst("stars", V(0, 5, 0), { size = 1.4 })
			end)
			for index = 1, 12 do
				p:After(index * 0.1, function()
					p:Note(index)
				end)
			end
		end,
	},
	fort = {
		touch = function(p, who)
			-- Pillow fight!
			p:Busy(5)
			p:Sound("whoosh")
			local home = p:Spot(0, 6, 0)
			local colours = { 0xFFB3CC, 0x8FD0FF, 0xA8E6B0, 0xFFD98A }
			Kit.all(p, 40, 4.4, function(guest, index)
				for turn = 0, 2 do
					p:After(turn * 1.2 + index * 0.1, function()
						local there = turn % 2 == 0
						local a, b = home, guest:At() + V(0, guest.Studs * 0.6, 0)
						p:Throw("plush/decor_pillow", {
							from = if there then a else b,
							to = if there then b else a,
							height = 7,
							seconds = 0.8,
							spin = 2,
							colour = Color3.fromHex(string.format("%06x", colours[(index + turn) % 4 + 1])),
							done = function()
								p:Sound("bump", 1.2, 0.6)
								if there then
									guest:Do(if turn == 0 then "tumble" else "shove", 1)
									p.stage.ctx.Stage.Fx:Burst("feathers", b, { size = 0.8 })
								else
									p:Kick("fort", "fat", -0.08)
									p:Burst("feathers", V(0, 6, 0), { size = 1 })
								end
							end,
						})
					end)
				end
			end)
			who:Do("cheer", 1.5)
			p:After(0.2, function()
				p:Throw("plush/decor_pillow", {
					from = home,
					to = who:At() + V(0, who.Studs * 0.7, 0),
					height = 6,
					seconds = 0.8,
					spin = 2,
				})
			end)
		end,
		giant = function(p, who)
			p:Flat(0.7, 1.2)
			p:Burst("feathers", V(0, 4, 0), { size = 6 })
			who:Do("lie", 2.4)
			p:Sound("purr", 0.6)
		end,
	},
	hammock = {
		idle = { net = { swing = 4, period = 8 } },
		touch = function(p, who)
			p:Busy(7)
			p:Goal("net", "fat", 0.25)
			p:Run(7, function(share, t)
				p:Shift(
					"net",
					CFrame.Angles(math.rad(18) * math.sin(t * 1.7) * math.sin(share * math.pi) ^ 0.4, 0, 0)
				)
			end, function()
				p:Shift("net", nil)
				p:Goal("net", "fat", 0)
			end)
			Kit.sit(
				p,
				who,
				"net",
				CFrame.new(0, -1.7, 0) * CFrame.Angles(0, math.pi / 2, 0),
				6.8,
				{ act = "sleep", out = p:Spot(0, 0, 6) }
			)
			for index = 1, 4 do
				p:After(index * 1.5, function()
					p:Burst("zzz", V(-2, 5, 0))
					p:Sound("snore", 1, 0.5)
				end)
			end
		end,
		giant = function(p)
			-- A slingshot, then.
			p:Kick("net", "tilt", 150)
			p:Kick("all", "roll", 10)
			p:Sound("bounce", 0.5)
		end,
	},
	theatre = {
		idle = { sock1 = { sway = 3, period = 4 }, sock2 = { sway = 3, period = 4, phase = 0.5 } },
		touch = function(p)
			-- He loves her. She has eaten his nose. They make it up.
			p:Busy(6)
			local play = {
				{ 0.1, "sock1", "asks", 1 },
				{ 1.1, "sock2", "giggle", 1.3 },
				{ 2, "sock1", "sad", 1 },
				{ 2.9, "sock2", "surprised", 1.3 },
			}
			for _, line in play do
				p:After(line[1], function()
					p:Kick(line[2], "up", 0.7)
					p:Kick(line[2], "tilt", 18)
					p:Sound(line[3], line[4])
				end)
			end
			p:After(4, function()
				p:Goal("sock1", "roll", -24)
				p:Goal("sock2", "roll", 24)
				p:Sound("pop", 1.4)
				p:Burst("hearts", V(0, 7, 0.5), { size = 1.4 })
			end)
			p:After(5.4, function()
				p:Goal("sock1", "roll", 0)
				p:Goal("sock2", "roll", 0)
			end)
			Kit.all(p, 34, 5.8, function(guest)
				guest:Turn(p:Spot(0, 4, 0))
				guest:Do("sit", 3.8)
				p:After(4, function()
					guest:Do("cheer", 1.4)
				end)
			end)
		end,
		giant = function(p, who)
			-- Her big moment: her nose through the curtain.
			who:Do("proud", 2)
			for index = 1, 2 do
				p:Shift("sock" .. index, CFrame.new(0, -2.4, 0))
				p:After(2.2, function()
					p:Shift("sock" .. index, nil)
					p:Kick("sock" .. index, "up", 1.5)
				end)
			end
			p:Sound("surprised", 1.5)
		end,
	},
	zip = {
		idle = { zip = { breathe = 0.015, period = 4 }, lid = { nod = 2, period = 4 } },
		touch = function(p, who)
			-- Hats go in, and come out clean.
			p:Busy(4)
			p:Goal("lid", "tilt", -40)
			p:Sound("rip", 1.4, 0.6)
			p:After(0.7, function()
				p:Throw("toon/hat_party", {
					from = who:At() + V(0, who.Studs, 0),
					to = p:Spot(0, 2.6, 0.5),
					height = 4,
					seconds = 0.6,
				})
			end)
			p:After(1.4, function()
				p:Goal("lid", "tilt", 8)
				p:Sound("gulp", 0.7)
				for index = 0, 4 do
					p:After(index * 0.25, function()
						p:Kick("zip", "fat", if index % 2 == 0 then 0.2 else -0.2)
						p:Burst("bubbles", V(0, 3, 2), { size = 0.7 })
						p:Sound("bubble", 1 + 0.1 * index, 0.5)
					end)
				end
			end)
			p:After(3, function()
				p:Goal("lid", "tilt", -40)
				p:Sound("burp", 0.9)
				p:Burst("stars", V(0, 4, 2), { size = 1 })
				p:Throw("toon/hat_party", {
					from = p:Spot(0, 2.6, 0.5),
					to = who:At() + V(0, who.Studs, 0),
					height = 8,
					seconds = 0.8,
					done = function()
						who:Hat("toon/hat_party", 20)
						who:Do("proud", 1.4)
					end,
				})
			end)
			p:After(3.8, function()
				p:Goal("lid", "tilt", 0)
			end)
		end,
		giant = function(p, who)
			p:Goal("lid", "tilt", -60)
			p:Sound("surprised", 0.7)
			who:Do("peek", 1.4)
			p:After(1.4, function()
				p:Goal("lid", "tilt", 0)
				p:Sound("burp", 0.5)
				p:Burst("feathers", V(0, 4, 2), { size = 3 })
			end)
		end,
	},
	chair = {
		idle = { chair = { breathe = 0.015, period = 5 } },
		touch = function(p, who)
			p:Busy(5.2)
			who:Ride(function()
				return p.At * CFrame.new(0, 2.4, 0.9) * CFrame.Angles(0, math.pi, 0)
			end, 4.6, { act = "sit", out = p:Spot(0, 0, 7) })
			p:After(0.6, function()
				p:Goal("arm1", "turn", 46)
				p:Goal("arm2", "turn", -46)
				p:Sound("purr", 0.8)
				p:Kick("chair", "fat", 0.08)
				p:Burst("hearts", V(0, 6, 2))
			end)
			p:After(4.4, function()
				p:Goal("arm1", "turn", 0)
				p:Goal("arm2", "turn", 0)
			end)
		end,
		giant = function(p, who)
			-- It hugs what it can reach: one toe.
			p:Goal("arm1", "turn", 60)
			p:Goal("arm2", "turn", -60)
			p:Burst("hearts", V(0, 5, 3), { size = 2 })
			who:Do("pet", 1.8)
			p:After(2, function()
				p:Goal("arm1", "turn", 0)
				p:Goal("arm2", "turn", 0)
			end)
		end,
	},
	clock = {
		start = function(p)
			p:Shift("cuckoo", CFrame.new(0, 0, -1.4))
		end,
		step = function(p)
			-- The real time, where the player is.
			local now = math.floor(p.clock)
			if now == p.State.at then
				return
			end
			p.State.at = now
			p:Kick("clock", "roll", if now % 2 == 0 then 0.5 else -0.5)
			local time = p.stage.time()
			local hours = p.parts.hours.rest
			local minutes = p.parts.minutes.rest
			p:Shift(
				"hours",
				hours.Rotation:Inverse()
					* CFrame.Angles(0, 0, -(time.hour % 12 + time.min / 60) / 12 * 2 * math.pi)
			)
			p:Shift("minutes", minutes.Rotation:Inverse() * CFrame.Angles(0, 0, -time.min / 60 * 2 * math.pi))
			if time.min == 0 and time.hour ~= p.State.hour then
				if p.State.hour then
					p.act.cuckoo(p, (time.hour + 11) % 12 + 1)
				end
				p.State.hour = time.hour
			elseif not p.State.hour then
				p.State.hour = time.hour
			end
		end,
		cuckoo = function(p, count)
			p:Busy(count * 0.8 + 0.5)
			for index = 0, count - 1 do
				p:After(index * 0.8, function()
					p:Run(0.6, function(share)
						p:Shift("cuckoo", CFrame.new(0, 0, -1.4 + 2.2 * math.sin(share * math.pi)))
					end)
					p:Note(5)
					p:After(0.25, function()
						p:Note(3)
					end)
				end)
			end
		end,
		touch = function(p, who)
			p.act.cuckoo(p, 2)
			who:Do("hop", 1)
		end,
		giant = function(p)
			p.act.cuckoo(p, 13) -- now it has lost count
			p:Kick("all", "roll", 14)
		end,
	},
}
