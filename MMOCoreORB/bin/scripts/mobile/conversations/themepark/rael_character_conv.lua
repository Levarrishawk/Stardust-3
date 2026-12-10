local function line(t,id,text,options)
	t:addScreen(ConvoScreen:new {id=id,customDialogText=text,options=options or {},stopConversation=options and "false" or "true"})
end
local function addHearing(t)
	local later = {"I'll come back.","hearing_pause"}
	line(t,"hearing_pause","I'll keep the file here.")
	line(t,"hearing_hessa","Hessa Marrin has offered to swear to everything she heard. She made me read her statement back to her. Twice. She was quite particular about the way Brann Tal said his own name.",{
		{"Then you have a witness.","hearing_court"},later})
	line(t,"hearing_court","I do. The magistrate has an escaped detainee. He can set her account aside with a stroke of his pen. But he has already accepted every release the Office issued.",{
		{"Find someone who issued them.","hearing_staff"},later})
	line(t,"hearing_staff","Someone who handled the originals and will say what happened after the ink dried. Three former employees are in Mira Tane's relief office here in the capitol.",{
		{"I'll ask them what they saw.","hearing_begin"},later})
	line(t,"hearing_begin","Lysa Venn at intake, Corren Daal in releases and Seni Vaal on pay. Please speak with each in private. If they decline, let them.")
	line(t,"hearing_wait","Mira's office is upstairs on the north side of the capitol. Have you had a chance to speak with all three of them?")
	line(t,"hearing_return","[Bail puts his pen down.] Did anyone agree to sign?",{
		{"Lysa was afraid. Corren says the releases were genuine.","hearing_pay"},later})
	line(t,"hearing_pay","And the pay clerk?",{
		{"She asked if a prisoner drawing wages counts as an employee.","hearing_kord"},later})
	line(t,"hearing_kord","[He turns to the page headed 'A person of good character'.] If the Office paid her to handle its releases, I should very much like to hear the magistrate explain why she was fit to sign them yesterday.",{
		{"Tessa Kord records the inventories. Will you take her statement?","hearing_consent"},later})
	line(t,"hearing_consent","If she offers it herself. You can take a blank form to her. I won't put her name on it.",{
		{"What happens if she signs?","hearing_seal"},later})
	line(t,"hearing_seal","Under seal I could ask for a stay on the next transfers, even on other tenders. Vey would receive the grounds for the order. He would know exactly which clerk had spoken. [Bail leaves the witness line blank.]",{
		{"Take the blank deposition.","hearing_take"},later})
	line(t,"hearing_form","The witness line is still empty. Keep it that way until she's heard what filing it could cost her.",{
		{"Take the blank deposition.","hearing_take"},later})
	line(t,"hearing_full","[He sets the disk beside the file.] Make room for it. I'll hold it here.")
	line(t,"hearing_take","[Bail closes the case and gives you the disk.] Hessa asked me to tell you something. She'd make the same offer tomorrow.")
end
createMissionGiverConvoTemplate("rael_bail_convotemplate","rael_bail_conv_handler",addHearing)

local t = ConvoTemplate:new {initialScreen="private",templateType="Lua",luaClassHandler="RaelReliefHandler",screens={}}
local later = {"I'll give you a moment.","private"}
line(t,"private","I'm waiting for someone from the senator's office.")
line(t,"intake","[She pushes a visitor slip under her sleeve.] I was told I could come in through the side door. Does that machine print a second copy?",{
	{"You can keep the slip. What did you see at intake?","intake_copy"},later})
line(t,"intake_copy","I used to type the address twice. Once for the effects. Once for the carriage that went round to the house. My sister still lives at the address on my own employment card.",{
	{"I won't ask you to sign.","intake_end"},later})
line(t,"intake_end","Thank you. [She folds the slip until it's small enough to fit inside her glove.]")
line(t,"release","I signed two hundred and sixteen releases. If the senator wants that figure I can give it to him to the day.",{
	{"Did you see anyone leave?","release_gate"},later})
line(t,"release_gate","Every last one. I stood by the gate. I gave them their coats. One man made me wait while he found the little wooden button that went on his cuff.",{
	{"Where did the gate open?","release_end"},later})
line(t,"release_end","Onto the tender. [He straightens his cuffs.] The releases were genuine. That's all I'm prepared to say.")
line(t,"pay","What does Senator Organa mean by an employee? Someone with a desk? I shared mine with a girl who slept in a locked room.",{
	{"Was she on the payroll?","pay_ledger"},later})
line(t,"pay_ledger","She copied release numbers into the effects book. I paid her every sixth day. Then I took it all back for her passage. There was a column for that. She always asked for a receipt.",{
	{"Would you tell the senator that yourself?","pay_end"},later})
line(t,"pay_end","Ask him something for me first. If a prisoner draws wages, does she count as an employee?")
addConversationTemplate("crsc_rael_character",t)