-- Example.client.lua
-- Place Main as a ModuleScript beside this LocalScript.
-- This example only demonstrates UI controls; connect callbacks to your own
-- legitimate game systems.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Library = require(ReplicatedStorage:WaitForChild("BumpUI"):WaitForChild("Main"))

local home = Library:CreateTab("Dashboard")
home:AddSection("GETTING STARTED")
home:AddNote("This is an example of how to build tabs and controls with Bump UI.")

local enabled = false
home:AddToggle("Example toggle", false, function(value)
    enabled = value
    print("Example toggle:", enabled)
end)

home:AddSlider("Example slider", 0, 100, 35, 0, function(value)
    print("Slider value:", value)
end)

home:AddDropdown("Example dropdown", {"Option A", "Option B", "Option C"}, "Option A", function(value)
    print("Selected:", value)
end)

home:AddSection("APPEARANCE", "Right")
home:AddColorPicker("Example color", Color3.fromRGB(130, 104, 76), function(color)
    print("Selected color:", color)
end, "Right")

home:AddKeybind("Example keybind", Enum.KeyCode.G, {
    Mode = "Toggle",
    Modes = true,
    OnTrigger = function(active, mode)
        print("Keybind triggered:", active, mode)
    end
}, "Right")

local settings = Library:CreateTab("Settings")
settings:AddSection("SETTINGS")
settings:AddNote("Add your own settings here.")
settings:AddToggle("Example setting", true, function(value)
    print("Setting changed:", value)
end)

