-- A test system (core/tests): counts what its action adds, plus what providers add to it.
local Providers = require(game:GetService("ReplicatedStorage").Packages.Providers)

local Counter = {
	Name = "FixtureCounter",
	Profile = {
		Version = 2,
		Default = function()
			return { count = 0, secret = 0, best = { count = 0 } }
		end,
		-- Version 1 kept a plain number called value.
		Migrate = function(section, _from)
			assert(type(section.value) == "number", "no value to migrate")
			return { count = section.value, secret = 7 }
		end,
		Private = { "secret" },
	},
}

local bonus = Providers.new("FixtureCounter.Bonus")
local ctx

-- fn(player) -> how much more one Add counts.
function Counter:RegisterBonus(name, fn)
	return bonus:Register(name, fn)
end

function Counter.Init(context)
	ctx = context
	ctx.Net:Handle("Add", function(player, args)
		local section = ctx:Section(player)
		section.count += args.amount + bonus:Sum(player)
		section.best.count = math.max(section.best.count, section.count)
		section.secret += 1
		ctx:Dirty(player) -- the whole section: the private key must still stay here
		local session = ctx:Session(player)
		session.adds = (session.adds or 0) + 1
		ctx:DirtySession(player, "adds")
		ctx.Net:Fire(player, "Added", { count = section.count })
		ctx.Bus:Publish("Added", player, { amount = args.amount })
		return { count = section.count }
	end)
	ctx.Net:Handle("Refuse", function()
		ctx:Fail("The counter is resting.")
	end)
	ctx.Net:Handle("Crash", function()
		error("counter crashed")
	end)
end

function Counter.PlayerAdded(player, info)
	ctx:Session(player).away = info.awaySeconds
end

return Counter
