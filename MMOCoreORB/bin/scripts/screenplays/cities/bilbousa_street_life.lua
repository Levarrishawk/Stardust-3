-- The city's ambient cast. Positions are X, height, Y, heading in world or cell space.
-- Each line gives a cast index, speech and an optional animation.
BilbousaStreetLife = ScreenPlay:new {
	numberOfActs = 1,
	screenplayName = "BilbousaStreetLife"
}
registerScreenPlay("BilbousaStreetLife", true)

local groups = {
	-- Follow the stolen tug Tin Finch from the cargo stacks to the guild and garage.
	cargo = {
		cell = 0, district = "port",
		cast = {
			{"captain", "Vek Taro (Pirate Captain)", -748.1, 80, 1706.1, 94, "npc_accusing"},
			{"pilot", "Rissa (Pirate Pilot)", -745.4, 80, 1705.5, -78, "conversation"},
			{"rigger", "Teb (Pirate Rigger)", -746.4, 80, 1708, -158, "npc_worried"}
		},
		scenes = {
			{{1, "I sent you out for the payroll. Where is it?"},
			 {2, "Still in the safe. We took the tug it was bolted to.", "shrug_hands"},
			 {3, "Keep your voice down. That's the tug captain over there."}},
			{{3, "The Tin Finch is still broadcasting her name.", "check_wrist_device"},
			 {1, "I paid a man to change it."},
			 {2, "He changed the paint."}},
			{{2, "We're short a gunner."},
			 {1, "Check the cantina."},
			 {3, "That's where we lost her."}}
		}
	},
	tolls = {
		cell = 0, district = "port",
		cast = {
			{"hutt", "Zelbo the Hutt (Dockmaster)", -737.5, 80, 1663.1, 36, "neutral"},
			{"hauler", "Freight Skipper", -736.7, 80, 1667.1, 169, "npc_accusing"},
			{"clerk", "Landing Fee Clerk", -733.8, 80, 1664.7, -75, "conversation"}
		},
		scenes = {
			{{2, "I paid for a landing berth."},
			 {1, "And a lovely landing it was. Does he intend to take off?", "laugh_cackle"},
			 {3, "I'll get the other book."}},
			{{3, "Six hours on the apron. Half a day, then?", "check_wrist_device"},
			 {1, "He cast a shadow on the next berth. Two half days."}},
			{{2, "Your boys broke the seal on my hold.", "point_accusingly"},
			 {1, "Then you'll need a new seal. How many would you like?"}}
		}
	},
	salvage = {
		cell = 0,
		cast = {
			{"buyer", "Ulbenn the Hutt (Salvage Dealer)", -805.1, 80, 1638.7, 19, "neutral"},
			{"purser", "Kett (Pirate Quartermaster)", -803.3, 80, 1644, -161, "conversation"}
		},
		scenes = {
			{{2, "We brought you twelve crates. You paid us for nine.", "check_wrist_device"},
			 {1, "Nine arrived. I watched my men unload them."},
			 {2, "I watched your men too."}},
			{{1, "I can give you more if the owner is dead."},
			 {2, "He's very much alive."},
			 {1, "Pity. Come back tomorrow.", "shrug_shoulders"}}
		}
	},
	exchange = {
		cell = 0, district = "bank",
		cast = {
			{"lender", "Gorru the Hutt (Moneylender)", -758.6, 80.528, 1570, -25, "neutral"},
			{"debtor", "Seli (Indebted Forewoman)", -761.2, 80.528, 1572.4, 130, "npc_worried"},
			{"fixer", "Gorru's Accounts Slicer", -757.7, 80.528, 1573.7, -149, "conversation"}
		},
		scenes = {
			{{2, "That's the last payment. Give me back the deed."},
			 {1, "Of course. The vault opens at dawn."},
			 {3, "Another night's interest, then.", "check_wrist_device"}},
			{{3, "The mill's worth twice what she owes."},
			 {1, "Offer her enough to keep it running until we own it.", "nod_head_once"}},
			{{2, "My father paid this off before I was born."},
			 {1, "Your father paid his half."}}
		}
	},
	foodcart = {
		cell = 0, district = "bank",
		cast = {
			{"bookie", "Sskan (Circuit Bookie)", -801.7, 80, 1559.7, -29, "conversation"},
			{"shill", "Track Shill", -803.5, 80, 1563, 151, "happy"}
		},
		scenes = {
			{{2, "Who am I cheering for today?"},
			 {1, "The red skiff. Loud enough for the tourists to hear.", "beckon"}},
			{{1, "What happened at the western turn?"},
			 {2, "He took it clean."},
			 {1, "I want my money back from that mechanic.", "shake_head_no"}}
		}
	},
	guild = {
		cell = 0,
		cast = {
			{"tracker", "Kessk (Bounty Hunter)", -928, 80, 1572, 94, "neutral"},
			{"hunter", "Jora Tann (Bounty Hunter)", -925.4, 80, 1571.3, -67, "npc_accusing"},
			{"spotter", "Warrant Forger", -926.1, 80, 1574, -166, "conversation"}
		},
		scenes = {
			{{3, "Which one of you has the warrant for the Tin Finch?", "check_wrist_device"},
			 {1, "I do."}, {2, "So do I."}},
			{{2, "How much for a face to go with this name?"},
			 {3, "A face is cheap. The right face costs extra.", "shrug_shoulders"}},
			{{1, "Your quarry's in a booth at the cantina."},
			 {2, "Then why are you here?"},
			 {1, "Waiting for him to finish hiring you."}}
		}
	},
	quarters = {
		cell = 0,
		cast = {
			{"boss", "Yorssk (Slaver)", -909.1, 80, 1637.5, 117, "npc_accusing"},
			{"loader", "Olan (Enslaved Porter)", -906.5, 80, 1635.7, -48, "angry"},
			{"fitter", "Nub (Enslaved Mechanic)", -906.2, 80, 1638.1, -105, "npc_worried"}
		},
		scenes = {
			{{1, "That lift was working yesterday.", "point_accusingly"},
			 {3, "It needs a pin."},
			 {2, "You sold the spares."}},
			{{2, "He's counting us again."},
			 {3, "Switch places with me when he turns.", "whisper"}},
			{{1, "Where's the rest of the shift?"},
			 {2, "Still at the refinery."},
			 {3, "You can go in there and check the seals yourself."}}
		}
	},
	auction = {
		cell = 0, district = "market",
		cast = {
			{"broker", "Kavru the Hutt (Slave Broker)", -765, 80, 1492.2, 180, "neutral"},
			{"slaver", "Trandoshan Slaver", -760.8, 80, 1487.4, -41, "conversation"},
			{"overseer", "Refinery Slaver", -769.2, 80, 1487.4, 41, "angry"},
			{"mechanic", "Tobb (Enslaved Mechanic)", -765, 80, 1489.1, 180, "conversation"},
			{"porter", "Dav (Enslaved Porter)", -765, 80, 1485.7, 0, "neutral"}
		},
		scenes = {
			{{2, "The refinery wants six. I've got a bid for ten."},
			 {1, "Tell each foreman he's been outbid.", "laugh_cackle"}},
			{{3, "I paid you for a crew that could work nights."},
			 {1, "You paid for the crew. Lamps cost extra."}},
			{{2, "You charged both of us a broker's fee.", "point_accusingly"},
			 {1, "You both used the broker."}},
			{{4, "I need a pin about this long."},
			 {5, "Here. The lift can wait.", "nod_head_once"}}
		}
	},
	pen = {
		cell = 0, district = "market",
		cast = {
			{"miner", "Dena (Enslaved Miner)", -762, 80, 1498, -63, "npc_worried"},
			{"weaver", "Nima (Enslaved Weaver)", -764, 80, 1499, 117, "npc_consoling"},
			{"cook", "Pell (Enslaved Cook)", -771, 80, 1507, 76, "neutral"},
			{"driver", "Ree (Enslaved Driver)", -767, 80, 1508, -104, "angry"}
		},
		scenes = {
			{{1, "Do you remember the way back to the river?"},
			 {2, "I stitched every turn into this hem.", "whisper"}},
			{{3, "Eat half. Save the rest for the night shift."},
			 {4, "You said that yesterday. When did you eat?"}},
			{{4, "When the third bell rings, watch the lights on the avenue."},
			 {3, "What am I looking for?"},
			 {4, "Dark."}}
		}
	},
	spice = {
		cell = 0,
		cast = {
			{"courier", "Spice Runner", -720.1, 80, 1623.8, -102, "npc_worried"},
			{"fence", "Backstreet Fence", -723.5, 80, 1623.1, 78, "conversation"}
		},
		scenes = {
			{{1, "They're opening spice tins at the port."},
			 {2, "Good thing you brought me tea."}},
			{{2, "These seals are warm.", "rub_chin_thoughtful"},
			 {1, "Then stop holding them."}}
		}
	},
	garage = {
		cell = 0,
		cast = {
			{"scrapper", "Bay Six Scrapper", -875.5, 80, 1434.3, 35, "conversation"},
			{"raider", "Nikto Pirate", -874.3, 80, 1436, -145, "npc_worried"}
		},
		scenes = {
			{{2, "Can you get a safe off the deck of a tug?"},
			 {1, "How fond are you of the deck?"}},
			{{1, "I painted over Tin Finch twice already."},
			 {2, "Try the underside this time.", "shake_head_no"}}
		}
	},
	bazaar = {
		cell = 0, district = "market",
		cast = {
			{"thief", "Bazaar Pickpocket", -797, 80, 1458.6, -55, "conversation"},
			{"lookout", "Gran Lookout", -799, 80, 1460, 125, "neutral"}
		},
		scenes = {
			{{2, "Two guards on the avenue."},
			 {1, "Which one's got the key?", "rub_chin_thoughtful"}},
			{{1, "That purse had a hole in it."},
			 {2, "I know. I've been following him since the bank."}}
		}
	},
	alley = {
		cell = 0,
		cast = {
			{"chaser", "Venn (Bounty Hunter)", -676, 80, 1427.2, 29, "neutral"},
			{"slicer", "Cloner Records Slicer", -674.3, 80, 1430.2, -151, "npc_worried"}
		},
		scenes = {
			{{1, "Your file says he died last week."},
			 {2, "He did. He's been in twice since.", "check_wrist_device"}},
			{{2, "I can sell you his new face."},
			 {1, "Keep it. He still walks with a limp."}}
		}
	},
	cantina = {
		building = 390000018, cell = 390000021,
		cast = {
			{"gunner", "Skye (Pirate Gunner)", 14.2, -0.9, -4.8, 67, "npc_sitting_chair"},
			{"seeker", "Vaak Tor (Bounty Hunter)", 14.7, -0.9, -3, 147, "npc_sitting_chair"},
			{"dealer", "Stolen Goods Dealer", 16.5, -0.9, -4.8, 320, "npc_sitting_chair"}
		},
		scenes = {
			{{1, "If Taro comes in, you haven't seen me."},
			 {2, "Taro paid me to find you."},
			 {3, "Let her finish her drink. It's on his tab."}},
			{{3, "I can move the cargo. Who do I pay?"},
			 {1, "Depends. Who's captain when you get there?"}},
			{{2, "You're sitting on my blaster."},
			 {1, "Then we'll both stay for another round."}}
		}
	},
	hotel = {
		building = 390000074, cell = 390000080,
		cast = {
			{"oddsman", "House Bookmaker", -18.9, 1, 0.4, 125, "conversation"},
			{"morru", "Morru the Hutt (Silent Partner)", -15.8, 1, -1.8, -55, "neutral"}
		},
		scenes = {
			{{1, "The red skiff came in last."},
			 {2, "Good. Buy it before the owner sobers up."}},
			{{1, "Your suite is ready. Shall I send up the winnings?"},
			 {2, "Leave them here. I want the losers to see the pile.", "laugh_cackle"}},
			{{1, "The refinery missed another payment."},
			 {2, "How unfortunate. Send them flowers."}},
			{{1, "What happens if they figure it out?"},
			 {2, "Then I shall offer them a job."}}
		}
	}
}

