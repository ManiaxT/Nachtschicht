#pragma once

#include <array>
#include <cmath>
#include <cstdint>

namespace Nachtschicht {

using Round = std::uint64_t;
enum class Mode { Endless, Signal };
enum class Difficulty { Easy, Normal, Hard };
enum class Phase { Lobby, Combat, Draft, Shopping, Defeat, Victory };
enum class Enemy {
    None, Infected, Runner, Caller, Climber, Breaker, Diver, Pilot, Echo
};

struct Wave {
    Round number = 0;
    int population = 0; // Includes special enemies and boss.
    int simultaneous = 0;
    int specials = 0;
    double healthScale = 1.0;
    Enemy boss = Enemy::None;
    Enemy focus = Enemy::None;
};

inline Enemy RegularBoss(Round number) {
    if (number == 0 || number % 10 != 0) return Enemy::None;
    return number % 20 == 10 ? Enemy::Diver : Enemy::Pilot;
}

// Stateless calculation for previews and for the authoritative host.
inline Wave PlanWave(Round number, int players, Difficulty difficulty, Enemy boss) {
    if (!number || players < 1 || players > 4) return {};
    Wave w;
    w.number = number;
    w.boss = boss;
    w.simultaneous = 30 + 6 * (players - 1);
    const int base = number <= 20 ? 5 + 4 * (static_cast<int>(number) - 1)
                   : number < 50 ? 81 + 2 * (static_cast<int>(number) - 20) : 141;
    const int difficultyFactor = difficulty == Difficulty::Easy ? 8 :
                                 difficulty == Difficulty::Hard ? 12 : 10;
    const int scaled = base * difficultyFactor * (10 + 7 * (players - 1));
    // Round exactly once. Bosses replace one third of the horde with one boss.
    const int horde = boss == Enemy::None ? (scaled + 50) / 100 : (scaled + 75) / 150;
    w.population = horde + (boss != Enemy::None ? 1 : 0);
    w.healthScale = 1.0 + 0.08 * static_cast<double>(number - 1);
    const int percent = number < 3 ? 0 : number <= 20 ? 10 :
                        number < 35 ? static_cast<int>(number) - 10 : 25;
    w.specials = (horde * percent + 50) / 100;
    if (number >= 15 && number % 10 == 5 && boss == Enemy::None) {
        w.focus = number % 20 == 15 ? Enemy::Runner : Enemy::Climber;
    }
    return w;
}

struct Spawn {
    std::uint64_t id = 0;
    Enemy kind = Enemy::None;
};

// One instance per host. The game owns movement, hit detection, the card
// contents, puzzle validation and saving. Only successful spawns consume slots.
class SurvivalRun {
public:
    bool Start(Mode mode, int players, Difficulty difficulty = Difficulty::Normal) {
        if (players < 1 || players > 4) return false;
        if (phase_ != Phase::Lobby && phase_ != Phase::Victory && phase_ != Phase::Defeat)
            return false;
        mode_ = mode;
        players_ = players;
        difficulty_ = difficulty;
        cleared_ = 0;
        deferred_ = Enemy::None;
        signalQueued_ = signalWon_ = false;
        BeginWave();
        return true;
    }

    Phase State() const { return phase_; }
    const Wave& Current() const { return wave_; }
    Round Cleared() const { return cleared_; }
    bool SignalWon() const { return signalWon_; }
    int Active() const { return active_; }
    int Remaining() const { return wave_.population - defeated_; }
    double SecondsLeft() const { return seconds_; }
    int Pick(int player) const {
        return player >= 0 && player < players_ ? picks_[player] : -1;
    }

    // Peek before spawning. Confirm with Spawned() only when placement succeeded.
    Enemy NextEnemy() const {
        if (phase_ != Phase::Combat || active_ >= wave_.simultaneous ||
            active_ >= Remaining()) return Enemy::None;
        for (const auto& slot : slots_) {
            if (slot.id == 0 && slot.kind != Enemy::None) return slot.kind;
        }
        const int offset = wave_.boss == Enemy::None ? 0 : 1;
        if (offset && assigned_ == 0) return wave_.boss;
        const int i = assigned_ - offset;
        const int total = wave_.population - offset;
        const int before = i * wave_.specials / total;
        if ((i + 1) * wave_.specials / total == before) return Enemy::Infected;
        if (wave_.focus != Enemy::None) return wave_.focus;
        constexpr Enemy types[] = {Enemy::Runner, Enemy::Caller, Enemy::Climber, Enemy::Breaker};
        const int count = wave_.number >= 12 ? 4 : wave_.number >= 9 ? 3 :
                          wave_.number >= 6 ? 2 : 1;
        return types[(before + static_cast<int>(wave_.number % count)) % count];
    }

