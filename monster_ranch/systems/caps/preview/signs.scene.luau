-- The picture under a cap of the endless row, one of each kind as a phone sees it from 200 studs; then one that is found, from 90.
--   python tools/shot.py caps/signs --strip 4 --size 844x390
return function(s)
	local c = s:Play({ systems = {}, clients = { "big", "land", "folk", "caps" } })
	local game, workspace = s.game, s.workspace
	local CFrame, Vector3 = c.globals.CFrame, c.globals.Vector3
	local storage = game:GetService("ReplicatedStorage")
	local Signs = c:require(storage.Systems.Caps.Signs)
	local Land, Kit = c.kernel:Get("Land"), c.kernel.Core.World.Kit
	Land:Ask(11, "clear")
	s:PaintedSky()
	local Far = require(game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Land.Far)
	for tx = -1, 0 do
		for tz = -2, 1 do
			Far.tile(tx * 256, tz * 256, 256, 16).Parent = workspace
		end
	end
	Kit:Ready({ "caps/cap", "caps/trim" }, 20)
	local x, z = 0, 60
	local ground = Land:Height(x, z)
	local function show(what: string, far: number, near: boolean?)
		local id = "news " .. what
		for _, sign in Signs.of({ id = id }) do
			Kit:Ready({ sign.name }, 20)
		end
		local ex, ez = if near then x + far else x, if near then z else z - far -- behind it lies the dog
		local eye = Vector3.new(ex, math.max(Land:Height(ex, ez), ground) + 14, ez)
		c.kernel.Store:ApplyPatches({ { "profile.Caps.up", false } })
		s:Step(2, 1 / 5)
		c.kernel.Store:ApplyPatches({
			{ "profile.Caps.up", { id = id, land = "toon", x = x, z = z, near = near } },
		})
		s:Camera(
			CFrame.lookAt(eye, Vector3.new(x, ground + (if near then 14 else 34), z)),
			if near then 60 else 64
		)
		s:Step(4.2, 1 / 10)
		s:Shot(what .. (if near then ", found" else ""))
	end
	for _, what in
		{
			"wish tub",
			"wonder toon",
			"hill g_toon_1",
			"family budling",
			"look budling_golden",
			"champion baron",
			"giant king",
			"need g_toon_1_bath",
			"stripe round_dog_frost",
			"flag round_dog",
			"memory race",
			"page budling_ink",
			"gold toon/sunflower",
			"body toon/sunflower_1",
			"coat budling_ink_rainbow",
			"love budling",
			"patch r5",
			"toy toon/decor_gong",
			"dream sugar",
			"fire toon",
		}
	do
		show(what, 200)
	end
	show("body toon/sunflower_3", 90, true)
	Land:Ask(23, "clear")
	s:Step(2, 1 / 5)
	show("giant king", 200)
end
