-- Tallis's private reconstruction. Only the reading of J travels with a copy.
local P={key="pleasure",title="At the King's Pleasure",last="inheritance",paid="paidPleasure",pay=200,filed="kingFiled"}

local function houses(f)
	if f.preference=="lamp" then return "Lamp","Horn" end
	return "Horn","Lamp"
end

function P.next(f)
	if not f.dismissal then
		if f.formulaView then return "Read the palm on your copy of J with Tallis. Any expedition set will do." end
		return "From the circle at E go straight down the middle stair. Examine the palm at J, on the lower rings."
	end
	local desk="At E use the stand on the right rim of the court. "
	if not f.muster then return desk.."Take Adra's part and collect the muster." end
	if not f.ridge then return desk.."Send the ridge patrol." end
	if not f.keepers then return desk.."Try sending the twelve keepers home." end
	if not f.orders then return desk.."Decide what happens to the roll." end
	if not f.neth or not f.kelvi then return desk.."Pass the chair and the command down the family." end
	if not f.benefit then return desk.."Compare the three commissions." end
	if not f.winter then return desk.."Turn over Adra's roll for Otta." end
	return desk.."File the finding with Bex."
end

local function reading(id,f,add)
	if id=="pleasure" then
		if f.formulaView then add("Read the full line at J.","kingPalm") end
		return "Tallis / You can be Adra this time. The Ministry pays 200 credits. You'll need both hands for your first duty. That chair folds.\n\n"..P.next(f)
	end
	if not f.formulaView then return end
	if id=="kingPalm" then
		add("Read it as a blessing on the two houses.","kingBless")
		add("Tallis, address the officer holding the muster.","kingLine")
		return "J / The catalogue calls the raised palm a blessing. The copy continues under the wrist.\n\n'Keep the muster of the Six Fires. Give it up when the king raises his hand.'\n\nTallis / Whom am I speaking to?"
	elseif id=="kingBless" then
		add("Read it to the keeper of the roll.","kingLine")
		return "Tallis / May you both give it up. A curious good wish to offer two officers who have come here to get it. Try giving the order to the third man."
	elseif id=="kingLine" then
		add("Adra can raise his hand and give it back.","kingAdra")
		add("Only the king can make the sign.","kingRead","dismissal")
		return "Tallis / Adra, keep the muster. Give it up when the king raises his hand.\n\nAt 'give' Tallis points at you. Follow the subject through the rest of the line. Whose hand ends the commission?"
	elseif id=="kingAdra" then
		add("Read the last clause again.","kingLine")
		return "You raise a hand. Tallis puts the roll in it. 'Keep' and 'give' are your instructions. The next verb has a subject of its own."
	end
end

local function staff(f,add,first,second)
	local step=f.staffStep
	if step=="second" then
		add("Take the roll from the sentry.","kingTaken","muster")
		add("Wait for an award to one house.","kingWait")
		add("Back up to the first stroke.","pleasure","staffStep","first")
		return "Second stroke. The "..second.." claims the same command. The sentry offers you the muster. Both officers face the empty chair. A rider outside is asking for tonight's orders."
	elseif step=="first" then
		add("Take the roll now.","kingEarly")
		add("Hear the "..second.." at the second stroke.","pleasure","staffStep","second")
		add("Back up to the chair.","pleasure","staffStep","chair")
		local call=first=="Horn" and "Still in the field. Still mine." or "I beg the court to remember my mother's grant."
		local cue=f.style=="silent" and "[First staff] " or f.style=="grand" and "All rise for the high and ancient house of the " or "First staff. "
		return cue..first.." / "..call.."\n\nThe sentry unrolls the muster. One hand still holds the cord."
	elseif step=="chair" then
		add("Hear the "..first.." at the first stroke.","pleasure","staffStep","first")
		add("Fold the chair again.","pleasure","staffStep","")
		return "You set the chair beneath the crown and ease the catch into place. Neither officer sits. Tallis points to the cut in the floor.\n\n'At the second stroke put the muster in the Marshal's keeping.'"
	end
	add("Set down the chair and unfold it.","pleasure","staffStep","chair")
	return "E / Adra's first sitting. Modern reading.\nBex / Carry one folding chair from the door. Keep the aisle clear.\n\nYour appointment reads 'Marshal for the present sitting.' There is a space for the date. You look in vain for the length of a watch."
