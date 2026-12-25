-- Two friends on Roblox join one server with everything in it and play ten minutes (scripts/evening/Pair): a tap on her face, and they stand
-- beside each other; one rides off and calls, the other one is there; and never more than two minutes without something for four hands.
-- The table of the minutes: lune run scripts/evening -- --pair 10
return function(t)
	local task = table.clone(require("@lune/task"))
	task.wait = function() -- two bots share one clock
		return 0
	end
	t.Loader.setGlobal("task", task)
	local Bot = require("../../../scripts/evening/Bot")
	local Pair = require("../../../scripts/evening/Pair")

	t.it("two who come together find each other, and always have something to do together", function()
		t.Content("Opening").pretend(0)
		local options: any = { seed = 1, nonsense = 0, players = 1, pair = 10, day = 1, away = 16, first = 1 }
		local tools = {
			TestKernel = t.TestKernel,
			MockAdapters = t.MockAdapters,
			ClientHarness = t.ClientHarness,
			Loader = t.Loader,
			warnings = t.warnings,
			Content = t.Content,
			Shared = t.Shared,
		}
		local text = Pair.play(Bot.new(tools, options), tools, options)
		for _, must in
			{ "**find** (hud): together", "**come** (hud): together", "Never more than two minutes." }
		do
			if not string.find(text, must, 1, true) then
				error("not in the report: " .. must .. "\n" .. text, 0)
			end
		end
	end)
end
