-- Every tunable game value lives here.
local Config = {}

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

-- Ingredients. A recipe's Ingredients are used once per batch, whatever the batch size.
-- BundlePrice is the grocery price for Config.GroceryBundle of them. Parts draw a small
-- model for shelves, crates and menus.
Config.Ingredients = {
	{
		Id = "Flour",
		Name = "Flour",
		Color = rgb(245, 235, 215),
		BundlePrice = 1,
		Parts = {
			{ Kind = "Box", Size = Vector3.new(1.4, 1.8, 1), Y = 0.9, Color = rgb(245, 235, 215), Material = Enum.Material.Fabric },
			{ Kind = "Box", Size = Vector3.new(1.42, 0.5, 1.02), Y = 1.1, Color = rgb(110, 175, 215) },
		},
	},
	{
		Id = "Sugar",
		Name = "Sugar",
		Color = rgb(255, 255, 255),
		BundlePrice = 1,
		Parts = {
			{ Kind = "Box", Size = Vector3.new(1.3, 1.6, 0.9), Y = 0.8, Color = rgb(255, 255, 255), Material = Enum.Material.Fabric },
			{ Kind = "Box", Size = Vector3.new(1.32, 0.45, 0.92), Y = 1, Color = rgb(240, 150, 175) },
		},
	},
	{
		Id = "Eggs",
		Name = "Eggs",
		Color = rgb(250, 235, 205),
		BundlePrice = 1,
		Parts = {
			{ Kind = "Box", Size = Vector3.new(1.6, 0.5, 1), Y = 0.25, Color = rgb(200, 185, 165) },
			{ Kind = "Ball", Diameter = 0.45, X = -0.4, Y = 0.6, Z = -0.2, Color = rgb(250, 235, 205) },
			{ Kind = "Ball", Diameter = 0.45, X = 0.1, Y = 0.6, Z = 0.2, Color = rgb(250, 235, 205) },
			{ Kind = "Ball", Diameter = 0.45, X = 0.5, Y = 0.6, Z = -0.15, Color = rgb(250, 235, 205) },
		},
	},
	{
		Id = "Butter",
		Name = "Butter",
		Color = rgb(255, 220, 110),
		BundlePrice = 1,
		Parts = {
			{ Kind = "Box", Size = Vector3.new(1.4, 0.15, 0.9), Y = 0.08, Color = rgb(230, 230, 235) },
			{ Kind = "Box", Size = Vector3.new(1.1, 0.55, 0.6), Y = 0.42, Color = rgb(255, 220, 110) },
		},
	},
	{
		Id = "Milk",
		Name = "Milk",
		Color = rgb(235, 245, 255),
		BundlePrice = 1,
		Parts = {
			{ Kind = "Box", Size = Vector3.new(0.9, 1.6, 0.9), Y = 0.8, Color = rgb(240, 248, 255) },
			{ Kind = "Box", Size = Vector3.new(0.92, 0.5, 0.92), Y = 0.9, Color = rgb(110, 175, 215) },
			{ Kind = "Box", Size = Vector3.new(0.5, 0.35, 0.5), Y = 1.75, Color = rgb(240, 248, 255) },
		},
	},
	{
		Id = "Berries",
		Name = "Berries",
		Color = rgb(200, 40, 80),
		BundlePrice = 2,
		Parts = {
			{ Kind = "Disc", Height = 0.5, Diameter = 1.5, Y = 0.25, Color = rgb(190, 140, 90), Material = Enum.Material.WoodPlanks },
			{ Kind = "Ball", Diameter = 0.45, X = -0.3, Y = 0.6, Color = rgb(200, 40, 80) },
			{ Kind = "Ball", Diameter = 0.45, X = 0.3, Y = 0.6, Z = 0.1, Color = rgb(120, 60, 160) },
			{ Kind = "Ball", Diameter = 0.45, Y = 0.65, Z = -0.3, Color = rgb(200, 40, 80) },
		},
	},
}

function Config.GetIngredient(id)
	for _, ingredient in Config.Ingredients do
		if ingredient.Id == id then
			return ingredient
		end
	end
	return nil
end

-- Ingredients for a recipe as text, in Config.Ingredients order, like "Flour 1, Sugar 1".
function Config.DescribeIngredients(needs)
	local parts = {}
	for _, ingredient in Config.Ingredients do
		local count = needs[ingredient.Id]
		if count then
			table.insert(parts, ("%s %d"):format(ingredient.Name, count))
		end
	end
	return table.concat(parts, ", ")
end

Config.StartingPantry = 15
Config.GroceryBundle = 5

-- Coins for any amount of an ingredient, at its bundle's price per item, rounded up.
-- "1 coin", "25 coins" or "1,500 coins". Many prices are 1 now, so this keeps them reading right.
function Config.CoinText(amount)
	local text = tostring(math.floor(amount)):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
	return text .. (amount == 1 and " coin" or " coins")
end

function Config.GroceryPrice(ingredient, amount)
	return math.ceil(ingredient.BundlePrice * amount / Config.GroceryBundle)
end

-- A free crate of Size ingredients arrives outside the door every Interval seconds.
Config.Crate = { Interval = 90, Size = 12 }

