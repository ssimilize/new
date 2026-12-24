-- One thumb, a minute, all four sizes (lane body): a kitten on the west road of Toon Meadows, a horse at a gallop through a herd, a house,
-- a hill that runs to the lake and stands still. Then up the beanstalk: a hill jumps beside it and is a kitten at the top. Down again as a
-- kitten in the air who is a house before the ground comes. One client; film from PlayStep 1 on.
local RunService = game:GetService("RunService")
local thumb = require(script.Parent.thumb) :: any

local STALK = Vector3.new(-380, 0, -85)

return {
	seconds = 80,
	server = function(stage)
		thumb.start(stage, -445, 330, 0)
	end,
	client = function(stage)
		if stage.index ~= 1 then
			return
		end
		local my = thumb.new(stage)
		my.step("kitten")
		my.size(0)
		my.to(-445, 245, 6, 6, my.hops({ 1.2, 2.6 }, 0.25))
		my.step("horse")
		my.size(1)
		my.to(-442, 150, 10, 7, my.hops({ 1.2 }, 0.3))
		my.to(-385, 105, 10, 7, my.hops({ 0.9 }, 0.3)) -- in a curve through the herd that lives there, and over one of them
		my.to(-425, 20, 10, 7)
		my.step("house")
		my.size(2)
		my.to(-445, -20, 10, 5)
		my.step("hill")
		my.size(3)
		my.to(-250, 60, 20, 6)
		my.stop(3)
		my.to(-398, -18, 7, 8)
		my.step("beanstalk")
		my.stop(0.6)
		local Things = require(game:GetService("ReplicatedStorage").Systems.Land.Things) :: any
		local leaves = {}
		for _, row in Things.of("toon") do
			if
				string.find(row.recipe, "toon/leaf", 1, true)
				and (Vector3.new(row.x, 0, row.z) - STALK).Magnitude < 40
			then
				table.insert(leaves, Things.place(row, 1).Position)
			end
		end
		table.sort(leaves, function(a, b)
			return a.Y < b.Y
		end)
		my.hop(0.8)
		task.wait(0.15)
		-- until the way up is over
		local high, still = my.place().Y, 0
		while still < 2 do
			RunService.RenderStepped:Wait()
			local now = my.place().Y
			still = if now > high + 0.05 then 0 else still + 1
			high = math.max(high, now)
		end
		my.size(0)
		task.wait(0.25)
		high = my.place().Y
		local leaf = leaves[3]
		-- the middle of a leaf lies further out from the stem than where it is fastened
		local out = Vector3.new(leaf.X - STALK.X, 0, leaf.Z - STALK.Z).Unit * 27
		my.to(leaf.X + out.X, leaf.Z + out.Z, 1.5, 3.5)
		stage.note(
			"how high",
			string.format("%.0f, and stands at %.0f on the leaf at %.0f", high, my.place().Y, leaf.Y)
		)
		my.stop(1.2)
		my.size(2) -- a house on a leaf ..
		my.stop(1.6)
		my.step("down")
		my.size(0) -- .. that is suddenly light: the leaf throws her
		local grown = false
		my.to(-300, 20, 10, 9, function(t)
			local at = my.place()
			if t > 0.8 and not grown and at.Y < (my.system("Land", "Height", at.X, at.Z) or 0) + 50 then
				grown = true
				my.size(2)
			end
		end)
		my.stop(2)
		my.done()
	end,
}
