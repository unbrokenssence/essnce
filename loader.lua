--who will shitpasting this?
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local MarketplaceService = game:GetService("MarketplaceService")
local HttpService = game:GetService("HttpService")
local LocalPlayer = Players.LocalPlayer
while not LocalPlayer do
	task.wait()
	LocalPlayer = Players.LocalPlayer
end
local Config = {
	BrandName = "essnce",
	BrandVersion = "1.0",
	LogoColor = Color3.fromRGB(0, 108, 255),
	SubText = "Free",
	GameName = "deagle duels",
	GameVersion = "1.2",
	CustomGameIcon = "https://raw.githubusercontent.com/Essluau/icons/refs/heads/main/IMG_6995.webp",
	GameIconFileName = "essnce_deagle_duels_icon.webp",
	ScriptUrl = "https://raw.githubusercontent.com/unbrokenssence/essnce/refs/heads/main/source.lua",
	ConfigFileName = "essnce_loader_cfg.json",
	ButtonText = "Select",
	InjectButtonText = "Inject",
	WarningTitle = "Compatibility notice",
	WarningText = "This script will perform poorly on external executors and will not render some drawing elements on Delta.",
	TelegramLink = "https://t.me/unbrokenssence",
	ToggleKey = Enum.KeyCode.RightShift,
	SkipLoader = false,
	AutoCloseOnLoad = true,
	CompactMode = false,
}
local function loadSavedSettings()
	if typeof(isfile) == "function" and typeof(readfile) == "function" then
		local ok, data = pcall(function()
			if isfile(Config.ConfigFileName) then
				return HttpService:JSONDecode(readfile(Config.ConfigFileName))
			end
			return nil
		end)
		if ok and type(data) == "table" then
			if type(data.SkipLoader) == "boolean" then
				Config.SkipLoader = data.SkipLoader
			end
			if type(data.AutoCloseOnLoad) == "boolean" then
				Config.AutoCloseOnLoad = data.AutoCloseOnLoad
			end
			if type(data.CompactMode) == "boolean" then
				Config.CompactMode = data.CompactMode
			end
		end
	end
end
local function saveSettings()
	if typeof(writefile) == "function" then
		pcall(function()
			local payload = HttpService:JSONEncode({
				SkipLoader = Config.SkipLoader,
				AutoCloseOnLoad = Config.AutoCloseOnLoad,
				CompactMode = Config.CompactMode,
			})
			writefile(Config.ConfigFileName, payload)
		end)
	end
end
local function executeMainScript(): (boolean, string?)
	local ok, err = pcall(function()
		local source = game:HttpGet(Config.ScriptUrl)
		local fn, loadErr = loadstring(source)
		if not fn then
			error(loadErr or "Failed to compile script")
		end
		fn()
	end)
	return ok, err
end
loadSavedSettings()
if Config.SkipLoader then
	local ok, err = executeMainScript()
	if not ok then
		warn("[essnce] Auto-inject failed:", err)
	else
		return
	end
end
local Theme = {
	Background = Color3.fromRGB(10, 10, 10),
	Surface = Color3.fromRGB(18, 18, 18),
	SurfaceDark = Color3.fromRGB(16, 16, 16),
	Element = Color3.fromRGB(24, 24, 24),
	ElementHover = Color3.fromRGB(34, 34, 34),
	Pill = Color3.fromRGB(28, 28, 28),
	Stroke = Color3.fromRGB(36, 36, 36),
	StrokeLight = Color3.fromRGB(48, 48, 48),
	TextPrimary = Color3.fromRGB(248, 248, 248),
	TextSecondary = Color3.fromRGB(128, 128, 128),
	TextMuted = Color3.fromRGB(145, 145, 145),
	TextPill = Color3.fromRGB(218, 218, 218),
	IconDefault = Color3.fromRGB(136, 136, 136),
	IconHover = Color3.fromRGB(245, 245, 245),
	White = Color3.fromRGB(255, 255, 255),
	WhiteHover = Color3.fromRGB(230, 230, 230),
	WhitePressed = Color3.fromRGB(212, 212, 212),
	Black = Color3.fromRGB(10, 10, 10),
}
local LucideIcons: { [string]: { any } } = {
	send = { 16898613699, { 48, 48 }, { 967, 857 } },
	settings = { 16898613777, { 48, 48 }, { 771, 257 } },
	minus = { 16898613613, { 48, 48 }, { 771, 196 } },
	x = { 16898613869, { 48, 48 }, { 869, 906 } },
	["log-out"] = { 16898613509, { 48, 48 }, { 820, 955 } },
	["mouse-pointer"] = { 16898613613, { 48, 48 }, { 612, 869 } },
	["chevron-left"] = { 16898612819, { 48, 48 }, { 404, 967 } },
	["alert-triangle"] = { 16898612629, { 48, 48 }, { 771, 98 } },
}
local function createLucideIcon(iconName: string, size: number, color: Color3, parent: Instance): ImageLabel
	local data = LucideIcons[iconName]
	local img = Instance.new("ImageLabel")
	img.Name = iconName
	img.Size = UDim2.fromOffset(size, size)
	img.BackgroundTransparency = 1
	img.ImageColor3 = color
	img.ScaleType = Enum.ScaleType.Fit
	if data then
		img.Image = "rbxassetid://" .. tostring(data[1])
		img.ImageRectSize = Vector2.new(data[2][1], data[2][2])
		img.ImageRectOffset = Vector2.new(data[3][1], data[3][2])
	end
	img.Parent = parent
	return img
