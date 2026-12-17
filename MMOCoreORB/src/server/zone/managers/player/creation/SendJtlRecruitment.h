/*
 * SendJtlRecruitment.h
 *
 *  Created on: 2024-10-23
 *	Author: Hakry
 */

#ifndef SENDJTLRECRUITMENT_H_
#define SENDJTLRECRUITMENT_H_

#include "server/zone/objects/creature/CreatureObject.h"
#include "server/chat/ChatManager.h"
#include "PlayerCreationManager.h"

class SendJtlRecruitment : public Task {
	ManagedWeakReference<CreatureObject*> weakPlayer;
	CharacterCreationMail freelanceMail;
	CharacterCreationMail resistanceMail;
	CharacterCreationMail imperialMail;

public:
	SendJtlRecruitment(CreatureObject* player, const CharacterCreationMail& freelance, const CharacterCreationMail& resistance, const CharacterCreationMail& imperial)
			: freelanceMail(freelance), resistanceMail(resistance), imperialMail(imperial) {
		weakPlayer = player;

		setCustomTaskQueue("slowQueue");
	}

	void run() {
		auto player = weakPlayer.get();

		if (player == nullptr) {
			return;
		}

		auto zoneServer = player->getZoneServer();

		if (zoneServer == nullptr) {
			return;
		}

		auto chatManager = zoneServer->getChatManager();

		if (chatManager == nullptr) {
			return;
		}

		const auto playerName = player->getFirstName();
		StringIdChatParameterVector stringIdParameters;

		if (freelanceMail.isComplete()) {
			WaypointChatParameterVector waypoints;
			WaypointChatParameter bestine;
			bestine.set("@space/space_interaction:neutral_wp_name", -1174, 0, -3647, STRING_HASHCODE("tatooine"));
			waypoints.add(bestine);

			chatManager->sendMail(freelanceMail.sender, freelanceMail.subject, freelanceMail.body, playerName, &stringIdParameters, &waypoints);
		}

		if (resistanceMail.isComplete()) {
			WaypointChatParameterVector waypoints;
			WaypointChatParameter tyrena;
			tyrena.set("Tyrena - Starport Park", -5072, 0, -2343, STRING_HASHCODE("corellia"));
			waypoints.add(tyrena);

			chatManager->sendMail(resistanceMail.sender, resistanceMail.subject, resistanceMail.body, playerName, &stringIdParameters, &waypoints);
		}

		if (!imperialMail.isComplete()) {
			return;
		}

		WaypointChatParameterVector impWaypoints;

		// Landau
		WaypointChatParameter impWaypoint1;
		impWaypoint1.set("@space/space_interaction:imperial_wp_name", -5516, 6.0, 4403, STRING_HASHCODE("naboo"));

		impWaypoints.add(impWaypoint1);

		// Gunham
		WaypointChatParameter impWaypoint2;
		impWaypoint2.set("@space/space_interaction:imperial_wp_name", -1125, 12.1959, -3622.83, STRING_HASHCODE("tatooine"));

		impWaypoints.add(impWaypoint2);

		// Zhanks
		WaypointChatParameter impWaypoint3;
		impWaypoint3.set("@space/space_interaction:imperial_wp_name", -3269.3, 87.0, 3109.6, STRING_HASHCODE("corellia"));

		impWaypoints.add(impWaypoint3);

		chatManager->sendMail(imperialMail.sender, imperialMail.subject, imperialMail.body, playerName, &stringIdParameters, &impWaypoints);
	}
};

#endif // SENDJTLRECRUITMENT_H_
