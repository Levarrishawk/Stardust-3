/*
				Copyright <SWGEmu>
		See file COPYING for copying conditions.*/

/**
 * \file SurveyTask.h
 * \author Kyle Burkhardt
 * \date 5-03-10
 */

#ifndef SURVEYTASK_H_
#define SURVEYTASK_H_

#include "server/zone/packets/resource/SurveyMessage.h"
#include "server/zone/objects/player/PlayerObject.h"
#include "server/zone/objects/resource/ResourceSpawn.h"
#include "server/zone/packets/player/StardustResourceBoardData.h"
#include <ctime>

class SurveyTask : public Task {
	ManagedReference<CreatureObject* > playerCreature;
	SurveyMessage* surveyMessage;
	ManagedReference<WaypointObject*> waypoint;
	float density;
	ManagedReference<ResourceSpawn*> resourceSpawn;
	StardustResourceBoard::SurveyPeak peak;

public:
	SurveyTask(ManagedReference<CreatureObject* > play, SurveyMessage* surveyM, ManagedReference<WaypointObject*> way, float density, ManagedReference<ResourceSpawn*> resourceSpawn,
			const String& zoneName, float maxX, float maxY)
		: peak(zoneName.toCharArray(), maxX, maxY, density) {
		playerCreature = play;
		surveyMessage = surveyM;
		waypoint = way;
		this->density = density;
		this->resourceSpawn = resourceSpawn;
	}

	// Both completion and verification run under the surveying creature's lock.
	int verifyBoardPeak(ResourceSpawn* spawn, const String& zoneName, int x, int y, unsigned now) const {
		return resourceSpawn.get() == spawn ? peak.verify(zoneName.toCharArray(), x, y, now) : 0;
	}

	void run() {
		Locker playerLocker(playerCreature);

		// Send Survey Results
		playerCreature->sendMessage(surveyMessage);
		peak.completed = time(nullptr);

		if (waypoint != nullptr) {
			playerCreature->getPlayerObject()->addWaypoint(waypoint, false, true);

			// Send Waypoint System Message
			playerCreature->sendSystemMessage("@survey:survey_waypoint");

			//Notify any survey mission observers.
			playerCreature->notifyObservers(ObserverEventType::SURVEY, resourceSpawn, density);
		}

		playerCreature->removePendingTask("survey");
		// Only presence becomes public. Coordinates require a separate player action.
		if (resourceSpawn != nullptr && StardustResourceBoard::supported(peak.world)) {
			Locker spawnLock(resourceSpawn, playerCreature);
			resourceSpawn->discoverForBoard(peak.world.c_str(), false);
		}
	}
};

#endif /* SURVEYTASK_H_ */
