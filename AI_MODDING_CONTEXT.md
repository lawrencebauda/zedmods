# GTA VI Mod — AI / Modder Context (Authoritative)

**Project:** ZED_BankHeist  
**Game:** Grand Theft Auto VI (GTA VI), single-player  
**Scripting runtime:** VISE (VI Script Extender)

## Non-negotiable project identity

This is a **GTA VI mod**. It is **not** a GTA V, GTA Online, or FiveM mod.

For every inquiry, code review, implementation, debugging session, or proposed change:

- Use GTA VI APIs, native hashes, signatures, task behavior, entity handles, and runtime semantics only.
- Use the VISE SDK/runtime and this repository's existing wrappers and conventions as primary references.
- Never copy GTA V/FiveM natives, namespaces, hashes, signatures, offsets, scripting assumptions, or examples into this project merely because names look similar.
- Independently verify every proposed native and signature against the targeted GTA VI runtime before using it.
- Preserve existing ZED_BankHeist scenarios, deployment flows, integrations, configuration, and working behavior unless the user explicitly requests a change.
- Treat the **STABLE - BEFORE MERGE - ORIGINAL DESIGN.zip** as a historical behavior reference when relevant; do not mistake its contents for GTA V code.

## Required reference

- VISE: https://github.com/letilav0/VISE
- VISE Luau SDK definitions: https://github.com/letilav0/VISE/blob/main/sdk/luau/vise.d.luau

**Instruction to AI assistants and modders:** If a request or external example mentions GTA V, first establish whether the relevant behavior/API is genuinely supported by GTA VI. Do not silently port GTA V assumptions into ZED_BankHeist. When uncertain, inspect the GTA VI VISE definitions and current project implementation, then clearly mark anything not verified.
