# Bump UI split

This folder contains a reusable UI module and a separate usage example.

## Roblox Studio setup

1. Create a Folder named `BumpUI` inside `ReplicatedStorage`.
2. Add `Main.lua` as a **ModuleScript** named `Main`.
3. Add `Example.client.lua` as a **LocalScript** under `StarterPlayerScripts`.
4. Run the game. The example requires `ReplicatedStorage.BumpUI.Main`.

## Basic usage

```lua
local Library = require(game:GetService("ReplicatedStorage").BumpUI.Main)

local tab = Library:CreateTab("Dashboard")
tab:AddSection("GENERAL")
tab:AddToggle("Enabled", false, function(value)
    print("Enabled:", value)
end)
tab:AddSlider("Amount", 0, 100, 25, 0, function(value)
    print("Amount:", value)
end)
```

## Available tab methods

- `AddSection(title, column?)`
- `AddNote(message, column?)`
- `AddToggle(label, default, callback?, bind?, column?)`
- `AddSlider(label, min, max, default, decimals?, callback?, column?)`
- `AddDropdown(label, options, default, callback?, column?)`
- `AddColorPicker(label, defaultColor, callback?, column?)`
- `AddKeybind(label, defaultKey, options?, column?)`
- `Select()`

Use `column = "Right"` to place a control in the right column; otherwise it goes in the left.

`Library:Destroy()` unloads the UI. The UI module is client-side and should be required from a LocalScript.

The example only demonstrates UI controls. Connect callbacks to your own game systems as needed.
