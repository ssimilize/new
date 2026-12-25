-- Umble, the one underneath: sea green fur, a cream belly, golden freckles, and a meadow on his back that hangs down over his sides like a
-- blanket. All homes have the same one; his patches and what stands on him make him one's own. Pieces are moved by client/Giant.
-- The frame is that of the ranch: its ground is y = 0, his head is where the gate is (+z). 1 = 1 stud.
local Replicated = game:GetService("ReplicatedStorage")
local Skin = require(Replicated.Systems.Hills.Skin)
local Head = require(script.Parent.Head)
local Beast = require(script.Parent.Beast)

type Any = any

local WHITE, GOLD = 0xFFFFFF, 0xFFD45A
local toon = Skin.toon

local kit: { [string]: Any } = {
	-- One for each land he has slept in, tinted: sewn on with big stitches. Front +z, 13 wide.
	["toon/umble_patch"] = function(make: Any)
		local Shape = make.Shape
		local patch = Shape.box(Vector3.new(13, 13, 1.6), { round = 0.6, steps = 1, cells = 2, bulge = 0.5 })
			:Paint(WHITE)
		local thread = Shape.new()
		for side = 0, 3 do
			for k = -2, 2 do
				local stitch = Shape.box(Vector3.new(0.7, 3, 0.7)):Paint(0xFFF6E0)
				stitch:Move(k * 2.5, 6.1, 1)
				thread:Add(stitch:Turn(0, 0, side * 90))
			end
		end
		return toon(make, patch, 13, 0.32, thread)
	end,
	-- What one hops on so that he knows where to go: a cushion, tinted. The ground at the origin, 9 wide.
	["toon/umble_pad"] = function(make: Any)
		local Shape = make.Shape
		local pad = Shape.ball(Vector3.new(9, 2.6, 9), 4, 3.4):Paint(WHITE):Move(0, 1, 0)
		pad:Split(function(x, y, z)
			return 0.32 - math.abs(math.max(math.abs(x), math.abs(z)) - 3.3) + math.min(y - 1.2, 0)
		end, 0xFFF6E0)
		for _, x in { -1, 1 } do
			for _, z in { -1, 1 } do
				pad:Add(Shape.ball(1.5, 1):Paint(GOLD), x * 4.1, 1.2, z * 4.1)
			end
		end
		return toon(make, pad, 9, 0.22)
	end,
}

for _, more in { Head.kit, Beast.kit } do
	for name, recipe in more do
		kit[name] = recipe
	end
end

return kit
