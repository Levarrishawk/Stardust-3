local t=ConvoTemplate:new{initialScreen="hello",templateType="Lua",luaClassHandler="MorabandWasteHandler",screens={}}
t:addScreen(ConvoScreen:new{id="hello",customDialogText="West survey relay.",stopConversation="false",options={}})
local function line(id,text)
	t:addScreen(ConvoScreen:new{id=id,customDialogText=text,stopConversation="true",options={}})
end
line("search","Opening the field channel.")
line("leave","Distance between stations verified. Walking distance pending.")
line("gone","Return to the relay to reconnect.")
addConversationTemplate("mora_waste",t)
