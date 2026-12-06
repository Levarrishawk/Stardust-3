-- Exterior structures on the northeast Works mesa.
local directory = "object/static/structure/coruscant/"
local buildings = {
    "works_breaker_market",
    "works_breaker_wreck",
    "works_breaker_sorter",
    "works_breaker_offices",
    "works_breaker_sheds",
    "works_breaker_track",
    "works_breaker_assembly",
    "works_breaker_walk",
    "works_breaker_alleys",
    "works_breaker_line",
    "works_breaker_utilities",
    "works_breaker_annex",
    "works_breaker_power",
}
for _, name in ipairs(buildings) do
    local shared = SharedStaticObjectTemplate:new {
        clientTemplateFileName = directory .. "shared_" .. name .. ".iff"
    }
    ObjectTemplates:addClientTemplate(shared, shared.clientTemplateFileName)
    ObjectTemplates:addTemplate(shared:new {}, directory .. name .. ".iff")
end
