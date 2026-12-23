-- Milestones: where the shelf stands, and the switch of the Roblox badges.
return {
	-- Across the front corner of the plot, behind the jar: it looks at the whole ranch and stands in nobody's way.
	WALL = Vector3.new(51.5, 0, -49.5),
	TURN = -45,
	SCALE = 1.2, -- all but the post, which measures
	NEAR = 95, -- studs: the shelf of a neighbour is built when somebody is so near

	SETTLE = 1.6, -- seconds at home before a new medal is shown
	SHOW = 3, -- so many are named one by one; more than that are counted

	-- Roblox badges need the published game: put the id of the badge here (medal "kg3" = the third step of kg), then turn the switch.
	BADGES_ON = false,
	BADGES = {} :: { [string]: number },
}
