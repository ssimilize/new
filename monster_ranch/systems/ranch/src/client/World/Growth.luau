--[[
	Growth: the ranch tells how far its player has come. Nothing says so; it just stands there one day, and it comes by air.

		local growth = Growth.new(ctx, plot, slices, tools)
		growth:Count(lines, pages)      how many pets there are, how many pages of the book are full
		growth:Step(dt)                 growth.has[name] = its things

	STEPS is the list: from so many lines or pages on, these things. What is new while somebody looks falls from the sky.
]]

local Growth = {}
Growth.__index = Growth

local function at(x: number, y: number, z: number, turn: number?): CFrame
	return CFrame.new(x, y, z) * CFrame.Angles(0, math.rad(turn or 0), 0)
end

local STEPS = {
	{
		name = "flags",
		lines = 6,
		things = {
			{ "toon/bunting", at(-40.5, 10.4, -56.6), 0.72 },
			{ "toon/bunting", at(26.5, 10.4, -56.6), 1.05 },
		},
	},
	{ name = "treehouse", lines = 12, things = { { "toon/treehouse", at(-3, 0, 51, 205), 1 } } },
	{
		name = "balloon",
		lines = 24,
		things = {
			{ "toon/balloon", at(-85, 70, -40), 1.05, { bob = 1.6, sway = 4, period = 14 } },
		},
	},
	{ name = "monument", lines = 36, things = { { "toon/monument", at(-6, 0, -17, 60), 1 } } },
	{
		name = "beds",
		pages = 3,
		things = {
			{ "toon/flowers", at(-14, 0, -52, 20), 0.6, { sway = 3, period = 6 } },
			{ "toon/lolly", at(-10.5, 0, -57, 0), 0.5, { sway = 3, period = 7 } },
			{ "toon/lolly", at(10.5, 0, -62.5, 0), 0.5, { sway = 3, period = 7 } },
		},
	},
	{ name = "rainbow", pages = 9, things = { { "toon/rainbow", at(0, 0, -60), 2.1 } } }, -- in the plane of the gate and wider than its ears: a frame from both sides, never a bar
}
local HIGH, FALL = 46, 0.9 -- studs, seconds

function Growth.new(ctx: any, plot: CFrame, slices: any, tools: any)
	return setmetatable(
		{ ctx = ctx, plot = plot, slices = slices, tools = tools, has = {}, falling = {} },
		Growth
	)
end

function Growth:_live(row: any, thing: any)
	if row[4] then
		self.ctx.World.Life:Add(thing, row[4])
	end
end

function Growth:Count(lines: number, pages: number)
	local fresh = self.known -- the first count is what was here before
	self.known = true
	for _, step in STEPS do
		local due = lines >= (step.lines or 0) and pages >= (step.pages or 0)
		if due and not self.has[step.name] then
			local things = {}
			self.has[step.name] = things
			for index, row in step.things do
				self.slices:Add(self.tools.own, function()
					if not self.ctx.World.Kit:Has(row[1]) then
						return
					end
					local up = if fresh then CFrame.new(0, HIGH, 0) else CFrame.identity
					local thing = self.tools.put(row[1], up * row[2], { scale = row[3] })
					table.insert(things, thing)
					if fresh then
						table.insert(self.falling, { thing = thing, row = row, t = -0.25 * index })
					else
						self:_live(row, thing)
					end
				end)
			end
		end
	end
end

function Growth:Step(dt: number)
	for index = #self.falling, 1, -1 do
		local one = self.falling[index]
		one.t += dt
		local u = math.clamp(one.t / FALL, 0, 1)
		one.thing:PivotTo(self.plot * CFrame.new(0, HIGH * (1 - u * u), 0) * one.row[2])
		if u >= 1 then
			table.remove(self.falling, index)
			self:_live(one.row, one.thing)
			local Stage = self.ctx.Stage
			local ground = (self.plot * one.row[2]).Position
			Stage.Sound:Play("land", { at = ground })
			Stage.Fx:Burst("land", ground, { size = 2 })
			Stage.Fx:Burst("confetti", ground, { size = 1.6 })
		end
	end
end

return Growth
