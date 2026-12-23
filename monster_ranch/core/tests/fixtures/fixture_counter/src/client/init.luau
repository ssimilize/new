-- A test system (core/tests): tells the other client systems when the counter went up.
local Counter = { Name = "FixtureCounter", Screens = { "Board" } }

function Counter.Init(ctx)
	ctx.Net:On("Added", function(payload)
		ctx.Cue:Publish("Added", payload.count)
	end)
end

return Counter