-- Stop scenes always have two speakers. Slot 1 is the walker and slot 2 is their contact.
-- The food cart and bazaar share the same quiet periods as the conversations at home.
local stopTalks = {
	manifest = {
		walker = 1, partner = "dockhand", template = "patron_ishitib", room = groups.cantina, district = "dockhand", seated = true,
		scenes = {
			{{1, "You signed the Tin Finch out of berth six.", "check_wrist_device"},
			 {2, "I signed for the tow cable. The tug was still tied to it."},
			 {1, "Who cut the cable?"}},
			{{1, "How did a stolen tug clear the port guns?"},
			 {2, "Same way yours did. A green lamp and a receipt."},
			 {1, "I'd like to see that receipt."}},
			{{1, "Who took the Tin Finch off your shift?"},
			 {2, "A Weequay in a captain's coat. I thought he worked for you."},
			 {1, "What made you think that?"}}
		}
	},
	receiver = {
		walker = 1, partner = "cantina:3", template = "bilbousa_dealer", room = groups.cantina, district = "receiver", seated = true,
		scenes = {
			{{1, "You offered me a tug engine this morning. Read me the serial."},
			 {2, "You'll have to wait. The paint's still wet."},
			 {1, "I'll start with the name on the hull."}},
			{{1, "Who's buying the safe off the Tin Finch?"},
			 {2, "Nobody. They can't get it through the hatch."},
			 {1, "You measured it?"}},
			{{1, "The Finch was carrying refinery wages."},
			 {2, "Then try the man who bought this table a round."},
			 {1, "The Weequay or his pilot?"}}
		}
	},
	eyewitness = {
		walker = 1, partner = "dockhand", template = "patron_ishitib", room = groups.cantina, district = "dockhand", seated = true,
		scenes = {
			{{1, "Did you get a look at the pilot who stole the Tin Finch?"},
			 {2, "Green skin. Burn on her sleeve. Flew it out backwards."},
			 {1, "Rissa. She always did hate turning that thing around."}},
			{{1, "Where was the tug headed?"},
			 {2, "Downriver. I heard the port drive knocking all the way here."},
			 {1, "The Tin Finch has two new drives.", "shake_head_no"}},
			{{1, "Your log says the Finch left empty.", "check_wrist_device"},
			 {2, "That's what the pilot paid me to write."},
			 {1, "What would it cost to get the first copy?"}}
		}
	},
	rival = {
		walker = 1, partner = "cantina:2", template = "bilbousa_seeker", room = groups.cantina, district = "rival", seated = true,
		scenes = {
			{{1, "Vaak, did you see who handed Skye the tug keys?"},
			 {2, "I did. Half the bounty and I'll point."},
			 {1, "You're already looking right at them."}},
			{{1, "Who put a second bounty on the Tin Finch?"},
			 {2, "The crew. They want the first hunter found."},
			 {1, "I was the first hunter."}},
			{{1, "Why are you drinking with the gunner from a stolen tug?"},
			 {2, "She knows where they hid it."},
			 {1, "So do I. I want the pilot."}}
		}
	},
	entrance = {
		walker = 1, partner = "regular", template = "patron", room = groups.cantina, district = "entrance",
		scenes = {
			{{1, "Seen our gunner? Answers to Skye."},
			 {2, "She answered to 'Captain' when she got here."},
			 {1, "That was quick.", "shake_head_no"}},
			{{1, "A woman came in here with a ship's pay chest."},
			 {2, "You mean the woman who bought the house a round?"},
			 {1, "How many people were here?", "check_wrist_device"}},
			{{1, "I'm looking for Skye. She's about this tall."},
			 {2, "You and half the Guild. Try the dance floor."},
			 {1, "Who's the other half looking for?"}}
		}
	},
	floor = {
		walker = 2, partner = "dancer", template = "patron", room = groups.cantina, district = "floor",
		scenes = {
			{{1, "Was Skye out here dancing?"},
			 {2, "Till the band played the song about the sinking tug."},
			 {1, "That one's about us.", "shrug_hands"}},
			{{1, "Our gunner owes me a drink. Seen her?"},
			 {2, "Try the bar. She's got a tab under some poor fool's name."},
			 {1, "I brought him with me."}},
			{{1, "Who was Skye talking to?"},
			 {2, "A hunter. Kept showing her a little blue puck."},
			 {1, "Tell me you saw whose face was on it.", "check_wrist_device"}}
		}
	},
	bar = {
		walker = 1, partner = "barkeep", template = "bartender", room = groups.cantina, district = "bar",
		scenes = {
			{{1, "Two ales. Seen Skye tonight?"},
			 {2, "South booth. She said you'd be good for the last six."},
			 {1, "Glasses or bottles?"}},
			{{1, "Two shots of the local stuff. Which way did my gunner go?"},
			 {2, "Booth by the stage. Give that a second before you swallow."},
			 {1, "Now you tell me."}},
			{{1, "A pair of Ruby Bliels. Put them on Skye's tab."},
			 {2, "See her over there? She just put the whole booth on yours."},
			 {1, "Leave the bottle."}}
		}
	},
	gunner = {
		walker = 1, partner = "cantina:1", template = "bilbousa_gunner", room = groups.cantina, district = "gunner", seated = true,
		scenes = {
			{{1, "There you are, Skye. We're lifting off."},
			 {2, "You still owe me two weeks. I'll be here when you have it."},
			 {1, "Rissa, let's see if Teb got that safe open."}},
			{{1, "Skye, why is there a bounty hunter at your table?"},
			 {2, "I'm buying you a head start. Use it."},
			 {1, "Back to the ship, Rissa. Walk.", "nod_head_once"}},
			{{1, "Skye! Who's watching the guns?"},
			 {2, "I sold them to get the docking clamps off. Go check."},
			 {1, "Rissa, we're going back to the port. Now."}}
		}
	},
	door = {
		walker = 1, partner = "cargo:2", template = "bilbousa_pilot", district = "door",
		scenes = {
			{{1, "Hear that? Skye does a fair impression of the dockmaster."},
			 {2, "That's you she's doing, Captain."},
			 {1, "I don't sound a thing like that.", "shake_head_no"}},
			{{1, "Go in and get our gunner."},
			 {2, "The barman wants you to settle up first."},
			 {1, "How much for a new gunner?", "shrug_shoulders"}},
			{{2, "See the boots under that table? Guild issue."},
			 {1, "How many pairs?"},
			 {2, "Three. And Skye's buying the drinks.", "check_wrist_device"}}
		}
	},
	tip = {
		walker = 1, partner = "foodcart:2", template = "bilbousa_shill", district = "bank",
		scenes = {
			{{1, "Who put five thousand on the red skiff?", "check_wrist_device"},
			 {2, "You got a warrant or a wager?"},
			 {1, "A warrant. Put me down for fifty."}},
			{{1, "Recognize the pilot of the Tin Finch?"},
			 {2, "Show me the other side of that datapad."},
			 {1, "The side with the reward on it?", "shake_head_no"}},
			{{1, "Where did the Rodian go after the race?"},
			 {2, "She went to collect."},
			 {1, "Her skiff sank on the first turn."}}
		}
	},
	witness = {
		walker = 1, partner = "witness", template = "commoner_fat", district = "cloner",
		scenes = {
			{{1, "Man with a limp. Did he come out of the cloner?"},
			 {2, "He walked fine until he saw you."},
			 {1, "Which way did he run?", "point_accusingly"}},
			{{1, "You signed for a parcel here this morning.", "check_wrist_device"},
			 {2, "Just a pair of boots. One heel built up about this much."},
			 {1, "Who picked them up?"}},
			{{1, "How often do you see this face?"},
			 {2, "Every time the refinery whistle blows."},
			 {1, "Then I'll wait."}}
		}
	},
	east = {
		walker = 3, partner = "eastVendor", template = "vendor", district = "market",
		scenes = {
			{{1, "Two water tins. I'll give you six for the pair."},
			 {2, "Eight. The seals are new."},
			 {1, "Seven, and you fill them."}},
			{{1, "What will you take for the whole crate of filters?"},
			 {2, "Twenty now. Thirty if I have to collect from Kavru."},
			 {1, "Put it on Kavru's account.", "nod_head_once"}},
			{{1, "Those ration bars were half a credit yesterday."},
			 {2, "Yesterday the barge was still afloat."},
			 {1, "A credit each. Throw in the dented ones."}}
		}
	},
	west = {
		walker = 2, partner = "westVendor", template = "vendor", district = "market",
		scenes = {
			{{1, "Two shifts at the loading dock. Forty a head."},
			 {2, "Thirty, and I feed them."},
			 {1, "Thirty-five. You bring them back by the third bell."}},
			{{1, "The small one can fix that lift."},
			 {2, "Five credits if it runs."},
			 {1, "Ten. He's the one who built it.", "point_accusingly"}},
			{{1, "How much of my fee are you keeping this time?"},
			 {2, "A tenth for the stall. A tenth for the Hutt."},
			 {1, "Kavru owns the stall.", "shake_head_no"}}
		}
	}
}

