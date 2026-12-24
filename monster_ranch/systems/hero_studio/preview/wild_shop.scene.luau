-- The tailor of Toon in the open world: from the street, before the dolls, inside, sewn, and out again.
-- python tools/shot.py hero_studio/wild_shop --strip 2 --size 568x320
return function(s)
	local replicated = game:GetService("ReplicatedStorage")
	local Gallery = require(replicated.Systems.HeroStudio.Gallery)
	local Tailors = require(replicated.Systems.HeroStudio.Tailors)
	local Rows = require(replicated.Systems.HeroStudio.Rows)
	local row = Tailors.ById.toon
	local c = s:Play({
		systems = { "bag", "hero_studio" },
		clients = { "bag", "hud", "hero", "folk", "hero_studio" },
		stubs = {
			Mount = {
				Where = function()
					return { land = "toon", x = 0, y = 0, z = 0 }
				end,
			},
		},
		startTime = 86400 * 20000 + 3600,
		save = function(server, player)
			server:Section(player, "HeroStudio").first = true
			server:System("Bag"):Add(player, "stuff", "ink", 60, "test")
		end,
	})
	Gallery.quick(c)
	local place = CFrame.new(row.x, 0, row.z) * CFrame.Angles(0, math.rad(row.turn), 0)
	local ground = Instance.new("Part")
	ground.Anchored, ground.Size = true, Vector3.new(1200, 2, 1200)
	ground.Position = Vector3.new(row.x, -1, row.z)
	ground.Color, ground.Material = Color3.fromHex("7FCF62"), Enum.Material.SmoothPlastic
	ground.Parent = workspace
	s.Core.Stage.Light:Look("toon", 0)
	local Kit = s.Core.World.Kit
	Kit:Ready(Kit:Names("toon/snip"), 60)
	local function stand(z)
		c.character.PrimaryPart.CFrame = place * CFrame.new(-1.6, 3, z)
	end
	local function look(eye, at, lens)
		s:Camera(CFrame.lookAt(place * eye, place * at), lens or 50)
	end
	stand(34)
	s:Step(3)
	look(Vector3.new(15, 9, 47), Vector3.new(0, 7.5, 0))
	s:Step(0.3)
	s:Shot("from the street")
	stand(8.5)
	s:Step(1.1)
	look(Vector3.new(4, 6.4, 23), Vector3.new(0, 4.4, 0))
	s:Step(0.3)
	s:Shot("three times herself")
	c.kernel:Get("HeroStudio"):Tailor("toon")
	s:Step(2.5)
	s:Shot("inside")
	local first = Rows.From["tailor/toon"][1]
	c:Click(c.playerGui:FindFirstChild("Piece_" .. first.slot .. "_" .. first.id, true))
	s:Step(1.4)
	s:Shot("pinned on")
	c:Click(c.playerGui:FindFirstChild("Sew", true))
	s:Step(1.1)
	s:Shot("he sews")
	s:Step(3)
	c:Click(c.playerGui:FindFirstChild("Close", true))
	look(Vector3.new(4, 6.4, 23), Vector3.new(0, 4.4, 0))
	s:Step(1.5)
	s:Shot("out again, in it")
end
