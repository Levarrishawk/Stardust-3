-- Right wing. The three experiments belong to their rooms. Sera can
-- compare the finished sheets from any field station.
local G={}

function G.ready(f) return f.paired and f.harbour and f.liner and f.mount end
local function records(f) return f.dedication and f.chain and f.boats=="6" end
local function lined(f) return f.turnedLiner and f.joinedWood end

function G.valid(k,f,flag,value,page)
	if flag=="exchange" then return G.ready(f) and page=="gTerms" end
	if k=="archive" then
		if flag=="dedication" then return page=="gArchive" end
		if flag=="beam" then return (page=="gOrder" or page=="gLight") and (value=="high" or value=="low") end
		if flag=="chain" then return (page=="gOrder" or page=="gLight") and f.beam=="low" end
		if flag=="boats" then
			local count=tonumber(f.boats) or 0
			return page=="gLog" and count<6 and value==tostring(count+1)
		end
		if flag=="harbour" then return records(f) and page=="gSix" end
	elseif k=="liner" then
		if flag=="rim" then return page=="gLiner" end
		if flag=="turnedLiner" then return f.rim and page=="gRim" end
		if flag=="joinedWood" then return f.turnedLiner and page=="gTurn" end
		if flag=="liner" then return lined(f) and (page=="gJoin" or page=="gGrain") end
	elseif k=="model" then
		if flag=="inside" or flag=="beside" then return page=="gModel" end
		if flag=="mount" then return f.inside and f.beside and page=="gWall" end
	end
	return false
end

local stations={archive={"04 - Harbour records","gArchive"},liner={"05 - The long case","gLiner"},model={"06 - Fit the mount","gModel"}}
function G.site(k,f,add)
	local v=stations[k]
	if v then add(v[1],v[2]) end
end

local function archive(id,f,add,look)
	if id=="gArchive" then
		look("Read the dedication.","gPublic","dedication")
		add("Study the harbour instruction.","gOrder")
		add("Follow the duty log.","gLog")
		if records(f) then add("Who were the six?","gSix") end
		return "The shelf lamp lights three copies. The clerk has pricked a hole through each where the same forked wave appears.\nDedication "..(f.dedication and "read" or "unread").."  /  order "..(f.chain and "read" or "unread").."  /  boats inside "..(f.boats or "0").." of 6."
	end
	if id=="gPublic" then
		add("Back to the shelf.","gArchive")
		return "To the wardens of Low Quay, for the bell and its tongue, freely given in the presence of the six.\nThe last word is squeezed in against the edge. There is no room for a name."
	end
	if id=="gOrder" or id=="gLight" then
		add("Shine the lamp straight down.","gLight","beam","high")
		add("Lower the lamp level with the cut.","gLight","beam","low")
		if f.beam=="low" then look("Follow the stroke under the patch.","gChain","chain") end
		add("Back to the shelf.","gArchive")
		return "CHAIN TO REMAIN UP ...\n"..(f.beam=="low" and "A fine shadow crosses the edge of the patch. You can pick up the stroke on the other side." or "White glare fills the old patch. Even at full strength the lamp shows a blank.")
	end
	if id=="gChain" then
		add("Back to the shelf.","gArchive")
		return "Chain to remain up until both pieces are received.\nUnder the cut someone has drawn the chain taut between the towers. Six little prows are waiting on the sea side."
	end
	if id=="gLog" then
		local n=tonumber(f.boats) or 0
		local text="Duty log  /  Chain raised. Receipt for two pieces. Chain lowered.\nOutside "..(6-n).."  /  inside "..n..". "
		if n<6 then
			add("Move boat "..(n+1).." through the chain.","gLog","boats",tostring(n+1))
			text=text.."Each admission line comes after the receipt. Beside each is a hooked prow."
		else
			text=text.."Six prows under the same number as the dedication. The toll column is empty."
			if records(f) then add("Who were the six?","gSix") end
		end
		add("Back to the shelf.","gArchive")
		return text
	end
	if id=="gSix" then
		add("Six wardens witnessed a gift.","gPeople")
		look("Six boats passed after the receipt.","gRead","harbour")
		return "Set the log beside the dedication. The little hook after the number appears beside every admission. What can you count?"
	end
	if id=="gPeople" then
		add("Compare the signs again.","gSix")
		return "The hook curves into a keel. Tavi can count hulls. 'Could have been one in each, could have been whole families. You won't find their names here.'"
	end
	if id=="gRead" then return "Six vessels admitted. Sera copies both lines onto the same sheet. 'Freely given' at the top. 'Chain to remain up until both pieces are received' below." end
end

