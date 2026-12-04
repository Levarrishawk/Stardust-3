-- Separate exteriors so each Works lot can receive its own interior later.
local directory = "object/static/structure/coruscant/"
local buildings = {
    "works_smelter",
    "works_feed_hoppers",
    "works_shift_dispatch",
    "works_workers_mess",
}
for _, name in ipairs(buildings) do
    local shared = SharedStaticObjectTemplate:new {
        clientTemplateFileName = directory .. "shared_" .. name .. ".iff"
    }
    ObjectTemplates:addClientTemplate(shared, shared.clientTemplateFileName)
    ObjectTemplates:addTemplate(shared:new {}, directory .. name .. ".iff")
end
