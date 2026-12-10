local bench = ConvoTemplate:new {initialScreen="public",templateType="Lua",luaClassHandler="RaelConservatorHandler",screens={}}
local function line(t,id,text,options)
	t:addScreen(ConvoScreen:new {id=id,customDialogText=text,options=options or {},stopConversation=options and "false" or "true"})
end
local later = {"I'll come back.", "public"}
local unwrap = {{"Unwrap Luthen's silver perch.","examine"},later}
line(bench,"public","A valuation? Leave your name with the desk. Please keep the wrapping. Sometimes it's the only part we can date.")
line(bench,"home","[Hessa takes your hand in both of hers.] I spent the whole journey here tapping twice on the wall of my berth. When somebody tapped back I could sleep. What did you bring me?",unwrap)
line(bench,"splint","[Hessa tries to untie the cloth one-handed. Her apprentice quietly takes the knot.] The medic says six weeks. Neli reckons she can learn everything I know in five. Shall we find out?",unwrap)
line(bench,"examine","[She turns the perch upside down.] See the scar where the maker's name should be? Somebody polished it out. Fortunately for us, my old master kept a mold of every foot he fitted.",{
	{"How do I find the right one?","lesson"},later})
line(bench,"lesson","Use the table. Seat the square lug at the top. A mold meets the silver face to face, so its left becomes your right. The spacing of the pins stays the same. Try a dry fit first.")
line(bench,"steady","[Neli braces the silver against a pad of folded cloth.] I'll keep it still for you. Look for the chipped edge on the opposite side of the mold.")
line(bench,"guide","Don't turn the mold upside down. Keep the square lug at the top and picture closing a book.")
line(bench,"read","Lift the paper off the mold. The number under the name is the key to our commission book. It's open on the table.")
line(bench,"maker","Osa Kord. [Hessa lays a finger on the signature.] They paid her for a pair of presentation pieces. The patron sent the second one back. Said it came in a beat too soon.",{
	{"I've heard the pair. One sings the missing note.","duet"},
	{"What did Osa do about the complaint?","reply"},later})
line(bench,"reply","She sent back half the fee and kept the bird. Years later I asked her if she'd ever fixed the timing.",{
	{"What did she say?","duet"},later})
line(bench,"duet","'If it waited its turn, Hessa, it would be an echo.' [She folds the commission around the perch.] Take that crest to Senator Mothma. Inside the hotel, turn right in the main lobby, then take the right-hand meeting room off the upper landing.")
line(bench,"directions","Senator Mothma is inside. Turn right in the main lobby, away from the cafe. Go up to the meeting rooms and take the door on your right.")
line(bench,"supper_slips","[Hessa lifts a stack of place cards from beneath the register.] Mon sent two people home by the back stairs. Both families are moving tonight. Did you still need the names?",{
	{"Copy the names on the place cards.","supper_short"},{"I'll come back.","public"}})
line(bench,"supper_short","[You copy the donors and two collectors. The last card has only a wet ring on it.] That's all I could save before they cleared the table. Take Venn's invitation to Tavi Noll in the supper room. Left door on the landing.")
addConversationTemplate("crsc_rael_conservator",bench)

-- Preserve the standard mission screens, including the original relief assignment.
local function addFund(t)
	local pause = {"We'll speak later.","fund_pause"}
	line(t,"fund_pause","Of course. I'll keep the file here.")
	line(t,"fund_crest","[Mon Mothma touches the little fan of reeds stamped into the paper.] I drew that. The engraver gave us six reeds for the six households we helped that winter. We were very proud of the sixth.",{
		{"Your foundation commissioned Osa Kord's birds?", "fund_pair"},pause})
	line(t,"fund_pair","For our first supper. One on each end of the table. People would call across to one another trying to make them sing. We raised enough that evening to buy back a street's worth of belongings.",{
		{"When you buy something back, how does it get home?", "fund_book"},pause})
	line(t,"fund_book","We pay the Office for the Return of Personal Effects. The claimant signs our receipt. My staff keeps the addresses in a separate book. You carried our correspondence to the trustee yourself. [She unlocks the reader.] Look at the settlement copy.")
	line(t,"fund_hint","Use the foundation reader here in the room. Compare the copy in our books with the one that went to the Imperial office. Check what remains unsettled.")
	line(t,"fund_result","[She reads the two addresses, then calls for her secretary. Halfway through the first ring she cuts the connection.] My office insisted on a current address. We couldn't bear the thought of sending a parcel to an empty house.",{
		{"Every payment gave the Empire a way to find that family.","fund_close"},pause})
	line(t,"fund_close","And tomorrow there will be another list. I'll close the fund tonight. Is anything still waiting for my signature?",{
		{"Brann Tal's tools. His folding rule is on the list.","fund_tools"},pause})
	line(t,"fund_tools","[Her pen stops above the order.] I know that name. If I sign, the tools go back into the sale. If I wait, we give them another address. Stay for supper. I want you to meet the people who handle our purchases.")
	line(t,"supper_warn","Another two? I told them to close tonight. [She looks at the line awaiting her signature.] They mean to clear the book first. If I recall those payments, the Office will reclaim the original guest roll.",{
		{"Stop the two receipts now. Give those families time to move.","supper_recall"},
		{"Wait. I need to think about the roll.","fund_pause"}})
	line(t,"supper_recall","[She calls the desk.] Cancel both. Send someone you trust to each door. Stay until they're away. [She turns back to you.] Hessa has the supper cards at her worktable outside. Ask her for a copy before they collect those too.")
end
createMissionGiverConvoTemplate("rael_mothma_convotemplate","rael_mothma_conv_handler",addFund)