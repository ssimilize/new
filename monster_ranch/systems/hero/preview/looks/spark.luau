-- The bare figure with the short hair.
return function(_, piece)
	return {
		colours = { skin = 0xFFD9BE, hair = 0x5B46B8, tip = 0xFF7FB0 },
		face = { eye = 0xF2673A, eye2 = 0xFFD257, brow = 0x3A2F6B, glow = 0x59F3FF },
		pieces = { piece("hair/spark") },
		body = { suit = 0xF4F0FF },
	}
end
