-- The Man in Receiving. Nul needs evidence of a voluntary return.
-- The address is never transcribed. The only permanent choice is the receipt.
local M={}
local function security(k) return k=="nul" or k=="appeal" end
local function interview(k) return k=="mett" or k=="water" end
local function lamp(k) return k=="lightDesk" or k=="intakeLight" end
local function clerk(k) return security(k) or k=="schedule" end
local function house(p) return readScreenPlayData(p,"MorabandHouse","returned")=="1" end

local backToMett="From the office register go west, south at the bend and west again. Take the first side door north. Mett is by the water table."
local register="From Security take the northeast passage. Turn east, pass the side door and follow the far bend north, then east. The interview register and intake lamp are on your right."
local toNul="Leave the interview room south. Turn west, then south to Nul at Security."
local times="Receiving   14:06   Mett Soro requests a receipt. Stone shrine. Assessed value zero.\nSecurity   14:11   Clerk recognises Soro from a wanted notice. Escort requested."
local account="Mett  /  My girl put a light in the little stone house. Turn it any way you like, every opening throws the same name across the wall. She started setting a place for a friend I couldn't see. Called her by that name. That's when I brought it back."

function M.valid(k,f,flag,value)
	if flag=="mettJob" then return clerk(k) end
	if flag=="mettLog" then return k=="schedule" and f.mettJob end
	if flag=="mettAccount" then return interview(k) and f.mettLog and (value=="water" or value=="direct") end
	if flag=="mettSketch" then return (k=="effects" or k=="schedule" or lamp(k) or interview(k)) and f.mettAccount end
	if flag=="lantern" then return lamp(k) and f.mettAccount end
	if flag=="mettReceipt" then
		return f.mettJob and f.mettLog and f.mettAccount and f.lantern and f.mettSketch and
			((value=="whole" and security(k)) or (value=="face" and interview(k)))
	end
	return true
end

function M.isDraft(id)
	return id=="mWhole" or id=="mFace"
end

function M.greeting(k,f)
	if k=="mett" then
		if f.mettReceipt=="whole" then return "Mett has folded the receipt into the exact size of the drawing. He puts it in the pocket where the drawing used to be." end
		if f.mettReceipt=="face" then return "Mett has put the drawing back in its envelope. He's carrying the receipt loose. 'They'll want to see that one again.'" end
		if f.mettAccount then return "Mett  /  Keep the drawing face up, will you? She put something on the other side to help me find my way back." end
		return "Mett Soro  /  I walked in here of my own accord. I asked for a piece of paper. They sat me down in a room where the chair's bolted to the floor."
	end
	if k=="water" and f.mettAccount=="water" then return "The cup is on Mett's side now. A wet line on the table marks the outline of the little stone house." end
	if k=="water" then return "A little cup and a full pitcher. The guard has put them on the visitor's side of the table. Mett can just reach the rim with one finger." end
	if k=="restraints" then return "The restraint chair is empty. A neatly folded transport order has been wedged under the short leg of the water table." end
	if k=="effects" then
		if f.mettReceipt then return "The envelope has left the drawer. Nul put a duplicate of the receipt in its place." end
		return "Personal effects. A stack of thin envelopes sits behind the grille. The clerk will bring out a sheet with its owner's consent."
	end
	if lamp(k) then return "Intake lamp. The light can be moved inside a folded rubbing. The screen is scored with little marks where visitors have tried to trace the shadows." end
end

local function sketchLink(add)
	add("Examine the child's drawing face up.","mEnvelope")
end

local function receiptLink(add)
	add("Read the signed receipt.","mReceipt")
end

function M.site(p,k,f,add)
	if not f.mettJob then
		if clerk(k) then add("The Man in Receiving - hear Nul's request.","mOffer")
		elseif interview(k) or k=="effects" or k=="restraints" then add("Why is the broker waiting here?","mWaiting") end
		return
	end
	if f.mettReceipt then
		if k=="mett" then add("What was it you wanted to ask?","mLightOut") end
		if security(k) or k=="effects" then receiptLink(add) end
	elseif not f.mettLog then
		if k=="schedule" then add("Compare Mett's two register entries.","mEntries")
		elseif interview(k) then add("Ask about the missing receipt.","mWaiting") end
	elseif not f.mettAccount then
		if interview(k) then add("What did you take?","mHouse") end
	else
		if lamp(k) then add("Test Mett's rubbing at the intake lamp.","mRubbing") end
		if interview(k) or lamp(k) or k=="effects" or k=="schedule" then sketchLink(add) end
		if f.mettSketch and f.lantern and (security(k) or interview(k) or lamp(k) or k=="schedule") then
			add("Compare the two ways to certify the return.","mChoices")
		end
	end
	if k=="mett" and f.mettAccount and house(p) then add("Did she ever say what time the visitor was due?","mDue") end
end

