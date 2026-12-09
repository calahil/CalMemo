# CalMemo

**CalMemo** is a lightweight World of Warcraft Classic Era (Forever) to-do and errand tracker designed to keep you from forgetting what you need to do the next time you hearth back to town.

Jot down or click quick memo buttons on Blizzard's UI while out questing—like visiting your class trainer or training a profession—and let CalMemo automatically surface your list the moment you step foot inside a major city.

---

### Features

* **Quest-to-City Reminders:** Quickly add class, profession, or custom tasks while out in the world so you never forget an errand after a long grind.
* **Automatic City Detection:** Your memo window automatically pops up as soon as you enter a major capital city with active tasks on your list.
* **Smart Nearest-Trainer Routing:** Clicking a class or profession task calculates the closest matching trainer in your current city (prioritizing higher-tier profession trainers when available).
* **TomTom & Built-In Map Pin Support:** Automatically sets a **TomTom** waypoint when clicked, or places a World Map and Minimap edge pin via **HereBeDragons** if TomTom is not installed.
* **Quick UI Integration:** Convenient buttons attached directly to relevant Blizzard frames (such as your Spellbook) plus a toggleable minimap button.
* **Farming History:** Start and stop farming sessions to record received item loot and approximate zone locations. Browse Tracked, Ignored, and Session History tabs; right-click an item to ignore, restore, or delete its history. History is stored account-wide.
* **Crafting Farm Suggestions:** When both Farming and Crafting are enabled, queued recipes can show reagent shortages and the best observed farming zone from CalMemo history. Suggestions are marked provisional when the sample is small.

---

### Usage

1. Click the **CalMemo** button on your Spellbook or minimap (or use your slash command) to add tasks while out questing.
2. Hearth or travel to any major city—your memo list will appear automatically if you have pending tasks.
3. **Click any task** in your list to immediately set a waypoint to the nearest matching trainer in that city.
4. Use `/cm farm` to open the Farming History window and start or stop a session. Use the tabs to filter tracked and ignored items, and right-click an item for its actions.

---

### Optional Dependencies

* **TomTom:** Enables 3D directional arrow waypoints when clicking a trainer task (falls back to built-in map/minimap pins if not installed).
