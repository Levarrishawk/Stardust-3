local t=ConvoTemplate:new{initialScreen="hello",templateType="Lua",luaClassHandler="MorabandPallHandler",screens={}}
t:addScreen(ConvoScreen:new{id="hello",customDialogText="The survey is open.",stopConversation="false",options={}})
local function line(id,text)
	t:addScreen(ConvoScreen:new{id=id,customDialogText=text,stopConversation="true",options={}})
end
line("dessa","Watch the third step when I tip the model.")
line("pat","Link established. Please return my cable in one piece.")
line("leave","The copy will keep.")
line("gone","Come back to the desk when you're ready.")
addConversationTemplate("mora_pall",t)