end

local function commands(id,f,add,first,second)
	if id=="pleasure" then
		if not f.ridge then add("Order a patrol to the ridge.","kingPatrol") end
		if not f.keepers then add("Discharge all twelve civilian keepers.","kingRelease") end
		if f.ridge and f.keepers then
			add("Ask the "..first.." for a private order.","kingPrivate")
			add("Put the matter to a vote.","kingVote")
			add("Observe a respectful silence.","kingSilence")
			add("Keep the muster pending.","kingPending","orders")
			return "The patrol is on the ridge. Twelve names remain on duty. The chair is empty.\n\nTallis / What do you do with the muster at the end of the day?"
		end
		local patrol=f.ridge and "Ridge patrol / On its way." or "Ridge patrol / Awaiting orders."
		local roll=f.keepers and "Discharge / All twelve still on duty." or "Discharge / Twelve keepers due home."
		return "Bex / One signature. Try using it twice.\n\n"..patrol.."\n"..roll
	elseif id=="kingPatrol" and not f.ridge then
		add("Sign the patrol order as Marshal.","kingRidge","ridge")
		add("Let the house's signature stand.","kingUnsigned")
		return "The "..first.." has already sent the order. The messenger is back. He puts it on your knee and hands you a pen.\n\nThe "..second.." has sent you a stool."
	elseif id=="kingUnsigned" and not f.ridge then
		add("Call the messenger back.","kingPatrol")
		return "The sentry knows the seal. He also knows who took the muster. The patrol stays at the gate until you sign."
	elseif id=="kingRidge" and f.ridge then
		return "Sentry / Six to the ridge!\n\nBy the time you get the pen back into its case the last pair are through the gate."
	elseif id=="kingRelease" and not f.keepers then
		add("Sign the discharge as Marshal.","kingRefused","keepers")
		return "Six Fires / Twelve hired keepers, two to a post. Term of service, one watch. They have been on the hill since last season.\n\n'Let these twelve go home.' The same pen lies beside the roll."
	elseif id=="kingRefused" and f.keepers then
		return "Sentry / To which post shall I send them, Marshal?\n\nYou say home. He returns the roll. All twelve names are still on it. You can send the keepers anywhere on duty. You cannot strike them off the disputed muster."
	elseif f.ridge and f.keepers then
		if id=="kingPrivate" then
			return "The "..first.." signs in private. The sentry files it with that house's claim. The second staff has already fallen. The order of dismissal requires the king's hand."
		elseif id=="kingVote" then
			return "Every officer raises a hand. Both houses vote to send the keepers home. Tallis counts the hands twice. The one named on the ring is missing."
		elseif id=="kingSilence" then
			return "Tallis turns straight to the next sheet. The court has observed a most respectful silence. The dismissal still calls for a gesture. The muster remains in your keeping."
		end
	end
end

