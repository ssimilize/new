-- What the specs of the critters have in common.
return function(t)
	local Help = {}

	-- A client with nothing but the critters in it. Prefs, stage and player can be put in.
	function Help.client(prefs, stage)
		local h = t.TestKernel.new({ systems = {} })
		local c = t.ClientHarness.new(h, h:Join(), { noBoot = true })
		local steps = c:require(c.core.Steps).new()
		local Critters = c:require(c.core.Critters)
		local kernel = {
			Steps = steps,
			Prefs = prefs or { Quality = 3, Motion = true, Effects = true },
			Core = { Stage = stage },
			Player = c.localPlayer,
		}
		Critters.Attach(kernel)
		local g = c.globals
		local camera = c.world.workspace.CurrentCamera
		camera.CFrame = g.CFrame.new(0, 3, 22)
		return c, Critters, g, kernel
	end
	function Help.steps(c, seconds: number, fps: number?, each)
		local rate = fps or 60
		for _ = 1, math.floor(seconds * rate + 0.5) do
			c:Advance(1 / rate, 1 / rate)
			if each then
				each()
			end
		end
	end
	-- What the client warned about, without what other parts of the client say about themselves.
	function Help.problems(c): string
		local ours = {}
		for _, text in c:Problems() do
			if
				string.find(text, "Critters", 1, true) and not string.find(text, "Core.UI failed", 1, true)
			then
				table.insert(ours, text)
			end
		end
		return table.concat(ours, " | ")
	end
	Help.KINDS = { "fox", "bunny", "golem", "blob", "slug", "moth", "bug", "sprite" }
	-- The first line and form with this kind of body, among the old meshes; nothing when no line wears that body any more.
	local function wears(c, kind: string): (string?, number?)
		local Bodies = c:require(c.core.Critters.Bodies)
		local Shapes = c:require(c.core.Critters.Shapes)
		for _, line in t.Content("Lines").List do
			for form = 1, if Shapes.has(line.id) then 0 else 3 do
				if Bodies[(string.gsub(string.lower(line.names[form]), " ", ""))].kind == kind then
					return line.id, form
				end
			end
		end
		return nil, nil
	end
	function Help.lineOf(c, kind: string): (string, number)
		local line, form = wears(c, kind)
		for _, other in { "golem", "bug", "blob", "slug" } do -- nobody is a fox any more: whoever still has an old body does
			if not line then
				line, form = wears(c, other)
			end
		end
		if not line then
			error("no line of kind " .. kind)
		end
		return line, form :: number
	end
	-- The kinds that a line still wears: a kind drops out when its last line has come from the workshop (moth: Frostfly, 24 Dec 2026).
	function Help.kinds(c): { string }
		local out = {}
		for _, kind in Help.KINDS do
			if wears(c, kind) then
				table.insert(out, kind)
			end
		end
		return out
	end
	-- A line whose bodies did not come from the workshop yet; nil when all of them have.
	function Help.early(c): string?
		local Shapes = c:require(c.core.Critters.Shapes)
		for _, line in t.Content("Lines").List do
			if not Shapes.has(line.id) then
				return line.id
			end
		end
		return nil
	end
	return Help
end
