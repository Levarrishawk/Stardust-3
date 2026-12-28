local t=ConvoTemplate:new{initialScreen="hello",templateType="Lua",luaClassHandler="MorabandBaneHandler",screens={}}
t:addScreen(ConvoScreen:new{id="hello",customDialogText="The survey is open.",stopConversation="false",options={}})
local function line(id,text)
	t:addScreen(ConvoScreen:new{id=id,customDialogText=text,stopConversation="true",options={}})
end
line("orla","The comparison lamp is warm. Sit down wherever you can.")
line("pecks","One reader connected.")
line("leave","The copy will keep.")
line("gone","Come back to the desk when you're ready.")
addConversationTemplate("mora_bane",t)
