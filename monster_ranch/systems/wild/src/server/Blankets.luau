--[[
	Blankets: nine families of folded lands creep out early, one every second day of her own (content/Calendar, NUMBERS.md 21.4). Who
	is not due yet lies beside the road under a blanket of cloud wool, for her alone; the others see it as they may. On its day the
	last knot is loose: as soon as she comes near, the blanket flies off, they tumble out, and a kitten comes to ask her.

		local blankets = Blankets.new({ ctx, Friends, Notice, herds = fn() -> { herd }, glades = fn(herd) -> { glade } })
		blankets:Step(p)                 once a second for each player who is somewhere
		p.waits = { [line] = { x, z, r, knots } }      who lies under one for this player: she and they do not see each other
	State session.Wild.blankets = the same. Save `woke = { [line] = true }`: hers is off.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Calendar = require(ReplicatedStorage.Content.Calendar)
local Config = require(ReplicatedStorage.Systems.Wild.Config)

local Blankets = {}
Blankets.__index = Blankets

function Blankets.new(env: any): any
	return setmetatable({ env = env }, Blankets)
end

-- Beside the road from which one sees their clearing best, with its feet to the road.
function Blankets:_spot(h): any
	if not h.lump then
		local glade = self.env.glades(h)[1]
		if glade and glade.fromX then
			local dx, dz = glade.x - glade.fromX, glade.z - glade.fromZ
			local far = math.max(1, math.sqrt(dx * dx + dz * dz))
			local off = math.min(Config.BLANKET.off, far)
			h.lump = {
				x = glade.fromX + dx / far * off,
				z = glade.fromZ + dz / far * off,
				r = math.atan2(dx, dz),
			}
		else
			h.lump = { x = h.homeX, z = h.homeZ, r = 0 }
		end
	end
	return h.lump
end

function Blankets:_open(p, h, save)
	local env = self.env
	save.woke[h.line] = true
	env.ctx:Dirty(p.player, "woke", h.line)
	p.waits[h.line] = nil
	local best, near = nil, math.huge
	for _, m in h.list do
		local d = (m.x - p.x) ^ 2 + (m.z - p.z) ^ 2
		if m.size == 0 and not m.held and d < near then
			best, near = m, d
		end
	end
	env.ctx.Net:Fire(p.player, "Woke", { line = h.line, x = h.lump.x, z = h.lump.z })
	if best then
		env.Notice.Begin(best, "come", p, env.ctx:Exact(), 40)
	end
end

function Blankets:Step(p)
	local env = self.env
	local ctx = env.ctx
	local save = ctx:Section(p.player)
	local today = Calendar.day(ctx:Now())
	local own = today - Calendar.day(ctx:Meta(p.player).created or ctx:Now())
	local waits, mark = {}, ""
	for _, h in env.herds() do
		if
			h.guest
			and not h.leaves
			and Calendar.creeps(h.line)
			and not save.woke[h.line]
			and not env.Friends:Has(p.player, h.line)
		then
			local at = self:_spot(h)
			local knots = Calendar.due(h.line, own) or 0
			waits[h.line] = { x = at.x, z = at.z, r = at.r, knots = knots }
			mark ..= string.format("%s%d %d %d,", h.line, knots, at.x, at.z)
		end
	end
	p.waits = waits
	if p.x and not p.busy then
		for _, h in env.herds() do
			local lump = h.guest and not h.leaves and h.awake and waits[h.line]
			if
				lump
				and lump.knots == 0
				and (lump.x - p.x) ^ 2 + (lump.z - p.z) ^ 2 < (Config.BLANKET.near + p.studs) ^ 2
			then
				self:_open(p, h, save)
				mark ..= "open"
				break -- one at a time
			end
		end
	end
	if p.mark ~= mark then
		p.mark = mark
		ctx:Session(p.player).blankets = p.waits
		ctx:DirtySession(p.player, "blankets")
	end
end

return Blankets
