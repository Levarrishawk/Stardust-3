/*
 * ImageDesignSessionImplementation.cpp
 *
 *  Created on: Feb 2, 2011
 *      Author: Polonel
 */

#include "engine/engine.h"
#include "server/zone/ZoneServer.h"
#include "server/zone/managers/player/PlayerManager.h"
#include "server/zone/managers/skill/imagedesign/ImageDesignManager.h"
#include "server/zone/objects/player/PlayerObject.h"
#include "server/zone/objects/player/events/ImageDesignTimeoutEvent.h"
#include "server/zone/objects/player/sessions/ImageDesignPositionObserver.h"
#include "server/zone/objects/player/sessions/ImageDesignSession.h"
#include "server/zone/objects/player/sessions/MigrateStatsSession.h"
#include "server/zone/packets/object/ImageDesignMessage.h"
#include "server/zone/objects/player/PlayerObject.h"
#include "server/zone/objects/transaction/TransactionLog.h"
#include "server/zone/managers/skill/SkillModManager.h"
#include "templates/manager/TemplateManager.h"
#include "server/zone/packets/scene/SceneObjectDestroyMessage.h"

// #define DEBUG_ID

void ImageDesignSessionImplementation::initializeTransientMembers() {
	FacadeImplementation::initializeTransientMembers();
}

int ImageDesignSessionImplementation::cancelSession() {
	ManagedReference<CreatureObject*> designerCreature = this->designerCreature.get();
	ManagedReference<CreatureObject*> targetCreature = this->targetCreature.get();

	if (vendorPreview != nullptr) {
		ManagedReference<CreatureObject*> preview = vendorPreview;
		vendorPreview = nullptr;
		Locker locker(preview);
		if (designerCreature != nullptr)
			designerCreature->sendMessage(new SceneObjectDestroyMessage(preview));
		preview->setZone(nullptr);
		preview->destroyObjectFromDatabase(true);
	}

	if (designerCreature != nullptr) {
		for (int i = 0; i < vendorSkillMods.size(); ++i) {
			designerCreature->removeSkillMod(SkillModManager::VENDORIMAGEDESIGN, vendorSkillMods.elementAt(i).getKey(), vendorSkillMods.elementAt(i).getValue());
		}
		vendorSkillMods.removeAll();

		designerCreature->dropActiveSession(SessionFacadeType::IMAGEDESIGN);

		if (positionObserver != nullptr)
			designerCreature->dropObserver(ObserverEventType::POSITIONCHANGED, positionObserver);
	}

	if (targetCreature != nullptr) {
		targetCreature->dropActiveSession(SessionFacadeType::IMAGEDESIGN);

		if (positionObserver != nullptr)
			targetCreature->dropObserver(ObserverEventType::POSITIONCHANGED, positionObserver);
	}

	dequeueIdTimeoutEvent();
	if (vendorDesignSession) {
		this->designerCreature = nullptr;
		this->targetCreature = nullptr;
	}

	return 0;
}

