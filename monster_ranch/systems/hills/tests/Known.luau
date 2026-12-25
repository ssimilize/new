-- Whoever is new gets a Hill of her own in her first evening, and the story books the time for it (story/server, `gong`). These have had theirs.
return function(h, p)
	local save = h:Section(p, "Story")
	save.seen.hill, save.under = true, true
	h:System("Hills"):Claim(h.kernel.Clock.Unix(), 0, "first")
end