-- Only a hunter actually waiting by the booth can stop the departing crew.
-- Speakers are the hunter, Taro and Rissa, in that order.
local warrant = {
	scenes = {
		{{1, "Taro. Rissa. Where's the Tin Finch?", "check_wrist_device"},
		 {2, "Ask the harbor master. We brought her back."},
		 {3, "You said we were going to bring her back."},
		 {1, "Funny. He's the one paying me to find her."}},
		{{1, "The dockhand picked you out, Rissa."},
		 {3, "From the dock? I was wearing a flight helmet."},
		 {2, "She means whoever was flying that tug."},
		 {1, "I hadn't mentioned a tug."}},
		{{1, "I've got a warrant for the captain of the Tin Finch."},
		 {2, "Good. He owes me a tow."},
		 {3, "Taro, take his coat off."},
		 {1, "Start with the keys in the pocket."}}
	}
}

-- X, Y, formation heading, optional stop in seconds and conversation key. All legs stay on the outdoor paving.
-- Offsets are metres to the right and ahead of the centre, indexed by cast slot.
local routes = {
	cargo = {
		-- The rigger guards the stacks. The captain and pilot stop outside the cantina's west door.
		offsets = {[1] = {1.5, 0}, [2] = {-1.5, 0}},
		points = {
			{-747.5, 1687, 180}, {-747.5, 1661, 180}, {-747.5, 1635, 180},
			{-745, 1614, 155}, {-730, 1597, 125}, {-715, 1586, 120},
			{-702, 1574, 90, 23, "door"}
		}
	},
	guild = {
		-- Kessk passes the salon and checks the bank's food cart.
		offsets = {[1] = {0, 0}},
		points = {
			{-929.5, 1581, 0}, {-916, 1586, 70}, {-893, 1584, 90}, {-866, 1583, 90},
			{-843, 1582, 90}, {-819, 1579, 110}, {-806.5, 1565, 125, 15, "tip"},
			{-813, 1556, -120}, {-841, 1555, -90}, {-868, 1556, -90},
			{-881, 1571, -40, 5}, {-905, 1578, -90}, {-918, 1582, -105}, {-929.5, 1581, -150}
		}
	},
	alley = {
		-- Venn watches the cloner and searches the streets south of the cantina.
		offsets = {[1] = {0, 0}},
		points = {
			{-678, 1436, 0}, {-667, 1444, 30}, {-644, 1455, 90, 8}, {-642, 1477, 0},
			{-645, 1500, 0}, {-643, 1523, 0}, {-661, 1531, -60, 7},
			{-670, 1512, 180}, {-673.9, 1491.8, -90, 15, "witness"}, {-669, 1463, 180}, {-665, 1432, -150}, {-668, 1426, -100}
		}
	},
	auction = {
		-- One slaver ahead, one behind. Round both rows of stalls without entering the sealed pen.
		offsets = {[2] = {0, 4.2}, [3] = {0, -4.2}, [4] = {-1.7, 0}, [5] = {1.7, 0}},
		points = {
			{-751, 1487.4, 90}, {-744, 1485.5, 135}, {-738.5, 1477, -158, 15, "east"}, {-747.5, 1470, 180},
			{-747.5, 1460, 180}, {-747.5, 1442, 180}, {-746, 1433, 180}, {-749, 1426, -135},
			{-758, 1424, -90}, {-766, 1427, -90, 5}, {-782, 1427, -90},
			{-791, 1431, -45}, {-798, 1441.7, -22, 15, "west"}, {-793, 1458, 0},
			{-793, 1476, 0}, {-790, 1484, 45}, {-781, 1487.4, 90}
		}
	}
}

