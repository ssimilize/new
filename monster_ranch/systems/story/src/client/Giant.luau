--[[
	Giant: somebody enormous, as one sees them in every footprint: a flat pale figure, never a body. In the lake it lies on the water,
	everywhere else it stands up in front of the sky and looks at you.

		local giant = Giant.new(ctx, parent, tint?)       tint = somebody else of its kind
		giant:Stand(feet, toward, scale, veil, pose?)      1 = 166 tall; toward = a point it faces; veil 0..1 = how much one sees through;
		                                                   pose { lean, nod, turn, bow, squash } in degrees, squash 1 = as it is;
		                                                   eyes = what Face:At calls how, nil: glad
		Giant.upright(feet, toward) -> CFrame              for whatever is drawn lying (top +z, face +y) and shall stand and face that
		Giant.lying(neck, way) -> CFrame                   the same lying on water, its top the way it points
		giant:Heart() -> Vector3                           where its lights come from
		giant:Away()                                       gone, until the next Stand
]]

local Face = require(script.Parent.Face)
local Thing = require(script.Parent.Minute.Thing)

local V = Vector3.new
local UP = V(0, 1, 0)
local NECK, HEART = 92, 60 -- studs over the feet

local Giant = {}
Giant.__index = Giant
Giant.FRIEND = Color3.fromRGB(255, 196, 214) -- the tint of whoever is with it

function Giant.new(ctx: any, parent: Instance, tint: Color3?): any
	return setmetatable({ ctx = ctx, parent = parent, tint = tint, at = nil, scale = 1 }, Giant)
end

function Giant.upright(feet: Vector3, toward: Vector3): CFrame
	local way = V(toward.X - feet.X, 0, toward.Z - feet.Z)
	way = if way.Magnitude > 0.1 then way.Unit else V(0, 0, 1)
	return CFrame.fromMatrix(feet, way:Cross(UP), way, UP)
end

function Giant.lying(neck: Vector3, way: Vector3): CFrame
	return CFrame.fromMatrix(neck, UP:Cross(way), UP, way)
end

function Giant:Stand(feet: Vector3, toward: Vector3, scale: number, veil: number, pose: any?)
	local p = pose or {}
	if not self.body then
		local options = { colour = self.tint }
		self.body = Thing.new(self.ctx.World.Kit, "toon/print_body", self.parent, options)
		self.head = Face.new(self.ctx, self.parent, self.tint)
	end
	-- The pieces are drawn lying: their top is +z, their face +y.
	local upright = Giant.upright(feet, toward)
	local stands = CFrame.new(feet)
		* CFrame.fromAxisAngle(upright.UpVector, math.rad(p.lean or 0))
		* CFrame.Angles(0, math.rad(p.turn or 0), 0)
		* upright.Rotation
		* CFrame.Angles(-math.rad(p.bow or 0), 0, 0)
	local tall = p.squash or 1
	self.at, self.scale, self.tall = stands, scale, tall
	self.body:At(stands, scale, V(1 / math.sqrt(tall), 1, tall))
	self.head:At(
		stands * CFrame.new(0, 0.8 * scale, NECK * scale * tall) * CFrame.Angles(0, math.rad(p.nod or 0), 0),
		scale,
		p.eyes
	)
	self.body:Veil(veil)
	self.head:Veil(veil * 0.9)
end

function Giant:Heart(): Vector3
	return if self.at
		then (self.at * CFrame.new(0, 2, HEART * self.scale * self.tall)).Position
		else V(0, 0, 0)
end

function Giant:Away()
	if self.body then
		self.body:Destroy()
		self.head:Destroy()
		self.body, self.head = nil, nil
	end
end

return Giant
