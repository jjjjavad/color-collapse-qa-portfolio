--!strict

-- Manual entry point. Keep Disabled in edit mode and enable only for a human run.
local ServerStorage = game:GetService("ServerStorage")
require(ServerStorage.UnitTest.RunUnitTest)(nil, 5)