end
local FontBold = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Bold)
local FontSemiBold = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.SemiBold)
local FontMedium = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Medium)
local FontRegular = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Regular)
local function getGuiParent(): Instance
	if typeof(gethui) == "function" then
		local ok, res = pcall(gethui)
		if ok and res then
			return res
		end
	end
	local ok, coreGui = pcall(function()
		return game:GetService("CoreGui")
	end)
	if ok and coreGui then
		return coreGui
	end
	return LocalPlayer:WaitForChild("PlayerGui")
end
local function tween(obj: Instance, time: number, props: { [string]: any }, style: Enum.EasingStyle?, dir: Enum.EasingDirection?)
	local info = TweenInfo.new(time, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out)
	local t = TweenService:Create(obj, info, props)
	t:Play()
	return t
end
local function addCorner(parent: Instance, radius: number, scale: number?)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(scale or 0, radius)
	corner.Parent = parent
	return corner
end
local function addStroke(parent: Instance, color: Color3, thickness: number, transparency: number?)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color
	stroke.Thickness = thickness
	stroke.Transparency = transparency or 0
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = parent
	return stroke
end
local function loadCustomImage(url: string, fileName: string): string?
	if url == "" then
		return nil
	end
	if string.sub(url, 1, 13) == "rbxassetid://" or string.sub(url, 1, 10) == "rbxthumb://" then
		return url
	end
	if typeof(getcustomasset) == "function" and typeof(writefile) == "function" then
		local ok, asset = pcall(function()
			local body = game:HttpGet(url)
			if body and #body > 0 then
				writefile(fileName, body)
				return getcustomasset(fileName)
			end
			return nil
		end)
		if ok and asset then
			return asset
		end
	end
	return nil
end
local guiParent = getGuiParent()
local oldGui = guiParent:FindFirstChild("EssnceLoaderUI")
if oldGui then
	oldGui:Destroy()
end
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "EssnceLoaderUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent = guiParent
local Container = Instance.new("CanvasGroup")
Container.Name = "Container"
Container.AnchorPoint = Vector2.new(0.5, 0.5)
Container.Position = UDim2.fromScale(0.5, 0.5)
Container.Size = UDim2.fromOffset(428, 300)
Container.BackgroundTransparency = 1
Container.GroupTransparency = 1
Container.Parent = ScreenGui
local targetScale = Config.CompactMode and 0.82 or 1
local MainScale = Instance.new("UIScale")
MainScale.Scale = targetScale * 0.93
MainScale.Parent = Container
local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.new(1, -4, 1, -4)
Main.Position = UDim2.fromOffset(2, 2)
Main.BackgroundColor3 = Theme.Background
Main.BorderSizePixel = 0
Main.Parent = Container
addCorner(Main, 18)
addStroke(Main, Theme.Stroke, 1, 0.15)
local Toast = Instance.new("TextLabel")
Toast.Name = "Toast"
Toast.AnchorPoint = Vector2.new(0.5, 1)
Toast.Position = UDim2.new(0.5, 0, 1, -10)
Toast.Size = UDim2.fromOffset(220, 26)
Toast.BackgroundColor3 = Theme.Element
Toast.BackgroundTransparency = 1
Toast.TextColor3 = Theme.TextPrimary
Toast.TextTransparency = 1
Toast.FontFace = FontMedium
Toast.TextSize = 12
Toast.Text = ""
Toast.ZIndex = 30
Toast.Parent = Main
addCorner(Toast, 8)
local toastStroke = addStroke(Toast, Theme.StrokeLight, 1, 1)
local toastToken = 0
local function showToast(msg: string)
	toastToken += 1
	local current = toastToken
	Toast.Text = msg
	tween(Toast, 0.2, { BackgroundTransparency = 0.05, TextTransparency = 0 })
	tween(toastStroke, 0.2, { Transparency = 0 })
	task.delay(2, function()
		if toastToken == current then
			tween(Toast, 0.25, { BackgroundTransparency = 1, TextTransparency = 1 })
			tween(toastStroke, 0.25, { Transparency = 1 })
		end
	end)
end
local Header = Instance.new("Frame")
Header.Name = "Header"
Header.Size = UDim2.new(1, -44, 0, 38)
Header.Position = UDim2.fromOffset(22, 18)
Header.BackgroundTransparency = 1
Header.Parent = Main
local BrandGroup = Instance.new("Frame")
BrandGroup.Size = UDim2.new(0.62, 0, 1, 0)
BrandGroup.BackgroundTransparency = 1
BrandGroup.Parent = Header
local brandLayout = Instance.new("UIListLayout")
brandLayout.SortOrder = Enum.SortOrder.LayoutOrder
brandLayout.FillDirection = Enum.FillDirection.Horizontal
brandLayout.VerticalAlignment = Enum.VerticalAlignment.Center
brandLayout.Padding = UDim.new(0, 8)
brandLayout.Parent = BrandGroup
local LogoIcon = Instance.new("Frame")
LogoIcon.Name = "LogoIcon"
LogoIcon.LayoutOrder = 1
LogoIcon.Size = UDim2.fromOffset(25, 22)
LogoIcon.BackgroundTransparency = 1
LogoIcon.Parent = BrandGroup
local function makeLogoBar(x: number, y: number, w: number, h: number, rot: number?)
	local bar = Instance.new("Frame")
	bar.Position = UDim2.fromOffset(x, y)
	bar.Size = UDim2.fromOffset(w, h)
	bar.Rotation = rot or 0
	bar.BackgroundColor3 = Config.LogoColor
	bar.BorderSizePixel = 0
	bar.Parent = LogoIcon
	addCorner(bar, 1)
