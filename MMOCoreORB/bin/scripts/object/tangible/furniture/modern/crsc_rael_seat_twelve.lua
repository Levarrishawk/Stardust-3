-- A mover's bonded consignment. Reuse the hotel chair without altering crafted chairs.
local chair = object_tangible_furniture_modern_shared_chair_modern_style_01:new {
	noTrade = 1
}
ObjectTemplates:addTemplate(chair,"object/tangible/furniture/modern/crsc_rael_seat_twelve.iff")
