-- Add the returns inquiry only to Neral's copy of the standard mission dialogue.
local function addReturns(t)
	local function line(id,text,options)
		t:addScreen(ConvoScreen:new {id=id,customDialogText=text,options=options or {},stopConversation=options and "false" or "true"})
	end
	local leave = {"Give me a moment.", "returns_later"}
	line("returns_later","I'll be here.")
	line("returns_rubbing","[Commander Neral holds the rubbing up to the map light.] Seven four. I know that one. You're looking at it.", {
		{"I'm looking at a map table.", "returns_shelf"}, leave})
	line("returns_shelf","Underneath it. The shelf with the spare cells on it. I cut that crate up myself. A month later I signed for it again. Same number. Same dent where I dropped it.", {
		{"Does the name Tessa Kord mean anything to you?", "returns_kord"},
		{"What did you keep?", "returns_stores"}, leave})
	line("returns_kord","Never met her. I'd remember another Tessa. People around here have trouble enough with one.", {
		{"What did you keep?", "returns_stores"}, leave})
	line("returns_stores","Three bottom panels. Down in hangar stores on the long workbench. Start at the hinge. If the grain runs true across the cuts we can read the whole stamp.")
	line("returns_hint","Ground floor. Find the long bench in hangar stores near the freight cases. Start at the hinge and follow the grain to the latch.")
	line("returns_report","[Neral clears a space on the map.] What have you got for me?", {
		{"The Orison. A passenger carrier supplied the floors.", "returns_owner"}, leave})
	line("returns_owner","A passenger carrier buys up worn-out freight cases? We were getting our own empties back. Who paid to have them sent all the way out here?", {
		{"Read the two names. The shipper stayed the same. The family changed.", "returns_inbound"}, leave})
	line("returns_inbound","[She turns the slip over and writes down both names.] My crew has another return coming in. I'll have them leave the seals alone. I want you there when we open it.")
	line("receipt_neral","[Neral holds out a hand for the receipt.] Who do I mark as returned?",{
		{"One passenger. Hessa Marrin. The rest of that list is property.","receipt_names"},leave})
	line("receipt_names","[She draws a line across the printed boxes and writes MARRIN, HESSA above it.] She'll have a berth home. What do I tell my quartermaster?",{
		{"Keep the names on every label. I'll tell Rael who was with Brann.","receipt_home"},leave})
	line("receipt_home","Tell him we can ship the cases back empty this time. I'll put somebody inside the hold to see that they stay that way.")
end
createMissionGiverConvoTemplate("rael_neral_convotemplate","rael_neral_conv_handler",addReturns)