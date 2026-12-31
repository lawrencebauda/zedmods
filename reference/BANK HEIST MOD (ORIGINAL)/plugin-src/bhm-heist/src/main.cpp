// bhm-heist.asi - part of Bank Heist Mod: helpers for the Sinfrontera National Bank that a script cannot do.
//
// 1. Map card. The pause map asks "which place is this marker on?" (_FIND_BLIP_LOCATION..), lights that place up
//    (_SET_HIGHLIGHTED_LOCATION) and reads the card from it (_TRY_GET_LOCATION_DISPLAY_INFO). Our bank has no such place, so for
//    our own marker, and only for it, this answers with a real bank's place, then swaps the two text labels and the place
//    that is lit up. The "take value" comes from _GET_NAMED_ROBBERY_SITE_LOCATION; right after the map asked for our marker its two
//    numbers are changed too (a real robbery asks the same function, so never at any other time). Banks of the game that got a
//    vault from us show it on their own card in the same way: vault row, check mark, take value. The way was found by SideMissionMarkers (Copyright (c) 2026 Peron4TheWin, MIT).
// 2. Bigger bag. The bag's room comes from the size group of what is in it. While the script says so (inside our heist), marked
//    loot counts as a smaller group. From IncreasedStashBagSize (Copyright (c) 2026 Peron4TheWin, MIT) and its VISE port;
//    changed here: the size is the script's choice, and it counts only for a few seconds after the script last asked for it.
//
// 3. The message "<bank> is currently closed due to a robbery or nearby disturbance" at that bank: only this one message is
//    turned down, and only while the script says she is there. It also notes which cooldown the game asks for there (log only).
//
// 4. Whole stacks: one press takes a whole stack of the script's money into the bag, as it does with the game's own.
//
// The script talks to it with the event "bhm_heist" about once a second. Without the script everything runs as in the plain
// game. Nothing is written to files or to the save. Log lines go to vise.log.

#include <vise.hpp>

#ifdef _WIN32
#define WIN32_LEAN_AND_MEAN
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
#endif

#include <algorithm>
#include <atomic>
#include <chrono>
#include <cstdarg>
#include <cstddef>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <mutex>
#include <string_view>
#include <vector>

