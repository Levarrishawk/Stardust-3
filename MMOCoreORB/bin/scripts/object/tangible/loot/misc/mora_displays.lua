-- One dedicated, personal display template per keepsake.
for _,id in ipairs({
	"valley",
	"cargo",
	"sky",
	"roost",
	"lesson",
	"village",
	"class",
	"badge_street",
	"cave",
	"circuit",
	"watchers",
	"pin",
	"house",
	"badge_wild",
	"ford",
	"forgery",
	"courtesy",
	"receiving",
	"disposal",
	"expedition",
	"bird",
	"watch",
	"sling",
	"bell",
	"pack",
	"vigil",
	"badge_archives",
	"hord",
	"ground",
	"yield",
	"sadow",
	"empty",
	"ragnos",
	"trays",
	"badge_kings",
	"archive",
	"pall",
	"pall_step",
	"pall_winder",
}) do
	local root="object/tangible/loot/misc/"
	local name="mora_display_"..id..".iff"
	local path=root.."shared_"..name
	local shared=SharedTangibleObjectTemplate:new {clientTemplateFileName=path}
	ObjectTemplates:addClientTemplate(shared,path)
	ObjectTemplates:addTemplate(shared:new {noTrade=1,gameObjectType=8211,clientGameObjectType=8211,
		appearanceFilename="appearance/mesh/mora_display_"..id..".msh"},root..name)
end