void ImageDesignSessionImplementation::startImageDesign(CreatureObject* designer, CreatureObject* targetPlayer) {
	bool vendorDesign = targetPlayer->isVendor();
	if (vendorDesign) {
		if (!ImageDesignManager::canDesignVendor(designer, targetPlayer))
			return;
		vendorDesignSession = true;

		designerCreature = designer;
		targetCreature = targetPlayer;

		// The editor needs a player client template for its preview and hair catalogue.
		// The real vendor remains the session target; this copy is sent only to its owner.
		auto playerTemplate = TemplateManager::instance()->getTemplate(ImageDesignManager::getCustomizationTemplateCRC(targetPlayer));
		auto zoneServer = designer->getZoneServer();
		if (playerTemplate == nullptr || zoneServer == nullptr) {
			cancelSession();
			return;
		}

		vendorPreview = zoneServer->createObject(targetPlayer->getServerObjectCRC(), 0).castTo<CreatureObject*>();
		if (vendorPreview == nullptr) {
			designer->sendSystemMessage("Unable to create the vendor Image Design preview.");
			cancelSession();
			return;
		}

		ManagedReference<CreatureObject*> preview = vendorPreview;
		Locker previewLocker(preview, designer);
		vendorPreview->setClientObjectCRC(playerTemplate->getClientObjectCRC());
		vendorPreview->setCustomObjectName(targetPlayer->getDisplayedName(), false);
		float previewHeight = Math::max(playerTemplate->getMinScale(), Math::min(targetPlayer->getHeight(), playerTemplate->getMaxScale()));
		vendorPreview->setHeight(previewHeight, false);
		info(true) << "Vendor Image Design preview: vendor=" << targetPlayer->getObjectID()
				<< " height=" << targetPlayer->getHeight() << " previewHeight=" << previewHeight
				<< " minScale=" << playerTemplate->getMinScale() << " maxScale=" << playerTemplate->getMaxScale();
		String customization;
		targetPlayer->getCustomizationString(customization);
		vendorPreview->setCustomizationString(customization);

		SortedVector<uint64> copiedObjects;
		copiedObjects.setNoDuplicateInsertPlan();
		ManagedReference<SceneObject*> vendorHair = targetPlayer->getSlottedObject("hair");
		for (int i = 0; i < targetPlayer->getSlottedObjectsSize(); ++i) {
			ManagedReference<SceneObject*> equipped = targetPlayer->getSlottedObject(i);
			if (equipped == nullptr || !equipped->isTangibleObject() ||
					(!equipped->isWearableObject() && !equipped->isWearableContainerObject() && !equipped->isWeaponObject() && equipped != vendorHair) ||
					copiedObjects.put(equipped->getObjectID()) == -1)
				continue;

			Locker equippedLocker(equipped, targetPlayer);
			ManagedReference<TangibleObject*> copy = zoneServer->createObject(equipped->getServerObjectCRC(), 0).castTo<TangibleObject*>();
			if (copy == nullptr) {
				cancelSession();
				return;
			}

			Locker copyLocker(copy, vendorPreview);
			equipped->asTangibleObject()->getCustomizationString(customization);
			copy->setCustomizationString(customization);
			if (!vendorPreview->transferObject(copy, equipped->getContainmentType(), false)) {
				copy->destroyObjectFromDatabase(true);
				cancelSession();
				return;
			}
		}

		vendorPreview->initializePosition(targetPlayer->getPositionX(), targetPlayer->getPositionZ(), targetPlayer->getPositionY());
		vendorPreview->setDirection(*targetPlayer->getDirection());
		vendorPreview->setContainmentType(targetPlayer->getContainmentType());
		ManagedReference<SceneObject*> vendorParent = targetPlayer->getParent().get();
		// Send the vendor's cell and local position so the client's range check succeeds.
		// These references provide packet context without inserting the preview into the world.
		vendorPreview->setParent(vendorParent, false);
		vendorPreview->setZone(designer->getZone());
		vendorPreview->sendTo(designer, true);
		vendorPreview->setParent(nullptr, false);
		vendorPreview->setZone(nullptr);

		// The native Image Design window reads the designer's skill modifiers.
		VectorMap<String, int> mods;
		ImageDesignManager::getVendorDesignSkillMods(mods);
		for (int i = 0; i < mods.size(); ++i) {
			const String& name = mods.elementAt(i).getKey();
			int bonus = Math::max(0, mods.elementAt(i).getValue() - designer->getSkillMod(name));
			if (bonus > 0) {
				vendorSkillMods.put(name, bonus);
				designer->addSkillMod(SkillModManager::VENDORIMAGEDESIGN, name, bonus);
			}
		}
	}

	sessionStartTime.updateToCurrentTime();

	uint64 designerTentID = 0; // Equals False, that controls if you can stat migrate or not (only in a Salon).
	uint64 targetTentID = 0;

	ManagedReference<SceneObject*> obj = vendorDesign ? nullptr : designer->getParentRecursively(SceneObjectType::SALONBUILDING);

	if (obj != nullptr) // If they are in a salon, enable the tickmark for stat migration.
		designerTentID = obj->getObjectID();

	if (designerTentID != 0) {
		obj = targetPlayer->getParentRecursively(SceneObjectType::SALONBUILDING);

		if (obj != nullptr)
			targetTentID = obj->getObjectID();

		if (targetTentID != 0) {
			positionObserver = new ImageDesignPositionObserver(_this.getReferenceUnsafeStaticCast());

			designer->registerObserver(ObserverEventType::POSITIONCHANGED, positionObserver);

			if (targetPlayer != designer)
				targetPlayer->registerObserver(ObserverEventType::POSITIONCHANGED, positionObserver);
		}
	}

	if (targetTentID == 0 || designerTentID == 0) {
		targetTentID = 0;
		designerTentID = 0;
	}

	designer->addActiveSession(SessionFacadeType::IMAGEDESIGN, _this.getReferenceUnsafeStaticCast());

	String holoemote;
	PlayerObject* ghost = targetPlayer->getPlayerObject();

	if (ghost != nullptr) {
		holoemote = ghost->getInstalledHoloEmote();
	}

	ImageDesignStartMessage* msg = new ImageDesignStartMessage(designer, designer, vendorDesign ? vendorPreview.get() : targetPlayer, designerTentID, holoemote);
	designer->sendMessage(msg);

	if (designer != targetPlayer) {
		targetPlayer->addActiveSession(SessionFacadeType::IMAGEDESIGN, _this.getReferenceUnsafeStaticCast());

		if (!vendorDesign) {
			ImageDesignStartMessage* msg2 = new ImageDesignStartMessage(targetPlayer, designer, targetPlayer, targetTentID, holoemote);
			targetPlayer->sendMessage(msg2);
		}
	}

	designerCreature = designer;
	targetCreature = targetPlayer;

	idTimeoutEvent = new ImageDesignTimeoutEvent(_this.getReferenceUnsafeStaticCast());
	if (vendorDesign)
		idTimeoutEvent->schedule(600000);

#ifdef DEBUG_ID
	info(true) << "startImageDesign - for Target Player: " << targetPlayer->getFirstName() << " Target Tent ID = " <<  targetTentID << " Designer Tent ID = " << designerTentID << " Holoemote = " << holoemote;
#endif
}

