--[[
	Pool: the footprint in the Plush Land (lands/plush.md 7). Three cords hang out of its rim, a thin one, a lace and a rope; pulled all at
	once the pool draws itself shut like a bag, and one sees whom it belongs to, playing. Somebody enormous hides under a quilt, and its feet
	look out. Somebody small walks past, again and again, and finds nobody, on purpose. So the large one makes itself smaller, to hide
	better. And smaller. At last there is only a flat quilt, and somebody small who still looks; and on your shoulder something giggles.

	A show for client/Treads.
]]

local Workspace = game:GetService("Workspace")
local Giant = require(script.Parent.Giant)
local Thing = require(script.Parent.Minute.Thing)

local V = Vector3.new
local PITCH = { 1.6, 1, 0.55 } -- of the three cords
local GOLD = Color3.fromRGB(255, 205, 60)
-- Seconds of the film: hidden by; three walks past; smaller at; the quilt falls; over.
local HIDES, WALK, SMALLER, FALLS, LONG = 1.8, 1.9, { 8, 9.4, 10.8 }, 12.2, 17
local LARGE = { 0.95, 0.5, 0.24, 0.02 }

local Pool = {}
Pool.__index = Pool

local function smooth(k: number): number
	k = math.clamp(k, 0, 1)
	return k * k * (3 - 2 * k)
end

function Pool.new(shelf: any): any
	return setmetatable({
		ctx = shelf.ctx,
		parent = shelf.parent,
		rule = shelf.rule,
		spark = shelf.spark,
		height = shelf.height,
		large = Giant.new(shelf.ctx, shelf.parent),
		small = Giant.new(shelf.ctx, shelf.parent, Giant.FRIEND),
		glows = {},
		time = 0,
	}, Pool)
end

function Pool:_place(n: number): Vector3
	local stand = self.rule.stands[n]
	return V(stand.x, self.height(stand.x, stand.z) + 0.3, stand.z)
end

function Pool:Press(n: number)
	local at, Stage = self:_place(n), self.ctx.Stage
	Stage.Sound:Play("bell", { at = at, pitch = PITCH[n] })
	Stage.Sound:Play("creak", { at = at, pitch = PITCH[n], volume = 0.6 })
	Stage.Fx:Burst("stars", at + V(0, 3, 0), { colour = GOLD, size = 1 + n })
end

function Pool:Reset()
	self.ctx.Stage.Sound:Play("slide", { at = self:_place(2) })
end

function Pool:Play()
	local camera = Workspace.CurrentCamera
	local heel = self.rule.heel
	local middle = V(heel.x, 0, heel.z)
	local eye = if camera then camera.CFrame.Position else middle + V(0, 0, 100)
	local way = V(eye.X - heel.x, 0, eye.Z - heel.z)
	way = if way.Magnitude > 1 then way.Unit else V(0, 0, 1)
	-- It hides beyond the pool, seen from her; the small one walks between them.
	local back = middle - way * 58
	local front = middle - way * 26
	self.play = {
		t = 0,
		size = 1,
		toward = eye,
		way = way,
		side = V(way.Z, 0, -way.X),
		back = V(back.X, self.height(back.X, back.Z), back.Z),
		front = V(front.X, self.height(front.X, front.Z), front.Z),
	}
	self.ctx.Stage.Sound:Play("slide", { at = back, pitch = 0.6 })
	self.ctx.Stage.Fx:Burst("feathers", V(heel.x, self.height(heel.x, heel.z) + 4, heel.z), { size = 5 })
end

-- How large it is now, and whether it peeps: when the small one has just walked by.
function Pool:_hidden(play: any): (number, number)
	local t, Stage = play.t, self.ctx.Stage
	for i, at in SMALLER do
		if t >= at and play.size == i then
			play.size = i + 1
			play.changed = t
			Stage.Sound:Play("squeak", { at = play.back, pitch = 0.7 + 0.35 * i })
			Stage.Fx:Burst("poof", play.back + V(0, 60 * LARGE[i], 0), { size = 9 * LARGE[i] + 1 })
		end
	end
	local scale = LARGE[play.size]
	if play.size > 1 then
		scale += (LARGE[play.size - 1] - scale) * (1 - smooth((t - play.changed) / 0.35))
	end
	local peep = 0
	if play.size == 1 and t > HIDES then
		local k = ((t - HIDES) / WALK) % 1
		peep = smooth((k - 0.72) / 0.1) * (1 - smooth((k - 0.92) / 0.08))
	end
	return scale, peep