end
makeLogoBar(5, 2, 19, 4, 0)
makeLogoBar(3, 9, 16, 4, 0)
makeLogoBar(1, 16, 19, 4, 0)
makeLogoBar(3, 2, 4, 18, 12)
local BrandLabel = Instance.new("TextLabel")
BrandLabel.LayoutOrder = 2
BrandLabel.AutomaticSize = Enum.AutomaticSize.X
BrandLabel.Size = UDim2.fromOffset(0, 26)
BrandLabel.BackgroundTransparency = 1
BrandLabel.FontFace = FontBold
BrandLabel.TextSize = 25
BrandLabel.TextColor3 = Theme.White
BrandLabel.Text = Config.BrandName
BrandLabel.Parent = BrandGroup
local VersionLabel = Instance.new("TextLabel")
VersionLabel.LayoutOrder = 3
VersionLabel.AutomaticSize = Enum.AutomaticSize.X
VersionLabel.Size = UDim2.fromOffset(0, 22)
VersionLabel.BackgroundTransparency = 1
VersionLabel.FontFace = FontRegular
VersionLabel.TextSize = 13
VersionLabel.TextColor3 = Theme.TextSecondary
VersionLabel.TextYAlignment = Enum.TextYAlignment.Bottom
VersionLabel.Text = Config.BrandVersion
VersionLabel.Parent = BrandGroup
local Controls = Instance.new("Frame")
Controls.AnchorPoint = Vector2.new(1, 0)
Controls.Position = UDim2.new(1, 4, 0, -2)
Controls.Size = UDim2.fromOffset(124, 28)
Controls.BackgroundTransparency = 1
Controls.Parent = Header
local controlsLayout = Instance.new("UIListLayout")
controlsLayout.SortOrder = Enum.SortOrder.LayoutOrder
controlsLayout.FillDirection = Enum.FillDirection.Horizontal
controlsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
controlsLayout.VerticalAlignment = Enum.VerticalAlignment.Center
controlsLayout.Padding = UDim.new(0, 6)
controlsLayout.Parent = Controls
local currentPage: "home" | "settings" | "inject" = "home"
local function createHeaderButton(name: string, order: number, iconName: string)
	local btn = Instance.new("TextButton")
	btn.Name = name
	btn.LayoutOrder = order
	btn.Size = UDim2.fromOffset(26, 26)
	btn.BackgroundColor3 = Theme.Element
	btn.BackgroundTransparency = 1
	btn.Text = ""
	btn.AutoButtonColor = false
	btn.Parent = Controls
	addCorner(btn, 7)
	local icon = createLucideIcon(iconName, 16, Theme.IconDefault, btn)
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.Position = UDim2.fromScale(0.5, 0.5)
	btn.MouseEnter:Connect(function()
		tween(btn, 0.15, { BackgroundTransparency = 0.25 })
		tween(icon, 0.15, { ImageColor3 = Theme.IconHover })
	end)
	btn.MouseLeave:Connect(function()
		tween(btn, 0.15, { BackgroundTransparency = 1 })
		if name == "Settings" and currentPage == "settings" then
			tween(icon, 0.15, { ImageColor3 = Theme.IconHover })
		else
			tween(icon, 0.15, { ImageColor3 = Theme.IconDefault })
		end
	end)
	return btn, icon
