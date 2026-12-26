local t=ConvoTemplate:new {
	initialScreen="field", templateType="Lua", luaClassHandler="MorabandCaveHandler", screens={}
}
t:addScreen(ConvoScreen:new {
	id="field", customDialogText="[The survey wire ticks against the leg of the table.]",
	stopConversation="true", options={}
})
addConversationTemplate("mora_cave_crew", t)
