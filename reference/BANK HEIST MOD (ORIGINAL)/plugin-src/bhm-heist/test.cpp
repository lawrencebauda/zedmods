// offline test: a pretend VISE and a pretend game around the real plugin code
#include "src/main.cpp"
#include <map>
#include <string>
#include <vector>
#include <cassert>
#include <utility>
static std::map<uint64_t, void*> hooks; static vise_event_fn heard, stacks, places; static std::vector<std::pair<uint32_t, std::string>> bank; static std::vector<std::string> sents; static std::vector<std::string> logs; static std::string sent; static uint32_t stamp = 1794606036u; static bool deny = false;
static uint32_t litnow = 0; static int calls = 0;
static void game(uint64_t rva, uint64_t* a, uint64_t* r) {
    ++calls;
    switch (rva) {
    case 0x03CD0560: case 0x03CD0510: r[0] = a[0] == 500 ? 0x22C7CE5A : a[0] == 600 ? 0x07B6E194 : a[0] == 601 ? 0x7E8E1A62 : 0; break;
    case 0x03E907E0: litnow = (uint32_t)a[0]; break;
    case 0x04509C50: { auto* o = (uint32_t*)a[2]; if ((uint32_t)a[0] == 0x22C7CE5A) { o[2] = 0x22C7CE5A; o[3] = 0x2B09B9A7; r[0] = 1; } else r[0] = 0; break; }
    case 0x03CD18A0: r[0] = a[1] == kHas ? 3 : 22000; break; case 0x03CD1900: r[0] = a[1] == kVaultType ? 0 : 7; break;
    case 0x04469150: { auto* o = (uint32_t*)a[4]; o[2] = 26000; o[3] = 60000; if (a[0] == 0xF10A) { float f = 5000, g = 20000; memcpy(o + 2, &f, 4); memcpy(o + 3, &g, 4); o[5] = (uint32_t)a[2]; } r[0] = 1; break; }
    case 0x03CD33E0: r[0] = 0x80E81; break; case 0x03CD4AC0: r[0] = (0x80E81 >> a[1]) & 1; break;
    case 0x044C1970: r[0] = 55; break; case 0x04A96770: *(uint32_t*)a[1] = 999; r[0] = a[0] == 5; break;
    case 0x044BC2F0: case 0x044BC550: case 0x044BC350: case 0x044BC630: r[0] = 1; break;
    case 0x03E89A60: { auto* b = (uint8_t*)a[1]; uint32_t it; memcpy(&it, b + 0x14, 4); char h[40] = {}; for (int i = 0; i < 16; ++i) snprintf(h + i * 2, 3, "%02X", b[0x18 + i]); bank.push_back({it, h}); r[0] = bank.size() - 1; break; } case 0x03E89B20: case 0x03E896A0: r[0] = 1; break;
    case 0x03E8CA20: if (a[0] == 0xF3A2B841 || a[0] == 0x1234) { *(int32_t*)a[3] = 9; r[0] = 1; } else r[0] = 0; break;
    }
}
template <uint64_t R> static void orig(void* c) { auto* k = (Call*)c; game(R, k->args, k->result); }
static void* origs(uint64_t r) { switch (r) { case 0x03CD0560: return (void*)orig<0x03CD0560>; case 0x03CD0510: return (void*)orig<0x03CD0510>; case 0x03E907E0: return (void*)orig<0x03E907E0>; case 0x04509C50: return (void*)orig<0x04509C50>; case 0x03CD18A0: return (void*)orig<0x03CD18A0>; case 0x03CD1900: return (void*)orig<0x03CD1900>; case 0x044C1970: return (void*)orig<0x044C1970>; case 0x04469150: return (void*)orig<0x04469150>; case 0x03CD33E0: return (void*)orig<0x03CD33E0>; case 0x03CD4AC0: return (void*)orig<0x03CD4AC0>; case 0x04A96770: return (void*)orig<0x04A96770>; case 0x044BC2F0: return (void*)orig<0x044BC2F0>; case 0x03E89A60: return (void*)orig<0x03E89A60>; case 0x03E89B20: return (void*)orig<0x03E89B20>; case 0x03E896A0: return (void*)orig<0x03E896A0>; case 0x044BC550: return (void*)orig<0x044BC550>; case 0x044BC350: return (void*)orig<0x044BC350>; case 0x044BC630: return (void*)orig<0x044BC630>; } return (void*)orig<0x03E8CA20>; }
static uint64_t call(uint64_t rva, uint64_t a0, uint64_t a1 = 0, uint64_t a2 = 0, uint64_t a3 = 0, uint64_t a4 = 0) { uint64_t a[5] = {a0, a1, a2, a3, a4}, r[2] = {0, 0}; Call c{a, r}; ((Handler*)hooks[rva])(&c); assert(a[0] == a0); return r[0]; }
static void say(const char* j) { heard(nullptr, {"bhm_heist", 9}, {j, strlen(j)}); }
int main(int argc, char**) {
    if (argc > 1) stamp = 1;
    vise_host_api_v1 h{}; h.size = sizeof h; h.abi_major = VISE_ABI_MAJOR; h.abi_minor = 6;
    h.query_capability = [](void*, vise_str_view_t, int32_t* o) -> vise_status_t { *o = 1; return VISE_OK; };
    h.log = [](void*, vise_log_level_t, vise_str_view_t m) { logs.emplace_back(m.data, m.len); };
    h.target_image = [](void*, vise_target_image_info_v1* i) -> vise_status_t { i->coff_timestamp = stamp; return VISE_OK; };
    h.register_hook = [](void*, const vise_hook_desc_v1* d, vise_handle_t* o) -> vise_status_t { if (deny) return VISE_ERR_NOT_SUPPORTED; *d->original = origs(d->target_rva); hooks[d->target_rva] = d->detour; o->id = 1; return VISE_OK; };
    h.subscribe_event = [](void*, vise_str_view_t n, vise_event_fn f, void*, vise_handle_t*) -> vise_status_t { if (std::string(n.data, n.len) == "bhm_heist") heard = f; else if (std::string(n.data, n.len) == "bhm_heist_stacks") stacks = f; else places = f; return VISE_OK; };
    h.emit_event = [](void*, vise_str_view_t, vise_str_view_t p, uint32_t) -> vise_status_t { sent.assign(p.data, p.len); sents.push_back(sent); return VISE_OK; };
    vise_plugin_info_v1 info{}; info.size = sizeof info;
    assert(vise_plugin_init(&h, &info) == VISE_OK);
    if (argc > 1) { assert(hooks.empty()); puts("wrong game build: nothing hooked"); return 0; }
    assert(hooks.size() == 18);
    // before the script says anything: all as in the plain game
    int32_t g = 0; assert(call(0x03CD0560, 77) == 0); assert(call(0x03E8CA20, 0xF3A2B841, 0, 19, (uint64_t)&g) == 1 && g == 9);
    say("{\"blip\":\"4D\",\"place\":\"22C7CE5A\",\"name\":\"D47021CF\",\"desc\":\"DEADBEEF\",\"lit\":\"1FB50A82\",\"bag\":\"0\",\"hello\":\"1\"}");
    assert(sent == "{\"map\":true,\"bag\":true,\"tip\":true,\"stack\":true}");
    uint32_t o[8] = {};
    for (uint64_t f : {0x03CD0560ull, 0x03CD0510ull}) {
        assert(call(f, 77) == 0x22C7CE5A); call(0x03E907E0, 0x22C7CE5A); assert(litnow == 0x1FB50A82);
        assert(call(0x04509C50, 0x22C7CE5A, 0, (uint64_t)o) == 1 && o[2] == 0xD47021CF && o[3] == 0xDEADBEEF);
        assert(call(0x03CD18A0, 0x22C7CE5A, 0xAA) == 22000);
        // the real Fleeca keeps its own card and building
        assert(call(f, 500) == 0x22C7CE5A); call(0x03E907E0, 0x22C7CE5A); assert(litnow == 0x22C7CE5A);
        assert(call(0x04509C50, 0x22C7CE5A, 0, (uint64_t)o) == 1 && o[2] == 0x22C7CE5A && o[3] == 0x2B09B9A7);
        assert(call(f, 3) == 0); call(0x03E907E0, 0); assert(litnow == 0);
    }
    g = 0; call(0x03E8CA20, 0xF3A2B841, 0, 19, (uint64_t)&g); assert(g == 9); // bag off
    say("{\"bag\":\"1\",\"group\":\"0\"}");
    call(0x03E8CA20, 0xF3A2B841, 0, 19, (uint64_t)&g); assert(g == 0);
    call(0x03E8CA20, 0x1234, 0, 19, (uint64_t)&g); assert(g == 0); say("{\"group\":\"6\"}"); call(0x03E8CA20, 0x1234, 0, 19, (uint64_t)&g); assert(g == 6); say("{\"group\":\"B\"}"); call(0x03E8CA20, 0x1234, 0, 19, (uint64_t)&g); assert(g == 9);
    call(0x03E8CA20, 0xF3A2B841, 0, 5, (uint64_t)&g); assert(g == 9);         // another question
    g_bag_until = now_ms() - 1; call(0x03E8CA20, 0xF3A2B841, 0, 19, (uint64_t)&g); assert(g == 9); // script gone
    say("{\"blip\":\"0\",\"bag\":\"0\"}"); assert(call(0x03CD0560, 77) == 0);
    { // take value
        say("{\"blip\":\"4D\",\"worth\":\"E2607C48\",\"loat\":\"3\",\"hiat\":\"4\",\"lo\":\"186A0\",\"hi\":\"222E0\"}");
        uint32_t w[8] = {}; auto worth = [&](uint64_t id) { call(0x04469150, id, 1, 2, 1, (uint64_t)w); return w[3]; };
        call(0x03CD0510, 77); assert(worth(0xE2607C48) == 140000 && w[2] == 100000);
        assert(worth(0x1111) == 60000);                                         // another bank's value
        g_ours_at = now_ms() - 5000; assert(worth(0xE2607C48) == 60000 && w[2] == 26000); // a real robbery later
        call(0x03CD0510, 77); call(0x03CD0510, 500); assert(worth(0xE2607C48) == 60000); // the map moved on to another marker
        call(0x03CD0510, 77); say("{\"hiat\":\"0\"}"); assert(worth(0xE2607C48) == 60000);
        say("{\"hiat\":\"FFFF\"}"); assert(worth(0xE2607C48) == 60000);
    }
    { // check marks
        say("{\"stoff\":\"E00\",\"ston\":\"0\"}"); call(0x03CD0510, 77);
        assert(call(0x03CD33E0, 0x22C7CE5A) == 0x80081 && call(0x03CD4AC0, 0x22C7CE5A, 11) == 0 && call(0x03CD4AC0, 0x22C7CE5A, 7) == 1);
        say("{\"ston\":\"800\"}"); assert(call(0x03CD33E0, 0x22C7CE5A) == 0x80881 && call(0x03CD4AC0, 0x22C7CE5A, 11) == 1 && call(0x03CD4AC0, 0x22C7CE5A, 9) == 0);
        assert(call(0x03CD33E0, 0x999) == 0x80E81);                                    // another place
        call(0x03CD0510, 500); assert(call(0x03CD33E0, 0x22C7CE5A) == 0x80E81);       // the real bank itself
        call(0x03CD0510, 77); g_ours_at = now_ms() - 5000; assert(call(0x03CD33E0, 0x22C7CE5A) == 0x80E81); // later, map closed
    }
    { // a real bank with our vault
        auto pl = [](const char* j) { places(nullptr, {"bhm_heist_places", 16}, {j, strlen(j)}); };
        const uint64_t P = 0x07B6E194; say("{\"loat\":\"3\",\"hiat\":\"4\"}");
        call(0x03CD0510, 600); assert(call(0x03CD18A0, P, kHas) == 3);          // nothing told yet
        pl("{\"vt\":\"57FF90E7\",\"fl\":\"1\",\"p\":\"07B6E194:F10A:0:1D4C0;1234:5:1:0\"}");
        for (uint64_t f : {0x03CD0560ull, 0x03CD0510ull}) {
            assert(call(f, 600) == P && call(0x03CD18A0, P, kHas) == 7 && call(0x03CD18A0, P, 0xAA) == 22000 && call(0x03CD1900, P, kVaultType) == 0x57FF90E7 && call(0x03CD1900, P, 5) == 7);
            call(0x03E907E0, P); assert(litnow == P);
            assert(call(0x03CD33E0, P) == 0x80681 && call(0x03CD4AC0, P, 11) == 0 && call(0x03CD4AC0, P, 9) == 1);
            uint32_t w[8] = {}; float lo, hi; call(0x04469150, 0xF10A, 1, 0x57FF90E7, 1, (uint64_t)w); memcpy(&lo, w + 2, 4); memcpy(&hi, w + 3, 4); assert(lo == 125000.f && hi == 140000.f && w[5] == 0);
            assert(call(f, 601) == 0x7E8E1A62 && call(0x03CD18A0, 0x7E8E1A62, kHas) == 3 && call(0x03CD18A0, P, kHas) == 3 && call(0x03CD33E0, P) == 0x80E81); // another bank on the map
        }
        pl("{\"p\":\"07B6E194:F10A:1:0\"}"); call(0x03CD0510, 600); assert(call(0x03CD33E0, P) == 0x80E81 && call(0x03CD4AC0, P, 11) == 1);
        g_real_at = now_ms() - 5000; assert(call(0x03CD18A0, P, kHas) == 3 && call(0x03CD1900, P, kVaultType) == 0); // map closed: a robbery sees the plain game
        { uint32_t w[8] = {}; float lo; call(0x04469150, 0xF10A, 1, 2, 1, (uint64_t)w); memcpy(&lo, w + 2, 4); assert(lo == 5000.f && w[5] == 2); }
        pl("{\"p\":\"07B6E194:F1\"}"); call(0x03CD0510, 600); assert(call(0x03CD18A0, P, kHas) == 3); pl("{\"p\":\"zz\"}"); pl(""); pl("{\"p\":\"\"}"); pl("{\"p\"");
    }
    { // messages
        alignas(16) static uint64_t rec[20] = {}, sub[16] = {}; static char words[96]; static uint32_t deep[24] = {};
        auto tip = [&] { return call(0x044C1970, (uint64_t)rec); };
        rec[3] = 0x5D143BBF; assert(tip() == 55);             // not at the bank: shown
        say("{\"here\":\"1\"}"); assert(tip() == 0);
        rec[3] = 0; assert(tip() == 55);
        rec[4] = 0x5D143BBFull << 32; assert(tip() == 0); rec[4] = 0;
        strcpy(words, "Sinfrontera"); rec[5] = (uint64_t)sub; sub[2] = (uint64_t)words; assert(tip() == 55);
        strcpy(words, kClosedMark); assert(tip() == 0); strcpy(words, "Press F"); assert(tip() == 55);
        sub[2] = (uint64_t)deep; deep[7] = 0x5D143BBF; assert(tip() == 0); sub[2] = 0;
        rec[5] = (uint64_t)words; static char big[160]; strcpy(big, "x "); strcat(big, kClosedMark); rec[5] = (uint64_t)big; assert(tip() == 0); rec[5] = 0; assert(tip() == 55);
        assert(call(0x044C1970, 0) == 55);
        uint32_t u = 0; assert(call(0x04A96770, 5, (uint64_t)&u) == 1 && u == 999); assert(call(0x04A96770, 6, (uint64_t)&u) == 0);
        say("{\"here\":\"0\"}"); rec[3] = 0x5D143BBF; assert(tip() == 55);
    }
    { // whole stacks
        auto id = [](int n) { char h[40]; snprintf(h, sizeof h, "C100DB422F92822F0666316B%02X000200", n); return std::string(h); };
        auto tell_stacks = [&](const std::string& j) { stacks(nullptr, {"bhm_heist_stacks", 16}, {j.data(), j.size()}); };
        auto grp = [&](int g, int a, int n) { char h[24]; snprintf(h, sizeof h, "%X=7465B636:", g); std::string s = h; for (int i = 0; i < n; ++i) s += (i ? "," : "") + id(a + i); return s; };
        struct Block { uint64_t cb = 0; uint32_t reason = 0xC53CD33B, z = 0, loot = 0x0537AEB1, item = 0x7465B636; uint8_t h[16]; uint8_t rest[0x100] = {}; };
        auto take = [&](int n, uint32_t reason = 0xC53CD33B) { static Block b; b.reason = reason; std::string h = id(n); for (int i = 0; i < 16; ++i) b.h[i] = (uint8_t)strtoul(h.substr((size_t)i * 2, 2).c_str(), nullptr, 16);
            uint8_t before[0x40]; memcpy(before, &b, 0x40); uint64_t a[4] = {0x200000000ull, (uint64_t)&b}, res[4] = {}; FullCall c{a, res, 2, 0}; bank.clear(); ((Handler*)hooks[0x03E89A60])(&c); assert(memcmp(before, &b, 0x40) == 0 && res[0] == 0); return bank.size(); };
        assert(take(1) == 1);                                                  // nothing known: the game's own money
        tell_stacks("{\"s\":\"1\",\"g\":\"" + grp(1, 1, 5) + ";" + grp(2, 6, 5) + "\"}"); assert(take(1) == 1); // not finished yet
        tell_stacks("{\"g\":\"" + grp(3, 11, 3) + ";" + grp(0x1F, 20, 1) + "\",\"e\":\"1\"}");
        assert(take(2, 5) == 1);                                               // another reason
        assert(take(3) == 5 && bank[0].second == id(3) && bank[1].second == id(1) && bank[4].second == id(5) && bank[4].first == 0x7465B636);
        assert(take(3) == 1 && take(4) == 1);                                  // each stack once
        assert(take(12) == 3); assert(take(20) == 1); assert(take(99) == 1);
        sents.clear(); say("{}"); assert(sents.size() == 3 && sents[0] == "{\"id\":1,\"n\":5}" && sents[1] == "{\"id\":3,\"n\":3}" && sents[2] == "{\"id\":31,\"n\":1}");
        tell_stacks("{\"s\":\"1\",\"g\":\"" + grp(2, 6, 5) + "\",\"e\":\"1\"}"); assert(take(12) == 1 && take(6) == 5);
        tell_stacks("{\"s\":\"1\",\"g\":\"zz;=;5=;7=1:ab,;" + grp(9, 40, 2).substr(0, 60) + "\",\"e\":\"1\"}"); assert(take(40) == 1); // rubbish
        tell_stacks("{\"s\":\"1\",\"e\":\"1\"}"); assert(take(7) == 1); tell_stacks("");
        std::string big = "{\"s\":\"1\",\"e\":\"1\",\"g\":\""; for (int i = 0; i < 300; ++i) big += grp(1000 + i, 1, 5) + ";"; tell_stacks(big + "\"}");
        tell_stacks("{\"s\":\"1\",\"g\":\"" + grp(1, 1, 5) + "\",\"e\":\"1\"}"); assert(take(1) == 1); say("{\"hello\":\"1\"}"); assert(take(1) == 5); // the script was loaded again
        say("{\"here\":\"1\"}"); static Block b; b.item = 0x273D6E6F; assert(call(0x03E89B20, 0xC0000002, (uint64_t)&b) == 1); sents.clear(); say("{}"); assert(sents.size() == 1 && sents[0] == "{\"new\":true}"); b.item = 5; call(0x03E89B20, 1, (uint64_t)&b); sents.clear(); say("{}"); assert(sents.empty()); call(0x03E89B20, 1, 0); say("{\"here\":\"0\"}");
        for (int i = 0; i < 3000; ++i) step('x', 1, 13, 0); say("{}");
    }
    { // icons
        say("{\"blip\":\"4D\"}"); sent.clear(); assert(call(0x044BC2F0, 77, 0xAAAA) == 1); say("{}"); assert(sent.empty()); // our own marker
        assert(call(0x044BC2F0, 12, 0xC10C) == 1); assert(call(0x044BC550, 12, 0xD0D0) == 1); assert(call(0x044BC630, 12, 0xE0E0) == 1); say("{}"); assert(sent == "{\"mod\":\"0000C10C\"}");
        sent.clear(); call(0x044BC2F0, 13, 0xC10C); say("{}"); assert(sent.empty()); say("{\"hello\":\"1\"}"); assert(sent == "{\"mod\":\"0000C10C\"}"); // each once, and again for a new script
    }
    say("rubbish"); say("{\"blip\":}"); heard(nullptr, {}, {nullptr, 0});
    for (uint32_t i = 0; i < 500; ++i) { note('N', i, 0, 0); } say("{}");
    vise_plugin_shutdown(&h);
    for (auto& l : logs) if (l.find("bag step") != std::string::npos) puts(l.c_str());
    puts("ALL OK");
}
