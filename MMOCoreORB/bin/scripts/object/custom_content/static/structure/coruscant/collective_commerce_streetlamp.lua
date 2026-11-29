for _, size in ipairs({ "large", "small" }) do
    local prefix = "object/static/structure/coruscant/"
    local name = "collective_commerce_streetlamp_" .. size .. ".iff"
    local client = prefix .. "shared_" .. name
    local shared = SharedStaticObjectTemplate:new { clientTemplateFileName = client }
    ObjectTemplates:addClientTemplate(shared, client)
    ObjectTemplates:addTemplate(shared:new {}, prefix .. name)
end
