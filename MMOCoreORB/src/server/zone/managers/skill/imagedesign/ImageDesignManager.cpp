/*
 				Copyright <SWGEmu>
		See file COPYING for copying conditions. */

#include "ImageDesignManager.h"
#include "templates/customization/CustomizationIdManager.h"
#include "server/zone/objects/scene/variables/CustomizationVariables.h"
#include "server/zone/objects/tangible/TangibleObject.h"
#include "server/zone/ZoneServer.h"
#include "templates/manager/TemplateManager.h"
#include "templates/creature/PlayerCreatureTemplate.h"
#include "templates/customization/AssetCustomizationManagerTemplate.h"
#include "templates/customization/BasicRangedIntCustomizationVariable.h"
#include "server/zone/objects/scene/components/DataObjectComponentReference.h"
#include "server/zone/objects/tangible/components/vendor/VendorDataComponent.h"
#include "server/zone/managers/skill/SkillManager.h"

// #define DEBUG_ID

ImageDesignManager::ImageDesignManager() {
	setLoggingName("ImageDesignManager");

	loadCustomizationData();
}

ImageDesignManager::~ImageDesignManager() {
}

uint32 ImageDesignManager::getCustomizationTemplateCRC(CreatureObject* creature) {
	if (creature == nullptr || creature->getObjectTemplate() == nullptr)
		return 0;

	String path = creature->getObjectTemplate()->getFullTemplateString();
	String prefix = "object/mobile/vendor/";

	if (creature->isVendor() && path.indexOf(prefix) == 0)
		return String("object/creature/player/" + path.subString(prefix.length())).hashCode();

	return creature->getServerObjectCRC();
}

bool ImageDesignManager::canDesignVendor(CreatureObject* designer, CreatureObject* vendor) {
	if (designer == nullptr || vendor == nullptr || !designer->isPlayerCreature() ||
			!designer->hasSkill("crafting_merchant_master") || !vendor->isVendor() || vendor->isPlayerCreature())
		return false;

	DataObjectComponentReference* data = vendor->getDataObjectComponent();
	if (data == nullptr || data->get() == nullptr || !data->get()->isVendorData())
		return false;

	VendorDataComponent* vendorData = cast<VendorDataComponent*>(data->get());
	if (vendorData == nullptr || vendorData->getOwnerId() != designer->getObjectID() || !vendorData->isInitialized())
		return false;

	return dynamic_cast<PlayerCreatureTemplate*>(TemplateManager::instance()->getTemplate(getCustomizationTemplateCRC(vendor))) != nullptr;
}

void ImageDesignManager::getVendorDesignSkillMods(VectorMap<String, int>& mods) {
	Vector<String> skills;
	skills.add("social_imagedesigner_master");
	mods.setAllowOverwriteInsertPlan();
	mods.setNullValue(0);

	for (int i = 0; i < skills.size(); ++i) {
		Skill* skill = SkillManager::instance()->getSkill(skills.get(i));
		if (skill == nullptr)
			continue;

		const VectorMap<String, int>* skillMods = skill->getSkillModifiers();
		for (int j = 0; j < skillMods->size(); ++j) {
			const String& name = skillMods->elementAt(j).getKey();
			if (name == "body" || name == "face" || name == "hair" || name == "markings")
				mods.put(name, mods.get(name) + skillMods->elementAt(j).getValue());
		}

		const Vector<String>* required = skill->getSkillsRequired();
		for (int j = 0; j < required->size(); ++j) {
			if (!skills.contains(required->get(j)))
				skills.add(required->get(j));
		}
	}
}

