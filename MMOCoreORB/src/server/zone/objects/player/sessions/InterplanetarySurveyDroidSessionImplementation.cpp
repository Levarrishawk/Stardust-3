#include "server/zone/objects/player/sessions/InterplanetarySurveyDroidSession.h"
#include "server/zone/managers/resource/ResourceManager.h"
#include "server/zone/objects/creature/CreatureObject.h"
#include "server/zone/objects/player/PlayerObject.h"
#include "server/zone/objects/scene/SessionFacadeType.h"
#include "server/zone/objects/tangible/tool/SurveyTool.h"
#include "server/zone/objects/player/sessions/sui/SurveyDroidSessionSuiCallback.h"
#include "server/zone/ZoneServer.h"
#include "server/zone/objects/tangible/component/Component.h"
#include "server/zone/managers/resource/InterplanetarySurvey.h"
#include "server/zone/managers/resource/InterplanetarySurveyTask.h"

int InterplanetarySurveyDroidSessionImplementation::cancelSession() {
	ManagedReference<CreatureObject*> player = this->player.get();
	if (player != nullptr) {
		player->dropActiveSession(SessionFacadeType::INTERPLANETARYSURVEYDROID);
		player->getPlayerObject()->removeSuiBoxType(SuiWindowType::SURVERY_DROID_MENU);
	}

	clearSession();

	return 0;
}

bool InterplanetarySurveyDroidSessionImplementation::hasSurveyTool() {
	ManagedReference<CreatureObject*> player = this->player.get();

	if (player == nullptr)
		return false;

	ManagedReference<SceneObject*> inventory = player->getSlottedObject("inventory");

	if (inventory == nullptr)
		return false;

	Locker inventoryLocker(inventory);

	for (int i = 0; i < inventory->getContainerObjectsSize(); ++i) {
		ManagedReference<SceneObject*> sceno = inventory->getContainerObject(i);

		uint32 objType = sceno->getGameObjectType();

		if (objType == SceneObjectType::SURVEYTOOL) {
			return true;
		}
	}

	return false;
}

void InterplanetarySurveyDroidSessionImplementation::initalizeDroid(TangibleObject* droid) {
	droidObject = droid;
	ManagedReference<CreatureObject*> player = this->player.get();

	if (!hasSurveyTool()) {
		player->sendSystemMessage("@pet/droid_modules:survey_no_survey_tools");
		cancelSession();
		return;
	}

	ManagedReference<SceneObject*> inventory = player->getSlottedObject("inventory");

	if (inventory == nullptr) {
		cancelSession();
		return;
	}

	Locker invLocker(inventory);

	// fire up sui box
	droidSuiBox = new SuiListBox(player, SuiWindowType::SURVERY_DROID_MENU, 2);
	droidSuiBox->setPromptTitle("@pet/droid_modules:survey_select_tool_title");
	droidSuiBox->setPromptText("@pet/droid_modules:survey_select_tool_prompt");
	droidSuiBox->setUsingObject(droid);
	droidSuiBox->setCallback(new SurveyDroidSessionSuiCallback(player->getZoneServer()));

	for (int i = 0; i < inventory->getContainerObjectsSize(); ++i) {
		ManagedReference<SceneObject*> sceno = inventory->getContainerObject(i);
		uint32 objType = sceno->getGameObjectType();

		if (objType == SceneObjectType::SURVEYTOOL) {
			droidSuiBox->addMenuItem(sceno->getDisplayedName(), sceno->getObjectID());
		}
	}

	step = 1;
	droidSuiBox->setCancelButton(true, "@cancel");
	player->getPlayerObject()->addSuiBox(droidSuiBox);
	player->sendMessage(droidSuiBox->generateMessage());
}