end
local TelegramBtn = createHeaderButton("Telegram", 1, "send")
local SettingsBtn, SettingsIcon = createHeaderButton("Settings", 2, "settings")
local MinimizeBtn = createHeaderButton("Minimize", 3, "minus")
local CloseBtn = createHeaderButton("Close", 4, "x")
local PagesHolder = Instance.new("Frame")
PagesHolder.Name = "PagesHolder"
PagesHolder.Position = UDim2.fromOffset(0, 62)
PagesHolder.Size = UDim2.new(1, 0, 1, -62)
PagesHolder.BackgroundTransparency = 1
PagesHolder.ClipsDescendants = true
PagesHolder.Parent = Main
local HomeView = Instance.new("CanvasGroup")
HomeView.Name = "HomeView"
HomeView.Position = UDim2.fromOffset(0, 0)
HomeView.Size = UDim2.fromScale(1, 1)
HomeView.BackgroundTransparency = 1
HomeView.GroupTransparency = 0
HomeView.Visible = true
HomeView.Parent = PagesHolder
local UserCard = Instance.new("Frame")
UserCard.Name = "UserCard"
UserCard.Size = UDim2.new(1, -44, 0, 82)
UserCard.Position = UDim2.fromOffset(22, 12)
UserCard.BackgroundColor3 = Theme.Surface
UserCard.BorderSizePixel = 0
UserCard.Parent = HomeView
addCorner(UserCard, 16)
local Avatar = Instance.new("ImageLabel")
Avatar.Name = "Avatar"
Avatar.AnchorPoint = Vector2.new(0, 0.5)
Avatar.Position = UDim2.new(0, 16, 0.5, 0)
Avatar.Size = UDim2.fromOffset(50, 50)
Avatar.BackgroundColor3 = Theme.Pill
Avatar.ScaleType = Enum.ScaleType.Crop
Avatar.Image = ("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150"):format(LocalPlayer.UserId)
Avatar.Parent = UserCard
addCorner(Avatar, 0, 1)
local UsernameLabel = Instance.new("TextLabel")
UsernameLabel.Position = UDim2.fromOffset(80, 19)
UsernameLabel.Size = UDim2.new(1, -136, 0, 22)
UsernameLabel.BackgroundTransparency = 1
UsernameLabel.FontFace = FontSemiBold
UsernameLabel.TextSize = 17
UsernameLabel.TextXAlignment = Enum.TextXAlignment.Left
UsernameLabel.TextTruncate = Enum.TextTruncate.AtEnd
UsernameLabel.TextColor3 = Theme.TextPrimary
UsernameLabel.Text = LocalPlayer.Name
UsernameLabel.Parent = UserCard
local SubLabel = Instance.new("TextLabel")
SubLabel.Position = UDim2.fromOffset(80, 43)
SubLabel.Size = UDim2.new(1, -136, 0, 18)
SubLabel.BackgroundTransparency = 1
SubLabel.FontFace = FontRegular
SubLabel.TextSize = 13
SubLabel.TextXAlignment = Enum.TextXAlignment.Left
SubLabel.TextColor3 = Theme.TextSecondary
SubLabel.Text = Config.SubText
SubLabel.Parent = UserCard
local LogoutBtn = Instance.new("TextButton")
LogoutBtn.Name = "LogoutBtn"
LogoutBtn.AnchorPoint = Vector2.new(1, 0.5)
LogoutBtn.Position = UDim2.new(1, -14, 0.5, 0)
LogoutBtn.Size = UDim2.fromOffset(32, 32)
LogoutBtn.BackgroundColor3 = Theme.Pill
LogoutBtn.BackgroundTransparency = 1
LogoutBtn.Text = ""
LogoutBtn.AutoButtonColor = false
LogoutBtn.Parent = UserCard
addCorner(LogoutBtn, 8)
local logoutIcon = createLucideIcon("log-out", 18, Theme.IconDefault, LogoutBtn)
logoutIcon.AnchorPoint = Vector2.new(0.5, 0.5)
logoutIcon.Position = UDim2.fromScale(0.5, 0.5)
LogoutBtn.MouseEnter:Connect(function()
	tween(LogoutBtn, 0.15, { BackgroundTransparency = 0.25 })
	tween(logoutIcon, 0.15, { ImageColor3 = Theme.IconHover })
end)
LogoutBtn.MouseLeave:Connect(function()
	tween(LogoutBtn, 0.15, { BackgroundTransparency = 1 })
	tween(logoutIcon, 0.15, { ImageColor3 = Theme.IconDefault })
end)
local GameCard = Instance.new("Frame")
GameCard.Name = "GameCard"
GameCard.Size = UDim2.new(1, -44, 0, 102)
GameCard.Position = UDim2.fromOffset(22, 108)
GameCard.BackgroundColor3 = Theme.Surface
GameCard.BorderSizePixel = 0
GameCard.ClipsDescendants = true
GameCard.Parent = HomeView
addCorner(GameCard, 16)
local GameIcon = Instance.new("ImageLabel")
GameIcon.Name = "GameIcon"
GameIcon.AnchorPoint = Vector2.new(0, 0.5)
GameIcon.Position = UDim2.new(0, 16, 0.5, 0)
GameIcon.Size = UDim2.fromOffset(68, 68)
GameIcon.BackgroundColor3 = Theme.Pill
GameIcon.ScaleType = Enum.ScaleType.Crop
GameIcon.Parent = GameCard
addCorner(GameIcon, 14)
task.spawn(function()
	local customAsset = loadCustomImage(Config.CustomGameIcon, Config.GameIconFileName)
	if customAsset then
		GameIcon.Image = customAsset
	elseif game.GameId > 0 then
		GameIcon.Image = ("rbxthumb://type=GameIcon&id=%d&w=150&h=150"):format(game.GameId)
	elseif game.PlaceId > 0 then
		GameIcon.Image = ("rbxthumb://type=Asset&id=%d&w=150&h=150"):format(game.PlaceId)
	end
end)
local GameTitle = Instance.new("TextLabel")
GameTitle.Position = UDim2.fromOffset(98, 21)
GameTitle.Size = UDim2.new(1, -230, 0, 22)
GameTitle.BackgroundTransparency = 1
GameTitle.FontFace = FontSemiBold
GameTitle.TextSize = 18
GameTitle.TextXAlignment = Enum.TextXAlignment.Left
GameTitle.TextTruncate = Enum.TextTruncate.AtEnd
GameTitle.TextColor3 = Theme.TextPrimary
GameTitle.Text = Config.GameName or "Roblox"
GameTitle.Parent = GameCard
if not Config.GameName and game.PlaceId > 0 then
	task.spawn(function()
		local ok, info = pcall(function()
			return MarketplaceService:GetProductInfo(game.PlaceId)
		end)
		if ok and info and info.Name then
			GameTitle.Text = info.Name
		end
	end)