void ImageDesignManager::updateCustomization(CreatureObject* imageDesigner, CustomizationData* customData, float value, CreatureObject* creo) {
	if (creo == nullptr || value < 0 || value > 1)
		return;

	ManagedReference<CreatureObject*> creatureObject = creo;

	String variables = customData->getVariables();
	String type = customData->getType();

	String skillMod = customData->getImageDesignSkillMod();

#ifdef DEBUG_ID
	info(true) << "updateCustomization - Type: " << type << " Skill Mod = " << skillMod << "  Value: " << imageDesigner->getSkillMod(skillMod);
#endif

	if (imageDesigner->getSkillMod(skillMod) < customData->getSkillModValue())
		return;

	if (customData->getIsScale()) {
		float minScale = customData->getMinScale();
		float maxScale = customData->getMaxScale();

		float height = minScale + value * (maxScale - minScale);

		creatureObject->setHeight(Math::max(Math::min(height, maxScale), minScale));

		return;
	}

	Vector<String> fullVariables;
	StringTokenizer tokenizer(variables);
	tokenizer.setDelimeter(",");

	while (tokenizer.hasMoreTokens()) {
		String var;
		tokenizer.getStringToken(var);

		fullVariables.add(var);
	}

	String appearanceFilename = creo->getObjectTemplate()->getAppearanceFilename();

	VectorMap<String, Reference<CustomizationVariable*> > variableLimits;

	AssetCustomizationManagerTemplate::instance()->getCustomizationVariables(appearanceFilename.hashCode(), variableLimits, false);

	for (int i = 0; i < fullVariables.size(); ++i) {
		String var = fullVariables.get(i);

		for (int j = 0; j < variableLimits.size(); ++j) {
			String fullVariableNameLimit = variableLimits.elementAt(j).getKey();

			if (fullVariableNameLimit.contains(var)) {
				BasicRangedIntCustomizationVariable* ranged = dynamic_cast<BasicRangedIntCustomizationVariable*>(variableLimits.elementAt(j).getValue().get());

				if (ranged == nullptr) {
					error("variable " + fullVariableNameLimit + " is not ranged");

					continue;
				}

				int min = ranged->getMinValueInclusive();
				int max = ranged->getMaxValueExclusive();

				int count = max - min;

				int setVal;

				float currentValue = value;

				if (fullVariables.size() > 1) {
					// examples for var count = 2
					// ex: received value 0 is for i == 0 -> 1.0, i == 1 -> 0.0
					// ex: received value 0.5 is for i == 0 -> 0.0, i == 1 -> 0.0
					// ex: received value 1 is for i == 0 -> 0.0, i == 1 -> 1.0

					// pre: i � [0, 1] && value � [0, 1]
					// post f � [0, 1]
					currentValue = Math::max(0.f, ((value - 0.5f) * 2.f) * (-1.f + (i * 2.f)));
				}

				if (customData->getReverse()) {
					setVal = float(max - 1) - currentValue * (float(count) - 1);
				} else {
					setVal = float(min) + currentValue * (float(count) - 1);
				}

				creatureObject->setCustomizationVariable(fullVariableNameLimit, setVal, true);

#ifdef DEBUG_ID
				info(true) << "setting variable limit: " << fullVariableNameLimit << " to " << setVal;
#endif
			}
		}
	}
}

void ImageDesignManager::updateCustomization(CreatureObject* imageDesigner, const String& customizationName, float value, int& modificationType, CreatureObject* creo) {
	if (creo == nullptr || value < 0 || value > 1) {
		return;
	}

	uint32 objectCRC = getCustomizationTemplateCRC(creo);

	const Vector<CustomizationData>* data = getCustomizationData(objectCRC, customizationName);

	if (data == nullptr) {
		error("Unable to get CustomizationData for " + creo->getDisplayedName() + " - " + customizationName);
		return;
	}

	for (int i = 0; i < data->size(); ++i) {
		CustomizationData* customData = &data->get(i);

		if (customData == nullptr)
			continue;

		updateCustomization(imageDesigner, customData, value, creo);

		if (customData->getModificationType().hashCode() == STRING_HASHCODE("physical")) {
			modificationType = PHYSICAL;
		} else if (modificationType == NONE) {
			modificationType = COSMETIC;
		}
	}
}

