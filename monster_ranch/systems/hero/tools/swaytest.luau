-- Where chains come to rest, beside where they were modelled: lune run systems/hero/tools/swaytest [pose]
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local Loader = require("../../../scripts/runtime/Loader")
local CFrame = require("../../../scripts/runtime/FixedCFrame")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Wear = Loader.get("Packages.Wear")
local hero = Wear.dress(Loader.get("Systems.Hero.Looks").storm, function(path)
	return Loader.get("Systems.Hero.Wear." .. string.gsub(path, "/", "."))
end)
local mover, sway = Wear.Poses.new("stand"), Wear.Sway.new(hero.chains)
mover:Set(process.args[1] or "stand")
local now
for _ = 1, 90 do
	mover:Step(1 / 30)
	now = Wear.Figure.solve(mover:Root(CFrame.new()), mover.angles, {})
	sway:Step(1 / 30, now, { wings = mover.wings, hands = mover.hands })
end
local function say(p)
	return string.format("(%.2f %.2f %.2f)", p.X, p.Y, p.Z)
end
for n, chain in hero.chains do
	if chain.kind ~= "wing" then
		local own = sway.chains[n]
		local above = Wear.Figure.warp(now, CFrame.identity, chain.above)
		local words = {}
		for i in chain.bones do
			local rest = above * chain.points[i + 1]
			table.insert(words, say(rest) .. ">" .. string.format("%.2f", (own.at[i] - rest).Magnitude))
		end
		print(chain.name, string.format("quick %.1f", own.quick), table.concat(words, " "))
	end
end
local _ = roblox