void ImageDesignSessionImplementation::updateImageDesign(CreatureObject* updater, uint64 designer, uint64 targetPlayer, uint64 tent, int type, const ImageDesignData& data) {
	ManagedReference<CreatureObject*> strongReferenceTarget = targetCreature.get();
	ManagedReference<CreatureObject*> strongReferenceDesigner = designerCreature.get();

	if (strongReferenceTarget == nullptr || strongReferenceDesigner == nullptr)
		return;

#ifdef DEBUG_ID
	info(true) << "---------- updateImageDesign called for Target Player: " << strongReferenceTarget->getFirstName() << " ----------";
#endif

	Locker locker(strongReferenceDesigner);
	Locker clocker(strongReferenceTarget, strongReferenceDesigner);

	bool vendorDesign = vendorDesignSession;
	if (vendorDesign && (vendorPreview == nullptr || designer != strongReferenceDesigner->getObjectID() ||
			targetPlayer != vendorPreview->getObjectID() || updater != strongReferenceDesigner ||
			!ImageDesignManager::canDesignVendor(strongReferenceDesigner, strongReferenceTarget) ||
			strongReferenceDesigner->getZone() == nullptr || strongReferenceDesigner->getZone() != strongReferenceTarget->getZone() ||
			!strongReferenceDesigner->isInRange(strongReferenceTarget, 6) || strongReferenceTarget->isDead())) {
		cancelImageDesign(strongReferenceDesigner->getObjectID(), strongReferenceTarget->getObjectID(), 0, type, data);
		return;
	}

	imageDesignData = data;
	if (vendorDesign)
		imageDesignData.acceptVendorDesign();

	CreatureObject* targetObject = nullptr;

	if (updater == strongReferenceDesigner)
		targetObject = strongReferenceTarget;
	else
		targetObject = strongReferenceDesigner;

	bool statMig = imageDesignData.isStatMigrationRequested();
	bool designerAccepted = imageDesignData.isAcceptedByDesigner();
	if (vendorDesign)
		statMig = false;

	// Check time since session started to ensure timer is not bypassed client side
	if (statMig && strongReferenceDesigner != strongReferenceTarget) {
		uint64 timeElapsed = sessionStartTime.miliDifference() / 1000;
		int remainingTime = (4 * 60) - timeElapsed;

#ifdef DEBUG_ID
		info(true) << "updateImageDesign - start time elapsed = " << timeElapsed << " with remining time of " << remainingTime;
#endif

		// Only Break the session if the ID attempts to accept prior to the enough time being elapsed
		if (designerAccepted && remainingTime > 0) {
			int minutes = remainingTime / 60;

			StringBuffer msg;
			msg << "Warning: You have attempted to bypass the stat migration timer. You must wait a total of 4 minutes before committing a migration to another player. Session Terminated with time remaining: ";

			if (minutes > 0)
				msg << minutes << " minutes and ";

			int seconds = remainingTime % 60;

			if (seconds == 1) {
				msg << seconds << " second.";
			} else {
				msg << seconds << " seconds.";
			}

			strongReferenceDesigner->sendSystemMessage(msg.toString());
			cancelSession();

			strongReferenceDesigner->error() << "Player has attempted to bypass the stat migration timer in the client -- Image Designer: " << strongReferenceDesigner->getFirstName() << " " << strongReferenceDesigner->getObjectID() << " Target Player: " << strongReferenceTarget->getFirstName() << " " << strongReferenceTarget->getObjectID() << " Message to Image Designer: " << msg.toString();

			return;
		}
	}

	// Validate the actual designer on both acceptance messages, before any transfer.
	if (type == 1 && designerAccepted && !ImageDesignManager::canApplyHair(strongReferenceDesigner, strongReferenceTarget, imageDesignData.getHairTemplate())) {
		strongReferenceDesigner->sendSystemMessage("This hairstyle is unavailable for the selected client or requires a different skill.");
		cancelImageDesign(strongReferenceDesigner->getObjectID(), strongReferenceTarget->getObjectID(), tent, type, data);
		return;
	}

	bool commitChanges = false;

	if (designerAccepted) {
		commitChanges = true;

		if (!vendorDesign && strongReferenceDesigner != strongReferenceTarget && !imageDesignData.isAcceptedByTarget()) {
			commitChanges = false;

			if (idTimeoutEvent == nullptr)
				idTimeoutEvent = new ImageDesignTimeoutEvent(_this.getReferenceUnsafeStaticCast());

			if (!idTimeoutEvent->isScheduled())
				idTimeoutEvent->schedule(120000); // 2 minutes
		} else {
			commitChanges = vendorDesign || doPayment();
		}
	}

	if (commitChanges) {
#ifdef DEBUG_ID
		info(true) << "updateImageDesign - COMMIT CHANGES.";
#endif

		int xpGranted = 0; // Minimum Image Design XP granted (base amount).

		if (statMig && strongReferenceDesigner != strongReferenceTarget && strongReferenceDesigner->getParentRecursively(SceneObjectType::SALONBUILDING) && strongReferenceDesigner->getParentRecursively(SceneObjectType::SALONBUILDING)) {
			ManagedReference<Facade*> facade = strongReferenceTarget->getActiveSession(SessionFacadeType::MIGRATESTATS);
			ManagedReference<MigrateStatsSession*> session = dynamic_cast<MigrateStatsSession*>(facade.get());

			if (session != nullptr) {
				session->migrateStats();
				xpGranted = 2000;

#ifdef DEBUG_ID
				info(true) << "updateImageDesign - Stats Migrated.";
#endif
			}
		}

		VectorMap<String, float>* bodyAttributes = imageDesignData.getBodyAttributesMap();
		VectorMap<String, uint32>* colorAttributes = imageDesignData.getColorAttributesMap();

		ImageDesignManager* imageDesignManager = ImageDesignManager::instance();

		if (imageDesignManager == nullptr) {
			cancelSession();
			return;
		}

		ManagedReference<TangibleObject*> currentHair = hairObject = strongReferenceTarget->getSlottedObject("hair").castTo<TangibleObject*>();

		// Session is updating hair style. Does not include color changes
		if (type == 1) {
			String oldCustomization;

			// First get current customization
			if (currentHair != nullptr)
				currentHair->getCustomizationString(oldCustomization);

			String hairTempString = imageDesignData.getHairTemplate();

			// Create new hair for the player. Returns nullptr if the creature type can be bald and that is selected.
			hairObject = imageDesignManager->createHairObject(strongReferenceDesigner, strongReferenceTarget, hairTempString, oldCustomization);

			if (!vendorDesign)
				strongReferenceDesigner->notifyObservers(ObserverEventType::IMAGEDESIGNHAIR, nullptr, 0);

			if (xpGranted < 100)
				xpGranted = 100;
		}

		int bodyAttSize= bodyAttributes->size();
		int colorAttSize = colorAttributes->size();

		// Modification type pulled from iff customization_data
		int modificationType = ImageDesignManager::NONE;

		if (bodyAttSize > 0) {
			for (int i = 0; i < bodyAttSize; ++i) {
				VectorMapEntry<String, float>* entry = &bodyAttributes->elementAt(i);
				imageDesignManager->updateCustomization(strongReferenceDesigner, entry->getKey(), entry->getValue(), modificationType, strongReferenceTarget);
			}
		}

		if (colorAttSize > 0) {
			for (int i = 0; i < colorAttSize; ++i) {
				VectorMapEntry<String, uint32>* entry = &colorAttributes->elementAt(i);
				imageDesignManager->updateColorCustomization(strongReferenceDesigner, entry->getKey(), entry->getValue(), hairObject, modificationType, strongReferenceTarget);
			}
		}

#ifdef DEBUG_ID
		info(true) << "updateImageDesign - Type: " << type << " Body Attributes Size = " << bodyAttSize << " Color Attributes = " << colorAttSize << " Modification Type = " << modificationType;
#endif

		// Set XP based on modifcation type
		switch(modificationType) {
			case ImageDesignManager::PHYSICAL: {
				if (xpGranted < 300)
					xpGranted = 300;
			}
			case ImageDesignManager::COSMETIC: {
				if (xpGranted < 100)
					xpGranted = 100;
			}
		}

		// apply hair changes
		if (hairObject != nullptr)
			imageDesignManager->updateHairObject(strongReferenceTarget, hairObject);

		// Add holo emote
		String holoemote = imageDesignData.getHoloEmote();

		if (!holoemote.isEmpty()) {
			PlayerObject* ghost = strongReferenceTarget->getPlayerObject();

			if (ghost != nullptr) {
				ghost->setInstalledHoloEmote(holoemote); // Also resets number of uses available

				strongReferenceTarget->sendSystemMessage("@image_designer:new_holoemote"); //"Congratulations! You have purchased a new Holo-Emote generator. Type '/holoemote help' for instructions."

				if (xpGranted < 100)
					xpGranted = 100;
			}
		}

		// Award XP.
		PlayerManager* playerManager = strongReferenceDesigner->getZoneServer()->getPlayerManager();

		if (!vendorDesign && playerManager != nullptr && xpGranted > 0) {
			if (strongReferenceDesigner == strongReferenceTarget) {
				xpGranted /= 2;
			}

			playerManager->awardExperience(strongReferenceDesigner, "imagedesigner", xpGranted, true);
		}

		// Keep the vendor preview available until the client receives acceptance.
		if (!vendorDesign)
			cancelSession();
	}

	if (vendorDesign)
		targetObject = strongReferenceDesigner;

	ImageDesignChangeMessage* message = new ImageDesignChangeMessage(targetObject->getObjectID(), designer, targetPlayer, tent, type);
	imageDesignData.insertToMessage(message);

	targetObject->sendMessage(message);
	if (vendorDesign && commitChanges)
		cancelSession();
}

