-- Umble asleep round a ranch (World/Sleeper): he lies where walk says, looks when he is touched, smiles when his nose is stroked, keeps
-- his secret on the first evening, and goes with a step of the home.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config, Rules = t.Shared("Home", "Config"), t.Shared("Home", "Rules")
	local CFrame, Vector3 = t.Roblox.CFrame, t.Roblox.Vector3
	local FRAME = 1 / 30
	local FLAT = Vector3.new(1, 0, 1)

	local function boot(story)
		local offers = {}
		local h = t.TestKernel.new({
			systems = {
				"big",
				"bag",
				"land",
				"friends",
				"mount",
				"wild",
				"hold",
				"story",
				"home",
				"nests",
				"hills",
				"walk",
			},
		})
		local p = h:Join()
		h:Step()
		local Mount = h:System("Mount")
		local c = t.ClientHarness.new(h, p, {
			clients = { "big", "bag", "land", "friends", "mount", "home", "walk" },
			ground = false,
		})
		local get = c.kernel.Get
		c.kernel.Get = function(self, name)
			if name == "Hud" then
				return {
					Offer = function(_, id, offer)
						offers[id] = offer
						return function()
							offers[id] = nil
						end
					end,
					Quiet = function() end,
				}
			end
			return get(self, name)
		end
		if story then
			c.kernel.Store:ApplyPatches({ { "profile.Story", story } })
		end
		c:Advance(1, FRAME)
		local w: any = { h = h, p = p, c = c, offers = offers, home = c.kernel:Get("Home") }
		w.yard = w.home:Yard()
		w.frame = Rules.frame(w.home:Mine())
		function w.stand(x, z)
			local at = (w.frame * CFrame.new(x, 0, z)).Position
			Mount:Put(p, at.X, h:System("Land"):Height(at.X, at.Z), at.Z, "test")
			c:Advance(1.6, FRAME)
		end
		w.stand(0, 60)
		function w.him()
			return w.yard.extras.place.pieces.eye
		end
		return w
	end

	describe("Home, who sleeps under it", function()
		it("lies left of the gate with all of his face, and nothing of the home stands in him", function()
			local w = boot()
			local him = w.him()
			expect(him ~= nil).toBe(true)
			expect(him.body.wears).toBe("rest")
			local edge = Config.STEPS[1].edge
			local head = w.frame:PointToObjectSpace(him.Head.Position)
			expect(head.X < -40 and head.X > -60).toBe(true)
			expect(head.Z > edge + 20).toBe(true)
			-- The eye that story shows looks out of his face, to where one comes from.
			local eye = w.frame:ToObjectSpace(him.At)
			expect(eye.LookVector.Z < -0.8).toBe(true)
			expect(eye.Position.Z > head.Z + 20).toBe(true)
			local lamps = 0
			for _, one in w.yard.folder:GetDescendants() do
				if one.Name == "HomeCollarLamp" then
					lamps += 1
					expect((one.Position - him.Head.Position).Magnitude < 48).toBe(true)
				end
			end
			expect(lamps).toBe(Config.GIANT.lights)
			-- His place (design: x -95 to -8, from the edge on) is free: the sign and the lanterns of guests are on the way.
			local Sleeper = him
			expect(Sleeper.sign(edge).x > -8).toBe(true)
			expect(w.c:Problems()).toEqual({})
		end)

		it("opens one eye for whoever walks against him, and smiles when his nose is stroked", function()
			local w = boot({ seen = { eye = true } })
			local him = w.him()
			w.yard.away = function() -- the film of the first evening has no client here that ends it
				return false
			end
			w.stand(30, -20) -- out of his reach
			w.c:Advance(8, FRAME) -- he has looked who is coming
			expect(him:Face()).toBeNil()
			expect(w.offers["home.nose"]).toBeNil()
			local nose = w.frame:PointToObjectSpace(him.Nose)
			w.stand(nose.X + 2, nose.Z + 6)
			expect(him:Face()).toBe("peek")
			local offer = w.offers["home.nose"]
			expect(offer ~= nil).toBe(true)
			w.c.world:Run(offer.fn)
			w.c:Advance(0.2, FRAME)
			expect(him:Face()).toBe("happy")
			expect(him.film ~= nil).toBe(true) -- his whole face is in the picture
			expect(him.heave > 0).toBe(true)
			w.c:Advance(4, FRAME)
			expect(him:Face()).toBeNil()
			expect({ him.film, him.heave }).toEqual({ nil, 0 })
			-- Who looks for the way in at his mouth hears once where doors are.
			local way = w.offers["home.mouth"]
			expect(way ~= nil and way.order > offer.order).toBe(true)
			w.c.world:Run(way.fn)
			w.c:Advance(1, FRAME)
			expect(w.c:HasText("No door here: he is asleep. A house you build has one.")).toBe(true)
			expect(w.offers["home.mouth"]).toBeNil()
			expect(w.offers["home.nose"] ~= nil).toBe(true)
			w.stand(nose.X + 12, nose.Z + 20)
			expect(him.film).toBeNil() -- she walked on
			w.stand(30, -20)
			local cheek = w.frame:PointToObjectSpace((him.Head * CFrame.new(38, 0, 20)).Position)
			w.stand(cheek.X, cheek.Z) -- from the side it is him, too
			expect(him:Face()).toBe("peek")
			w.stand(0, 0)
			expect(w.offers["home.nose"]).toBeNil()
			expect(w.c:Problems()).toEqual({})
		end)

		it(
			"never fills the picture from within: the lens stays out of him, or all of him is glass",
			function()
				local w = boot({ seen = { eye = true } })
				local Rest = t.Shared("Home", "Rest")
				local Mount = w.h:System("Mount")
				local him, black, looks = w.him(), {}, 0
				-- At the gate and one step to the left of it, along his cheek, his paws and his back, looking all four ways.
				for _, spot in
					{
						{ 0, 50 },
						{ -8, 50 },
						{ -14, 62 },
						{ -20, 96 },
						{ -52, 150 },
						{ -50, 30 },
						{ -46, -20 },
						{ 0, -56 },
						{ 52, 0 },
					}
				do
					for turn = 0, 3 do
						local at = (w.frame * CFrame.new(spot[1], 0, spot[2])).Position
						Mount:Put(w.p, at.X, w.h:System("Land"):Height(at.X, at.Z), at.Z, "test")
						w.c:Advance(0.3, FRAME)
						w.c.kernel:Get("Mount"):Eye():Look(turn * math.pi / 2, 0)
						w.c:Advance(1.2, FRAME)
						looks += 1
						local eye =
							w.frame:PointToObjectSpace(w.c.world.workspace.CurrentCamera.CFrame.Position)
						if
							him.walls
							and Rest.within(him.walls, eye.X, eye.Y, eye.Z)
							and next(him.glass) == nil
						then
							table.insert(black, string.format("%d %d turn %d", spot[1], spot[2], turn))
						end
					end
				end
				expect(looks).toBe(36)
				expect(him.walls ~= nil).toBe(true)
				expect(black).toEqual({})
			end
		)

		it("sleeps on whatever one does until his eyes have had their evening", function()
			local w = boot({ seen = {} })
			local him = w.him()
			expect(him.secret).toBe(true)
			local nose = w.frame:PointToObjectSpace(him.Nose)
			w.stand(nose.X, nose.Z + 6)
			w.c.world:Run(w.offers["home.nose"].fn)
			w.c:Advance(0.2, FRAME)
			expect(him:Face()).toBeNil()
			w.yard.extras.place:Look(3) -- story itself
			expect(him:Face()).toBe("awake")
		end)

		it("makes room when the home grows, and looks glad", function()
			local w = boot()
			local him = w.him()
			local before = him.Head.Position
			w.h:Section(w.p, "Home").step = 4
			w.h.kernel.State:Dirty(w.p, { "profile", "Home", "step" })
			w.c:Advance(3, FRAME)
			expect(him:Face()).toBe("glad")
			local way = w.frame:VectorToObjectSpace((him.Head.Position - before) * FLAT)
			expect(math.abs(way.Z - (Config.STEPS[4].edge - Config.STEPS[1].edge)) < 0.2).toBe(true)
			expect(w.c:Problems()).toEqual({})
		end)

		it("is two plain things from far away, and gone with the ranch", function()
			local w = boot()
			local him = w.him()
			w.stand(0, 420)
			local camera = w.c.world.workspace.CurrentCamera
			camera.CFrame = w.frame * CFrame.new(0, 20, 440)
			w.c:Advance(3, FRAME)
			local place = w.yard.extras.place
			expect(place.sleeper).toBe(him)
			expect(place.pieces.rim).toBeNil()
			expect(him.body.wears).toBe("sleep")
			local kit = him.ctx.World.Kit
			local count = 0
			for _, record in kit._put do
				count += if string.find(record.entry.name, "^toon/umble_") then 1 else 0
			end
			expect(count).toBe(2)
			w.yard:Destroy()
			count = 0
			for _, record in kit._put do
				count += if string.find(record.entry.name, "^toon/umble_") then 1 else 0
			end
			expect(count).toBe(0)
		end)
	end)
end
