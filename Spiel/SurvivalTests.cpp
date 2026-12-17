#include "SurvivalRun.h"
#include <cstdlib>
#include <iostream>
#include <vector>

using namespace Nachtschicht;

#define CHECK(x) do { if (!(x)) { \
    std::cerr << "Failed on line " << __LINE__ << ": " #x "\n"; \
    std::exit(1); } } while (false)

void Clear(SurvivalRun& run) {
    CHECK(run.State() == Phase::Combat);
    const auto plan = run.Current();
    int count = 0, special = 0, bosses = 0;
    while (run.State() == Phase::Combat) {
        const auto predicted = run.NextEnemy();
        const Spawn spawned = run.Spawned();
        CHECK(spawned.id && predicted == spawned.kind);
        if (spawned.kind == plan.boss) ++bosses;
        else if (spawned.kind != Enemy::Infected) {
            ++special;
            if (plan.focus != Enemy::None) CHECK(spawned.kind == plan.focus);
        }
        CHECK(run.Defeated(spawned.id));
        CHECK(!run.Defeated(spawned.id));
        CHECK(++count <= plan.population);
    }
    CHECK(run.Cleared() == plan.number && run.Remaining() == 0);
    CHECK(count == plan.population && special == plan.specials);
    CHECK(bosses == (plan.boss == Enemy::None ? 0 : 1));
}

void VerifyEndless() {
    SurvivalRun run;
    CHECK(!run.Start(Mode::Endless, 0) && !run.Start(Mode::Endless, 5));
    CHECK(run.Start(Mode::Endless, 1));
    CHECK(!run.Start(Mode::Signal, 1));
    for (Round n = 1; n <= 1000; ++n) {
        CHECK(run.Current().number == n);
        if (n == 1) CHECK(run.Current().population == 5);
        if (n == 5) CHECK(run.Current().population == 21);
        if (n == 10) CHECK(run.Current().population == 28);
        if (n == 20) CHECK(run.Current().population == 55);
        if (n == 15) CHECK(run.Current().focus == Enemy::Runner);
        if (n == 25) CHECK(run.Current().focus == Enemy::Climber);
        if (n == 51 || n == 999) CHECK(run.Current().population == 141);
        CHECK(run.Current().boss == RegularBoss(n));
        Clear(run);
        run.Tick(600);
        CHECK(run.State() == Phase::Draft);
        CHECK(!run.Choose(-1, 0) && !run.Choose(0, 3));
        CHECK(run.Choose(0, 2) && !run.Choose(0, 2));
        CHECK(run.State() == Phase::Shopping);
        run.Tick(19);
        CHECK(run.SecondsLeft() == 1);
        run.Tick(1);
    }
    CHECK(run.Current().number == 1001);
    const auto stale = run.Spawned();
    CHECK(run.TeamWiped() && run.Cleared() == 1000);
    CHECK(run.Start(Mode::Endless, 1) && run.Cleared() == 0);
    CHECK(run.Current().number == 1 && run.Spawned().id != stale.id);
    CHECK(!run.Defeated(stale.id));
}

void VerifySignal(Mode mode) {
    SurvivalRun run;
    CHECK(run.Start(mode, 2));
    for (int i = 1; i < 10; ++i) {
        Clear(run);
        CHECK(run.Choose(1, 2));
        CHECK(!run.Choose(1, 1));
        run.Tick(30);
        CHECK(run.Pick(0) == 0 && run.Pick(1) == 2);
        if (i == 9) CHECK(run.QueueSignalFight() && !run.QueueSignalFight());
        CHECK(run.Ready(1) && run.State() == Phase::Shopping);
        CHECK(run.Ready(0));
    }
    CHECK(run.Current().boss == Enemy::Echo);
    const Spawn boss = run.Spawned();
    CHECK(run.LostActor(boss.id) && !run.Defeated(boss.id));
    CHECK(run.NextEnemy() == Enemy::Echo);
    Clear(run);
    CHECK(run.SignalWon());
    if (mode == Mode::Signal) {
        CHECK(run.State() == Phase::Victory);
        run.Tick(500);
        CHECK(run.Cleared() == 10 && run.State() == Phase::Victory);
        CHECK(run.Start(Mode::Endless, 1) && !run.SignalWon());
    } else {
        CHECK(run.State() == Phase::Draft);
        run.Tick(30);
        CHECK(!run.QueueSignalFight());
        run.Tick(20);
        CHECK(run.Current().number == 11 && run.Current().boss == Enemy::Diver);
        Clear(run);
        run.Tick(50);
        CHECK(run.Current().boss == Enemy::None);
    }
}

void VerifyCapacity() {
    SurvivalRun run;
    CHECK(run.Start(Mode::Endless, 4, Difficulty::Hard));
    for (int round = 1; round <= 60; ++round) {
        const auto plan = run.Current();
        std::vector<Spawn> live;
        int confirmed = 0;
        while (run.State() == Phase::Combat) {
            while (run.NextEnemy() != Enemy::None) {
                live.push_back(run.Spawned());
                CHECK(run.Active() <= 48);
            }
            CHECK(!live.empty() && run.Spawned().id == 0);
            CHECK(run.Active() == 48 || run.Active() == run.Remaining());
            CHECK(run.Defeated(live.back().id));
            live.pop_back();
            ++confirmed;
        }
        CHECK(confirmed == plan.population && live.empty());
        run.Tick(50);
    }
}

int main() {
    VerifyEndless();
    VerifySignal(Mode::Endless);
    VerifySignal(Mode::Signal);
    VerifyCapacity();
    for (const auto difficulty : {Difficulty::Easy, Difficulty::Normal, Difficulty::Hard}) {
        for (int players = 1; players <= 4; ++players) {
            for (Round n = 1; n <= 10000; ++n) {
                const auto w = PlanWave(n, players, difficulty, RegularBoss(n));
                CHECK(w.population > 0 && w.population <= 525);
                CHECK(w.specials >= 0 && w.specials < w.population);
                CHECK(w.simultaneous == 24 + players * 6);
                CHECK(std::isfinite(w.healthScale) && w.healthScale >= 1);
            }
        }
    }
    std::cout << "OK: Endless 1-1000, both outcomes for secret boss, co-op, capacity, "
                 "restarts and 120000 wave plans.\n";
}