bool ImageDesignSessionImplementation::doPayment() {
	ManagedReference<CreatureObject*> designerCreature = this->designerCreature.get();
	ManagedReference<CreatureObject*> targetCreature = this->targetCreature.get();

	int targetCredits = targetCreature->getCashCredits() + targetCreature->getBankCredits();

	uint32 requiredPayment = imageDesignData.getRequiredPayment();
	uint32 offeredPayment = imageDesignData.getOfferedPayment();
	uint32 paymentAmount = requiredPayment;

	if (paymentAmount < offeredPayment)
		paymentAmount = offeredPayment;

	// The client should prevent this, but in case it doesn't
	if (targetCredits < paymentAmount) {
		targetCreature->sendSystemMessage("You do not have enough credits to pay the required payment.");
		designerCreature->sendSystemMessage("Target does not have enough credits for the required payment.");

		cancelSession();

		return false;
	}

	if (paymentAmount <= targetCreature->getCashCredits()) {
		TransactionLog trx(targetCreature, designerCreature, TrxCode::IMAGEDESIGN, paymentAmount, true);
		targetCreature->subtractCashCredits(paymentAmount);
		designerCreature->addCashCredits(paymentAmount);
	} else {
		int requiredBankCredits = paymentAmount - targetCreature->getCashCredits();

		TransactionLog trxCash(targetCreature, designerCreature, TrxCode::IMAGEDESIGN, targetCreature->getCashCredits(), true);
		targetCreature->subtractCashCredits(targetCreature->getCashCredits());

		TransactionLog trxBank(targetCreature, designerCreature, TrxCode::IMAGEDESIGN, requiredBankCredits, true);
		trxBank.groupWith(trxCash);

		targetCreature->subtractBankCredits(requiredBankCredits);
		designerCreature->addCashCredits(paymentAmount);
	}

	return true;
}

