--[[
	Wet: around what of a place the morning's dew lies (system dew) as long as I have not done one of its kind today.

		Wet.hang(shelf, place, view, state) -> stop | nil
]]
local SIGN: { [string]: (any) -> any } = {
	bridge = function(view)
		return view.things[1]
	end,
	lookout = function(view)
		return view.things[1]
	end,
	plug = function(view)
		return view.it.vent
	end,
	cork = function(view)
		return view.hill
	end,
	copy = function(view)
		return view.stage
	end,
	hat = function(view)
		return view.hill
	end,
	hole = function(view)
		return view.hill
	end,
	keyhole = function(view)
		return view.den
	end,
	pond = function(view)
		return view.old
	end,
	race = function(view)
		return view.snail
	end,
	scales = function(view)
		return view.stone
	end,
	seek = function(view)
		return view.stump
	end,
	sumo = function(view)
		return view.pan
	end,
	bell = function(view)
		return view.gate
	end,
	pudding = function(view)
		return view.bowl
	end,
	herd = function(view)
		return view.pen
	end,
	flower = function(view)
		return view.calyx
	end,
	picnic = function(view)
		return view.cloth
	end,
	rope = function(view)
		return view.cart
	end,
	boats = function(view)
		return view.stone
	end,
	bedtime = function(view)
		return view.bed
	end,
}

local Wet = {}

function Wet.hang(shelf: any, place: any, view: any, state: any): (() -> ())?
	local Dew = shelf.ctx:Get("Dew")
	if not Dew then
		return nil
	end
	local sign = SIGN[place.kind]
	return Dew:Drops(function()
		return sign and sign(view) or Vector3.new(state.x, shelf.Ground(state.x, state.z), state.z)
	end, place.kind)
end

return Wet
