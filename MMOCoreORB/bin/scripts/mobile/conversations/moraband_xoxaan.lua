local t=ConvoTemplate:new{initialScreen="hello",templateType="Lua",luaClassHandler="MorabandXoXaanHandler",screens={}}
t:addScreen(ConvoScreen:new{id="hello",customDialogText="Temple of XoXaan",stopConversation="false",options={}})
local function line(id,text)
	t:addScreen(ConvoScreen:new{id=id,customDialogText=text,stopConversation="true",options={}})
end
line("seln","Take whichever side of the screen you like.")
line("ves","Here. Watch the little brass feet.")
line("later","I'll be here.")
line("gone","Come closer to the table.")
addConversationTemplate("mora_xoxaan",t)
