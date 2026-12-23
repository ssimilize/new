--!strict
--[[
	Painted(w): hats, masks, ears and horns are not painted by the kit (Wear.SHEETS knows only clothes, hair and wings): their
	patterns would be cut into the triangles. Called first in `make`, everything after it goes into the picture of the clothes.
	Not needed any more once the kit has rows for these slots.
]]
return function(w: any)
	if w.sheet == nil then
		w.sheet = "cloth"
		w.Cut = w.Cut.record or w.Cut
	end
end
