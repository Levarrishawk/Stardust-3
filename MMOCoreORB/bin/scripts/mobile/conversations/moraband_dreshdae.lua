local t = ConvoTemplate:new {initialScreen="hello", templateType="Lua", luaClassHandler="DreshdaeHandler", screens={}}
-- Each response is cloned for the speaker and the player's current decisions.
for _,id in ipairs({
	"hello","directions","next","countWay","freightWay","steward","bar","port","meetingWay",
	"cup","news","stone","kess","tavi","taviHome","caf","stew","sweet","cake",
	"debt","start","diagnose","isolate","fixed",
	"brief","beds","consent","licence","forms","invent","households","quarry","sent",
	"radio","gear","installed","tape","rhyme","lookout","shortcut","rule","home","walk","depart","ashes",
	"meeting","terms","objections","voices","vote","bore","cistern","signed"
}) do
	t:addScreen(ConvoScreen:new {id=id, customDialogText="Dreshdae", stopConversation="false", options={}})
end
t:addScreen(ConvoScreen:new {id="later", customDialogText="Take your time.", stopConversation="true", options={}})
t:addScreen(ConvoScreen:new {id="watch_survey", customDialogText="I'll put Bex through on the survey channel.", stopConversation="true", options={}})
t:addScreen(ConvoScreen:new {id="carrier_trial", customDialogText="We tried it at the gate.", stopConversation="true", options={}})
t:addScreen(ConvoScreen:new {id="gone", customDialogText="Let's pick that up again when you're ready.", stopConversation="true", options={}})
t:addScreen(ConvoScreen:new {id="trade_papers", customDialogText="I have the freight book here.", stopConversation="true", options={}})
addConversationTemplate("mora_dreshdae",t)
