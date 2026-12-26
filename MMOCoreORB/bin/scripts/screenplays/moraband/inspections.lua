-- Survey readers use ordinary list boxes. Rows lead to another plate or a named observation.
-- Each impression remains available even when the other site was visited first.
local plates = {}
local function page(key, text, rows)
	plates[key] = {text=text, rows=rows}
end

page("sadow", "A star curls along a broken edge. The sounding at the joint is hollow. Bray's drawing proposes a room behind the chart.", {
	{"Slip the depth strip down the joint.", "depth"},
	{"Skim the surface with the lamp.", "ridge"}})
page("depth", "The strip stops at a thumb's width. Just enough room for a clay ticket. One edge still carries a stepped seal, shift 18 and eight ration cuts.", {
	{"Rake light across the hollow.", "ridge"}})
page("ridge", "Raised strokes run backwards in the mortar. Something impressed them before the plaster set. A depth strip stops a thumb's width in.", {
	{"Reverse the reading with the cast.", "sadow_done"},
	{"Look for a way into the hidden room.", "depth"}})
page("sadow_done", "The cast fits the star. Shift 18. Eight portions, nine names. Iri and Vey both end with a hooked cut. The empty space held a work ticket.", {})

page("hord", "The causeway ends in a jagged lip. Taelan's survey camera has two views. Which one would preserve a line of writing?", {
	{"Study the exposed paving.", "claws"},
	{"Look under the break.", "under"}})
page("claws", "Long scratches run straight off the broken edge. A second set continues down the face. Claws. Look for stone out of the weather.", {
	{"Try the underside.", "under"}})
page("under", "A stepped seal. Shift 23. Eight cuts. The lost ticket left a reversed impression beneath the paving. Match the joint to the cast.", {
	{"Compare the last stroke with Daro's.", "hord_done"},
	{"Compare it with Iri's.", "hook"}})
page("hook", "Iri hooks the last stroke. Vey's runs off the edge this time. Who else ran out of room?", {
	{"Compare Daro's line.", "hord_done"}})
page("hord_done", "The coarse joint fits. Shift 23. Eight portions, nine names. The last stroke of Vey trails off the edge exactly as Daro's does.", {})

page("reliquary", "Four stone custodians face the processional road beneath a broken seal. From here they still shine.", {
	{"Step beyond the last spectator's view.", "reliquary_done"},
	{"Magnify the seal.", "scar"}})
page("scar", "A lever scar disappears beneath smooth plaster. A stepped stamp on the patch matches the one on the tickets.", {
	{"Follow the plaster round the side.", "reliquary_done"}})
page("reliquary_done", "The gilding stops where the procession lost sight of it. A pry scar lies under fresh plaster. Bex's impression reads, 'Finish all faces visible to the procession before the litter passes.'", {})

page("ragnos", "Two crowned guardians. Both lost their bronze fittings. One empty socket still shines.", {
	{"Check the sheltered socket.", "bare"},
	{"Look inside the shining socket.", "ragnos_done"}})
page("bare", "Bare stone. The pin tore a chip out as it came free. The socket on the road side has the same damage.", {
	{"Look inside the other socket.", "ragnos_done"}})
page("ragnos_done", "Gold leaf runs down into the torn socket on the road side. The sheltered socket is bare. In the new finish, one corner of a stepped seal.", {})
page("petitioner", "A figure kneels between the guardians, palm raised. You glance up. Two empty crowns. When you look back, the wind is filling two hollows in the dust.", {})
page("west", "The lever scar lies under plaster. Gold lines an empty pin socket. Which order fits the evidence at both monuments?", {
	{"Gilding, repairs, theft.", "scratch"},
	{"Theft, repairs, gilding.", "west_done"}})
page("scratch", "A thief working through fresh gold would cut it. Here the gold follows the scar all the way in.", {{"Try the sequence again.", "west"}})
page("west_done", "The tombs had already been robbed when the Sith paid to dress the fronts for a procession. The spectators saw new gold.", {})

page("pall", "Below the hooded figure, Omor's camera looks down on a mixing trough. A breath in the recording. Then Omor gives his name.", {
	{"Read the dry lip of the trough.", "pall_done"},
	{"Wash out the bottom.", "silt"}})
page("silt", "Layers of silt. Omor has marked the high water line. A piece of clay is caught just above it.", {{"Check the dry lip.", "pall_done"}})
page("pall_done", "A practice ticket. Shift 16. Nine portions. A split cup beside Vey, whose last stroke ends in two blunt cuts. A hand of their own.", {})

page("xoxaan", "Under the reaching hands, two fragments of an infirmary return are packed into a drain repair. One half bears a split cup.", {
	{"Align the writing first.", "misfit"},
	{"Join the stepped seal and the cup.", "xoxaan_done"}})
page("misfit", "The lines match. The cup has three handles. Try the broken edges instead.", {{"Join the seal.", "xoxaan_done"}})
page("xoxaan_done", "The cup and the stepped seal fit. '17. Crush injury. Died before water issue. Bowl returned.' A death on the repair crew.", {})
page("east", "Vey's split cup occurs on the ninth ration and the infirmary return. On the next shift the count is eight. What became of Vey?", {
	{"Transferred to a second crew.", "bowl"},
	{"Died on shift 17.", "east_done"},
	{"Still drawing a ninth ration.", "bowl"}})