local function liner(p,id,f,add,look)
	if id=="gLiner" then
		look("Set the mouth against the groove.","gRim","rim")
		if f.turnedLiner then add("Examine the second channel.","gTurn") end
		return "The outline of a long packing case lies under a sheet of clear film. A broad groove cups one end. A finer line could be the mouth of a second, smaller bell."
	end
	if id=="gRim" then
		look("Turn the liner drawing end for end.","gTurn","turnedLiner")
		return "The big rim settles into the groove. A forked wave sits on its outer edge. The space beside it seems too narrow for a second mouth."
	end
	if id=="gTurn" then
		add("Trace a smaller bell.","gSmall")
		look("Run the lamp along the shallow line.","gJoin","joinedWood")
		if CreatureObject(p):hasSkill("crafting_artisan_novice") then
			look("Artisan - follow the grain.","gGrain","joinedWood")
		end
		return "The long narrow channel ends in an iron stain. Tavi draws a tongue on the film. It lies snug against the bronze. What made the shallow line across the other corner?"
	end
	if id=="gSmall" then
		add("Try the corner again.","gTurn")
		return "The curve runs out of the chest. 'I'd like to meet the fellow who could pack that,' says Tavi."
	end
	if id=="gJoin" or id=="gGrain" then
		look("Copy the profile and the forked wave.","gProfile","liner")
		local clue=id=="gGrain" and "The grain changes direction at a scarf joint." or "Under the lamp the line continues through the corner and down the outside."
		return clue.." A patch in the wood. The two pieces in the case were the bell and its loose iron tongue."
	end
	if id=="gProfile" then return "Liner sheet saved. One bronze mouth, one iron stain. The forked wave fits the outside profile of the bell. They shared a case." end
end

local function model(id,f,add,look)
	if id=="gModel" then
		look("Hang the tongue inside.","gInside","inside")
		look("Hang the tongue beside the bell.","gBeside","beside")
		if f.inside and f.beside then add("Turn the model towards the wall.","gWall") end
		return "Six fittings around a little drum. Two take the bell. The tongue can hang in the middle or on a spare pin. Test both from the aisle.\nInside "..(f.inside and "tried" or "untested").."  /  beside "..(f.beside and "tried" or "untested").."."
	end
	if id=="gInside" or id=="gBeside" then
		add("Reset the model on the aisle.","gModel")
		if f.inside and f.beside then add("Turn the model towards the wall.","gWall") end
		if id=="gInside" then return "Nudge the tongue and it swings against the bronze. Look from the aisle. One tally hole shows. The mouth hides the other." end
		return "Both tally holes face the spectator. The tongue swings freely beside the bell. No matter how far you draw it back, it cannot strike the rim."
	end
	if id=="gWall" then
		look("Ask Tavi who needed to hear it.","gCustom","mount")
		return "On the wall side, the pin that could have carried the tongue inside is unworn. The side fitting has a deep notch. 'A fine view of a bell,' says Tavi. 'Even the people at the back could see why it was quiet.'"
	end
	if id=="gCustom" then return "Tavi: 'A boat in trouble sounds its horn. The bell gets the people with the key out of their houses. We used to lower the chain for those boats for free.'\nDisplay recorded. Both marks visible, bell silent." end
end

function G.page(p,k,id,f,add,look)
	local body
	if k=="archive" then body=archive(id,f,add,look)
	elseif k=="liner" then body=liner(p,id,f,add,look)
	elseif k=="model" then body=model(id,f,add,look) end
	if body then return body end
	if not G.ready(f) then return end
	if id=="gFiled" and f.exchange then
		return "A Willing Gift / The dedication calls the gift freely given. The chain order made passage conditional on the surrender of both pieces. Six boats came in. The crew on each remains unknown."
	end
	if f.exchange then return end
	if id=="gCompare" then
		add("Pay the toll, then lower the chain.","gToll")
		add("Raise chain, admit boats, take receipt.","gLate")
		add("Raise chain, take receipt, admit boats.","gOrderly")
		return "Sera lays out the harbour log, case profile and silent display. 'Start with the chain. Where does the receipt for both pieces belong?'"
	end
	if id=="gToll" or id=="gLate" then
		add("Reorder the log.","gCompare")
		return id=="gToll" and "Sera points to the blank toll column. There is no payment beside any of the six boats."
			or "Tavi lays the receipt over the last line before the chain came down. All six prows are still outside."
	end
	if id=="gOrderly" then
		add("They gave it freely.","gFree")
		add("The boats had to wait for both pieces.","gTerms")
		return "The clerk acknowledged two pieces before a single boat passed. Sera reads the dedication. 'Freely given in the presence of the six. Do I leave it at that?'"
	end
	if id=="gFree" then
		add("Read the order with the dedication.","gOrderly")
		return "Sera reads the other line. 'Chain to remain up until both pieces are received.' Tavi puts the six boats back outside."
	end
	if id=="gTerms" then
		add("File both lines with Sera.","gFiled","exchange")
		add("Leave the comparison open.","ledgers")
		return "Keep the dedication as written. Add the order, the two pieces and the six admissions. Tavi draws a short line across the harbour mouth. 'That's where they had to wait.'"
	end
end

return G
