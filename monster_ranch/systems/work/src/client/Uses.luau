--[[
	Uses: what one takes from the line out into the land. The tray of buns steams on her back and a herd walks behind; the scent flower
	nods at her shoulder and one after another comes to it; two leaves open over her head when she jumps once more in the air; whoever gets the biscuit thinks of what it loves most. Everybody sees
	what others carry.

		local uses = Uses.new(ctx, lines = fn() -> my Line | nil)
		uses:Look(at)      four times a second: is somebody there for it? Then a picture floats over it
		uses:Step(dt)      uses:Loves() -> food id | nil      uses:Destroy()

	The server asks everything again: server/Uses.luau.
]]
local replicated = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Lines = require(replicated.Content.Lines)
local Foods = require(replicated.Content.Foods)
local Hold = require(replicated.Systems.Hold.Config)
local Stuffs = require(replicated.Content.Stuffs)
local Cloud = require(script.Parent.Cloud)

local Uses = {}
Uses.__index = Uses

local HERD, SMELL = 3, 45 -- so many so near, and one would like to see them walk after the tray
local HAND = 15
local PEG = 12
local SEEN = 160
local THINKS = 25 -- seconds
local WORN = {
	buns = { recipe = "toon/made_buns", at = CFrame.new(0, 0.3, 1.3), scale = 0.75 },
	leaves = { recipe = "toon/made_leaves", at = CFrame.new(0, 1.7, 0), scale = 1.9 },
	flower = { recipe = "toon/made_flower", at = CFrame.new(-1.05, 0.7, 0.35), scale = 0.6 },
}
local HIGH = 22 -- studs over the ground: nobody spends leaves on a hop
local ICON = { buns = "feed", flower = "leaf", biscuit = "candy", leaves = "leaf" }

function Uses.new(ctx: any, line: () -> any): any
	local self = setmetatable({ ctx = ctx, line = line, worn = {}, clock = 0 }, Uses)
	local Mount = ctx:Get("Mount")
	if Mount and Mount.Lender then
		Mount:Lender("work.leaves", function()
			return self:_sail()
		end)
	end
	return self
end

-- Jump, high in the air, and leaves on the line: at once, and the server hears of it on the way.
function Uses:_sail(): any
	local ctx = self.ctx
	local have, out =
		ctx.Store:Get("profile.Work.line") or {}, ctx.Store:Get("global.Work.out.u" .. ctx.Player.UserId)
	local at, Land = ctx:Get("Mount"):Place().Position, ctx:Get("Land")
	if (have.leaves or 0) < 1 or self.busy or out and out.id == "leaves" then
		return nil
	elseif Land and at.Y - Land:Height(at.X, at.Z) < HIGH then
		return nil
	end
	self:_do("leaves")
	ctx.Stage.Sound:Play("whoosh", { at = at, pitch = 1.3 })
	ctx.Stage.Fx:Burst("petals", at + Vector3.new(0, 3, 0), { size = 1.2 })
	return Stuffs.ById.foil.move
end

function Uses:_quiet()
	if self.offer then
		self.offer.stop()
		self.offer = nil
	end
end

function Uses:_do(what: string, row: any?)
	if self.busy then
		return
	end
	self.busy = true
	task.spawn(function()
		local ok, news = self.ctx.Net:Request("Use", { what = what, key = row and row.key })
		self.busy = false
		local Stage = self.ctx.Stage
		if not ok then
			self.ctx.UI.Toast({ Text = tostring(news), Icon = ICON[what], Kind = "bad" })
			return
		end
		Stage.Buzz("light")
		if what == "biscuit" and row then
			self:_think(row)
		end
	end)
end

function Uses:_think(row: any)
	if self.thought then
		self.thought.cloud:Drop()
		self.thought = nil
	end
	local food = Foods.ById[Hold.favourite(row.line)]
	local recipe = food.world .. "/food_" .. food.id
	local Kit = self.ctx.World.Kit
	if Lines.ById[row.line] and Kit:Has(recipe) then
		self.thought = { key = row.key, food = food.id, cloud = Cloud.new(self.ctx, recipe), left = THINKS }
		self.ctx.Stage.Sound:Play("proud", { at = Vector3.new(row.x, row.y or 0, row.z) })
	end
end

function Uses:Loves(): string?
	return self.thought and self.thought.food
end