-- The two pirates queue at the narrow street door. Rissa follows one waypoint
-- behind Taro on the way in and leads on the way out. Each row is cell, X, Y, height.
local front, vestibule, hall = 390000019, 390000020, groups.cantina.cell
local aisle = {
	{0, -698.3, 1577.5, 80}, {0, -694.9, 1575.3, 80},
	{front, 45.65, -1.65, 0.105}, {front, 42.6, 0.55, 0.105}, {front, 39.4, 0.9, 0.105},
	{vestibule, 36, -0.75, 0.105}, {vestibule, 32.75, -0.85, 0.105}, {vestibule, 29.55, 0.2, 0.105},
	{hall, 26.8, 0, -0.162}, {hall, 23.35, 0.35, -0.895}, {hall, 19.2, 1.25, -0.895},
	{hall, 17.5, 1.55, -0.895}, {hall, 15, 1.55, -0.895}, {hall, 12.65, 0.35, -0.895},
	{hall, 12.6, -2.55, -0.895}, {hall, 10, -3.65, -0.895}, {hall, 7.3, -3.45, -0.895},
	{hall, 4.9, -2, -0.895}, {hall, 1.1, -1, -0.895}, {hall, -2.5, -0.55, -0.895},
	{hall, -5.9, -1.2, -0.895}, {hall, -5.9, 1.15, -0.895}
}

