-- Fixed first Moraband collection. New expeditions must not move existing goals.
local C={groups={},items={},titles={}}
C.groups[#C.groups+1]={id="street",area="People of Moraband",jobs={
	{id="valley",label="The Ninth Name",main=true,quests={"appeal","stars","hand","road","ration","vey","record"}},
	{id="cargo",label="Nothing to Declare",main=false,quests={"cargo"}},
	{id="sky",label="The Sky Beneath His Feet",main=false,quests={"sky"}},
	{id="roost",label="A Bad Place to Stop",main=false,quests={"roost"}},
	{id="lesson",label="The Master's Place",main=false,quests={"lesson"}},
	{id="village",label="Dreshdae",main=true,quests={"water","census","shipment","sands","kettle","isolation"}},
	{id="class",label="The Last Class",main=true,quests={"acad_register","acad_dormitory","acad_exam","acad_loyalty","acad_favourite","acad_graduation"}},
}}
C.groups[#C.groups+1]={id="wild",area="Beyond the Outpost",jobs={
	{id="cave",label="Shyrack Cave",main=true,quests={"cave_roost","cave_predator","cave_feeding","cave_history","cave_specimen"}},
	{id="circuit",label="The Long Way Round",main=false,quests={"cave_circuit"}},
	{id="watchers",label="The Three Watchers",main=true,quests={"watch_west","watch_south","watch_east","watch_city","watch_march"}},
	{id="pin",label="A Pin Short",main=false,quests={"watch_pin"}},
	{id="house",label="The House of Silence",main=true,quests={"house_transfer","house_table","house_instructions","house_guest","house_return"}},
}}
C.groups[#C.groups+1]={id="archives",area="The Ministry Collections",jobs={
	{id="ford",label="The Red Ford",main=true,quests={"repo_stores","repo_bread","repo_counter","repo_loaf","repo_victor","repo_name"}},
	{id="forgery",label="An Excellent Forgery",main=false,quests={"repo_forgery"}},
	{id="courtesy",label="Professional Courtesy",main=false,quests={"repo_courtesy"}},
	{id="receiving",label="The Man in Receiving",main=false,quests={"repo_receiving"}},
	{id="disposal",label="Pending Disposal",main=false,quests={"repo_disposal"}},
	{id="expedition",label="The Previous Expedition",main=false,quests={"repo_expedition"}},
	{id="bird",label="Temple of XoXaan",main=true,quests={"xoxaan_bird","xoxaan_beds","xoxaan_trials","xoxaan_round","xoxaan_ward"}},
	{id="watch",label="First Watch",main=false,quests={"xoxaan_watch"}},
	{id="sling",label="A Dry Run",main=false,quests={"xoxaan_sling"}},
	{id="bell",label="Sith Reliquary",main=true,quests={"reliq_stands","reliq_gift","reliq_share","reliq_door","reliq_owner"}},
	{id="pack",label="This End Up",main=false,quests={"reliq_pack"}},
	{id="vigil",label="A Place in the Queue",main=false,quests={"reliq_vigil"}},
}}
C.groups[#C.groups+1]={id="kings",area="The Royal Tombs",jobs={
	{id="hord",label="Tomb of Tulak Hord",main=true,quests={"hord_weight","hord_stature","hord_defeats","hord_measure","hord_fifth"}},
	{id="ground",label="Dead Ground",main=false,quests={"hord_ground"}},
	{id="yield",label="I Yield",main=false,quests={"hord_yield"}},
	{id="sadow",label="Tomb of Naga Sadow",main=true,quests={"sadow_body","sadow_heavens","sadow_waters","sadow_prisoners","sadow_false","sadow_departure"}},
	{id="empty",label="An Empty Sky",main=false,quests={"sadow_empty"}},
	{id="ragnos",label="Tomb of Marka Ragnos",main=true,quests={"ragnos_rise","ragnos_family","ragnos_seal","ragnos_pleasure","ragnos_leave","ragnos_relief"}},
	{id="trays",label="After You",main=false,quests={"ragnos_trays"}},
}}
C.titles.street="Friend of Dreshdae"
C.titles.wild="Moraband Pathfinder"
C.titles.archives="Conservator of Antiquities"
C.titles.kings="Surveyor of the Dark Lords"
C.titles.valley="Archaeologist of Moraband"
C.titles.complete="Keeper of Forgotten Names"
C.items.valley={name="The Ninth Name - The Ninth Tally",lore="Eight cuts in a cast of a broken quarry tablet. Eight stones around it. Kess left the last space smooth.",requires="Finish For the Permanent Record.",back="street_list"}
C.items.cargo={name="Freight Scale",lore="The needle sticks at the weight of one very small stowaway.",requires="Finish Nothing to Declare.",back="street_list"}
C.items.sky={name="Bray's Sight",lore="A brass sight with a second notch filed into the underside.",requires="Finish The Sky Beneath His Feet.",back="street_list"}
C.items.roost={name="Wing over the Datum",lore="A field cast in green slate. Pale ribs trace a shyrack's shadow across the survey pins. Only the pins stayed put.",requires="Finish A Bad Place to Stop.",back="street_list"}
C.items.lesson={name="The Examiner's Broken Holocron",lore="An inert reconstruction of a Sith holocron. Omor left one face off to show the dummy crystal. Look past it and you can see every seat in the room.",requires="Finish The Master's Place.",back="street_list"}
C.items.village={name="Ula's Kettle",lore="A potter at the Seventh Cup copied every dent in the kettle. Ula insisted that the handle be put on straight this time.",requires="Finish The Price of Isolation.",back="street_list"}
C.items.class={name="The Last Class - Eight Places",lore="Eight cups stand on a school bench. On the underside Omor has drawn the way out.",requires="Finish Graduation.",back="street_list"}
C.items.badge_street={name="Expedition Badge - Hearth",lore="The three lights stand for the port, the village and the school. A display badge for People of Moraband.",requires="Complete the three main chains in People of Moraband.",back="street_list"}
C.items.cave={name="Shyrack in Flight",lore="A folded brass study of a shyrack leaving the nursery. Nara bent the wings herself.",requires="Finish The Last Specimen.",back="wild_list"}
C.items.circuit={name="Taelan's Survey Hammer",lore="A little cast hammer. The handle still has the twist that kept it from rolling away.",requires="Finish The Long Way Round.",back="wild_list"}
C.items.watchers={name="The Three Watchers - Roadside Sentinels",lore="A sandstone cast of three Sith guardians. Two look in towards the lintel. The third keeps watch over an empty road.",requires="Finish The Last Procession.",back="wild_list"}
C.items.pin={name="Tal's Hollow Spare",lore="A hollow pin from the repair bench. Its weight has been deducted from the radio.",requires="Finish A Pin Short.",back="wild_list"}
C.items.house={name="A Place at the Table",lore="A two-handled jug and two bowls in different glazes. Someone took the trouble to mend the nearer bowl. Den moved the other within reach.",requires="Finish Until He Returns.",back="wild_list"}
C.items.badge_wild={name="Expedition Badge - Compass",lore="The split needle shows the route home as well as the way out. A display badge for Beyond the Outpost.",requires="Complete the three main chains in Beyond the Outpost.",back="wild_list"}
C.items.ford={name="The Red Ford Mould",lore="Holl's clay teaching mould from the Repository galley. Follow the river across the break and the two impressions line up.",requires="Finish In the Emperor's Name.",back="archives_list"}
C.items.forgery={name="Talla's Practice Mask",lore="Verdigris has settled into the seams of this copy of a Sith funerary mask. Behind one ear, Talla left a thumbprint.",requires="Finish An Excellent Forgery.",back="archives_list"}
C.items.courtesy={name="The Parallel Tablets",lore="Talla Dey, Conservation - I cleared the dark school tablet from our duplicate stock. The pale one is a cast. Different hands, the same uneven line.",requires="Finish Professional Courtesy.",back="archives_list"}
C.items.receiving={name="Mett's Lantern",lore="A lantern from the drawing, made in miniature by the night shift.",requires="Finish The Man in Receiving.",back="archives_list"}
C.items.disposal={name="The Eighteen-Credit Stool",lore="A ludicrously expensive little copy of a perfectly ordinary stool.",requires="Finish Pending Disposal.",back="archives_list"}
C.items.expedition={name="Four Claims",lore="Four sealed cylinders stand in a rack made from the salvaged spool.",requires="Finish The Previous Expedition.",back="archives_list"}
C.items.bird={name="Ves's Brass Bird",lore="A workshop copy of the brass bird, complete with its little pump washer.",requires="Finish The Quiet Ward.",back="archives_list"}
C.items.watch={name="Six Good Counters",lore="The crew set aside six matching pieces for this travelling set.",requires="Finish First Watch.",back="archives_list"}
C.items.sling={name="The Folded Litter",lore="Two rails and a folded sling. A grain of sand rattles inside one of the end caps.",requires="Finish A Dry Run.",back="archives_list"}
C.items.bell={name="The Bell of Low Quay",lore="A modern desk bell cast to the scale of the messenger's hand. A small boat rests beneath it.",requires="Finish The Rightful Owner.",back="archives_list"}
C.items.pack={name="P4-K's Trial Skid",lore="The load sits level. The droid considers this its finest portrait.",requires="Finish This End Up.",back="archives_list"}
C.items.vigil={name="The Waiting Votives",lore="Talla Dey, Conservation - Four ancient clay figures released from the teaching stores. I made the pale one. Leave it room to join the line.",requires="Finish A Place in the Queue.",back="archives_list"}
C.items.badge_archives={name="Expedition Badge - Seal",lore="The impression of a seal survives in two halves, carefully reunited. A display badge for The Ministry Collections.",requires="Complete the three main chains in The Ministry Collections.",back="archives_list"}
C.items.hord={name="The Fifth Beat - The Bearer at Rest",lore="A basalt study of a seated Sith sword bearer. Brek set a practice blade between its hands, point down. The fifth place stays open.",requires="Finish The Fifth Beat.",back="kings_list"}
C.items.ground={name="The Second Lookout",lore="A field model of the lookout with two lenses set into fractured stone. The lower lens catches a pair of boots just below the lip.",requires="Finish Dead Ground.",back="kings_list"}
C.items.yield={name="The Surrendered Blade",lore="A broken practice sword with its grip still wound in crimson. The blunted edge faces inwards on a shard of slate.",requires="Finish I Yield.",back="kings_list"}
C.items.sadow={name="The Last Departure - Orrery",lore="A tabletop reconstruction of the moving sky. The little operators are visible through the rings.",requires="Finish The Last Departure.",back="kings_list"}
C.items.empty={name="The Fourth Cord",lore="A deep blue basin with a ring of pale stars in the glaze. Three handles are bare. A length of cord still hangs from the fourth.",requires="Finish An Empty Sky.",back="kings_list"}
C.items.ragnos={name="The Six Fires",lore="A potter's copy of a funerary lamp. Six blackened wicks share one reservoir. One was trimmed just before the watch changed.",requires="Finish Until Relieved.",back="kings_list"}
C.items.trays={name="Later's Passing Bay",lore="Two little carts on a single run. There is just enough room at the side for one to wait.",requires="Finish After You.",back="kings_list"}
C.items.badge_kings={name="Expedition Badge - Crown",lore="A circlet with three high points for the three royal surveys. A display badge for The Royal Tombs.",requires="Complete the three main chains in The Royal Tombs.",back="kings_list"}
C.items.archive={name="The Moraband Collection - Hall of Names",lore="A model of the Valley in the light of twelve lamps. CT-212 has left the doors open for tomorrow's visitors.",requires="Complete all 86 original Moraband quests.",back="index"}
return C
