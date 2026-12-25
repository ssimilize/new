--[[
	Omen: the wonder of a land (content/Wonders), seen from everywhere before it begins. A ring of light in the colour of that land stands over
	the place and grows until it begins; then it opens, and a mark leads there as long as one still gets there and sees enough of it: the scene
	goes by the clock and waits for nobody, so nobody is called to something that is gone when she arrives. Who is there sees nothing of this:
	he sees the thing itself. It also tells the scenes on this phone when.

		local omen = Omen.new(ctx)       omen:Step(now, state)       omen:Destroy()       state = global.Hills.wonder
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Wonders = require(ReplicatedStorage.Content.Wonders)
local Worlds = require(ReplicatedStorage.Content.Worlds)

local Omen = {}
Omen.__index = Omen

local BEADS = 14
local HIGH = 240 -- studs over the land
local PACE = 36 -- studs a second on the way there: a house

-- Is it still worth setting out? `far` studs to its edge, `left` seconds until it is over. While she runs there this stays true.
function Omen.worth(far: number, left: number): boolean
	return left >= Wonders.SEEN + math.max(far, 0) / PACE
end

function Omen.new(ctx: any): any
	return setmetatable({ ctx = ctx, beads = {} }, Omen)
end

function Omen:_clear()
	for _, bead in self.beads do
		bead:Destroy()
	end
	table.clear(self.beads)
	if self.mark then
		self.mark()
		self.mark = nil
	end
	self.state, self.rang = nil, nil
end

function Omen:_begin(state: any)
	self.state = state
	local colour = Worlds.ById[state.land].colours.accent
	for i = 1, BEADS do
		local bead = Instance.new("Part")
		bead.Name = "Omen"
		bead.Shape = Enum.PartType.Ball
		bead.Material = Enum.Material.Neon
		bead.Color = colour:Lerp(Color3.new(1, 1, 1), if i % 2 == 0 then 0.5 else 0)
		bead.Anchored, bead.CanCollide, bead.CanQuery, bead.CanTouch, bead.CastShadow =
			true, false, false, false, false
		bead.Transparency = 1
		bead.Parent = workspace
		self.beads[i] = bead
	end
	local Hud, row, land = self.ctx:Get("Hud"), Wonders.ById[state.land], Lands.ById[state.land]
	if Hud then
		self.mark = Hud:Mark("wonder", {
			icon = "star",
			x = land.x + row.x,
			z = land.z + row.z,
			till = state.till,
			order = 3,
			colour = colour,
		})
	end
end

function Omen:Step(now: number, state: any)
	Wonders.set(state)
	if state and now >= state.till then
		state = nil
	end
	if self.state and (not state or state.at ~= self.state.at) then
		self:_clear()
	end
	if not state then
		return
	elseif not self.state then
		self:_begin(state)
	end
	local row, land = Wonders.ById[state.land], Lands.ById[state.land]
	local middle = Vector3.new(land.x + row.x, HIGH, land.z + row.z)
	local far = ((workspace.CurrentCamera.CFrame.Position - middle) * Vector3.new(1, 0, 1)).Magnitude
	local seen = math.clamp((far - row.r) / 250, 0, 1)
	if self.mark and not Omen.worth(far - row.r, state.till - now) then
		self.mark()
		self.mark = nil
	end
	-- It draws together until it begins, one bead after the other lights up, and then it opens wide.
	local left = state.at - now
	local share = math.clamp(1 - left / Wonders.NOTICE, 0, 1)
	local open = math.clamp(-left / 4, 0, 1)
	open = open * open * (3 - 2 * open)
	local wide = row.r * (0.75 - 0.35 * share + 0.85 * open)
	if left <= 0 and not self.rang then
		self.rang = true
		if left > -5 then
			self.ctx.Stage.Sound:Play("hill.gong", { at = middle, pitch = 1.5 })
		end
	end
	for i, bead in self.beads do
		local lit = math.clamp(share * BEADS - i + 1.5, 0, 1)
		local a = (i / BEADS) * 2 * math.pi + now * (0.12 + 0.5 * share * (1 - open))
		local size = (9 + 9 * share) * (1 + 0.14 * math.sin(now * 3 + i * 1.7))
		bead.Transparency = 1 - seen * lit * (0.85 - 0.35 * open)
		bead.Size = Vector3.one * math.max(size * lit, 0.05)
		bead.CFrame = CFrame.new(
			middle
				+ Vector3.new(
					math.cos(a) * wide,
					12 * math.sin(now * 0.8 + i) + 60 * open,
					math.sin(a) * wide
				)
		)
	end
end

function Omen:Destroy()
	self:_clear()
	Wonders.set(false)
end

return Omen
