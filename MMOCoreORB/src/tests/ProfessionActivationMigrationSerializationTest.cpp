// Built in Core3's normal gtest target on Debian, using Engine3 read-only.
#include "gtest/gtest.h"
#include "engine/engine.h"
#include "server/zone/managers/skill/ProfessionActivationModel.h"
#include "server/zone/objects/player/variables/AbilityList.h"
#include <string>

namespace {
void little(std::string& bytes, uint64 value, unsigned width) {
    for (unsigned i = 0; i < width; ++i) bytes += static_cast<char>(value >> (i * 8));
}
std::string ascii(const std::string& value) {
    std::string out; little(out, value.size(), 2); out += value; return out;
}
void field(std::string& bytes, uint32 key, const std::string& value) {
    little(bytes, key, 4); little(bytes, value.size(), 4); bytes += value;
}
}

TEST(ProfessionActivationMigrationSerialization, ReadsLegacyAndPreparedNamedFields) {
    // Independent dump representation: U16 count, U32 hash, U32 size, raw data.
    // Do not use production stream writers to construct this expected input.
    std::string ability; little(ability, 29, 4); little(ability, 2, 4);
    ability += ascii("quest_grant"); ability += ascii("pistolaccuracy1");
    std::string old; little(old, 2, 2);
    field(old, 0x56e55cb2, ability);  // PlayerObject.abilityList
    field(old, 0x76457cca, ascii("PlayerObject"));
    ObjectInputStream legacy(const_cast<char*>(old.data()), static_cast<int>(old.size()));
    AbilityListMigrator names;
    ASSERT_TRUE(Serializable::getVariable<AbilityListMigrator>(STRING_HASHCODE("PlayerObject.abilityList"), &names, &legacy));
    EXPECT_EQ(29u, names.updateCounter);
    ASSERT_EQ(2, names.names.size());
    EXPECT_EQ(String("quest_grant"), names.names.get(0));
    String absent;
    EXPECT_FALSE(Serializable::getVariable<String>(STRING_HASHCODE("PlayerObject.professionActivationState"), &absent, &legacy));

    ProfessionActivation::State initial;
    initial.flags = ProfessionActivation::LegacyGrantReview;
    std::string encoded = ProfessionActivation::encodeState(initial);
    std::string prepared; little(prepared, 4, 2);
    field(prepared, 0x56e55cb2, ability);
    field(prepared, 0x76457cca, ascii("PlayerObject"));
    field(prepared, 0x9e023eee, ascii(encoded));
    std::string independent; little(independent, 1, 4); independent += ascii("quest_grant");
    field(prepared, 0x59545807, independent);
    ObjectInputStream migrated(const_cast<char*>(prepared.data()), static_cast<int>(prepared.size()));
    String saved;
    ASSERT_TRUE(Serializable::getVariable<String>(STRING_HASHCODE("PlayerObject.professionActivationState"), &saved, &migrated));
    ProfessionActivation::State restored;
    ASSERT_TRUE(ProfessionActivation::decodeState(saved.toCharArray(), restored));
    EXPECT_EQ(0, restored.selected);
    EXPECT_FALSE(restored.flags & ProfessionActivation::Initialized);
    EXPECT_TRUE(restored.flags & ProfessionActivation::LegacyGrantReview);
    SortedVector<String> grants;
    ASSERT_TRUE(Serializable::getVariable<SortedVector<String> >(STRING_HASHCODE("PlayerObject.professionIndependentAbilities"), &grants, &migrated));
    ASSERT_EQ(1, grants.size());
    EXPECT_EQ(String("quest_grant"), grants.get(0));
}
