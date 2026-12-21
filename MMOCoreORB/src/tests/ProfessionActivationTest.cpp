// Reuse the production-model fixture in Core3's normal gtest build.
#define STARDUST_ACTIVATION_GTEST
#define STARDUST_ACTIVATION_MODEL_HEADER "server/zone/managers/skill/ProfessionActivationModel.h"
#include "../../tests/ProfessionActivationModelTest.cpp"
