-- Abandoned LiMerge Power Building and public crossing over the Works.
local shared = SharedStaticObjectTemplate:new {
    clientTemplateFileName = "object/static/structure/coruscant/shared_works_limerge.iff",
}
ObjectTemplates:addClientTemplate(shared, shared.clientTemplateFileName)
ObjectTemplates:addTemplate(shared:new {}, "object/static/structure/coruscant/works_limerge.iff")
