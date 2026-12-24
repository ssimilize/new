-- For specs and scenes: every drawing of the ring is there before anything is shown.
--		Drawings(kit, names, step)       step() = let one frame pass; an error names a drawing that does not come
-- In the game the server bakes them when it starts. Here nobody has: the client makes them in the time a frame leaves over, and
-- in the order things were asked for, so the whole meadow would come first (24 Dec 2026: a strip without a single drawing).
return function(kit: any, names: { string }, step: () -> ())
	kit._line._options.slice = 0.25
	kit:Expect(names, 9999)
	local wanted, first, rest = {}, {}, {}
	for _, name in names do
		wanted[name] = true
	end
	for _, entry in kit._queue do
		table.insert(if wanted[entry.name] then first else rest, entry)
	end
	for _, entry in rest do
		table.insert(first, entry)
	end
	table.clear(kit._queue)
	for i, entry in first do
		kit._queue[i] = entry
	end
	for _ = 1, 600 do
		if kit:Expect(names, 9999) then
			return
		end
		step()
	end
	for _, name in names do
		if not kit:Expect(name, 9999) then
			local entry = kit:_entry(name)
			error(
				string.format(
					"this drawing did not come: %s (failed %s, asked %s, queued %s, before it %d)",
					name,
					tostring(entry.failed),
					tostring(entry.asked),
					tostring(entry.queued),
					#kit._queue
				),
				0
			)
		end
	end
end
