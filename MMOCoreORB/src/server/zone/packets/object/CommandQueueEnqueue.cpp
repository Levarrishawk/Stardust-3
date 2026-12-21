#include "server/zone/objects/creature/CreatureObject.h"

#include "ObjectControllerMessage.h"
#include "ObjectControllerMessageCallback.h"
#include "CommandQueueEnqueue.h"

#include "server/zone/managers/objectcontroller/ObjectController.h"
#include "server/zone/managers/skill/SkillManager.h"

#include "server/zone/objects/creature/commands/QueueCommand.h"

CommandQueueEnqueueCallback::CommandQueueEnqueueCallback(ObjectControllerMessageCallback* objectControllerCallback) :
	MessageCallback(objectControllerCallback->getClient(), objectControllerCallback->getServer()),
	size(0), actionCount(0), actionCRC(0), targetID(0), actionName(nullptr), objectControllerMain(objectControllerCallback) {

}

void CommandQueueEnqueueCallback::parse(Message* message) {
	size = message->parseInt(); //?

	actionCount = message->parseInt();
	actionCRC = message->parseInt();

	targetID = message->parseLong();

	message->parseUnicode(arguments);
}

void CommandQueueEnqueueCallback::run() {
	ManagedReference<CreatureObject*> player = client->getPlayer();

	if (player == nullptr)
		return;

	Time* commandCooldown = client->getCommandSpamCooldown();
	int commandCount = client->getCommandCount();
	uint64 miliDifference = commandCooldown->miliDifference();

	if (commandCount >= 5 && miliDifference < 1000) {
		player->clearQueueAction(actionCount);

		player->debug() << "command spam detected";
	} else {
		if (miliDifference < 1000)
			client->increaseCommandCount();
		else {
			client->resetCommandCount();
			commandCooldown->updateToCurrentTime();
		}

		ObjectController* objectController = server->getObjectController();
		int priority = QueueCommand::NOCOMBATQUEUE;

		if (objectController != nullptr) {
			const QueueCommand* queueCommand = objectController->getQueueCommand(actionCRC);

			if (queueCommand != nullptr) {
				Locker locker(player);
				if (!SkillManager::instance()->isProfessionCommandAuthorized(player, queueCommand)) {
					queueCommand->onFail(actionCount, player, QueueCommand::INSUFFICIENTPERMISSION);
					return;
				}
				actionName = queueCommand->getQueueCommandName().toCharArray();
				priority = queueCommand->getDefaultPriority();
			}
		}


		player->enqueueCommand(actionCRC, actionCount, targetID, arguments, priority, actionCount&0x3FFFFFFF);
	}
}

const char* CommandQueueEnqueueCallback::getTaskName() {
	if (actionName) {
		return actionName;
	} else {
		return Task::getTaskName();
	}
}
