-- The client already knows this datadisk. Only the private invoice copy is bound.
local invoice = object_tangible_mission_shared_mission_datadisk:new {
	noTrade = 1
}
ObjectTemplates:addTemplate(invoice,"object/tangible/mission/crsc_rael_invoice.iff")