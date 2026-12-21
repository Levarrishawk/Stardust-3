/*
 * SecuritySliceTask.h
 *
 *  Created on: Feb 21, 2013
 *      Author: root
 */

#ifndef SECURITYSLICETASK_H_
#define SECURITYSLICETASK_H_

#include "server/zone/managers/gcw/GCWManager.h"
#include "server/zone/managers/skill/ProfessionEffectContext.h"
#include "server/zone/managers/skill/SkillManager.h"

class SecuritySliceTask : public Task {

	ManagedReference<TangibleObject*> terminal;
	ManagedReference<GCWManager*> gcwManager;
	ManagedReference<CreatureObject*> creature;
    String effectToken;
    ManagedReference<PlayerObject*> effectSource;

public:

	SecuritySliceTask(GCWManager* gcwMan, TangibleObject* term, CreatureObject* player) {
		gcwManager = gcwMan;
		terminal = term;
		creature = player;
        ProfessionEffectContext professionEffects(player, String("skill:combat_smuggler_slicing_01"));
        ProfessionEffectContext::snapshot(effectToken, effectSource);
	}

	void run() {

		if (terminal == nullptr || gcwManager == nullptr  )
			return;

        if (creature == nullptr) return;
        Locker actorLock(creature);
        if (!SkillManager::instance()->validateProfessionEffect(effectSource, effectToken)) return;
		gcwManager->completeSecuritySlice(creature, terminal);

	}
};

#endif /* SECURITYSLICETASK_H_ */
