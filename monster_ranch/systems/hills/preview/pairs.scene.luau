-- Is it the same animal? Each Hill lying, with its eyes open and on its feet, from the same place. All nine in one run, because the wait for a run is
-- longer than the run. python tools/shot.py hills/pairs --strip 6 --size 480x360. Then look at the strip as small as a thumb: nobody may ask.
local MEADOW = {
	toon = Color3.fromRGB(99, 201, 69),
	plush = Color3.fromRGB(143, 206, 140),
	jelly = Color3.fromRGB(255, 196, 222),
}

return function(s)
	s:Play({ systems = {}, clients = { "world_toon", "world_plush", "world_jelly", "hills" } })
	local Hills = game:GetService("ReplicatedStorage").Systems.Hills
	local Client = game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Hills
	local ctx = s.kernel:_context("Hills")
	for _, real in require(Hills.Config).Rows do
		for _, d in s.workspace:GetDescendants() do
			if d:IsA("BasePart") and d.Size.X > 400 then
				d.Color = MEADOW[real.land]
			end
		end
		local row = table.clone(real)
		row.x, row.z, row.turn = 0, 0, 0
		local bed = require(Client.Bed).new(ctx, row)
		s.Core.World.Kit:Ready(bed:Names(), 100)
		local actor = require(Client.Actor).new(ctx, bed, function()
			return 0
		end)
		local begin = ctx:Now()
		local see = {
			key = row.key,
			mood = "wake",
			size = 3,
			at = begin,
			till = begin + 14,
			spots = { 0, 0, 0, 0 },
			pulled = 0,
			leg = { x0 = 0, z0 = 0, x1 = 0, z1 = 0, at = begin, till = begin },
		}
		for _, shot in
			{
				{ 1, "asleep" },
				{ 3, "one eye" },
				{ 4.25, "awake" },
				{ 4.85, "it rises" },
				{ 9.4, "on its feet" },
				{ 9.5, "the side" },
			}
		do
			while ctx:Now() - begin < shot[1] do
				actor:Step(1 / 20, ctx:Now(), see, {})
				s:Step(1 / 20)
			end
			local from = if shot[2] == "the side"
				then Vector3.new(-262, 60, 90)
				else Vector3.new(-112, 34, 262)
			s:Camera(CFrame.lookAt(from, Vector3.new(0, 68, 0)), 50)
			s:Step(1 / 60)
			s:Shot(row.name .. ", " .. shot[2])
		end
		actor:Destroy()
		bed:Destroy()
	end
end