void ImageDesignSessionImplementation::checkDequeueEvent(SceneObject* scene) {
	ManagedReference<CreatureObject*> designerCreature = this->designerCreature.get();
	ManagedReference<CreatureObject*> targetCreature = this->targetCreature.get();

	if (targetCreature == nullptr || designerCreature == nullptr)
		return;

	if (scene == designerCreature) {
		Locker clocker(targetCreature, designerCreature);

		if (targetCreature->getParentRecursively(SceneObjectType::SALONBUILDING) == nullptr || designerCreature->getParentRecursively(SceneObjectType::SALONBUILDING) == nullptr)
			return;
	} else if (scene == targetCreature) {
		Locker clocker(designerCreature, targetCreature);

		if (targetCreature->getParentRecursively(SceneObjectType::SALONBUILDING) == nullptr || designerCreature->getParentRecursively(SceneObjectType::SALONBUILDING) == nullptr)
			return;
	}

	dequeueIdTimeoutEvent();
}

void ImageDesignSessionImplementation::sessionTimeout() {
	ManagedReference<CreatureObject*> designerCreature = this->designerCreature.get();
	ManagedReference<CreatureObject*> targetCreature = this->targetCreature.get();

	if (designerCreature == nullptr || targetCreature == nullptr) {
		cancelSession();
		return;
	}

	if (vendorDesignSession) {
		Locker locker(designerCreature);
		designerCreature->sendSystemMessage("Vendor Image Design session has timed out. Changes aborted.");
		cancelImageDesign(designerCreature->getObjectID(), targetCreature->getObjectID(), 0, 0, imageDesignData);
		return;
	}

	if (designerCreature != nullptr) {
		Locker locker(designerCreature);

		if (designerCreature->getParentRecursively(SceneObjectType::SALONBUILDING) == nullptr || imageDesignData.isAcceptedByDesigner()) {
			designerCreature->sendSystemMessage("Image Design session has timed out. Changes aborted.");

			cancelImageDesign(designerCreature->getObjectID(), targetCreature->getObjectID(), 0, 0, imageDesignData);

			return;
		}
	}

	if (targetCreature != nullptr) {
		Locker locker(designerCreature);
		Locker clocker(targetCreature, designerCreature);

		if (targetCreature->getParentRecursively(SceneObjectType::SALONBUILDING) == nullptr || imageDesignData.isAcceptedByDesigner()) {
			targetCreature->sendSystemMessage("Image Design session has timed out. Changes aborted.");

			cancelImageDesign(designerCreature->getObjectID(), targetCreature->getObjectID(), 0, 0, imageDesignData);

			return;
		}
	}
}

void ImageDesignSessionImplementation::cancelImageDesign(uint64 designer, uint64 targetPlayer, uint64 tent, int type, const ImageDesignData& data) {
	ManagedReference<CreatureObject*> designerCreature = this->designerCreature.get();
	ManagedReference<CreatureObject*> targetCreature = this->targetCreature.get();

	if (targetCreature == nullptr || designerCreature == nullptr)
		return;

	Locker locker(designerCreature);
	Locker clocker(targetCreature, designerCreature);
	if (vendorDesignSession && vendorPreview != nullptr)
		targetPlayer = vendorPreview->getObjectID();

	imageDesignData = data;

	ImageDesignRejectMessage* message = new ImageDesignRejectMessage(targetCreature->getObjectID(), designer, targetPlayer, tent, type);
	imageDesignData.insertToMessage(message);
	targetCreature->sendMessage(message);

	ImageDesignRejectMessage* msg2 = new ImageDesignRejectMessage(designerCreature->getObjectID(), designer, targetPlayer, tent, type);
	imageDesignData.insertToMessage(msg2);
	designerCreature->sendMessage(msg2);

	// TODO: Needs research.

	cancelSession();
}
