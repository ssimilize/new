-- The camera of the real ring (systems/ring/src/shared/Places) with the real heads of all families of the workshop: whose eyes and whose crown are
-- in the picture at rest, pair by pair, and by how much a size differs from the next on the screen.
--   lune run labs/ring/real [own]     own = the camera of this lab instead (without Places.fit)
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local Vector3 = roblox.Vector3
local own = process.args[1] ~= nil
local fitted = process.args[1] == "fit"
local PATH = if own
	then "labs/ring/systems/ring_lab/src/shared/Places.luau"
	else "systems/ring/src/shared/Places.luau"
local STUDS = { 2, 8, 26, 96 }
local BIG = {
	SIZES = { { studs = 2 }, { studs = 8 }, { studs = 26 }, { studs = 96 } },
}
local source = fs.readFile(PATH)
source = source:gsub('require%(game:GetService%("ReplicatedStorage"%)%.Content%.Big%)', "BIG")
local Places =
	luau.load(source, { environment = { Vector3 = Vector3, BIG = BIG, math = math }, debugName = "Places" })()
local low = if own then 0 else 1

local lines = {}
for _, line in fs.readDir("content/pets") do
	local path = "content/pets/" .. line .. "/Rigs.luau"
	if fs.isFile(path) then
		local ok, rigs = pcall(function()
			return luau.load(fs.readFile(path), { debugName = "rigs" })()
		end)
		local forms = {}
		for form = 1, 4 do
			local rig = ok and (rigs[tostring(form)] or rigs["3"])
			if rig and rig.marks and rig.marks.eyes then
				local floats = (rig.hover or 0) * (rig.leg or 0.28)
				local crown = rig.marks.crown[2]
				local top = (rig.high or rig.bodyHigh)[2]
				local fit = if fitted then (Places :: any).fit(crown, top, floats) else 1
				forms[form] = {
					eye = (rig.marks.eyes[1][2] + floats) * fit,
					ahead = -rig.marks.eyes[1][3] * fit,
					crown = (crown + floats) * fit,
				}
			end
		end
		if #forms == 4 then
			table.insert(lines, { name = line, forms = forms })
		end
	end
end
print(#lines .. " families, " .. PATH .. (if fitted then ", with Places.fit" else ""))

local NAMES = { "kitten", "horse", "house", "hill" }
for mine = 1, 4 do
	for its = 1, 4 do
		local text = string.format("%-6s %-6s", NAMES[mine], NAMES[its])
		local rest = Places.lens(mine - low, its - low)
		-- The lens of the real ring gives way to a head that sticks out; the other one is an ordinary body then.
		local function given(head)
			if own then
				return rest
			end
			local near = (Places :: any).deep(math.min(mine, its) - 1)
			return (Places :: any).after(rest, (Places :: any).much(rest, { head }, near), near)
		end
		for _, who in { "me", "it" } do
			local size = if who == "me" then mine else its
			local at, turn = Places.home(who, mine - low, its - low)
			local eyes, crowns, bad = 0, 0, {}
			for _, line in lines do
				local form = line.forms[size]
				local ahead = form.ahead * math.cos(math.rad(turn)) * STUDS[size]
				local lens = given(at + Vector3.new(0, 0.84 * STUDS[size], 0)) -- Fighter:Brow
				local _, y = Places.see(lens, at + Vector3.new(0, form.eye * STUDS[size], ahead), 568 / 320)
				local _, top =
					Places.see(lens, at + Vector3.new(0, form.crown * STUDS[size], ahead * 0.6), 568 / 320)
				if y <= 0.97 then
					eyes += 1
				else
					table.insert(bad, line.name)
				end
				if top <= 1 then
					crowns += 1
				end
			end
			text ..= string.format(
				" | %s %2.0f %% eyes in %2d/%d crown in %2d%s",
				who,
				Places.box(who, mine - low, its - low, 568 / 320).share * 100,
				eyes,
				#lines,
				crowns,
				if #bad > 0 then " (" .. table.concat(bad, " ", 1, math.min(4, #bad)) .. ")" else ""
			)
		end
		print(text)
	end
end
