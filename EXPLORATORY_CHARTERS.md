# Exploratory Test Charters

Each charter is time-boxed and produces notes, screenshots/video, Output logs, and any verified defect report. Do not convert observations into bugs without repeatable evidence.

## Charter 1 — The edge-survivor

**Mission:** Challenge the Y-only elimination policy without using exploits.

**Time box:** 35 minutes.

Explore centers, all edges/corners, seams, stacked characters, normal jumps, late falls, dashes, pushes, and roots just above/below the line across standard and chaos collapses. Look for false deaths, late rewards, survivor/winner timing errors, or Void inconsistencies. Repeat with varying latency if possible.

## Charter 2 — Second Chance under chaos

**Mission:** Prove one token is consumed only after a successful first revival and never for an ineligible death.

**Time box:** 60 minutes.

Use dedicated profiles with 0–3 tokens. Explore first/second deaths, solo, simultaneous deaths, stage 16, overtime, void, push, disconnect, failed character load, reset attempts, and server shutdown during load/place/persist. Watch contender count, stage rewards, attributes, inventory, and reconnect state.

## Charter 3 — Hostile client and economy boundaries

**Mission:** Abuse every client-to-server interface without gaining movement, Coins, ownership, items, or persistence.

**Time box:** 45 minutes.

Send malformed types, missing fields, huge/NaN-like values where representable, long IDs, wrong categories, hidden outfit IDs, rapid requests, requests outside the lobby, duplicate preview requests, and lobby dash/push attempts. Record server stability, rate-limit behavior, profile deltas, and response codes.

## Charter 4 — 24-player social collapse

**Mission:** Find race conditions and readability failures at maximum intended capacity.

**Time box:** 75 minutes.

Run 24 clients through multiple rounds. Explore unique spawn spacing, late joins, shop opt-out, simultaneous falls, crowded tile edges, social color counts, pushes, disconnects, pending revivals, winner declaration, and return-to-lobby teleports. Record server/client performance and network ownership surprises.

## Charter 5 — Shop across hands and screens

**Mission:** Ensure every supported player can understand, browse, preview, buy, equip, and leave the shop without accidental round entry or currency loss.

**Time box:** 60 minutes.

Use mouse/keyboard, touch, and Xbox controller. Explore smallest phone, notched phone, tablet, desktop, TV overscan, rapid opening/closing, category wrapping, scrolling, insufficient Coins, consumable cap, reconnect, and opening near intermission end. Verify exactly five categories and no Outfit/Buy Coins tab.

## Charter 6 — Data adversity and recovery

**Mission:** Demonstrate that unstable persistence never lies to players or corrupts their profile.

**Time box:** 60 minutes.

Exercise fresh migration, active lock, stale lock, UpdateAsync failures, heartbeat loss, save retry, disconnect, shutdown, and reconnect. Confirm Locked/Offline sessions spectate, cannot shop, cannot earn transient rewards, do not replace stored data, and recover after the lock/outage clears.

## Charter 7 — Read it before it falls

**Mission:** Assess prompt comprehension and reaction time across every rule family.

**Time box:** 40 minutes.

Sample all color, ingredient, math, arena, and social prompts on desktop, small phone, and TV. Look for incorrect RichText fragments, purple/orange visibility on white text, truncation, ambiguous logic, countdown mismatch, low contrast, and audio competing with reading.

## Charter 8 — Long-session cleanup

**Mission:** Detect gradual performance degradation or retained temporary effects.

**Time box:** 45 minutes plus capture time.

Run repeated rounds, dashes, pushes, previews, victories, eliminations, and respawns. Capture baseline, 15-minute, and 30-minute instances, unparented instances, memory, frame time, and Output. Focus on custom-script counts that rise monotonically rather than normal PlayerModule/Animate objects.
