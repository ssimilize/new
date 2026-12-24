--[[
	Uses: the small things from the line, used out in the land. Wild does what its own habits allow: whoever came with a way, is held or
	sleeps takes no notice.

	  buns      a tray on her back: up to eight wild ones near walk after the smell for a minute
	  flower    ten minutes at her side: every few seconds the nearest shy one comes to her and stays a while, one after another
	  biscuit   given to one wild one beside her: it walks along, and its thought shows what it loves most (drawn by the client)
	  leaves    jump pressed again high in the air: she glides as foil does until she touches something

		local uses = Uses.new(ctx, { Mount, Wild = fn, Use = fn(player, id) -> boolean, Tall, Wide })
		uses:Do(player, what, key?) -> ok, news | why        news = { n, key? }
		uses:Step()   once a second        uses:Go(player)

	global.Work.out = { [u<id>] = { id, till } }: what she carries now, seen by everybody. A thing is only spent when somebody was there
	for it, and nothing is paid: friends and stars come from what one does with those who came.
]]
local Stuffs = require(game:GetService("ReplicatedStorage").Content.Stuffs)

local Uses = {}
Uses.__index = Uses

local SMELL, HERD, MINUTE = 70, 8, 60
local SCENT, BLOOM, STAY = 55, 600, 25
local HAND = 16 -- studs, and what the two bodies are wide
local SAIL = 14 -- seconds: from the highest thing of any land one is down by then
local PAUSE = 7 -- seconds between two who come to the flower

function Uses.new(ctx: any, tools: any): any
	return setmetatable({ ctx = ctx, tools = tools, next = {}, been = {} }, Uses)
end

function Uses:_out(player: any, id: string?, seconds: number?)
	local name = "u" .. player.UserId
	self.ctx:Global().out[name] = if id then { id = id, till = self.ctx:Exact() + (seconds or 0) } else nil
	self.ctx:DirtyGlobal("out", name)
end

-- Those who may be led, the nearest first.
function Uses:_near(player: any, reach: number): { any }
	local Wild, at = self.tools.Wild(), self.tools.Mount:Where(player)
	local list = {}
	for _, row in if Wild and at then Wild:Near(at.x, at.z, reach) else {} do
		if not row.way and not row.held and (not row.only or row.only == player.UserId) then
			table.insert(list, row)
		end
	end
	return list
end

function Uses:Do(player: any, what: string, key: string?): (boolean, any)
	local out = self.ctx:Global().out["u" .. player.UserId]
	if what == "flower" then
		if out or not self.tools.Use(player, "flower") then
			return false, "Not just now."
		end
		self:_out(player, "flower", BLOOM)
		self.next[player], self.been[player] = 0, {}
		return true, { n = 1 }
	elseif what == "leaves" then
		if out and out.id == "leaves" or not self.tools.Use(player, "leaves") then
			return false, "Not just now."
		end
		self.tools.Mount:Lend(player, Stuffs.ById.foil.move, SAIL)
		if not out then
			self:_out(player, "leaves", SAIL)
		end
		return true, { n = 1 }
	elseif what == "buns" then
		local list = self:_near(player, SMELL)
		if #list == 0 then
			return false, "Nobody is here to smell it."
		elseif out and out.id == "buns" or not self.tools.Use(player, "buns") then
			return false, "Not just now."
		end
		for n = 1, math.min(#list, HERD) do
			self.tools.Wild():Follow(list[n].key, player, MINUTE)
		end
		if not out then -- the flower stays where it is
			self:_out(player, "buns", MINUTE)
		end
		return true, { n = math.min(#list, HERD) }
	end
	for _, row in self:_near(player, HAND + 60) do
		if row.key == key then
			local at = self.tools.Mount:Where(player)
			local far = math.sqrt((row.x - at.x) ^ 2 + (row.z - at.z) ^ 2)
			if far > HAND + 0.6 * (self.tools.Wide(player) + self.tools.Tall(row.size)) then
				break
			elseif not self.tools.Use(player, "biscuit") then
				return false, "Not just now."
			end
			self.tools.Wild():Follow(row.key, player, MINUTE)
			return true, { n = 1, key = row.key }
		end
	end
	return false, "It is too far away."
end

function Uses:Step()
	local now = self.ctx:Exact()
	for _, player in self.ctx:Players() do
		local out = self.ctx:Global().out["u" .. player.UserId]
		if out and now >= out.till then
			self:_out(player, nil)
			self.next[player], self.been[player] = nil, nil
		elseif out and out.id == "flower" and now >= (self.next[player] or 0) then
			self.next[player] = now + PAUSE
			local been = self.been[player]
			for _, row in self:_near(player, SCENT) do
				if row.size < 3 and not been[row.key] then
					been[row.key] = true
					self.tools.Wild():Follow(row.key, player, STAY)
					break
				end
			end
		end
	end
end

function Uses:Go(player: any)
	self.next[player], self.been[player] = nil, nil
	self:_out(player, nil)
end

return Uses
