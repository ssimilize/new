-- The bands from near; then one over the race in Toon Meadow, seen on a phone: how it flies up, and from 150, 500 and 1,300 studs.
--   python tools/shot.py caps/kite --strip 3 --size 568x320 --scale 2
return function(s)
	local c = s:Play({ systems = {}, clients = { "big", "land", "folk", "caps" } })
	local game, workspace = s.game, s.workspace
	local CFrame, Vector3 = c.globals.CFrame, c.globals.Vector3
	local Firsts = c:require(game:GetService("ReplicatedStorage").Content.Firsts)
	local Caps, Land = c.kernel:Get("Caps"), c.kernel:Get("Land")
	local Kit = c.kernel.Core.World.Kit
	Land:Ask(10, "clear")
	s:PaintedSky()

	-- One of each band, high over everything against the sky.
	local shown, bands = {}, {}
	local Rules = c:require(game:GetService("ReplicatedStorage").Systems.Caps.Rules)
	for _, row in Firsts.List do
		local band = Rules.band(row.cap[3])
		if not bands[band] then
			bands[band] = true
			local n = #shown
			local cap = Caps:Cap(row.id)
			cap:At(CFrame.new((n % 5 - 2) * 4.4, 500 - n // 5 * 3.6, 0))
			table.insert(shown, cap)
		end
	end
	Kit:Ready({ "caps/trim" }, 20) -- only the cap has to be whole; waiting for all of the land takes longer than a scene may
	for band in bands do
		Kit:Ready("caps/" .. band, 20)
	end
	Kit:Ready({ "caps/cap", "caps/trim" }, 20)
	s:Camera(CFrame.lookAt(Vector3.new(0, 499, 21), Vector3.new(0, 497.2, 0)), 40)
	s:Step(0.2)
	s:Shot("the bands")
	s:Camera(CFrame.lookAt(Vector3.new(-8, 502, 7), Vector3.new(-8.4, 501, 0)), 40)
	s:Step(0.1)
	s:Shot("near")
	for _, cap in shown do
		cap:Destroy()
	end

	local x, z = 90, 345
	local ground = Land:Height(x, z)
	local Far = require(game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Land.Far)
	for tx = -1, 1 do
		for tz = -5, 1 do
			local tile = Far.tile((math.floor(x / 256) + tx) * 256, (math.floor(z / 256) + tz) * 256, 256, 16)
			tile.Parent = workspace
		end
	end
	local function from(far)
		local ex, ez = x - far * 0.25, z - far * 0.97
		local eye = Vector3.new(ex, math.max(Land:Height(ex, ez), 0) + 14, ez)
		s:Camera(CFrame.lookAt(eye, Vector3.new(x, ground + far * 0.12 + 14, z)), 70)
	end
	local function hang(up)
		c.kernel.Store:ApplyPatches({ { "profile.Caps.up", up } })
	end
	hang(false)
	from(150)
	s:Step(0.5, 1 / 20)
	hang({ id = "race", land = "toon", x = x, z = z })
	for n = 1, 2 do
		s:Step(0.9, 1 / 20)
		s:Shot("flies up " .. n)
	end
	s:Step(2, 1 / 20)
	s:Shot("from 150 studs")
	for _, far in { 500, 1300 } do
		from(far)
		s:Step(0.5, 1 / 20)
		s:Shot("from " .. far)
	end
end
