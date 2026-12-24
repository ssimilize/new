-- Film one, shot 6 (lane body, with land): the world is a toy. The bouncer beside the village is slid to a kitten, she hops onto it, slides it up
-- to a hill and flies over the roofs. Then the cottage at the brook: small, she stands on it, large: it lifts and throws her over the water.
-- One client. The ways headless: lune run labs/body/route toys 3; lune run labs/body/route brook 3
local thumb = require(script.Parent.thumb) :: any

return {
	seconds = 50,
	server = function(stage)
		thumb.start(stage, -316, -276, 0)
	end,
	client = function(stage)
		if stage.index ~= 1 then
			return
		end
		local my = thumb.new(stage)
		local Things = require(game:GetService("ReplicatedStorage").Systems.Land.Things) :: any
		-- A finger on the thing nearest to that place.
		local function slide(recipe: string, x: number, z: number, size: number)
			local row, near = nil, 40
			for _, one in Things.of("toon") do
				local far = math.sqrt((one.x - x) ^ 2 + (one.z - z) ^ 2)
				if one.recipe == recipe and one.key and far < near then
					row, near = one, far
				end
			end
			if row then
				my.system("Big", "Wish", row.key, size, row.natural)
			else
				stage.note("not there", recipe)
			end
		end
		my.step("small")
		my.size(0)
		my.stop(0.8)
		slide("toon/decor_bouncer", -326, -263, 0)
		my.stop(0.9)
		my.step("on it")
		my.to(-323, -267, 1.2, 2)
		my.hop(0.25)
		my.to(-326, -263, 0.6, 1.2)
		my.stop(0.5)
		my.step("up")
		slide("toon/decor_bouncer", -326, -263, 3)
		my.stop(0.25)
		my.to(-354, -204, 3, 5)
		my.stop(1.4)
		stage.note("came down at", tostring(my.place()))
		my.step("brook")
		stage.call("system", { system = "Mount", method = "Fling", args = { 0 } })
		my.size(1)
		my.to(-60, 190, 6, 14)
		my.stop(0.4)
		slide("toon/cottage", -25, 190, 0)
		my.size(0)
		my.stop(0.6)
		my.to(-25, 190, 1, 5)
		my.stop(0.5)
		my.step("over")
		slide("toon/cottage", -25, 190, 3)
		my.stop(0.2)
		my.to(58, 187, 5, 6)
		stage.note("over the brook at", tostring(my.place()))
		my.stop(1.5)
		my.done()
	end,
}
