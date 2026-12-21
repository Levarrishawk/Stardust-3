
#ifndef CALLPETTASK_H_
#define CALLPETTASK_H_

#include "server/zone/objects/creature/CreatureObject.h"
#include "server/zone/objects/intangible/ControlDevice.h"
#include "server/zone/objects/intangible/PetControlDevice.h"
#include "server/zone/managers/skill/SkillManager.h"

class CallPetTask : public Task {
	ManagedReference<CreatureObject*> player;
	ManagedReference<PetControlDevice*> device;
	String taskName;
    String effectToken;
    ManagedReference<PlayerObject*> effectSource;

public:
	CallPetTask(PetControlDevice* controlDevice, CreatureObject* creo, const String& task) {
		player = creo;
		device = controlDevice;
		taskName = task;
        effectToken = device->getProfessionCallProvenance();
        effectSource = device->getProfessionCallSource();
	}

	void run() {

		Locker locker(player);

        Reference<Task*> pending = player->getPendingTask("call_pet");
        if (pending != this) return;
		player->removePendingTask("call_pet");
        if (!SkillManager::instance()->validateProfessionEffect(effectSource, effectToken)) return;

		if(player->isInCombat())
			return;

		Locker locker2(device);
		Locker clocker(device->getControlledObject(), player);
		device->spawnObject(player);
	}
};

#endif /* CALLPETTASK_H_ */
