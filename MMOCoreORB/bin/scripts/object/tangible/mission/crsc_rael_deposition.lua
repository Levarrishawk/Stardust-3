-- The client already knows this datadisk. Only the private deposition copy is bound.
local form = object_tangible_mission_shared_mission_datadisk:new {
	noTrade = 1
}
ObjectTemplates:addTemplate(form,"object/tangible/mission/crsc_rael_deposition.iff")