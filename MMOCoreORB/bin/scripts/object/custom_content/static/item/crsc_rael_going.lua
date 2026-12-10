-- The answering bird here is a temporary display prop. The owner's item stays in inventory.
local function part(name)
	local client = "object/static/item/shared_crsc_rael_going_"..name..".iff"
	local shared = SharedStaticObjectTemplate:new {clientTemplateFileName=client}
	ObjectTemplates:addClientTemplate(shared,client)
	ObjectTemplates:addTemplate(shared:new {}, "object/static/item/crsc_rael_going_"..name..".iff")
end
part("body")
part("head")
part("cup")
part("answer")