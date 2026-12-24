# RoKit — Roblox gameplay utilities

A small, dependency-free collection of reusable Luau modules for Roblox experiences. MIT licensed.

**Status: early development.** The first version includes a Studio test suite, but runtime verification is pending. Try it in a test place before using it in a live game.

## Modules

| Module | Use |
| --- | --- |
| Cooldown | Keyed action cooldowns with an injectable clock |
| WeightedChoice | Weighted loot or selection tables |
| Cleanup | Disconnect events, destroy instances and run cleanup callbacks |
| Inventory | Bounded in-memory item counts, with copyable snapshots |
| NumberFormat | Compact HUD values such as 12.5K |

## Installation

Clone or download this repository. In Roblox Studio, create a Folder named `RoKit` under ReplicatedStorage and copy each file in `src/` into a matching ModuleScript (without the .lua extension). For server-only modules, place your own copy under ServerScriptService instead.

If you use [Rojo](https://rojo.space/), `rojo serve` from the repository root lets you sync the included development project into a blank test place. The project includes the test runner.

## Quick examples

```lua
local RoKit = game:GetService("ReplicatedStorage"):WaitForChild("RoKit")

local cooldown = require(RoKit.Cooldown).new(2)
if cooldown:tryUse("player-123") then
    print("Action allowed")
end

local loot = require(RoKit.WeightedChoice).pick({
    { value = "Common", weight = 80 },
    { value = "Rare", weight = 20 },
})
print(loot)

local cleanup = require(RoKit.Cleanup).new()
cleanup:add(function()
    print("Released resources")
end)
local errors = cleanup:destroy()

local inventory = require(RoKit.Inventory).new(20)
assert(inventory:add("wood", 5))
print(inventory:count("wood"))

print(require(RoKit.NumberFormat).compact(12500)) -- 12.5K
```

## API notes

- **Cooldown.new(seconds, clock?)** — `:tryUse(key)` returns true only when allowed. `:remaining(key)` returns the seconds left. `:clear(key)` removes one entry; call `:prune()` periodically to discard unused expired keys.
- **WeightedChoice.pick(entries, rng?)** — returns the selected value or nil for zero total weight. Supply a Roblox Random for seeded sampling. Use dense entry arrays.
- **Cleanup.new()** — `:add(item)` accepts a callback, Instance or RBXScriptConnection. `:destroy()` disposes in reverse order, returns any error messages, and is idempotent.
- **Inventory.new(capacity)** — `:add(id, amount)` and `:remove(id, amount)` are all-or-nothing operations; `:count(id)` retrieves the quantity and `:snapshot()` returns a copy. Capacity is total item count, not number of distinct types.
- **NumberFormat.compact(number, decimals?)** — returns a truncated compact string for display only; decimals defaults to 1.

For multiplayer gameplay, enforce inventory, rewards and cooldown checks on the server; these modules do not implement network validation, data persistence or anti-cheat. Never award items on the basis of untrusted client input.

## Run the tests

Use the included Rojo development project in a blank Studio place, or install the modules manually and copy `tests/Run.server.lua` into a Script under ServerScriptService. Press Play and check the server Output for all six PASS messages and the final summary. Remove the test runner from production places.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). Bug reports, reproducible edge cases, documentation, tests and focused module improvements are welcome.

## License

[MIT](LICENSE). Not affiliated with Roblox Corporation. This project is a gameplay utility collection, not the similarly named Roblox toolchain manager.
