--[[
	Face: the face of whoever left the footprints: always flat, always light, and it looks back. In the lake it lies on the water, elsewhere
	it stands in front of the sky (Giant) or in a puddle.

		local face = Face.new(ctx, parent, tint?)
		face:At(neck, scale, how?)      neck = a CFrame, its top towards +z, seen from +y (Giant.upright, Giant.lying); 1 = 76 across
		                                how { open = 0..1, x, y = -1..1 where it looks: right, up; tall = longer along its height;
		                                glad = two arcs instead of open eyes }; nil: glad
		face:Veil(0..1)                 how much one sees through it
		face:Destroy()
]]

local Thing = require(script.Parent.Minute.Thing)

local V = Vector3.new
local EYES = 24 -- studs over the neck, where scale is 1
local SHUT = 0.07 -- what is left of an eye that is shut: a line
local GOES = 2.2 -- studs an eye moves to one side

local Face = {}
Face.__index = Face

function Face.new(ctx: any, parent: Instance, tint: Color3?): any
	local Kit = ctx.World.Kit
	return setmetatable({
		head = Thing.new(Kit, "toon/print_head", parent, { colour = tint }),
		look = Thing.new(Kit, "toon/print_look", parent),
		glad = Thing.new(Kit, "toon/print_glad", parent),
	}, Face)
end

function Face:At(neck: CFrame, scale: number, how: any?)
	local tall = how and how.tall or 1
	self.head:At(neck, scale, V(1, 1, tall))
	local glad = not how or how.glad == true
	self.look:Show(not glad)
	self.glad:Show(glad)
	if how and not glad then
		-- The pieces are drawn from below: what is right for the eye is -x here.
		local at = V(-(how.x or 0) * GOES, 0, EYES * tall + (how.y or 0) * GOES) * scale
		self.look:At(neck * CFrame.new(at), scale, V(1, 1, tall * (SHUT + (1 - SHUT) * (how.open or 1))))
	else
		self.glad:At(neck * CFrame.new(0, 0, EYES * tall * scale), scale)
	end
end

function Face:Veil(share: number)
	self.head:Veil(share)
	-- The eyes are the last that one sees of it.
	self.look:Veil(share * share)
	self.glad:Veil(share * share)
end

function Face:Destroy()
	self.head:Destroy()
	self.look:Destroy()
	self.glad:Destroy()
end

return Face
