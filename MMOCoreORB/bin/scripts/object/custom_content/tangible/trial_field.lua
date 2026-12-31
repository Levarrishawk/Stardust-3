-- Transient, non-targetable emitter. Movement authority lives in the court.
local shared = object_tangible_furniture_all_shared_frn_all_table_s02:new {
	clientTemplateFileName = "object/tangible/chandrila/shared_trial_field.iff",
	appearanceFilename = "appearance/mesh/chand_trial_field.msh",
	targetable = 0, snapToTerrain = 0
}
ObjectTemplates:addClientTemplate(shared, shared.clientTemplateFileName)
ObjectTemplates:addTemplate(shared:new {}, "object/tangible/chandrila/trial_field.iff")
