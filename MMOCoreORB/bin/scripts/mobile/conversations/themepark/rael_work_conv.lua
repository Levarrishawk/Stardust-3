local t=ConvoTemplate:new {initialScreen="public",templateType="Lua",luaClassHandler="RaelWorkHandler",screens={}}
local function line(id,text,options)
	t:addScreen(ConvoScreen:new {id=id,customDialogText=text,options=options or {},stopConversation=options and "false" or "true"})
end
line("public","Excuse me. I'm waiting for someone.")
line("contact","Sit down, there's still some caf left. I've got the book under the table.",{{"Let's look at the book.","open"},{"Another time.","later"}})
line("work","[You recognize the name on the slip.]",{{"I'm here about the job.","open"},{"Give me a moment.","later"}})
line("open","[You move a little closer to hear.]")
line("later","Of course.")
addConversationTemplate("crsc_rael_work",t)