end

function Pool:_games(dt: number)
	local play, Stage = self.play, self.ctx.Stage
	local was = play.t
	play.t += dt
	local t = play.t
	local function at(moment: number): boolean
		return was < moment and t >= moment
	end
	local scale, peep = self:_hidden(play)
	local up = smooth(t / HIDES)
	local flat = smooth((t - FALLS) / 0.9)
	-- The large one: only its ears over the hem, and two feet below.
	if up > 0.03 and scale > 0.03 then
		self.large:Stand(play.back + V(0, (peep * 16 - 6) * scale, 0), play.toward, scale, 0.12, {
			nod = 10 * peep,
			squash = up,
		})
	else
		self.large:Away()
	end
	self.quilt = self.quilt
		or Thing.new(self.ctx.World.Kit, "plush/print_quilt", self.parent, { shadow = true })
	local wide = math.max(scale, 0.16)
	local stands =
		Giant.upright(play.back + play.way * 5 * wide + V(0, 9 * wide * (1 - flat) + 1, 0), play.toward)
	local flutter = math.rad(2.5) * math.sin(t * 2.2) * (1 - flat)
	self.quilt:At(
		stands * CFrame.Angles(flutter + math.rad(88) * flat, 0, 0),
		0.93 * wide * math.max(0.05, up),
		V(1, 1, 1 - 0.1 * peep)
	)
	-- The small one: past, back, past; then it waits, goes there, and looks.
	local walk = (t - HIDES) / WALK
	local x, hop, nod = 0, 0, 0
	if walk < 3 then
		local k = math.clamp(walk % 1 / 0.8, 0, 1)
		local from = if math.floor(walk) % 2 == 0 then -1 else 1
		x = if walk < 0 then -76 else from * (76 - 152 * smooth(k))
		hop = if k < 1 then math.abs(math.sin(k * math.pi * 6)) * 3 else 0
	elseif t < FALLS + 0.8 then
		x = 76 -- with its back to the quilt, counting
		nod = 14 * math.sin(t * 5)
	else
		local k = math.clamp((t - FALLS - 0.8) / 1.3, 0, 1)
		x = 76 - 66 * smooth(k)
		hop = if k < 1 then math.abs(math.sin(k * math.pi * 4)) * 3 else 0
		nod = if k >= 1 then 22 * math.sin(t * 3.2) else 0
	end
	local fade = 0.08 + 0.92 * smooth((t - LONG + 1.2) / 1.2)
	self.small:Stand(
		play.front + play.side * x + V(0, hop, 0),
		play.toward,
		0.13 * math.max(0.05, up),
		fade,
		{ nod = nod }
	)
	for i = 0, 2 do
		if at(HIDES + WALK * (i + 0.76)) then
			Stage.Sound:Play("giggle", { at = play.back, pitch = 0.6 })
		end
	end
	if at(FALLS + 0.7) then
		Stage.Sound:Play("poof", { at = play.back })
		Stage.Fx:Burst("feathers", play.back + V(0, 3, 0), { size = 2 })
	elseif at(FALLS + 3) then
		-- Nobody there. And who giggles on your shoulder?
		self.spark:Glow()
		Stage.Sound:Play("giggle", { pitch = 1.9, volume = 0.7 })
	end
	if t >= LONG then
		self:_off()
	end
end

function Pool:_off()
	self.play = nil
	self.large:Away()
	self.small:Away()
	if self.quilt then
		self.quilt:Destroy()
		self.quilt = nil
	end
end

function Pool:Step(dt: number, now: any)
	self.time += dt
	if self.play then
		self:_games(dt)
	end
	for n, stand in self.rule.stands do
		local glow = self.glows[n]
		if not glow then
			glow = Thing.new(self.ctx.World.Kit, "toon/print_toe", self.parent)
			glow:At(CFrame.new(self:_place(n)), stand.r * 1.5 / 44)
			self.glows[n] = glow
		end
		glow:Veil(
			if now.down[tostring(n)] or self.play
				then 0.1
				else (if now.found then 0.8 else 0.66) + 0.08 * math.sin(self.time * 1.6 + n)
		)
	end
end

function Pool:Clear()
	self:_off()
	for n, glow in self.glows do
		glow:Destroy()
		self.glows[n] = nil
	end
end

return Pool
