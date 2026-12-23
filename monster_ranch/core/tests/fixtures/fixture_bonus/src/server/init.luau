-- A test system (core/tests): changes the counter through a provider and listens to it.
local Bonus = { Name = "FixtureBonus", Dependencies = { "FixtureCounter" }, amount = 0 }

function Bonus.Init(ctx)
	ctx:GetSystem("FixtureCounter"):RegisterBonus("Bonus", function(_player)
		return Bonus.amount
	end)
	ctx.Bus:Subscribe("FixtureCounter.Added", function(player, detail)
		local session = ctx:Session(player)
		session.heard = (session.heard or 0) + detail.amount
		ctx:DirtySession(player, "heard")
		ctx:Global().total = (ctx:Global().total or 0) + detail.amount
		ctx:DirtyGlobal("total")
	end)
end

return Bonus