local function intake(k,id,f,add)
	if id=="mWaiting" then
		add("Find the interview register.","mMap")
		return "Mett  /  They took what I brought in. They forgot to give me my receipt. Sergeant Nul's checking the times. You can reach him at Security or on the interview register in the big office."
	end
	if not clerk(k) then return end
	if id=="mOffer" or id=="mNotice" then
		add("What was he wanted for?","mNotice")
		add("Check the voluntary return for Nul.","mAccept","mettJob")
		add("Leave the case with Security.","site")
		if id=="mNotice" then return "Nul  /  Salvage without a licence. He'll answer for that elsewhere. I want to know whether that stone was on the counter before we put a hand on him. There's a 250-credit witness fee." end
		return "Nul  /  A broker came in for a receipt. The clerk knew his face from a wanted notice. Now the transport sheet says we seized a shrine from him. He says he gave it back. Can you check before the next transport? The fee is 250 credits."
	end
	if id=="mAccept" then
		if k=="schedule" then add("Open the two entries.","mEntries") end
		return "Nul  /  Start with the times on the interview register. Then ask Mett himself."..(k=="schedule" and " I've released the pair on your screen." or "\n\n"..register)
	end
	if k=="schedule" and f.mettJob and not f.mettLog and (id=="mEntries" or id=="mSeizure") then
		add("A wanted notice proves the shrine was seized.","mSeizure")
		add("He asked for a receipt first. Check the object.","mPass","mettLog")
		if id=="mSeizure" then return "The clerk requested the escort five minutes after the return. The wanted notice says nothing about the stone.\n\n"..times end
		return times.."\n\nBoth entries bear the clerk's initials. What can you establish from them?"
	end
	if id=="mPass" then return "The clerk gives you the intake rubbing. Check whether the 'shrine' on the sheet is the thing Mett describes.\n\n"..backToMett end
end

local function testimony(p,k,id,f,add)
	if not interview(k) or not f.mettLog then return end
	if id=="mHouse" then
		add("Pour him a cup of water first.","mWater")
		add("The report says shrine. What did it look like?","mDirect")
		return "Mett  /  A little stone house. Fit in my palm. I took it off a grave and thought I'd get something for it. Want to know what the Ministry says it's worth? Zero. They brought a second clerk in to make sure."
	end
	if id=="mWater" or id=="mDirect" then
		add("What made you bring it back?","mAccount","mettAccount",nil,id=="mWater" and "water" or "direct")
		return (id=="mWater" and "Mett drinks. He uses a drop from the cup to draw the outline with a wet finger." or "Mett traces an outline in the dust with one finger.")..
			"\n\nMett  /  A roof. Four walls full of holes. My daughter said the windows were too close together for anybody to live there."
	end
	if id=="mAccount" then
		sketchLink(add)
		add("Which way to the lamp?","mMap")
		return account.."\n\nMett  /  You can look at her drawing. Leave the back covered."
	end
	if k=="mett" and id=="mDue" and f.mettAccount and house(p) then
		return "Mett looks up at you.\n\n'Nobody asked me that. Just before it goes light, she said. She wanted to know how long a person could keep a place laid before the bread went hard.'"
	end
	if k=="mett" and f.mettReceipt then
		if id=="mLightOut" then
			add("I switched the lamp off.","mSwitch")
			add("I was watching the wall.","mWall")
			return "Mett  /  When you put it down, did the light go out?"
		end
		if id=="mSwitch" then return "Mett  /  I know you switched it off. I asked if the light went out.\n\nHe folds the receipt along the same crease again." end
		if id=="mWall" then return "Mett  /  So was I.\n\nThe guard calls his name twice before he answers." end
	end
end

local function examine(k,id,f,add)
	if not f.mettAccount or f.mettReceipt then return end
	if id=="mEnvelope" and (k=="effects" or interview(k) or k=="schedule" or lamp(k)) then
		add("Use the opaque backing. Keep the address covered.","mDrawing",not f.mettSketch and "mettSketch" or nil)
		add("Leave the envelope shut.","site")
		return "The clerk slides the sheet into a viewer. A child's drawing on the front. On the reverse, directions to the family's present lodging. The clerk offers a black backing card."
	end
	if id=="mDrawing" then
		if f.lantern then add("Review the receipt options.","mChoices")
		elseif lamp(k) then add("Test the rubbing.","mRubbing")
		else add("Find the intake lamp.","mMap") end
		return "A small house with too many windows. The child has drawn herself twice. The second figure has an empty oval for a face and a place at the table. Above it she has written SELI. The viewer records the front only."
	end
	if not lamp(k) then return end
	if id=="mRubbing" or id=="mFlat" or id=="mRoof" then
		add("Hold the sheet flat against the screen.","mFlat")
		add("Cover the holes and light the roof.","mRoof")
		add("Fold the four sides around the lamp.","mFold")
		if id=="mFlat" then return "Four rows of bright scratches. You can move them closer together, but they never make a word. The old folds divide the rubbing into four walls." end
		if id=="mRoof" then return "No light reaches the screen. Each little hole has a bevel on its inside edge. The light belongs inside." end
		return "A pierced paper rubbing from the intake packet. Four panels, a pitched roof and a blackened hollow underneath. Try the openings against the light."
	end
	if id=="mFold" then
		add("Turn the next three walls towards the screen.","mTurn")
		return "Three short strokes join a long one. SELI. The word is clear even where the wall of the little house is chipped."
	end
	if id=="mTurn" or id=="mShrine" then
		add("Keep the clerk's identification. A shrine.","mShrine")
		add("Match it to the grave lantern in the register.","mLantern",not f.lantern and "lantern" or nil)
		if id=="mShrine" then return "The clerk described the shape. The catalogue shows a lamp socket and four pierced faces that cast a memorial name in every direction. The hollow on the rubbing fits the socket exactly." end
		return "Every face casts SELI. The index shows a funerary light with the same wick hollow. A mourner could read the name from any side of the grave. Which entry fits?"
	end
	if id=="mLantern" then
		if f.mettSketch then add("Review the receipt options.","mChoices") else sketchLink(add) end
		return "The clerk amends the intake description to 'grave lantern'. The man who asked for a receipt described the openings exactly. Nothing on the rubbing tells you who taught the child the name."
	end
