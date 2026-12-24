-- The bowl at the gate: empty, one light, three lights, and who sits in it after two hours away. The home itself is a stand-in.
-- python tools/shot.py wild/bowl --strip 3 --size 568x320
return function(s)
	local Content = s.game:GetService("ReplicatedStorage").Content
	local Config = require(s.game:GetService("ReplicatedStorage").Systems.Wild.Config)
	local Rules = require(s.game:GetService("ReplicatedStorage").Systems.Home.Rules)
	local site = require(Content.Lands).SITES[15]
	local frame = Rules.frame(site)
	local function spot(x, z)
		local at = (frame * CFrame.new(x, 0, z)).Position
		return at.X, at.Z
	end
	local c = s:Play({
		systems = { "big", "land", "friends", "mount", "wild" },
		clients = { "big", "hud", "land", "wild" },
		stubs = {
			Home = {
				Spot = function(_, _, x, z)
					return spot(x, z)
				end,
			},
		},
	})
	local h = s.h
	local get = c.kernel.Get
	c.kernel.Get = function(self, name)
		if name == "Home" then
			return {
				Mine = function()
					return site
				end,
			}
		end
		return get(self, name)
	end
	local Land, Wild, Big = h:System("Land"), h:System("Wild"), h:System("Big")
	h:Advance(((11 - Land:Hour()) % 24) * 60)
	for _, reason in { "friend", "jelly" } do
		Big:Grant(s.player, reason)
	end
	local save = h:Section(s.player, "Wild")
	save.gate = true
	h.kernel.State:Dirty(s.player, { "profile", "Wild" })
	local bx, bz = spot(Config.BOWL.x, Config.BOWL.z)
	local px, pz = spot(Config.BOWL.x - 6, Config.BOWL.z + 5)
	local y = Land:Height(bx, bz)
	h:System("Mount"):Put(s.player, px, Land:Height(px, pz), pz, "film", 0)
	s:Avatar(CFrame.new(px, Land:Height(px, pz), pz))
	c.character.PrimaryPart.CFrame = CFrame.new(px, Land:Height(px, pz) + 3, pz)
	s:PaintedSky()
	local Far = require(s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Land.Far)
	local tx, tz = bx // 256 * 256, bz // 256 * 256
	for x = tx - 256, tx + 256, 256 do
		for z = tz - 256, tz + 256, 256 do
			Far.tile(x, z, 256, 64).Parent = s.workspace
		end
	end
	local out = frame:VectorToWorldSpace(Vector3.new(5, 11, 27))
	s:Camera(CFrame.lookAt(Vector3.new(bx, y, bz) + out, Vector3.new(bx, y + 3.5, bz)), 50)
	s:Step(3)
	s:Shot("empty")
	for _, lights in { 1, 3 } do
		local ok, why = c:Request("Wild.Bowl", { lights = lights })
		print("lights", lights, ok, why)
		s:Step(2)
		s:Shot("lights " .. lights)
	end
	-- Two hours later somebody sits there.
	local key = Wild:Spawn({
		line = "twinklet",
		stuff = "ink",
		size = 1,
		x = bx,
		z = bz,
		way = "puddle",
		only = s.player.UserId,
	})
	Wild:Tell(key, "sit", 60)
	for _ = 1, 90 do
		s:Step(1 / 30)
		h.adapters._step()
	end
	s:Shot("somebody sits in it")
end