void ImageDesignManager::updateColorVariable(const Vector<String>& fullVariables, uint32 value, TangibleObject* tano) {
#ifdef DEBUG_ID
	info(true) << "updateColorVariable called";
#endif

	if (tano == nullptr)
		return;

	SharedObjectTemplate* shot = tano->getObjectTemplate();

	if (shot == nullptr)
		return;

	String appearanceFilename = shot->getAppearanceFilename();

	VectorMap<String, Reference<CustomizationVariable*> > variableLimits;

	AssetCustomizationManagerTemplate::instance()->getCustomizationVariables(appearanceFilename.hashCode(), variableLimits, false);

	for (int i = 0; i < fullVariables.size(); ++i) {
		String var = fullVariables.get(i);

		for (int j = 0; j < variableLimits.size(); ++j) {
			String fullVariableNameLimit = variableLimits.elementAt(j).getKey();

#ifdef DEBUG_ID
			info(true) << "updateColorVariable - checking customization variable " << fullVariableNameLimit << " for " << var;
#endif

			if (fullVariableNameLimit.contains(var)) {
				BasicRangedIntCustomizationVariable* ranged = dynamic_cast<BasicRangedIntCustomizationVariable*>(variableLimits.elementAt(j).getValue().get());
				PaletteColorCustomizationVariable* palette = nullptr;
				uint32 currentVal = value;

				if (ranged != nullptr) {
					int min = ranged->getMinValueInclusive();
					int max = ranged->getMaxValueExclusive();

					if (value < min)
						currentVal = min;

					if (value >= max)
						currentVal = max - 1;
				} else {
					palette = dynamic_cast<PaletteColorCustomizationVariable*>(variableLimits.elementAt(j).getValue().get());

					if (palette != nullptr) {
						if (!validatePalette(palette, currentVal))
							currentVal = palette->getDefaultValue();
					}
				}

				Locker locker(tano);
				tano->setCustomizationVariable(fullVariableNameLimit, currentVal, true);

#ifdef DEBUG_ID
				info(true) << "updateColorVariable - setting " << fullVariableNameLimit << " to " << currentVal;
#endif
			}
		}
	}
#ifdef DEBUG_ID
	info(true) << "END updateColorVariable called";
#endif
}

void ImageDesignManager::updateColorCustomization(CreatureObject* imageDesigner, CustomizationData* customData, uint32 value, TangibleObject* hairObject, CreatureObject* creo) {
	if (value > 255 || creo == nullptr)
		return;

	ManagedReference<CreatureObject*> creatureObject = creo;

	String skillMod = customData->getImageDesignSkillMod();

#ifdef DEBUG_ID
	info(true) << "updateColorCustomization - Color Value: " << value << " Skill Mod = " << skillMod << "  Value: " << imageDesigner->getSkillMod(skillMod);
#endif

	if (imageDesigner->getSkillMod(skillMod) < customData->getSkillModValue())
		return;

	String variables = customData->getVariables();
	String type = customData->getType();

	TangibleObject* objectToUpdate = creo;

	if (customData->getIsVarHairColor()) {
		objectToUpdate = hairObject;
	}

	if (objectToUpdate == nullptr)
		return;

	Vector<String> fullVariables;
	StringTokenizer tokenizer(variables);
	tokenizer.setDelimeter(",");

	while (tokenizer.hasMoreTokens()) {
		String var;
		tokenizer.getStringToken(var);

		fullVariables.add(var);
	}

	updateColorVariable(fullVariables, value, objectToUpdate);
}

void ImageDesignManager::updateColorCustomization(CreatureObject* imageDesigner, const String& customizationName, uint32 value, TangibleObject* hairObject, int& modificationType, CreatureObject* creo) {
	if (value > 255 || creo == nullptr) {
		return;
	}

	uint32 objectCRC = getCustomizationTemplateCRC(creo);

	const Vector<CustomizationData>* data = getCustomizationData(objectCRC, customizationName);

	if (data == nullptr) {
		error("Unable to get CustomizationData for " + creo->getDisplayedName() + " - " + customizationName);
		return;
	}

	for (int i = 0; i < data->size(); ++i) {
		CustomizationData* customData = &data->get(i);

		if (customData == nullptr)
			continue;

		updateColorCustomization(imageDesigner, customData, value, hairObject, creo);

		if (customData->getModificationType().hashCode() == STRING_HASHCODE("physical")) {
			modificationType = PHYSICAL;
		} else if (modificationType == NONE) {
			modificationType = COSMETIC;
		}
	}
}

