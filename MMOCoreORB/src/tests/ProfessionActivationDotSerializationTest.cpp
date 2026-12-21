#include "gtest/gtest.h"
#include "server/zone/managers/skill/ProfessionEffectContext.h"
#include "server/zone/objects/creature/damageovertime/DamageOverTime.h"
#include "templates/params/creature/CreatureAttribute.h"
#include "templates/params/creature/CreatureState.h"

namespace {
// DoTs store string field names, unlike the hashed fields on PlayerObject.
// Inspect the source as its saved ID without requiring a running object broker.
void checkSavedDot(DamageOverTime& dot, const String& token, uint64 source, const String& lease) {
	ObjectOutputStream bytes;
	ASSERT_TRUE(dot.toBinaryStream(&bytes));
	ObjectInputStream saved(bytes.getBuffer(), bytes.size());
	String savedToken, savedLease;
	uint64 savedSource = 0;
	ASSERT_TRUE(Serializable::getVariable(String("professionEffectProvenance"), &savedToken, &saved));
	ASSERT_TRUE(Serializable::getVariable(String("professionEffectSource"), &savedSource, &saved));
	ASSERT_TRUE(Serializable::getVariable(String("professionCombatLease"), &savedLease, &saved));
	EXPECT_EQ(token, savedToken);
	EXPECT_EQ(source, savedSource);
	EXPECT_EQ(lease, savedLease);
}
}

TEST(ProfessionActivationDotSerialization, LegacyDotDoesNotAcquireAuthority) {
	int32 strength = 37;
	Serializable old;
	old.addSerializableVariable("strength", &strength);
	ObjectOutputStream bytes;
	ASSERT_TRUE(old.toBinaryStream(&bytes));
	ObjectInputStream saved(bytes.getBuffer(), bytes.size());
	DamageOverTime restored;
	ASSERT_TRUE(restored.parseFromBinaryStream(&saved));
	EXPECT_EQ(37u, restored.getStrength());
	checkSavedDot(restored, "", 0, "");
}

TEST(ProfessionActivationDotSerialization, CopiesRetainTokenSourceAndLease) {
	ProfessionEffects::Record record;
	record.kind = ProfessionEffects::Skill;
	record.actor = 17;
	record.ghost = 0x10000002aULL;
	record.required = 1;
	record.generations[0] = 3;
	const String token = ProfessionEffects::encode(record).c_str();
	ASSERT_FALSE(token.isEmpty());

	ManagedReference<PlayerObject*> source = new PlayerObject();
	source->_setObjectID(record.ghost);
	ProfessionEffectContext context(source.get(), token);
	DamageOverTime original(nullptr, CreatureState::POISONED, CreatureAttribute::HEALTH, 37, 60);

	// Load a named lease without starting combat or scheduling any ticks.
	SerializableString lease;
	lease = "dot:17:1000:1";
	Serializable fields;
	fields.addSerializableVariable("professionCombatLease", &lease);
	ObjectOutputStream bytes;
	ASSERT_TRUE(fields.toBinaryStream(&bytes));
	ObjectInputStream saved(bytes.getBuffer(), bytes.size());
	ASSERT_TRUE(original.parseFromBinaryStream(&saved));

	DamageOverTime copied(original);
	DamageOverTime assigned;
	assigned = copied;
	original = DamageOverTime();
	checkSavedDot(copied, token, record.ghost, lease);
	checkSavedDot(assigned, token, record.ghost, lease);
}
