/*
 * VehicleObjectImplementation.cpp
 *
 *  Created on: 10/04/2010
 *      Author: victor
 */

#include "server/zone/objects/creature/VehicleObject.h"
#include "server/zone/objects/creature/VehiclePassengers.h"
#include "templates/creature/VehicleObjectTemplate.h"
#include "templates/params/creature/CreatureState.h"
#include "server/zone/ZoneServer.h"
#include "server/zone/managers/player/PlayerManager.h"
#include "server/zone/managers/planet/PlanetManager.h"
#include "server/zone/managers/collision/CollisionManager.h"
#include "server/zone/managers/collision/IntersectionResults.h"
#include "server/zone/packets/object/ObjectMenuResponse.h"
#include "server/zone/packets/creature/CreatureObjectDeltaMessage3.h"
#include "server/zone/objects/creature/CreatureObject.h"
#include "server/zone/objects/player/PlayerObject.h"
#include "server/zone/Zone.h"
#include "server/zone/objects/player/sui/listbox/SuiListBox.h"
#include "server/zone/managers/structure/StructureManager.h"
#include "server/zone/objects/area/ActiveArea.h"
#include "server/zone/objects/region/CityRegion.h"
#include "server/zone/objects/region/Region.h"
#include "server/zone/objects/creature/sui/RepairVehicleSuiCallback.h"
#include "templates/customization/AssetCustomizationManagerTemplate.h"


int VehiclePassengers::capacity(SceneObject* vehicle) {
	if (vehicle == nullptr || !vehicle->isVehicleObject())
		return 0;

	auto data = dynamic_cast<VehicleObjectTemplate*>(vehicle->getObjectTemplate());
	int seats = data != nullptr ? data->getPassengerCapacity() : 0;
	return seats > 0 && seats <= PlayerArrangement::PASSENGER_LAST - PlayerArrangement::PASSENGER_FIRST + 1 ? seats : 0;
}

int VehiclePassengers::findSeat(CreatureObject* vehicle, CreatureObject* player) {
	const int seats = capacity(vehicle);
	if (seats == 0 || player == nullptr || !player->isPlayerCreature() || player->getObjectTemplate() == nullptr ||
			!player->isOnline() || player->getParent() != nullptr ||
			player->isDead() || player->isIncapacitated() || player->isRidingMount() ||
			!player->isGrouped() || player->isInCombat() || vehicle->isDisabled() || !vehicle->hasRidingCreature() ||
			vehicle->getZone() == nullptr || vehicle->getZone() != player->getZone())
		return -1;

	auto driver = vehicle->getLinkedCreature().get();
	if (driver == nullptr || driver == player || !driver->isPlayerCreature() || !driver->isOnline() ||
			driver->isDead() || driver->isIncapacitated() || driver->getZone() != vehicle->getZone() ||
			driver->getParent().get() != vehicle || vehicle->getSlottedObject("rider") != driver.get() ||
			!driver->isRidingMount() || driver->getGroupID() != player->getGroupID())
		return -1;

	for (int i = 0; i < seats; ++i) {
		int seat = PlayerArrangement::PASSENGER_FIRST + i;
		const String slot = PlayerArrangement::passengerSlot(seat);
		if (vehicle->getSlottedObject(slot) != nullptr)
			continue;

		// transferObject removes the player from the zone before looking up the arrangement.
		int index = seat - PlayerArrangement::RIDER;
		if (!vehicle->hasSlotDescriptor(slot) || index >= player->getArrangementDescriptorSize())
			return -1;

		const Vector<String>* descriptors = player->getArrangementDescriptor(index);
		if (descriptors == nullptr || descriptors->size() != 1 || descriptors->get(0) != slot)
			return -1;

		return seat;
	}

	return -1;
}

