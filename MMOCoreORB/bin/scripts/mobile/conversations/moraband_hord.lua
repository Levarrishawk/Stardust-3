local t=ConvoTemplate:new{initialScreen="hello",templateType="Lua",luaClassHandler="MorabandHordHandler",screens={}}
t:addScreen(ConvoScreen:new{id="hello",customDialogText="Mind the upper line.",stopConversation="false",options={}})
local function line(id,text)
	t:addScreen(ConvoScreen:new{id=id,customDialogText=text,stopConversation="true",options={}})
end
line("brek","Keep a hand on the rail. I'll put you through.")
line("watch","Let's have a look down the approach.")
line("courtesy","Put your hand where I can see it.")
line("later","Watch the break in the stair.")
line("gone","Come up to the line where I can hear you.")
addConversationTemplate("mora_hord",t)
