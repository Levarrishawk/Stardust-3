#pragma once

#include "server/zone/objects/creature/CreatureObject.h"

// The ordinary GCW scan and fixed detectors share the same group smuggler roll.
bool rollContrabandConcealment(CreatureObject* player);
int countCarriedContraband(CreatureObject* player);
