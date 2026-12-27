-- The porter's sketch is the only public record. The extra place is
-- offered separately and all its pages go to the current visitor alone.
local Door=require("screenplays.moraband.reliquary_door")
local V={}

local function entrance(k) return k=="gate" or k=="p4" end
function V.open(k,f,add)
	if entrance(k) or Door.hall(k) then
		add(f.delivered and "A Place in the Queue - the clean copy." or "A Place in the Queue - the porter's sketch.","vCase")
	end
end

local function start(k,id,f,add)
	if id=="vCase" then
		if not entrance(k) and not Door.hall(k) then
			return "A Place in the Queue / Ask at the visitor case in 01 or the desk in 02. The sketch belongs to a Ministry porter's daughter."
		end
		add("Examine the sketch.","vLook")
		if not f.sketchJob then add("Help Sera label the places.","vStart","sketchJob") end
		if entrance(k) then add("Match the nearest keeper's robe.","vChip") end
		if not f.sketchJob then
			return "A Ministry porter left Sera a pencil sketch. Four people, four stone keepers. He swore he'd drawn five people. His daughter has asked for it back. Sera would like to label the places first."
		end
		if not f.viewpoint then return "Start beside the visitor case in 01. Match the chip on the nearest keeper to the drawing. Check which way the ochre lines run." end
		if not Door.hall(k) then return "Take the sheet through to 02. Use the plan of the gilded circle at the desk. The spare transmitter carries the same plan." end
		if not f.fifth then
			add("Put the card on the ring.","vCard")
			return "A card slides along the plan of the circle. Start at the foot of the steps. Move back along the queue until you can see what the porter saw."
		end
		add("Read the labels.","vClean")
		if f.stepped then add("Finish the letter.","vLetter")
		elseif f.unfolded then add("Decide where to look.","vTurn")
		elseif f.incident then add("Go back to the folded paper.","vResume")
		else add("Decide how to return the sketch.","vChoice") end
		return "The fifth label is in place. Sera has a clean sheet for the public file. Only the daughter will receive the original."
	end
	if id=="vLook" then
		add("Put the page back.","vCase")
		if entrance(k) then add("Check the stone fold.","vChip") end
		return "Four coats under four great robes. A little piece is missing from the hem of the nearest robe. Two ochre lines run out of the picture. Something grey smudges the lower edge."
	end
	if id=="vStart" and f.sketchJob then
		add("Examine the sketch.","vLook")
		add("Open the working copy.","vCase")
		return f.viewpoint and "Your viewpoint is marked. Take the copy to the gilded circle in 02." or "Sera clips a card to the corner. 'Start where he stood. The nearest keeper is just inside the entrance in 01.'"
	end
	if not entrance(k) then return end
	if id=="vChip" then
		add("Try the upper steps.","vHigh")
		add("Try the entrance beside the case.","vLow")
		return "At the bottom of the stone robe a chip interrupts the third fold. The gap in the drawing is just the same shape. Where was the porter standing?"
	end
	if id=="vHigh" then
		add("Try the other end.","vChip")
		return "The missing corner lines up, but the ochre lines spread apart towards the circle. In the drawing they run together."
	end
	if id=="vLow" then
		if f.viewpoint then add("Check the recorded viewpoint.","vView")
		else add("Mark the entrance as the viewpoint.","vView","viewpoint") end
		return "The chip falls between two folds, just above the nearer line. From here the two ochre strokes run together under the far keeper's foot."
	end
	if id=="vView" and f.viewpoint then
		add("Back to the visitor case.","vCase")
		return f.sketchJob and "Entrance marked. Follow the lines into 02 and take the card to the field desk." or "Viewpoint saved. The sketch is still Sera's to give out. Ask her for the job here or in 02."
	end
end

local ring={
	"First place. A woman stands on the step with her coat over one arm. Both her hands are full.",
	"Second place. A man carries a rolled blanket on his shoulder. One corner has come loose.",
	"Third place. A woman holds her hat against her knee. The keeper above her has lost a finger.",
	"Fourth place. A boy has turned to look straight out of the page. His eyes are level with the lower edge.",
	"End of the line. Just inside the border, a left hand holds a short pencil. The wrist runs off the page."
}

local function mark(id,f,add)
	if id=="vCard" or id=="vNext" or id=="vPrev" or id=="vReset" then
		local n=tonumber(f.card) or 1
		if n<5 then add("Move back one place.","vNext","card",tostring(n+1)) end
		if n>1 then
			add("Move towards the steps.","vPrev","card",tostring(n-1))
			add("Start at the step again.","vReset","card","1")
		end
		if n==5 then
			if f.cuff then add("Look at the back again.","vCuff")
			else add("Turn the sketch over.","vCuff","cuff") end
		else add("Stop here and count.","vShort") end
		return ring[n]
	end
	if id=="vShort" then
		add("Slide the card along the ring.","vCard")
		return "Four whole figures. The little card has another notch to pass before it reaches the edge of the drawing."
	end
	if id=="vCuff" and f.cuff then
		add("Count the places from here.","vCount")
		return "A grey thumbprint has soaked into the paper. Hold the page to the lamp. The print runs into a pencilled shirt cuff along the bottom edge. The pencil point is drawing the last line of that cuff."
	end
	if id=="vCount" and f.cuff then
		add("Four. Leave the last space empty.","vFour")
		add("Five. Count the man holding the pencil.","vFive")
		return "Four figures in front. A cuff, a thumb and a short pencil at the edge. How many people did the porter draw?"
	end
	if id=="vFour" then
		add("Count again.","vCount")
		return "Sera sets the pencil in your left hand. 'If I took a picture now, whose sleeve would that be?'"
	end
	if id=="vFive" and f.cuff then
		add("Label the fifth place 'Here'.","vChoice","fifth")
		return "The keeper's chipped robe is just behind your shoulder. The porter drew the four people ahead of him, then as much of himself as he could see."
	end
