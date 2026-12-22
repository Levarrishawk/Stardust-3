#ifndef STARDUST_RESOURCE_BOARD_DATA_H_
#define STARDUST_RESOURCE_BOARD_DATA_H_

#include <sstream>
#include <string>
#include <vector>

namespace StardustResourceBoard {
inline bool supported(const std::string& name) {
	static const char* const planets[] = {
		"alderaan", "chandrila", "corellia", "dantooine", "dathomir", "endor", "hutta",
		"lok", "moraband", "naboo", "rori", "talus", "tatooine", "yavin4"
	};
	for (const auto* planet : planets)
		if (name == planet)
			return true;
	return false;
}

// The legacy survey record stores the low 32 bits of the millisecond clock.
// Its maximum duration is one hour. Subtract on the same clock across wrap.
inline unsigned remainingDelay(unsigned started, int duration, unsigned now) {
	const unsigned elapsed = now - started;
	return duration > 0 && elapsed < static_cast<unsigned>(duration) ? duration - elapsed : 1000;
}

inline int nearest(float value) {
	return static_cast<int>(value < 0 ? value - 0.5f : value + 0.5f);
}

// Only the most recent completed survey in the player's current session can
// authorize publication. The client selects a location, never its density.
struct SurveyPeak {
	std::string world;
	int x, y, percent;
	unsigned completed;

	SurveyPeak(const std::string& zone, float east, float north, float density)
		: world(zone), x(nearest(east)), y(nearest(north)), percent(int(density)), completed(0) {}

	int verify(const std::string& zone, int east, int north, unsigned now) const {
		if (world != zone || !supported(zone) || !completed || completed > now || now - completed > 600 ||
				east != x || north != y || percent < 1 || percent > 100)
			return 0;
		return percent;
	}
};

struct Report {
	int x, y, percent;
	unsigned when;

	bool valid() const {
		return x >= -8192 && x <= 8192 && y >= -8192 && y <= 8192 &&
				percent >= 1 && percent <= 100 && when != 0;
	}
};

// Per-spawn, per-world storage. The same bounded representation is used in
// the spawn's optional IDL field and at the end of each outgoing row.
class Reports {
	std::vector<Report> entries;
public:
	explicit Reports(const std::string& data) {
		std::istringstream in(data);
		unsigned count;
		if (!(in >> count) || count > 8)
			return;
		std::vector<Report> parsed;
		for (unsigned i = 0; i < count; ++i) {
			Report point;
			if (!(in >> point.x >> point.y >> point.percent >> point.when) || !point.valid())
				return;
			parsed.push_back(point);
		}
		std::string extra;
		if (!(in >> extra))
			entries.swap(parsed);
	}

	bool publish(const Report& point) {
		if (!point.valid())
			return false;
		for (auto it = entries.begin(); it != entries.end(); ++it) {
			if (it->x == point.x && it->y == point.y) {
				entries.erase(it);
				break;
			}
		}
		entries.insert(entries.begin(), point);
		if (entries.size() > 8)
			entries.pop_back();
		return true;
	}

	std::string encode() const {
		std::ostringstream out;
		out << entries.size();
		for (const auto& p : entries)
			out << ' ' << p.x << ' ' << p.y << ' ' << p.percent << ' ' << p.when;
		return out.str();
	}
};

inline std::string page(const std::string& world, bool posted, unsigned index, bool last,
		const std::vector<std::string>& rows) {
	std::ostringstream out;
	out << "RB2 " << world << (posted ? " posted " : " data ") << index << ' ' << int(last) << ' ' << rows.size();
	for (const auto& row : rows)
		out << '\n' << row;
	return out.str();
}
}

#endif
