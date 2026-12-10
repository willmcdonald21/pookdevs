-- The starter quest card at the top of the screen: "Quest 3 of 8", what to do, a progress
-- bar, the reward, and a "Show me" button for quests done in a menu. It pops when a quest
-- is finished, hides while a menu is open or the player is decorating, and goes away once
-- every quest is done, with a last popup. BakeryClient requires this and calls the function
-- it returns with its gui, colours, the state event and a few helpers (ctx), like LevelBadge.
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

local CARD_SIZE = UDim2.fromOffset(380, 74)
local CARD_POSITION = UDim2.new(0.5, 0, 0, 80)

return function(ctx)
	local colours = ctx.colours

	local function corner(parent, radius)
		local round = Instance.new("UICorner")
		round.CornerRadius = UDim.new(0, radius)
		round.Parent = parent
	end

	local function text(name, size, position, parent)
		local label = Instance.new("TextLabel")
		label.Name = name
		label.Size = size
		label.Position = position
		label.BackgroundTransparency = 1
		label.TextColor3 = colours.BROWN
		label.Font = ctx.font
		label.TextScaled = true
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.ZIndex = 6
		label.Parent = parent
		return label
	end

	local card = Instance.new("Frame")
	card.Name = "QuestCard"
	card.Size = CARD_SIZE
	card.Position = CARD_POSITION
	card.AnchorPoint = Vector2.new(0.5, 0)
	card.BackgroundColor3 = colours.CREAM
	card.BorderSizePixel = 0
	card.Visible = false
	card.ZIndex = 5
	corner(card, 12)
	local stroke = Instance.new("UIStroke")
	stroke.Color = colours.PINK
	stroke.Thickness = 3
	stroke.Parent = card
	local scale = Instance.new("UIScale")
	scale.Parent = card
	local limit = Instance.new("UISizeConstraint")
	limit.MaxSize = Vector2.new(380, 74)
	limit.Parent = card

	local heading = text("Heading", UDim2.new(1, -110, 0, 18), UDim2.fromOffset(10, 5), card)
	heading.TextColor3 = colours.PINK
	local task_ = text("Task", UDim2.new(1, -110, 0, 24), UDim2.fromOffset(10, 23), card)
	local reward = text("Reward", UDim2.new(1, -110, 0, 14), UDim2.fromOffset(10, 52), card)

	local bar = Instance.new("Frame")
	bar.Name = "Bar"
	bar.Size = UDim2.fromOffset(90, 14)
	bar.Position = UDim2.new(1, -10, 0, 10)
	bar.AnchorPoint = Vector2.new(1, 0)
	bar.BackgroundColor3 = colours.WHITE
	bar.BorderSizePixel = 0
	bar.ZIndex = 6
	bar.Parent = card
	corner(bar, 7)
	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Size = UDim2.fromScale(0, 1)
	fill.BackgroundColor3 = colours.GREEN
	fill.BorderSizePixel = 0
	fill.ZIndex = 7
	fill.Parent = bar
	corner(fill, 7)
	local count = text("Count", UDim2.fromOffset(90, 14), UDim2.new(1, -10, 0, 26), card)
	count.AnchorPoint = Vector2.new(1, 0)
	count.TextXAlignment = Enum.TextXAlignment.Center

	local showMe = Instance.new("TextButton")
	showMe.Name = "ShowMe"
	showMe.Size = UDim2.fromOffset(90, 26)
	showMe.Position = UDim2.new(1, -10, 1, -6)
	showMe.AnchorPoint = Vector2.new(1, 1)
	showMe.BackgroundColor3 = colours.GOLD
	showMe.TextColor3 = colours.WHITE
	showMe.Font = ctx.font
	showMe.TextScaled = true
	showMe.Text = "Show me"
	showMe.ZIndex = 7
	showMe.Visible = false
	showMe.Parent = card
	corner(showMe, 8)

	card.Parent = ctx.gui

	local shownIndex = nil
	local openName = nil
	local active = false

	showMe.Activated:Connect(function()
		if openName then
			ctx.openPanel(openName)
		end
	end)

	local function pop()
		scale.Scale = 1.15
		TweenService:Create(scale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	end

	local function update(state)
		local info = state and state.Quest
		if not info then
			return
		end
		local quests = Config.StarterQuests
		local quest = quests[info.Index]
		-- The last quest just finished while playing, not on joining with them all done.
		if not quest and shownIndex and shownIndex <= #quests then
			ctx.queuePopup(
				"You're a real baker!",
				"You finished every starter quest. Keep growing your bakery: new recipes come with each Bakery Level, and the Shop has bigger upgrades.",
				"Yay!"
			)
		end
		active = quest ~= nil
		if not quest then
			shownIndex = info.Index
			card.Visible = false
			return
		end
		local isNew = shownIndex ~= nil and shownIndex ~= info.Index
		shownIndex = info.Index
		openName = quest.Open
		heading.Text = ("Quest %d of %d"):format(info.Index, #quests)
		task_.Text = quest.Text
		reward.Text = "Reward: " .. Config.QuestRewardText(quest)
		local progress = math.clamp(info.Count / quest.Target, 0, 1)
		count.Text = ("%d/%d"):format(info.Count, quest.Target)
		-- A Level quest fills with XP toward the next level instead.
		if quest.Kind == "Level" and state.XpNeeded then
			progress = math.clamp((state.BakeryXp or 0) / state.XpNeeded, 0, 1)
			count.Text = ("%d/%d XP"):format(state.BakeryXp or 0, state.XpNeeded)
		end
		TweenService:Create(fill, TweenInfo.new(0.25), { Size = UDim2.fromScale(progress, 1) }):Play()
		showMe.Visible = quest.Open ~= nil
		if isNew then
			pop()
		end
	end

	ctx.stateEvent.OnClientEvent:Connect(update)
	update(ctx.currentState())

	-- Out of the way while a menu is open or the player is decorating.
	task.spawn(function()
		while card.Parent do
			card.Visible = active and not ctx.hidden()
			task.wait(0.2)
		end
	end)
end
