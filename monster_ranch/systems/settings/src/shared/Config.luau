-- Settings: the fan behind More, and how long a change waits before it is sent.
return {
	WAIT = 0.6, -- seconds after the last change
	AGAIN = 4, -- seconds until a lost message is sent again

	-- In the order of the fan, from the top down. A button is there when the client of its system runs.
	FAN = {
		{ system = "Milestones", icon = "trophy", text = "Medals" },
		{ system = "Postcards", icon = "camera", text = "Photo" },
		{ system = "Wardrobe", icon = "crown", text = "Wardrobe" },
		{ system = "Season", icon = "calendar", text = "Season" },
		{ system = "Shop", icon = "bag", text = "Shop" },
		{ system = "Settings", icon = "gear", text = "Settings" },
	},
}
