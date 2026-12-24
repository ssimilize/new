-- One monster and one hero through every size in front of the camera: same meshes, does the picture hold, what does a change cost.
local HEIGHTS = { 2, 6, 26, 96, 150 }

return {
	seconds = 40,
	client = function(stage)
		if stage.index ~= 1 then
			return
		end
		local before = stage.call("bodies")
		stage.note("bodies before", string.format("%d, %.0f MB", before.bodies, before.mb))
		for i, studs in HEIGHTS do
			local went = os.clock()
			local mine = stage.call("system", { system = "Mount", method = "Lead" })
			local size = math.min(3, i - 1)
			if mine and mine[1] then
				local answer =
					stage.call("request", { action = "Big.Size", payload = { key = mine[1], size = size } })
				stage.note(
					string.format("size %d (%d studs)", size, studs),
					string.format(
						"%s after %.0f ms",
						tostring(answer and answer[1]),
						(os.clock() - went) * 1000
					)
				)
			end
			workspace:SetAttribute("PlayStep", i) -- take the picture now
			task.wait(6)
		end
		local after = stage.call("bodies")
		stage.note("bodies after", string.format("%d, %.0f MB", after.bodies, after.mb))
	end,
}
