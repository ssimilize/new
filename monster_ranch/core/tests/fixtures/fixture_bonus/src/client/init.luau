-- A test system (core/tests): remembers the counter's cue, and counts frames.
local Bonus =
	{ Name = "FixtureBonus", Dependencies = { "FixtureCounter" }, heard = {}, slow = {}, frames = 0 }

function Bonus.Init(ctx)
	Bonus.ctx = ctx
	ctx.Cue:Subscribe("FixtureCounter.Added", function(count)
		table.insert(Bonus.heard, count)
	end)
	Bonus.job = ctx:OnStep(function()
		Bonus.frames += 1
	end, { name = "Frames" })
	ctx:OnStep(function(dt)
		table.insert(Bonus.slow, dt)
	end, { name = "Slow", hz = 2 })
end

return Bonus
