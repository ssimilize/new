# Shipyard commands for this design. Read them, then run the ones you want, from the game folder.
# New game:  yard new monster_ranch --name "Monster Ranch" --engine summit

yard scope add "Pets and their bowls: The player pours stars into pets and watches kilograms turn into a bigger body, a new form" --moscow must --points 8 --system pets
yard scope add "The Seesaw: The player sends pets up the ramp and taps on every landing; the lighter end flies as many" --moscow must --points 8 --system seesaw
yard scope add "The Flight: The player steers one thumb through rings and stars on the way up and brings an egg home o" --moscow must --points 13 --system flight
yard scope add "Eggs and hatching: Every flight brings one egg home from a nest the player chose, with its odds written on th" --moscow must --points 5 --system eggs
yard scope add "Nine worlds and the Deep Sky: The player climbs through a stack of worlds in nine art styles, and above the Moon through" --moscow must --points 13 --system worlds
yard scope add "The Ranch: The player comes home to a field of giants who have gathered stars, made wishes and grown " --moscow must --points 8 --system ranch
yard scope add "Star Birth: The player launches a giant off the light end into the night sky; she becomes a constellat" --moscow must --points 5 --system starbirth
yard scope add "Together: The player throws friends into the sky, piles giants onto the plaza seesaw and races the s" --moscow should --points 13 --system together

yard system new eggs --purpose "Every flight brings one egg home from a nest the player chose, with its odds written on the shell and improved by the way down."
yard system new pets --purpose "The player pours stars into pets and watches kilograms turn into a bigger body, a new form and a stronger trick."
yard system new flight --purpose "The player steers one thumb through rings and stars on the way up and brings an egg home on the way down."
yard system new seesaw --purpose "The player sends pets up the ramp and taps on every landing; the lighter end flies as many times 50 metres as the jumpers outweigh it."
yard system new worlds --purpose "The player climbs through a stack of worlds in nine art styles, and above the Moon through zones that each bend one rule."
yard system new ranch --purpose "The player comes home to a field of giants who have gathered stars, made wishes and grown into the skyline."
yard system new starbirth --purpose "The player launches a giant off the light end into the night sky; she becomes a constellation and comes back as a newborn who eats four times as well."
