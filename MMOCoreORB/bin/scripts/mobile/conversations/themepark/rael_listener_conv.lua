local t = ConvoTemplate:new {initialScreen="private",templateType="Lua",luaClassHandler="RaelListenerHandler",screens={}}
local function line(id,text,options)
	t:addScreen(ConvoScreen:new {id=id,customDialogText=text,options=options or {},stopConversation=options and "false" or "true"})
end
local later = {"Excuse me a moment.","pause"}
line("private","The showing is by invitation. Tavi Noll keeps the guest list in the supper room.")
line("pause","Of course. I'll save your place.")
line("usher","The superintendent is by the little silver bird. Either chair beside him is free. We're keeping the far end clear for the accompanist.")
line("seller","The first thing he did was ask after my brother. I was rather touched. Then he asked who had the keys to the shop.")
line("guest","They found my wife's type case. Every letter in its own little box. Somebody had to sit there and sort them all. I'd like to thank that person.")
local card = {{"Give him the card Daro Venn signed.","names"},later}
line("short","[He folds a blank place card in half.] I rather admire Senator Mothma. Most people would have let the last two payments go through. Orlan Vey. I direct the Imperial Office for the Return of Personal Effects. May I?",card)
line("original","[He holds out a hand. His eyes are on the binding under your arm.] Just your invitation. The guest roll is yours to keep. Orlan Vey. I direct the Imperial Office for the Return of Personal Effects.",card)
line("names","Ila Senn, the stationer. Her brother Nilo's been gone three years. Pellin Vos lost his wife, Aris, last spring. Daro Venn still has a place set for his son. He finds it easier to invite a stranger than to take the chair away.",{
	{"Do you know everyone here that well?","seat"},later})
line("seat","I try to learn one name before I meet a person. The one they hope I'll mention. [He moves his coat.] Sit beside me. Either side. I'd like to hear about Osa Kord.")
line("stand","Come a little closer. Take either of the chairs beside me. There's really no need to raise our voices.")
line("osa","You knew the little bird well enough to make Venn put down his glass. [Vey turns his chair a fraction.] Tell me about the woman who made it. What is Osa Kord like?",{
	{"[Lie] I've never met her. Everything I know came from a catalogue.","lie"},
	{"[Decline] I'm sorry, Superintendent. That story belongs to her.","decline"},
	{"[Artist] She heard her daughter interrupt a song and built the interruption into silver.","artist"},later})
local ask = {{"What did your office take from her?","case"},later}
line("lie","Which catalogue? [He waits just long enough for you to draw breath.] Forgive me. Occupational habit. Our clerks left a few things out of that catalogue.",ask)
line("decline","[Vey puts the cap back on his pen.] How nice to meet somebody who asks permission. Perhaps I can give you something to take back to her.",ask)
line("artist","[He writes a single word.] An artist. The inventory says 'metalworker'. I think I like your description better.",ask)
line("case_lie","Perhaps you could get a message to her through your cataloguer. I have something of hers.",ask)
line("case_decline","I'll do the talking, then. You needn't tell me a thing about her.",ask)
line("case_artist","An artist ought to be able to work. I think we can do something about that.",ask)
line("case","A chasing hammer, three punches and a pair of little shears. Somebody wound blue thread around one handle. My clerk can release the case in her name. No fee.",{
	{"Put that in writing for Osa.","promise"},later})
line("promise","[He signs a release and gives you the counterfoil.] My clerk will have the case brought up from stores. Now, before you go, try the bird on the round table. Sing to it a little early, the way Sila did at supper.")
line("try","Wind the bird on the round table in front of me. Try coming in early. You can use the table itself if the key is hard to catch.")
line("slip","The little slip beside the bird is the workshop copy. Quite a lot of dates for such a small thing, aren't there?")
local dates = {{"The workshop finished this copy while your office still held the original.","custody"},later}
line("back_lie","Did your catalogue mention the second one?",dates)
line("back_decline","You were quite right to be discreet. I wonder if my clerk has been as careful.",dates)
line("back_artist","You called her an artist. Would you call this one's maker an artist, too?",dates)
line("custody","Certainly. We have a duty to record what comes into our care. A drawing can hardly do justice to a piece like that.",{
	{"You copied the notes. It waits for the sixth beat, even when I come in early.","listen"},later})
