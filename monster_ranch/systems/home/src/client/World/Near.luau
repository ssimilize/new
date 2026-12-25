--[[
	Near: what a house shows only to close eyes: tiles, bricks, the open door. The land has a second skin for some of its things, which
	lies on the first at the same place and scale (`toon/cottage_near`). Here the same skin on the same thing at a home, on the closest few.
	It becomes part of the piece's own list, so it hops, squashes, grows and is veiled with it. An Extra of every yard.

		Near.SKINS = { [recipe] = its second skin }      Near.new(ctx, yard)      near.all[slot] = { piece, thing, list }
]]

local Near = {}
Near.__index = Near

Near.SKINS = {
	["toon/cottage"] = "toon/cottage_near",
}

local LOOK = 0.5
local FROM, TILL = 110, 125 -- studs to its wall, so it does not flicker on the border
local MOST = 3 -- 5,900 triangles each
local LEAST = 0.15 -- of its own size: on a toy nobody sees a tile

function Near.new(ctx: any, yard: any): any
	return setmetatable({ ctx = ctx, yard = yard, all = {}, look = 0 }, Near)
end

-- Its parts into the list of the piece, as if they had been made with it.
local function sew(one: any)
	local part = one.piece.order[1]
	if part.list == one.list and one.sewn then
		return
	end
	one.list, one.sewn = part.list, true
	local pivot = one.thing:GetPivot():Inverse()
	local all = one.thing:GetDescendants()
	if one.thing:IsA("BasePart") then
		table.insert(all, one.thing)
	end
	for _, mesh in all do
		if mesh:IsA("BasePart") then
			local offset = pivot * mesh.CFrame
			table.insert(part.list, {
				part = mesh,
				near = one,
				offset = offset,
				size = mesh.Size,
				straight = offset.RightVector.X > 0.999 and offset.UpVector.Y > 0.999,
			})
		end
	end
	part.stretch, part.grown, part.moved = nil, nil, true
end

local function unpick(one: any)
	local list = one.piece.order[1].list
	for index = #list, 1, -1 do
		if list[index].near == one then
			local mesh = list[index].part -- back to the Kit as it came: a room may have hidden it, and the next one gets the same mesh
			mesh.LocalTransparencyModifier, mesh.CastShadow = 0, false
			table.remove(list, index)
		end
	end
	one.sewn = false
end

function Near:_put(slot: string, piece: any, skin: string)
	local part = piece.order[1]
	local one: any = { piece = piece }
	one.thing = self.ctx.World.Kit:Put(skin, piece:Out(piece.At * part.rest), {
		parent = self.yard.folder,
		scale = part.scale * part.made,
		shadow = false,
	})
	one.unwatch = self.ctx.World.Kit:Watch(one.thing, function(gone)
		unpick(one)
		if not gone then
			sew(one) -- the mesh is there now
		end
	end)
	self.all[slot] = one
	sew(one)
end

function Near:_drop(slot: string)
	local one = self.all[slot]
	self.all[slot] = nil
	unpick(one)
	one.unwatch()
	self.ctx.World.Kit:Drop(one.thing)
end

function Near:Step(dt: number)
	for slot, one in self.all do
		if one.piece.gone or self.yard.open == slot then
			self:_drop(slot) -- into the bag, or the roof is off: at once
			break
		end
	end
	self.look -= dt
	if self.look > 0 then
		return
	end
	self.look = LOOK
	local yard, Kit = self.yard, self.ctx.World.Kit
	local eye = if workspace.CurrentCamera then workspace.CurrentCamera.CFrame.Position else yard.at
	local close = {}
	if eye then
		for slot, piece in yard.pieces do
			local skin = Near.SKINS[piece.Id]
			local grows = piece.growing and not self.all[slot] -- the second skin comes when it has its size
			if
				skin
				and not grows
				and not piece.gone
				and piece.Scale > LEAST
				and yard.open ~= slot
				and Kit:Has(skin)
			then
				local far = (piece.At.Position - eye).Magnitude - piece.Size * piece.Scale
				if far < (if self.all[slot] then TILL else FROM) then
					table.insert(close, { slot = slot, piece = piece, skin = skin, far = far })
				end
			end
		end
	end
	table.sort(close, function(a, b)
		return a.far < b.far
	end)
	local keep = {}
	for index = 1, math.min(MOST, #close) do
		keep[close[index].slot] = close[index]
	end
	for slot, one in table.clone(self.all) do
		if not keep[slot] or keep[slot].piece ~= one.piece then
			self:_drop(slot)
		end
	end
	for slot, row in keep do
		local one = self.all[slot]
		if not one then
			self:_put(slot, row.piece, row.skin)
		else
			sew(one) -- its own mesh has come meanwhile, and with it a new list
		end
	end
end

function Near:Destroy()
	for slot in table.clone(self.all) do
		self:_drop(slot)
	end
end

return Near