-- What could be used here, and on whom: the one beside her first, then the herd, then the line itself.
function Uses:_find(at: Vector3): (string?, any, Vector3?)
	local have = self.ctx.Store:Get("profile.Work.line") or {}
	local out = self.ctx.Store:Get("global.Work.out.u" .. self.ctx.Player.UserId)
	local Wild, Mount = self.ctx:Get("Wild"), self.ctx:Get("Mount")
	if self.busy or Mount and Mount:Busy() then
		return nil
	end
	if Wild and ((have.biscuit or 0) > 0 or (have.buns or 0) > 0 and not (out and out.id == "buns")) then
		local free = {}
		for _, row in Wild:Near(at, SMELL) do
			if not row.way then
				table.insert(free, row)
			end
		end
		local first = free[1]
		if first then
			local over = Vector3.new(first.x, (first.y or at.Y) + first.studs + 2, first.z)
			local far = math.sqrt((first.x - at.X) ^ 2 + (first.z - at.Z) ^ 2) - first.studs / 2
			if (have.biscuit or 0) > 0 and far < HAND and not self.thought then
				return "biscuit", first, over
			elseif (have.buns or 0) > 0 and not (out and out.id == "buns") and #free >= HERD then
				return "buns", first, over
			end
		end
	end
	local line = self.line()
	if (have.flower or 0) > 0 and not out and line then
		local middle = line:Middle()
		if ((middle - at) * Vector3.new(1, 0, 1)).Magnitude < PEG then
			return "flower", nil, middle + Vector3.new(0, 3, 0)
		end
	end
	return nil
end

function Uses:Look(at: Vector3?)
	local Hud = self.ctx:Get("Hud")
	local what, row, over = nil, nil, nil
	if at and Hud then
		what, row, over = self:_find(at)
	end
	local key = what and (what .. (row and row.key or ""))
	if (self.offer and self.offer.key) == key then
		if self.offer then
			self.offer.at = over -- it walks about
		end
		return
	end
	self:_quiet()
	if what then
		local offer: any = { key = key, at = over }
		offer.stop = self.prompts:Offer(Hud, "work.use", {
			icon = ICON[what],
			at = function()
				return offer.at
			end,
			reach = if what == "buns" then SMELL else HAND + 12,
			order = 1,
			fn = function()
				self:_do(what, row)
			end,
		})
		self.offer = offer
	end
end

function Uses:_wear(name: string, id: string?)
	local one = self.worn[name]
	if one and one.id ~= id then
		self.ctx.World.Kit:Drop(one.thing)
		self.worn[name], one = nil, nil
	end
	local row = id and WORN[id]
	if row and not one and self.ctx.World.Kit:Has(row.recipe) then
		self.worn[name] = {
			id = id,
			row = row,
			thing = self.ctx.World.Kit:Put(
				row.recipe,
				CFrame.new(0, -400, 0),
				{ scale = row.scale, shadow = false }
			),
		}
	end
end

function Uses:Step(dt: number)
	self.clock += dt
	local out = self.ctx.Store:Get("global.Work.out") or {}
	local camera = workspace.CurrentCamera
	local eye = camera and camera.CFrame.Position
	local seen = {}
	for _, player in Players:GetPlayers() do
		local name = "u" .. player.UserId
		local root = player.Character and player.Character.PrimaryPart
		local id = out[name] and out[name].id
		if id and root and eye and (root.Position - eye).Magnitude < SEEN then
			seen[name] = true
			self:_wear(name, id)
			local one = self.worn[name]
			if one then
				local nod =
					CFrame.Angles(0.08 * math.sin(self.clock * 3.1), 0, 0.1 * math.sin(self.clock * 2.3))
				one.thing:PivotTo(root.CFrame * one.row.at * nod)
			end
		end
	end
	for name in table.clone(self.worn) do
		if not seen[name] then
			self:_wear(name, nil)
		end
	end
	local thought = self.thought
	if thought then
		thought.left -= dt
		local Wild = self.ctx:Get("Wild")
		local row = Wild and Wild:Row(thought.key)
		if thought.left <= 0 or not row then
			thought.cloud:Drop()
			self.thought = nil
		else
			local scale = 0.6 + 0.25 * row.size
			thought.cloud:Show(Vector3.new(row.x, row.y + row.studs + 3.5 * scale, row.z), scale, dt)
		end
	end
end

function Uses:Destroy()
	self:_quiet()
	local Mount = self.ctx:Get("Mount")
	if Mount and Mount.Lender then
		Mount:Lender("work.leaves", nil)
	end
	for name in table.clone(self.worn) do
		self:_wear(name, nil)
	end
	if self.thought then
		self.thought.cloud:Drop()
		self.thought = nil
	end
end

return Uses
