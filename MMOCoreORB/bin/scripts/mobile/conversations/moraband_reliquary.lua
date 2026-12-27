local t=ConvoTemplate:new{initialScreen="hello",templateType="Lua",luaClassHandler="MorabandReliquaryHandler",screens={}}
t:addScreen(ConvoScreen:new{id="hello",customDialogText="Sith Reliquary",stopConversation="false",options={}})
local function line(id,text)
	t:addScreen(ConvoScreen:new{id=id,customDialogText=text,stopConversation="true",options={}})
end
line("sera","Take the end of the desk. I'll find the picture.")
line("tavi","Mind the cord. I've just got it straight.")
line("p4","One visitor. Unpacked.")
line("later","Safe journey.")
line("gone","Come a little closer.")
addConversationTemplate("mora_reliquary",t)
