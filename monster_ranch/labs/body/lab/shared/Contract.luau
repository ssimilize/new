-- Lab of lane body: the driver asks to stand somewhere.
return function(T, _Content)
	return {
		Actions = {
			Go = {
				args = T.struct({
					x = T.number(-3000, 3000),
					z = T.number(-3000, 3000),
					r = T.number(-10, 10),
				}),
				rate = 5,
			},
		},
	}
end
