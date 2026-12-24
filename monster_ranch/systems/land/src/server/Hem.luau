--[[
	Hem, server: the cloth at which all servers sew (shared/Hem). What lies on it is one record on the shelf; a stitch is seen here at once and
	goes there with the others once a minute, where it is added behind whatever the other servers have sewn. So nothing is lost and nothing
	counted twice; when the shelf is away the stitches wait.

		local hem = Hem.new(ctx)
		hem:Stitch(player, n, why) -> n        n more in her colour; her own number is in her save
		hem:Sew(player, n, tools) -> { ok, n, left } | { ok = false, why }        with a finger and with stars; tools = { Bag, Home, Mount }
		hem:Step(now)      once a second        hem:Close()      the last player leaves: what waits goes to the shelf

	Global    hem = { land = id | nil, n = stitches of everybody, b1 .. b16 = one string for each picture }
	Save      hem = { [land] = her own }      sewn = nil | { day, n }: with stars today
	Event     Stitched { n, first, mine }     to her: which places are hers
	why = "too far" | "too early" | "enough" (for today) | "stars"
	The laziest cheats: sewing from afar, more than forty a day, with the stars of the next step: all of it is looked up here.
]]

local replicated = game:GetService("ReplicatedStorage")
local Calendar = require(replicated.Content.Calendar)
local HomeConfig = require(replicated.Systems.Home.Config)
local Config = require(replicated.Systems.Land.Config)
local Rules = require(replicated.Systems.Land.Hem)

local C = Config.HEM

local Hem = {}
Hem.__index = Hem

function Hem.new(ctx: any): any
	local self = setmetatable({
		_ctx = ctx,
		_blocks = Rules.blank(), -- as everybody here sees it
		_n = 0,
		_waits = {}, -- colours that are not on the shelf yet
		_at = 0,
		_busy = false,
	}, Hem)
	self:_open()
	return self
end

function Hem:_open()
	local land = Rules.land()
	self._land, self._blocks, self._n, self._waits = land, Rules.blank(), 0, {}
	local state = { land = land, n = 0 }
	for i, text in self._blocks do
		state["b" .. i] = text
	end
	self._ctx:Global().hem = state
	self._ctx:DirtyGlobal("hem")
end

function Hem:_show(blocks: { string }, n: number)
	local state = self._ctx:Global().hem
	for i, text in blocks do
		if state["b" .. i] ~= text then
			state["b" .. i] = text
			self._ctx:DirtyGlobal("hem", "b" .. i)
		end
	end
	if state.n ~= n then
		state.n = n
		self._ctx:DirtyGlobal("hem", "n")
	end
	self._blocks, self._n = blocks, n
end

function Hem:Stitch(player: any, n: number, why: string): number
	n = math.clamp(math.floor(n), 0, C.most)
	if n == 0 then
		return 0
	end
	local ctx, land = self._ctx, self._land or "all"
	local save = ctx:Section(player)
	save.hem[land] = (save.hem[land] or 0) + n
	ctx:Dirty(player, "hem")
	local first = self._n + 1
	if self._land then
		local colours = table.create(n, Rules.thread(player.UserId))
		table.move(colours, 1, n, #self._waits + 1, self._waits)
		local blocks = table.clone(self._blocks)
		self:_show(blocks, (Rules.sew(blocks, self._n, colours)))
		ctx.Net:Fire(player, "Stitched", { n = n, first = first, mine = save.hem[land] })
	end
	ctx.Bus:Publish("Stitched", player, { n = n, why = why, mine = save.hem[land] })
	return n
end

function Hem:Sew(player: any, n: number, tools: any): any
	local ctx = self._ctx
	local here = tools.Mount:Where(player)
	if not self._land or not here or Rules.near(self._land, here.x, here.z) > C.reach then
		return { ok = false, why = "too far" }
	end
	local step = tools.Home:Step(player)
	if step < C.step then
		return { ok = false, why = "too early" }
	end
	local save, today = ctx:Section(player), Calendar.day(ctx:Now())
	local had = if save.sewn and save.sewn.day == today then save.sewn.n else 0
	n = math.min(n, C.day - had)
	if n <= 0 then
		return { ok = false, why = "enough" }
	end
	local after = HomeConfig.STEPS[step + 1]
	local free = tools.Bag:Count(player, "star", "all") - (if after then after.stars else 0)
	n = math.min(n, math.floor(free / C.price))
	if n <= 0 or not tools.Bag:Take(player, "star", "all", n * C.price, "stitch") then
		return { ok = false, why = "stars" }
	end
	save.sewn = { day = today, n = had + n }
	ctx:Dirty(player, "sewn")
	self:Stitch(player, n, "finger")
	return { ok = true, n = n, left = C.day - had - n }
end

-- To the shelf with what waits, and back with what the others have sewn.
function Hem:_trade()
	if self._busy or not self._land then
		return
	end
	self._busy = true
	local land, mine = self._land, self._waits
	self._waits = {}
	local Shelf = self._ctx.Services.Shelf
	local ok, record
	if #mine > 0 then
		ok, record = Shelf.Update("hem_" .. land, function(now)
			local blocks = now and now.blocks or Rules.blank()
			local n = Rules.sew(blocks, now and now.n or 0, mine)
			return { n = n, blocks = blocks }
		end)
	else
		ok, record = Shelf.Get("hem_" .. land)
	end
	self._busy = false
	if self._last and #self._waits > 0 and ok then -- she sewed on while the shelf was asked, and nobody will come after her
		self._last = false
		return self:_trade()
	end
	if self._land ~= land then
		return
	elseif not ok then
		table.move(self._waits, 1, #self._waits, #mine + 1, mine)
		self._waits = mine
	elseif record then
		local blocks = table.clone(record.blocks)
		self:_show(blocks, (Rules.sew(blocks, record.n, self._waits)))
	end
end

function Hem:Step(now: number)
	if Rules.land() ~= self._land then
		self:_open()
		self._at = 0
	end
	if now >= self._at then
		self._at = now + (if #self._waits > 0 then C.trade else C.look)
		self._ctx.Services.Spawn(function()
			self:_trade()
		end)
	elseif #self._waits > 0 and self._at > now + C.trade then
		self._at = now + C.trade
	end
end

function Hem:Close()
	self._last = true
	self._ctx.Services.Spawn(function() -- her save does not wait for it
		if #self._waits > 0 then
			self:_trade()
		end
	end)
end

return Hem