namespace {

bool field(std::string_view json, std::string_view key, uint32_t& out) noexcept;
constexpr const char* kName = "bhm-heist";
constexpr const char* kVersion = "0.7.3";
constexpr uint32_t kGameBuildTimestamp = 1794606036u; // GTA VI 1.0.2.1
constexpr uint32_t kClosedLabel = 0x5D143BBFu;        // "~1~ is currently closed due to a robbery or nearby disturbance."
// while she is at the bank the script gives that label these words: not to be seen, but to be known again in any language
constexpr char kClosedMark[] = "\xC2\xA0\xC2\xA0 \xC2\xA0\xC2\xA0";
constexpr int32_t kLootCategoryCount = 0x13;          // the query the bag's room is worked out with
constexpr int64_t kBagFreshMs = 20000;

// A native's handler takes one pointer: +0 the arguments, +8 the results, both 8-byte cells
struct Call {
    uint64_t* args;
    uint64_t* result;
};
using Handler = void(void*);

enum HookId { kFind, kFindIndex, kLight, kInfo, kAttrInt, kAttrHash, kTag, kTip, kCool, kWorth, kState, kStateBit, kModAdd, kModDrop, kStyleAdd, kStyleSet, kBank, kUse, kHooks };
struct HookSpec {
    const char* what;
    uint64_t rva;
    Handler* original;
    bool on;
};
void on_find(void*);
void on_find_index(void*);
void on_light(void*);
void on_info(void*);
void on_attr_int(void*);
void on_attr_hash(void*);
void on_tag(void*);
void on_tip(void*);
void on_cool(void*);
void on_worth(void*);
void on_state(void*);
void on_state_bit(void*);
void on_mod_add(void*);
void on_mod_drop(void*);
void on_style_add(void*);
void on_style_set(void*);
void on_bank(void*);
void on_use(void*);
HookSpec g_hook[kHooks] = {
    {"marker to place", 0x03CD0560u, nullptr, false},       // MISC::_FIND_BLIP_LOCATION
    {"marker to place + index", 0x03CD0510u, nullptr, false}, // MISC::_FIND_BLIP_LOCATION_AND_INDEX
    {"light a place up", 0x03E907E0u, nullptr, false},      // _SET_HIGHLIGHTED_LOCATION
    {"card words", 0x04509C50u, nullptr, false},            // MISC::_TRY_GET_LOCATION_DISPLAY_INFO
    {"card numbers", 0x03CD18A0u, nullptr, false},          // _GET_DISCOVERABLE_LOCATION_ATTRIBUTE_AS_INT
    {"card names", 0x03CD1900u, nullptr, false},            // _GET_DISCOVERABLE_LOCATION_ATTRIBUTE_HASH
    {"bag size", 0x03E8CA20u, nullptr, false},              // _ITEMDATABASE_DOES_ITEM_HAVE_ANY_TAG
    {"closed message", 0x044C1970u, nullptr, false},        // HUD::_PLAY_HUD_MESSAGE_04
    {"cooldown", 0x04A96770u, nullptr, false},              // MISC::_TRY_GET_COOLDOWN_EXPIRY_TIME (only watched)
    {"take value", 0x04469150u, nullptr, false},            // SCRIPT::_GET_NAMED_ROBBERY_SITE_LOCATION
    {"check marks", 0x03CD33E0u, nullptr, false},           // MISC::_GET_STATE_FLAGS_OF_CONTENT_LOCATION
    {"check marks, one", 0x03CD4AC0u, nullptr, false},      // MISC::_IS_STATE_FLAG_OF_CONTENT_LOCATION_SET
    {"icon extra on", 0x044BC2F0u, nullptr, false},         // BLIP_ADD_MODIFIER (only watched: which one is the clock?)
    {"icon extra off", 0x044BC550u, nullptr, false},        // BLIP_REMOVE_MODIFIER (only watched)
    {"icon style on", 0x044BC350u, nullptr, false},         // _BLIP_ADD_STYLE (only watched)
    {"icon style", 0x044BC630u, nullptr, false},            // _BLIP_SET_STYLE (only watched)
    {"whole stacks", 0x03E89A60u, nullptr, false},          // adds one change request to an item collection
    {"new item", 0x03E89B20u, nullptr, false},              // _INVENTORY_CONSUME_ITEM_REQUEST (only watched: a new bag)
};
Handler* const kDetour[kHooks] = {on_find, on_find_index, on_light, on_info, on_attr_int, on_attr_hash, on_tag, on_tip, on_cool, on_worth, on_state, on_state_bit, on_mod_add, on_mod_drop, on_style_add, on_style_set, on_bank, on_use};

vise::Host g_host{nullptr};
vise_handle_t g_sub{}, g_sub_stacks{}, g_sub_places{};

// from the script
std::atomic<uint32_t> g_blip{0}, g_place{0}, g_name{0}, g_desc{0}, g_lit{0};
std::atomic<bool> g_bag{false}, g_here{false};
std::atomic<uint32_t> g_group{0};
std::atomic<int64_t> g_bag_until{0};
// how often the game asked for the room something takes in the bag, what it got, and how often the script's word was too old
std::atomic<uint32_t> g_tag_notes{0};
std::atomic<uint32_t> g_looks{0}, g_small{0}, g_stale{0}, g_most{0};
uint64_t g_base = 0;
// the take value: which question, where its two numbers are in the answer (cell + 1, 0 = not known), what they become
std::atomic<uint32_t> g_worth_id{0}, g_lo_at{0}, g_hi_at{0}, g_lo{0}, g_hi{0};
// the map's last question was about our marker, and when
std::atomic<bool> g_ours{false};
std::atomic<int64_t> g_ours_at{0};
constexpr int64_t kCardMs = 1500;
// the place's state flags on our card: these bits are taken away, those put in (which part of the bank is robbed)
std::atomic<uint32_t> g_state_off{0}, g_state_on{0};
constexpr uint32_t kWorthCells = 64;

// Real banks whose vault is ours. The one the map asked for last is kept as numbers, the hooks look only at those
struct Place {
    uint32_t place = 0, id = 0, robbed = 0, add = 0;
};
constexpr uint32_t kHas = 0xC24C3F65u, kHasVault = 4u; // what the bank has: drawer 1, safe 2, vault 4
constexpr uint32_t kVaultType = 0xE23067E6u;
constexpr uint32_t kVaultBit = 1u << 11;
std::mutex g_places_lock;
std::vector<Place> g_places;
std::atomic<uint32_t> g_real{0}, g_real_id{0}, g_real_robbed{0}, g_real_add{0}, g_vault_type{0};
std::atomic<int64_t> g_real_at{0};
std::atomic<bool> g_worth_float{false};

int64_t now_ms() noexcept
{
    return std::chrono::duration_cast<std::chrono::milliseconds>(std::chrono::steady_clock::now().time_since_epoch()).count();
}

// What happened inside the hooks is kept here and logged later from the script tick: a hook must not log
struct Note {
    std::atomic<uint32_t> ready{0};
    char kind;
    uint32_t a, b, c;
};
constexpr uint32_t kNotes = 512;
Note g_note[kNotes];
std::atomic<uint32_t> g_notes{0};
uint32_t g_told = 0;

bool note(char kind, uint32_t a, uint32_t b, uint32_t c) noexcept
{
    const uint32_t have = g_notes.load(std::memory_order_acquire);
    for (uint32_t i = 0; i < have && i < kNotes; ++i) { // each thing once
        const Note& n = g_note[i];
        if (n.ready.load(std::memory_order_acquire) && n.kind == kind && n.a == a && n.b == b) return false;
    }
    const uint32_t i = g_notes.fetch_add(1, std::memory_order_acq_rel);
    if (i >= kNotes) {
        g_notes.store(kNotes, std::memory_order_release);
        return false;
    }
    g_note[i].kind = kind;
    g_note[i].a = a;
    g_note[i].b = b;
    g_note[i].c = c;
    g_note[i].ready.store(1, std::memory_order_release);
    return true;
}

// The same for things whose order counts: every one, not each once
struct Step {
    char kind;
    uint32_t a, b, c;
};
std::mutex g_step_lock;
std::vector<Step> g_step;
void step(char kind, uint32_t a, uint32_t b, uint32_t c) noexcept
{
    std::lock_guard<std::mutex> lk(g_step_lock);
    if (g_step.size() < 512) g_step.push_back({kind, a, b, c});
}

void logf(vise_log_level_t level, const char* fmt, ...)
{
    char line[320];
    const int head = std::snprintf(line, sizeof line, "%s: ", kName);
    va_list ap;
    va_start(ap, fmt);
    std::vsnprintf(line + head, sizeof line - static_cast<size_t>(head), fmt, ap);
    va_end(ap);
    g_host.log(level, line);
}

bool is_pointer(uint64_t v) noexcept { return v >= 0x10000u && v < 0x0000800000000000u; }

// Copies memory that may not be there: false instead of a crash
bool peek(uint64_t from, void* to, size_t count) noexcept
{
    if (!is_pointer(from)) return false;
#ifdef _WIN32
    SIZE_T got = 0;
    return ReadProcessMemory(GetCurrentProcess(), reinterpret_cast<const void*>(static_cast<uintptr_t>(from)), to, count, &got) && got == count;
#else
    std::memcpy(to, reinterpret_cast<const void*>(static_cast<uintptr_t>(from)), count); // test build
    return true;
#endif
}

// ---------------------------------------------------------------- the map
bool answer_find(Call* call) noexcept
{
    const uint32_t ours = g_blip.load(std::memory_order_relaxed), place = g_place.load(std::memory_order_relaxed);
    const bool hit = ours != 0 && place != 0 && call && call->args && call->result &&
                     static_cast<uint32_t>(call->args[0]) == ours;
    g_ours.store(hit, std::memory_order_relaxed);
    if (!hit) return false;
    call->result[0] = place; // index 0
    g_ours_at.store(now_ms(), std::memory_order_relaxed);
    note('F', ours, place, 0);
    return true;
}
void real_find(HookId hook, void* c)
{
    const Call* const call = static_cast<const Call*>(c);
    g_hook[hook].original(c);
    const uint32_t place = call && call->result ? static_cast<uint32_t>(call->result[0]) : 0;
    Place hit;
    if (place != 0) {
        std::lock_guard<std::mutex> lk(g_places_lock);
        for (const Place& p : g_places) if (p.place == place) hit = p;
    }
    g_real_id.store(hit.id, std::memory_order_relaxed);
    g_real_robbed.store(hit.robbed, std::memory_order_relaxed);
    g_real_add.store(hit.add, std::memory_order_relaxed);
    g_real_at.store(now_ms(), std::memory_order_relaxed);
    g_real.store(hit.place, std::memory_order_relaxed);
}
void on_find(void* c)
{
    if (!answer_find(static_cast<Call*>(c))) real_find(kFind, c);
    else g_real.store(0, std::memory_order_relaxed);
}
void on_find_index(void* c)
{
    if (!answer_find(static_cast<Call*>(c))) real_find(kFindIndex, c);
    else g_real.store(0, std::memory_order_relaxed);
}
bool real_fresh() noexcept { return g_real.load(std::memory_order_relaxed) != 0 && now_ms() - g_real_at.load(std::memory_order_relaxed) < kCardMs; }
bool real_now(const Call* call) noexcept
{
    return real_fresh() && call && call->args && static_cast<uint32_t>(call->args[0]) == g_real.load(std::memory_order_relaxed);
}
bool ours_now(const Call* call) noexcept
{
    return g_ours.load(std::memory_order_relaxed) && call && call->args &&
           static_cast<uint32_t>(call->args[0]) == g_place.load(std::memory_order_relaxed);
}
void on_light(void* c)
{
    Call* const call = static_cast<Call*>(c);
    if (!ours_now(call)) {
        g_hook[kLight].original(c);
        return;
    }
    const uint64_t was = call->args[0];
    const uint32_t lit = g_lit.load(std::memory_order_relaxed);
    note('L', static_cast<uint32_t>(was), lit, 0);
    call->args[0] = lit;
    g_hook[kLight].original(c);
    call->args[0] = was;
}
void on_info(void* c)
{
    Call* const call = static_cast<Call*>(c);
    const bool ours = ours_now(call);
    const uint64_t out = ours ? call->args[2] : 0;
    g_hook[kInfo].original(c);
    if (!ours || !call->result || (call->result[0] & 0xFFu) == 0 || !is_pointer(out)) return;
    uint32_t w[8];
    std::memcpy(w, reinterpret_cast<const void*>(static_cast<uintptr_t>(out)), sizeof w);
    note('I', w[2], w[3], static_cast<uint32_t>(call->args[1]));
    // cell 2 = the place's name, cell 3 = the text under it (seen in game, 2026-12-27)
    if (const uint32_t v = g_name.load(std::memory_order_relaxed)) w[2] = v;
    if (const uint32_t v = g_desc.load(std::memory_order_relaxed)) w[3] = v;
    std::memcpy(reinterpret_cast<void*>(static_cast<uintptr_t>(out)), w, sizeof w);
}
void watch(void* c, HookId id, char kind)
{
    Call* const call = static_cast<Call*>(c);
    const bool ours = ours_now(call);
    const uint32_t attr = ours ? static_cast<uint32_t>(call->args[1]) : 0;
    g_hook[id].original(c);
    if (ours && call->result) note(kind, attr, 0, static_cast<uint32_t>(call->result[0]));
}
void on_attr_int(void* c)
{
    Call* const call = static_cast<Call*>(c);
    const uint32_t place = call && call->args && static_cast<uint32_t>(call->args[1]) == kHas ? static_cast<uint32_t>(call->args[0]) : 0;
    const bool real = place != 0 && real_now(call);
    watch(c, kAttrInt, 'N');
    if (place == 0 || !call->result) return;
    const uint32_t was = static_cast<uint32_t>(call->result[0]);
    if (real) call->result[0] = (call->result[0] & ~0xFFFFFFFFull) | (was | kHasVault);
    note('P', place, was | (real ? 0x100u : 0u), 0);
}
void on_attr_hash(void* c)
{
    Call* const call = static_cast<Call*>(c);
    const bool real = real_now(call) && static_cast<uint32_t>(call->args[1]) == kVaultType;
    watch(c, kAttrHash, 'H');
    const uint32_t type = g_vault_type.load(std::memory_order_relaxed);
    if (real && type != 0 && call->result && static_cast<uint32_t>(call->result[0]) == 0) call->result[0] = type;
}

// one number of the take value, more by what lies in our vault
void add_worth(uint8_t* cell, uint32_t add) noexcept
{
    if (g_worth_float.load(std::memory_order_relaxed)) {
        float f;
        std::memcpy(&f, cell, 4);
        f += static_cast<float>(add);
        std::memcpy(cell, &f, 4);
    } else {
        uint32_t v;
        std::memcpy(&v, cell, 4);
        v += add;
        std::memcpy(cell, &v, 4);
    }
}
bool real_worth(Call* call)
{
    const uint32_t lo_at = g_lo_at.load(std::memory_order_relaxed), hi_at = g_hi_at.load(std::memory_order_relaxed);
    const uint32_t id = g_real_id.load(std::memory_order_relaxed), add = g_real_add.load(std::memory_order_relaxed);
    if (!real_fresh() || !call || !call->args || id == 0 || static_cast<uint32_t>(call->args[0]) != id) return false;
    const uint64_t vault = call->args[2], out = call->args[4];
    if (static_cast<uint32_t>(vault) == g_vault_type.load(std::memory_order_relaxed)) call->args[2] = 0; // the game knows no vault here
    g_hook[kWorth].original(call);
    call->args[2] = vault;
    if (lo_at == 0 || hi_at == 0 || lo_at > kWorthCells || hi_at > kWorthCells || !call->result || (call->result[0] & 0xFFu) == 0 || !is_pointer(out)) return true;
    auto* const cell = reinterpret_cast<uint8_t*>(static_cast<uintptr_t>(out));
    uint32_t was[2];
    std::memcpy(&was[0], cell + (lo_at - 1) * 4, 4);
    std::memcpy(&was[1], cell + (hi_at - 1) * 4, 4);
    note('w', was[0], was[1], static_cast<uint32_t>(vault));
    add_worth(cell + (lo_at - 1) * 4, add);
    add_worth(cell + (hi_at - 1) * 4, add);
    note('W', g_real.load(std::memory_order_relaxed), add, 0);
    return true;
}

void on_worth(void* c)
{
    Call* const call = static_cast<Call*>(c);
    if (real_worth(call)) return;
    const uint32_t id = g_worth_id.load(std::memory_order_relaxed);
    const uint32_t lo_at = g_lo_at.load(std::memory_order_relaxed), hi_at = g_hi_at.load(std::memory_order_relaxed);
    const bool ours = id != 0 && lo_at != 0 && hi_at != 0 && lo_at <= kWorthCells && hi_at <= kWorthCells && call && call->args &&
                      g_ours.load(std::memory_order_relaxed) && static_cast<uint32_t>(call->args[0]) == id &&
                      now_ms() - g_ours_at.load(std::memory_order_relaxed) < kCardMs;
    const uint64_t out = ours ? call->args[4] : 0;
    g_hook[kWorth].original(c);
    if (!ours || !call->result || (call->result[0] & 0xFFu) == 0 || !is_pointer(out)) return;
    auto* const cell = reinterpret_cast<uint8_t*>(static_cast<uintptr_t>(out));
    uint32_t was[2];
    std::memcpy(&was[0], cell + (lo_at - 1) * 4, 4);
    std::memcpy(&was[1], cell + (hi_at - 1) * 4, 4);
    const uint32_t lo = g_lo.load(std::memory_order_relaxed), hi = g_hi.load(std::memory_order_relaxed);
    std::memcpy(cell + (lo_at - 1) * 4, &lo, 4);
    std::memcpy(cell + (hi_at - 1) * 4, &hi, 4);
    note('V', was[0], was[1], hi);
}

// Only right after the map asked for our marker: the real bank whose rows we borrow keeps its state
bool ours_fresh(const Call* call) noexcept
{
    return ours_now(call) && now_ms() - g_ours_at.load(std::memory_order_relaxed) < kCardMs;
}
void on_state(void* c)
{
    Call* const call = static_cast<Call*>(c);
    const bool ours = ours_fresh(call), real = real_now(call);
    g_hook[kState].original(c);
    if (real && call->result) {
        if (g_real_robbed.load(std::memory_order_relaxed)) call->result[0] |= kVaultBit;
        else call->result[0] &= ~static_cast<uint64_t>(kVaultBit);
    }
    if (!ours || !call->result) return;
    const uint32_t was = static_cast<uint32_t>(call->result[0]);
    const uint32_t now = (was & ~g_state_off.load(std::memory_order_relaxed)) | g_state_on.load(std::memory_order_relaxed);
    call->result[0] = (call->result[0] & ~0xFFFFFFFFull) | now;
    note('S', was, now, 0);
}
void on_state_bit(void* c)
{
    Call* const call = static_cast<Call*>(c);
    const bool ours = ours_fresh(call), real = real_now(call);
    const uint32_t bit = ours || real ? static_cast<uint32_t>(call->args[1]) : 0;
    g_hook[kStateBit].original(c);
    if (real && call->result && bit < 32 && (1u << bit) == kVaultBit) call->result[0] = g_real_robbed.load(std::memory_order_relaxed) ? 1 : 0;
    if (!ours || !call->result) return;
    const uint32_t was = static_cast<uint32_t>(call->result[0] & 1u);
    if (bit < 32) {
        const uint32_t mask = 1u << bit;
        if (g_state_on.load(std::memory_order_relaxed) & mask) call->result[0] = 1;
        else if (g_state_off.load(std::memory_order_relaxed) & mask) call->result[0] = 0;
    }
    note('s', bit, was, static_cast<uint32_t>(call->result[0]));
}

// ---------------------------------------------------------------- the bag
void on_tag(void* c)
{
    Call* const call = static_cast<Call*>(c);
    int32_t* out = nullptr;
    uint32_t item = 0;
    if (call && call->args && static_cast<int32_t>(static_cast<uint32_t>(call->args[2])) == kLootCategoryCount &&
        is_pointer(call->args[3])) {
        g_looks.fetch_add(1, std::memory_order_relaxed);
        if (g_bag.load(std::memory_order_relaxed)) {
            if (now_ms() < g_bag_until.load(std::memory_order_relaxed)) {
                item = static_cast<uint32_t>(call->args[0]);
                out = reinterpret_cast<int32_t*>(static_cast<uintptr_t>(call->args[3]));
            } else
                g_stale.fetch_add(1, std::memory_order_relaxed);
        }
    }
    const bool here = g_here.load(std::memory_order_relaxed) && call && call->args && call->result;
    const uint32_t asked = here ? static_cast<uint32_t>(call->args[0]) : 0, count = here ? static_cast<uint32_t>(call->args[2]) : 0;
    const uint64_t answer = here ? call->args[3] : 0;
    g_hook[kTag].original(c);
    if (here) {
        uint32_t v = 0;
        const bool yes = (call->result[0] & 0xFFu) != 0;
        if (yes) peek(answer, &v, sizeof v);
        if (g_tag_notes.load(std::memory_order_relaxed) < 120 && note('G', asked, count * 2u + (yes ? 1u : 0u), v)) g_tag_notes.fetch_add(1, std::memory_order_relaxed);
    }
    if (!out || !call->result || (call->result[0] & 0xFFu) == 0) return;
    const int32_t was = *out, want = static_cast<int32_t>(g_group.load(std::memory_order_relaxed));
    if (was > want) *out = want; // never bigger than in the plain game
    g_small.fetch_add(1, std::memory_order_relaxed);
    if (static_cast<uint32_t>(was) > g_most.load(std::memory_order_relaxed) && was < 100) g_most.store(static_cast<uint32_t>(was), std::memory_order_relaxed);
    note('B', item, static_cast<uint32_t>(was), static_cast<uint32_t>(*out));
}

// ---------------------------------------------------------------- which extras does the game put on its icons?
void watch_icon(HookId hook, uint32_t kind, void* c) noexcept
{
    const Call* const call = static_cast<const Call*>(c);
    const bool ok = call && call->args;
    const uint32_t blip = ok ? static_cast<uint32_t>(call->args[0]) : 0, what = ok ? static_cast<uint32_t>(call->args[1]) : 0;
    g_hook[hook].original(c);
    if (ok && what != 0 && blip != 0 && blip != g_blip.load(std::memory_order_relaxed)) note('M', what, kind, blip);
}
void on_mod_add(void* c) { watch_icon(kModAdd, 0, c); }
void on_mod_drop(void* c) { watch_icon(kModDrop, 1, c); }
void on_style_add(void* c) { watch_icon(kStyleAdd, 2, c); }
void on_style_set(void* c) { watch_icon(kStyleSet, 3, c); }

// ---------------------------------------------------------------- whole stacks
// The vault's money is made by the script: single pieces. The game's own stacks go into the bag as one batch of five, ours
// would go in one by one. The script says which pieces are one stack; when the game banks one of them, its request is sent
// again for the others, into the same batch. The game's own block is used (item +0x14, piece +0x18) and put back after.
struct FullCall {
    uint64_t* args;
    uint64_t* result;
    int32_t count;
    int32_t reserved;
};
constexpr uint32_t kReason = 0xC53CD33Bu; // block +0x08 of every money pickup
constexpr uint32_t kBag = 0x273D6E6Fu;    // the item a new stash bag is
constexpr uint32_t kLoot = 0x0537AEB1u;   // block +0x10, joaat("loot")
struct Piece {
    uint8_t id[16];
};
struct Stack {
    uint32_t id = 0, item = 0;
    int n = 0;
    Piece piece[5];
};
std::mutex g_stack_lock;
std::vector<Stack> g_stack, g_stack_new;
std::vector<uint32_t> g_stack_used;

void on_bank(void* c)
{
    g_hook[kBank].original(c);
    FullCall* const call = static_cast<FullCall*>(c);
    if (!call || !call->args || call->count < 2) return;
    uint8_t head[0x28];
    if (!peek(call->args[1], head, sizeof head)) return;
    uint32_t reason, loot, item;
    std::memcpy(&reason, head + 0x08, 4);
    std::memcpy(&loot, head + 0x10, 4);
    std::memcpy(&item, head + 0x14, 4);
    const bool here = g_here.load(std::memory_order_relaxed);
    uint32_t why = reason != kReason || loot != kLoot ? 1u : 0u, known = 0;
    if (why && here) step('Q', reason, loot, item);
    if (why) return;
    Stack hit;
    {
        std::lock_guard<std::mutex> lk(g_stack_lock);
        for (const Stack& s : g_stack)
            for (int i = 0; i < s.n; ++i)
                if (std::memcmp(s.piece[i].id, head + 0x18, 16) == 0) hit = s;
        known = static_cast<uint32_t>(g_stack.size());
        if (hit.n == 0) why = 2; // the game's own money
        for (const uint32_t u : g_stack_used) if (hit.n != 0 && u == hit.id) why = 3;
        if (!why) g_stack_used.push_back(hit.id);
    }
    if (why && here) step('q', why, known, item);
    if (why) return;
    uint8_t* const block = reinterpret_cast<uint8_t*>(static_cast<uintptr_t>(call->args[1]));
    uint32_t added = 0;
    for (int i = 0; i < hit.n; ++i) {
        if (std::memcmp(hit.piece[i].id, head + 0x18, 16) == 0) continue;
        std::memcpy(block + 0x14, &hit.item, 4);
        std::memcpy(block + 0x18, hit.piece[i].id, 16);
        alignas(16) uint64_t args[8] = {call->args[0], call->args[1]};
        alignas(16) uint64_t result[8] = {};
        FullCall again{args, result, call->count, call->reserved};
        g_hook[kBank].original(&again);
        ++added;
    }
    std::memcpy(block + 0x14, head + 0x14, 0x14);
    step('R', hit.id, added + 1, 0);
}
void on_use(void* c)
{
    const Call* const call = static_cast<const Call*>(c);
    uint8_t head[0x18];
    if (g_here.load(std::memory_order_relaxed) && call && call->args && peek(call->args[1], head, sizeof head)) {
        uint32_t reason, item;
        std::memcpy(&reason, head + 0x08, 4);
        std::memcpy(&item, head + 0x14, 4);
        if (reason == kReason && item == kBag) step('U', 0, 0, 0);
    }
    g_hook[kUse].original(c);
}

// "g": "1F=7465B636:<32 hex>,<32 hex>;20=.." (number of the stack = item : its pieces); "s" = the first part, "e" = the last
void VISE_CALL on_stacks(void*, vise_str_view_t, vise_str_view_t payload)
{
    std::string_view j = payload.data ? std::string_view(payload.data, payload.len) : std::string_view();
    const auto hex = [](char ch) -> int { return ch >= '0' && ch <= '9' ? ch - '0' : ch >= 'A' && ch <= 'F' ? ch - 'A' + 10 : ch >= 'a' && ch <= 'f' ? ch - 'a' + 10 : -1; };
    std::lock_guard<std::mutex> lk(g_stack_lock);
    if (j.find("\"s\"") != std::string_view::npos) g_stack_new.clear();
    size_t at = j.find("\"g\"");
    if (at != std::string_view::npos && (at = j.find('"', j.find(':', at))) != std::string_view::npos) {
        std::string_view g = j.substr(at + 1);
        g = g.substr(0, g.find('"'));
        while (!g.empty() && g_stack_new.size() < 200) {
            std::string_view one = g.substr(0, g.find(';'));
            g = one.size() < g.size() ? g.substr(one.size() + 1) : std::string_view();
            Stack st;
            size_t i = 0;
            for (; i < one.size() && hex(one[i]) >= 0; ++i) st.id = st.id * 16u + static_cast<uint32_t>(hex(one[i]));
            if (i >= one.size() || one[i] != '=') continue;
            for (++i; i < one.size() && hex(one[i]) >= 0; ++i) st.item = st.item * 16u + static_cast<uint32_t>(hex(one[i]));
            while (i < one.size() && st.n < 5 && i + 33 <= one.size()) {
                ++i;
                bool ok = true;
                for (int b = 0; b < 16; ++b) {
                    const int hi = hex(one[i + static_cast<size_t>(b) * 2]), lo = hex(one[i + static_cast<size_t>(b) * 2 + 1]);
                    if (hi < 0 || lo < 0) ok = false;
                    else st.piece[st.n].id[b] = static_cast<uint8_t>(hi * 16 + lo);
                }
                if (!ok) break;
                ++st.n;
                i += 32;
            }
            if (st.n > 0 && st.item != 0) g_stack_new.push_back(st);
        }
    }
    if (j.find("\"e\"") != std::string_view::npos) {
        g_stack.swap(g_stack_new);
        g_stack_new.clear();
    }
}

// {"vt":"57FF90E7","fl":"1","p":"07B6E194:E2607C48:1:1D4C0;.."}: a vault's kind, are the take numbers floats, then place : its
// question for the take value : robbed : dollars in the vault
void VISE_CALL on_places(void*, vise_str_view_t, vise_str_view_t payload)
{
    const std::string_view j = payload.data ? std::string_view(payload.data, payload.len) : std::string_view();
    uint32_t v = 0;
    if (field(j, "vt", v)) g_vault_type.store(v, std::memory_order_relaxed);
    if (field(j, "fl", v)) g_worth_float.store(v != 0, std::memory_order_relaxed);
    size_t at = j.find("\"p\"");
    if (at == std::string_view::npos || (at = j.find('"', at + 3)) == std::string_view::npos) return;
    std::vector<Place> now;
    uint32_t cell[4] = {};
    int n = 0;
    for (++at; at < j.size() && now.size() < 64; ++at) {
        const char ch = j[at];
        const int d = ch >= '0' && ch <= '9' ? ch - '0' : ch >= 'A' && ch <= 'F' ? ch - 'A' + 10 : -1;
        if (d >= 0) {
            cell[n] = cell[n] * 16u + static_cast<uint32_t>(d);
            continue;
        }
        if (ch == ':' && n < 3) {
            ++n;
            continue;
        }
        if (n == 3 && cell[0] != 0) now.push_back({cell[0], cell[1], cell[2], cell[3]});
        std::memset(cell, 0, sizeof cell);
        n = 0;
        if (ch != ';') break;
    }
    std::lock_guard<std::mutex> lk(g_places_lock);
    g_places.swap(now);
}

// ---------------------------------------------------------------- the closed message
bool is_closed_text(const char* text, size_t size) noexcept
{
    return std::string_view(text, size).find(std::string_view(kClosedMark, sizeof kClosedMark - 1)) != std::string_view::npos;
}
// Is it that one? The record holds the label's number or a pointer to the finished words
bool is_closed_message(uint64_t record) noexcept
{
    uint64_t cell[20];
    if (!peek(record, cell, sizeof cell)) return false;
    for (const uint64_t v : cell) {
        if (static_cast<uint32_t>(v) == kClosedLabel || static_cast<uint32_t>(v >> 32) == kClosedLabel) return true;
        uint64_t in[16];
        if (!is_pointer(v) || !peek(v, in, sizeof in)) continue;
        if (is_closed_text(reinterpret_cast<const char*>(in), sizeof in)) return true;
        for (const uint64_t w : in) {
            if (static_cast<uint32_t>(w) == kClosedLabel || static_cast<uint32_t>(w >> 32) == kClosedLabel) return true;
            char deep[96];
            if (is_pointer(w) && peek(w, deep, sizeof deep)) {
                if (is_closed_text(deep, sizeof deep)) return true;
                uint32_t d[24];
                std::memcpy(d, deep, sizeof d);
                for (const uint32_t x : d) if (x == kClosedLabel) return true;
            }
        }
    }
    return false;
}
void on_tip(void* c)
{
    Call* const call = static_cast<Call*>(c);
    if (g_here.load(std::memory_order_relaxed) && call && call->args && call->result) {
        const bool closed = is_closed_message(call->args[0]);
        uint32_t w[2] = {0, 0};
        if (!closed) peek(call->args[0], w, sizeof w);
        note('T', closed ? 1u : 0u, w[0], w[1]);
        if (closed) {
            call->result[0] = 0; // what a message that was turned down gives back
            return;
        }
    }
    g_hook[kTip].original(c);
}
void on_cool(void* c) // which cooldown keeps the bank closed?
{
    Call* const call = static_cast<Call*>(c);
    const bool here = g_here.load(std::memory_order_relaxed) && call && call->args && call->result;
    const uint32_t id = here ? static_cast<uint32_t>(call->args[0]) : 0;
    const uint64_t out = here ? call->args[1] : 0;
    g_hook[kCool].original(c);
    if (!here) return;
    uint32_t until = 0;
    const bool runs = (call->result[0] & 0xFFu) != 0;
    if (runs) peek(out, &until, sizeof until);
    note('C', id, runs ? 1u : 0u, until);
}

// ---------------------------------------------------------------- the script's event: {"blip":"30D07","place":"..",..,"bag":"1"}
bool field(std::string_view json, std::string_view key, uint32_t& out) noexcept
{
    char want[32];
    const int n = std::snprintf(want, sizeof want, "\"%.*s\"", static_cast<int>(key.size()), key.data());
    size_t at = json.find(std::string_view(want, static_cast<size_t>(n)));
    if (at == std::string_view::npos) return false;
    at += static_cast<size_t>(n);
    while (at < json.size() && (json[at] == ' ' || json[at] == ':' || json[at] == '"')) ++at;
    uint32_t v = 0;
    int digits = 0;
    for (; at < json.size() && digits < 8; ++at, ++digits) {
        const char ch = json[at];
        if (ch >= '0' && ch <= '9') v = v * 16u + static_cast<uint32_t>(ch - '0');
        else if (ch >= 'A' && ch <= 'F') v = v * 16u + static_cast<uint32_t>(ch - 'A' + 10);
        else if (ch >= 'a' && ch <= 'f') v = v * 16u + static_cast<uint32_t>(ch - 'a' + 10);
        else break;
    }
    if (digits == 0) return false;
    out = v;
    return true;
}

void send_mod(uint32_t what)
{
    char mod[40];
    std::snprintf(mod, sizeof mod, "{\"mod\":\"%08X\"}", what);
    g_host.emit_event("bhm_heist_mod", mod, VISE_EVENT_EMIT_DEFERRED);
}
void tell() // the notes, on the script tick
{
    const uint32_t have = g_notes.load(std::memory_order_acquire);
    for (; g_told < have && g_told < kNotes; ++g_told) {
        const Note& n = g_note[g_told];
        if (!n.ready.load(std::memory_order_acquire)) return;
        switch (n.kind) {
        case 'F': logf(VISE_LOG_INFO, "map asked for our marker %u, answered place 0x%08X", n.a, n.b); break;
        case 'L': logf(VISE_LOG_INFO, "map lights up 0x%08X, changed to 0x%08X", n.a, n.b); break;
        case 'I': logf(VISE_LOG_INFO, "card words %u: name 0x%08X text 0x%08X, changed to ours", n.c, n.a, n.b); break;
        case 'N': logf(VISE_LOG_INFO, "card number 0x%08X = %d", n.a, static_cast<int32_t>(n.c)); break;
        case 'H': logf(VISE_LOG_INFO, "card name 0x%08X = 0x%08X", n.a, n.c); break;
        case 'G': logf(VISE_LOG_INFO, "bag question: item 0x%08X, %u tags, %s, answer %u", n.a, n.b / 2u, n.b & 1u ? "yes" : "no", n.c); break;
        case 'P': logf(VISE_LOG_INFO, "card of place 0x%08X: has %u%s", n.a, n.b & 0xFFu, n.b & 0x100u ? ", our vault added" : ""); break;
        case 'w': logf(VISE_LOG_INFO, "the game's own take value there: %08X - %08X (vault 0x%08X)", n.a, n.b, n.c); break;
        case 'W': logf(VISE_LOG_INFO, "take value of place 0x%08X: %u more", n.a, n.b); break;
        case 'B': logf(VISE_LOG_INFO, "bag: item 0x%08X, size group %u, now %u", n.a, n.b, n.c); break;
        case 'M': {
            static const char* const how[] = {"extra on", "extra off", "style on", "style"};
            logf(VISE_LOG_INFO, "icon %s: 0x%08X, first on marker %u", how[n.b & 3u], n.a, n.c);
            if (n.b == 0) send_mod(n.a);
            break;
        }
        case 'T':
            if (n.a) logf(VISE_LOG_INFO, "the bank's closed message: turned down");
            else logf(VISE_LOG_INFO, "another message at the bank, shown (%08X %08X)", n.b, n.c);
            break;
        case 'V': logf(VISE_LOG_INFO, "take value: %08X - %08X, changed to ours (up to %08X)", n.a, n.b, n.c); break;
        case 'S': logf(VISE_LOG_INFO, "card state %08X, now %08X", n.a, n.b); break;
        case 's': logf(VISE_LOG_INFO, "card state bit %u: %u, now %u", n.a, n.b, n.c); break;
        case 'C': logf(VISE_LOG_INFO, "cooldown 0x%08X: %s, until %u", n.a, n.b ? "running" : "not running", n.c); break;
        default: break;
        }
    }
}

void tell_steps()
{
    std::vector<Step> now;
    {
        std::lock_guard<std::mutex> lk(g_step_lock);
        now.swap(g_step);
    }
    for (const Step& s : now) {
        switch (s.kind) {
        case 'R': {
            logf(VISE_LOG_INFO, "bag step: stack %u, %u pieces in the batch", s.a, s.b);
            char out[64];
            std::snprintf(out, sizeof out, "{\"id\":%u,\"n\":%u}", s.a, s.b);
            g_host.emit_event("bhm_heist_stack", out, VISE_EVENT_EMIT_DEFERRED);
            break;
        }
        case 'q': logf(VISE_LOG_INFO, "bag step: one piece alone, %s, %u stacks known, item 0x%08X", s.a == 2 ? "in no stack" : "its stack was taken before", s.b, s.c); break;
        case 'Q': logf(VISE_LOG_INFO, "bag step: something else, reason 0x%08X, kind 0x%08X, item 0x%08X", s.a, s.b, s.c); break;
        case 'U':
            logf(VISE_LOG_INFO, "bag step: a new bag");
            g_host.emit_event("bhm_heist_bag", "{\"new\":true}", VISE_EVENT_EMIT_DEFERRED);
            break;
        default: break;
        }
    }
}

// how full the game's own lists for things people and bags hold are: +0x10 to +0x2F of each, as they stand (only read)
void tell_bag()
{
    logf(VISE_LOG_INFO, "bag looks since the last report: %u, made small %u (largest was %u), word too old %u, bigger bag %s", g_looks.exchange(0), g_small.exchange(0),
         g_most.exchange(0), g_stale.exchange(0), g_bag.load() ? "on" : "off");
    static const uint32_t pool[] = {0x07ED55E8u, 0x07ED55D0u, 0x07ED55E0u, 0x07ED5620u, 0x07ED55D8u, 0x07ED5610u};
    for (const uint32_t rva : pool) {
        uint64_t at = 0;
        uint32_t w[12] = {};
        if (!g_base || !peek(g_base + rva, &at, sizeof at) || !peek(at, w, sizeof w)) continue;
        logf(VISE_LOG_INFO, "bag list %X: %X %X %X %X %X %X %X %X", rva & 0xFFFF, w[4], w[5], w[6], w[7], w[8], w[9], w[10], w[11]);
    }
}

void VISE_CALL on_event(void*, vise_str_view_t, vise_str_view_t payload)
{
    const std::string_view j = payload.data ? std::string_view(payload.data, payload.len) : std::string_view();
    uint32_t v = 0;
    if (field(j, "place", v)) g_place.store(v, std::memory_order_relaxed);
    if (field(j, "name", v)) g_name.store(v, std::memory_order_relaxed);
    if (field(j, "desc", v)) g_desc.store(v, std::memory_order_relaxed);
    if (field(j, "lit", v)) g_lit.store(v, std::memory_order_relaxed);
    if (field(j, "blip", v)) g_blip.store(v, std::memory_order_relaxed);
    if (field(j, "worth", v)) g_worth_id.store(v, std::memory_order_relaxed);
    if (field(j, "loat", v)) g_lo_at.store(v, std::memory_order_relaxed);
    if (field(j, "hiat", v)) g_hi_at.store(v, std::memory_order_relaxed);
    if (field(j, "lo", v)) g_lo.store(v, std::memory_order_relaxed);
    if (field(j, "hi", v)) g_hi.store(v, std::memory_order_relaxed);
    if (field(j, "stoff", v)) g_state_off.store(v, std::memory_order_relaxed);
    if (field(j, "ston", v)) g_state_on.store(v, std::memory_order_relaxed);
    if (field(j, "here", v)) g_here.store(v != 0, std::memory_order_relaxed);
    if (field(j, "group", v)) g_group.store(v, std::memory_order_relaxed);
    if (field(j, "bag", v)) {
        g_bag_until.store(v ? now_ms() + kBagFreshMs : 0, std::memory_order_relaxed);
        if (g_bag.exchange(v != 0, std::memory_order_relaxed) != (v != 0)) logf(VISE_LOG_INFO, "bigger bag: %s", v ? "on" : "off");
    }
    if (field(j, "look", v)) tell_bag();
    if (field(j, "hello", v)) {
        {
            std::lock_guard<std::mutex> lk(g_stack_lock);
            g_stack_used.clear(); // a fresh script counts from one again
        }
        char here[128];
        std::snprintf(here, sizeof here, "{\"map\":%s,\"bag\":%s,\"tip\":%s,\"stack\":%s}", g_hook[kFind].on && g_hook[kFindIndex].on && g_hook[kInfo].on ? "true" : "false",
                      g_hook[kTag].on ? "true" : "false", g_hook[kTip].on ? "true" : "false", g_hook[kBank].on ? "true" : "false");
        g_host.emit_event("bhm_heist_here", here, VISE_EVENT_EMIT_DEFERRED);
        for (uint32_t i = 0; i < g_told; ++i) // the script was loaded again: what it missed
            if (g_note[i].kind == 'M' && g_note[i].b == 0) send_mod(g_note[i].a);
    }
    tell();
    tell_steps();
}

} // namespace

