/*
 * EnqueuePetCommand.h
 *
 *  Created on: Dec 18, 2013
 *      Author: TheAnswer
 */

#ifndef ENQUEUEPETCOMMAND_H_
#define ENQUEUEPETCOMMAND_H_

#include "engine/engine.h"
#include "server/zone/managers/skill/ProfessionEffectContext.h"
#include "server/zone/managers/skill/SkillManager.h"
#include "server/zone/managers/creature/PetManager.h"
#include "server/zone/objects/intangible/PetControlDevice.h"
#include "server/zone/objects/creature/CreatureObject.h"
#include "server/zone/objects/creature/commands/CombatQueueCommand.h"

class EnqueuePetCommand : public Task {
	ManagedReference<CreatureObject*> pet;
	uint32 commandCRC;
	UnicodeString arguments;
	uint64 target;
	int priority;
    String effectToken;
    ManagedReference<PlayerObject*> effectSource;
    String issuerToken;
    ManagedReference<PlayerObject*> issuerSource;
public:
	EnqueuePetCommand(CreatureObject* pet, uint32 command, const String& args, uint64 target, int priority = QueueCommand::NOCOMBATQUEUE, CreatureObject* issuer = nullptr) {
		this->pet = pet;
		commandCRC = command;
		arguments = args;
		this->target = target;
		this->priority = priority;
        auto device = pet->getControlDevice().get().castTo<PetControlDevice*>();
        auto owner = pet->getLinkedCreature().get();
        bool basic = command == STRING_HASHCODE("attack") || command == STRING_HASHCODE("petattack") || command == STRING_HASHCODE("petfollow") || command == STRING_HASHCODE("petstay");
        bool cleanup = command == STRING_HASHCODE("petstore") || command == STRING_HASHCODE("petrecover") || command == STRING_HASHCODE("petrelease") || command == STRING_HASHCODE("petfeed");
        if (!cleanup && device != nullptr && device->getPetType() == PetManager::CREATUREPET && owner != nullptr &&
            (!basic || SkillManager::instance()->professionPetNeedsHandler(owner, pet))) {
            ProfessionEffectContext professionEffects(owner, String("tame"));
            ProfessionEffectContext::snapshot(effectToken, effectSource);
            if (issuer != nullptr && issuer != owner) {
                ProfessionEffectContext issuerEffects(issuer, String("tame"));
                ProfessionEffectContext::snapshot(issuerToken, issuerSource);
            }
        }

	}

	void run() {
		Locker locker(pet);

        if (!effectToken.isEmpty() && !SkillManager::instance()->validateProfessionEffect(effectSource, effectToken)) return;
        if (!issuerToken.isEmpty() && !SkillManager::instance()->validateProfessionEffect(issuerSource, issuerToken)) return;
		pet->enqueueCommand(commandCRC, 0, target, arguments, priority);
	}
};


#endif /* ENQUEUEPETCOMMAND_H_ */