end
local VersionPill = Instance.new("Frame")
VersionPill.Position = UDim2.fromOffset(98, 50)
VersionPill.Size = UDim2.fromOffset(44, 24)
VersionPill.BackgroundColor3 = Theme.Pill
VersionPill.BorderSizePixel = 0
VersionPill.Parent = GameCard
addCorner(VersionPill, 7)
local VersionPillText = Instance.new("TextLabel")
VersionPillText.Size = UDim2.fromScale(1, 1)
VersionPillText.BackgroundTransparency = 1
VersionPillText.FontFace = FontMedium
VersionPillText.TextSize = 12
VersionPillText.TextColor3 = Theme.TextPill
VersionPillText.Text = Config.GameVersion
VersionPillText.Parent = VersionPill
local SelectBtn = Instance.new("TextButton")
SelectBtn.Name = "SelectBtn"
SelectBtn.AnchorPoint = Vector2.new(1, 0.5)
SelectBtn.Position = UDim2.new(1, -16, 0.5, 0)
SelectBtn.Size = UDim2.fromOffset(118, 38)
SelectBtn.BackgroundColor3 = Theme.White
SelectBtn.AutoButtonColor = false
SelectBtn.Text = ""
SelectBtn.Parent = GameCard
addCorner(SelectBtn, 11)
local btnContent = Instance.new("Frame")
btnContent.Size = UDim2.fromScale(1, 1)
btnContent.BackgroundTransparency = 1
btnContent.Parent = SelectBtn
local btnLayout = Instance.new("UIListLayout")
btnLayout.SortOrder = Enum.SortOrder.LayoutOrder
btnLayout.FillDirection = Enum.FillDirection.Horizontal
btnLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
btnLayout.VerticalAlignment = Enum.VerticalAlignment.Center
btnLayout.Padding = UDim.new(0, 6)
btnLayout.Parent = btnContent
local cursorIcon = createLucideIcon("mouse-pointer", 15, Theme.Black, btnContent)
cursorIcon.LayoutOrder = 1
local SelectLabel = Instance.new("TextLabel")
SelectLabel.LayoutOrder = 2
SelectLabel.AutomaticSize = Enum.AutomaticSize.X
SelectLabel.Size = UDim2.fromOffset(0, 20)
SelectLabel.BackgroundTransparency = 1
SelectLabel.FontFace = FontSemiBold
SelectLabel.TextSize = 15
SelectLabel.TextColor3 = Theme.Black
SelectLabel.Text = Config.ButtonText
SelectLabel.Parent = btnContent
local InjectView = Instance.new("CanvasGroup")
InjectView.Name = "InjectView"
InjectView.Position = UDim2.fromOffset(26, 0)
InjectView.Size = UDim2.fromScale(1, 1)
InjectView.BackgroundTransparency = 1
InjectView.GroupTransparency = 1
InjectView.Visible = false
InjectView.Parent = PagesHolder
local InjectBackBtn = Instance.new("TextButton")
InjectBackBtn.Name = "InjectBackBtn"
InjectBackBtn.Position = UDim2.fromOffset(22, 4)
InjectBackBtn.Size = UDim2.fromOffset(32, 32)
InjectBackBtn.BackgroundColor3 = Theme.Element
InjectBackBtn.Text = ""
InjectBackBtn.AutoButtonColor = false
InjectBackBtn.Parent = InjectView
addCorner(InjectBackBtn, 10)
local injectBackIcon = createLucideIcon("chevron-left", 16, Color3.fromRGB(165, 165, 165), InjectBackBtn)
injectBackIcon.AnchorPoint = Vector2.new(0.5, 0.5)
injectBackIcon.Position = UDim2.fromScale(0.5, 0.5)
InjectBackBtn.MouseEnter:Connect(function()
	tween(InjectBackBtn, 0.15, { BackgroundColor3 = Theme.ElementHover })
	tween(injectBackIcon, 0.15, { ImageColor3 = Theme.IconHover })
end)
InjectBackBtn.MouseLeave:Connect(function()
	tween(InjectBackBtn, 0.15, { BackgroundColor3 = Theme.Element })
	tween(injectBackIcon, 0.15, { ImageColor3 = Color3.fromRGB(165, 165, 165) })
end)
local InjectTitle = Instance.new("TextLabel")
InjectTitle.Position = UDim2.fromOffset(66, 4)
InjectTitle.Size = UDim2.new(1, -88, 0, 32)
InjectTitle.BackgroundTransparency = 1
InjectTitle.FontFace = FontSemiBold
InjectTitle.TextSize = 20
InjectTitle.TextXAlignment = Enum.TextXAlignment.Left
InjectTitle.TextColor3 = Theme.White
InjectTitle.Text = Config.GameName or "Notice"
InjectTitle.Parent = InjectView
local NoticeCard = Instance.new("Frame")
NoticeCard.Name = "NoticeCard"
NoticeCard.Position = UDim2.fromOffset(22, 48)
NoticeCard.Size = UDim2.new(1, -44, 0, 108)
NoticeCard.BackgroundColor3 = Theme.Surface
NoticeCard.BorderSizePixel = 0
NoticeCard.ClipsDescendants = true
NoticeCard.Parent = InjectView
addCorner(NoticeCard, 14)
addStroke(NoticeCard, Theme.Stroke, 1, 0.2)
local NoticeHeader = Instance.new("Frame")
NoticeHeader.Position = UDim2.fromOffset(16, 14)
NoticeHeader.Size = UDim2.new(1, -32, 0, 20)
NoticeHeader.BackgroundTransparency = 1
NoticeHeader.Parent = NoticeCard
local noticeHeaderLayout = Instance.new("UIListLayout")
noticeHeaderLayout.SortOrder = Enum.SortOrder.LayoutOrder
noticeHeaderLayout.FillDirection = Enum.FillDirection.Horizontal
noticeHeaderLayout.VerticalAlignment = Enum.VerticalAlignment.Center
noticeHeaderLayout.Padding = UDim.new(0, 7)
noticeHeaderLayout.Parent = NoticeHeader
local warnIcon = createLucideIcon("alert-triangle", 15, Theme.TextPill, NoticeHeader)
warnIcon.LayoutOrder = 1
local NoticeHeaderTitle = Instance.new("TextLabel")
NoticeHeaderTitle.LayoutOrder = 2
NoticeHeaderTitle.AutomaticSize = Enum.AutomaticSize.X
NoticeHeaderTitle.Size = UDim2.fromOffset(0, 20)
NoticeHeaderTitle.BackgroundTransparency = 1
NoticeHeaderTitle.FontFace = FontSemiBold
NoticeHeaderTitle.TextSize = 14
NoticeHeaderTitle.TextColor3 = Theme.TextPrimary
NoticeHeaderTitle.Text = Config.WarningTitle
NoticeHeaderTitle.Parent = NoticeHeader
local NoticeBody = Instance.new("TextLabel")
NoticeBody.Position = UDim2.fromOffset(16, 40)
NoticeBody.Size = UDim2.new(1, -32, 1, -52)
NoticeBody.BackgroundTransparency = 1
NoticeBody.FontFace = FontRegular
NoticeBody.TextSize = 13
NoticeBody.LineHeight = 1.22
NoticeBody.TextWrapped = true
NoticeBody.TextXAlignment = Enum.TextXAlignment.Left
NoticeBody.TextYAlignment = Enum.TextYAlignment.Top
NoticeBody.TextColor3 = Theme.TextMuted
NoticeBody.Text = Config.WarningText
NoticeBody.Parent = NoticeCard
local ProgressFill = Instance.new("Frame")
ProgressFill.AnchorPoint = Vector2.new(0, 1)
ProgressFill.Position = UDim2.new(0, 0, 1, 0)
ProgressFill.Size = UDim2.new(0, 0, 0, 3)
ProgressFill.BackgroundColor3 = Theme.White
ProgressFill.BorderSizePixel = 0
ProgressFill.Parent = NoticeCard
local InjectBtn = Instance.new("TextButton")
InjectBtn.Name = "InjectBtn"
InjectBtn.Position = UDim2.fromOffset(22, 168)
InjectBtn.Size = UDim2.new(1, -44, 0, 44)
InjectBtn.BackgroundColor3 = Theme.White
InjectBtn.AutoButtonColor = false
InjectBtn.Text = Config.InjectButtonText
InjectBtn.FontFace = FontSemiBold
InjectBtn.TextSize = 15
InjectBtn.TextColor3 = Theme.Black
InjectBtn.Parent = InjectView
addCorner(InjectBtn, 12)
local SettingsView = Instance.new("CanvasGroup")
SettingsView.Name = "SettingsView"
SettingsView.Position = UDim2.fromOffset(26, 0)
SettingsView.Size = UDim2.fromScale(1, 1)
SettingsView.BackgroundTransparency = 1
SettingsView.GroupTransparency = 1
SettingsView.Visible = false
SettingsView.Parent = PagesHolder
local BackBtn = Instance.new("TextButton")
BackBtn.Name = "BackBtn"
BackBtn.Position = UDim2.fromOffset(22, 4)
BackBtn.Size = UDim2.fromOffset(32, 32)
BackBtn.BackgroundColor3 = Theme.Element
BackBtn.Text = ""
BackBtn.AutoButtonColor = false
BackBtn.Parent = SettingsView
addCorner(BackBtn, 10)
local backIcon = createLucideIcon("chevron-left", 16, Color3.fromRGB(165, 165, 165), BackBtn)
backIcon.AnchorPoint = Vector2.new(0.5, 0.5)
backIcon.Position = UDim2.fromScale(0.5, 0.5)
BackBtn.MouseEnter:Connect(function()
	tween(BackBtn, 0.15, { BackgroundColor3 = Theme.ElementHover })
	tween(backIcon, 0.15, { ImageColor3 = Theme.IconHover })
end)
BackBtn.MouseLeave:Connect(function()
	tween(BackBtn, 0.15, { BackgroundColor3 = Theme.Element })
	tween(backIcon, 0.15, { ImageColor3 = Color3.fromRGB(165, 165, 165) })
end)
local SettingsTitle = Instance.new("TextLabel")
SettingsTitle.Position = UDim2.fromOffset(66, 4)
SettingsTitle.Size = UDim2.new(1, -88, 0, 32)
SettingsTitle.BackgroundTransparency = 1
SettingsTitle.FontFace = FontSemiBold
SettingsTitle.TextSize = 20
SettingsTitle.TextXAlignment = Enum.TextXAlignment.Left
SettingsTitle.TextColor3 = Theme.White
SettingsTitle.Text = "Settings"
SettingsTitle.Parent = SettingsView
local SettingsScroll = Instance.new("ScrollingFrame")
SettingsScroll.Name = "SettingsScroll"
SettingsScroll.Position = UDim2.fromOffset(22, 44)
SettingsScroll.Size = UDim2.new(1, -44, 1, -54)
SettingsScroll.BackgroundTransparency = 1
SettingsScroll.BorderSizePixel = 0
SettingsScroll.ScrollBarThickness = 2
SettingsScroll.ScrollBarImageColor3 = Theme.StrokeLight
SettingsScroll.CanvasSize = UDim2.fromOffset(0, 0)
SettingsScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
SettingsScroll.Parent = SettingsView
local scrollLayout = Instance.new("UIListLayout")
scrollLayout.SortOrder = Enum.SortOrder.LayoutOrder
scrollLayout.Padding = UDim.new(0, 12)
scrollLayout.Parent = SettingsScroll
local scrollPad = Instance.new("UIPadding")
scrollPad.PaddingBottom = UDim.new(0, 6)
scrollPad.Parent = SettingsScroll
local function createSegmentedSetting(order: number, labelText: string, options: { string }, defaultIndex: number, onSelect: (number) -> ())
	local group = Instance.new("Frame")
	group.LayoutOrder = order
	group.Size = UDim2.new(1, 0, 0, 62)
	group.BackgroundTransparency = 1
	group.Parent = SettingsScroll
	local caption = Instance.new("TextLabel")
	caption.Position = UDim2.fromOffset(2, 0)
	caption.Size = UDim2.new(1, -4, 0, 15)
	caption.BackgroundTransparency = 1
	caption.FontFace = FontRegular
	caption.TextSize = 12
	caption.TextXAlignment = Enum.TextXAlignment.Left
	caption.TextColor3 = Theme.TextSecondary
	caption.Text = labelText
	caption.Parent = group
	local container = Instance.new("Frame")
	container.Position = UDim2.fromOffset(0, 19)
	container.Size = UDim2.new(1, 0, 0, 42)
	container.BackgroundColor3 = Theme.SurfaceDark
	container.BorderSizePixel = 0
	container.Parent = group
	addCorner(container, 12)
	local track = Instance.new("Frame")
	track.Position = UDim2.fromOffset(4, 4)
	track.Size = UDim2.new(1, -8, 1, -8)
	track.BackgroundTransparency = 1
	track.Parent = container
	local count = #options
	local selected = defaultIndex
	local activePill = Instance.new("Frame")
	activePill.Name = "ActivePill"
	activePill.Size = UDim2.fromScale(1 / count, 1)
	activePill.Position = UDim2.fromScale((selected - 1) / count, 0)
	activePill.BackgroundColor3 = Theme.White
	activePill.BorderSizePixel = 0
	activePill.ZIndex = 2
	activePill.Parent = track
	addCorner(activePill, 8)
	local buttons: { TextButton } = {}
	local function updateSelection(index: number)
		selected = index
		tween(activePill, 0.22, { Position = UDim2.fromScale((index - 1) / count, 0) })
		for i, btn in ipairs(buttons) do
			local isActive = (i == index)
			btn.FontFace = isActive and FontSemiBold or FontMedium
			tween(btn, 0.18, {
				TextColor3 = isActive and Theme.Black or Theme.TextMuted,
			})
		end
		onSelect(index)
	end
	for i, optionText in ipairs(options) do
		local isActive = (i == selected)
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.fromScale(1 / count, 1)
		btn.Position = UDim2.fromScale((i - 1) / count, 0)
		btn.BackgroundTransparency = 1
		btn.Text = optionText
		btn.FontFace = isActive and FontSemiBold or FontMedium
		btn.TextSize = 14
		btn.TextColor3 = isActive and Theme.Black or Theme.TextMuted
		btn.AutoButtonColor = false
		btn.ZIndex = 3
		btn.Parent = track
		btn.MouseButton1Click:Connect(function()
			if selected ~= i then
				updateSelection(i)
			end
		end)
		table.insert(buttons, btn)
	end
