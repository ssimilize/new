-- Minute one as somebody has it who tries the ladder: a horse, a hill, a kitten, a house, a hill again; then the film goes on by
-- itself. Film from the first second, the cover belongs to it. One client.
return {
	film = true,
	seconds = 95,
	client = function(stage)
		for _, row in { { 3, 1 }, { 3, 3 }, { 3, 0 }, { 3, 2 }, { 2, 3 } } do
			task.wait(row[1])
			stage.call("system", { system = "Big", method = "Tap", args = { row[2] } })
		end
		local was
		while true do
			task.wait(0.1)
			local phase = stage.call("system", { system = "Story", method = "Film" })
			local name = phase and phase[1]
			if name ~= was then
				stage.note(name or "over", string.format("%.1f s", time()))
				was = name
			end
			if not name then
				break
			end
		end
	end,
}
