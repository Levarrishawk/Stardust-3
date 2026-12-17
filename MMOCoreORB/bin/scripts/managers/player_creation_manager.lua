--Should all created players start with God Mode? 1 = yes, 0 = no
freeGodMode = 0;
--How many cash credits new characters start with after creating a character (changed during test phase, normal value is 100)
startingCash = 1500
--startingCash = 100000
--How many bank credits new characters start with after creating a character (changed during test phase, normal value is 1000)
startingBank = 1500
--startingBank = 100000
--How many skill points a new characters start with
skillPoints = 250

professions = {
	"combat_brawler",
	"combat_marksman",
	"crafting_artisan",
	"jedi",
	"outdoors_scout",
	"science_medic",
	"social_entertainer"
}

marksmanPistol = "object/weapon/ranged/pistol/pistol_cdef.iff"
	
marksmanRifle = "object/weapon/ranged/rifle/rifle_cdef.iff"

marksmanCarbine = "object/weapon/ranged/carbine/carbine_cdef.iff"

brawlerOneHander = "object/weapon/melee/knife/knife_stone.iff"

brawlerTwoHander = "object/weapon/melee/axe/axe_heavy_duty.iff"

brawlerPolearm = "object/weapon/melee/polearm/lance_staff_wood_s1.iff"

survivalKnife = "object/weapon/melee/knife/knife_survival.iff"

genericTool = "object/tangible/crafting/station/generic_tool.iff"

foodTool = "object/tangible/crafting/station/food_tool.iff"

mineralTool = "object/tangible/survey_tool/survey_tool_mineral.iff"

chemicalTool = "object/tangible/survey_tool/survey_tool_liquid.iff"

slitherhorn = "object/tangible/instrument/slitherhorn.iff"

marojMelon = "object/tangible/food/foraged/foraged_fruit_s1.iff"

x31Speeder = "object/tangible/deed/vehicle_deed/landspeeder_x31_deed.iff"

professionSpecificItems = {
	combat_brawler = { brawlerOneHander, brawlerTwoHander, brawlerPolearm },
	combat_marksman = { marksmanPistol, marksmanCarbine, marksmanRifle },
	crafting_artisan = { genericTool, mineralTool, chemicalTool },
	jedi = { },
	outdoors_scout = { genericTool },
	science_medic = { foodTool },
	social_entertainer = { slitherhorn }
}

commonStartingItems = { marojMelon, survivalKnife, x31Speeder }