void VehiclePassengers::finishDismount(CreatureObject* player) {
	player->updateToDatabase();
	player->updateCooldownTimer("mount_dismount", 2000);
	player->setNextAllowedMoveTime(500);
	player->updateRunSpeed();

	// The client scales mounted characters. Restore the original height on exit.
	if (player->getHeight() != 1.f) {
		auto delta3 = new CreatureObjectDeltaMessage3(player);
		delta3->addFloatUpdate(0x0E, 1.f);
		delta3->updateHeight();
		delta3->close();
		player->sendMessage(delta3);
	}
}

bool VehiclePassengers::leave(CreatureObject* passenger, SceneObject* vehicle) {
	// Both objects are locked. Passengers never apply the driver's movement modifiers.
	if (passenger == nullptr || vehicle == nullptr || passenger->getParent().get() != vehicle || !vehicle->isVehicleObject() ||
			!PlayerArrangement::isPassenger(passenger->getContainmentType()))
		return false;

	auto zone = vehicle->getZone();
	if (zone == nullptr)
		return false;

	Vector3 position = vehicle->getPosition();
	auto planet = zone->getPlanetManager();
	if (planet != nullptr && planet->getTerrainManager() != nullptr) {
		IntersectionResults intersections;
		auto closeObjects = (CloseObjectsVector*)passenger->getCloseObjects();
		CollisionManager::getWorldFloorCollisions(position.getX(), position.getY(), zone, &intersections, closeObjects);
		position.setZ(planet->findClosestWorldFloor(position.getX(), position.getY(), position.getZ(), passenger->getSwimHeight(), &intersections, closeObjects));
	}

	passenger->setPosition(position);
	if (!zone->transferObject(passenger, -1, false, false, false))
		return false;

	passenger->setContainmentType(-1);
	passenger->setCurrentSpeed(0.f);
	passenger->updateWorldPosition();
	passenger->clearState(CreatureState::RIDINGMOUNT);
	passenger->teleport(position.getX(), position.getZ(), position.getY(), 0);
	auto zoneServer = passenger->getZoneServer();
	if (zoneServer != nullptr && zoneServer->getPlayerManager() != nullptr)
		zoneServer->getPlayerManager()->updateSwimmingState(passenger, position.getZ());

	finishDismount(passenger);
	return true;
}

bool VehiclePassengers::eject(SceneObject* vehicle, bool onlyUngrouped) {
	bool success = true;
	forEach(vehicle, [=, &success](CreatureObject* passenger) {
		Locker locker(passenger, vehicle);
		if (passenger->getParent().get() != vehicle)
			return;

		if (onlyUngrouped) {
			auto driver = vehicle->getSlottedObject("rider").castTo<CreatureObject*>();
			if (driver != nullptr && driver->isGrouped() && driver->getGroupID() == passenger->getGroupID())
				return;
		}

		if (!leave(passenger, vehicle))
			success = false;
	});
	return success;
}

void VehiclePassengers::dismountForTransfer(CreatureObject* player) {
	auto vehicle = player->getParent().get();
	if (capacity(vehicle) > 0) {
		Locker locker(vehicle, player);
		if (player->getParent().get() != vehicle)
			return;

		// A forced transfer can happen during the two-second mount cooldown.
		if (PlayerArrangement::isPassenger(player->getContainmentType())) {
			leave(player, vehicle);
			return;
		}

		eject(vehicle);
		player->updateCooldownTimer("mount_dismount", 0);
	}

	player->dismount();
}

void VehicleObjectImplementation::fillObjectMenuResponse(ObjectMenuResponse* menuResponse, CreatureObject* player) {
	auto ghost = player != nullptr ? player->getPlayerObject() : nullptr;
	if (ghost == nullptr)
		return;

	if (linkedCreature != player) {
		if (player->getParent().get() == asCreatureObject() && PlayerArrangement::isPassenger(player->getContainmentType())) {
			menuResponse->addRadialMenuItem(206, 3, "Exit vehicle");
			return;
		} else if (VehiclePassengers::findSeat(asCreatureObject(), player) != -1) {
			menuResponse->addRadialMenuItem(205, 3, "Board as passenger");
			return;
		}

		if (!ghost->isPrivileged())
			return;
	}

	menuResponse->addRadialMenuItem(205, 1, "@pet/pet_menu:menu_enter_exit");
	menuResponse->addRadialMenuItem(61, 3, "");

	if (ghost->isPrivileged() || (checkInRangeGarage() && !isDisabled()))
		menuResponse->addRadialMenuItem(62, 3, "@pet/pet_menu:menu_repair_vehicle"); //Repair Vehicle
}

