--[[
	Podium: who has won, in one picture and without a word. A drum comes up out of the ground under the winner and carries it; whoever
	looks on between the two (a bird, a duck) holds up an arrow that points at it. Nobody has won: the arrow cannot decide. Somebody
	has left: it points after them, and nobody stands high. Somebody small who has beaten somebody large gets two drums, one on the other.

		Podium.names -> { recipe }
		local podium = Podium.new(ctx, stand, folder, winner | nil, way, loser?)      both fighters; way = -1 mine, 1 the other one, 0 nobody, nil no arrow
		podium:Step(dt)          before the fighter steps            podium:Destroy()
]]

local Podium = {}
Podium.__index = Podium
Podium.names = { "toon/ring_podium", "toon/ring_sign" }

local WIDE, HIGH = 1.3, 0.26 -- of its height; of its width: the recipe is 1 wide
local LARGER, NEXT = 1.15, 0.86 -- so much taller is the loser: a second drum; as wide as the one below
local WAIT, RISE = 0.1, 0.42 -- seconds

function Podium.new(ctx: any, stand: any, folder: Instance, winner: any, way: number?, loser: any?): any
	local self = setmetatable({
		ctx = ctx,
		stand = stand,
		winner = winner,
		calm = not ctx.Prefs.Motion(),
		t = 0,
	}, Podium) :: any
	if stand.field and way then
		stand.field:Sign(way)
	end
	if winner then
		local wide, foot = winner.tall * WIDE, 0
		self.drums = {}
		for i = 1, if loser and loser.tall > winner.tall * LARGER then 2 else 1 do
			self.drums[i] = { foot = foot }
			foot += HIGH * wide
			self.drums[i].wide = wide
			wide *= NEXT
		end
		self.high = foot
		for _, drum in self.drums do
			drum.thing = ctx.World.Kit:Put(
				"toon/ring_podium",
				self:_place(drum, 0),
				{ scale = drum.wide, parent = folder, shadow = false }
			)
		end
		stand.stage.Sound:Play(
			"ring.pick",
			{ body = winner.size, at = stand:World(winner.home), pitch = 0.6 }
		)
	end
	return self
end

function Podium:_place(drum: any, up: number): CFrame
	local home = self.winner.home
	return self.stand:Frame(CFrame.new(home.X, home.Y + drum.foot - self.high * (1.05 - up), home.Z))
end

-- A little too far, and back: somebody small has pushed from below.
function Podium.up(t: number, calm: boolean?): number
	local u = math.clamp((t - WAIT) / RISE, 0, 1)
	return if calm then (if t > WAIT then 1 else 0) else u * (1 + 0.9 * (1 - u))
end

function Podium:Step(dt: number)
	self.t += dt
	local winner = self.winner
	if winner then
		local up = Podium.up(self.t, self.calm)
		for _, drum in self.drums do
			drum.thing:PivotTo(self:_place(drum, up))
		end
		winner.lift = self.high * math.max(0, up - 0.05)
	end
end

function Podium:Destroy()
	for _, drum in self.drums or {} do
		self.ctx.World.Kit:Drop(drum.thing)
	end
	self.drums = nil
end

return Podium
