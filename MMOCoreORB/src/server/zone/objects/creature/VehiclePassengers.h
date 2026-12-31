#ifndef VEHICLEPASSENGERS_H_
#define VEHICLEPASSENGERS_H_

#include "server/zone/objects/creature/CreatureObject.h"
#include "templates/params/creature/PlayerArrangement.h"

namespace VehiclePassengers {
	int capacity(SceneObject* vehicle);
	int findSeat(CreatureObject* vehicle, CreatureObject* player);
	void finishDismount(CreatureObject* player);
	bool leave(CreatureObject* passenger, SceneObject* vehicle);
	bool eject(SceneObject* vehicle, bool onlyUngrouped = false);
	void dismountForTransfer(CreatureObject* player);

	// Keep a strong reference during callbacks. A callback may vacate the slot.
	template <typename Callback>
	void forEach(SceneObject* vehicle, Callback visit) {
		const int end = PlayerArrangement::PASSENGER_FIRST + capacity(vehicle);
		for (int seat = PlayerArrangement::PASSENGER_FIRST; seat < end; ++seat) {
			auto occupant = vehicle->getSlottedObject(PlayerArrangement::passengerSlot(seat));
			if (occupant != nullptr && occupant->isPlayerCreature() && occupant->getParent().get() == vehicle)
				visit(occupant->asCreatureObject());
		}
	}
}

#endif // VEHICLEPASSENGERS_H_