void VehicleObjectImplementation::fillAttributeList(AttributeListMessage* alm, CreatureObject* object){

	alm->insertAttribute("armorrating", "@obj_attr_n:armor_pierce_none"); //None

	StringBuffer kin;
	kin << Math::getPrecision(getKinetic(),1) << "%";
	alm->insertAttribute("cat_armor_special_protection.armor_eff_kinetic", kin.toString());

	StringBuffer ene;
	ene << Math::getPrecision(getEnergy(),1) << "%";
	alm->insertAttribute("cat_armor_effectiveness.armor_eff_energy", ene.toString());

	StringBuffer bla;
	bla << Math::getPrecision(getBlast(),1) << "%";
	alm->insertAttribute("cat_armor_effectiveness.armor_eff_blast", bla.toString());

	StringBuffer stu;
	stu << Math::getPrecision(getStun(),1) << "%";
	alm->insertAttribute("cat_armor_effectiveness.armor_eff_stun", stu.toString());

	StringBuffer lig;
	lig << Math::getPrecision(getLightSaber(),1) << "%";
	alm->insertAttribute("cat_armor_effectiveness.armor_eff_restraint", lig.toString());

	StringBuffer hea;
	hea << Math::getPrecision(getHeat(),1) << "%";
	alm->insertAttribute("cat_armor_effectiveness.armor_eff_elemental_heat", hea.toString());

	StringBuffer col;
	col << Math::getPrecision(getCold(),1) << "%";
	alm->insertAttribute("cat_armor_effectiveness.armor_eff_elemental_cold", col.toString());

	StringBuffer aci;
	aci << Math::getPrecision(getAcid(),1) << "%";
	alm->insertAttribute("cat_armor_effectiveness.armor_eff_elemental_acid", aci.toString());

	StringBuffer ele;
	ele << Math::getPrecision(getElectricity(),1) << "%";
	alm->insertAttribute("cat_armor_effectiveness.armor_eff_elemental_electrical", ele.toString());

	ManagedReference<CreatureObject* > linkedCreature = this->linkedCreature.get();
	if( linkedCreature == nullptr )
		return;

	alm->insertAttribute("@obj_attr_n:owner", linkedCreature->getFirstName());

}

void VehicleObjectImplementation::notifyInsertToZone(Zone* zone) {
	SceneObjectImplementation::notifyInsertToZone(zone);

	if( this->linkedCreature == nullptr )
		return;

	ManagedReference<CreatureObject* > linkedCreature = this->linkedCreature.get();
	if( linkedCreature == nullptr )
		return;

	// Decay customized paint (if any)
	if (paintCount > 0){

		// Paint starts to fade when there are 4 calls left
		if (paintCount <= 4){

			// Send player notification of decay
			if( paintCount == 1 ){
				linkedCreature->sendSystemMessage("@pet/pet_menu:customization_gone_veh"); // "Your vehicle's customization has completely faded away."
			}
			else{
				linkedCreature->sendSystemMessage("@pet/pet_menu:customization_fading_veh"); // "Your vehicle's customization is fading away."
			}

			// Fade color to white
			String appearanceFilename = getObjectTemplate()->getAppearanceFilename();
			VectorMap<String, Reference<CustomizationVariable*> > variables;
			AssetCustomizationManagerTemplate::instance()->getCustomizationVariables(appearanceFilename.hashCode(), variables, false);
			for(int i = 0; i< variables.size(); ++i){
				String varkey = variables.elementAt(i).getKey();
				if (varkey.contains("color")){
					setCustomizationVariable(varkey, paintCount-1, true); // Palette values 3,2,1,0 are grey->white
				}
			}
		}
		--paintCount;
	}

	if (isRentalVehicle()) {
		--rentalUses;

		if (rentalUses < 1) {
			StringIdChatParameter param("pet/pet_menu", "uses_left_last");
			linkedCreature->sendSystemMessage(param);
		} else {
			StringIdChatParameter param("pet/pet_menu", "uses_left");
			param.setDI(rentalUses);
			linkedCreature->sendSystemMessage(param);
		}
	}
}