end
createSegmentedSetting(
	1,
	"Skip loader (auto-inject)",
	{ "Off", "On" },
	Config.SkipLoader and 2 or 1,
	function(idx)
		Config.SkipLoader = (idx == 2)
		saveSettings()
		if Config.SkipLoader then
			showToast("Loader will be skipped next time")
		end
	end
)
createSegmentedSetting(
	2,
	"Close after launch",
	{ "Off", "On" },
	Config.AutoCloseOnLoad and 2 or 1,
	function(idx)
		Config.AutoCloseOnLoad = (idx == 2)
		saveSettings()
	end
)
createSegmentedSetting(
	3,
	"Compact scale (mobile)",
	{ "Normal", "Compact" },
	Config.CompactMode and 2 or 1,
	function(idx)
		Config.CompactMode = (idx == 2)
		targetScale = Config.CompactMode and 0.82 or 1
		tween(MainScale, 0.25, { Scale = targetScale })
		saveSettings()
	end
)
local RestorePill = Instance.new("TextButton")
RestorePill.Name = "RestorePill"
RestorePill.AnchorPoint = Vector2.new(0.5, 0)
RestorePill.Position = UDim2.new(0.5, 0, 0, 16)
RestorePill.Size = UDim2.fromOffset(124, 32)
RestorePill.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
RestorePill.FontFace = FontSemiBold
RestorePill.TextSize = 14
RestorePill.TextColor3 = Theme.TextPrimary
RestorePill.Text = Config.BrandName .. "  " .. Config.BrandVersion
RestorePill.Visible = false
RestorePill.Parent = ScreenGui
addCorner(RestorePill, 10)
addStroke(RestorePill, Theme.Stroke, 1)
local isVisible = true
local isLoading = false
local pageToken = 0
local Pages: { [string]: CanvasGroup } = {
	home = HomeView,
	settings = SettingsView,
	inject = InjectView,
}
local function switchPage(target: "home" | "settings" | "inject")
	if currentPage == target or isLoading then
		return
	end
	local prevName = currentPage
	local prevPage = Pages[prevName]
	local nextPage = Pages[target]
	currentPage = target
	pageToken += 1
	local currentToken = pageToken
	local isSettings = (target == "settings")
	tween(SettingsIcon, 0.3, {
		ImageColor3 = isSettings and Theme.IconHover or Theme.IconDefault,
		Rotation = isSettings and 60 or 0,
	})
	local goingBack = (target == "home")
	local enterOffset = goingBack and -26 or 26
	local exitOffset = goingBack and 26 or -26
	nextPage.Visible = true
	nextPage.Position = UDim2.fromOffset(enterOffset, 0)
	nextPage.GroupTransparency = 1
	tween(prevPage, 0.24, {
		Position = UDim2.fromOffset(exitOffset, 0),
		GroupTransparency = 1,
	})
	tween(nextPage, 0.28, {
		Position = UDim2.fromOffset(0, 0),
		GroupTransparency = 0,
	})
	task.delay(0.25, function()
		if pageToken == currentToken then
			for name, page in pairs(Pages) do
				if name ~= currentPage then
					page.Visible = false
				end
			end
		end
	end)
