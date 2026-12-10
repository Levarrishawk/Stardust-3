local t = ConvoTemplate:new {initialScreen="public",templateType="Lua",luaClassHandler="RaelPassengerHandler",screens={}}
local function line(id,text,options)
	t:addScreen(ConvoScreen:new {id=id,customDialogText=text,options=options or {},stopConversation=options and "false" or "true"})
end
local later = {"Give me a moment.","later"}
local decks = {{"Let me see what you've written.","decks"},later}
line("public","I'm waiting for somebody. [She goes back to her sums.]")
line("pass","You're supposed to have a pass with a stripe across it. Vey keeps the stubs at the sale in West Departures. He can make you another one.")
line("bird","I've got the one from the gallery. Where's the little one that answers? Bring it in your pack. If it's gone missing, ask Luthen at the gallery.")
line("signed","[Kleya has pinned the carrier's ticket inside her exercise book.] He got you to sign for the family. Does that mean they'll let you take Tessa? It ought to. I wrote it down in case it helps.",decks)
line("refused","I heard you over the loudspeaker. The bit about nobody owing them a signature. [Kleya shuts her exercise book when a porter passes.] I've got the rest of it here.",decks)
line("decks","One trip for Brann's people. One for the miners underneath. There's only one trip in their book. I added the other one in pencil. [She points to a name on its own, below the sum.] And Tessa. She'll be where they make the recordings.",{
	{"Both decks. Find Tessa. Nobody gets left below.","orders"},later})
line("orders","[The gallery bird is already wrapped in her scarf.] I can take care of both of them. I know how to wind them. I won't do it on the way home.",{
	{"[Confirm my orders] Put the answering bird beside its mate. Keep them for Osa.","entrust"},later})
line("entrust","[She leaves a fold of cloth between the two beaks.] Otherwise they start up every time the lift stops. Use the passenger comlink beside me. Everybody has to put their own name on the list.")
line("ready","I've still got them both. Use the passenger comlink here to check your party and board. Come back to the same gate if you have to go out.")
line("assist","You're back. Someone else has the orders this time. Stay with them. They might not know about the second deck.")
line("later","I'll wait here. I'm only halfway down the page.")
addConversationTemplate("crsc_rael_passenger",t)