bool VehicleObjectImplementation::checkInRangeGarage() {
	Reference<SceneObject*> garage = StructureManager::instance()->getInRangeParkingGarage(_this.getReferenceUnsafeStaticCast());

	if (garage == nullptr)
		return false;

	return true;
}


int VehicleObjectImplementation::handleObjectMenuSelect(CreatureObject* player, byte selectedID) {
	if (selectedID == 205 && linkedCreature != player && !player->isRidingMount()) {
		player->executeObjectControllerAction(STRING_HASHCODE("mount"), getObjectID(), "");
	} else if (selectedID == 206 && player->getParent().get() == asCreatureObject() && PlayerArrangement::isPassenger(player->getContainmentType())) {
		player->dismount();
	} else if (selectedID == 61 && linkedCreature == player) {
		unlock();

		try {
			ManagedReference<ControlDevice* > strongRef = controlDevice.get();

			if (strongRef != nullptr)
				strongRef->storeObject(player);
		} catch (Exception& e) {

		} catch (...) {
			wlock(player);

			throw;
		}

		wlock(player);
	} else if (selectedID == 62 && (linkedCreature == player || (player->getPlayerObject() != nullptr && player->getPlayerObject()->isPrivileged()))) {
		repairVehicle(player);
	}

	return 0;
}

void VehicleObjectImplementation::sendMessage(BasePacket* msg) {
	ManagedReference<CreatureObject* > linkedCreature = this->linkedCreature.get();

	if (linkedCreature != nullptr && linkedCreature->getParent().get() == _this.getReferenceUnsafeStaticCast())
		linkedCreature->sendMessage(msg);
	else {
#ifdef LOCKFREE_BCLIENT_BUFFERS
		if (!msg->getReferenceCount())
#endif
			delete msg;
	}
}

void VehicleObjectImplementation::repairVehicle(CreatureObject* player) {
	if (player == nullptr)
		return;

	// check if the vehicle requires repairs
	if (getConditionDamage() == 0) {
		player->sendSystemMessage("@pet/pet_menu:undamaged_vehicle"); //The targeted vehicle does not require any repairs at the moment.
		return;
	}

	if (!player->getPlayerObject()->isPrivileged()) {
		// Check for Garage in Range
		if (!checkInRangeGarage()) {
			player->sendSystemMessage("@pet/pet_menu:repair_unrecognized_garages"); //Your vehicle does not recognize any local garages. Try again in a garage repair zone.
			return;
		}

		// Check if Vehicle is Disabled
		if (isDisabled()) {
			player->sendSystemMessage("@pet/pet_menu:cannot_repair_disabled"); //You may not repair a disabled vehicle.
			return;
		}

		//Need to check if they are city banned.
		ManagedReference<ActiveArea*> activeArea = getActiveRegion();

		if (activeArea == nullptr)
			return;

		if (activeArea->isCityRegion()) {
			Region* region = cast<Region*>(activeArea.get());

			ManagedReference<CityRegion*> cityRegion = region->getCityRegion().get();

			if (cityRegion != nullptr && cityRegion->isBanned(player->getObjectID())) {
				player->sendSystemMessage("@city/city:garage_banned"); //You are city banned and cannot use this garage.
				return;
			}
		}
	}

	sendRepairConfirmTo(player);
}