    Spawn Spawned() {
        const Enemy kind = NextEnemy();
        if (kind == Enemy::None) return {};
        for (auto& slot : slots_) {
            if (!slot.id && slot.kind == kind) return Activate(slot, kind);
        }
        for (auto& slot : slots_) {
            if (slot.kind == Enemy::None) {
                ++assigned_;
                return Activate(slot, kind);
            }
        }
        return {};
    }

    bool Defeated(std::uint64_t id) {
        auto* slot = FindActive(id);
        if (!slot) return false;
        *slot = {};
        --active_;
        ++defeated_;
        if (Remaining() != 0) return true;
        cleared_ = wave_.number;
        if (wave_.boss == Enemy::Echo) {
            signalWon_ = true;
            if (mode_ == Mode::Signal) {
                phase_ = Phase::Victory;
                return true;
            }
        }
        phase_ = Phase::Draft;
        seconds_ = players_ > 1 ? 30.0 : 0.0;
        return true;
    }

    // A lost actor must return as the same type, even if it was the boss.
    bool LostActor(std::uint64_t id) {
        auto* slot = FindActive(id);
        if (!slot) return false;
        slot->id = 0;
        --active_;
        return true;
    }

    bool Choose(int player, int option) {
        if (phase_ != Phase::Draft || player < 0 || player >= players_ ||
            option < 0 || option >= 3 || picks_[player] >= 0) return false;
        picks_[player] = option;
        for (int i = 0; i < players_; ++i) if (picks_[i] < 0) return true;
        phase_ = Phase::Shopping;
        seconds_ = 20;
        return true;
    }

    // Caller has verified all receivers and unanimous team consent.
    bool QueueSignalFight() {
        if (phase_ != Phase::Shopping || signalQueued_ || signalWon_) return false;
        signalQueued_ = true;
        return true;
    }

    bool Ready(int player) {
        if (phase_ != Phase::Shopping || player < 0 || player >= players_) return false;
        ready_[player] = true;
        for (int i = 0; i < players_; ++i) if (!ready_[i]) return true;
        BeginWave();
        return true;
    }

    void Tick(double elapsed) {
        if (!std::isfinite(elapsed) || elapsed <= 0) return;
        if (phase_ == Phase::Draft && players_ > 1) {
            if (elapsed < seconds_) { seconds_ -= elapsed; return; }
            elapsed -= seconds_;
            for (int i = 0; i < players_; ++i)
                if (picks_[i] < 0) Choose(i, 0);
        }
        if (phase_ == Phase::Shopping) {
            if (elapsed < seconds_) seconds_ -= elapsed;
            else BeginWave();
        }
    }

    // Notify only when nobody can fight or self-revive.
    bool TeamWiped() {
        if (phase_ != Phase::Combat) return false;
        phase_ = Phase::Defeat;
        return true;
    }

private:
    void BeginWave() {
        const Round n = cleared_ + 1;
        Enemy boss = deferred_ != Enemy::None ? deferred_ : RegularBoss(n);
        deferred_ = Enemy::None;
        if (signalQueued_) {
            deferred_ = boss;
            boss = Enemy::Echo;
            signalQueued_ = false;
        }
        wave_ = PlanWave(n, players_, difficulty_, boss);
        phase_ = Phase::Combat;
        slots_.fill(Spawn{});
        ready_.fill(false);
        picks_.fill(-1);
        active_ = assigned_ = defeated_ = 0;
        seconds_ = 0;
    }

    Spawn Activate(Spawn& slot, Enemy kind) {
        ++active_;
        slot = {++sequence_, kind};
        return slot;
    }

    Spawn* FindActive(std::uint64_t id) {
        if (!id || phase_ != Phase::Combat) return nullptr;
        for (auto& slot : slots_) if (slot.id == id) return &slot;
        return nullptr;
    }

    Phase phase_ = Phase::Lobby;
    Mode mode_ = Mode::Endless;
    Difficulty difficulty_ = Difficulty::Normal;
    Wave wave_{};
    Round cleared_ = 0;
    int players_ = 0;
    int active_ = 0, assigned_ = 0, defeated_ = 0;
    double seconds_ = 0;
    bool signalQueued_ = false, signalWon_ = false;
    Enemy deferred_ = Enemy::None;
    std::uint64_t sequence_ = 0;
    std::array<Spawn, 48> slots_{};
    std::array<bool, 4> ready_{};
    std::array<int, 4> picks_{{-1, -1, -1, -1}};
};

} // namespace Nachtschicht
