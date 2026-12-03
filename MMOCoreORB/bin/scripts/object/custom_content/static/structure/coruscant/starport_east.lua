local base = "object/static/structure/coruscant/"
for _, name in ipairs({"pilots_house","chandlery","operations","berth","power_cart","perimeter_link","trade_hall"}) do
    local path = base .. "shared_starport_east_" .. name .. ".iff"
    local shared = SharedStaticObjectTemplate:new {clientTemplateFileName = path}
    ObjectTemplates:addClientTemplate(shared,path)
    ObjectTemplates:addTemplate(shared:new {}, base .. "starport_east_" .. name .. ".iff")
end

local case = SharedTangibleObjectTemplate:new {
    clientTemplateFileName = "object/tangible/loot/misc/shared_crsc_dispatch_case.iff",
}
ObjectTemplates:addClientTemplate(case,case.clientTemplateFileName)
ObjectTemplates:addTemplate(case:new {},"object/tangible/loot/misc/crsc_dispatch_case.iff")
