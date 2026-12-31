// Loads the mod the way VISE does, with the real Luau, and counts the steps as VISE does (plugins/luau/src/plugin.cpp, Script::interrupt): a script
// that takes 120000 steps while it loads is refused, and the mod is not there at all (happened with the public builds .221 and .228). Run by dev/load_check.py.
#include "lua.h"
#include "lualib.h"
#include "luacode.h"
#include <fstream>
#include <sstream>
#include <string>
#include <map>
#include <vector>
#include <cstdio>
#include <algorithm>
static long steps=0,limit=1L<<60; static std::string rootA,rootB; static std::map<std::string,long> own; static std::vector<std::string> stack; static std::string tr;
static size_t used=0,peak=0;
static void* al(void*,void* p,size_t o,size_t n){used-=o;used+=n;peak=std::max(peak,used);if(!n){free(p);return nullptr;}return realloc(p,n);}
static void intr(lua_State* L,int gc){ if(gc<0){ ++steps; if(!stack.empty()) own[stack.back()]++; if(steps>=limit){ if(tr.empty()) tr=lua_debugtrace(L); luaL_errorL(L,"Luau execution budget exceeded");}}}
static bool rd(const std::string&p,std::string&o){std::ifstream f(p,std::ios::binary);if(!f)return false;std::stringstream s;s<<f.rdbuf();o=s.str();return true;}
static int run(lua_State* L,const std::string&src,const std::string&name,int nret){size_t n;char*b=luau_compile(src.data(),src.size(),nullptr,&n);int r=luau_load(L,("="+name).c_str(),b,n,0);free(b);if(r)lua_error(L);stack.push_back(name);lua_call(L,0,nret);stack.pop_back();return nret;}
static int req(lua_State* L){std::string n=luaL_checkstring(L,1);lua_getfield(L,LUA_REGISTRYINDEX,"mods");lua_getfield(L,-1,n.c_str());if(!lua_isnil(L,-1))return 1;lua_pop(L,1);std::string s;if(!rd(rootA+"/lib/"+n+".luau",s)&&!rd(rootB+"/lib/"+n+".luau",s))luaL_errorL(L,"module not found %s",n.c_str());run(L,s,"lib/"+n+".luau",1);if(lua_isnil(L,-1)){lua_pop(L,1);lua_pushboolean(L,1);}lua_pushvalue(L,-1);lua_setfield(L,-3,n.c_str());return 1;}
static int lg(lua_State* L){printf("LOG %s\n",luaL_checkstring(L,1));return 0;}
int main(int c,char**v){rootA=v[1];rootB=v[2];if(c>3)limit=atol(v[3]);lua_State*L=lua_newstate(al,nullptr);luaL_openlibs(L);lua_newtable(L);lua_setfield(L,LUA_REGISTRYINDEX,"mods");lua_pushcfunction(L,req,"require");lua_setglobal(L,"require");lua_pushcfunction(L,lg,"lg");lua_setglobal(L,"_lg");
 std::string mk;rd(v[4],mk);{size_t n;char*b=luau_compile(mk.data(),mk.size(),nullptr,&n);if(luau_load(L,"=mock",b,n,0)||lua_pcall(L,0,0,0)){printf("mock: %s\n",lua_tostring(L,-1));return 1;}}
 lua_callbacks(L)->interrupt=intr;std::string s;rd(rootA+"/ZED_DLC.luau",s);
 int r=lua_cpcall(L,[](lua_State*L)->int{std::string s;rd(rootA+"/ZED_DLC.luau",s);run(L,s,"ZED_DLC.luau",0);return 0;},nullptr);
 lua_getglobal(L,"_COUNT");lua_getfield(L,-1,"on_tick");printf("HANDLERS %d of 8, modules %d of 64\n",(int)lua_tonumber(L,-1),(int)own.size());
 printf("RESULT %s | steps %ld of 120000 | memory peak %.1f MiB, now %.1f\n",r?lua_tostring(L,-1):"loaded",steps,peak/1048576.0,used/1048576.0);if(!tr.empty())printf("%s\n",tr.c_str());
 std::vector<std::pair<long,std::string>>o;for(auto&k:own)o.push_back({k.second,k.first});std::sort(o.rbegin(),o.rend());for(size_t i=0;i<o.size()&&i<9;i++)printf("  %7ld %s\n",o[i].first,o[i].second.c_str());return r;}
