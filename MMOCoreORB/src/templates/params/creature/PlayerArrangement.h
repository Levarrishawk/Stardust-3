/*
				Copyright <SWGEmu>
		See file COPYING for copying conditions.*/

#ifndef PLAYERARRANGEMENT_H_
#define PLAYERARRANGEMENT_H_

class PlayerArrangement {
public:
	enum {
		RIDER			= 4,
		SHIP_PILOT		= 5,
		SHIP_OPERATIONS		= 6,
		SHIP_GUNNER0		= 7,
		SHIP_GUNNER1		= 8,
		SHIP_GUNNER2		= 9,
		SHIP_GUNNER3		= 10,
		SHIP_GUNNER4		= 11,
		SHIP_GUNNER5		= 12,
		SHIP_GUNNER6		= 13,
		SHIP_GUNNER7		= 14,
		SHIP_PILOT_POB		= 15,
		SHIP_OPERATIONS_POB	= 16,
		SHIP_GUNNER0_POB	= 17,
		SHIP_GUNNER1_POB	= 18,
		SHIP_GUNNER2_POB	= 19,
		SHIP_GUNNER3_POB	= 20,
		SHIP_GUNNER4_POB	= 21,
		SHIP_GUNNER5_POB	= 22,
		SHIP_GUNNER6_POB	= 23,
		SHIP_GUNNER7_POB	= 24,
		// Appended to player.iff after the existing ship arrangements.
		PASSENGER_FIRST		= 25,
		PASSENGER_LAST		= 31,
	};

	static bool isPassenger(unsigned int arrangement) {
		return arrangement >= PASSENGER_FIRST && arrangement <= PASSENGER_LAST;
	}

	static const char* passengerSlot(int arrangement) {
		static const char* const slots[] = {"rider1", "rider2", "rider3", "rider4", "rider5", "rider6", "rider7"};
		return isPassenger(arrangement) ? slots[arrangement - PASSENGER_FIRST] : "";
	}
};

#endif /* PLAYERARRANGEMENT_H_ */
