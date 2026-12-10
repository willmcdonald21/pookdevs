-- The guided quests a new player follows (Config.StarterQuests). Progress is saved as the
-- quest being worked on (StarterQuest, past the end once they're all done) and how far
-- along it is (StarterQuestCount). Rewards go straight into the save, and the toast for
-- each finished quest waits until the next sync, so callers only need to sync as usual.
-- This is its own module because BakerySystem is at Luau's limit of 200 local variables.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

local StarterQuests = {}

-- Quests finished since the save was last synced, waiting for their toast.
local finished = setmetatable({}, { __mode = "k" })

local function complete(data, quest)
	data.Coins += quest.Coins or 0
	data.Stars += quest.Stars or 0
	data.StarterQuest += 1
	data.StarterQuestCount = 0
	finished[data] = finished[data] or {}
	table.insert(finished[data], quest)
end

-- A Level quest the bakery has already reached is done as soon as it comes up.
local function catchUp(data)
	local quest = Config.StarterQuests[data.StarterQuest]
	while quest and quest.Kind == "Level" and data.BakeryLevel >= quest.Target do
		complete(data, quest)
		quest = Config.StarterQuests[data.StarterQuest]
	end
end

-- Counts something the player did toward the current quest. For Level, value is the level
-- reached; for the rest, how many (1 if left out). Returns true if the quest moved on.
function StarterQuests.Progress(data, kind, value)
	local quest = data and Config.StarterQuests[data.StarterQuest]
	if not quest or quest.Kind ~= kind then
		return false
	end
	if kind == "Level" then
		data.StarterQuestCount = math.min(value or data.BakeryLevel, quest.Target)
	else
		data.StarterQuestCount = math.min(data.StarterQuestCount + (value or 1), quest.Target)
	end
	if data.StarterQuestCount < quest.Target then
		return false
	end
	complete(data, quest)
	catchUp(data)
	return true
end

-- True once every quest is done, or skipped by a save from before quests existed.
function StarterQuests.Done(data)
	return data.StarterQuest > #Config.StarterQuests
end

-- What the client's quest card shows. Called from syncStats, which also gives the toast
-- for each quest finished since the last sync.
function StarterQuests.State(player, data, notify)
	catchUp(data)
	local list = finished[data]
	if list then
		finished[data] = nil
		for _, quest in list do
			notify(player, ("Quest complete! +%s"):format(Config.QuestRewardText(quest)), "Ding")
		end
	end
	return { Index = data.StarterQuest, Count = data.StarterQuestCount }
end

return StarterQuests