void InterplanetarySurveyDroidSessionImplementation::handleMenuSelect(CreatureObject* pl, uint64 menuID, SuiListBox* suiBox) {
	ManagedReference<CreatureObject*> player = this->player.get();
	ManagedReference<TangibleObject*> tangibleObject = this->droidObject.get();

	if (tangibleObject == nullptr || player == nullptr || player != pl)
		return;

	if (suiBox == nullptr || suiBox != droidSuiBox.get() || menuID >= static_cast<uint64>(suiBox->getMenuSize()) ||
			pl->getZoneServer() == nullptr || pl->getZoneServer()->getResourceManager() == nullptr) {
		cancelSession();
		return;
	}

	// which did he pick? first or second callback?
	if (step == 1) {
		// Get the id back
		uint64 chosen = droidSuiBox->getMenuObjectID(menuID);
		ManagedReference<SceneObject*> obj = pl->getZoneServer()->getObject(chosen);

		if (obj == nullptr) {
			player->sendSystemMessage("@pet/droid_modules:survey_no_survey_tools");
			cancelSession();
			return;
		}

		Locker toolLock(obj);

		SurveyTool* tool = cast<SurveyTool*>(obj.get());

		if (tool == nullptr) {
			player->sendSystemMessage("@pet/droid_modules:survey_no_survey_tools");
			cancelSession();
			return;
		}

		setTool(tool);

		// reset title and prompt and menu
		droidSuiBox->removeAllMenuItems();
		droidSuiBox->setPromptTitle("@pet/droid_modules:survey_planet_title");
		droidSuiBox->setPromptText("@pet/droid_modules:survey_planet_prompt");

		// Loop planets and add them in
		pl->getZoneServer()->getResourceManager()->addPlanetsToListBox(droidSuiBox);
		player->getPlayerObject()->addSuiBox(droidSuiBox);
		player->sendMessage(droidSuiBox->generateMessage());
		step = 2;
	} else {
		// picked planet let rock and roll.
		ManagedReference<SurveyTool*> tool = this->toolObject.get();

		if (tool == nullptr) {
			cancelSession();
			return;
		}

		Locker toolLocker(tool);
		Locker droidLocker(tangibleObject);

		Component* component = dynamic_cast<Component*>(tangibleObject.get());

		if (component == nullptr) {
			cancelSession();
			return;
		}

		ManagedReference<SceneObject*> inventory = player->getSlottedObject("inventory");
		if (inventory == nullptr || tool->getParentID() != inventory->getObjectID() || !tangibleObject->isASubChildOf(inventory)) {
			player->sendSystemMessage("Keep your survey tool and droid in inventory until dispatch.");
			cancelSession();
			return;
		}

		float quality = component->getAttributeValue("mechanism_quality");
		uint64 chosen = droidSuiBox->getMenuObjectID(menuID);
		this->targetPlanet = pl->getZoneServer()->getResourceManager()->getPlanetByIndex(chosen);
		if (pl->getZoneServer()->getZone(targetPlanet) == nullptr) {
			player->sendSystemMessage("That planet is offline. Your survey tool and droid were not used.");
			cancelSession();
			return;
		}
		int duration = 1000 * (3600 - (27 * quality));
		int minutes = duration/60000;

		StringBuffer buffer;
		buffer << "Droid sent, ETA for the report is ";
		buffer << minutes;
		buffer << " minutes.";
		pl->sendSystemMessage(buffer.toString());

		// The scheduled task publishes only when the survey actually completes.
		ManagedReference<InterplanetarySurvey*> data = new InterplanetarySurvey();
		Time expireTime;
		uint64 currentTime = expireTime.getMiliTime();

		data->setPlanet(this->targetPlanet);
		data->setSurveyToolType(tool->getToolType());
		data->setRequestor(pl->getFirstName());
		data->setCurTime(static_cast<int>(currentTime));
		data->setTimeStamp(duration);
		data->setSurveyType(tool->getSurveyType());

		Reference<InterplanetarySurveyTask*> task = new InterplanetarySurveyTask(data.get());
		task->schedule(duration);

		ObjectManager::instance()->persistObject(data, 1, "surveys");

		tool->destroyObjectFromWorld(true);
		tool->destroyObjectFromDatabase(true);

		tangibleObject->decreaseUseCount();
		cancelSession();
	}
}
