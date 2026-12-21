/*
 * TangibleObjectMenuComponent.cpp
 *
 *  Created on: 26/05/2011
 *      Author: victor
 */

#include "TangibleObjectMenuComponent.h"
#include "server/zone/objects/player/sessions/SlicingSession.h"
#include "server/zone/packets/object/ObjectMenuResponse.h"
#include "server/zone/objects/player/PlayerObject.h"

void TangibleObjectMenuComponent::fillObjectMenuResponse(SceneObject* sceneObject, ObjectMenuResponse* menuResponse, CreatureObject* player) const {
	ObjectMenuComponent::fillObjectMenuResponse(sceneObject, menuResponse, player);

	uint32 gameObjectType = sceneObject->getGameObjectType();

	if (!sceneObject->isTangibleObject())
		return;

	TangibleObject* tano = cast<TangibleObject*>( sceneObject);
	if (player->isPlayerCreature() && player->getSlottedObject("hat") == tano && tano->getParent() == player) {
		bool hidden = player->isWearableHidden(tano->getObjectID());
		menuResponse->addRadialMenuItem(hidden ? 225 : 224, 3, hidden ? "Show Headwear" : "Hide Headwear");
	}

	if (player->isPlayerCreature() && tano->isWearableContainerObject() &&
			tano->getParent() == player && tano->getContainmentType() != -1) {
		menuResponse->addRadialMenuItem(player->isBackpackHidden(tano->getObjectID()) ? 223 : 222,
				3, player->isBackpackHidden(tano->getObjectID()) ? "Show Backpack" : "Hide Backpack");
	}

	if (player->isPlayerCreature() && tano->isWearableObject() && !tano->isWearableContainerObject()) {
		if (player->isAppearanceInventoryItem(tano)) {
			if (player->isAppearanceEquipped(tano->getObjectID()))
				menuResponse->addRadialMenuItem(221, 3, "Remove Appearance");
			else
				menuResponse->addRadialMenuItem(220, 3, "Equip Appearance");
		}
	}

	// Figure out what the object is and if its able to be Sliced.
	if(tano->isSliceable() && !tano->isSecurityTerminal()) { // Check to see if the player has the correct skill level

		bool hasSkill = true;
		ManagedReference<SceneObject*> inventory = player->getSlottedObject("inventory");

		if ((gameObjectType == SceneObjectType::PLAYERLOOTCRATE) && !player->hasEffectiveSkill("combat_smuggler_novice"))
			hasSkill = false;
		else if (sceneObject->isContainerObject())
			hasSkill = false; // Let the container handle our slice menu
		else if (sceneObject->isMissionTerminal() && !player->hasEffectiveSkill("combat_smuggler_slicing_01"))
			hasSkill = false;
		else if (sceneObject->isWeaponObject() && (!inventory->hasObjectInContainer(sceneObject->getObjectID()) || !player->hasEffectiveSkill("combat_smuggler_slicing_02")))
			hasSkill = false;
		else if (sceneObject->isArmorObject() && (!inventory->hasObjectInContainer(sceneObject->getObjectID()) || !player->hasEffectiveSkill("combat_smuggler_slicing_03")))
			hasSkill = false;

		if(hasSkill)
			menuResponse->addRadialMenuItem(69, 3, "@slicing/slicing:slice"); // Slice
	}

	if (player->getPlayerObject() != nullptr && player->getPlayerObject()->isPrivileged()) {
		/// Viewing components used to craft item, for admins
		ManagedReference<SceneObject*> container = tano->getSlottedObject("crafted_components");

		if (container != nullptr && container->getContainerObjectsSize() > 0) {
			SceneObject* satchel = container->getContainerObject(0);

			if (satchel != nullptr && satchel->getContainerObjectsSize() > 0) {
				menuResponse->addRadialMenuItem(79, 3, "@ui_radial:ship_manage_components"); // View Components
			}
		}
	}

	ManagedReference<SceneObject*> parent = tano->getParent().get();
	if (parent != nullptr && parent->getGameObjectType() == SceneObjectType::STATICLOOTCONTAINER) {
		menuResponse->addRadialMenuItem(10, 3, "@ui_radial:item_pickup"); //Pick up
	}
}

int TangibleObjectMenuComponent::handleObjectMenuSelect(SceneObject* sceneObject, CreatureObject* player, byte selectedID) const {
	if (!sceneObject->isTangibleObject())
		return 0;

	TangibleObject* tano = cast<TangibleObject*>( sceneObject);
	if (selectedID == 224 || selectedID == 225) {
		if (player->isPlayerCreature() && player->getSlottedObject("hat") == tano)
			player->setWearableHidden(tano, selectedID == 224);
		return 0;
	}

	if (selectedID == 222 || selectedID == 223) {
		if (player->isPlayerCreature() && tano->isWearableContainerObject())
			player->setBackpackHidden(tano, selectedID == 222);
		return 0;
	}

	if ((selectedID == 220 || selectedID == 221) && player->isPlayerCreature() &&
			tano->isWearableObject() && !tano->isWearableContainerObject()) {
		if (!player->isAppearanceInventoryItem(tano))
			return 0;

		if (selectedID == 220)
			player->equipAppearance(tano);
		else if (player->isAppearanceEquipped(tano->getObjectID()))
			player->clearAppearance(true, tano->getObjectID());
		return 0;
	}


	if (selectedID == 69 && player->hasEffectiveSkill("combat_smuggler_novice") ) { // Slice [PlayerLootCrate]
		if (player->containsActiveSession(SessionFacadeType::SLICING)) {
			player->sendSystemMessage("@slicing/slicing:already_slicing");
			return 0;
		}

		//Create Session
		ManagedReference<SlicingSession*> session = new SlicingSession(player);
		session->initalizeSlicingMenu(player, tano);

		return 0;
	} else if (selectedID == 79) { // See components (admin)
		if(player->getPlayerObject() != nullptr && player->getPlayerObject()->isPrivileged()) {

			SceneObject* container = tano->getSlottedObject("crafted_components");
			if(container != nullptr) {

				if(container->getContainerObjectsSize() > 0) {

					SceneObject* satchel = container->getContainerObject(0);

					if(satchel != nullptr) {

						satchel->sendWithoutContainerObjectsTo(player);
						satchel->openContainerTo(player);

					} else {
						player->sendSystemMessage("There is no satchel this container");
					}
				} else {
					player->sendSystemMessage("There are no items in this container");
				}
			} else {
				player->sendSystemMessage("There is no component container in this object");
			}
		}

		return 0;
	}else
		return ObjectMenuComponent::handleObjectMenuSelect(sceneObject, player, selectedID);

}