end

local function finish(id,f,add)
	if not f.incident then
		if id=="vChoice" then
			add("Return the page now.","vDone","delivered","ordinary")
			add("Stay for one more place.","vConfirm")
			add("Review the clean copy.","vClean")
			return "Four numbered places, then HERE beside the cuff. The work is complete. Sera holds out an envelope for the daughter. You can send the drawing now or wait a little longer."
		end
		if id=="vConfirm" then
			add("Return the sketch and leave now.","vDone","delivered","ordinary")
			add("Yes. Stay for the private encounter.","vPaper","incident")
			add("Decide later.","vCase")
			return "Staying starts a one-time, unexplained encounter in your own window. It adds no evidence or reward. You can leave now with the complete sketch. Do you want to stay?"
		end
		return
	end
	if not f.unfolded and not f.stepped then
		if id=="vPaper" or id=="vResume" then
			add("Unfold the paper.","vDrawing","unfolded")
			add("Put it down and finish the letter.","vLetter","stepped","leave")
			if id=="vResume" then return "A small square of paper is still folded in your hand." end
			return "The line moves up one place.\nA hand comes round from behind your elbow and gives you a little square of folded paper.\nOn the outside, in pencil, someone has written 'Would you mind keeping my place?'"
		end
	elseif not f.stepped then
		if id=="vDrawing" or id=="vTurn" then
			add("Look behind me.","vLetter","stepped","look")
			add("Step out of line.","vLetter","stepped","aside")
			if id=="vTurn" then return "You are at the end of the line, with the paper open." end
			return "A drawing of your back. The seam at your shoulder. A fold just above your belt. You are still waiting under the nearest keeper. The point of a pencil has gone through the paper where your heel touches the line."
		end
	elseif id=="vLetter" then
		add("Put the sketch away without mentioning it.","vDone","delivered","quiet")
		add("Tell the daughter in a private note.","vDone","delivered","tell")
		local endLine=f.stepped=="look" and "You turn round." or f.stepped=="aside" and "You step aside." or "You put the paper down."
		return endLine.." There is no one behind you. You have only the porter's original sketch. The clean copy is ready. Would you like to add anything to the daughter's envelope?"
	end
end

function V.page(k,id,f,add)
	if id:sub(1,1)~="v" then return end
	if id=="vClean" and f.fifth then
		add("Back to the sketch file.","vCase")
		return "Visitor file / Four places under the keepers. At the lower edge a left hand, a pencil and the edge of a cuff. Beside them, in a space just wide enough, HERE."
	end
	if f.delivered then
		if id=="vCase" or id=="vDone" then
			add("Read the daughter's message.","vThanks")
			add("Keep a clean copy in view.","vClean")
			return "The sketch has gone back to the family. Sera keeps the labelled copy in the visitor case. A message has arrived from the porter's daughter."
		end
		if id=="vThanks" then
			add("Look at her father's drawing.","vClean")
			return "Thank you for putting him back in the line. I used to sharpen those little pencils for him. I've got a whole box of pictures he drew at work. This is the first one I've ever seen of him working."
		end
		return
	end
	local body=start(k,id,f,add)
	if body then return body end
	if not Door.hall(k) or not f.sketchJob or not f.viewpoint then return end
	if f.fifth then return finish(id,f,add) end
	return mark(id,f,add)
end

function V.valid(k,f,flag,value,page)
	if f.delivered then return false end
	if flag=="sketchJob" then return (entrance(k) or Door.hall(k)) and page=="vCase" end
	if flag=="viewpoint" then return entrance(k) and page=="vLow" end
	if not Door.hall(k) or not f.sketchJob or not f.viewpoint then return false end
	if not f.fifth then
		if flag=="card" then
			local n=tonumber(value)
			return n and n>=1 and n<=5 and n==math.floor(n) and (page=="vCard" or page=="vNext" or page=="vPrev" or page=="vReset")
		end
		if flag=="cuff" then return f.card=="5" end
		return flag=="fifth" and page=="vFive" and f.cuff and f.card=="5"
	end
	if not f.incident then
		return (flag=="incident" and page=="vConfirm")
			or (flag=="delivered" and value=="ordinary" and (page=="vChoice" or page=="vConfirm"))
	end
	if flag=="unfolded" then return not f.stepped and (page=="vPaper" or page=="vResume") end
	if flag=="stepped" then
		if value=="leave" then return not f.unfolded and (page=="vPaper" or page=="vResume") end
		return f.unfolded and (value=="look" or value=="aside") and (page=="vDrawing" or page=="vTurn")
	end
	return flag=="delivered" and f.stepped and page=="vLetter" and (value=="tell" or value=="quiet")
end

return V