-- Recipes unlock in this order. BakeScale multiplies the oven's bake time.
-- For the Treat Designer (see Config.TreatDesign), a part's Role says what a design can
-- change: Dough, Frosting and Filling parts take that colour, and Cherry, Candle and Flame
-- parts are replaced by the design's own cherries and candles. Parts with no Role never
-- change. Top is where toppings and the drawing sit, in the treat's own studs: Y is the
-- surface height and Width/Depth its size. A Dome top curves like a ball centred at
-- Dome.Y, Dome.Height above it. Hole leaves the middle clear (the donut's), Busy keeps
-- toppings off the middle, Icing lets a treat with no frosting get a layer of it, and
-- NoArt means it's too curvy or narrow to draw on.
Config.Recipes = {
	{
		Name = "Cookie",
		Price = 1,
		BakeScale = 1,
		UnlockCost = 0,
		Ingredients = { Flour = 1, Sugar = 1, Butter = 1 },
		Parts = {
			{ Kind = "Disc", Height = 0.4, Diameter = 2, Y = 0, Color = rgb(190, 130, 75), Role = "Dough" },
			{ Kind = "Ball", Diameter = 0.35, X = 0.4, Y = 0.2, Color = rgb(70, 40, 30) },
			{ Kind = "Ball", Diameter = 0.35, X = -0.4, Y = 0.2, Z = 0.3, Color = rgb(70, 40, 30) },
		},
		Top = { Y = 0.2, Width = 2, Icing = true },
	},
	{
		Name = "Cupcake",
		Price = 2,
		BakeScale = 1.5,
		UnlockCost = 25,
		Ingredients = { Flour = 1, Sugar = 1, Eggs = 1, Milk = 1 },
		Parts = {
			{ Kind = "Disc", Height = 0.8, Diameter = 1.5, Y = 0, Color = rgb(190, 130, 75), Role = "Dough" },
			{ Kind = "Ball", Diameter = 1.6, Y = 0.7, Color = rgb(255, 180, 205), Role = "Frosting" },
			{ Kind = "Ball", Diameter = 0.45, Y = 1.5, Color = rgb(215, 50, 70), Role = "Cherry" },
		},
		Top = { Y = 1.5, Width = 1.6, Dome = { Y = 0.7, Height = 0.8 }, ArtWidth = 0.9 },
	},
	{
		Name = "Donut",
		Price = 4,
		BakeScale = 2,
		UnlockCost = 100,
		Ingredients = { Flour = 2, Sugar = 1, Eggs = 1, Milk = 1 },
		Parts = {
			{ Kind = "Disc", Height = 0.6, Diameter = 2, Y = 0, Color = rgb(215, 160, 95), Role = "Dough" },
			{ Kind = "Disc", Height = 0.15, Diameter = 1.9, Y = 0.35, Color = rgb(255, 150, 190), Role = "Frosting" },
			{ Kind = "Disc", Height = 0.2, Diameter = 0.6, Y = 0.38, Color = rgb(90, 60, 70) },
		},
		Top = { Y = 0.425, Width = 1.9, Hole = 0.6 },
	},
	{
		Name = "Pie",
		Price = 6,
		BakeScale = 2.6,
		UnlockCost = 400,
		Ingredients = { Flour = 2, Butter = 1, Berries = 2 },
		Parts = {
			{ Kind = "Disc", Height = 0.6, Diameter = 2.4, Y = 0, Color = rgb(225, 175, 110), Role = "Dough" },
			{ Kind = "Disc", Height = 0.15, Diameter = 1.9, Y = 0.33, Color = rgb(170, 40, 70), Role = "Filling" },
		},
		Top = { Y = 0.405, Width = 1.9 },
	},
	{
		Name = "Birthday Cake",
		Price = 9,
		BakeScale = 3.2,
		UnlockCost = 1500,
		Ingredients = { Flour = 2, Sugar = 2, Eggs = 2, Butter = 1, Milk = 1 },
		Parts = {
			{ Kind = "Disc", Height = 0.9, Diameter = 2.4, Y = 0, Color = rgb(255, 180, 205), Role = "Dough" },
			{ Kind = "Disc", Height = 0.25, Diameter = 2.5, Y = 0.55, Color = rgb(255, 245, 230), Role = "Frosting" },
			{ Kind = "Disc", Height = 0.6, Diameter = 0.2, Y = 0.95, Color = rgb(130, 200, 215), Role = "Candle" },
			{ Kind = "Ball", Diameter = 0.25, Y = 1.35, Color = rgb(255, 190, 60), Role = "Flame" },
		},
		Top = { Y = 0.675, Width = 2.5 },
	},
	-- The rest are learned at a Bakery Level instead of bought (see Config.BakeryLevel).
	{
		Name = "Croissant",
		Price = 13,
		BakeScale = 4,
		UnlockLevel = 6,
		Ingredients = { Flour = 2, Butter = 2, Milk = 1 },
		Parts = {
			{ Kind = "Ball", Size = Vector3.new(1, 0.75, 0.9), Y = 0.15, Color = rgb(220, 160, 80), Role = "Dough" },
			{ Kind = "Ball", Size = Vector3.new(0.8, 0.6, 0.7), X = 0.7, Y = 0.12, Z = 0.25, Color = rgb(210, 145, 70), Role = "Dough" },
			{ Kind = "Ball", Size = Vector3.new(0.8, 0.6, 0.7), X = -0.7, Y = 0.12, Z = 0.25, Color = rgb(210, 145, 70), Role = "Dough" },
			{ Kind = "Ball", Diameter = 0.45, X = 1.1, Y = 0.08, Z = 0.55, Color = rgb(200, 135, 65), Role = "Dough" },
			{ Kind = "Ball", Diameter = 0.45, X = -1.1, Y = 0.08, Z = 0.55, Color = rgb(200, 135, 65), Role = "Dough" },
		},
		Top = { Y = 0.525, Width = 1, Depth = 0.9, Dome = { Y = 0.15, Height = 0.375 }, NoArt = true },
	},
	{
		Name = "Cinnamon Roll",
		Price = 18,
		BakeScale = 4.8,
		UnlockLevel = 7,
		Ingredients = { Flour = 2, Sugar = 2, Butter = 1 },
		Parts = {
			{ Kind = "Disc", Height = 0.7, Diameter = 1.8, Y = 0, Color = rgb(200, 140, 85), Role = "Dough" },
			{ Kind = "Disc", Height = 0.12, Diameter = 1.5, Y = 0.36, Color = rgb(140, 85, 50), Role = "Filling" },
			{ Kind = "Disc", Height = 0.1, Diameter = 0.9, Y = 0.42, Color = rgb(255, 248, 235), Role = "Frosting" },
		},
		Top = { Y = 0.47, Width = 1.5 },
	},
	{
		Name = "Macaron",
		Price = 25,
		BakeScale = 5.6,
		UnlockLevel = 8,
		Ingredients = { Sugar = 2, Eggs = 2, Berries = 1 },
		Parts = {
			{ Kind = "Disc", Height = 0.35, Diameter = 1.4, Y = 0, Color = rgb(200, 170, 235), Role = "Dough" },
			{ Kind = "Disc", Height = 0.25, Diameter = 1.25, Y = 0.3, Color = rgb(255, 240, 225), Role = "Filling" },
			{ Kind = "Disc", Height = 0.35, Diameter = 1.4, Y = 0.6, Color = rgb(200, 170, 235), Role = "Dough" },
		},
		Top = { Y = 0.775, Width = 1.4, Icing = true },
	},
	{
		Name = "Éclair",
		Price = 35,
		BakeScale = 6.5,
		UnlockLevel = 10,
		Ingredients = { Flour = 2, Eggs = 2, Milk = 1, Sugar = 1 },
		Parts = {
			{ Kind = "Ball", Size = Vector3.new(2.2, 0.6, 0.7), Y = 0, Color = rgb(215, 160, 90), Role = "Dough" },
			{ Kind = "Ball", Size = Vector3.new(2, 0.25, 0.6), Y = 0.25, Color = rgb(85, 50, 40), Role = "Frosting" },
		},
		Top = { Y = 0.375, Width = 2, Depth = 0.6, Dome = { Y = 0.25, Height = 0.125 }, NoArt = true },
	},
	{
		Name = "Cheesecake",
		Price = 50,
		BakeScale = 7.5,
		UnlockLevel = 12,
		Ingredients = { Milk = 2, Eggs = 2, Sugar = 1, Butter = 2 },
		Parts = {
			{ Kind = "Disc", Height = 0.25, Diameter = 2.2, Y = 0, Color = rgb(200, 150, 90), Role = "Dough" },
			{ Kind = "Disc", Height = 0.6, Diameter = 2.1, Y = 0.42, Color = rgb(255, 240, 200), Role = "Filling" },
			{ Kind = "Disc", Height = 0.12, Diameter = 2.1, Y = 0.78, Color = rgb(180, 40, 70), Role = "Frosting" },
		},
		Top = { Y = 0.84, Width = 2.1 },
	},
	{
		Name = "Strawberry Shortcake",
		Price = 70,
		BakeScale = 8.7,
		UnlockLevel = 13,
		Ingredients = { Flour = 2, Eggs = 2, Berries = 2, Milk = 1, Sugar = 1 },
		Parts = {
			{ Kind = "Disc", Height = 0.45, Diameter = 2, Y = 0, Color = rgb(245, 215, 150), Role = "Dough" },
			{ Kind = "Disc", Height = 0.2, Diameter = 2, Y = 0.325, Color = rgb(255, 250, 245), Role = "Filling" },
			{ Kind = "Disc", Height = 0.4, Diameter = 2, Y = 0.625, Color = rgb(245, 215, 150), Role = "Dough" },
			{ Kind = "Disc", Height = 0.15, Diameter = 2, Y = 0.9, Color = rgb(255, 250, 245), Role = "Frosting" },
			{ Kind = "Ball", Diameter = 0.4, X = 0.5, Y = 1.1, Z = 0.5, Color = rgb(220, 40, 60), Role = "Cherry" },
			{ Kind = "Ball", Diameter = 0.4, X = -0.5, Y = 1.1, Z = 0.5, Color = rgb(220, 40, 60), Role = "Cherry" },
			{ Kind = "Ball", Diameter = 0.4, X = 0.5, Y = 1.1, Z = -0.5, Color = rgb(220, 40, 60), Role = "Cherry" },
			{ Kind = "Ball", Diameter = 0.4, X = -0.5, Y = 1.1, Z = -0.5, Color = rgb(220, 40, 60), Role = "Cherry" },
		},
		Top = { Y = 0.975, Width = 2 },
	},
	{
		Name = "Wedding Cake",
		Price = 100,
		BakeScale = 10,
		UnlockLevel = 15,
		Ingredients = { Flour = 3, Sugar = 3, Eggs = 3, Butter = 2, Milk = 2, Berries = 1 },
		Parts = {
			{ Kind = "Disc", Height = 0.7, Diameter = 2.6, Y = 0, Color = rgb(255, 252, 245), Role = "Dough" },
			{ Kind = "Disc", Height = 0.6, Diameter = 1.9, Y = 0.65, Color = rgb(255, 252, 245), Role = "Dough" },
			{ Kind = "Disc", Height = 0.5, Diameter = 1.2, Y = 1.2, Color = rgb(255, 252, 245), Role = "Dough" },
			{ Kind = "Disc", Height = 0.1, Diameter = 2.62, Y = -0.2, Color = rgb(255, 180, 205), Role = "Frosting" },
			{ Kind = "Disc", Height = 0.1, Diameter = 1.92, Y = 0.45, Color = rgb(255, 180, 205), Role = "Frosting" },
			{ Kind = "Ball", Diameter = 0.3, Y = 1.55, Color = rgb(255, 180, 205) },
		},
		Top = { Y = 1.45, Width = 1.2, Busy = true },
	},
}

-- The Treat Designer: the Customize button beside a known recipe in the Cookbook. A design
-- recolours the treat's Dough, Frosting and Filling, adds sprinkles, cherries, whipped
-- cream and candles, and can have a drawing in frosting on a Grid x Grid canvas. It's
-- free, and each restaurant keeps its own designs. SaveSeconds is the wait between saves.
Config.TreatDesign = {
	Grid = 25,
	Sprinkles = 8,
	MaxCherries = 4,
	MaxCream = 6,
	MaxCandles = 5,
	SaveSeconds = 1,
	CherryColor = rgb(215, 45, 65),
	CreamColor = rgb(255, 252, 245),
	FlameColor = rgb(255, 190, 60),
	DefaultCandle = "Sky",
}
-- Colours for designs, in order. A drawing saves each cell as one letter: "a" is the
-- first colour here, so only ever add colours at the end.
Config.TreatColors = {
	{ Id = "Snow", Name = "Snow", Color = rgb(255, 252, 245) },
	{ Id = "Vanilla", Name = "Vanilla", Color = rgb(255, 240, 200) },
	{ Id = "Golden", Name = "Golden", Color = rgb(225, 175, 110) },
	{ Id = "Caramel", Name = "Caramel", Color = rgb(200, 140, 85) },
	{ Id = "Chocolate", Name = "Chocolate", Color = rgb(120, 75, 50) },
	{ Id = "Cocoa", Name = "Dark Cocoa", Color = rgb(70, 40, 30) },
	{ Id = "Strawberry", Name = "Strawberry", Color = rgb(255, 180, 205) },
	{ Id = "Bubblegum", Name = "Bubblegum", Color = rgb(255, 130, 180) },
	{ Id = "Cherry", Name = "Cherry", Color = rgb(215, 45, 65) },
	{ Id = "Orange", Name = "Orange", Color = rgb(255, 160, 70) },
	{ Id = "Lemon", Name = "Lemon", Color = rgb(255, 230, 110) },
	{ Id = "Mint", Name = "Mint", Color = rgb(160, 225, 195) },
	{ Id = "Pistachio", Name = "Pistachio", Color = rgb(150, 190, 110) },
	{ Id = "Sky", Name = "Sky", Color = rgb(130, 200, 215) },
	{ Id = "Blueberry", Name = "Blueberry", Color = rgb(85, 110, 200) },
	{ Id = "Lavender", Name = "Lavender", Color = rgb(200, 170, 235) },
	{ Id = "Grape", Name = "Grape", Color = rgb(130, 70, 160) },
	{ Id = "Licorice", Name = "Licorice", Color = rgb(40, 35, 40) },
}

function Config.GetTreatColor(id)
	for index, color in Config.TreatColors do
		if color.Id == id then
			return color, index
		end
	end
	return nil
end

-- Every sale earns Bakery XP equal to the treat's base Price, so 2x Coins, boosts and
-- Better Ingredients don't speed levelling up. Xp[n] is the XP to go from level n to n+1,
-- and the top level is one past the end of the list. Recipes with an UnlockLevel are
-- learned on reaching it, once the recipes before them are known. Starting levels for saves
-- from before levels existed: a save that had N recipes starts at level N.
Config.BakeryLevel = {
	Xp = { 50, 120, 220, 400, 700, 1200, 2000, 3200, 4800, 6800, 9000, 12000, 16000, 20000 },
}
Config.BakeryLevel.Max = #Config.BakeryLevel.Xp + 1

-- How fast players move. The Walk/Run switch beside the hotbar picks one.
Config.WalkSpeed = 16
Config.RunSpeed = 28

-- Level 1 of each upgrade is free. Cost is the price of reaching that level, and a level
-- with NeedLevel also needs the bakery to be at that Bakery Level.
Config.Upgrades = {
	{
		Id = "Oven",
		Name = "Faster Oven",
		Levels = {
			{ BakeTime = 5 },
			{ BakeTime = 3.5, Cost = 5 },
			{ BakeTime = 2.5, Cost = 30 },
			{ BakeTime = 1.5, Cost = 160 },
			{ BakeTime = 1.2, Cost = 2000, NeedLevel = 6 },
			{ BakeTime = 1, Cost = 5000, NeedLevel = 9 },
			{ BakeTime = 0.8, Cost = 12000, NeedLevel = 12 },
			{ BakeTime = 0.6, Cost = 30000, NeedLevel = 14 },
		},
		Describe = function(level)
			return ("Cookies bake in %s seconds"):format(level.BakeTime)
		end,
	},
	{
		Id = "Batch",
		Name = "Bigger Batches",
		Levels = {
			{ BatchSize = 2 },
			{ BatchSize = 3, Cost = 10 },
			{ BatchSize = 4, Cost = 80 },
			{ BatchSize = 6, Cost = 400 },
			{ BatchSize = 8, Cost = 2500, NeedLevel = 6 },
			{ BatchSize = 10, Cost = 6000, NeedLevel = 9 },
			{ BatchSize = 12, Cost = 15000, NeedLevel = 12 },
			{ BatchSize = 15, Cost = 36000, NeedLevel = 14 },
		},
		Describe = function(level)
			return ("Bake %d treats at a time"):format(level.BatchSize)
		end,
	},
	{
		Id = "Tray",
		Name = "Bigger Tray",
		Levels = {
			{ Capacity = 8 },
			{ Capacity = 12, Cost = 8 },
			{ Capacity = 16, Cost = 50 },
			{ Capacity = 24, Cost = 240 },
			{ Capacity = 32, Cost = 1500, NeedLevel = 6 },
			{ Capacity = 40, Cost = 4000, NeedLevel = 9 },
			{ Capacity = 50, Cost = 10000, NeedLevel = 12 },
			{ Capacity = 60, Cost = 25000, NeedLevel = 14 },
		},
		Describe = function(level)
			return ("Carry %d treats"):format(level.Capacity)
		end,
	},
	{
		Id = "Pantry",
		Name = "Bigger Pantry",
		Levels = {
			{ Capacity = 30 },
			{ Capacity = 50, Cost = 30 },
			{ Capacity = 80, Cost = 160 },
			{ Capacity = 120, Cost = 600 },
			{ Capacity = 160, Cost = 1200, NeedLevel = 6 },
			{ Capacity = 200, Cost = 3000, NeedLevel = 9 },
			{ Capacity = 250, Cost = 7500, NeedLevel = 12 },
			{ Capacity = 300, Cost = 18000, NeedLevel = 14 },
		},
		Describe = function(level)
			return ("Store %d of each ingredient"):format(level.Capacity)
		end,
	},
	{
		Id = "Ingredients",
		Name = "Better Ingredients",
		Levels = {
			{ PriceBonus = 0 },
			{ PriceBonus = 0.25, Cost = 40 },
			{ PriceBonus = 0.5, Cost = 300 },
			{ PriceBonus = 1, Cost = 1200 },
			{ PriceBonus = 1.25, Cost = 3000, NeedLevel = 6 },
			{ PriceBonus = 1.5, Cost = 7500, NeedLevel = 9 },
			{ PriceBonus = 2, Cost = 18000, NeedLevel = 12 },
			{ PriceBonus = 2.5, Cost = 48000, NeedLevel = 14 },
		},
		Describe = function(level)
			return ("Everything sells for %d%% more"):format(level.PriceBonus * 100)
		end,
	},
}

function Config.GetUpgrade(id)
	for _, upgrade in Config.Upgrades do
		if upgrade.Id == id then
			return upgrade
		end
	end
	return nil
end

-- Employees. A bakery can hire up to Max, and HireCost is the price of each hire in turn.
-- Each employee does one job, and no two share a job, so with three jobs the player always
-- covers one. Employees walk to their work at WalkSpeed (customers walk at CustomerSpeed
-- and players at WalkSpeed above). Training one costs TrainCost and makes them walk at
-- TrainedWalkSpeed and, as Cashier, check a customer out in TrainedCheckoutTime seconds
-- instead of CheckoutTime. Players check customers out at once.
Config.Employees = {
	Max = 2,
	HireCost = { 200, 600 },
	TrainCost = 1000,
	WalkSpeed = 10,
	TrainedWalkSpeed = 18,
	CheckoutTime = 2.5,
	TrainedCheckoutTime = 1.5,
	-- The longest name a player can give an employee, in characters.
	NameLength = 20,
	-- New hires take the first job nobody has, in this order.
	Jobs = { "Cashier", "Baker", "Stocker" },
	JobInfo = {
		Cashier = "Checks customers out at the register",
		Baker = "Fetches ingredients and bakes treats you have them for",
		Stocker = "Carries finished batches to your display cases",
	},
	-- New hires get one of these names until the player picks another.
	Names = { "Maple", "Biscuit", "Poppy", "Clover", "Mochi", "Hazel", "Sunny", "Pip", "Honey", "Ginger", "Cocoa", "Peaches" },
}

-- What employees can wear, all free and made by Roblox. A saved look has one Id from each
-- category: an index for Skin, and a catalog asset id for the rest, where 0 means none.
Config.Wardrobe = {
	{
		Id = "Skin",
		Name = "Skin",
		Items = {
			{ Id = 1, Color = rgb(255, 224, 196) },
			{ Id = 2, Color = rgb(245, 205, 165) },
			{ Id = 3, Color = rgb(234, 184, 146) },
			{ Id = 4, Color = rgb(225, 175, 130) },
			{ Id = 5, Color = rgb(204, 142, 105) },
			{ Id = 6, Color = rgb(190, 135, 95) },
			{ Id = 7, Color = rgb(160, 110, 75) },
			{ Id = 8, Color = rgb(150, 100, 70) },
			{ Id = 9, Color = rgb(124, 84, 60) },
			{ Id = 10, Color = rgb(105, 70, 50) },
		},
	},
	{
		Id = "Hair",
		Name = "Hair",
		Items = {
			{ Id = 63690008, Name = "Pal Hair" },
			{ Id = 376524487, Name = "Blonde Spiked Hair" },
			{ Id = 376526888, Name = "Straight Blonde Hair" },
			{ Id = 376548738, Name = "Brown Charmer Hair" },
			{ Id = 451221329, Name = "True Blue Hair" },
			{ Id = 1103003368, Name = "Orange Beanie with Black Hair" },
			{ Id = 2956239660, Name = "Belle Of Belfast Long Red Hair" },
			{ Id = 6993758617, Name = "Short and Sleek - Brown" },
			{ Id = 9243987340, Name = "Short and Sleek - Blonde" },
			{ Id = 9243992729, Name = "Short and Sleek - Black" },
			{ Id = 9243976603, Name = "Short Fringe - Brown" },
			{ Id = 7193397693, Name = "Short Fringe - Blonde" },
			{ Id = 7193401217, Name = "Short Fringe - Black" },
			{ Id = 9243983205, Name = "Short Fringe - Red" },
			{ Id = 9244137452, Name = "Short Curls - Cool Brown" },
			{ Id = 9244134513, Name = "Short Curls - Blonde" },
			{ Id = 7193452166, Name = "Short Curls - Black" },
			{ Id = 9244145658, Name = "Short Curls - Red" },
			{ Id = 9244150641, Name = "Braided Hair - Cool Brown" },
			{ Id = 9244148336, Name = "Braided Hair - Blonde" },
			{ Id = 7193454569, Name = "Braided Hair - Black" },
			{ Id = 7193455510, Name = "Braided Hair - Red" },
			{ Id = 9244060144, Name = "Top Knot - Brown" },
			{ Id = 9244057408, Name = "Top Knot - Blonde" },
			{ Id = 9174354743, Name = "Top Knot - Black" },
		},
	},
	{
		Id = "Shirt",
		Name = "Shirts",
		Items = {
			{ Id = 382537702, Name = "Teal Shirt" },
			{ Id = 398635081, Name = "Blue Plaid Shirt" },
			{ Id = 382537085, Name = "I <3 Pizza Shirt" },
			{ Id = 4047884939, Name = "My Favorite Pizza Shirt" },
			{ Id = 4047886060, Name = "Purple and Teal Top" },
			{ Id = 398634295, Name = "Pastel Starburst Top with Gray Jacket" },
			{ Id = 398633584, Name = "Denim Jacket with White Hoodie" },
			{ Id = 144076436, Name = "Grey Striped Shirt with Denim Jacket" },
			{ Id = 382538295, Name = "Guitar Tee with Black Jacket" },
			{ Id = 144076358, Name = "Blue and Black Motorcycle Shirt" },
			{ Id = 3670737444, Name = "Roblox Shirt - Simple Pattern" },
		},
	},
	{
		Id = "Pants",
		Name = "Pants",
		Items = {
			{ Id = 382537569, Name = "Black Jeans" },
			{ Id = 382538503, Name = "Black Jeans with Sneakers" },
			{ Id = 398633812, Name = "Black Jeans with White Shoes" },
			{ Id = 144076760, Name = "Dark Green Jeans" },
			{ Id = 398634487, Name = "Beautiful You Jeans" },
			{ Id = 398635338, Name = "Ripped Skater Pants" },
			{ Id = 382537806, Name = "Jean Shorts" },
			{ Id = 382537950, Name = "Jean Shorts with White Shoes" },
		},
	},
	{
		Id = "Hat",
		Name = "Hats",
		Items = {
			{ Id = 0, Name = "No Hat" },
			{ Id = 48474313, Name = "Red Roblox Cap" },
			{ Id = 607702162, Name = "Roblox Baseball Cap" },
		},
	},
}

-- The wardrobe item with this Id in a category, or nil.
function Config.WardrobeItem(categoryId, id)
	for _, category in Config.Wardrobe do
		if category.Id == categoryId then
			for _, item in category.Items do
				if item.Id == id then
					return item
				end
			end
		end
	end
	return nil
end

-- Placeable items. Costs are in Coins or Stars. Part positions are relative to the
-- item's origin on the floor, and the front is -Z. Display cases hold treats at their Slots.
-- An item with OnlyFor = { userId, ... } is a free gift for those accounts, and
-- nobody else can see or get it. An item with Pass = "<pass Id>" comes with that
-- game pass, and everyone can see it in the Decorate menu. If it has ExtraCoins, the
-- pass's owners can buy more for that many coins each, but only one copy adds Charm.
-- An item with Wall = true hangs on a wall and shows in the Decorate menu's Wall tab.
-- Its origin is on the wall at the item's bottom, and its parts stick out toward -Z.
-- Parts with Paint = true take the colour the owner picks. Any item with such parts can be
-- painted: its colour is chosen when it's bought, and changed later in the Paint tab.
local CASE_PINK = rgb(240, 150, 175)
local GLASS = rgb(210, 235, 245)

-- Display cases hold one row of three treats on each shelf, so every treat shows through
-- the glass. Shelves are SHELF_GAP studs apart, above a cabinet base studs tall, and the
-- tallest treat at case size is about 1.1 studs. The cabinet is the first part, because a
-- case's first part holds its Stock prompt.
local SHELF_GAP = 1.5

local function displayCase(item, shelves, base)
	local glassTop = base + shelves * SHELF_GAP - 0.2
	item.Slots = {}
	item.Parts = {
		{ Kind = "Box", Size = Vector3.new(4.6, base, 2.8), Y = base / 2, Color = CASE_PINK, Paint = true },
	}
	for shelf = 1, shelves do
		local surface = base + (shelf - 1) * SHELF_GAP
		if shelf > 1 then
			table.insert(item.Parts, {
				Kind = "Box",
				Size = Vector3.new(4.6, 0.2, 2.8),
				Y = surface - 0.1,
				Color = CASE_PINK,
				Paint = true,
				Transparency = 0.5,
			})
		end
		-- Treats sink up to a quarter stud below their slot, so slots sit that far above the shelf.
		for _, x in { -1.4, 0, 1.4 } do
			table.insert(item.Slots, Vector3.new(x, surface + 0.25, 0))
		end
	end
	table.insert(item.Parts, {
		Kind = "Box",
		Size = Vector3.new(4.6, glassTop - base, 2.8),
		Y = (base + glassTop) / 2,
		Color = GLASS,
		Material = Enum.Material.Glass,
		Transparency = 0.75,
	})
	table.insert(item.Parts, {
		Kind = "Box",
		Size = Vector3.new(4.8, 0.25, 3),
		Y = glassTop + 0.1,
		Color = CASE_PINK,
		Paint = true,
		Transparency = 0.5,
	})
	return item
end

-- Stash Shelves are open wooden racks with four plank shelves of three treats, like the
-- Tall Display Case, with a crate or two on top. The kick board at the bottom is the first
-- part, because a shelf's first part holds its Stock prompt.
local RACK_WOOD = rgb(196, 150, 105)
local RACK_DARK = rgb(140, 98, 66)

local function stashShelf(item)
	item.Slots = {}
	item.Parts = {
		{ Kind = "Box", Size = Vector3.new(4.8, 0.6, 2.4), Y = 0.3, Color = RACK_DARK },
		{ Kind = "Box", Size = Vector3.new(4.8, 6.6, 0.1), Y = 3.3, Z = 1.15, Color = rgb(235, 214, 182) },
	}
	for _, x in { -2.35, 2.35 } do
		for _, z in { -1.1, 1.1 } do
			table.insert(item.Parts, { Kind = "Box", Size = Vector3.new(0.25, 6.8, 0.25), X = x, Y = 3.4, Z = z, Color = RACK_DARK })
		end
	end
	for shelf = 1, 4 do
		local surface = 0.6 + (shelf - 1) * SHELF_GAP
		if shelf > 1 then
			table.insert(item.Parts, { Kind = "Box", Size = Vector3.new(4.7, 0.15, 2.3), Y = surface - 0.075, Color = RACK_WOOD })
		end
		for _, x in { -1.4, 0, 1.4 } do
			table.insert(item.Slots, Vector3.new(x, surface + 0.25, -0.1))
		end
	end
	table.insert(item.Parts, { Kind = "Box", Size = Vector3.new(5, 0.2, 2.6), Y = 6.7, Color = RACK_WOOD })
	table.insert(item.Parts, { Kind = "Box", Size = Vector3.new(1.6, 0.9, 1.3), X = -1.1, Y = 7.25, Color = rgb(214, 178, 128) })
	table.insert(item.Parts, { Kind = "Box", Size = Vector3.new(1.1, 0.6, 1), X = 0.9, Y = 7.1, Z = 0.2, Color = rgb(226, 196, 150) })
	return item
end

-- Chairs for the table sets. Each stands at x, z with its sitter facing fx, fz (one step
-- along X or Z, toward the table) and its back on the far side. It adds its parts to parts
-- and returns its seat for Seats: At is the top of the seat, and customers step in from a
-- stride behind it.
local OAK = rgb(205, 155, 105)
local OAK_DARK = rgb(150, 100, 70)
local IRON = rgb(45, 42, 48)
local VELVET = rgb(235, 120, 150)

-- A box that runs across a chair's back, along the side the sitter's shoulders face.
local function acrossBack(fx, fz, length, height, thickness)
	return fx ~= 0 and Vector3.new(thickness, height, length) or Vector3.new(length, height, thickness)
end

local function ladderChair(parts, x, z, fx, fz)
	local sideX, sideZ = -fz, fx
	local backX, backZ = x - fx * 0.6, z - fz * 0.6
	table.insert(parts, { Kind = "Box", Size = Vector3.new(1.3, 0.2, 1.3), X = x, Y = 1.7, Z = z, Color = OAK, Material = Enum.Material.Wood })
	for _, corner in { { -1, -1 }, { -1, 1 }, { 1, -1 }, { 1, 1 } } do
		table.insert(parts, { Kind = "Box", Size = Vector3.new(0.15, 1.6, 0.15), X = x + corner[1] * 0.55, Y = 0.8, Z = z + corner[2] * 0.55, Color = OAK_DARK })
	end
	for _, side in { -1, 1 } do
		table.insert(parts, { Kind = "Box", Size = Vector3.new(0.15, 1.8, 0.15), X = backX + sideX * side * 0.55, Y = 2.7, Z = backZ + sideZ * side * 0.55, Color = OAK_DARK })
	end
	for _, y in { 2.6, 3.4 } do
		table.insert(parts, { Kind = "Box", Size = acrossBack(fx, fz, 1.2, 0.15, 0.12), X = backX, Y = y, Z = backZ, Color = OAK, Material = Enum.Material.Wood })
	end
	return { At = Vector3.new(x, 1.8, z), Look = Vector3.new(fx, 0, fz), From = Vector3.new(x - fx * 1.6, 0, z - fz * 1.6) }
end

-- A curly black iron cafe chair with a pink cushion.
local function bistroChair(parts, x, z, fx, fz)
	local sideX, sideZ = -fz, fx
	local backX, backZ = x - fx * 0.6, z - fz * 0.6
	table.insert(parts, { Kind = "Disc", Height = 0.15, Diameter = 1.3, X = x, Y = 1.7, Z = z, Color = IRON, Material = Enum.Material.Metal })
	table.insert(parts, { Kind = "Disc", Height = 0.15, Diameter = 1.15, X = x, Y = 1.82, Z = z, Color = rgb(255, 190, 205), Material = Enum.Material.Fabric })
	for _, corner in { { -1, -1 }, { -1, 1 }, { 1, -1 }, { 1, 1 } } do
		table.insert(parts, { Kind = "Disc", Height = 1.6, Diameter = 0.12, X = x + corner[1] * 0.42, Y = 0.8, Z = z + corner[2] * 0.42, Color = IRON, Material = Enum.Material.Metal })
	end
	for _, side in { -1, 1 } do
		table.insert(parts, { Kind = "Disc", Height = 1.6, Diameter = 0.12, X = backX + sideX * side * 0.5, Y = 2.6, Z = backZ + sideZ * side * 0.5, Color = IRON, Material = Enum.Material.Metal })
		table.insert(parts, { Kind = "Ball", Diameter = 0.25, X = backX + sideX * side * 0.5, Y = 3.45, Z = backZ + sideZ * side * 0.5, Color = IRON, Material = Enum.Material.Metal })
	end
	table.insert(parts, { Kind = "Box", Size = acrossBack(fx, fz, 1.1, 0.12, 0.12), X = backX, Y = 3.3, Z = backZ, Color = IRON, Material = Enum.Material.Metal })
	table.insert(parts, { Kind = "Ball", Diameter = 0.4, X = backX, Y = 2.75, Z = backZ, Color = IRON, Material = Enum.Material.Metal })
	return { At = Vector3.new(x, 1.9, z), Look = Vector3.new(fx, 0, fz), From = Vector3.new(x - fx * 1.6, 0, z - fz * 1.6) }
end

-- Builds a table set: tableParts, then a chair from makeChair at each { x, z, fx, fz }.
local function tableSet(item, tableParts, makeChair, chairs)
	item.Parts = tableParts
	item.Seats = {}
	for _, chair in chairs do
		table.insert(item.Seats, makeChair(item.Parts, chair[1], chair[2], chair[3], chair[4]))
	end
	return item
end

Config.Items = {
	-- Two shelves of three, the same height as before.
	displayCase({ Id = "SmallCase", Name = "Display Case", Coins = 20, Charm = 0 }, 2, 2.2),
	-- Four shelves of three. It stays under 7 studs, so wall pieces hung above it still fit.
	displayCase({ Id = "BigCase", Name = "Tall Display Case", Coins = 160, Charm = 1 }, 4, 0.9),
	-- An item with Room = "Stash" only goes in The Sweet Stash, and nothing else goes there.
	-- It's bought at the stash's whiteboard, not in the Decorate menu. Customers never shop
	-- from it: it holds treats until the Stocker takes them to a display case.
	stashShelf({ Id = "StashShelf", Name = "Stash Shelf", Coins = 60, Charm = 0, Room = "Stash" }),
	{
		Id = "Rug",
		Name = "Cozy Rug",
		Coins = 10,
		Charm = 1,
		Flat = true,
		Parts = {
			{ Kind = "Disc", Height = 0.12, Diameter = 4.8, Y = 0.1, Color = rgb(235, 120, 150) },
			{ Kind = "Disc", Height = 0.12, Diameter = 3, Y = 0.14, Color = rgb(255, 225, 200) },
		},
	},
	{
		Id = "Plant",
		Name = "Potted Plant",
		Coins = 10,
		Charm = 1,
		Parts = {
			{ Kind = "Disc", Height = 1.6, Diameter = 1.8, Y = 0.8, Color = rgb(200, 120, 90) },
			{ Kind = "Ball", Diameter = 3, Y = 3, Color = rgb(110, 185, 110) },
			{ Kind = "Ball", Diameter = 2, X = 0.7, Y = 4.2, Color = rgb(130, 205, 125) },
		},
	},
	{
		Id = "Balloons",
		Name = "Balloon Bunch",
		Coins = 8,
		Charm = 1,
		Parts = {
			{ Kind = "Disc", Height = 0.4, Diameter = 1.4, Y = 0.2, Color = rgb(255, 225, 200) },
			{ Kind = "Disc", Height = 5, Diameter = 0.12, Y = 2.7, Color = rgb(255, 255, 255) },
			{ Kind = "Ball", Diameter = 2, X = -0.9, Y = 6, Color = rgb(255, 150, 190) },
			{ Kind = "Ball", Diameter = 2, X = 0.9, Y = 6.2, Color = rgb(165, 200, 255) },
			{ Kind = "Ball", Diameter = 2, Y = 7.4, Color = rgb(255, 215, 140) },
		},
	},
	{
		Id = "Lamp",
		Name = "Floor Lamp",
		Coins = 15,
		Charm = 1,
		Parts = {
			{ Kind = "Disc", Height = 0.3, Diameter = 2, Y = 0.15, Color = rgb(90, 60, 70) },
			{ Kind = "Disc", Height = 6, Diameter = 0.3, Y = 3.2, Color = rgb(90, 60, 70) },
			{ Kind = "Ball", Diameter = 2.2, Y = 7, Color = rgb(255, 235, 170), Material = Enum.Material.Neon },
		},
	},
	{
		Id = "Table",
		Name = "Cafe Table",
		Coins = 25,
		Charm = 2,
		Seats = {
			{ At = Vector3.new(-1.9, 1.75, 0), Look = Vector3.new(1, 0, 0), From = Vector3.new(-3.9, 0, 0) },
			{ At = Vector3.new(1.9, 1.75, 0), Look = Vector3.new(-1, 0, 0), From = Vector3.new(3.9, 0, 0) },
		},
		Parts = {
			{ Kind = "Disc", Height = 0.3, Diameter = 3.6, Y = 3, Color = rgb(255, 245, 230) },
			{ Kind = "Disc", Height = 3, Diameter = 0.4, Y = 1.5, Color = rgb(190, 130, 95) },
			{ Kind = "Disc", Height = 0.3, Diameter = 1.4, X = -1.9, Y = 1.6, Color = rgb(240, 150, 175) },
			{ Kind = "Disc", Height = 1.6, Diameter = 0.3, X = -1.9, Y = 0.8, Color = rgb(190, 130, 95) },
			{ Kind = "Disc", Height = 0.3, Diameter = 1.4, X = 1.9, Y = 1.6, Color = rgb(240, 150, 175) },
			{ Kind = "Disc", Height = 1.6, Diameter = 0.3, X = 1.9, Y = 0.8, Color = rgb(190, 130, 95) },
		},
	},
	-- Table sets and chairs. Customers sit in any free seat after paying, and so can anyone
	-- in the bakery.
	tableSet({ Id = "BistroSet", Name = "Bistro Set", Coins = 40, Charm = 2 }, {
		{ Kind = "Disc", Height = 0.2, Diameter = 2.4, Y = 2.9, Color = rgb(245, 245, 248), Material = Enum.Material.Marble },
		{ Kind = "Disc", Height = 2.7, Diameter = 0.25, Y = 1.45, Color = IRON, Material = Enum.Material.Metal },
		{ Kind = "Disc", Height = 0.15, Diameter = 1.2, Y = 0.075, Color = IRON, Material = Enum.Material.Metal },
	}, bistroChair, { { -2, 0, 1, 0 }, { 2, 0, -1, 0 } }),
	tableSet({ Id = "TableForFour", Name = "Table for Four", Coins = 60, Charm = 3 }, {
		{ Kind = "Box", Size = Vector3.new(3.2, 0.25, 3.2), Y = 2.9, Color = OAK, Material = Enum.Material.Wood },
		{ Kind = "Box", Size = Vector3.new(0.25, 2.8, 0.25), X = -1.35, Y = 1.4, Z = -1.35, Color = OAK_DARK },
		{ Kind = "Box", Size = Vector3.new(0.25, 2.8, 0.25), X = 1.35, Y = 1.4, Z = -1.35, Color = OAK_DARK },
		{ Kind = "Box", Size = Vector3.new(0.25, 2.8, 0.25), X = -1.35, Y = 1.4, Z = 1.35, Color = OAK_DARK },
		{ Kind = "Box", Size = Vector3.new(0.25, 2.8, 0.25), X = 1.35, Y = 1.4, Z = 1.35, Color = OAK_DARK },
	}, ladderChair, { { -2.4, 0, 1, 0 }, { 2.4, 0, -1, 0 }, { 0, -2.4, 0, 1 }, { 0, 2.4, 0, -1 } }),
	{
		Id = "DinerBooth",
		Name = "Diner Booth",
		Coins = 80,
		Charm = 3,
		-- Two people on each bench, stepping in from the open ends.
		Seats = {
			{ At = Vector3.new(-2.3, 1.8, -0.7), Look = Vector3.new(1, 0, 0), From = Vector3.new(-2.3, 0, -2.6) },
			{ At = Vector3.new(-2.3, 1.8, 0.7), Look = Vector3.new(1, 0, 0), From = Vector3.new(-2.3, 0, 2.6) },
			{ At = Vector3.new(2.3, 1.8, -0.7), Look = Vector3.new(-1, 0, 0), From = Vector3.new(2.3, 0, -2.6) },
			{ At = Vector3.new(2.3, 1.8, 0.7), Look = Vector3.new(-1, 0, 0), From = Vector3.new(2.3, 0, 2.6) },
		},
		Parts = {
			{ Kind = "Box", Size = Vector3.new(2.6, 0.25, 2.4), Y = 2.9, Color = rgb(250, 248, 242) },
			{ Kind = "Box", Size = Vector3.new(2.7, 0.12, 2.5), Y = 2.75, Color = rgb(200, 200, 210), Material = Enum.Material.Metal },
			{ Kind = "Disc", Height = 2.7, Diameter = 0.3, Y = 1.35, Color = rgb(200, 200, 210), Material = Enum.Material.Metal },
			{ Kind = "Box", Size = Vector3.new(1.5, 1.5, 3.1), X = -2.4, Y = 0.75, Color = rgb(255, 240, 225) },
			{ Kind = "Box", Size = Vector3.new(1.5, 1.5, 3.1), X = 2.4, Y = 0.75, Color = rgb(255, 240, 225) },
			{ Kind = "Box", Size = Vector3.new(1.4, 0.3, 3), X = -2.35, Y = 1.65, Color = VELVET, Material = Enum.Material.Fabric },
			{ Kind = "Box", Size = Vector3.new(1.4, 0.3, 3), X = 2.35, Y = 1.65, Color = VELVET, Material = Enum.Material.Fabric },
			{ Kind = "Box", Size = Vector3.new(0.45, 2.5, 3), X = -3.05, Y = 3.05, Color = VELVET, Material = Enum.Material.Fabric },
			{ Kind = "Box", Size = Vector3.new(0.45, 2.5, 3), X = 3.05, Y = 3.05, Color = VELVET, Material = Enum.Material.Fabric },
			{ Kind = "Box", Size = Vector3.new(0.6, 0.3, 3.1), X = -3.05, Y = 4.4, Color = rgb(215, 100, 130), Material = Enum.Material.Fabric },
			{ Kind = "Box", Size = Vector3.new(0.6, 0.3, 3.1), X = 3.05, Y = 4.4, Color = rgb(215, 100, 130), Material = Enum.Material.Fabric },
		},
	},
	{
		Id = "WindowBar",
		Name = "Window Bar",
		Coins = 50,
		Charm = 2,
		Seats = {
			{ At = Vector3.new(-2, 3.1, -1.5), Look = Vector3.new(0, 0, 1), From = Vector3.new(-2, 0, -3.2) },
			{ At = Vector3.new(0, 3.1, -1.5), Look = Vector3.new(0, 0, 1), From = Vector3.new(0, 0, -3.2) },
			{ At = Vector3.new(2, 3.1, -1.5), Look = Vector3.new(0, 0, 1), From = Vector3.new(2, 0, -3.2) },
		},
		Parts = {
			{ Kind = "Box", Size = Vector3.new(6, 0.25, 1.4), Y = 3.9, Color = OAK_DARK, Material = Enum.Material.Wood },
			{ Kind = "Box", Size = Vector3.new(0.3, 3.8, 1.2), X = -2.8, Y = 1.9, Color = OAK, Material = Enum.Material.Wood },
			{ Kind = "Box", Size = Vector3.new(0.3, 3.8, 1.2), X = 2.8, Y = 1.9, Color = OAK, Material = Enum.Material.Wood },
			{ Kind = "Box", Size = Vector3.new(5.3, 0.15, 0.15), Y = 0.9, Z = -0.5, Color = rgb(200, 200, 210), Material = Enum.Material.Metal },
			{ Kind = "Disc", Height = 0.3, Diameter = 1.2, X = -2, Y = 2.95, Z = -1.5, Color = rgb(240, 150, 175), Material = Enum.Material.Fabric },
			{ Kind = "Disc", Height = 2.8, Diameter = 0.2, X = -2, Y = 1.4, Z = -1.5, Color = rgb(200, 200, 210), Material = Enum.Material.Metal },
			{ Kind = "Disc", Height = 0.15, Diameter = 1, X = -2, Y = 0.075, Z = -1.5, Color = rgb(200, 200, 210), Material = Enum.Material.Metal },
			{ Kind = "Disc", Height = 0.3, Diameter = 1.2, Y = 2.95, Z = -1.5, Color = rgb(175, 225, 205), Material = Enum.Material.Fabric },
			{ Kind = "Disc", Height = 2.8, Diameter = 0.2, Y = 1.4, Z = -1.5, Color = rgb(200, 200, 210), Material = Enum.Material.Metal },
			{ Kind = "Disc", Height = 0.15, Diameter = 1, Y = 0.075, Z = -1.5, Color = rgb(200, 200, 210), Material = Enum.Material.Metal },
			{ Kind = "Disc", Height = 0.3, Diameter = 1.2, X = 2, Y = 2.95, Z = -1.5, Color = rgb(255, 225, 140), Material = Enum.Material.Fabric },
			{ Kind = "Disc", Height = 2.8, Diameter = 0.2, X = 2, Y = 1.4, Z = -1.5, Color = rgb(200, 200, 210), Material = Enum.Material.Metal },
			{ Kind = "Disc", Height = 0.15, Diameter = 1, X = 2, Y = 0.075, Z = -1.5, Color = rgb(200, 200, 210), Material = Enum.Material.Metal },
		},
	},
	{
		Id = "PastelChair",
		Name = "Pastel Chair",
		Coins = 10,
		Charm = 1,
		OriginalPaint = "Mint",
		Seats = { { At = Vector3.new(0, 1.92, 0), Look = Vector3.new(0, 0, -1), From = Vector3.new(0, 0, -1.8) } },
		Parts = {
			{ Kind = "Box", Size = Vector3.new(1.4, 0.2, 1.4), Y = 1.7, Color = rgb(175, 225, 205), Paint = true },
			{ Kind = "Box", Size = Vector3.new(1.2, 0.12, 1.2), Y = 1.86, Color = rgb(255, 250, 240), Material = Enum.Material.Fabric },
			{ Kind = "Box", Size = Vector3.new(0.15, 1.6, 0.15), X = -0.6, Y = 0.8, Z = -0.6, Color = rgb(175, 225, 205), Paint = true },
			{ Kind = "Box", Size = Vector3.new(0.15, 1.6, 0.15), X = 0.6, Y = 0.8, Z = -0.6, Color = rgb(175, 225, 205), Paint = true },
			{ Kind = "Box", Size = Vector3.new(0.15, 3.4, 0.15), X = -0.6, Y = 1.7, Z = 0.6, Color = rgb(175, 225, 205), Paint = true },
			{ Kind = "Box", Size = Vector3.new(0.15, 3.4, 0.15), X = 0.6, Y = 1.7, Z = 0.6, Color = rgb(175, 225, 205), Paint = true },
			{ Kind = "Box", Size = Vector3.new(1.35, 0.8, 0.12), Y = 3, Z = 0.6, Color = rgb(175, 225, 205), Paint = true },
		},
	},
	{
		Id = "HeartLoveseat",
		Name = "Heart Loveseat",
		Stars = 10,
		Charm = 6,
		Seats = {
			{ At = Vector3.new(-0.85, 1.8, -0.15), Look = Vector3.new(0, 0, -1), From = Vector3.new(-0.85, 0, -2) },
			{ At = Vector3.new(0.85, 1.8, -0.15), Look = Vector3.new(0, 0, -1), From = Vector3.new(0.85, 0, -2) },
		},
		Parts = {
			{ Kind = "Box", Size = Vector3.new(3.6, 1.2, 1.9), Y = 0.9, Color = VELVET, Material = Enum.Material.Fabric },
			{ Kind = "Box", Size = Vector3.new(1.65, 0.3, 1.5), X = -0.85, Y = 1.65, Z = -0.15, Color = rgb(255, 190, 205), Material = Enum.Material.Fabric },
			{ Kind = "Box", Size = Vector3.new(1.65, 0.3, 1.5), X = 0.85, Y = 1.65, Z = -0.15, Color = rgb(255, 190, 205), Material = Enum.Material.Fabric },
			{ Kind = "Box", Size = Vector3.new(0.45, 1, 1.9), X = -1.95, Y = 1.9, Color = rgb(215, 100, 130), Material = Enum.Material.Fabric },
			{ Kind = "Box", Size = Vector3.new(0.45, 1, 1.9), X = 1.95, Y = 1.9, Color = rgb(215, 100, 130), Material = Enum.Material.Fabric },
			{ Kind = "Ball", Size = Vector3.new(2.2, 2.2, 0.6), X = -0.8, Y = 3.3, Z = 0.75, Color = VELVET, Material = Enum.Material.Fabric },
			{ Kind = "Ball", Size = Vector3.new(2.2, 2.2, 0.6), X = 0.8, Y = 3.3, Z = 0.75, Color = VELVET, Material = Enum.Material.Fabric },
			{ Kind = "Box", Size = Vector3.new(2.3, 2.3, 0.55), Y = 2.5, Z = 0.75, Turn = Vector3.new(0, 0, 45), Color = VELVET, Material = Enum.Material.Fabric },
		},
	},
	{
		Id = "GiantCupcake",
		Name = "Giant Cupcake",
		Stars = 8,
		Charm = 5,
		Parts = {
			{ Kind = "Disc", Height = 2.4, Diameter = 3.6, Y = 1.2, Color = rgb(190, 130, 75) },
			{ Kind = "Ball", Diameter = 4.2, Y = 3.8, Color = rgb(255, 180, 205) },
			{ Kind = "Ball", Diameter = 1.1, Y = 6, Color = rgb(215, 50, 70) },
		},
	},
	{
		Id = "RainbowArch",
		Name = "Rainbow Arch",
		Stars = 15,
		Charm = 8,
		Parts = {
			{ Kind = "Box", Size = Vector3.new(0.8, 6, 0.8), X = -2, Y = 3, Color = rgb(255, 150, 165) },
			{ Kind = "Box", Size = Vector3.new(0.8, 6, 0.8), X = 2, Y = 3, Color = rgb(165, 200, 255) },
			{ Kind = "Box", Size = Vector3.new(4.8, 0.8, 0.8), Y = 6.4, Color = rgb(255, 215, 140) },
			{ Kind = "Box", Size = Vector3.new(3.4, 0.8, 0.8), Y = 7.2, Color = rgb(190, 230, 170) },
			{ Kind = "Box", Size = Vector3.new(2, 0.8, 0.8), Y = 8, Color = rgb(205, 175, 240) },
		},
	},
	{
		Id = "GoldenCake",
		Name = "Golden Cake Statue",
		Stars = 25,
		Charm = 12,
		Sparkles = true,
		Parts = {
			{ Kind = "Box", Size = Vector3.new(3.4, 1.2, 3.4), Y = 0.6, Color = rgb(255, 245, 230), Material = Enum.Material.Marble },
			{ Kind = "Disc", Height = 1.5, Diameter = 3, Y = 2, Color = rgb(255, 200, 70), Material = Enum.Material.Foil },
			{ Kind = "Disc", Height = 1.2, Diameter = 2, Y = 3.35, Color = rgb(255, 215, 90), Material = Enum.Material.Foil },
			{ Kind = "Ball", Diameter = 0.8, Y = 4.3, Color = rgb(255, 235, 140), Material = Enum.Material.Neon },
		},
	},
	{
		Id = "RedCarpet",
		Name = "Red Carpet",
		Pass = "VIP",
		Charm = 4,
		Flat = true,
		Parts = {
			{ Kind = "Box", Size = Vector3.new(3.6, 0.1, 5.6), Y = 0.06, Color = rgb(190, 30, 50) },
			{ Kind = "Box", Size = Vector3.new(0.25, 0.12, 5.6), X = -1.8, Y = 0.07, Color = rgb(255, 200, 70), Material = Enum.Material.Foil },
			{ Kind = "Box", Size = Vector3.new(0.25, 0.12, 5.6), X = 1.8, Y = 0.07, Color = rgb(255, 200, 70), Material = Enum.Material.Foil },
		},
	},
	{
		Id = "VelvetRope",
		Name = "Velvet Rope",
		Pass = "VIP",
		Charm = 4,
		Parts = {
			{ Kind = "Disc", Height = 0.2, Diameter = 1.2, X = -2, Y = 0.1, Color = rgb(255, 200, 70), Material = Enum.Material.Foil },
			{ Kind = "Disc", Height = 0.2, Diameter = 1.2, X = 2, Y = 0.1, Color = rgb(255, 200, 70), Material = Enum.Material.Foil },
			{ Kind = "Disc", Height = 3, Diameter = 0.4, X = -2, Y = 1.6, Color = rgb(255, 200, 70), Material = Enum.Material.Foil },
			{ Kind = "Disc", Height = 3, Diameter = 0.4, X = 2, Y = 1.6, Color = rgb(255, 200, 70), Material = Enum.Material.Foil },
			{ Kind = "Ball", Diameter = 0.6, X = -2, Y = 3.2, Color = rgb(255, 200, 70), Material = Enum.Material.Foil },
			{ Kind = "Ball", Diameter = 0.6, X = 2, Y = 3.2, Color = rgb(255, 200, 70), Material = Enum.Material.Foil },
			{ Kind = "Box", Size = Vector3.new(4, 0.3, 0.3), Y = 2.6, Color = rgb(190, 30, 50), Material = Enum.Material.Fabric },
		},
	},
	{
		Id = "PartyBunting",
		Name = "Party Bunting",
		Pass = "StarterPack",
		ExtraCoins = 30,
		Charm = 3,
		Parts = {
			{ Kind = "Disc", Height = 5, Diameter = 0.25, X = -2.2, Y = 2.5, Color = rgb(255, 255, 255) },
			{ Kind = "Disc", Height = 5, Diameter = 0.25, X = 2.2, Y = 2.5, Color = rgb(255, 255, 255) },
			{ Kind = "Box", Size = Vector3.new(4.4, 0.08, 0.08), Y = 4.8, Color = rgb(255, 255, 255) },
			{ Kind = "Box", Size = Vector3.new(0.6, 0.7, 0.08), X = -1.5, Y = 4.4, Color = rgb(255, 150, 190) },
			{ Kind = "Box", Size = Vector3.new(0.6, 0.7, 0.08), X = -0.5, Y = 4.4, Color = rgb(165, 200, 255) },
			{ Kind = "Box", Size = Vector3.new(0.6, 0.7, 0.08), X = 0.5, Y = 4.4, Color = rgb(255, 215, 140) },
			{ Kind = "Box", Size = Vector3.new(0.6, 0.7, 0.08), X = 1.5, Y = 4.4, Color = rgb(190, 230, 170) },
		},
	},
	{
		Id = "Fireplace",
		Name = "Fireplace",
		Pass = "CozyPack",
		ExtraCoins = 80,
		Charm = 4,
		Parts = {
			{ Kind = "Box", Size = Vector3.new(4.4, 3.6, 1.6), Y = 1.8, Color = rgb(170, 85, 70), Material = Enum.Material.Brick },
			{ Kind = "Box", Size = Vector3.new(2.6, 2, 0.2), Y = 1.2, Z = -0.75, Color = rgb(45, 30, 30) },
			{ Kind = "Ball", Diameter = 1, Y = 0.7, Z = -0.6, Color = rgb(255, 140, 40), Material = Enum.Material.Neon },
			{ Kind = "Box", Size = Vector3.new(4.8, 0.3, 1.9), Y = 3.75, Color = rgb(150, 100, 70), Material = Enum.Material.Wood },
		},
	},
	{
		Id = "Bookshelf",
		Name = "Bookshelf",
		Pass = "CozyPack",
		ExtraCoins = 60,
		Charm = 4,
		Parts = {
			{ Kind = "Box", Size = Vector3.new(3.6, 5, 1.4), Y = 2.5, Color = rgb(150, 100, 70), Material = Enum.Material.Wood },
			{ Kind = "Box", Size = Vector3.new(0.8, 1, 0.6), X = -1, Y = 1.3, Z = -0.45, Color = rgb(235, 120, 150) },
			{ Kind = "Box", Size = Vector3.new(0.8, 1, 0.6), X = 0.1, Y = 1.3, Z = -0.45, Color = rgb(110, 175, 215) },
			{ Kind = "Box", Size = Vector3.new(0.8, 1, 0.6), X = 1, Y = 2.8, Z = -0.45, Color = rgb(190, 230, 170) },
			{ Kind = "Box", Size = Vector3.new(0.8, 1, 0.6), X = -0.4, Y = 2.8, Z = -0.45, Color = rgb(255, 215, 140) },
			{ Kind = "Box", Size = Vector3.new(0.8, 1, 0.6), X = -1, Y = 4.2, Z = -0.45, Color = rgb(205, 175, 240) },
			{ Kind = "Box", Size = Vector3.new(0.8, 1, 0.6), X = 0.6, Y = 4.2, Z = -0.45, Color = rgb(235, 120, 150) },
		},
	},
	{
		Id = "Armchair",
		Name = "Armchair",
		Pass = "CozyPack",
		ExtraCoins = 50,
		Charm = 4,
		Seats = { { At = Vector3.new(0, 1.85, -0.2), Look = Vector3.new(0, 0, -1), From = Vector3.new(0, 0, -2.8) } },
		Parts = {
			{ Kind = "Box", Size = Vector3.new(3, 1.2, 3), Y = 0.9, Color = rgb(235, 120, 150), Material = Enum.Material.Fabric },
			{ Kind = "Box", Size = Vector3.new(3, 2.6, 0.7), Y = 2.1, Z = 1.15, Color = rgb(235, 120, 150), Material = Enum.Material.Fabric },
			{ Kind = "Box", Size = Vector3.new(0.6, 1.8, 3), X = -1.5, Y = 1.4, Color = rgb(215, 100, 130), Material = Enum.Material.Fabric },
			{ Kind = "Box", Size = Vector3.new(0.6, 1.8, 3), X = 1.5, Y = 1.4, Color = rgb(215, 100, 130), Material = Enum.Material.Fabric },
			{ Kind = "Box", Size = Vector3.new(2.4, 0.4, 2.2), Y = 1.65, Z = -0.2, Color = rgb(255, 225, 200), Material = Enum.Material.Fabric },
		},
	},
	{
		Id = "ChristmasTree",
		Name = "Christmas Tree",
		Pass = "WinterPack",
		ExtraCoins = 80,
		Charm = 5,
		Parts = {
			{ Kind = "Disc", Height = 1, Diameter = 0.8, Y = 0.5, Color = rgb(120, 80, 55) },
			{ Kind = "Disc", Height = 1.4, Diameter = 4.2, Y = 1.6, Color = rgb(60, 140, 80) },
			{ Kind = "Disc", Height = 1.3, Diameter = 3.2, Y = 2.9, Color = rgb(70, 155, 90) },
			{ Kind = "Disc", Height = 1.2, Diameter = 2.2, Y = 4.1, Color = rgb(80, 170, 100) },
			{ Kind = "Disc", Height = 1, Diameter = 1.2, Y = 5.1, Color = rgb(90, 180, 110) },
			{ Kind = "Ball", Diameter = 0.8, Y = 5.9, Color = rgb(255, 220, 90), Material = Enum.Material.Neon },
			{ Kind = "Ball", Diameter = 0.45, X = 1.6, Y = 1.9, Z = -1, Color = rgb(215, 50, 70) },
			{ Kind = "Ball", Diameter = 0.45, X = -1.2, Y = 3.1, Z = -0.9, Color = rgb(110, 175, 215) },
			{ Kind = "Ball", Diameter = 0.45, X = 0.6, Y = 4.3, Z = -0.8, Color = rgb(255, 200, 70) },
		},
	},
	{
		Id = "Snowman",
		Name = "Snowman",
		Pass = "WinterPack",
		ExtraCoins = 60,
		Charm = 5,
		Parts = {
			{ Kind = "Ball", Diameter = 3, Y = 1.5, Color = rgb(250, 250, 255) },
			{ Kind = "Ball", Diameter = 2.2, Y = 3.6, Color = rgb(250, 250, 255) },
			{ Kind = "Ball", Diameter = 1.6, Y = 5.1, Color = rgb(250, 250, 255) },
			{ Kind = "Box", Size = Vector3.new(0.25, 0.25, 0.9), Y = 5.1, Z = -0.9, Color = rgb(255, 140, 40) },
			{ Kind = "Ball", Diameter = 0.2, X = -0.3, Y = 5.35, Z = -0.72, Color = rgb(30, 30, 30) },
			{ Kind = "Ball", Diameter = 0.2, X = 0.3, Y = 5.35, Z = -0.72, Color = rgb(30, 30, 30) },
			{ Kind = "Disc", Height = 0.15, Diameter = 1.6, Y = 5.85, Color = rgb(40, 35, 40) },
			{ Kind = "Disc", Height = 0.9, Diameter = 1.1, Y = 6.35, Color = rgb(40, 35, 40) },
			{ Kind = "Disc", Height = 0.25, Diameter = 2.3, Y = 4.4, Color = rgb(215, 50, 70), Material = Enum.Material.Fabric },
		},
	},
	{
		Id = "GingerbreadHouse",
		Name = "Gingerbread House",
		Pass = "WinterPack",
		ExtraCoins = 70,
		Charm = 5,
		Parts = {
			{ Kind = "Box", Size = Vector3.new(3.6, 2.6, 3.6), Y = 1.3, Color = rgb(170, 100, 55) },
			{ Kind = "Box", Size = Vector3.new(4.2, 0.5, 4.2), Y = 2.85, Color = rgb(255, 250, 245) },
			{ Kind = "Box", Size = Vector3.new(3.2, 0.5, 3.2), Y = 3.35, Color = rgb(170, 100, 55) },
			{ Kind = "Box", Size = Vector3.new(2.2, 0.5, 2.2), Y = 3.85, Color = rgb(255, 250, 245) },
			{ Kind = "Box", Size = Vector3.new(1.2, 0.5, 1.2), Y = 4.35, Color = rgb(170, 100, 55) },
			{ Kind = "Box", Size = Vector3.new(1, 1.6, 0.1), Y = 0.8, Z = -1.85, Color = rgb(240, 150, 175) },
			{ Kind = "Ball", Diameter = 0.4, X = -1.2, Y = 1.9, Z = -1.85, Color = rgb(215, 50, 70) },
			{ Kind = "Ball", Diameter = 0.4, X = 1.2, Y = 1.9, Z = -1.85, Color = rgb(110, 200, 125) },
		},
	},
	{
		Id = "Sconce",
		Name = "Wall Sconce",
		Wall = true,
		Coins = 15,
		Charm = 1,
		Parts = {
			{ Kind = "Box", Size = Vector3.new(0.8, 1.8, 0.2), Y = 0.9, Z = -0.1, Color = rgb(205, 160, 80), Material = Enum.Material.Metal },
			{ Kind = "Box", Size = Vector3.new(0.2, 0.2, 0.6), Y = 0.9, Z = -0.4, Color = rgb(205, 160, 80), Material = Enum.Material.Metal },
			{ Kind = "Disc", Height = 0.3, Diameter = 0.6, Y = 1.1, Z = -0.7, Color = rgb(205, 160, 80), Material = Enum.Material.Metal },
			{ Kind = "Ball", Diameter = 0.7, Y = 1.55, Z = -0.7, Color = rgb(255, 225, 160), Material = Enum.Material.Neon, Light = 12 },
		},
	},
	{
		Id = "HeartSign",
		Name = "Neon Heart Sign",
		Wall = true,
		Stars = 10,
		Charm = 5,
		Parts = {
			{ Kind = "Box", Size = Vector3.new(4, 3.6, 0.2), Y = 1.8, Z = -0.1, Color = rgb(60, 45, 60) },
			{ Kind = "Box", Size = Vector3.new(0.45, 0.45, 0.15), Y = 0.6, Z = -0.275, Color = rgb(255, 90, 170), Material = Enum.Material.Neon },
			{ Kind = "Box", Size = Vector3.new(1.35, 0.45, 0.15), Y = 1.05, Z = -0.275, Color = rgb(255, 90, 170), Material = Enum.Material.Neon },
			{ Kind = "Box", Size = Vector3.new(2.25, 0.45, 0.15), Y = 1.5, Z = -0.275, Color = rgb(255, 90, 170), Material = Enum.Material.Neon },
			{ Kind = "Box", Size = Vector3.new(3.15, 0.9, 0.15), Y = 2.175, Z = -0.275, Color = rgb(255, 90, 170), Material = Enum.Material.Neon, Light = 14 },
			{ Kind = "Box", Size = Vector3.new(0.9, 0.45, 0.15), X = -0.675, Y = 2.85, Z = -0.275, Color = rgb(255, 90, 170), Material = Enum.Material.Neon },
			{ Kind = "Box", Size = Vector3.new(0.9, 0.45, 0.15), X = 0.675, Y = 2.85, Z = -0.275, Color = rgb(255, 90, 170), Material = Enum.Material.Neon },
		},
	},
	{
		Id = "HangingIvy",
		Name = "Hanging Ivy",
		Wall = true,
		Coins = 10,
		Charm = 1,
		Parts = {
			{ Kind = "Box", Size = Vector3.new(0.5, 0.5, 0.1), Y = 4, Z = -0.05, Color = rgb(70, 60, 60), Material = Enum.Material.Metal },
			{ Kind = "Box", Size = Vector3.new(0.15, 0.15, 0.8), Y = 4, Z = -0.4, Color = rgb(70, 60, 60), Material = Enum.Material.Metal },
			{ Kind = "Box", Size = Vector3.new(0.06, 0.6, 0.06), Y = 3.6, Z = -0.7, Color = rgb(70, 60, 60), Material = Enum.Material.Metal },
			{ Kind = "Disc", Height = 0.9, Diameter = 1.1, Y = 2.85, Z = -0.65, Color = rgb(200, 120, 90) },
			{ Kind = "Ball", Diameter = 1.2, Y = 3.3, Z = -0.65, Color = rgb(90, 170, 95) },
			{ Kind = "Box", Size = Vector3.new(0.1, 2.4, 0.1), X = -0.4, Y = 1.3, Z = -0.75, Color = rgb(60, 130, 70) },
			{ Kind = "Box", Size = Vector3.new(0.1, 1.8, 0.1), X = 0.35, Y = 1.6, Z = -0.75, Color = rgb(60, 130, 70) },
			{ Kind = "Ball", Diameter = 0.45, X = -0.4, Y = 2, Z = -0.75, Color = rgb(110, 185, 100) },
			{ Kind = "Ball", Diameter = 0.45, X = -0.4, Y = 1.15, Z = -0.75, Color = rgb(70, 150, 80) },
			{ Kind = "Ball", Diameter = 0.45, X = -0.4, Y = 0.225, Z = -0.75, Color = rgb(110, 185, 100) },
			{ Kind = "Ball", Diameter = 0.45, X = 0.35, Y = 1.9, Z = -0.75, Color = rgb(70, 150, 80) },
			{ Kind = "Ball", Diameter = 0.45, X = 0.35, Y = 0.9, Z = -0.75, Color = rgb(110, 185, 100) },
		},
	},
	{
		Id = "WallPlanter",
		Name = "Wall Planter",
		Wall = true,
		Coins = 15,
		Charm = 2,
		Parts = {
			{ Kind = "Box", Size = Vector3.new(3.6, 0.9, 1), Y = 1.25, Z = -0.5, Color = rgb(190, 130, 95), Material = Enum.Material.WoodPlanks },
			{ Kind = "Box", Size = Vector3.new(0.3, 1.3, 0.12), X = -1.4, Y = 0.65, Z = -0.06, Color = rgb(150, 100, 70), Material = Enum.Material.Wood },
			{ Kind = "Box", Size = Vector3.new(0.3, 1.3, 0.12), X = 1.4, Y = 0.65, Z = -0.06, Color = rgb(150, 100, 70), Material = Enum.Material.Wood },
			{ Kind = "Box", Size = Vector3.new(3.4, 0.1, 0.8), Y = 1.72, Z = -0.5, Color = rgb(90, 60, 45) },
			{ Kind = "Ball", Diameter = 0.7, X = -1.3, Y = 1.9, Z = -0.5, Color = rgb(110, 185, 110) },
			{ Kind = "Ball", Diameter = 0.7, X = -0.4, Y = 1.9, Z = -0.5, Color = rgb(90, 170, 95) },
			{ Kind = "Ball", Diameter = 0.7, X = 0.5, Y = 1.9, Z = -0.5, Color = rgb(110, 185, 110) },
			{ Kind = "Ball", Diameter = 0.7, X = 1.35, Y = 1.9, Z = -0.5, Color = rgb(90, 170, 95) },
			{ Kind = "Ball", Diameter = 0.55, X = -1, Y = 2.4, Z = -0.55, Color = rgb(255, 150, 190) },
			{ Kind = "Ball", Diameter = 0.55, X = -0.1, Y = 2.5, Z = -0.55, Color = rgb(255, 215, 90) },
			{ Kind = "Ball", Diameter = 0.55, X = 0.8, Y = 2.4, Z = -0.55, Color = rgb(255, 250, 245) },
			{ Kind = "Ball", Diameter = 0.55, X = 1.5, Y = 2.35, Z = -0.55, Color = rgb(255, 150, 190) },
		},
	},
	{
		Id = "CupcakePainting",
		Name = "Cupcake Painting",
		Wall = true,
		Coins = 20,
		Charm = 2,
		Parts = {
			{ Kind = "Box", Size = Vector3.new(3.2, 3.8, 0.2), Y = 1.9, Z = -0.1, Color = rgb(255, 200, 70), Material = Enum.Material.Foil },
			{ Kind = "Box", Size = Vector3.new(2.7, 3.3, 0.06), Y = 1.9, Z = -0.23, Color = rgb(200, 235, 220) },
			{ Kind = "Box", Size = Vector3.new(1.2, 0.9, 0.08), Y = 1.05, Z = -0.3, Color = rgb(190, 130, 75) },
			{ Kind = "Plate", Height = 0.1, Diameter = 1.5, Y = 1.9, Z = -0.3, Color = rgb(255, 180, 205) },
			{ Kind = "Plate", Height = 0.1, Diameter = 1, Y = 2.45, Z = -0.32, Color = rgb(255, 180, 205) },
			{ Kind = "Plate", Height = 0.06, Diameter = 0.45, Y = 2.95, Z = -0.35, Color = rgb(215, 50, 70) },
			{ Kind = "Box", Size = Vector3.new(0.06, 0.3, 0.04), Y = 3.3, Z = -0.34, Color = rgb(80, 130, 70) },
			{ Kind = "Box", Size = Vector3.new(0.15, 0.06, 0.04), X = -0.4, Y = 1.95, Z = -0.37, Color = rgb(110, 175, 215) },
			{ Kind = "Box", Size = Vector3.new(0.15, 0.06, 0.04), X = 0.35, Y = 2.05, Z = -0.37, Color = rgb(255, 215, 90) },
			{ Kind = "Box", Size = Vector3.new(0.15, 0.06, 0.04), X = 0.05, Y = 2.5, Z = -0.39, Color = rgb(190, 230, 170) },
		},
	},
	{
		Id = "SunsetPainting",
		Name = "Sunset Painting",
		Wall = true,
		Coins = 20,
		Charm = 2,
		Parts = {
			{ Kind = "Box", Size = Vector3.new(4.6, 3.2, 0.2), Y = 1.6, Z = -0.1, Color = rgb(150, 100, 70), Material = Enum.Material.Wood },
			{ Kind = "Box", Size = Vector3.new(4.1, 0.9, 0.06), Y = 2.5, Z = -0.23, Color = rgb(205, 175, 240) },
			{ Kind = "Box", Size = Vector3.new(4.1, 0.6, 0.06), Y = 1.75, Z = -0.23, Color = rgb(255, 150, 190) },
			{ Kind = "Box", Size = Vector3.new(4.1, 0.3, 0.06), Y = 1.3, Z = -0.23, Color = rgb(255, 180, 110) },
			{ Kind = "Plate", Height = 0.04, Diameter = 1.1, Y = 1.25, Z = -0.28, Color = rgb(255, 215, 90) },
			{ Kind = "Box", Size = Vector3.new(4.1, 0.95, 0.06), Y = 0.7, Z = -0.33, Color = rgb(110, 175, 215) },
			{ Kind = "Box", Size = Vector3.new(0.6, 0.06, 0.02), Y = 0.95, Z = -0.37, Color = rgb(255, 215, 90) },
			{ Kind = "Box", Size = Vector3.new(0.4, 0.06, 0.02), Y = 0.7, Z = -0.37, Color = rgb(255, 215, 90) },
		},
	},
	{
		Id = "WallClock",
		Name = "Wall Clock",
		Wall = true,
		Coins = 15,
		Charm = 1,
		Parts = {
			{ Kind = "Plate", Height = 0.25, Diameter = 2.6, Y = 1.3, Z = -0.125, Color = rgb(240, 150, 175) },
			{ Kind = "Plate", Height = 0.05, Diameter = 2.2, Y = 1.3, Z = -0.27, Color = rgb(255, 250, 245) },
			{ Kind = "Box", Size = Vector3.new(0.1, 0.25, 0.03), Y = 2.25, Z = -0.31, Color = rgb(70, 55, 65) },
			{ Kind = "Box", Size = Vector3.new(0.1, 0.25, 0.03), Y = 0.35, Z = -0.31, Color = rgb(70, 55, 65) },
			{ Kind = "Box", Size = Vector3.new(0.25, 0.1, 0.03), X = -0.95, Y = 1.3, Z = -0.31, Color = rgb(70, 55, 65) },
			{ Kind = "Box", Size = Vector3.new(0.25, 0.1, 0.03), X = 0.95, Y = 1.3, Z = -0.31, Color = rgb(70, 55, 65) },
			{ Kind = "Box", Size = Vector3.new(0.12, 0.6, 0.04), Y = 1.6, Z = -0.31, Color = rgb(70, 55, 65) },
			{ Kind = "Box", Size = Vector3.new(0.8, 0.1, 0.04), X = 0.4, Y = 1.3, Z = -0.33, Color = rgb(70, 55, 65) },
			{ Kind = "Plate", Height = 0.06, Diameter = 0.2, Y = 1.3, Z = -0.36, Color = rgb(255, 200, 70), Material = Enum.Material.Foil },
		},
	},
	{
		Id = "Chalkboard",
		Name = "Chalkboard Menu",
		Wall = true,
		Coins = 20,
		Charm = 2,
		Parts = {
			{ Kind = "Box", Size = Vector3.new(3.6, 4.4, 0.2), Y = 2.2, Z = -0.1, Color = rgb(150, 100, 70), Material = Enum.Material.Wood },
			{ Kind = "Box", Size = Vector3.new(3.1, 3.9, 0.06), Y = 2.2, Z = -0.23, Color = rgb(45, 75, 60), Material = Enum.Material.Slate },
			{ Kind = "Box", Size = Vector3.new(1.8, 0.25, 0.03), Y = 3.6, Z = -0.275, Color = rgb(245, 245, 240) },
			{ Kind = "Box", Size = Vector3.new(1.8, 0.1, 0.03), X = -0.35, Y = 2.9, Z = -0.275, Color = rgb(245, 245, 240) },
			{ Kind = "Box", Size = Vector3.new(1.8, 0.1, 0.03), X = -0.35, Y = 2.4, Z = -0.275, Color = rgb(245, 245, 240) },
			{ Kind = "Box", Size = Vector3.new(1.8, 0.1, 0.03), X = -0.35, Y = 1.9, Z = -0.275, Color = rgb(245, 245, 240) },
			{ Kind = "Box", Size = Vector3.new(0.4, 0.1, 0.03), X = 1, Y = 2.9, Z = -0.275, Color = rgb(255, 180, 205) },
			{ Kind = "Box", Size = Vector3.new(0.4, 0.1, 0.03), X = 1, Y = 2.4, Z = -0.275, Color = rgb(255, 225, 140) },
			{ Kind = "Box", Size = Vector3.new(0.4, 0.1, 0.03), X = 1, Y = 1.9, Z = -0.275, Color = rgb(255, 180, 205) },
			{ Kind = "Plate", Height = 0.03, Diameter = 0.6, X = -0.8, Y = 1.15, Z = -0.275, Color = rgb(255, 180, 205) },
			{ Kind = "Box", Size = Vector3.new(0.45, 0.4, 0.03), X = -0.8, Y = 0.8, Z = -0.275, Color = rgb(245, 245, 240) },
			{ Kind = "Box", Size = Vector3.new(3.2, 0.15, 0.3), Y = 0.15, Z = -0.35, Color = rgb(150, 100, 70), Material = Enum.Material.Wood },
			{ Kind = "Box", Size = Vector3.new(0.4, 0.1, 0.1), X = 1, Y = 0.27, Z = -0.35, Color = rgb(245, 245, 240) },
		},
	},
}

-- Garden plants. An item with Room = "Garden" stands on the lawn around the bakery once its
-- owner has bought the garden (Config.Garden), and nowhere else. They're sold in the popup
-- that opens when the owner taps their bakery's sign, not in the Decorate menu. They're
-- fixed copies of the park's plants in tools/build_greenery.luau, in the same colours.
-- Plants bought with Stars are the deluxe ones, and bring the most Charm.
local BARK = rgb(125, 88, 64)
local CHERRY_BARK = rgb(105, 72, 62)
local LEAVES = { rgb(104, 178, 98), rgb(88, 160, 90), rgb(132, 196, 112) }
local BLOSSOMS = { rgb(255, 168, 200), rgb(255, 140, 182), rgb(255, 200, 222) }
local FLOWERS = { rgb(255, 168, 198), rgb(255, 250, 244), rgb(255, 226, 122), rgb(200, 172, 240), rgb(255, 150, 140) }
local BED = rgb(78, 148, 82)
local TERRACOTTA = rgb(206, 122, 92)
local LEAFY = Enum.Material.LeafyGrass

-- A flower head, a flattened ball, at x, y, z in one of the FLOWERS colours.
local function flower(x, y, z, size, colour)
	return { Kind = "Ball", Size = Vector3.new(size, size * 0.55, size), X = x, Y = y, Z = z, Color = colour }
end

local function leafBall(x, y, z, size, colour, squash)
	return { Kind = "Ball", Size = Vector3.new(size, size * (squash or 0.85), size), X = x, Y = y, Z = z, Color = colour, Material = LEAFY }
end

-- Three leafy balls, the park's bush. With blooms, flowers dot the top of the leaves.
local function bushParts(blooms)
	local parts = {
		leafBall(-0.9, 1.1, 0, 2.8, LEAVES[1]),
		leafBall(0.9, 1.2, 0.2, 3.1, LEAVES[2]),
		leafBall(0, 1.85, -0.3, 2.6, LEAVES[3]),
	}
	if blooms then
		for index, spot in {
			{ -1.5, 2.0, -0.6 },
			{ -0.4, 2.85, -0.9 },
			{ 0.6, 2.9, 0.2 },
			{ 1.7, 2.2, -0.5 },
			{ -0.9, 2.3, 0.9 },
			{ 1.2, 2.45, 1.0 },
		} do
			table.insert(parts, flower(spot[1], spot[2], spot[3], 0.6, FLOWERS[index % 2 == 0 and 2 or 1]))
		end
	end
	return parts
end

local function flowerPatchParts()
	local parts = {
		{ Kind = "Disc", Height = 0.3, Diameter = 4.4, Y = 0.15, Color = BED, Material = LEAFY },
	}
	for index, spot in {
		{ 0, 0 },
		{ 1.2, 0.6 },
		{ -1.1, 0.8 },
		{ 0.5, -1.3 },
		{ -0.9, -0.9 },
		{ 1.5, -0.6 },
		{ -1.6, 0.1 },
		{ 0.2, 1.5 },
	} do
		table.insert(parts, flower(spot[1], 0.45, spot[2], 0.7, FLOWERS[(index - 1) % #FLOWERS + 1]))
	end
	return parts
end

local function tulipRowParts()
	local parts = {
		{ Kind = "Box", Size = Vector3.new(5, 0.8, 1.4), Y = 0.4, Color = rgb(150, 100, 70), Material = Enum.Material.Wood },
		{ Kind = "Box", Size = Vector3.new(4.7, 0.1, 1.1), Y = 0.82, Color = rgb(95, 70, 55) },
	}
	for index, x in { -1.9, -0.95, 0, 0.95, 1.9 } do
		table.insert(parts, { Kind = "Disc", Height = 1.2, Diameter = 0.15, X = x, Y = 1.45, Color = LEAVES[2] })
		table.insert(parts, leafBall(x + 0.2, 1.2, 0, 0.5, LEAVES[1], 1.4))
		table.insert(parts, { Kind = "Ball", Size = Vector3.new(0.55, 0.75, 0.55), X = x, Y = 2.2, Color = ({ rgb(215, 70, 90), FLOWERS[1], FLOWERS[3], FLOWERS[4], FLOWERS[5] })[index] })
	end
	return parts
end

-- A pot with a clipped ball tree in it. The leaves are given as balls above the pot.
local function pottedParts(leaves)
	local parts = {
		{ Kind = "Disc", Height = 1.6, Diameter = 2, Y = 0.8, Color = TERRACOTTA, Material = Enum.Material.Concrete },
		{ Kind = "Disc", Height = 0.25, Diameter = 2.3, Y = 1.6, Color = TERRACOTTA, Material = Enum.Material.Concrete },
		{ Kind = "Disc", Height = 0.1, Diameter = 1.8, Y = 1.7, Color = rgb(95, 70, 55) },
		{ Kind = "Disc", Height = 2.8, Diameter = 0.3, Y = 3.1, Color = BARK, Material = Enum.Material.Wood },
	}
	for _, leaf in leaves do
		table.insert(parts, leaf)
	end
	return parts
end

-- The park's green tree at 0.6 of its size.
local function littleTreeParts()
	return {
		{ Kind = "Disc", Height = 3.6, Diameter = 0.72, Y = 1.8, Color = BARK, Material = Enum.Material.Wood },
		leafBall(0, 5.04, 0, 4.8, LEAVES[1], 1),
		leafBall(1.14, 5.76, 0.54, 3.6, LEAVES[2], 1),
		leafBall(-1.02, 5.52, -0.6, 3.72, LEAVES[3], 1),
		leafBall(0.18, 6.72, -0.24, 3, LEAVES[1], 1),
	}
end

local function roseArchParts()
	local white = rgb(250, 248, 242)
	local parts = {
		{ Kind = "Box", Size = Vector3.new(0.4, 7, 0.4), X = -2.2, Y = 3.5, Color = white, Material = Enum.Material.Wood },
		{ Kind = "Box", Size = Vector3.new(0.4, 7, 0.4), X = 2.2, Y = 3.5, Color = white, Material = Enum.Material.Wood },
		{ Kind = "Box", Size = Vector3.new(4.8, 0.4, 0.4), Y = 7.1, Color = white, Material = Enum.Material.Wood },
	}
	for _, spot in { { -2.2, 1.4 }, { -2.2, 3 }, { -2.2, 4.6 }, { -2.2, 6.2 }, { 2.2, 1.6 }, { 2.2, 3.2 }, { 2.2, 4.8 }, { 2.2, 6.3 }, { -1.3, 7.3 }, { 0, 7.5 }, { 1.3, 7.3 } } do
		table.insert(parts, leafBall(spot[1], spot[2], 0, 1.4, LEAVES[(math.floor(spot[2]) % 3) + 1], 1))
	end
	for index, spot in { { -2.5, 2.2 }, { -1.9, 3.9 }, { -2.5, 5.5 }, { 1.9, 2.4 }, { 2.5, 4.1 }, { 1.9, 5.6 }, { -0.7, 7.8 }, { 0.7, 7.9 }, { -1.7, 7.1 }, { 1.7, 7.0 } } do
		table.insert(parts, { Kind = "Ball", Diameter = 0.5, X = spot[1], Y = spot[2], Z = -0.55, Color = index % 2 == 0 and rgb(215, 70, 90) or FLOWERS[1] })
	end
	return parts
end

-- A heart of clipped leaves on a stem in a pot, dotted with pink roses.
local function heartParts()
	local parts = pottedParts({
		{ Kind = "Ball", Size = Vector3.new(2.2, 2.2, 1.6), X = -0.75, Y = 5.6, Color = LEAVES[2], Material = LEAFY },
		{ Kind = "Ball", Size = Vector3.new(2.2, 2.2, 1.6), X = 0.75, Y = 5.6, Color = LEAVES[2], Material = LEAFY },
		{ Kind = "Box", Size = Vector3.new(2.25, 2.25, 1.5), Y = 4.85, Turn = Vector3.new(0, 0, 45), Color = LEAVES[2], Material = LEAFY },
		{ Kind = "Box", Size = Vector3.new(0.5, 0.25, 0.4), Y = 2.4, Color = rgb(240, 150, 175) },
	})
	for _, spot in { { -1.2, 6.2 }, { -0.3, 5.9 }, { 1.1, 6.3 }, { 0.5, 5.2 }, { -0.8, 4.9 }, { 0, 4.1 } } do
		table.insert(parts, { Kind = "Ball", Diameter = 0.45, X = spot[1], Y = spot[2], Z = -0.75, Color = FLOWERS[1] })
	end
	return parts
end

-- The park's cherry tree at 0.7 of its size, with its blossom fixed in place. The invisible
-- box under the blossom drops petals.
local function cherryParts()
	local parts = {
		{ Kind = "Disc", Height = 3.5, Diameter = 0.7, Y = 1.75, Color = CHERRY_BARK, Material = Enum.Material.Wood },
		{ Kind = "Disc", Height = 2.1, Diameter = 0.32, X = 0.81, Y = 3.61, Turn = Vector3.new(0, 0, -50), Color = CHERRY_BARK, Material = Enum.Material.Wood },
		{ Kind = "Disc", Height = 2.1, Diameter = 0.32, X = -0.81, Y = 3.61, Turn = Vector3.new(0, 0, 50), Color = CHERRY_BARK, Material = Enum.Material.Wood },
		{ Kind = "Box", Size = Vector3.new(4.2, 0.5, 4.2), Y = 4, Color = BLOSSOMS[1], Transparency = 1, Petals = true },
	}
	for index, blossom in {
		{ 0.93, 4.4, 1.17, 3.2 },
		{ -0.36, 4.8, 1.56, 2.9 },
		{ -1.27, 4.3, 0.6, 3.3 },
		{ -1.52, 4.9, -0.75, 3 },
		{ -0.32, 4.4, -1.47, 3.2 },
		{ 1.02, 4.8, -1.24, 2.9 },
		{ 0, 5.6, 0, 3.4 },
	} do
		table.insert(parts, leafBall(blossom[1], blossom[2], blossom[3], blossom[4], BLOSSOMS[(index - 1) % 3 + 1]))
	end
	return parts
end

-- A round marble planter with a gold rim, golden and white flowers and little bushes.
local function goldenBedParts()
	local gold = rgb(235, 190, 80)
	local parts = {
		{ Kind = "Disc", Height = 1, Diameter = 6, Y = 0.5, Color = rgb(242, 236, 230), Material = Enum.Material.Marble },
		{ Kind = "Disc", Height = 0.15, Diameter = 6.2, Y = 1.0, Color = gold, Material = Enum.Material.Foil },
		{ Kind = "Disc", Height = 0.12, Diameter = 5.4, Y = 1.1, Color = BED, Material = LEAFY },
		leafBall(0, 1.75, 0, 1.8, LEAVES[1]),
	}
	for index = 1, 3 do
		local angle = index * 2 * math.pi / 3
		table.insert(parts, leafBall(math.cos(angle) * 1.6, 1.55, math.sin(angle) * 1.6, 1.4, LEAVES[index % 3 + 1]))
	end
	for index = 1, 12 do
		local angle = index * 2 * math.pi / 12 + 0.3
		local out = index % 2 == 0 and 2.3 or 1.1
		table.insert(parts, flower(math.cos(angle) * out, 1.35, math.sin(angle) * out, 0.75, index % 3 == 0 and FLOWERS[2] or rgb(255, 210, 80)))
	end
	return parts
end

for _, plant in {
	{ Id = "FlowerPatch", Name = "Flower Patch", Coins = 80, Charm = 2, Parts = flowerPatchParts() },
	{ Id = "TulipRow", Name = "Tulip Row", Coins = 120, Charm = 2, Parts = tulipRowParts() },
	{ Id = "RoundBush", Name = "Round Bush", Coins = 150, Charm = 2, Parts = bushParts(false) },
	{ Id = "FloweringBush", Name = "Flowering Bush", Coins = 200, Charm = 3, Parts = bushParts(true) },
	{
		Id = "PottedTopiary",
		Name = "Potted Topiary",
		Coins = 240,
		Charm = 3,
		Parts = pottedParts({ leafBall(0, 3.1, 0, 1.6, LEAVES[2], 1), leafBall(0, 5.1, 0, 2.6, LEAVES[1], 1) }),
	},
	{
		Id = "BoxHedge",
		Name = "Box Hedge",
		Coins = 300,
		Charm = 3,
		Parts = {
			{ Kind = "Box", Size = Vector3.new(6, 2.6, 1.8), Y = 1.3, Color = LEAVES[2], Material = LEAFY },
			{ Kind = "Box", Size = Vector3.new(5.8, 0.3, 1.6), Y = 2.7, Color = LEAVES[1], Material = LEAFY },
		},
	},
	{ Id = "LittleTree", Name = "Little Green Tree", Coins = 400, Charm = 4, Parts = littleTreeParts() },
	{ Id = "RoseArch", Name = "Rose Arch", Coins = 500, Charm = 4, Parts = roseArchParts() },
	{ Id = "HeartTopiary", Name = "Heart Topiary", Stars = 20, Charm = 10, Parts = heartParts() },
	{ Id = "CherryTree", Name = "Cherry Blossom Tree", Stars = 30, Charm = 12, Parts = cherryParts() },
	{ Id = "GoldenBed", Name = "Golden Flower Bed", Stars = 40, Charm = 15, Sparkles = true, Parts = goldenBedParts() },
} do
	plant.Room = "Garden"
	table.insert(Config.Items, plant)
end

function Config.GetItem(id)
	for _, item in Config.Items do
		if item.Id == id then
			return item
		end
	end
	return nil
end

function Config.IsAllowed(item, userId)
	return item.OnlyFor == nil or table.find(item.OnlyFor, userId) ~= nil
end

-- Game passes bought once with Robux. GamePassId comes from Creator Hub, and 0 means
-- it isn't on sale yet. Section groups them in the store.
Config.Passes = {
	{
		Id = "DoubleCoins",
		Name = "2x Coins",
		GamePassId = 2072444566,
		Section = "Passes",
		Detail = "Double coins from customers and deliveries, forever",
	},
	{
		Id = "VIP",
		Name = "VIP",
		GamePassId = 2072630512,
		Section = "Passes",
		Detail = "VIP tag, 2 VIP decorations, +1 Star every daily reward",
	},
	{
		Id = "StarterPack",
		Name = "Starter Pack",
		GamePassId = 2068562637,
		Section = "Packs",
		Detail = "200 coins, 15 Sugar Stars and Party Bunting",
	},
	{
		Id = "CozyPack",
		Name = "Cozy Pack",
		GamePassId = 2070589101,
		Section = "Packs",
		Detail = "Fireplace, Bookshelf and Armchair",
	},
	{
		Id = "WinterPack",
		Name = "Winter Pack",
		GamePassId = 2072654528,
		Section = "Packs",
		Detail = "Christmas Tree, Snowman and Gingerbread House",
	},
}

function Config.GetPass(id)
	for _, pass in Config.Passes do
		if pass.Id == id then
			return pass
		end
	end
	return nil
end

-- Selling a piece gives back this share of its price, in the coins or Stars it costs.
-- The Sell button needs a second tap within SellConfirmSeconds, so a stray tap never sells.
Config.SellShare = 0.5
Config.SellConfirmSeconds = 3

-- What one more copy of an item sells for, given how many are owned: the amount and
-- "Coins" or "Stars", or nil and why it can't be sold. Gifts and anything that comes
-- with a pass can't be sold, but extra pack copies bought with coins can.
function Config.SellValue(item, owned)
	if item.OnlyFor then
		return nil, "It's a gift, so it can't be sold"
	end
	if item.Pass then
		local pass = Config.GetPass(item.Pass)
		if not item.ExtraCoins then
			return nil, ("It comes with %s, so it can't be sold"):format(pass.Name)
		elseif owned <= 1 then
			return nil, ("The first one comes with the %s, so it can't be sold"):format(pass.Name)
		end
		return math.floor(item.ExtraCoins * Config.SellShare), "Coins"
	end
	if item.Stars then
		return math.floor(item.Stars * Config.SellShare), "Stars"
	end
	return math.floor(item.Coins * Config.SellShare), "Coins"
end

-- Accounts that own some game passes for free, with the pass Ids each one gets.
Config.FreePasses = {
	[7358315834] = { "VIP", "StarterPack", "CozyPack", "WinterPack" }, -- lullabybbys
}

Config.StarterPack = { Coins = 200, Stars = 15 }

-- Each box holds one kind of treat, so keep this at or above the number of recipes.
Config.HotbarSize = 5
-- Every bakery gets one free display case, placed here to start with (a Layout grid
-- entry). The last case can't be stored, so customers always have something to visit.
Config.StarterCase = { Key = "starter", Item = "SmallCase", X = 36, Z = 27, R = 0 }

-- A second, gold oven sold in the Decorate menu's Expansion tab as a luxury. Its bake
-- times are multiplied by BakeTimeScale, so 0.85 bakes 15% faster than the normal oven.
Config.LuxuryOven = {
	Name = "Luxury Oven",
	Coins = 5000,
	BakeTimeScale = 0.85,
	Detail = "A gold second oven that bakes 15% faster. Bake two batches at once!",
}

-- A storage room through a door in the back wall, bought once in the Shop. Its whiteboard
-- sells Stash Shelves and lets the owner choose which treat the Stocker puts in each
-- display case. The Stocker puts treats that don't fit in a case on the shelves, and
-- brings them out when a case has room. Once it's bought, the whiteboard also sells Sizes
-- in order, each making the room Width studs wider to the right, away from its door.
Config.Stash = {
	Name = "The Sweet Stash",
	Coins = 1000,
	Detail = "A storage room through a back door. The Stocker keeps extra treats on its shelves until your cases have room",
	Sizes = {
		{ Coins = 400, Width = 10 },
		{ Coins = 1000, Width = 10 },
	},
}

-- The outside of a bakery, changed in the popup that opens when its owner taps its sign.
-- The owner can name the bakery (up to NameLength characters, once every RenameSeconds),
-- and paint each of Parts with any of Config.Paints. Primary is the outside of the walls,
-- and Secondary the trim along their top and the sign board. Going back to the colour the
-- bakery was built in is free.
Config.Exterior = {
	NameLength = 24,
	RenameSeconds = 2,
	Parts = {
		{ Id = "Primary", Name = "Walls", Detail = "The outside of your bakery", Coins = 20 },
		{ Id = "Secondary", Name = "Trim", Detail = "The edge along the top and the sign board", Coins = 10 },
	},
}

function Config.GetExteriorPart(id)
	for _, part in Config.Exterior.Parts do
		if part.Id == id then
			return part
		end
	end
	return nil
end

-- A yard around the bakery for garden plants, bought once in the sign's popup.
Config.Garden = {
	Name = "Garden",
	Coins = 1600,
	Detail = "A yard around your bakery for luxury bushes, trees and flowers",
}

-- Bigger bakeries, bought in order from the Decorate menu's Expansion tab. Each step moves
-- the back wall Back studs further back and each side wall Side studs further out. The
-- front, with the door and sign, stays put.
Config.Expansions = {
	{ Coins = 600, Back = 8, Side = 2 },
	{ Coins = 1600, Back = 8, Side = 2 },
	{ Coins = 3600, Back = 8, Side = 2 },
}

-- Paint for the walls, the oven and each paintable piece, like a display case, bought in
-- the Decorate menu's Paint tab. A piece's first colour is free, picked when it's bought.
-- Anything can use any colour, except that the oven can't use colours with Oven = false.
-- The oven gets no yellow or shiny paint, so only the Luxury Oven ever looks gold, and the
-- Luxury Oven can't be painted.
Config.WallPaintCoins = 5
Config.OvenPaintCoins = 15
Config.PiecePaintCoins = 3
-- Paintable pieces start in this colour, unless they give their own OriginalPaint.
Config.PieceOriginalPaint = "Bubblegum"
Config.Paints = {
	{ Id = "Vanilla", Name = "Vanilla", Color = rgb(255, 240, 225) },
	{ Id = "Snow", Name = "Snow", Color = rgb(250, 250, 252) },
	{ Id = "Strawberry", Name = "Strawberry", Color = rgb(255, 190, 205) },
	{ Id = "Bubblegum", Name = "Bubblegum", Color = rgb(240, 150, 175) },
	{ Id = "Peach", Name = "Peach", Color = rgb(255, 210, 180) },
	{ Id = "Lemon", Name = "Lemon", Color = rgb(255, 240, 170), Oven = false },
	{ Id = "Mint", Name = "Mint", Color = rgb(175, 225, 205) },
	{ Id = "Sky", Name = "Sky", Color = rgb(185, 220, 245) },
	{ Id = "Lavender", Name = "Lavender", Color = rgb(215, 200, 240) },
	{ Id = "Cocoa", Name = "Cocoa", Color = rgb(150, 105, 85) },
	{ Id = "Cherry", Name = "Cherry", Color = rgb(215, 70, 90) },
	{ Id = "Brick", Name = "Brick", Color = rgb(180, 85, 70) },
	{ Id = "Sage", Name = "Sage", Color = rgb(165, 190, 150) },
	{ Id = "Denim", Name = "Denim", Color = rgb(95, 125, 170) },
	{ Id = "Charcoal", Name = "Charcoal", Color = rgb(70, 70, 80) },
}
-- What can be painted. Walls lists part names in the plot's Walls folder, and Oven lists
-- part names in its Oven model. Original is the paint it starts with.
Config.PaintTargets = {
	{ Id = "Back", Name = "Back Wall", Walls = { "BackWall" }, Original = "Vanilla", Coins = Config.WallPaintCoins },
	{ Id = "Left", Name = "Left Wall", Walls = { "LeftWall" }, Original = "Vanilla", Coins = Config.WallPaintCoins },
	{ Id = "Right", Name = "Right Wall", Walls = { "RightWall" }, Original = "Vanilla", Coins = Config.WallPaintCoins },
	{
		Id = "Front",
		Name = "Front Wall",
		Walls = { "FrontLeft", "FrontRight" },
		Original = "Vanilla",
		Coins = Config.WallPaintCoins,
	},
	{ Id = "Oven", Name = "Oven", Oven = { "Body", "Backsplash", "Hood" }, Original = "Mint", Coins = Config.OvenPaintCoins },
}

function Config.GetPaint(id)
	for _, paint in Config.Paints do
		if paint.Id == id then
			return paint
		end
	end
	return nil
end

function Config.GetPaintTarget(id)
	for _, target in Config.PaintTargets do
		if target.Id == id then
			return target
		end
	end
	return nil
end

-- True when the target can be painted this colour. Pieces use every colour.
function Config.CanPaint(target, paint)
	return not target.Oven or paint.Oven ~= false
end

-- True when some of an item's parts take paint, like a display case's cabinet and shelves.
function Config.IsPaintable(item)
	for _, spec in item.Parts do
		if spec.Paint then
			return true
		end
	end
	return false
end

-- The colour a paintable piece starts in.
function Config.OriginalPaint(item)
	return item.OriginalPaint or Config.PieceOriginalPaint
end

-- Floor tiles, laid one at a time from the Decorate menu's Paint tab. The floor is a grid
-- of squares (see Layout.TileSize), and each can be laid in any of these styles for Coins.
-- Original is the bakery's own floor, so laying it takes a tile up, for free. A style with
-- Check alternates between Color and Check from tile to tile, like a checkerboard.
-- Fill floor lays every tile at once, after asking again, and waits ConfirmSeconds for
-- the second tap.
Config.FloorFill = { ConfirmSeconds = 3 }
Config.Floors = {
	{ Id = "Original", Name = "Cream Planks", Coins = 0, Material = Enum.Material.WoodPlanks, Color = rgb(245, 226, 200) },
	{ Id = "Oak", Name = "Oak Planks", Coins = 1, Material = Enum.Material.WoodPlanks, Color = rgb(205, 155, 105) },
	{ Id = "Walnut", Name = "Walnut Planks", Coins = 1, Material = Enum.Material.WoodPlanks, Color = rgb(120, 80, 55) },
	{ Id = "Cherry", Name = "Cherry Planks", Coins = 1, Material = Enum.Material.WoodPlanks, Color = rgb(170, 90, 70) },
	{ Id = "WhiteMarble", Name = "White Marble", Coins = 2, Material = Enum.Material.Marble, Color = rgb(245, 245, 248) },
	{ Id = "PinkMarble", Name = "Pink Marble", Coins = 2, Material = Enum.Material.Marble, Color = rgb(250, 205, 215) },
	{ Id = "Slate", Name = "Grey Slate", Coins = 2, Material = Enum.Material.Slate, Color = rgb(125, 125, 135) },
	{ Id = "PinkTiles", Name = "Pink Tiles", Coins = 1, Material = Enum.Material.CeramicTiles, Color = rgb(255, 190, 205) },
	{ Id = "MintTiles", Name = "Mint Tiles", Coins = 1, Material = Enum.Material.CeramicTiles, Color = rgb(175, 225, 205) },
	{ Id = "SkyTiles", Name = "Sky Tiles", Coins = 1, Material = Enum.Material.CeramicTiles, Color = rgb(185, 220, 245) },
	{ Id = "LemonTiles", Name = "Lemon Tiles", Coins = 1, Material = Enum.Material.CeramicTiles, Color = rgb(255, 240, 170) },
	{
		Id = "LavenderTiles",
		Name = "Lavender Tiles",
		Coins = 1,
		Material = Enum.Material.CeramicTiles,
		Color = rgb(215, 200, 240),
	},
	{
		Id = "BlackCheck",
		Name = "Black & White Check",
		Coins = 2,
		Material = Enum.Material.SmoothPlastic,
		Color = rgb(45, 40, 50),
		Check = rgb(250, 250, 250),
	},
	{
		Id = "PinkCheck",
		Name = "Pink & White Check",
		Coins = 2,
		Material = Enum.Material.SmoothPlastic,
		Color = rgb(240, 150, 175),
		Check = rgb(250, 250, 250),
	},
}

function Config.GetFloor(id)
	for _, floor in Config.Floors do
		if floor.Id == id then
			return floor
		end
	end
	return nil
end

-- The colour of tile i, j in a floor style, so a checkerboard alternates.
function Config.TileColor(floor, i, j)
	return floor.Check and (i + j) % 2 == 1 and floor.Check or floor.Color
end

-- Delivery board: one order per tier at a time. Pay is the treats' sale price times PayScale.
Config.DeliveryTiers = {
	{ Name = "Small Order", Min = 1, Max = 2, PayScale = 1.5, Stars = 0, Cooldown = 15 },
	{ Name = "Party Order", Min = 3, Max = 5, PayScale = 1.8, Stars = 1, Cooldown = 120 },
	{ Name = "Big Catering Order", Min = 6, Max = 10, PayScale = 2.2, Stars = 3, Cooldown = 300 },
}

-- Sugar Stars
Config.StartingStars = 5
Config.FinishBakeStars = 1
Config.NewOrderStars = 1

-- Packs bought with Robux. ProductId comes from Creator Hub, and 0 means it isn't
-- on sale yet. Prices are set in Creator Hub, and the store reads them from Roblox.
-- Coin packs scale with the bakery: each gives about Minutes of sales at the best recipe
-- the player knows, and never less than Floor (see Config.ProductAmount).
Config.Products = {
	{ Name = "Coin Bag", ProductId = 3728575847, Currency = "Coins", Minutes = 20, Floor = 100 },
	{ Name = "Coin Sack", ProductId = 3728575849, Currency = "Coins", Minutes = 75, Floor = 400 },
	{ Name = "Coin Chest", ProductId = 3728575852, Currency = "Coins", Minutes = 240, Floor = 1200 },
	{ Name = "Star Pouch", ProductId = 3728575854, Currency = "Stars", Amount = 10 },
	{ Name = "Star Jar", ProductId = 3728575857, Currency = "Stars", Amount = 30 },
	{ Name = "Star Chest", ProductId = 3728575858, Currency = "Stars", Amount = 100 },
	-- Amount is minutes of double coins. Buying again adds time.
	{ Name = "2x Boost", ProductId = 3728575863, Currency = "Boost", Amount = 15 },
}

-- A player's first coin or Star pack pays Multiplier times as much, once ever.
Config.FirstPurchaseBonus = { Multiplier = 2 }

-- About how many coins a bakery makes a minute, from the best recipe it knows: one sale
-- every Config.CustomerInterval seconds, before Charm, boosts and passes.
function Config.CoinsPerMinute(recipesUnlocked)
	local recipe = Config.Recipes[math.clamp(recipesUnlocked, 1, #Config.Recipes)]
	return recipe.Price * 60 / Config.CustomerInterval
end

-- Rounds a pack's amount to a tidy number: tens under 1,000, fifties up to 10,000, then hundreds.
local function tidy(amount)
	local step = amount < 1000 and 10 or amount < 10000 and 50 or 100
	return math.floor(amount / step + 0.5) * step
end

-- How much a product gives: coins, Sugar Stars, or minutes of 2x Boost. The server pays
-- this and the store shows it, so they always match. firstBonus doubles coins and Stars.
function Config.ProductAmount(product, recipesUnlocked, firstBonus)
	local amount = product.Amount
	if product.Minutes then
		amount = math.max(product.Floor, tidy(product.Minutes * Config.CoinsPerMinute(recipesUnlocked)))
	end
	if firstBonus and product.Currency ~= "Boost" then
		amount *= Config.FirstPurchaseBonus.Multiplier
	end
	return amount
end

-- The guided quests a new player follows, one at a time, shown on a card at the top of the
-- screen. Kind is what counts: Bake (starting a batch), Stock (filling a case), Checkout
-- (tapping E at the register), Sell, Crate (unpacking the free ingredient crate), Grocery
-- (buying at the grocery store), Upgrade (a Shop upgrade), Decorate (placing a newly
-- bought piece), Ship (packing a delivery) and Level (Target is the Bakery Level to reach).
-- Rewards aren't raised by passes or boosts. Open names the menu the card's "Show me" opens.
Config.StarterQuests = {
	{ Kind = "Bake", Target = 1, Text = "Bake a batch of cookies at the oven", Coins = 10 },
	{ Kind = "Stock", Target = 1, Text = "Put your treats in a display case", Coins = 10 },
	{ Kind = "Checkout", Target = 1, Text = "Check out a customer: tap E at the register", Coins = 15 },
	{ Kind = "Sell", Target = 5, Text = "Sell 5 treats", Coins = 20, Stars = 1 },
	{ Kind = "Crate", Target = 1, Text = "Unpack the ingredient crate outside your door", Coins = 10 },
	{ Kind = "Grocery", Target = 1, Text = "Buy ingredients at the grocery store on the square", Coins = 15 },
	{ Kind = "Upgrade", Target = 1, Text = "Buy an upgrade in the Shop", Coins = 25, Open = "Shop" },
	{ Kind = "Decorate", Target = 1, Text = "Buy and place a decoration", Stars = 2, Open = "Decorate" },
	{ Kind = "Ship", Target = 1, Text = "Pack a delivery order", Stars = 3 },
	{ Kind = "Level", Target = 2, Text = "Reach Bakery Level 2", Stars = 5 },
}

-- "10 coins", "2 Sugar Stars" or "20 coins + 1 Sugar Star".
function Config.QuestRewardText(quest)
	local parts = {}
	if quest.Coins then
		table.insert(parts, Config.CoinText(quest.Coins))
	end
	if quest.Stars then
		table.insert(parts, quest.Stars == 1 and "1 Sugar Star" or quest.Stars .. " Sugar Stars")
	end
	return table.concat(parts, " + ")
end

-- Daily reward streak (each day starts at midnight US Eastern time). Missing a day starts again at day 1.
Config.DailyRewards = {
	{ Coins = 20 },
	{ Coins = 40 },
	{ Coins = 60 },
	{ Coins = 80 },
	{ Coins = 100 },
	{ Coins = 120 },
	{ Stars = 5 },
}
Config.VipDailyStars = 1

-- Daily goals: DailyCount different kinds are picked each day. Each pays coins (the best
-- unlocked recipe's price times CoinsPerPrice) plus Stars.
Config.Goals = {
	DailyCount = 3,
	CoinsPerPrice = 30,
	Stars = 1,
	Kinds = {
		{ Id = "Sell", Min = 15, Max = 30 },
		{ Id = "SellRecipe", Min = 4, Max = 10 },
		{ Id = "Ship", Min = 2, Max = 4 },
		{ Id = "Bake", Min = 4, Max = 8 },
	},
}

function Config.GetGoalKind(id)
	for _, kind in Config.Goals.Kinds do
		if kind.Id == id then
			return kind
		end
	end
	return nil
end

function Config.DescribeGoal(goal)
	if goal.Kind == "Sell" then
		return ("Sell %d treats"):format(goal.Target)
	elseif goal.Kind == "SellRecipe" then
		return ("Sell %d %ss"):format(goal.Target, Config.Recipes[goal.Recipe].Name)
	elseif goal.Kind == "Ship" then
		return ("Ship %d deliveries"):format(goal.Target)
	end
	return ("Bake %d batches"):format(goal.Target)
end

-- Customers keep buying from your cases while you're away, for up to this long.
Config.OfflineMaxSeconds = 8 * 60 * 60

-- Customers. On average one arrives every CustomerInterval seconds, sped up by Charm and
-- boosts, but never more often than every CustomerMinInterval.
Config.CustomerInterval = 18
Config.CustomerMinInterval = 3
-- Charm speeds customers up by at most Max (0.5 is 50% faster). Charm of Half gets half of
-- that, and each piece after that helps a little less.
Config.CharmSpeed = { Max = 0.5, Half = 12 }
Config.CustomerSpeed = 8
Config.BrowseTime = 1.5
-- After paying, a customer sits at a random free seat for SitTime seconds before leaving,
-- if the bakery has one. Pieces with Seats, like the cafe table, can be sat on. Each seat
-- gives the top of the seat (At), the way the sitter faces (Look) and the floor spot they
-- step in from (From), relative to the piece like its Parts.
Config.SitTime = { 30, 60 }
-- Golden customers wear a crown, pay PayScale times the price, and sometimes tip a Star.
Config.GoldenCustomer = { Chance = 1 / 12, PayScale = 3, StarChance = 1 / 3 }
-- Customers arrive at random. Each wait is the usual interval times a factor from one of
-- these kinds, picked by Weight. Sometimes friends come together: Groups gives the chance
-- of a group of each size. Waits are evened out so the average still matches the interval.
Config.CustomerGap = {
	Kinds = {
		-- Right behind the last customer.
		{ Weight = 15, Factor = { 0.15, 0.4 } },
		{ Weight = 65, Factor = { 0.5, 1.5 } },
		-- A quiet spell.
		{ Weight = 20, Factor = { 2, 4 } },
	},
	Groups = { [2] = 0.12, [3] = 0.03 },
}

-- Boosts. Each adds its Rush to how fast customers come: 0.5 is 50% more customers. They
-- add together.
-- A Bake Sale is free once every Cooldown seconds. For Duration seconds, customers pay
-- Discount less (0.25 is 25% off). Deliveries and offline sales aren't discounted.
Config.BakeSale = { Duration = 120, Cooldown = 60 * 60, Discount = 0.25, Rush = 0.5 }
-- Bakery Buzz costs Stars for Minutes of customers. Buying again adds more time.
Config.Buzz = { Stars = 3, Minutes = 5, Rush = 1 }
-- The 2x Boost product also brings this many more customers while it lasts.
Config.BoostRush = 1
-- A stand outside the door gives a stack of Stack flyers, and the next stack is ready
-- Restock seconds after taking one. Townsfolk within Reach studs of the owner take one and
-- head to the bakery, at most one every Gap seconds.
Config.Flyers = { Stack = 5, Restock = 180, Reach = 8, Gap = 1 }
-- A customer who gets the treat they wanted tips a random share of its price, from Min to Max.
Config.WantedTip = { Min = 0, Max = 0.25 }

-- Bake Together. Anyone can ask at another bakery's door, and the owner says yes or no.
-- A bakery takes up to Max co-bakers. Co-bakers bake with the owner's ingredients, carry
-- their own tray, and get paid for the deliveries they pack. For every customer sale, the
-- owner gets OwnerBonus more for each active co-baker, and each active co-baker gets Share
-- of the price as new coins. Active means they did something there in the last
-- ActiveSeconds. A player waits AskCooldown seconds between asks, and a request closes
-- after AnswerSeconds.
-- Opening new restaurants. A restaurant at the top Bakery Level with Employees employees
-- can open a new one, which starts over. Every restaurant after the first gets
-- CustomerBonus more customers, like a boost that never ends.
Config.Restaurants = { CustomerBonus = 0.2, Employees = 2 }
Config.CoBake = { Max = 3, Share = 0.25, OwnerBonus = 0.1, ActiveSeconds = 120, AskCooldown = 30, AnswerSeconds = 20 }
-- Coins go up by PerFriend for each Roblox friend in the same town, up to Max.
Config.FriendBoost = { PerFriend = 0.1, Max = 0.3 }
-- A friend's first visit through an invite gives both players Stars. Each player is
-- rewarded for at most MaxRewards friends.
Config.Referral = { Stars = 10, MaxRewards = 10 }

-- Townsfolk stroll around the plaza, and customers are townsfolk who head into a bakery.
-- People walk in from the edge of town, visit a few spots, then walk out again. The crowd
-- is Base people plus PerBakery for each owned bakery, up to Max. Each walks at
-- CustomerSpeed times a random Speed factor and pauses for StopTime seconds at each stop.
Config.Townsfolk = {
	Base = 6,
	PerBakery = 2,
	Max = 16,
	Stops = { 2, 5 },
	StopsAfterShopping = { 1, 3 },
	StopTime = { 2, 8 },
	Speed = { 0.8, 1.15 },
	ArrivalGap = { 2, 6 },
}

Config.AutosaveInterval = 60

Config.Sounds = {
	Coin = "rbxassetid://135483737426662",
	Ding = "rbxassetid://114005773348535",
}

return Config
