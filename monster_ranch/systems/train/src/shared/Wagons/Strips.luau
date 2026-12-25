--!strict
--[[
	Strips: a floor (or a ceiling) in pieces, each of which bears only one size. Whoever is on one in another size has to begin that piece again;
	who has crossed all of them in the right size opens the door. The rule of `sleep` and of `upside`.

		body.was = the size she had half a second ago, if it was another: that one is right too
		state = { strips = { { from, to, size } }, past = { [who] = so many crossed }, off = { [who] = true: back to the beginning of the piece first }, slips, last = { who, strip, at } | false, open }
		Strips.step(state, bodies, now) -> { { what = "slip", who, strip, back = ahead } }
]]

local Strips = {}

function Strips.new(rows: { { from: number, to: number, size: number } }): any
	return { strips = rows, past = {}, off = {}, slips = 0, last = false, open = false }
end

function Strips.step(state: any, bodies: { any }, now: number): { any }
	local facts = {}
	if state.open then
		return facts
	end
	for _, body in bodies do
		if not body.pal then
			local past = state.past[body.id] or 0
			local turned = state.off[body.id]
			if turned and body.z <= state.strips[past + 1].from then
				state.off[body.id], turned = nil, nil
			end
			for n, strip in state.strips do
				if not turned and body.z > strip.from and n > past then
					if n > past + 1 or body.size ~= strip.size and body.was ~= strip.size then
						-- the wrong foot, or one that has not crossed what lies before
						local first = state.strips[past + 1]
						state.slips += 1
						state.off[body.id] = true
						state.last = { who = body.id, strip = past + 1, at = now }
						table.insert(
							facts,
							{ what = "slip", who = body.id, strip = past + 1, back = first.from - 2.2 }
						)
						break
					elseif body.z >= strip.to then
						past = n
						state.past[body.id] = n
						table.insert(facts, { what = "past", who = body.id, strip = n })
					else
						break
					end
				end
			end
			if past >= #state.strips then
				state.open = true
				table.insert(facts, { what = "open" })
				return facts
			end
		end
	end
	return facts
end

function Strips.hint(state: any, body: any): any
	local past = state.past[body.id] or 0
	local strip = state.strips[past + 1]
	if not strip then
		return nil
	end
	return { x = 0, z = if body.size == strip.size then strip.to + 0.6 else strip.from - 2, size = strip.size }
end

return Strips