welcomeMailSender = "Stardust Dev Team"
welcomeMailSubject = "Welcome to Stardust!"
welcomeMailBody = [[
Hello, and welcome to Stardust!

Whether you're a veteran of Star Wars Galaxies, returning after many years away, or experiencing this universe for the very first time, we're glad you're here.

Stardust is our vision of what Star Wars Galaxies could have been. It's an opportunity to build upon everything that made the original game special, improve upon its shortcomings, and explore possibilities that were never fully realized.

And now, you get to be a part of it.

A Galaxy in Turmoil

The year is 14 BBY.

Five years have passed since the end of the Clone Wars. The Republic has fallen, the Jedi Order has been all but destroyed, and Emperor Palpatine is consolidating his authority across the galaxy.

These are the Dark Times.

The Galactic Empire is expanding its reach, criminal organizations are flourishing, and scattered pockets of resistance are beginning to emerge.

Somewhere amidst all of this, you'll have to find your place in the galaxy.

Getting Started

Your adventure begins in Mos Eisley, on the desert planet of Tatooine.

Once you've arrived, we have a few recommendations.

- Check your inventory (CTRL-I). You'll find some basic supplies and a deed for your very own landspeeder. Use the deed while outdoors to unpack your vehicle.
- Introduce yourself to your helper droid. It has a number of introductory tasks designed to familiarize you with your chosen profession.
- Type /find into your chat window. This is an exceptionally useful command for locating nearby trainers, mission terminals, banks, cantinas, medical centers and other important facilities.
- Visit a mission terminal. Delivery missions are a good way to earn some credits while familiarizing yourself with your surroundings.
- Stop by the local cantina. You never know who you might meet or what opportunities might present themselves.

Your Character, Your Choices

One of the first things returning players should know is that Stardust has eliminated the traditional 250 skill point cap.

Entirely.

We've never understood why learning how to manufacture a blaster should require you to forget how to shoot one.

Feel free to visit the various profession trainers throughout Mos Eisley and experiment with different disciplines. Every skill must still be earned, but there's no reason to abandon something you've already mastered simply because you'd like to learn something new.

Become a bounty hunter, a doctor, a weaponsmith, a merchant, a starfighter pilot, or pursue all of them.

It's entirely up to you.

A Word of Caution

Death has consequences in Stardust.

You begin your journey with five available clones. Each time you die and are cloned, you expend one of those opportunities. You will recover one expended clone every seven days.

You can check your remaining clones at any cloning terminal by selecting "Check Clones Remaining" from its radial menu.

Should you exhaust your available clones and die again, you'll find yourself in the Netherworld of the Force.

Getting back to the land of the living is an adventure in itself.

So, before wandering off into the wilderness or exploring some particularly dangerous corner of the galaxy, you might want to make a few friends.

Preferably ones who know what they're doing.

The Galaxy Awaits

There is considerably more to Stardust than we could possibly cover in a single letter.

Explore distant worlds. Establish a business. Build a home. Join a guild. Take to the stars. Make friends, make enemies, and perhaps make a name for yourself along the way.

Some of the most memorable experiences we've ever had in Star Wars Galaxies were the ones the developers never planned for.

We hope you'll have a few of those experiences yourself.

Thank you for being a part of this project.

May the Force be with you.

]] .. welcomeMailSender .. [[


P.S. Yes, there are Jedi.

And before you ask, no, we're not going to tell you how to become one.]]

freelanceMailSender = "Freelance Pilots Guild"
freelanceMailSubject = "Paid flying work in Bestine, Tatooine"
freelanceMailBody = [[
(Communication approved by the Office of the Imperial Navy)

Fellow pilot,

The Office of the Imperial Navy has asked me to remind you that the Emperor has dissolved the Freelance Pilots Guild. Under Imperial Decree 875a, subparagraph 13, I now need written permission to hand out a copy of 'The Basics of Space Flight.'

Fortunately, I can still introduce two people over lunch.

CorSec on Corellia and the Royal Security Force on Naboo are taking on new hands. I also know a few independent shippers who pay well for a steady escort.

If you're on Tatooine, come by the Bestine Hotel and ask for Gil Burtin. Tell me what you'd like to fly and I'll put you in touch with the right people.

The Guild may be gone, but I still have my address book.

Gil Burtin
Former President, Freelance Pilots Guild]]

resistanceMailSender = "Unknown Transmission Source!"
resistanceMailSubject = "JOIN T####>> TRANSMISSION INTERRUPTED <<####"
resistanceMailBody = [[
From the De####>> TRANSMISSION SOURCE JAMMED <<####
>>@#
>>##

Pilot, I have a few seconds before the Navy gets this channel back.

Last week an Imperial patrol turned back a freighter carrying medicine. Someone in the settlement below had given shelter to a fugitive.

We got the medicine through on the second try.

There are a few of us here on Corellia. I know people on other worlds who could use a pilot, too. The work is dangerous. If a patrol catches you, there's no fleet coming to your rescue.

If you're willing to fly with us, find me in the park across from the starport in Tyrena, Corellia. My name is J'pai Brek. Tell me you heard the break in the Navy transmission.

Don't reply to this message.

###>>
##>>
#>>
#the Emperor,

Admiral Cilas Veckon
Office of the Imperial Navy]]

imperialMailSender = "The Office of the Imperial Navy"
imperialMailSubject = "JOIN THE IMPERIAL NAVY"
imperialMailBody = [[
From the Desk of Admiral Cilas Veckon

Citizen,

Five years have passed since the end of the Clone Wars. For merchant crews on the Outer Rim, the shooting never stopped.

Pirates fly fighters salvaged from the war. Smugglers carry weapons to holdouts who refuse to lay down their arms. A single freighter slipping through a patrol can supply an entire insurgent camp.

The Emperor has charged the Imperial Navy with securing these routes. We need pilots who can protect a convoy, intercept a suspect vessel and see that every ship answers a lawful order to stop.

If you are on Tatooine, report to Commander Gunham on the steps of the capitol in Bestine.

On Corellia, see Commander Zhanks in the lobby of the Kor Vella Hotel. On Naboo, see Commander Landau on the steps of Theed Palace.

For the Emperor,

Admiral Cilas Veckon
Chief of Imperial Navy Recruitment
Office of the Imperial Navy]]
