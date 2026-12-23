-- What the pieces of Clay Canyon do.
local Kit = require(script.Parent.Kit)

local V = Vector3.new

return {
	wheel = {
		touch = function(p, who)
			p:Busy(5)
			p:Sound("whoosh", 0.7)
			Kit.whirl(p, "top", 11, 4.4)
			Kit.sit(p, who, "top", CFrame.new(0, 0.5, 0), 4.2, {
				out = p:Spot(0, 0, 7),
				done = function(cut)
					if not cut then
						-- So dizzy that they walk the wrong way first.
						who:Do("tumble", 1.4)
						p:Burst("stars", V(0, 4, 7), { size = 1 })
						p:Sound("surprised", 0.8)
					end
				end,
			})
		end,
		giant = function(p, who)
			Kit.whirl(p, "top", 5, 2.5)
			p:Kick("all", "fat", -0.4)
			p:After(0.6, function()
				who:Do("roll", 2)
			end)
		end,
	},
	drums = {
		idle = {},
		touch = function(p, who)
			p:Busy(3)
			-- Boom, tak, boom-boom tak; whoever is near steps to it.
			for _, hit in
				{
					{ 0, 2 },
					{ 0.25, 3 },
					{ 0.5, 2 },
					{ 0.62, 2 },
					{ 0.75, 1 },
					{ 1, 3 },
					{ 1.25, 1 },
					{ 1.5, 2 },
					{ 1.62, 3 },
					{ 1.75, 3 },
					{ 2, 2 },
				}
			do
				p:After(hit[1], function()
					p:Kick("drum" .. hit[2], "fat", -0.22)
					p:Sound("land", ({ 1, 0.75, 1.5 })[hit[2]], 0.8)
					p:Burst("step", p.parts["drum" .. hit[2]].rest.Position + V(0, 3.5, 0), { size = 0.6 })
				end)
			end
			who:Do("dance", 2.4)
			Kit.all(p, 30, 2.8, "dance")
		end,
		giant = function(p)
			p:Flat(0.7, 0.5)
			p:Sound("bang", 0.6, 0.8)
			Kit.all(p, 40, 1.4, "hop", 0.02)
		end,
	},
	thumb = {
		idle = { tip = { nod = 4, period = 6 } },
		touch = function(p, who)
			p:Busy(3)
			p:Sound("creak", 0.7)
			who:Ride(
				function()
					return p.At * CFrame.new(0, 0.2, 5.6)
				end,
				2.4,
				{
					act = "stand",
					out = p:Spot(0, 0, 8),
					done = function(cut)
						if not cut then
							who:Fling(5)
							p:Sound("pop", 0.8)
						end
					end,
				}
			)
			p:Goal("all", "tilt", 30)
			p:After(0.7, function()
				p:Goal("tip", "tilt", 38)
				p:Sound("splat", 0.8)
				p:Burst("dust", V(0, 0.4, 5.6), { size = 1.4 })
				if who.Body and not who.Body.gone then
					who.Body:Squash(0.8)
				else
					who:Do("lie", 1.2)
				end
			end)
			p:After(2, function()
				p:Goal("tip", "tilt", 0)
				p:Goal("all", "tilt", 0)
			end)
		end,
		giant = function(p, who)
			-- Thumbs up.
			p:Kick("all", "fat", 0.4)
			p:Kick("tip", "tilt", -20)
			p:Burst("stars", V(0, 13, 0), { size = 3 })
			who:Do("proud", 2)
		end,
	},
	kiln = {
		idle = { kiln = { breathe = 0.012, period = 3 } },
		touch = function(p, who)
			p:Busy(4)
			p:Sound("fire", 1, 0.6)
			p:Goal("kiln", "fat", 0.1)
			for index = 0, 4 do
				p:After(index * 0.3, function()
					p:Burst("smoke", V(0, 7, 0), { size = 0.9 })
				end)
			end
			p:After(1.7, function()
				p:Goal("kiln", "fat", 0)
				p:Kick("kiln", "tilt", 9)
				p:Sound("bell", 1.8)
				local n = 0
				local function cookie(to, done)
					n += 1
					p:Throw("clay/decor_cookie", {
						from = p:Spot(0, 2, 3),
						to = to,
						height = 6,
						seconds = 0.9,
						spin = 2,
						scale = 0.8,
						done = done,
					})
				end
				cookie(who:At() + V(0, who.Studs * 0.7, 0), function()
					who:Do("eat", 1.4)
				end)
				Kit.all(p, 35, 3, function(guest)
					cookie(guest:At() + V(0, guest.Studs * 0.6, 0), function()
						guest:Do("eat", 1.4)
						p:Sound("eat")
					end)
				end)
			end)
		end,
		giant = function(p, who)
			p:Flat(0.5, 0.6)
			p:Burst("smoke", V(0, 6, 0), { size = 4 })
			who:Do("sneeze")
			p:After(1.4, function()
				p:Burst("crumbs", V(0, 4, 0), { size = 4 })
				who:Do("eat", 1.5)
			end)
		end,
	},
	volcano = {
		idle = { volcano = { breathe = 0.015, period = 5 } },
		touch = function(p)
			p:Busy(4)
			p:Goal("volcano", "fat", 0.14)
			p:Sound("purr", 0.6)
			p:After(1, function()
				p:Goal("volcano", "fat", 0)
				for index = 0, 3 do
					p:After(index * 0.55, function()
						p:Kick("volcano", "fat", -0.16)
						p:Sound("pop", 0.6 + 0.12 * index)
						-- A smoke ring, each a little better than the last one.
						p:Burst("ring", V(0, 8 + index, 0), {
							size = 1 + 0.6 * index,
							normal = V(0, 1, 0),
							colour = Color3.fromRGB(255, 190, 150),
						})
						p:Burst("smoke", V(0, 7, 0), { size = 0.8 })
					end)
				end
				p:After(2.4, function()
					p:Burst("embers", V(0, 8, 0), { size = 2 })
					p:Sound("proud", 0.8)
				end)
			end)
		end,
		giant = function(p, who)
			-- She sits on it. It is warm. Then it is very warm.
			who:Do("sit", 2)
			p:Goal("all", "fat", -0.5)
			p:After(2, function()
				p:Goal("all", "fat", 0)
				p:Kick("all", "fat", 0.7)
				p:Sound("bang", 0.8)
				p:Burst("embers", V(0, 7, 0), { size = 5 })
				who:Fling(16)
			end)
		end,
	},
	totem = {
		idle = { totem1 = { sway = 0.8 }, totem2 = { sway = 1.4 }, totem3 = { sway = 2 } },
		step = function(p, dt)
			Kit.watch(p, "totem3", dt, { flat = true, speed = 1.5 })
		end,
		touch = function(p, who)
			-- They do what you do, one after the other, and the last one gets it wrong.
			p:Busy(3)
			who:Do("hop", 0.8)
			for index = 1, 3 do
				p:After(0.35 * index, function()
					local name = "totem" .. index
					if index == 3 then
						Kit.whirl(p, name, 2, 1.2)
						p:Sound("giggle", 1.3)
					else
						p:Kick(name, "up", 1.4)
						p:Sound("effort", 1 / index)
					end
				end)
			end
		end,
		giant = function(p)
			for index = 1, 3 do
				p:Kick("totem" .. index, "turn", if index % 2 == 0 then 200 else -200)
			end
			p:Flat(0.5, 0.5)
			p:Sound("sad", 0.8)
		end,
	},
	mud = {
		start = function(p)
			local function blop()
				p:After(1.6 + 1.4 * ((p.clock * 0.7) % 1), function()
					p:Burst(
						"bubbles",
						V(2 * math.sin(p.clock * 3), 1.3, 2 * math.cos(p.clock * 2)),
						{ size = 0.5 }
					)
					p:Kick("top", "up", 0.12)
					blop()
				end)
			end
			blop()
		end,
		idle = { top = { sway = 0.8, period = 5 } },
		touch = function(p, who)
			p:Busy(3)
			who:Ride(
				function(_, t)
					return p.At
						* CFrame.new(0, 0.4 + 0.15 * math.sin(t * 5), 0)
						* CFrame.Angles(0, t * 0.8, 0)
				end,
				3.6,
				{
					act = "sit",
					out = p:Spot(0, 0, 8),
					done = function(cut)
						if not cut then
							who:Do("shake", 1.4)
							p:Burst("paint", V(0, 2, 8), { size = 1.6, colour = Color3.fromRGB(140, 86, 58) })
						end
					end,
				}
			)
			p:After(0.25, function()
				p:Sound("splat", 0.8)
				p:Kick("top", "fat", 0.8)
				p:Burst("paint", V(0, 1.6, 0), { size = 2.2, colour = Color3.fromRGB(140, 86, 58) })
			end)
		end,
		giant = function(p, who)
			p:Kick("top", "fat", 1.6)
			p:Sound("splat", 0.4, 1)
			p:Burst("paint", V(0, 2, 0), { size = 7, colour = Color3.fromRGB(140, 86, 58) })
			Kit.all(p, 30, 1.8, "shake")
			who:Do("proud", 2)
		end,
	},
	snail = {
		idle = { snail = { breathe = 0.01, period = 7 } },
		touch = function(p, who)
			local slope = {}
			for index = 0, 14 do
				local v = index / 14
				local a = 1.2 + v * 1.62 * math.pi
				local out = 2.7 + 2.6 * math.min(1, v * 1.3)
				slope[index + 1] = V(math.sin(a) * out, 6.7 * (1 - v) ^ 1.1 + 0.8, math.cos(a) * out - 1)
			end
			local last = slope[#slope]
			Kit.slide(
				p,
				who,
				{ V(0, 0, -7), V(0, 8.8, -3), slope[1] },
				slope,
				V(last.X * 1.7, 0, last.Z * 1.7)
			)
		end,
		giant = function(p, who)
			p:Kick("all", "fat", -0.35)
			p:Sound("asks", 0.6)
			p:After(0.7, function()
				-- She moves half a stud. It is her record.
				p:Kick("snail", "tilt", 5)
				p:Burst("dust", V(0, 0.3, 4), { size = 2 })
				who:Do("cheer", 1.5)
			end)
		end,
	},
	rocker = {
		touch = function(p, who)
			p:Busy(6)
			p:Run(6, function(share, t)
				local wide = math.sin(math.min(1, share * 5) * math.pi / 2)
					* (1 - math.max(0, share - 0.8) * 5)
				local a = math.rad(16) * wide * math.sin(t * 4.2)
				p:Shift("rocker", CFrame.new(0, 0.5 * math.abs(a), 3 * a) * CFrame.Angles(a, 0, 0))
			end, function()
				p:Shift("rocker", nil)
			end)
			Kit.sit(
				p,
				who,
				"rocker",
				CFrame.new(0, 5.1, -0.7) * CFrame.Angles(0, math.pi, 0),
				6,
				{ out = p:Spot(4, 0, 5) }
			)
			for index = 0, 3 do
				p:After(index * 1.5 + 0.4, function()
					p:Sound("creak", 0.8, 0.5)
				end)
			end
			p:After(4.5, function()
				p:Sound("proud", 0.5)
				p:Kick("rocker", "up", 2)
			end)
		end,
		giant = function(p)
			p:Kick("all", "tilt", 46)
			p:Sound("creak", 0.5)
		end,
	},
	copy = {
		idle = { clay = { breathe = 0.04, sway = 3, period = 3 } },
		touch = function(p, who)
			-- It looks long, thinks, and becomes somebody. Something is always wrong: too thin, too fat, upside down.
			p:Busy(5)
			local n = (p.State.n or 0) % 3 + 1
			p.State.n = n
			for index = 0, 4 do
				p:After(index * 0.22, function()
					p:Kick("clay", "fat", if index % 2 == 0 then 0.4 else -0.4)
					p:Kick("clay", "turn", 60)
					p:Sound("splat", 1 + 0.1 * index, 0.5)
				end)
			end
			p:After(1.2, function()
				p:Goal("clay", "fat", ({ 0.8, -0.45, 0.3 })[n])
				p:Goal("clay", "roll", if n == 3 then 180 else 0)
				if n == 3 then
					p:Goal("clay", "up", -3)
				end
				p:Sound("ready")
				p:Say("That is you!")
				who:Do(if n == 2 then "shy" else "shake", 1.4)
			end)
			p:After(3.8, function()
				p:Goal("clay", "fat", 0)
				p:Goal("clay", "roll", 0)
				p:Goal("clay", "up", 0)
				p:Sound("splat", 0.8)
			end)
		end,
		giant = function(p)
			-- A copy of a giant, as big as it can.
			p:Goal("clay", "fat", 1.8)
			p:Sound("effort", 0.6)
			p:After(1.6, function()
				p:Goal("clay", "fat", 0)
				p:Kick("clay", "fat", -0.8)
				p:Sound("splat", 0.5)
			end)
		end,
	},
	harp = {
		idle = { harp = { sway = 1, period = 7 } },
		touch = function(p, who)
			p:Busy(2.4)
			p.State.up = not p.State.up
			for index = 1, 8 do
				p:After(index * 0.17, function()
					local string = (index - 1) % 4 + 1
					p:Kick("string" .. string, "roll", 5)
					p:Kick("string" .. string, "fat", 0.06)
					p:Note(if p.State.up then index else 9 - index)
				end)
			end
			who:Do("sit", 2)
			p:After(1.6, function()
				p:Burst("petals", V(0, 9, 0), { size = 1 })
			end)
		end,
		giant = function(p, who)
			-- It is still a cactus.
			who:Fling(10)
			p:Sound("surprised", 0.6)
			for index = 1, 4 do
				p:Kick("string" .. index, "roll", 20)
				p:Note(index * 2)
			end
		end,
	},
	worms = {
		start = function(p)
			for index = 1, 3 do
				p:Shift("worm" .. index, CFrame.new(0, -1.2, 0))
			end
			local function look()
				p:After(2.6 + p.phase, function()
					local index = math.floor(p.clock * 1.7) % 3 + 1
					local name = "worm" .. index
					p:Run(1.8, function(share)
						p:Shift(
							name,
							CFrame.new(0, -1.2 + 1.2 * math.sin(share * math.pi) ^ 0.4, 0)
								* CFrame.Angles(0, share * 3, 0)
						)
					end, function()
						p:Shift(name, CFrame.new(0, -1.2, 0))
					end)
					look()
				end)
			end
			look()
		end,
		touch = function(p, who)
			p:Busy(2.6)
			for index = 1, 3 do
				p:After(index * 0.18, function()
					p:Sound("squeak", 1.2 + 0.2 * index)
					p:Kick("worm" .. index, "roll", 25)
					p:Burst("crumbs", p.parts["worm" .. index].rest.Position + V(0, 1, 0), { size = 0.6 })
					p:Run(1.8, function(share)
						p:Shift(
							"worm" .. index,
							CFrame.new(0, -1.2 + 2.2 * math.sin(share * math.pi) ^ 0.4, 0)
						)
					end)
				end)
			end
			who:Do("peek", 1.6)
		end,
		giant = function(p)
			for index = 1, 3 do
				p:Run(1.2, function(share)
					p:Shift(
						"worm" .. index,
						CFrame.new(0, -1.2 + 9 * math.sin(share * math.pi), 0)
							* CFrame.Angles(share * 6.28, 0, 0)
					)
				end, function()
					p:Shift("worm" .. index, CFrame.new(0, -1.2, 0))
				end)
			end
			p:Sound("squeak", 1.6)
			p:Kick("all", "fat", -0.4)
		end,
	},
}