end

local function receipt(k,id,f,add)
	if not f.mettReceipt then
		if not (f.lantern and f.mettSketch) then return end
		if id=="mChoices" then
			add("Preview lodging the whole drawing under seal.","mWhole")
			add("Preview certifying only the lit face in person.","mFace")
			add("Leave the choice open.","mFile")
			return "Mett asked for a receipt before the clerk called Security. The drawing matches the grave lantern. Either method establishes voluntary surrender. Neither settles the charge on the wanted notice."
		end
		if M.isDraft(id) then
			local whole=id=="mWhole"
			local here=whole and security(k) or not whole and interview(k)
			if not here then add("Find the signing desk.","mMap") end
			if here then
				add(whole and "Sign and seal the entire sheet with Nul." or "Sign for the front and give Mett the drawing.","mLodged","mettReceipt",nil,whole and "whole" or "face")
			end
			add("Compare the two choices again.","mChoices")
			add("Leave it unsigned.","mFile")
			local cost=whole and "The whole sheet goes into Nul's sealed file. Anyone authorised to reopen it could read the family's address. Mett loses the drawing." or
				"Hold the lit face against the rubbing in Mett's presence. Your signature stands for the match. He keeps the drawing. The address stays out of the file."
			local where=whole and "Sign with Nul at Security." or "Sign at Mett's water table in the interview room."
			return "Unsigned  /  "..cost.."\n\n"..(here and "Signing is final. Witness fee 250 credits." or where)
		end
		return
	end
	if id=="mLodged" or id=="mReceipt" then
		local whole=f.mettReceipt=="whole"
		local action=whole and "Nul seals the whole drawing in the effects envelope." or "Mett watches you match the lit face to the rubbing. You hand him the drawing. Only your certification goes to Nul."
		if id=="mReceipt" then
			action=whole and "Whole sheet lodged under seal. The address was not transcribed." or "Lit face certified in person. Drawing returned to Mett. No address on file."
		end
		add("Find Mett in the interview room.","mMap")
		return action.."\n\nReceipt  /  Grave lantern returned voluntarily before detention. Receipt attached. The warrant stands. Witness fee paid, 250 credits. Mett has one last question."
	end
end

local function notes(id,f,add)
	if id=="mTimes" and f.mettLog then return times end
	if id=="mWords" and f.mettAccount then return account end
	if id~="mFile" then return end
	if f.mettLog then add("Read the two entries.","mTimes") end
	if f.mettAccount then add("Read Mett's statement.","mWords") end
	add("Find the interview room and lamps.","mMap")
	if f.mettReceipt then
		receiptLink(add)
		return "Return certified. Mett has a question for you. From Security take the northeast passage, turn east and take the first side door north."
	end
	if not f.mettLog then return "Check the times on the office register.\n\n"..register end
	if not f.mettAccount then return "Ask Mett about the stone house.\n\n"..backToMett end
	if not f.lantern then return "Test the pierced rubbing at the intake lamp beside the interview register in the review office. The lamp by the doorway nail drawer in Receiving also works." end
	if not f.mettSketch then return "Check the drawing face up. Ask at the intake lamp, the interview register or Mett's table for the personal effects envelope." end
	add("Compare the receipt options.","mChoices")
	return "Lodge the whole drawing at Security or certify the front in person beside Mett. From Security take the northeast passage, turn east and take the first side door north.\n\n"..toNul
end

function M.page(p,k,id,f,add)
	if id=="mMap" then
		add("Find Nul at Security.","securityMap")
		add("Find the review office and register.","officeMap")
		return "From Security turn east at the northeast bend. First side door north for Mett. For the register and lamp, continue east past that door. Go north, then east into the office. Look to the right. A second lamp stands beside the doorway nail drawer at Receiving."
	end
	local body=intake(k,id,f,add)
	if body then return body end
	if not f.mettJob then return end
	return testimony(p,k,id,f,add) or examine(k,id,f,add) or receipt(k,id,f,add) or notes(id,f,add)
end

return M