void VehicleObjectImplementation::sendRepairConfirmTo(CreatureObject* player) {
	ManagedReference<SuiListBox*> listbox = new SuiListBox(player, SuiWindowType::GARAGE_REPAIR);
    listbox->setCallback(new RepairVehicleSuiCallback(getZoneServer()));
	listbox->setPromptTitle("@pet/pet_menu:confirm_repairs_t"); //Confirm Vehicle Repairs
	listbox->setPromptText("@pet/pet_menu:vehicle_repair_d"); //You have chosen to repair your vehicle. Please review the listed details and confirm your selection.
	listbox->setUsingObject(_this.getReferenceUnsafeStaticCast());
	listbox->setCancelButton(true, "@cancel");

	int repairCost = calculateRepairCost(player);
	int totalFunds = player->getBankCredits();
	int tax = 0;

	ManagedReference<CityRegion*> city = getCityRegion().get();
	if(city != nullptr && city->getGarageTax() > 0){
		repairCost += repairCost * city->getGarageTax() / 100;
	}

	listbox->addMenuItem("@pet/pet_menu:vehicle_prompt " + getDisplayedName()); //Vehicle:
	listbox->addMenuItem("@pet/pet_menu:repair_cost_prompt " + String::valueOf(repairCost)); //Repair Cost:
	listbox->addMenuItem("@pet/pet_menu:total_funds_prompt " + String::valueOf(totalFunds)); //Total Funds Available:

	player->getPlayerObject()->addSuiBox(listbox);
	player->sendMessage(listbox->generateMessage());
}

int VehicleObjectImplementation::calculateRepairCost(CreatureObject* player) {
	if (player->getPlayerObject()->isPrivileged())
		return 0;

	return getConditionDamage() * 4;
}

int VehicleObjectImplementation::inflictDamage(TangibleObject* attacker, int damageType, float damage, bool destroy, bool notifyClient, bool isCombatAction) {
	return TangibleObjectImplementation::inflictDamage(attacker, damageType, damage, destroy, notifyClient, isCombatAction);
}

int VehicleObjectImplementation::inflictDamage(TangibleObject* attacker, int damageType, float damage, bool destroy, const String& xp, bool notifyClient, bool isCombatAction) {
	return TangibleObjectImplementation::inflictDamage(attacker, damageType, damage, destroy, xp, notifyClient, isCombatAction);
}

int VehicleObjectImplementation::healDamage(TangibleObject* healer, int damageType, int damage, bool notifyClient) {
	return TangibleObjectImplementation::healDamage(healer, damageType, damage, notifyClient);
}

int VehicleObjectImplementation::notifyObjectDestructionObservers(TangibleObject* attacker, int condition, bool isCombatAction) {
	VehiclePassengers::eject(asCreatureObject());
	unlock();

	ManagedReference<CreatureObject* > linkedCreature = this->linkedCreature.get();

	if (linkedCreature != nullptr) {
		if (!isDisabled())
			linkedCreature->sendSystemMessage("@pet/pet_menu:veh_disabled");

		try {
			if (attacker != _this.getReferenceUnsafeStaticCast()) {
				Locker clocker(linkedCreature, attacker);

				if (linkedCreature->getParent().get() == asCreatureObject()) {
					linkedCreature->updateCooldownTimer("mount_dismount", 0);
					linkedCreature->dismount();
				}

			} else {
				Locker locker(linkedCreature);

				if (linkedCreature->getParent().get() == asCreatureObject()) {
					linkedCreature->updateCooldownTimer("mount_dismount", 0);
					linkedCreature->dismount();
				}
			}


		} catch (Exception& e) {
		}
	}

	if (attacker != _this.getReferenceUnsafeStaticCast())
		wlock(attacker);
	else
		wlock();

	return CreatureObjectImplementation::notifyObjectDestructionObservers(attacker, condition, false);
}

bool VehicleObject::isVehicleObject() {
	return true;
}

bool VehicleObjectImplementation::isVehicleObject() {
	return true;
}
