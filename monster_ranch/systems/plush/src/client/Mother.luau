--[[
	Mother: she walks by the clock of the server with whoever sits on her feet, leaps onto the head of the bear, and stands beside her nest. In it, for me
	alone, her little one with its wish over the head.

	  Mother.new(ctx) -> mother
	  mother:Step(now, at)          at = where I am
	  mother:Body(t) -> CFrame          where she stands t seconds after she has taken somebody
	  mother:Fact(it, own)              glad | puzzled | hers
	  mother:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Live = require(ReplicatedStorage.Packages.Live)
local Shared = ReplicatedStorage.Systems.Plush
local Config = require(Shared.Config)
local Rules = require(Shared.Mother)
local MOTHER = Config.MOTHER

local V, CF = Vector3.new, CFrame.new
local SEEN = 620
-- What it wants, as a picture: small and large are the same paw.
local WISHES = {
	eat = { icon = "feed", size = 40 },
	wash = { icon = "bubble", size = 40 },
	big = { icon = "paw", size = 50 },
	small = { icon = "paw", size = 20 },
	sleep = { icon = "moon", size = 40 },
}

local Mother = {}
Mother.__index = Mother

function Mother.new(ctx: any): any
	return setmetatable({ ctx = ctx, pet = nil, baby = nil, nest = nil, bubble = nil, offer = nil }, Mother)
end

function Mother:_foot(): number
	local x, z = Config.at(MOTHER.nest.x, MOTHER.nest.z)
	return self.ctx:Get("Land"):Floor(x, z)
end

function Mother:Body(t: number): CFrame
	local x, z, up, share, dx, dz = Rules.way(t)
	local wx, wz = Config.at(x, z)
	local ground = self.ctx:Get("Land"):Floor(wx, wz)
	local y = if share > 0 then ground + (self:_foot() - ground) * share + up else ground
	if t >= Rules.long() then
		-- She stands at the edge and looks in.
		return CF(wx + dx * MOTHER.nest.r * 1.2, y, wz + dz * MOTHER.nest.r * 1.2)
			* CFrame.lookAlong(Vector3.zero, V(-dx, 0, -dz))
	end
	return CFrame.lookAlong(V(wx, y, wz), V(dx, 0, dz))
end

function Mother:_built()
	if self.nest then
		return
	end
	-- Ten clouds in a ring, and the quilt they lie on is his cap.
	self.nest = {}
	local nest = MOTHER.nest
	local x, z = Config.at(nest.x, nest.z)
	local y = self:_foot() + nest.up
	for i = 1, 10 do
		local turn = i / 10 * 2 * math.pi
		local at = CF(x + math.sin(turn) * nest.r, y - 1.5, z + math.cos(turn) * nest.r)
			* CFrame.Angles(0, turn + math.pi / 2, 0)
		table.insert(self.nest, self.ctx.World.Kit:Put("plush/cloud", at, { scale = 0.34 }))
	end
end

function Mother:_away()
	if self.baby then
		self.baby:Destroy()
		self.baby = nil
	end
	if self.bubble then
		self.bubble()
		self.bubble = nil
	end
	if self.offer then
		self.offer()
		self.offer = nil
	end
	self.wish = nil
end

-- The little one is mine alone: each of three has her own.
function Mother:_little(mine: any)
	local ctx = self.ctx
	local x, z = Config.at(MOTHER.nest.x, MOTHER.nest.z)
	local at = V(x, self:_foot() + MOTHER.nest.up, z - 3)
	if not self.baby then
		self.baby = ctx.Critters.New({
			line = MOTHER.line,
			form = 1,
			stuff = "plush",
			size = Big.SIZES[1].studs,
			own = false,
			role = "close",
			still = true,
		})
		self.baby:Place(CF(at) * CFrame.Angles(0, math.pi, 0))
	end
	if self.wish == mine.wish then
		return
	end
	self.wish = mine.wish
	if self.bubble then
		self.bubble()
	end
	if self.offer then
		self.offer()
		self.offer = nil
	end
	local row = WISHES[mine.wish]
	local UI = ctx.UI
	local _, stop = Live.Scope(function()
		return UI.Bubble({
			At = at + V(0, Big.SIZES[1].studs, 0),
			Up = 1.5,
			Kind = "paper",
			Size = Vector2.new(62, 58),
			Wants = true,
			Children = {
				UI.Icon(row.icon, {
					Name = "Wish",
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = row.size,
				}),
			},
		})
	end)
	self.bubble = stop
	if mine.wish == "eat" then
		self.offer = ctx:Get("Hud"):Offer("plush_feed", {
			icon = "feed",
			x = at.X,
			z = at.Z,
			y = at.Y,
			up = 4,
			reach = 40,
			order = 9,
			fn = function()
				ctx.Net:Request("Tend")
			end,
		})
	end
end

function Mother:Step(now: number, at: Vector3)
	local ctx = self.ctx
	local trip = ctx.Store:Get("global.Plush.mother")
	local x, z = Config.at(MOTHER.nest.x, MOTHER.nest.z)
	if not trip or math.max(math.abs(at.X - x), math.abs(at.Z - z)) > SEEN + 300 then
		self:Destroy()
		return
	end
	local t = now - trip.began
	if not self.pet then
		self.pet = ctx.Critters.New({
			line = MOTHER.line,
			form = 3,
			stuff = "plush",
			size = Big.SIZES[3].studs,
			own = false,
			role = "ridden",
			still = true,
		})
	end
	self:_built()
	local home = t >= Rules.long()
	self.pet:Drive(if t < MOTHER.walk then Rules.far() / MOTHER.walk else 0, 0)
	self.pet:Place(self:Body(math.min(t, Rules.long())))
	if home and not self.home then
		self.home = true
		ctx.Stage.Fx:Burst("feathers", self.pet.place.Position, { size = 4 })
		ctx.Stage.Sound:Play("bounce", { at = self.pet.place.Position, pitch = 0.6 })
		self.pet:LookAt(V(x, self:_foot() + MOTHER.nest.up + 2, z))
	end
	local mine = ctx.Store:Get("session.Plush.nest")
	if mine and mine.wish then
		self:_little(mine)
	else
		self:_away()
	end
end

function Mother:Fact(it: any, own: boolean)
	local pet, ctx = self.pet, self.ctx
	if not pet then
		return
	end
	local at = pet.place.Position
	if it.what == "puzzled" then
		pet:Own("headTilt")
		if own then
			ctx.Stage.Sound:Voice(MOTHER.line, "asks", { body = 2, at = at })
		end
	elseif it.what == "glad" then
		pet:Do("wave")
		if own and self.baby then
			local small = self.baby.place.Position
			self.baby:Do("jump")
			ctx.Stage.Fx:Burst("hearts", small + V(0, 3, 0), { size = 1.2 })
			ctx.Stage.Sound:Voice(MOTHER.line, "happy", { body = 0, at = small })
			ctx.Stage.Buzz("light")
		end
	elseif it.what == "hers" then
		ctx.Stage.Fx:Burst("hearts", at, { size = 3 })
		ctx.Stage.Sound:Voice(MOTHER.line, "happy", { body = 2, at = at })
	end
end

function Mother:Destroy()
	self:_away()
	if self.pet then
		self.pet:Destroy()
		self.pet = nil
	end
	for _, one in self.nest or {} do
		self.ctx.World.Kit:Drop(one)
	end
	self.nest, self.home = nil, nil
end

return Mother
