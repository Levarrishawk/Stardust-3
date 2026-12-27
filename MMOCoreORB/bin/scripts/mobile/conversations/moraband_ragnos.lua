local t=ConvoTemplate:new{initialScreen="hello",templateType="Lua",luaClassHandler="MorabandRagnosHandler",screens={}}
t:addScreen(ConvoScreen:new{id="hello",customDialogText="Mind the step.",stopConversation="false",options={}})
local function line(id,text)
	t:addScreen(ConvoScreen:new{id=id,customDialogText=text,stopConversation="true",options={}})
end
line("tallis","Here. I'll take the other voices.")
line("later","The field copy is yours.")
line("leave","Mind the first stair on your way in.")
line("gone","Come back to the desk when you're ready.")
addConversationTemplate("mora_ragnos",t)
