--[[
	Tuck: a guest pulls a blanket over a friend who sleeps at somebody's home. It carries her face and stays, and whoever lies under it sleeps
	on, also in the morning, until the owner comes, takes it off and sees who it was.

		local tuck = Tuck.new(ctx, yard)      an Extra of every yard, after folk; reads sites[..].tucks = { [m<n>] = user id }
		tuck:Do(name)                         at a friend's: pulls it over; at mine: takes it off
]]

local Face = require(script.Parent.Face)

local Tuck = {}
Tuck.__index = Tuck

local LOOK, REACH = 0.4, 9
local MADE = 4 -- studs high is the sleeper the blanket was made for
local V = Vector3.new
local COLOURS = {
	Color3.fromRGB(120, 190, 255),
	Color3.fromRGB(255, 150, 190),
	Color3.fromRGB(150, 220, 140),
	Color3.fromRGB(255, 205, 100),
	Color3.fromRGB(190, 160, 255),
}

function Tuck.new(ctx: any, yard: any): any
	return setmetatable({ ctx = ctx, yard = yard, all = {}, look = 0, clock = 0 }, Tuck)
end

function Tuck:_drop(name: string)
	local cover = self.all[name]
	self.all[name] = nil
	if cover.one.cover == cover then
		cover.one.cover = nil
	end
	self.ctx.World.Kit:Drop(cover.thing)
	cover.face:Destroy()
end

function Tuck:_put(name: string, one: any, user: number)
	local scale = one.studs / MADE
	local cover = {
		one = one,
		user = user,
		scale = scale,
		thing = self.ctx.World.Kit:Put("toon/home_blanket", one.critter.place, {
			parent = self.yard.folder,
			scale = scale,
			colour = COLOURS[user % #COLOURS + 1],
		}),
		face = Face(self.yard.folder, user, 1.7 * scale),
	}
	self.all[name], one.cover = cover, cover
	one.next = 0 -- it lies down at once, and stays
end

function Tuck:Do(name: string)
	local ctx, yard, one = self.ctx, self.yard, self.yard.extras.folk.all[name]
	if self.busy or not one then
		return
	end
	self.busy = true
	local ok, news = ctx.Net:Request("Tuck", { user = yard.user or ctx.Player.UserId, name = name })
	self.busy = false
	if not ok then
		ctx.UI.Toast({ Text = tostring(news), Icon = "moon", Kind = "bad" })
		return
	end
	local at = one.critter.place.Position + V(0, one.studs, 0)
	ctx.Stage.Fx:Burst(if yard.own then "hearts" else "zzz", at, { size = 1.6 })
	ctx.Stage.Sound:Play(if yard.own then "whoosh" else "purr", { at = at })
	ctx.Stage.Buzz("medium")
	if yard.own and news.from then
		ctx.UI.Toast({ Text = { "From %s", news.from }, Icon = "heart", Kind = "good" })
	end
end

function Tuck:_offer(name: string?)
	local Hud = self.ctx:Get("Hud")
	if not Hud or self.name == name then
		return
	end
	if self.ends then
		self.ends()
		self.ends = nil
	end
	self.name = name
	local one = name and self.yard.extras.folk.all[name]
	if one then
		local place = one.critter.place
		self.ends = Hud:Offer("home.tuck", {
			icon = if self.yard.own then "heart" else "moon",
			at = function()
				return one.critter.place.Position + V(0, one.studs + 2, 0)
			end,
			x = place.X,
			z = place.Z,
			reach = REACH + one.studs * 0.5,
			order = 4,
			new = self.yard.own,
			fn = function()
				task.spawn(function()
					self:Do(name)
				end)
			end,
		})
	end
end

function Tuck:_sync()
	local yard = self.yard
	local folk, site, me = yard.extras.folk, yard.site, yard.me()
	local tucks = site and self.ctx.Store:Get("global.Home.sites." .. site.id .. ".tucks") or {}
	for name, cover in table.clone(self.all) do
		if
			tucks[name] ~= cover.user
			or folk.all[name] ~= cover.one
			or cover.one.studs / MADE ~= cover.scale
		then
			self:_drop(name)
		end
	end
	local best, found = math.huge, nil
	for name, one in folk.all do
		if tucks[name] and not self.all[name] and not one.held and not one.guest then
			self:_put(name, one, tucks[name])
		end
		local wants = if yard.own
			then self.all[name] ~= nil
			else one.row.size and one.asleep and not tucks[name]
		if wants and me and not one.deck and not yard.quiet then
			local far = ((one.critter.place.Position - me) * V(1, 0, 1)).Magnitude - one.studs * 0.5
			if far < REACH + 2 and far < best then
				best, found = far, name
			end
		end
	end
	self:_offer(found)
end

function Tuck:Step(dt: number)
	self.clock += dt
	self.look -= dt
	if self.look <= 0 and self.yard.extras.folk then
		self.look = LOOK
		self:_sync()
	end
	for _, cover in self.all do -- it breathes with the sleeper
		local at = cover.one.critter.place
			* CFrame.new(0, 0.05 * cover.scale * math.sin(self.clock * 1.7), 0.35 * cover.scale)
		cover.thing:PivotTo(at)
		cover.face.CFrame = at
			* CFrame.new(V(0, 2.55, -1.15) * cover.scale)
			* CFrame.Angles(math.rad(55), 0, 0)
	end
end

function Tuck:Destroy()
	for name in table.clone(self.all) do
		self:_drop(name)
	end
	self:_offer(nil)
end

return Tuck