line("listen","[He looks at the bird for the first time.] I thought it was perfect. All afternoon people have been telling me how beautifully it sings. You're the first person who's told me when it listens.",{
	{"Who played the other part for your copyist?","curtain"},later})
line("curtain","[Vey turns toward the empty place by the instrument.] You could ask her yourself. Shall we have a little music?")
line("wait","[Vey rests a finger against his lips. The usher is waiting for his signal.]")
-- The Guest of Honor. The shared actor's name stays neutral for guests still on the previous chapter.
line("guest_call","[Vey lifts one finger. The conversations around the table die away.] Would you play the little piece your mother taught you? Our guest knows the other part.",{
	{"Turn toward the instrument.","guest_light"},later})
line("guest_light","[The accompanist steps into the lamplight. You know that face from Coruscant. Tessa Kord. She looks straight at you. Vey is watching you both.]",
	{{"Tessa? It's me. I delivered your packet.","guest_name"},{"Applaud with the other guests.","guest_clap"},later})
line("guest_name","[Vey closes his hand over your wrist.] Lenn, take Miss Kord aside. Ask her where she met our guest. Write down her exact words, please. [He draws a second sheet toward him.] Now you.")
line("guest_clap","[Tessa bows. Vey leans over to say something to the printer.] Go on, then. She's been looking for someone to turn the page.")
line("guest_apart","[The usher stands between you and the instrument. Vey has written the word 'packet' at the top of his sheet.] Where did you last see Miss Kord?",{
	{"Coruscant. I was asked to deliver something. She signed for it.","guest_account"},later})
line("guest_ledger","[Vey reopens his notebook.] I wonder if you could give Lenn the name of that catalogue. The one you learned about her mother from. Did it list the daughter as well?",{
	{"I knew the daughter on Coruscant. I delivered a packet.","guest_account"},later})
line("guest_account","Curious. She remembers the room, the time of day, even the crack in the disk case. She says she never saw the courier's face. [Lenn brings him a folded sheet.] Well. One of you has done the other a kindness.",{
	{"Listen as he signals her to play.","guest_heard"},later})
line("guest_heard","[Four notes. As the fifth rings out, Tessa slips the answer in over it. On the sixth beat the silver bird turns to face the empty air.] There. You see how very difficult it is to get a thing exactly right?")
line("guest_keys","She's at the instrument. Mind the lamp with your sleeve.")
line("guest_quiet","[Vey is smoothing a crease out of a piece of paper.] Do take a programme on your way out.")
line("guest_wings","[The accompanist keeps her head down, marking a part in pencil.]")
line("guest_separate","[Lenn holds up a hand. Across the room Vey taps his pen against a blank sheet.]")
line("guest_hands","[She passes you the corner of the score.] Look at the music. He can see my face in the lid. Did you see what she put under the little bird's foot?",{
	{"Your mother scratched a message in it. For Tess.","guest_whisper"},later})
line("guest_whisper","Who always comes in early. [Her thumb stays on the same bar.] I used to do it to make her laugh. She'd have to start the whole thing over. Turn the page now, please.",{
	{"Turn the page and listen.","guest_duet"},later})
line("guest_duet","[Tessa plays four notes. Her answering note slips in on top of the fifth. The bird turns a beat too late.] She used to laugh every time. [She takes the score back.] Lenn has your programme.")
line("guest_playing","[She keeps both hands on the keys. The last note hangs in the room.]")
line("guest_delay","[Vey glances toward the service door.] A moment, please. Our accompanist will be right back.")
line("guest_wait","Programmes at the end of the piece, please.")
line("guest_usher","[Lenn counts the remaining programmes twice before taking one from his inside pocket.] The young lady said you'd want a clean copy. I'm afraid somebody's made a mark on yours.",{
	{"Open the programme.","guest_circle"},later})
line("guest_circle","[On the seating plan a pencil line circles 12 twice. The line trails off into the fold.] Twelve is the empty chair beside the superintendent, on the aisle. Watch the stitching. It's been coming loose all evening.")
line("guest_aisle","Twelve. Beside the superintendent, on the aisle. Run your hand along the seam.")
line("guest_movers","They're taking the chairs down in the service lift after the party. If you left anything behind, come back here then.")
addConversationTemplate("crsc_rael_listener",t)