/*
int ImageDesignManager::getSkillLevel(CreatureObject* imageDesigner, const String& skillMod) {
	info(true) << "getSkillLevel -- Skill Mod: " << skillMod;

	if (imageDesigner->hasSkill("social_imagedesigner_master")) {
		return 5;
	}

	String skillName = "social_imagedesigner_";

	if (skillMod == "body")
		skillName += "bodyform_0";
	else if (skillMod == "face")
		skillName += "exotic_0";
	else if (skillMod == "hair")
		skillName += "hairstyle_0";
	else {
		skillName += skillMod;
		skillName += "_0";
	}

	info("testing for " + skillName, true);

	for (int i = 4; i >= 1; --i) {
		String testName = skillName + String::valueOf(i);

		info("testing for " + testName, true);

		if (imageDesigner->hasSkill(testName)) {
			return i;
		}
	}

	if (imageDesigner->hasSkill("social_imagedesigner_novice")) {
		return 0;
	}

	return -1;
}
*/

void ImageDesignManager::loadCustomizationData() {
	TemplateManager* templateManager = TemplateManager::instance();

	IffStream* iffStream = templateManager->openIffFile("datatables/customization/customization_data.iff");

	if (iffStream == nullptr)
		return;

	//Get the datatable, and parse it into a datatable object.
	DataTableIff dataTable;
	dataTable.readObject(iffStream);

	for (int i = 0; i < dataTable.getTotalRows(); i++) {
		DataTableRow* dataRow = dataTable.getRow(i);

		if (dataRow == nullptr)
			continue;

		//Get the species gender
		String speciesGender = dataRow->getCell(0)->toString();
		uint32 templateCRC = String::hashCode("object/creature/player/" + speciesGender + ".iff");
		PlayerCreatureTemplate* tmpl = dynamic_cast<PlayerCreatureTemplate*>(templateManager->getTemplate(templateCRC));

		if (tmpl == nullptr)
			continue;

		CustomizationDataMap& dataMap = tmpl->getCustomizationDataMap();

		CustomizationData customizationData;
		customizationData.parseRow(dataRow);

		customizationData.setMinScale(tmpl->getMinScale());
		customizationData.setMaxScale(tmpl->getMaxScale());

		if (!dataMap.contains(customizationData.getCustomizationName()))
			dataMap.put(customizationData.getCustomizationName(), Vector<CustomizationData>());

		Vector<CustomizationData> &records = dataMap.get(customizationData.getCustomizationName());

		records.add(customizationData);
	}

	//Done with the stream, so delete it.
	if (iffStream != nullptr) {
		delete iffStream;
		iffStream = nullptr;
	}
}

const Vector<CustomizationData>* ImageDesignManager::getCustomizationData(uint32 objectCRC, const String& customizationName) {
	TemplateManager* templateManager = TemplateManager::instance();

	if (templateManager == nullptr) {
		return nullptr;
	}

	PlayerCreatureTemplate* tmpl = dynamic_cast<PlayerCreatureTemplate*>(templateManager->getTemplate(objectCRC));

	if (tmpl == nullptr) {
		return nullptr;
	}

	return &tmpl->getCustomizationData(customizationName);
}

bool ImageDesignManager::canApplyHair(CreatureObject* designer, CreatureObject* target, const String& hairTemplate) {
	if (designer == nullptr || target == nullptr)
		return false;

	if (hairTemplate.isEmpty())
		return CustomizationIdManager::instance()->canBeBald(getCustomizationTemplateCRC(target));

	const auto* hair = CustomizationIdManager::instance()->getHairAssetData(hairTemplate);
	if (hair == nullptr || hair->getServerPlayerTemplate().hashCode() != getCustomizationTemplateCRC(target) ||
			designer->getSkillMod("hair") < hair->getSkillModValue())
		return false;

	const auto& requiredSkill = hair->getRequiredSkill();
	if (requiredSkill.isEmpty())
		return true;

	// Merchant previews borrow numeric modifiers but do not grant a profession.
	if (!target->isPlayerCreature() || target->isVendor() || !designer->hasSkill(requiredSkill))
		return false;

	// A Lua template may exist even if the deployed shared IFF or dye index is missing.
	const auto* wearable = TemplateManager::instance()->getTemplate(hairTemplate.hashCode());
	if (wearable == nullptr || wearable->getAppearanceFilename().isEmpty())
		return false;

	VectorMap<String, Reference<CustomizationVariable*> > variables;
	variables.setNullValue(nullptr);
	AssetCustomizationManagerTemplate::instance()->getCustomizationVariables(wearable->getAppearanceFilename().hashCode(), variables, false);
	return variables.size() > 0;
}

