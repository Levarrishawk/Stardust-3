local t=ConvoTemplate:new{initialScreen="hello",templateType="Lua",luaClassHandler="MorabandSadowHandler",screens={}}
t:addScreen(ConvoScreen:new{id="hello",customDialogText="Mind the survey plates.",stopConversation="false",options={}})
local function line(id,text)
	t:addScreen(ConvoScreen:new{id=id,customDialogText=text,stopConversation="true",options={}})
end
line("vessa","The desk's yours. I'll keep the light steady.")
line("pip","Your copies are ready.")
line("later","Mind the edge of the walk between the pools.")
line("gone","Come closer to the field set.")
addConversationTemplate("mora_sadow",t)
