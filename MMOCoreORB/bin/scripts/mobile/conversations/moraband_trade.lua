local t=ConvoTemplate:new{initialScreen="hello",templateType="Lua",luaClassHandler="MorabandTradeHandler",screens={}}
t:addScreen(ConvoScreen:new{id="hello",customDialogText="Sorting cloth",stopConversation="false",options={}})
local function line(id,text)
	t:addScreen(ConvoScreen:new{id=id,customDialogText=text,stopConversation="true",options={}})
end
line("counter","I'll put you on the freight circuit.")
line("leave","Mind the lamp.")
line("gone","Come back to the counter.")
addConversationTemplate("mora_trade",t)
