#pragma once

#include <atomic>
#include <cstdint>

// One physical court on Chandrila. Never hold game objects across ticks.
// The freshly spawned opponent's ID identifies one bout, including rematches.
namespace TrialOfEight {
using Id = std::uint64_t;
enum Result { Idle, Fighting, Won, Lost, Disqualified, Preparing, Interrupted };

class Court {
	std::atomic<Id> player{0}, opponent{0};
	std::atomic<int> phase{Idle};
public:
	bool reserve(Id p, Id npc) {
		int empty = Idle;
		if (!p || !npc || p == npc || !phase.compare_exchange_strong(empty, Preparing))
			return false;
		player = p;
		opponent = npc;
		return true;
	}

	bool owns(Id p, Id npc) const {
		return npc && player == p && opponent == npc;
	}

	bool entrant(Id id) const {
		return id && player == id;
	}

	bool contains(Id id) const {
		return id && (player == id || opponent == id);
	}

	bool permits(Id a, Id b) const {
		if (phase == Idle || (!contains(a) && !contains(b)))
			return true;
		return phase == Fighting && (owns(a, b) || owns(b, a));
	}

	int result(Id p, Id npc) const {
		return owns(p, npc) ? phase.load() : Idle;
	}

	bool start(Id p, Id npc) {
		int expected = Preparing;
		return owns(p, npc) && phase.compare_exchange_strong(expected, Fighting);
	}

	bool stop(Id id, Result reason) {
		int expected = Fighting;
		return contains(id) && phase.compare_exchange_strong(expected, reason);
	}

	bool active() const { return phase == Fighting; }

	// The field belongs to the monastery, including while the draw is idle.
	// A reservation only changes which side a combatant must stay on.
	// Coordinates are horizontal, in world metres. The bronze band on the
	// monastery deck spans radii 8.368 to 8.400. Test the segment as well
	// as the destination so a long spectator stride cannot cut the circle.
	bool blocks(Id id, float fromX, float fromY, float x, float y) const {
		const float radius = 8.384f;
		x -= 6860.f;
		y -= 5730.f;
		if (contains(id)) return x*x + y*y >= radius*radius;
		const float u = fromX - 6860.f, v = fromY - 5730.f;
		if ((u >= radius && x >= radius) || (u <= -radius && x <= -radius) ||
				(v >= radius && y >= radius) || (v <= -radius && y <= -radius)) return false;
		// Allow a player loaded inside a vacant ring to get out.
		if (u*u + v*v < radius*radius) return x*x + y*y < radius*radius;
		const float dx = x-u, dy = y-v, length = dx*dx + dy*dy;
		if (length <= 0.f) return false;
		const float projection = -(u*dx + v*dy)/length;
		const float t = projection < 0 ? 0 : (projection > 1 ? 1 : projection);
		const float a = u + t*dx, b = v + t*dy;
		return a*a + b*b < radius*radius;
	}

	void release(Id p, Id npc) {
		if (!owns(p, npc)) return;
		phase = Preparing;
		player = 0;
		opponent = 0;
		phase = Idle;
	}

	// Called before committing HAM damage. A queued hit can never cross the stop.
	int health(Id victim, int value, int maximum) {
		const int floor = maximum > 4 ? (maximum + 3) / 4 : 1;
		if (value > floor) return value;
		const bool playerHit = entrant(victim);
		if (!stop(victim, playerHit ? Lost : Won)) {
			// Both damage calls may already have passed the live check.
			// Opposing stops replay the round. Never replace a recorded foul.
			int other = playerHit ? Won : Lost;
			phase.compare_exchange_strong(other, Interrupted);
		}
		return floor;
	}
};

inline Court& court() {
	static Court instance;
	return instance;
}

// Skill grants in datatables/skill/skills.iff. The two lunges are general Brawler.
template<class Name>
inline const char* source(const Name& n) {
	if (n == "unarmedhit1") return "combat_brawler_unarmed_01";
	if (n == "unarmedstun1") return "combat_brawler_unarmed_02";
	if (n == "unarmedblind1") return "combat_brawler_unarmed_03";
	if (n == "unarmedspinattack1") return "combat_brawler_unarmed_04";
	if (n == "unarmedhit2" || n == "meditate") return "combat_unarmed_novice";
	if (n == "unarmedhit3") return "combat_unarmed_master";
	if (n == "powerboost") return "combat_unarmed_accuracy_02";
	if (n == "forceofwill") return "combat_unarmed_accuracy_04";
	if (n == "unarmedknockdown1") return "combat_unarmed_speed_01";
	if (n == "unarmedknockdown2") return "combat_unarmed_speed_04";
	if (n == "unarmeddizzy1") return "combat_unarmed_ability_01";
	if (n == "unarmedcombo1") return "combat_unarmed_ability_02";
	if (n == "unarmedspinattack2") return "combat_unarmed_ability_03";
	if (n == "unarmedcombo2") return "combat_unarmed_ability_04";
	if (n == "unarmedbodyhit1") return "combat_unarmed_support_01";
	if (n == "unarmedleghit1") return "combat_unarmed_support_03";
	return nullptr;
}

template<class Name>
inline bool technique(const Name& n) {
	return source(n) != nullptr;
}
}