end
local function setLoaderVisible(state: boolean)
	isVisible = state
	if state then
		Container.Visible = true
		RestorePill.Visible = false
		tween(Container, 0.24, { GroupTransparency = 0 })
		tween(MainScale, 0.28, { Scale = targetScale })
	else
		tween(Container, 0.2, { GroupTransparency = 1 })
		tween(MainScale, 0.2, { Scale = targetScale * 0.92 })
		task.delay(0.21, function()
			if not isVisible then
				Container.Visible = false
				RestorePill.Visible = true
			end
		end)
	end
end
local function closeLoader()
	tween(Container, 0.22, { GroupTransparency = 1 })
	tween(MainScale, 0.22, { Scale = targetScale * 0.9 })
	task.delay(0.24, function()
		ScreenGui:Destroy()
	end)
end
local dragging = false
local dragStart: Vector3? = nil
local startPos: UDim2? = nil
Header.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = Container.Position
	end
end)
UserInputService.InputChanged:Connect(function(input)
	if dragging and dragStart and startPos and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		local delta = input.Position - dragStart
		Container.Position = UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y
		)
	end
end)
UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = false
	end
end)
SelectBtn.MouseEnter:Connect(function()
	tween(SelectBtn, 0.15, { BackgroundColor3 = Theme.WhiteHover })
end)
SelectBtn.MouseLeave:Connect(function()
	tween(SelectBtn, 0.15, { BackgroundColor3 = Theme.White })
end)
SelectBtn.MouseButton1Click:Connect(function()
	switchPage("inject")
end)
InjectBackBtn.MouseButton1Click:Connect(function()
	switchPage("home")
end)
InjectBtn.MouseEnter:Connect(function()
	if not isLoading then
		tween(InjectBtn, 0.15, { BackgroundColor3 = Theme.WhiteHover })
	end
end)
InjectBtn.MouseLeave:Connect(function()
	if not isLoading then
		tween(InjectBtn, 0.15, { BackgroundColor3 = Theme.White })
	end
end)
InjectBtn.MouseButton1Click:Connect(function()
	if isLoading then
		return
	end
	isLoading = true
	InjectBtn.Text = "Injecting..."
	tween(InjectBtn, 0.15, { BackgroundColor3 = Theme.WhitePressed })
	tween(ProgressFill, 0.7, { Size = UDim2.new(0.75, 0, 0, 3) }, Enum.EasingStyle.Quad)
	task.spawn(function()
		local ok, err = executeMainScript()
		tween(ProgressFill, 0.25, { Size = UDim2.new(1, 0, 0, 3) }, Enum.EasingStyle.Quad)
		task.wait(0.28)
		if not ok then
			warn("[essnce] Inject error:", err)
			isLoading = false
			InjectBtn.Text = Config.InjectButtonText
			ProgressFill.Size = UDim2.new(0, 0, 0, 3)
			tween(InjectBtn, 0.15, { BackgroundColor3 = Theme.White })
			showToast("Failed to load script")
			return
		end
		if Config.AutoCloseOnLoad then
			closeLoader()
		else
			isLoading = false
			InjectBtn.Text = Config.InjectButtonText
			ProgressFill.Size = UDim2.new(0, 0, 0, 3)
			tween(InjectBtn, 0.15, { BackgroundColor3 = Theme.White })
			showToast("Injected successfully")
		end
	end)
end)
TelegramBtn.MouseButton1Click:Connect(function()
	if typeof(setclipboard) == "function" then
		pcall(setclipboard, Config.TelegramLink)
		showToast("Telegram link copied")
	else
		showToast(Config.TelegramLink)
	end
end)
SettingsBtn.MouseButton1Click:Connect(function()
	if currentPage == "settings" then
		switchPage("home")
	else
		switchPage("settings")
	end
end)
BackBtn.MouseButton1Click:Connect(function()
	switchPage("home")
end)
MinimizeBtn.MouseButton1Click:Connect(function()
	setLoaderVisible(false)
end)
RestorePill.MouseButton1Click:Connect(function()
	setLoaderVisible(true)
end)
CloseBtn.MouseButton1Click:Connect(closeLoader)
LogoutBtn.MouseButton1Click:Connect(function()
	showToast("Logging out...")
	task.delay(0.55, closeLoader)
end)
UserInputService.InputBegan:Connect(function(input, gp)
	if not gp and input.KeyCode == Config.ToggleKey then
		setLoaderVisible(not isVisible)
	end
end)
tween(Container, 0.28, { GroupTransparency = 0 })
tween(MainScale, 0.34, { Scale = targetScale })
