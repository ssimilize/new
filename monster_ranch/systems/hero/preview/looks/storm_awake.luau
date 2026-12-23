-- The storm fighter after the white second.
return function(Wear, piece, looks)
	return piece("awakening/starstorm").awake(looks.storm, Wear.Shape.Colour.mix)
end
