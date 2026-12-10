#ifndef SETWAYPOINTCOLORMESSAGECALLBACK_H_
#define SETWAYPOINTCOLORMESSAGECALLBACK_H_

#include "server/zone/packets/MessageCallback.h"
#include "server/zone/ZoneServer.h"
#include "server/zone/objects/creature/CreatureObject.h"
#include "server/zone/objects/player/PlayerObject.h"
#include "server/zone/objects/waypoint/WaypointObject.h"

class SetWaypointColorMessageCallback : public MessageCallback {
	uint64 waypointID = 0;
	byte color = 0;

public:
	SetWaypointColorMessageCallback(ZoneClientSession* client, ZoneProcessServer* server)
		: MessageCallback(client, server) {}

	void parse(Message* message) override {
		// SetWaypointColor carries a NetworkId and a length-prefixed ASCII name.
		const int remaining = message->size() - message->getOffset();
		if (remaining < 14 || remaining > 16)
			return;

		const uint64 id = message->parseLong();
		if (message->parseShort(message->getOffset()) != remaining - 10)
			return;

		const String name = message->parseAscii();

		if (name == "blue")
			color = WaypointObject::COLOR_BLUE;
		else if (name == "green")
			color = WaypointObject::COLOR_GREEN;
		else if (name == "orange")
			color = WaypointObject::COLOR_ORANGE;
		else if (name == "yellow")
			color = WaypointObject::COLOR_YELLOW;
		else if (name == "purple")
			color = WaypointObject::COLOR_PURPLE;
		else if (name == "white")
			color = WaypointObject::COLOR_WHITE2; // The client reserves zero for invisible.
		else
			return;

		waypointID = id;
	}

	void run() override {
		if (!waypointID || !color)
			return;

		ManagedReference<CreatureObject*> player = client->getPlayer();
		if (player == nullptr)
			return;

		Locker playerLock(player);
		ManagedReference<PlayerObject*> ghost = player->getPlayerObject();
		if (ghost == nullptr || player->getZoneServer() == nullptr || !ghost->hasWaypoint(waypointID))
			return;

		ManagedReference<SceneObject*> object = player->getZoneServer()->getObject(waypointID);
		if (object == nullptr || !object->isWaypointObject())
			return;

		WaypointObject* waypoint = cast<WaypointObject*>(object.get());
		if (waypoint == nullptr)
			return;

		Locker waypointLock(waypoint, player);
		if (client->getPlayer().get() != player.get() || player->getPlayerObject() != ghost.get() ||
				!ghost->hasWaypoint(waypointID))
			return;

		// The client cannot see the journal/special type in PLAY8.
		if (waypoint->getSpecialTypeID() != 0 || waypoint->getColor() == WaypointObject::COLOR_SPACE ||
				waypoint->getColor() == WaypointObject::COLOR_WHITE) {
			player->sendSystemMessage("Only personal ground waypoints can be recolored.");
			return;
		}

		if (waypoint->getColor() != color) {
			waypoint->setColor(color);
			ghost->updateWaypoint(waypointID);
		}
	}
};

#endif