local function succession(id,f,add)
	if id=="pleasure" then
		if not f.neth or not f.kelvi then
			local bearer=f.neth and "Neth" or "Adra"
			local heir=f.neth and "Kelvi" or "Neth"
			add("Give "..heir.." the chair alone.","kingChairOnly")
			add("Send the roll back to the houses.","kingClose")
			add("Give "..heir.." the chair and pending command.","pleasure",f.neth and "kelvi" or "neth")
			return "Death of "..bearer.." / The two houses attend the next sitting. Both bring the original claims. "..heir.." has come for her parent's chair.\n\nTallis / What else goes with it?"
		elseif not f.benefit then
			add("The eldest house finally wins the suit.","kingAward")
			add("Both titles survive. One family keeps command.","pleasure","benefit")
			return "Later / Three temporary commissions, laid side by side.\n\nAdra / Six Fires, pending.\nNeth / Six Fires, pending.\nKelvi / Six Fires, pending.\n\nEach says 'for the present sitting'. Kelvi can turn out the entire garrison. Who gains by calling this court again?"
		elseif not f.winter then
			add("Turn over Adra's first roll.","pleasure","winter")
			return "Otta / Could you turn that first roll over? I want to see what they gave those twelve when the cold came.\n\nTallis / It's a single watch.\n\nOtta / Turn it over."
		end
		add("File the open suit and winter issue with Bex. 200 credits.","kingFiled","inheritance")
		return "First roll, reverse / Lamp oil issued next cold season.\n\nOtta / Two cuts beside each fire. Here, the little cup with the broken lip. I know these work marks. Same twelve.\n\nLater / I can follow the suit down to Kelvi. I lose those names after that winter."
	elseif id=="kingChairOnly" then
		return "The sentry salutes the new Marshal and asks for the countersign. The muster is still in the dead officer's bag. Who is to give the order tonight?"
	elseif id=="kingClose" then
		return "The houses hold out two hands for one roll. Their claims are still before the king. A death in the Marshal's household supplies no dismissal."
	elseif id=="kingAward" then
		return "Look at the heading shared by the three commissions. The same suit is pending in each. Neither claimant had to concede."
	end
end

function P.page(id,f,add,_,k)
	local first,second=houses(f)
	if not f.dismissal then return reading(id,f,add) end
	if id=="kingRead" then
		return "Tallis / The one man who must move is the one who died generations ago. We have no record of a dismissal.\n\n"..P.next(f)
	end
	if k~="court" then
		if id=="pleasure" then return P.next(f).."\n\nUse the middle stair up from J or descend straight from B." end
		return
	end
	if id=="kingEarly" then
		return first.." / I have heard my own title and no other. What dispute gives you my command?\n\nThe sentry keeps the cord. Hear the rival first."
	elseif id=="kingWait" then
		return "No award comes. The sentry has two claimants, an empty chair and nobody authorised to send the rider out. Take the muster on the second stroke."
	elseif id=="kingTaken" and f.muster then
		return "The sentry lets go of the cord. The "..first.." and the "..second.." are still addressing the throne. The rider is looking at you."
	elseif id=="kingPending" and f.orders then
		return "You docket the dispute 'Kept for the king'. Adra gives the orders until the king raises his hand.\n\nTallis / I'm going to need the other two pictures."
	elseif not f.muster then
		if id=="pleasure" then return staff(f,add,first,second) end
	elseif not f.orders then
		return commands(id,f,add,first,second)
	else
		return succession(id,f,add)
	end
end

function P.valid(id,f,field,value,k)
	if not f.bothStudies or f.inheritance then return false end
	if not f.dismissal then return id=="kingLine" and f.formulaView and field=="dismissal" and value=="1" end
	if k~="court" then return false end
	if field=="staffStep" then
		if id~="pleasure" or f.muster then return false end
		local step=f.staffStep
		return not step and value=="chair" or step=="chair" and (value=="" or value=="first")
			or step=="first" and (value=="chair" or value=="second") or step=="second" and value=="first"
	end
	if value~="1" or f[field] then return false end
	if not f.muster then return id=="pleasure" and field=="muster" and f.staffStep=="second" end
	if not f.orders then
		return field=="ridge" and id=="kingPatrol" or field=="keepers" and id=="kingRelease"
			or field=="orders" and id=="pleasure" and f.ridge and f.keepers
	end
	if not f.neth then return id=="pleasure" and field=="neth" end
	if not f.kelvi then return id=="pleasure" and field=="kelvi" end
	if not f.benefit then return id=="pleasure" and field=="benefit" end
	if not f.winter then return id=="pleasure" and field=="winter" end
	return id=="pleasure" and field=="inheritance"
end

function P.report(f)
	local first,second=houses(f)
	return "The "..first.." sent the patrol order. The "..second.." sent the stool. Adra signed. Each house kept its claim while Adra, Neth and Kelvi kept command in turn.\n\nOtta found all twelve marks on the next winter's oil issue. Their names disappear from the record after that.\n\nTallis / Take me back to Adra's first sitting."
end

return P