page("bowl", "The infirmary returned the dead worker's bowl. Its split-cup mark is the one beside Vey on shift 16.", {{"Compare the counts again.", "east"}})
page("east_done", "Vey died before the water issue on shift 17. The count fell to eight. The crew continued to write nine names.", {})

page("bane", "The stone helm looks over two thresholds. One continues into its jamb. The other carries an inverted strip of plaster.", {
	{"Inspect the continuous stone.", "jamb"},
	{"Follow the exposed seam on the offcut.", "offcut"}})
page("jamb", "No joint. No ticket. Reltha suggests looking for something older than the doorway.", {{"Try the other threshold.", "offcut"}})
page("offcut", "On an older stone reused in the paving, a loose ticket shows both faces. Shift 24. Eight portions. Vey now ends in Kela's shallow notch. Three different hands since the death.", {
	{"Someone wanted extra rations.", "count"},
	{"They took turns signing for Vey.", "roll"}})
page("count", "There would be a ninth ration cut. None of the later tickets has one.", {{"Look again.", "offcut"}})
page("roll", "The names went into the wet wall where no lord would ever see them. Eight workers kept a place for a ninth. In the silence under the helm you hear someone draw breath.", {
	{"Read the eight names.", "read"},
	{"Listen without speaking.", "listen"},
	{"Close the record in silence.", "quiet"}})
page("read", "A file of shadows crosses the threshold. Their shoulders dip together under an invisible load. Iri. Daro. Nem. Sava. Orun. Tir. Esh. Kela. One voice answers each time.", {{"Vey.", "here"}})
page("listen", "Shoulders dip under an invisible load. Someone calls Iri, Daro, Nem, Sava, Orun, Tir, Esh and Kela. Eight voices answer in turn. The caller draws breath.", {{"Wait for the last name.", "here"}})
page("here", "Vey.\n\nAll eight voices answer together. 'Here.'\n\nThe shadows pass. Stone, dust and an empty road. Decide where the names belong.", {})
page("quiet", "You close the record. The breath fades. The ticket remains just as it was. Decide where the names belong.", {})

page("freight", "Three cases. The loader left the unused filters beside the power droid. Something is ticking. Something else is scraping.", {
	{"Follow the ticking.", "tick"},
	{"Listen along the seams.", "seams"}})
page("tick", "The ticking follows the power droid as the loader shifts it. The scraping stays with the cases.", {{"Listen again.", "seams"}})
page("seams", "A soft scraping under the lid marked UNUSED FILTERS. The other cases have new lining.", {
	{"Isolate the filters.", "freight_done"}, {"Check the droid again.", "tick"}})
page("freight_done", "The new filters are sitting on old felt. The felt is moving. Take the case number to the stores clerk.", {})

page("sky", "Two guide stars at the edge of Sadow's chart. The joins run upside down from the road. Which way should the drawing face?", {
	{"Hold it along the entrance axis.", "axis"},
	{"Lie back as if carried feet first.", "stars"}})
page("axis", "Both stars disappear behind the lintel. Try looking up from below it.", {{"Take the bearer's view.", "stars"}})
page("stars", "From a bier carried feet first the two stars bracket the strip of sky above the departing bearers. What will you tell Bray?", {
	{"A funerary sky.", "funeral"}, {"An alignment. Purpose unknown.", "uncertain"}})
page("funeral", "Your annotation reads 'A funerary sky'. Tell Bray. Whether anyone made that last journey is another question.", {})
page("uncertain", "You mark both stars and leave the purpose open. Take the alignment back to Bray.", {})

page("roost", "The old and new profiles of the stone hands coincide. The dark edge has moved. The lee side is white with droppings.", {
	{"Check the opposite edge.", "wings"}})
page("wings", "Claw marks. Grit spills across the recording and a line of shyracks peels away from the stone. Where should the crew stop?", {
	{"In the shade under the hands.", "fallout"}, {"Out on the bare spur.", "roost_done"}})
page("fallout", "The last frame shows the surveyor scraping something off the lens.", {{"Try another spot.", "wings"}})
page("roost_done", "The shade moves with the roost. The bare spur offers a clear view. Tell the orderly.", {})

page("lesson", "Omor's reconstruction of an Academy classroom. A worn threshold, two benches, a raised platform and a slit near the exit. Call the class to order.", {
	{"Stand on the platform.", "platform"},
	{"Look through the observation cut.", "master"}})
page("platform", "Only an echo. Behind a column one pupil could hide from you.", {{"Check the slit by the exit.", "master"}})
page("master", "Every seat is visible. Even the one on the platform. A whisper comes from the other side of the closed approach. 'Is he still there?'", {
	{"Yes.", "respond"}, {"Step away quietly.", "leave"}})
page("respond", "The whisper stops mid-breath. Perhaps the teacher was being examined. Take the labelled plan back to Omor.", {})
page("leave", "You leave the question hanging in the empty room. Ask Omor who was being examined.", {})
return plates