TangibleObject* ImageDesignManager::createHairObject(CreatureObject* imageDesigner, CreatureObject* targetObject, const String& hairTemplate, const String& hairCustomization) {
	Reference<TangibleObject*> oldHair = targetObject->getSlottedObject("hair").castTo<TangibleObject*>();

	if (!canApplyHair(imageDesigner, targetObject, hairTemplate))
		return oldHair;

	if (hairTemplate.isEmpty()) {
		removeHairObject(targetObject);
		return nullptr;
	}

	ManagedReference<SceneObject*> hair = imageDesigner->getZoneServer()->createObject(hairTemplate.hashCode(), 1);

	//TODO: Validate hairCustomization
	if (hair == nullptr || !hair->isTangibleObject()) {
		if (hair != nullptr) {
			Locker locker(hair);
			hair->destroyObjectFromDatabase(true);
		}

		return oldHair;
	}

	TangibleObject* tanoHair = cast<TangibleObject*>( hair.get());

	Locker locker(tanoHair);

	tanoHair->setContainerDenyPermission("owner", ContainerPermissions::MOVECONTAINER);
	tanoHair->setContainerDefaultDenyPermission(ContainerPermissions::MOVECONTAINER);

	String appearanceFilename = tanoHair->getObjectTemplate()->getAppearanceFilename();

	CustomizationVariables data;

	data.parseFromClientString(hairCustomization);

	if (validateCustomizationString(&data, appearanceFilename))
		tanoHair->setCustomizationString(hairCustomization);

	//Now that new hair is created and valid, remove the old hair
	removeHairObject(targetObject);

	return tanoHair;
}

TangibleObject* ImageDesignManager::updateHairObject(CreatureObject* creo, TangibleObject* hairObject) {
#ifdef DEBUG_ID
	info(true) << "updateHairObject - ";
#endif
	if (creo == nullptr || hairObject == nullptr)
		return nullptr;

	if (creo->isVendor()) {
		Locker locker(hairObject, creo);
		if (hairObject->getParent().get() == creo)
			return hairObject;

		if (creo->transferObject(hairObject, 4)) {
			creo->broadcastObject(hairObject, true);
			return hairObject;
		}

		hairObject->destroyObjectFromDatabase(true);
		return nullptr;
	}

	// Task out inserting hair into the slot to avoid incidents where the client places the hair into the players inventory
	ManagedReference<CreatureObject*> strongCreo = creo;
	ManagedReference<TangibleObject*> strongHair = hairObject;

	Core::getTaskManager()->scheduleTask([strongCreo, strongHair]{
		Locker locker(strongCreo);
		Locker cLocker(strongCreo, strongHair);

		strongCreo->transferObject(strongHair, 4);
		strongCreo->broadcastObject(strongHair, true);
	}, "TransferHairTask", 100);

	return hairObject;
}

void ImageDesignManager::removeHairObject(CreatureObject* targetObject) {
	Reference<TangibleObject*> hairObject = targetObject->getSlottedObject("hair").castTo<TangibleObject*>();
	if (hairObject != nullptr) {
		Locker hlock(hairObject);
		hairObject->destroyObjectFromWorld(true);
		hairObject->destroyObjectFromDatabase();
	}
}

