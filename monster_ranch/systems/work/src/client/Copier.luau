--[[
	Copier, client: what one does and sees with what comes out of the copier (server/Copier.luau).

	  paper    out in the land with wild ones near: a paw over her, tapped, a paper one stands there and they walk up to it
	  triple   at the washing line: a house over her, tapped, one more brick is in her bag
	  mirror   at the great one in her yard: tapped, she fights herself
	  globe    at the great one in her yard with a friend here: tapped, it snows, and the friend is shown the way

		local copier = Copier.new(ctx, ranches, line = fn() -> my Line | nil)
		copier:Look(at)      four times a second      copier:Destroy()
]]
local Players = game:GetService("Players")
local replicated = game:GetService("ReplicatedStorage")
local HomeConfig = require(replicated.Systems.Home.Config)
local Config = require(replicated.Systems.Work.Config)
local Places = require(replicated.Systems.Work.Places)
local Near = require(script.Parent.Near)

local Copier = {}
Copier.__index = Copier

local SEEN = 400 -- studs: so far one sees a paper one

function Copier.new(ctx: any, ranches: () -> { any }, line: () -> any): any
	local self = setmetatable({ ctx = ctx, ranches = ranches, line = line, papers = {}, flakes = 0 }, Copier)
	ctx.Net:On("Shaken", function(news)
		self:_shaken(news)
	end)
	return self
end

function Copier:_me(): CFrame?
	local Mount = self.ctx:Get("Mount")
	return Mount and Mount:Place()
end

function Copier:_shaken(news: any)
	local other = Players:GetPlayerByUserId(news.user)
	local Hud = self.ctx:Get("Hud")
	if not other then
		return
	end
	self.ctx.UI.Toast({ Text = { "%s has shaken a little snow globe.", other.DisplayName }, Icon = "home" })
	if Hud and Hud.Mark then
		if self.mark then
			self.mark.off()
		end
		self.mark = {
			off = Hud:Mark("work_globe", { icon = "home", x = news.x, z = news.z, when = "today" }),
			x = news.x,
			z = news.z,
			till = os.clock() + Config.COPIER.globe.snow,
		}
	end
end

-- The paper ones in sight.
function Copier:_papers(me: CFrame?)
	local ctx = self.ctx
	local all = ctx.Store:Get("global.Work.papers") or {}
	local Kit, Land = ctx.World.Kit, ctx:Get("Land")
	local recipe = Places.recipe("paper")
	local seen = {}
	for name, row in all do
		if row and me and Near.flat(me.Position, Vector3.new(row.x, 0, row.z)) < SEEN and Kit:Has(recipe) then
			seen[name] = true
			if not self.papers[name] then
				local y = if Land then Land:Height(row.x, row.z) else 0
				local at = CFrame.new(row.x, y, row.z)
				self.papers[name] = Kit:Put(recipe, at, { scale = 2 })
				ctx.Stage.Fx:Burst("confetti", at.Position + Vector3.new(0, 4, 0), { size = 1.6 })
			end
		end
	end
	for name, thing in table.clone(self.papers) do
		if not seen[name] then
			Kit:Drop(thing)
			self.papers[name] = nil
		end
	end
end

-- Snow over every yard whose globe has just been shaken: a flurry, four times a second.
function Copier:_snow()
	local all = self.ctx.Store:Get("global.Work.snows") or {}
	for _, one in self.ranches() do
		local plot = one.yard.plot
		if plot and all["u" .. one.user] then
			self.flakes += 1
			local a, r = self.flakes * 2.4, 8 + (self.flakes * 7) % 34
			self.ctx.Stage.Fx:Burst(
				"petals",
				plot.Position + Vector3.new(math.cos(a) * r, 22, math.sin(a) * r),
				{ size = 2, colour = Color3.new(1, 1, 1) }
			)
		end
	end
end

function Copier:_find(me: CFrame): (string?, (() -> Vector3)?)
	local ctx, at = self.ctx, me.Position
	local Store = ctx.Store
	local have = Store:Get("profile.Work.line") or {}
	local Hud, Ring, Wild = ctx:Get("Hud"), ctx:Get("Ring"), ctx:Get("Wild")
	local mirror = not Store:Get("session.Work.mirror")
		and not (Ring and Ring:Fight())
		and Near.mine(self, "made_mirror", 2, at, Config.COPIER.mirror.beyond)
	if mirror then
		return "mirror", function()
			return mirror + Vector3.new(0, 11, 0)
		end
	end
	local globe = not Store:Get("session.Work.globe")
		and Hud
		and Hud.Pals
		and #Hud:Pals() > 0
		and Near.mine(self, "made_globe", 3, at, Config.COPIER.globe.beyond)
	if globe then
		return "globe", function()
			return globe + Vector3.new(0, 11, 0)
		end
	end
	local line = self.line()
	if line and Near.flat(line:Middle(), at) < Config.LINE.near then
		if (have.triple or 0) > 0 then
			return "triple", Near.above(self, me)
		end
	elseif
		(have.paper or 0) > 0
		and Wild
		and not Store:Get("global.Work.papers.u" .. ctx.Player.UserId)
		and Wild:Near(at, Config.COPIER.paper.near)[1]
	then
		return "paper", Near.above(self, me)
	end
	return nil, nil
end

local ICON = { paper = "paw", triple = "home", mirror = "scale", globe = "friends" }

function Copier:_offers(me: CFrame?)
	local Mount = self.ctx:Get("Mount")
	local what, over = nil, nil
	if me and Mount and not self.busy and not Mount:Busy() then
		what, over = self:_find(me)
	end
	Near.offer(self, "work.copier", what, what and {
		icon = ICON[what],
		at = over,
		reach = HomeConfig.ROUND[4] + Config.COPIER.globe.beyond,
		order = if what == "paper" then 1.1 else 1.6,
		fn = function()
			Near.use(self, what :: string, nil, nil, ICON[what])
		end,
	})
end

function Copier:Look(at: Vector3?)
	local me = self:_me()
	self:_papers(me)
	self:_snow()
	self:_offers(at and me)
	local mark = self.mark
	if
		mark
		and (
			os.clock() >= mark.till
			or me and Near.flat(me.Position, Vector3.new(mark.x, 0, mark.z)) < HomeConfig.NEAR
		)
	then
		mark.off()
		self.mark = nil
	end
end

function Copier:Destroy()
	Near.offer(self, "work.copier", nil, nil)
	if self.mark then
		self.mark.off()
		self.mark = nil
	end
	for name, thing in table.clone(self.papers) do
		self.ctx.World.Kit:Drop(thing)
		self.papers[name] = nil
	end
end

return Copier
