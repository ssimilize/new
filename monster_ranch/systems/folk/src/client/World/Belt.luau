--[[
	Belt: the belt of the cups, on everybody who has one: a patch for each rule of the week she has won a ring under (shared/Turns), at most
	twelve. The first sits beside the buckle, the next on the other side of it, and so on round to the back; with all twelve it is a
	size larger, and one knows her by it across a whole square.

		local belts = Belt.new(ctx)       belts:Step()      each frame       belts:Of(user) -> number of patches one sees now
		belts:Destroy()

	Reads global.Folk.belts { [u<id>] = { n } }. She has it where her waist is, whatever she wears, rides or dances.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Turns = require(ReplicatedStorage.Systems.Folk.Turns)

local Me = require(script.Parent.Me)
local Thing = require(script.Parent.Thing)

type Any = any

local Belt = {}
Belt.__index = Belt

local MOST = 6 -- belts at the same time, the nearest ones
local FAR = 110 -- studs
local LOOK = 0.5 -- seconds between two looks around
local ALL = 0 -- rules there are
for _, turn in Turns.List do
	ALL += if turn.gone then 0 else 1
end
local PATCH = 0.36 -- a patch is one stud to the rim
local ROUND = Vector3.new(1.2, 0.13, 1.05) -- from the middle of the belt to a patch; they sit by turns a little higher and lower

-- Where the n-th patch sits, seen from the middle of the belt; the buckle is in front (-Z).
local function seat(n: number): CFrame
	local side = if n % 2 == 1 then 1 else -1
	local a = side * math.ceil(n / 2) * 2 * math.pi / (ALL + 1)
	local up = if math.ceil(n / 2) % 2 == 1 then ROUND.Y else -ROUND.Y
	return CFrame.new(math.sin(a) * ROUND.X, up, -math.cos(a) * ROUND.Z) * CFrame.Angles(0, math.pi - a, 0)
end

function Belt.new(ctx: Any): Any
	local folder = Instance.new("Folder")
	folder.Name = "Folk_belts"
	folder.Parent = Workspace
	return setmetatable({ _ctx = ctx, _folder = folder, _on = {}, _look = 0 }, Belt) :: Any
end

local function drop(one: Any)
	one.belt:Destroy()
	for _, patch in one.patches do
		patch.thing:Destroy()
	end
end

function Belt:Of(user: number): number
	local one = self._on[user]
	return if one then #one.patches else 0
end

function Belt:_put(user: number, list: { number }, sign: string)
	local Kit = self._ctx.World.Kit
	local one =
		{ sign = sign, belt = Thing.new(Kit, "folk/belt", self._folder, { shadow = true }), patches = {} }
	for index, n in list do
		one.patches[index] = { at = seat(index), thing = Thing.new(Kit, Turns.patch(n), self._folder) }
	end
	self._on[user] = one
end

function Belt:_around()
	local ctx = self._ctx
	local camera = Workspace.CurrentCamera
	local eye = if camera then camera.CFrame.Position else Vector3.zero
	local near = {}
	for key, list in ctx.Store:Get("global.Folk.belts") or {} do
		local user = tonumber(string.sub(key, 2))
		local player = user and Players:GetPlayerByUserId(user)
		local hero = player and Me.hero(ctx, user)
		local Hud = ctx:Get("Hud")
		if hero and not (Hud and Hud.Hidden and player ~= ctx.Player and Hud:Hidden(ctx.Player, player)) then
			local far = (hero:Middle().Position - eye).Magnitude
			if far < FAR then
				table.insert(near, { user = user, list = list, far = far })
			end
		end
	end
	table.sort(near, function(a, b)
		return a.far < b.far
	end)
	local wanted = {}
	for index = 1, math.min(MOST, #near) do
		local row = near[index]
		local sign = table.concat(row.list, " ")
		wanted[row.user] = true
		if self._on[row.user] and self._on[row.user].sign ~= sign then
			drop(self._on[row.user])
			self._on[row.user] = nil
		end
		if not self._on[row.user] then
			self:_put(row.user, row.list, sign)
		end
	end
	for user, one in self._on do
		if not wanted[user] then
			drop(one)
			self._on[user] = nil
		end
	end
end

function Belt:Step(dt: number)
	self._look -= dt
	if self._look <= 0 then
		self._look = LOOK
		self:_around()
	end
	for user, one in self._on do
		local hero = Me.hero(self._ctx, user)
		local part = hero and hero.Parts and hero.Parts[1]
		-- In a film with a figure of its own, or from inside her head, nothing of her is seen: no belt either.
		local seen = part ~= nil and part.LocalTransparencyModifier < 0.5
		one.belt:Show(seen)
		for _, patch in one.patches do
			patch.thing:Show(seen)
		end
		if seen then
			local k = Me.scale(hero) * (if #one.patches >= ALL then 1.18 else 1)
			local middle = hero:Middle()
			one.belt:At(middle, k)
			for _, patch in one.patches do
				patch.thing:At(middle * CFrame.new(patch.at.Position * k) * patch.at.Rotation, k * PATCH)
			end
		end
	end
end

function Belt:Destroy()
	for _, one in self._on do
		drop(one)
	end
	self._on = {}
	self._folder:Destroy()
end

return Belt
