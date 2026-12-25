--[[
	Glass: what of a ranch stands between the eye and her is seen through until it is out of the way again. The camera of mount does that
	for what is solid; most of a home is toys and houses, which it does not know. An Extra of every yard.

		Glass.new(ctx, yard)
		Home:Glass(id, { thing, at, radius, height } | nil)         somebody else's thing at my home (a bell, a bowl): the same for it
]]

local replicated = game:GetService("ReplicatedStorage")
local Mount = require(replicated.Systems.Mount.Config)
local Rules = require(replicated.Systems.Home.Rules)
local Things = require(replicated.Systems.Home.Things)

local Glass = {}
Glass.__index = Glass
Glass.Others = {} :: { [string]: any } -- of the other systems

local LOOK = 0.1 -- seconds between two looks along the line
local LEAST = 0.35 -- of her own height: lower things cover nothing

function Glass.new(ctx: any, yard: any): any
	return setmetatable({ ctx = ctx, yard = yard, look = 0, all = {} }, Glass)
end

local function clear(piece: any, much: number)
	if not piece.order then -- a thing out of the Kit: one mesh is a part itself, several are a model
		for _, part in { piece.thing, table.unpack(piece.thing:GetDescendants()) } do
			if part:IsA("BasePart") then
				part.LocalTransparencyModifier = much
			end
		end
		return
	end
	for _, part in piece.order do
		for _, one in part.list or {} do
			one.part.LocalTransparencyModifier = much
		end
	end
end

function Glass.Other(id: string, other: any?)
	local was = Glass.Others[id]
	if was then
		clear(was, 0)
		was.gone = true
	end
	Glass.Others[id] = other
end

function Glass:_see(): { [any]: boolean }
	local yard, seen = self.yard, {}
	local me = yard.me()
	if not me or yard.room.slot or yard.quiet or yard.player.ride then
		return seen -- in a room the walls are its business; who builds or is carried sees all of it
	end
	local _, films = self.ctx.Stage.Camera:Blind()
	if films ~= "Mount" then
		return seen -- a film and a photo show what is there
	end
	local eye = workspace.CurrentCamera.CFrame.Position
	local tall = yard:_tall()
	local head = me + Vector3.new(0, tall * 0.6, 0)
	for slot, piece in yard.pieces do
		local spot = yard.want[slot]
		local thing = spot and not piece.held and Things.get(spot.recipe) :: any
		local at = piece.At.Position
		if thing and thing.height * piece.Scale > tall * LEAST then
			local radius = thing.radius * piece.Scale
			local away = Vector3.new(me.X - at.X, 0, me.Z - at.Z).Magnitude
			if
				away > radius * Rules.RIM and Rules.covers(eye, head, at, radius, thing.height * piece.Scale)
			then
				seen[piece] = true
			end
		end
	end
	if yard.own then
		for _, other in Glass.Others do
			if Rules.covers(eye, head, other.at, other.radius, other.height) then
				seen[other] = true
			end
		end
	end
	return seen
end

function Glass:Step(dt: number)
	self.look -= dt
	if self.look <= 0 then
		self.look = LOOK
		local seen = self:_see()
		for piece in seen do
			self.all[piece] = self.all[piece] or { at = 0 }
		end
		for piece, one in self.all do
			one.on = seen[piece] == true
		end
	end
	local room = self.yard.room
	for piece, one in self.all do
		one.at = math.clamp(one.at + (if one.on then dt else -dt) / Mount.SEE, 0, 1)
		if piece.gone then
			self.all[piece] = nil
		elseif room.slot then -- what stands in its way the room hides, and shows again
			if piece ~= room.piece and not table.find(room.veiled, piece) then
				clear(piece, 0)
			end
			self.all[piece] = nil
		else
			clear(piece, one.at * Mount.GLASS) -- near and far it has other parts
			if one.at == 0 and not one.on then
				self.all[piece] = nil
			end
		end
	end
end

-- It goes back to the Kit whole: the Kit hands the same meshes out again.
function Glass:Let(piece: any)
	if self.all[piece] then
		clear(piece, 0)
		self.all[piece] = nil
	end
end

function Glass:Destroy()
	for piece in self.all do
		if not piece.gone then
			clear(piece, 0)
		end
	end
	self.all = {}
end

return Glass
