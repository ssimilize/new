--[[
	Honours: what hangs at a home because of its best chain: over the gate a flag for each different thing in it, on the first link a
	bow, from GOLDEN flags on a golden brick on the pole. No number, no list. Everybody sees it, also while its owner is away on a ride.

		local honours = Honours.new(ctx)
		honours:Look(yard)          twice a second: what should hang there now (global.Chain.best)
		honours:Follow(yard)        every frame: the bow goes with its thing, also when that falls
		honours:Drop(yard)          honours:Destroy()
		Honours.spots(count) -> { { x, y } }, cords      where the flags hang, from the foot of the gate
]]

local replicated = game:GetService("ReplicatedStorage")
local Shared = require(replicated.Systems.Chain.Chain)
local Config = require(replicated.Systems.Home.Config)

local Honours = {}
Honours.__index = Honours

local SEE, GONE = 330, 380 -- studs from the camera
local EACH, MOST = 12, 24
local GOLDEN = 20
local NEW = 6 -- seconds after which a thing that appears is no news but the way it is
local GOLD = Color3.fromRGB(255, 205, 60)
local CLOTH = {
	Color3.fromRGB(255, 90, 95),
	Color3.fromRGB(255, 168, 60),
	Color3.fromRGB(255, 222, 80),
	Color3.fromRGB(110, 214, 90),
	Color3.fromRGB(70, 200, 200),
	Color3.fromRGB(70, 160, 255),
	Color3.fromRGB(160, 120, 255),
	Color3.fromRGB(255, 130, 200),
}

function Honours.new(ctx: any): any
	return setmetatable({ ctx = ctx, hung = {} }, Honours)
end

function Honours.spots(count: number): ({ { number } }, number)
	count = math.min(count, MOST)
	local cords, list = if count > EACH then 2 else 1, {}
	for n = 1, count do
		local row = if n > EACH then 2 else 1
		local many = if cords == 1 then count elseif row == 1 then EACH else count - EACH
		local index = n - (row - 1) * EACH
		local u = if many == 1 then 0 else ((index - 1) / (many - 1) * 2 - 1) * math.min(0.88, many * 0.09)
		list[n] = { u * 9.4, 15 + 3 * row - 2.4 * (1 - u * u) }
	end
	return list, cords
end

-- The same thing has the same colour at every gate.
local function cloth(recipe: string): Color3
	local sum = 7
	for i = 1, #recipe do
		sum = (sum * 31 + string.byte(recipe, i)) % 65521
	end
	return CLOTH[sum % #CLOTH + 1]
end

function Honours:_take(one: any)
	for _, thing in one.things do
		self.ctx.World.Kit:Drop(thing)
	end
	table.clear(one.things)
	one.key = nil
end

function Honours:_untie(one: any)
	if one.bow then
		self.ctx.World.Kit:Drop(one.bow)
		one.bow, one.on, one.piece, one.last = nil, nil, nil, nil
	end
end

function Honours:Drop(yard: any)
	local one = self.hung[yard]
	if one then
		self:_take(one)
		self:_untie(one)
		self.hung[yard] = nil
	end
end

function Honours:Look(yard: any)
	local ctx = self.ctx
	local camera = workspace.CurrentCamera
	local best = ctx.Store:Get("global.Chain.best.u" .. tostring(yard.user))
	local far = if camera then yard:Far(camera.CFrame.Position) else math.huge
	local one = self.hung[yard]
	if not best or yard.walks or yard.deck or far > (if one then GONE else SEE) then
		return self:Drop(yard)
	end
	if not one then
		one = { things = {}, since = ctx:Now() }
		self.hung[yard] = one
	end
	local Kit, Sound = ctx.World.Kit, ctx.Stage.Sound
	local news = ctx:Now() - one.since > NEW
	local gate = Config.GATE
	local at = yard:Frame({ x = gate.x, z = gate.z - 1.6, turn = 0 })
	local key = string.format("%s %.1f %.1f %.1f", table.concat(best.kinds, " "), at.X, at.Y, at.Z)
	if one.key ~= key then
		local first = one.key == nil
		self:_take(one)
		one.key = key
		local spots, cords = Honours.spots(#best.kinds)
		table.insert(one.things, Kit:Put("toon/chain_cord_" .. cords, at, {}))
		for n, spot in spots do
			local flag = Kit:Put(
				"toon/chain_flag",
				at * CFrame.new(spot[1], spot[2], 0),
				{ colour = cloth(best.kinds[n]), shadow = false }
			)
			ctx.World.Life:Add(flag, { swing = 9, period = 4, far = 120 })
			table.insert(one.things, flag)
		end
		if #best.kinds >= GOLDEN then
			local top = at * CFrame.new(9.5, 15.9 + 3 * cords, 0)
			table.insert(one.things, Kit:Put("toon/home_brick", top, { scale = 0.5, colour = GOLD }))
			table.insert(one.things, Kit:Put("toon/home_brick_giggle", top, { scale = 0.5, shadow = false }))
		end
		if news or first and one.fresh then
			Sound:Play("chain.flags", { at = at.Position + Vector3.new(0, 16, 0) })
			ctx.Stage.Fx:Burst("confetti", at.Position + Vector3.new(0, 16, 0), { size = 6 })
		end
	end
	local piece = yard.pieces[best.slot]
	if one.bow and (one.on ~= best.slot or one.piece ~= piece) then
		self:_untie(one)
	end
	if piece and not one.bow then
		one.on, one.piece = best.slot, piece
		one.bow = Kit:Put("toon/chain_bow", piece:Frame("all"), { shadow = false })
		self:Follow(yard)
		if news and one.bowed ~= best.slot then
			Sound:Play("chain.bow", { at = piece.At.Position })
		end
		one.bowed = best.slot
	end
end

-- The first chain of somebody's life hangs up while one looks: that is news, though nothing hung there before.
function Honours:Hail(yard: any)
	if not self.hung[yard] and not self.ctx.Store:Get("global.Chain.best.u" .. tostring(yard.user)) then
		self.hung[yard] = { things = {}, since = -math.huge, fresh = true }
	end
end

function Honours:Follow(yard: any)
	local one = self.hung[yard]
	local bow, piece = one and one.bow, one and one.piece
	if not bow or piece.gone or not yard.want[one.on] then
		return
	end
	local frame, size = piece:Frame("all"), yard:Drawn(one.on)
	if one.last == frame and one.size == size then
		return
	end
	local high, wide = Shared.shape(yard.want[one.on].recipe, size)
	local scale = math.max(0.35, wide * 0.42)
	if one.size ~= size then
		one.size = size
		self.ctx.World.Kit:Drop(bow)
		bow = self.ctx.World.Kit:Put("toon/chain_bow", frame, { scale = scale, shadow = false })
		one.bow = bow
	end
	one.last = frame
	bow:PivotTo(frame * CFrame.new(0, high * 0.98, 0))
end

function Honours:Destroy()
	for yard in self.hung do
		self:Drop(yard)
	end
end

return Honours
