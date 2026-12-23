--!strict
--[[
	Painted(w): hats, masks, ears and horns are not painted by the kit (Wear.SHEETS knows only clothes, hair and wings): their
	patterns would be cut into the triangles. Called first in `make`, everything after it goes into the picture of the clothes.
	Not needed any more once the kit has rows for these slots.

	From afar it also keeps small parts whole. Every builder here makes them coarse for that already; thinned by the kit once
	more, to three tenths, a rim, a ring or a blade tears open. Whoever wants it thinned says `thin = 1`.
]]

local FEW = 260 -- triangles: a part with no more than these stays as it was built

return function(w: any)
	if w.sheet == nil then
		w.sheet = "cloth"
		w.Cut = w.Cut.record or w.Cut
	end
	if not w.far then
		return
	end
	local put, mine = w.Put, w.piece
	w.Put = function(me: any, shape: any, options: any): any
		if me.piece == mine and options.thin ~= 1 and #shape.f // 3 <= FEW then
			options = table.clone(options)
			options.thin = false
		end
		return put(me, shape, options)
	end
end