local approach = routes.cargo.points
local door = #approach
local function inside(i, heading, duration, talk)
	approach[#approach + 1] = {crew = {aisle[i], aisle[i - 1]}, [3] = heading, [4] = duration, [5] = talk}
end

local clearDoor, atBar
for i = 2, #aisle do
	if i == 11 then
		inside(i, 0, 15, "entrance")
		clearDoor = #approach
	elseif i == 17 then inside(i, 180, 15, "floor")
	elseif i == #aisle then
		inside(i, -90, 25, "bar")
		atBar = #approach
	else inside(i) end
end
local challenge
for i = #aisle - 1, 2, -1 do
	if i == 14 then challenge = #approach + 1 end
	if i == 15 then inside(i, 145, 18, "gunner")
	else inside(i) end
end

-- Regroup on the street without repeating the doorstep conversation.
local exit = #approach + 1
approach[exit] = {approach[door][1], approach[door][2], approach[door][3]}
for i = door - 1, 1, -1 do approach[#approach + 1] = approach[i] end

-- Both hunters take a spur after the seventh street stop. They share the west
-- entrance with the pirates but step out of the aisle to question witnesses.
local function addInvestigation(route, street, first, second, other)
	local original = route.points
	local points = {}
	for i = 1, 7 do points[i] = original[i] end
	for _, point in ipairs(street) do points[#points + 1] = point end
	route.gate, route.other = #points, other
	points[#points + 1] = {-701, 1570.5}
	for i = 2, 9 do points[#points + 1] = {crew = {aisle[i]}} end
	local tablePost = {hall, 23.4, -2.35, -0.895}
	points[#points + 1] = {crew = {tablePost}, [3] = -12, [4] = 23, [5] = first}
	points[#points + 1] = {crew = {{hall, 18.15, -1.7, -0.895}}, [3] = -135, [4] = 23, [5] = second}
	route.watch = #points
	points[#points + 1] = {crew = {tablePost}}
	for i = route.watch - 2, 8, -1 do points[#points + 1] = points[i] end
	route.back = route.watch + (route.watch - route.gate)
	points[#points + 1] = {original[7][1], original[7][2]}
	for i = 8, #original do points[#points + 1] = original[i] end
	route.points = points
end

addInvestigation(routes.guild, {
	{-805, 1544}, {-802, 1525}, {-781, 1523}, {-760, 1523}, {-736, 1523},
	{-724, 1532}, {-715, 1550}, {-711, 1565}
}, "manifest", "receiver", "alley")
addInvestigation(routes.alley, {
	{-676, 1536}, {-689, 1543}, {-701, 1543}, {-708, 1556}
}, "eyewitness", "rival", "guild")

local function destination(group, route, i, leg)
	local point = route.points[leg]
	local spec = group.cast[i]
	if not point then return spec[3], spec[5], spec[4], group.cell end
	if point.crew then
		local post = point.crew[i]
		return post[2], post[3], post[4], post[1]
	end
	if route.gate then return point[1], point[2], spec[4], group.cell end
	local offset = route.offsets[i]
	local angle = math.rad(point[3])
	local s, c = math.sin(angle), math.cos(angle)
	return point[1] + offset[1] * c + offset[2] * s, point[2] - offset[1] * s + offset[2] * c, spec[4], group.cell
end

local prefix = "BilbousaStreetLife:"
local radius = 14

local function roomReady(group)
	if group.cell == 0 then return true end
	local building = getSceneObject(group.building)
	local cell = getSceneObject(group.cell)
	return building and SceneObject(building):isBuildingObject() and SceneObject(building):getZoneName() == "hutta"
		and cell and SceneObject(cell):isCellObject() and SceneObject(cell):getParentID() == group.building
end

local function cantinaReady()
	if not roomReady(groups.cantina) then return false end
	for _, id in ipairs({front, vestibule}) do
		local cell = getSceneObject(id)
		if not cell or not SceneObject(cell):isCellObject() or SceneObject(cell):getParentID() ~= groups.cantina.building then return false end
	end
	return true
end

local function matches(p, template, cell, fromCell)
	return p and SceneObject(p):isAiAgent() and SceneObject(p):getZoneName() == "hutta"
		and (SceneObject(p):getParentID() == cell or (fromCell and SceneObject(p):getParentID() == fromCell))
		and AiAgent(p):getCreatureTemplateName() == template
		and not CreatureObject(p):isDead()
end

-- These locals still belong to the city's normal spawn and respawn system.
function BilbousaStreetLife:registerLocal(key, p)
	writeData(prefix .. key, p and SceneObject(p):getObjectID() or 0)
end

local function contact(talk)
	local id = readData(prefix .. talk.partner)
	local p = id ~= 0 and getSceneObject(id)
	if matches(p, talk.template, talk.room and talk.room.cell or 0) and not CreatureObject(p):isInCombat() then return p end
end

local function leaveStop(base, talk)
	local id = readData(base .. ":reply")
	if id == 0 then return end
	local p = contact(talk)
	if not talk.seated and p and SceneObject(p):getObjectID() == id then
		SceneObject(p):updateDirection(math.rad(readData(base .. ":heading")))
	end
	writeData(base .. ":reply", 0)
end

-- Keep only object IDs between calls. The screenplay owns replacement, so no native respawn timer.
local function gather(key, group, populate)
	local cast = {}
	if not roomReady(group) then return cast end
	local route = routes[key]
	local leg = route and readData(prefix .. key .. ":leg") or 0
	local stopped = leg > 0 and readData(prefix .. key .. ":wait") > 0
	local point = route and route.points[leg]
	if point and point.crew and not cantinaReady() then return cast end
	for i, spec in ipairs(group.cast) do
		local slot = prefix .. key .. ":" .. i
		local walking = route and route.offsets[i]
		local cell, fromCell = group.cell, group.cell
		if walking and leg > 0 then
			-- Only the two cells of this particular crossing are valid while walking.
			cell = select(4, destination(group, route, i, leg))
			fromCell = stopped and cell or select(4, destination(group, route, i, leg - 1))
		end
		local template = "bilbousa_" .. spec[1]
		local id = readData(slot)
		local p = id ~= 0 and getSceneObject(id)
		if populate and (not p or SceneObject(p):getZoneName() == "" or
				(SceneObject(p):isAiAgent() and CreatureObject(p):isDead())) then
			local x, y, height = spec[3], spec[5], spec[4]
			if walking and leg > 0 then
				x, y, height = destination(group, route, i, stopped and leg or leg - 1)
			end
			p = spawnMobile("hutta", template, 0, x, height, y, spec[6], fromCell)
			if matches(p, template, fromCell) then
				CreatureObject(p):setCustomObjectName(spec[2])
				local mood = walking and leg > 0 and "neutral" or spec[7]
				if walking and stopped and route.points[leg] and route.points[leg][5] == "bar" then mood = "npc_standing_drinking" end
				CreatureObject(p):setMoodString(mood)
				if not walking then AiAgent(p):addObjectFlag(AI_STATIC) end
				writeData(slot, SceneObject(p):getObjectID())
			elseif p then
				SceneObject(p):destroyObjectFromWorld()
				p = nil
			end
		end
		if matches(p, template, cell, fromCell) and not CreatureObject(p):isInCombat() then
			cast[i] = p
		end
	end
	return cast
end

local function walkTo(p, x, y, height, cell)
	local ai = AiAgent(p)
	ai:clearPatrolPoints()
	ai:clearCurrentPath()
	ai:setMovementState(AI_PATROLLING)
	ai:setNextPosition(x, height, y, cell)
	ai:executeBehavior()
end

local function speak(group, cast, scene, step, talk)
	local line = scene[step]
	local speaker = cast[line[1]]
	if not speaker then return false end
	for _, part in ipairs(scene) do
		local other = cast[part[1]]
		if not other or SceneObject(speaker):getDistanceTo3d(other) > 7 then return false end
	end

	-- Interior searches go through the building. Check actual speaker distance and cell on every line.
	local origin = group.building and getSceneObject(group.building) or speaker
	for _, player in ipairs(SceneObject(origin):getPlayersInRange(radius) or {}) do
		if SceneObject(player):getZoneName() == "hutta" and SceneObject(player):getParentID() == group.cell
				and not CreatureObject(player):isDead() and SceneObject(speaker):getDistanceTo3d(player) <= radius then
			if talk == warrant then
				if step == 1 then
					SceneObject(cast[1]):faceObject(cast[2], true)
					SceneObject(cast[2]):faceObject(cast[1], true)
					SceneObject(cast[3]):faceObject(cast[1], true)
				elseif speaker ~= cast[1] then
					SceneObject(cast[1]):faceObject(speaker, true)
				end
			elseif talk and step == 1 then
				SceneObject(cast[1]):faceObject(cast[2], true)
				if not talk.seated then SceneObject(cast[2]):faceObject(cast[1], true) end
			end
			if line[3] then CreatureObject(speaker):doAnimation(line[3]) end
			if group.cell == 0 then
				spatialChat(speaker, line[2])
			else
				spatialChatInCell(speaker, line[2], "say")
			end
			return true
		end
	end
	return false
end

local function chooseScene(scenes, lastKey)
	local last, count = readData(lastKey), #scenes
	if last > 0 and last <= count and count > 1 then
		return (last - 1 + math.random(count - 1)) % count + 1
	end
	return math.random(count)
end

local function legOf(key)
	return readData(prefix .. key .. ":leg")
end

-- Let one hunter use the narrow entrance at a time. Skip this detour if the
-- building is unavailable or the pirates are already coming out through it.
local function canEnter(route)
	local other = routes[route.other]
	local leg = legOf(route.other)
	if leg > other.gate and leg < other.back then return false end
	local crew = legOf("cargo")
	if crew > atBar and crew < exit then return false end
	return cantinaReady()
end

local watchTime = 135
local function watching(key, now)
	local route = routes[key]
	local untilTime = readData(prefix .. key .. ":wait")
	if legOf(key) ~= route.watch or untilTime == 0 or now < untilTime or now >= untilTime + watchTime then return end
	local id = readData(prefix .. key .. ":1")
	local p = id ~= 0 and getSceneObject(id)
	if not matches(p, "bilbousa_" .. groups[key].cast[1][1], hall)
			or CreatureObject(p):isInCombat() or AiAgent(p):getPatrolPointsSize() > 0 then return end
	local x, y = destination(groups[key], route, 1, route.watch)
	local dx, dy = SceneObject(p):getPositionX() - x, SceneObject(p):getPositionY() - y
	if dx * dx + dy * dy <= 0.36 then return p, untilTime + watchTime end
end

-- Use the pirates' visit timer. An unsuccessful roll or missing listener costs
-- no time. Bind all three IDs so a replacement cannot inherit a speaking part.
local function questionCrew(cast, now, waitUntil, choice, step)
	local base = prefix .. "warrant:"
	if step == 1 and (waitUntil > 0 or now < readData(base .. "next")) then return end
	local hunter, deadline = watching("guild", now)
	if not hunter then hunter, deadline = watching("alley", now) end
	if not hunter then return end
	local actors = {hunter, cast[1], cast[2]}
	if step == 1 then
		if deadline < now + 18 or math.random(2) ~= 1 then return end
		choice = chooseScene(warrant.scenes, base .. "last")
	else
		if now >= waitUntil then return end
		for i, p in ipairs(actors) do
			if readData(base .. i) ~= SceneObject(p):getObjectID() then return end
		end
	end
	local scene = warrant.scenes[choice]
	if not scene or not scene[step] or not speak(groups.cantina, actors, scene, step, warrant) then return end
	if step == 1 then
		for i, p in ipairs(actors) do writeData(base .. i, SceneObject(p):getObjectID()) end
		writeData(base .. "last", choice)
		writeData(base .. "next", now + 300)
		writeData(prefix .. "cargo:wait", now + 18)
	end
	if scene[step + 1] then return choice end
end

-- Use the group's existing event chain for walks and speech. A zero leg means home.
-- Wait for the entire formation at each turn, including anyone delayed by traffic.
local function patrol(key, group, cast, now, choice, step)
	local route = routes[key]
	local base = prefix .. key
	local leg = readData(base .. ":leg")
	local waitUntil = readData(base .. ":wait")
	if leg == 0 and now < waitUntil then return nil end
	for i in pairs(route.offsets) do
		if not cast[i] then return 5 end
	end

	if leg > 0 then
		local arrived = true
		local retry = now >= readData(base .. ":retry")
		for i in pairs(route.offsets) do
			local p = cast[i]
			local x, y, height, cell = destination(group, route, i, leg)
			local dx, dy = SceneObject(p):getPositionX() - x, SceneObject(p):getPositionY() - y
			local pending = AiAgent(p):getPatrolPointsSize() > 0
			if pending or SceneObject(p):getParentID() ~= cell or dx * dx + dy * dy > 0.36 then
				arrived = false
				-- Reissue a lost or stalled leg, never skip a corner or warp a straggler.
				if not pending or retry then walkTo(p, x, y, height, cell) end
			end
		end
		if not arrived then
			if retry then writeData(base .. ":retry", now + 30) end
			return 1
		end

		local point = route.points[leg]
		if not point then
			for i in pairs(route.offsets) do
				SceneObject(cast[i]):updateDirection(math.rad(group.cast[i][6]))
				CreatureObject(cast[i]):setMoodString(group.cast[i][7])
			end
			writeData(base .. ":leg", 0)
			writeData(base .. ":wait", now + math.random(35, 60))
			return nil
		end
		if key == "cargo" and leg == challenge then
			local nextLine = questionCrew(cast, now, waitUntil, choice, step)
			if nextLine then return 18, nil, nextLine end
		end
		if point[4] and waitUntil == 0 then
			for i in pairs(route.offsets) do
				SceneObject(cast[i]):updateDirection(math.rad(point[3]))
				if point[5] == "bar" then CreatureObject(cast[i]):setMoodString("npc_standing_drinking") end
			end
			writeData(base .. ":wait", now + point[4])
			return point[4], point[5]
		end
		if now < waitUntil then return waitUntil - now, point[5] end
		if point[5] then leaveStop(base, stopTalks[point[5]]) end
		if leg == route.watch then
			-- Stake out the booth only while a crew is approaching or inside.
			-- The deadline also frees a hunter if the crew stalls or vanishes.
			local crew = legOf("cargo")
			if crew >= door - 1 and crew < exit and now < waitUntil + watchTime then return 3 end
		elseif leg == route.gate then
			local crew = legOf("cargo")
			if crew >= door and crew < clearDoor then
				if now < readData(base .. ":retry") then return 2 end
				leg = route.back
			elseif not canEnter(route) then
				leg = route.back
			end
		elseif route.gate and leg == route.gate + 1 and not cantinaReady() then
			-- Recheck at the threshold before assigning a cell destination.
			leg = route.back - 1
		end
		if point[5] == "bar" then
			for i in pairs(route.offsets) do CreatureObject(cast[i]):setMoodString("neutral") end
		end
		-- If the interior is unavailable, take the original street route back to port.
		if key == "cargo" and leg == door and not cantinaReady() then leg = exit end
	end

	leg = leg + 1
	writeData(base .. ":leg", leg)
	writeData(base .. ":wait", 0)
	writeData(base .. ":retry", now + 30)
	for i in pairs(route.offsets) do
		if leg == 1 then CreatureObject(cast[i]):setMoodString("neutral") end
		walkTo(cast[i], destination(group, route, i, leg))
	end
	return 1
end

-- Fit one exchange into the scheduled pause. Recheck both actors and the audience
-- for each line. A late listener can still catch the start of a long stop.
local function talkAtStop(key, group, cast, name, now, seconds, choice, step)
	local talk = stopTalks[name]
	local base = prefix .. key
	local lastKey = prefix .. "stop:" .. name
	local quietKey = prefix .. "quiet:" .. talk.district
	local reply = readData(base .. ":reply")
	if step == 1 then
		if reply ~= 0 then return seconds end
		choice = chooseScene(talk.scenes, lastKey)
	end
	local scene = talk.scenes[choice]
	if not scene or not scene[step] then return seconds end
	-- Allow five seconds per remaining line and one second before departure.
	local spare = seconds - (#scene - step) * 5 - 1
	if spare < 0 then return seconds end
	if step == 1 then
		local quiet = readData(quietKey) - now
		if talk.room then quiet = math.max(quiet, readData(prefix .. "hallQuiet") - now) end
		if quiet > 0 then return quiet <= spare and quiet or seconds end
	end

	local p = contact(talk)
	if not p or (step > 1 and SceneObject(p):getObjectID() ~= reply) then return seconds end
	local pair = {cast[talk.walker], p}
	local heading = step == 1 and SceneObject(p):getDirectionAngle()
	if not speak(talk.room or group, pair, scene, step, talk) then
		if step == 1 and spare >= 3 then return 3 end
		return seconds
	end
	if step == 1 then
		writeData(lastKey, choice)
		writeData(quietKey, now + 45)
		if talk.room then writeData(prefix .. "hallQuiet", now + 11) end
		writeData(base .. ":reply", SceneObject(p):getObjectID())
		writeData(base .. ":heading", math.floor(heading + 0.5) % 360)
	end
	if scene[step + 1] then return seconds, choice end
	return seconds
end

-- One event chain per group. Nearby groups share a quiet period after a scene begins.
function BilbousaStreetLife:visit(_, args)
	local run, key, choice, step = args:match("^(%d+):(%a+):(%d+):(%d+)$")
	local group = groups[key]
	if not group or tonumber(run) ~= readData(prefix .. "run") or not isZoneEnabled("hutta") then return end
	choice, step = tonumber(choice), tonumber(step)
	local token = run .. ":" .. key .. ":"
	local lastKey = prefix .. key .. ":last"
	local quietKey = prefix .. "quiet:" .. (group.district or key)
	local now = os.time()
	local cast
	if routes[key] and (step == 1 or readData(prefix .. key .. ":leg") > 0) then
		cast = gather(key, group, step == 1)
		local seconds, stop, nextChoice = patrol(key, group, cast, now, choice, step)
		if seconds then
			if stop then
				seconds, nextChoice = talkAtStop(key, group, cast, stop, now, seconds, choice, step)
			end
			local nextLine = nextChoice and (nextChoice .. ":" .. (step + 1)) or "0:1"
			local delay = nextChoice and math.random(3600, 4600) or seconds * 1000
			createEvent(delay, self.screenplayName, "visit", nil, token .. nextLine)
			return
		end
	end

	local delay = math.random(8, 12)
	-- Let the seated group finish its current scene, then give the crew the floor.
	if key == "cantina" and step == 1 then
		for _, visitor in ipairs({"cargo", "guild", "alley"}) do
			local point = routes[visitor].points[legOf(visitor)]
			if point and point.crew then
				createEvent(delay * 1000, self.screenplayName, "visit", nil, token .. "0:1")
				return
			end
		end
	end
	local nextChat = prefix .. key .. ":nextChat"
	if step > 1 or (now >= readData(quietKey) and now >= readData(nextChat)) then
		if step == 1 then choice = chooseScene(group.scenes, lastKey) end
		local scene = group.scenes[choice]
		if not scene or not scene[step] then return end
		cast = cast or gather(key, group, step == 1)
		if speak(group, cast, scene, step) then
			if step == 1 then
				writeData(lastKey, choice)
				writeData(quietKey, now + 45)
			end
			if scene[step + 1] then
				createEvent(math.random(3600, 4600), self.screenplayName, "visit", nil, token .. choice .. ":" .. (step + 1))
				return
			end
		end
		if step > 1 then
			local quiet = math.random(140, 220)
			if routes[key] then
				writeData(nextChat, now + quiet)
			else
				delay = quiet
			end
		end
	end
	createEvent(delay * 1000, self.screenplayName, "visit", nil, token .. "0:1")
end

function BilbousaStreetLife:start()
	if not isZoneEnabled("hutta") then return end
	local run = readData(prefix .. "run") + 1
	writeData(prefix .. "run", run)
	for key, group in pairs(groups) do
		if routes[key] and readData(prefix .. key .. ":leg") == 0 then
			writeData(prefix .. key .. ":wait", os.time() + math.random(12, 30))
		end
		gather(key, group, true)
		createEvent(math.random(3000, 9000), self.screenplayName, "visit", nil, run .. ":" .. key .. ":0:1")
	end
end