VISE_PLUGIN_ENTRY(const vise_host_api_v1* host, vise_plugin_info_v1* info)
{
    const vise::Host api(host);
    // made for every VISE from ABI 1.6 (hooks) on, not only for the one this was built with
    if (!host || !info || host->abi_major != VISE_ABI_MAJOR || host->abi_minor < 6 ||
        host->size < offsetof(vise_host_api_v1, unregister_hook) + sizeof(void*))
        return VISE_ERR_ABI_MISMATCH;
    if (g_host) return VISE_ERR_ALREADY_REGISTERED;
    info->size = sizeof(*info);
    info->abi_major = VISE_ABI_MAJOR;
    info->abi_minor = 6;
    info->name = {kName, std::strlen(kName)};
    info->version = {kVersion, std::strlen(kVersion)};
    info->author = {"bank-heist-mod", 14};
    g_host = api;

    if (!api.has_hooks() || !api.has_events()) {
        logf(VISE_LOG_WARN, "this VISE has no hooks or events, not active");
        return VISE_OK;
    }
    vise_target_image_info_v1 image{};
    image.size = sizeof image;
    if (api.target_image(&image) != VISE_OK || image.coff_timestamp != kGameBuildTimestamp) {
        logf(VISE_LOG_WARN, "not game build 1.0.2.1 (%u), not active", image.coff_timestamp);
        return VISE_OK;
    }
    g_base = image.base_address;
    static const uint8_t tag_start[] = {0x56, 0x57, 0x48, 0x83, 0xEC, 0x38};
    for (int i = 0; i < kHooks; ++i) {
        vise_hook_desc_v1 d{};
        d.size = sizeof d;
        d.target_rva = g_hook[i].rva;
        d.detour = reinterpret_cast<void*>(kDetour[i]);
        d.original = reinterpret_cast<void**>(&g_hook[i].original);
        if (i == kTag) {
            d.expected = tag_start;
            d.expected_len = sizeof tag_start;
        }
        vise_handle_t h{};
        const auto status = api.register_hook(&d, &h);
        g_hook[i].on = status == VISE_OK && g_hook[i].original;
        logf(g_hook[i].on ? VISE_LOG_INFO : VISE_LOG_WARN, "%s: %s (+0x%llX)", g_hook[i].what,
             g_hook[i].on ? "ready" : vise_status_name(status), static_cast<unsigned long long>(g_hook[i].rva));
    }
    if (const auto status = api.subscribe_event("bhm_heist", &on_event, nullptr, &g_sub); status != VISE_OK)
        logf(VISE_LOG_WARN, "cannot hear the script: %s", vise_status_name(status));
    if (const auto status = api.subscribe_event("bhm_heist_stacks", &on_stacks, nullptr, &g_sub_stacks); status != VISE_OK)
        logf(VISE_LOG_WARN, "cannot hear about the stacks: %s", vise_status_name(status));
    if (const auto status = api.subscribe_event("bhm_heist_places", &on_places, nullptr, &g_sub_places); status != VISE_OK)
        logf(VISE_LOG_WARN, "cannot hear about the places: %s", vise_status_name(status));
    return VISE_OK;
}

VISE_PLUGIN_SHUTDOWN(const vise_host_api_v1* host)
{
    if (g_host.get() != host) return;
    g_blip.store(0);
    g_bag.store(false);
    g_here.store(false);
    g_real.store(0);
    // the hooks are already gone; "original" stays, a call may still be finishing
    g_host = vise::Host(nullptr);
}
