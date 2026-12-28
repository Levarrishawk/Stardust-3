-- Separate from the public field register, even when both use CT-212.
local W={}
local skill="social_mora_warrant"
local path="object/tangible/loot/misc/mora_display_hound.iff"
local lore="Hollow from the ear to the throat. There is a smooth place behind the surviving ear where generations of hands have rested."
function W.title(p,f)
	local c=CreatureObject(p)
	if not f.returned or not c:isImperial() then return end
	if not c:hasSkill(skill) then
		awardSkill(p,skill)
		if not c:hasSkill(skill) then return end
		c:sendSystemMessage("New title - By Special Warrant. Achievement - Both Sides of the Stone.")
	end
end

function W.inspect(p,f)
	if not f.returned or not CreatureObject(p):isImperial() then return end
	local rows={}
	if not f.issued then rows[#rows+1]={"Claim the reproduction.","matPiece",{claimHound="1"}} end
	rows[#rows+1]={"Return to the private account.","material"}
	local note=f.signature=="name" and "Renn came to the desk himself." or "The bonded driver came for the boots."
	return "The Listening Hound / Museum reproduction\n\n"..lore.."\n\n"..note.."\n"..(f.issued and "Issued." or "Held for you. Make room for one personal house decoration."),rows
end

function W.claim(p,f,save)
	local c=CreatureObject(p)
	if not f.returned or f.issued or not c:isImperial() then return end
	local bag=c:getSlottedObject("inventory")
	if not bag or SceneObject(bag):isContainerFullRecursive() then
		c:sendSystemMessage("Make room for one item. The Listening Hound will be held for you.")
		return
	end
	local item=giveItem(bag,path,-1)
	if not item then
		c:sendSystemMessage("The parcel could not be issued. Return to Dera or CT-212 to collect it.")
		return
	end
	save(p,"pieceHound",tostring(SceneObject(item):getObjectID()))
	c:sendSystemMessage("You received The Listening Hound.")
end
return W