bool ImageDesignManager::validatePalette(PaletteColorCustomizationVariable* palette, int value) {
	if (palette == nullptr)
		return false;

	String paletteFileName = palette->getPaletteFileName();
	int idx = paletteFileName.lastIndexOf("/");

#ifdef DEBUG_ID
	instance()->info(true) << "validatePalette called for " << paletteFileName << " with an index of " << idx << " Value: " << value;
#endif

	if (idx != -1) {
		String paletteName = paletteFileName.subString(idx + 1);
		paletteName = paletteName.subString(0, paletteName.indexOf("."));

#ifdef DEBUG_ID
		instance()->info(true) << "palette name = " << paletteName;
#endif

		/*
		PaletteData* data = CustomizationIdManager::instance()->getPaletteData(paletteName);

		if (data == nullptr) {
			//instance()->error() << "PaletteData is a nullptr for " << paletteName;
		} else {
			// We do not need to check this. The UI for Image design restricts the colors available to the player based on their skill level.
			// All of this is handles by the client. - Hakry


			int maxIndex;

			switch (skillLevel) {
			case -1:
				maxIndex = data->getCreationIndexes();
				break;
			case 0:
				maxIndex = data->getIdNoviceIndexes();
				break;
			case 1:
				maxIndex = data->getIdLevel1Indexes();
				break;
			case 2:
				maxIndex = data->getIdLevel2Indexes();
				break;
			case 3:
				maxIndex = data->getIdLevel3Indexes();
				break;
			case 4:
				maxIndex = data->getIdLevel4Indexes();
				break;
			case 5:
				maxIndex = data->getIdMasterIndexes();
				break;
			default:
				maxIndex = -1;
				break;
			}

			if (value >= maxIndex || value < 0) {
				instance()->error() << "Selected value for " << paletteFileName << " of  " << value << " is beyond the Max Index value of: " << maxIndex;

				return false;
			} else {
				Logger::console.info(true) << paletteFileName + " value " << value << " Max index: " << maxIndex;
			}
		}*/

#ifdef DEBUG_ID
		instance()->info(true) << "Validated Palette: " << paletteName << " returning true.";
#endif
	}

	return true;
}


bool ImageDesignManager::validateCustomizationString(CustomizationVariables* data, const String& appearanceFilename) {
	VectorMap<String, Reference<CustomizationVariable*> > variables;
	variables.setNullValue(nullptr);
	AssetCustomizationManagerTemplate::instance()->getCustomizationVariables(appearanceFilename.hashCode(), variables, false);

	if (variables.size() == 0) {
		instance()->error("no customization data found for " + appearanceFilename);
		return false;
	}

#ifdef DEBUG_ID
	instance()->info(true) << "validateCustomizationString called for: " << appearanceFilename;
#endif

	for (int i = 0; i < data->size(); ++i) {
		uint8 id = data->elementAt(i).getKey();
		int16 val = data->elementAt(i).getValue();

		String name = CustomizationIdManager::instance()->getCustomizationVariable(id);

#ifdef DEBUG_ID
		instance()->info(true) << "Validating " << name << " with value " << val;
#endif // DEBUG_ID

		CustomizationVariable* customizationVariable = variables.get(name).get();

		if (customizationVariable == nullptr) {
#ifdef DEBUG_ID
			instance()->error("customization variable id " + String::valueOf(id) + " not found in the appearance file " + appearanceFilename + " with value " + String::valueOf(val));
#endif
			continue;
		}

		PaletteColorCustomizationVariable* palette = dynamic_cast<PaletteColorCustomizationVariable*>(customizationVariable);

		if (palette != nullptr) {
			if (!validatePalette(palette, val))
				return false;
		} else {
			BasicRangedIntCustomizationVariable* range = dynamic_cast<BasicRangedIntCustomizationVariable*>(customizationVariable);

			if (range == nullptr) {
				instance()->error("unkown customization variable type " + name);
				return false;
			} else {
				int maxExcl = range->getMaxValueExclusive();
				int minIncl = range->getMinValueInclusive();

				if (val >= maxExcl || val < minIncl) {
					instance()->error("variable outside bounds " + name + " value " + val + " outside bounds [" + String::valueOf(minIncl) + "," + String::valueOf(maxExcl) + ")");
					return false;
				}
			}
		}

#ifdef DEBUG_ID
		instance()->info(true) << "Setting variable " << name << " Value: " << val;
#endif
	}

	return true;
}
