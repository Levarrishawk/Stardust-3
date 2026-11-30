local base = "object/static/structure/coruscant/"
local props = {
	"compnor_inlay",
	"compnor_strip",
	"compnor_bay_corner",
	"compnor_standard",
	"compnor_pavilion",
	"compnor_reports",
	"compnor_recruitment",
	"compnor_poster",
	"compnor_staff_sedan",
	"compnor_transfer_stand",
	"compnor_palpatine",
}

for _, name in ipairs(props) do
    local shared = SharedStaticObjectTemplate:new {clientTemplateFileName = base .. "shared_" .. name .. ".iff"}
    ObjectTemplates:addClientTemplate(shared, shared.clientTemplateFileName)
    ObjectTemplates:addTemplate(shared:new {}, base .. name .. ".iff")
end
