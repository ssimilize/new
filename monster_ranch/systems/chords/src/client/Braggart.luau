--[[
	Braggart, client: its molehill and its sash, the pin, the prompt, and what it thinks of you afterwards. The ring itself is the ring's.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Rules = require(ReplicatedStorage.Systems.Chords.Braggart)

local Braggart = {}
Braggart.__index = Braggart

local SEES, MINE = 700, 330 -- studs
local BARE = 11 -- studs round it without tall grass: it wants to be seen
local HILL = 1.5 -- the molehill, times its 5 studs
local V3 = Vector3.new

local SAYS = {
	ring = "It wants to win. Just once!",
	sulk = "It sulks. Let it win!",
	bored = "It wants a real try!",
}

function Braggart.new(ctx: any): any
	return setmetatable({ ctx = ctx, seen = {}, time = 0 }, Braggart)
end

local function gone(self: any, id: string)
	local view = self.seen[id]
	self.seen[id] = nil
	for _, thing in { view.hill, view.sash } do
		thing:Destroy()
	end
	for _, name in { "pin", "offer" } do
		if view[name] then
			view[name]()
		end
	end
	self.ctx:Get("Land"):Roof("chords_braggart" .. id, nil)
end

function Braggart:Clear()
	for id in table.clone(self.seen) do
		gone(self, id)
	end
end

function Braggart:_dare(id: string)
	local ctx = self.ctx
	if self.going then
		return
	end
	self.going = true
	ctx.Stage.Buzz("medium")
	task.spawn(function()
		local ok, why = ctx.Net:Request("Dare", { id = id })
		self.going = false
		if not ok and type(why) == "string" then
			ctx.UI.Toast({ Text = why, Icon = "ring" })
		end
	end)
end

function Braggart:_mood(view: any, row: any)
	local ctx = self.ctx
	local me = ctx.Player.UserId
	local Sound, Fx = ctx.Stage.Sound, ctx.Stage.Fx
	local at = V3(row.x, view.top + 2, row.z)
	if row.user == me then
		view.mine = true
	end
	if row.mood == "sulk" then
		Sound:Play("asks", { at = at, pitch = 0.7 })
	elseif row.mood == "won" then
		Fx:Burst("confetti", at + V3(0, 2, 0), { size = 3 })
		Fx:Burst("hearts", at, { size = 1.5 })
		Sound:Play("cheer", { at = at, pitch = 1.4 })
	end
	local says = SAYS[row.mood]
	if says and view.mine then
		ctx.UI.Toast({ Text = says, Icon = if row.mood == "ring" then "flag" else "ring" })
	end
	if row.mood ~= "ring" then
		view.mine = false
	end
end

function Braggart:_hud(view: any, id: string, row: any, near: number)
	local Hud = self.ctx:Get("Hud")
	local open = Hud and self.ctx.Store:Get("session.Chords.open.braggart") == true and row.mood == "proud"
	local pin, offer = open and near < MINE, open and near < MINE
	if pin and not view.pin then
		view.pin = Hud:Mark("chords_braggart", { icon = "flag", x = row.x, z = row.z, up = 9, order = 5 })
	elseif not pin and view.pin then
		view.pin()
		view.pin = nil
	end
	if offer and not view.offer then
		view.offer = Hud:Offer("chords_braggart", {
			icon = "ring",
			x = row.x,
			z = row.z,
			y = view.top,
			up = 4,
			reach = Rules.REACH,
			order = 38,
			fn = function()
				self:_dare(id)
			end,
		})
	elseif not offer and view.offer then
		view.offer()
		view.offer = nil
	end
end

function Braggart:Step(dt: number)
	local ctx = self.ctx
	local rows = ctx.Store:Get("global.Chords.shows") or {}
	self.time += dt
	for id in table.clone(self.seen) do
		if not rows[id] then
			gone(self, id)
		end
	end
	if next(rows) == nil then
		return
	end
	local me = ctx:Get("Mount"):Place().Position
	for id, row in rows do
		local near = math.sqrt((me.X - row.x) ^ 2 + (me.Z - row.z) ^ 2)
		if near > SEES then
			if self.seen[id] then
				gone(self, id)
			end
			continue
		end
		local view = self.seen[id]
		if not view then
			local Folk = ctx:Get("Folk")
			view = {
				hill = Folk:Thing("chords/molehill", Workspace, { shadow = true }),
				sash = Folk:Thing("chords/sash", Workspace, { shadow = false }),
				top = ctx:Get("Land"):Height(row.x, row.z),
				mood = "proud",
			}
			self.seen[id] = view
			ctx:Get("Land"):Roof(
				"chords_braggart" .. id,
				{ x = row.x, z = row.z, r = BARE, low = view.top, high = view.top - 2 }
			)
		end
		if view.mood ~= row.mood or view.since ~= row.at then
			view.mood, view.since = row.mood, row.at
			self:_mood(view, row)
		end
		self:_hud(view, id, row, near)
		local Wild = ctx:Get("Wild")
		local critter = Wild:Body(row.key)
		local stage = row.mood ~= "ring"
		local seen = critter and critter.place and stage
		view.sash:Show(seen == true)
		local turn = critter and critter.place and critter.place.LookVector or V3(0, 0, -1)
		view.hill:At(
			CFrame.new(row.x, view.top, row.z) * CFrame.Angles(0, math.atan2(turn.X, turn.Z), 0),
			HILL
		)
		if seen then
			-- The hill has no ground of its own: the kitten is lifted onto it, and stamps.
			local stamp = if row.mood == "proud" then math.max(0, math.sin(self.time * 5)) * 0.3 else 0
			local place = critter.place
			local up = view.top + 1.3 * HILL - place.Position.Y
			if up > 0.05 then
				place += V3(0, up + stamp, 0)
				critter:Place(place)
			end
			local neck = critter:Local("neck").Position
			view.sash:At(place * CFrame.new(neck) * CFrame.Angles(0, math.pi, 0), critter.height * 0.62)
		end
	end
end

return Braggart
