local t=ConvoTemplate:new{initialScreen="hello",templateType="Lua",luaClassHandler="MorabandRestrictedHandler",screens={}}
t:addScreen(ConvoScreen:new{id="hello",customDialogText="Mind the loading line.",stopConversation="false",options={}})
local function line(id,text)
	t:addScreen(ConvoScreen:new{id=id,customDialogText=text,stopConversation="true",options={}})
end
line("desk","I'll put you through.")
line("routes","CT-212 handles visitors at the Outpost, -1715, -656. The Repository takes deliveries through the north door at -1753, -681.")
line("shift","Two cuts and one lift. If you come down to watch, stay this side of the board. I count heads before I move anything.")
line("load","An empty cradle rattles. A full one sings. When the back end goes quiet I stop and count everything again.")
line("brake","See the square on the flag? It's cut out so you can see it against the sky, even with the red dust on it.")
line("leave","Clear skies.")
line("gone","Come back to the loading line.")
addConversationTemplate("mora_restricted",t)
