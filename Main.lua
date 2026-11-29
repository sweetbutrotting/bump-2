---Bump UI 2 (PC). For further info please contact @countersnipers on Discord

local Players         = game:GetService("Players")
local UIS             = game:GetService("UserInputService")
local TweenService    = game:GetService("TweenService")
local ContentProvider = game:GetService("ContentProvider")
local GuiService      = game:GetService("GuiService")
local RunService      = game:GetService("RunService")
local LP              = Players.LocalPlayer

-- ─── CONFIG ──────────────────────────────────────────────
local CONFIG = {
	ToggleKey     = Enum.KeyCode.RightShift,
	ShowLoader    = true,                          
	LoaderTime    = 3.5,                         
	LoaderImageId = "rbxassetid://1666909387", 
	ForceUnlockMouse = true,
}

-- ─── REINJECT CLEANUP ────────────────────────────────────
local genv = (type(getgenv) == "function" and getgenv()) or _G
if type(genv.BumpUnload) == "function" then
	pcall(genv.BumpUnload) 
end
do
	local pg = LP:WaitForChild("PlayerGui")
	for _, n in ipairs({"BumpMain", "EllaMain"}) do
		local ex = pg:FindFirstChild(n)
		if ex then ex:Destroy() end
	end
end

-- ─── LIFECYCLE / KILL-SWITCH ─────────────────────────────
local alive = true
local connections = {}
local cleanupCallbacks = {}

local function track(conn)
	if conn then table.insert(connections, conn) end
	return conn
end
local function onUnload(fn)
	if type(fn) == "function" then table.insert(cleanupCallbacks, fn) end
end

-- ─── GLOBAL INPUT DISPATCHER ─────────────────────────────
local _changed, _ended = {}, {}
track(UIS.InputChanged:Connect(function(i)
	if not alive then return end
	for _, fn in ipairs(_changed) do fn(i) end
end))
track(UIS.InputEnded:Connect(function(i)
	if not alive then return end
	for _, fn in ipairs(_ended) do fn(i) end
end))
local function onChanged(fn) table.insert(_changed, fn) end
local function onEnded(fn)   table.insert(_ended,   fn) end

-- ─── THEME (Milky White -> Warm Beige Blend) ────────────
local T = {
	BgImageId     = "rbxassetid://119888889108874",
	BgImageTransp = 0.55,
	BgScaleType   = Enum.ScaleType.Crop,

	BG          = Color3.fromRGB(255, 253, 249),
	BGEnd       = Color3.fromRGB(239, 228, 210),
	Sidebar     = Color3.fromRGB(246, 238, 225),
	SidebarHov  = Color3.fromRGB(235, 223, 204),
	Header      = Color3.fromRGB(255, 254, 251),

	Text        = Color3.fromRGB(58,  46,  32),
	TextDim     = Color3.fromRGB(145, 128, 105),
	SectionHdr  = Color3.fromRGB(115, 95,  70),

	SwitchOnBG  = Color3.fromRGB(122, 98,  72),
	SwitchOffBG = Color3.fromRGB(224, 213, 196),
	KnobOn      = Color3.fromRGB(255, 253, 249),
	KnobOff     = Color3.fromRGB(110, 92,  70),
	SliderFill  = Color3.fromRGB(130, 104, 76),
	SliderBG    = Color3.fromRGB(222, 210, 192),
	ValBox      = Color3.fromRGB(255, 253, 249),

	Divider     = Color3.fromRGB(222, 211, 194),
	Border      = Color3.fromRGB(208, 194, 173),
	Kill        = Color3.fromRGB(188, 72,  64),
	White       = Color3.fromRGB(255, 253, 249),
}

-- ─── ACCENT REGISTRY (doi Accent Color -> cap nhat moi thanh phan) ───
local accentFns = {}
local function onAccent(fn) table.insert(accentFns, fn); return fn end
local function fireAccent()
	for _, fn in ipairs(accentFns) do pcall(fn) end
end

-- ─── HELPERS ─────────────────────────────────────────────
local function corner(parent, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 6)
	c.Parent = parent
	return c
end
local function stroke(parent, col, thick)
	local s = Instance.new("UIStroke")
	s.Color = col or T.Border; s.Thickness = thick or 1
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent; return s
end
local function textHalo(l)
	local s = Instance.new("UIStroke")
	s.Color = T.White; s.Thickness = 1.2; s.Transparency = 0.25
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	s.Parent = l
end
local function newFrame(parent, size, pos, col, name)
	local f = Instance.new("Frame")
	f.Name = name or "Frame"; f.Size = size
	f.Position = pos or UDim2.new(0,0,0,0)
	f.BackgroundColor3 = col or T.BG; f.BorderSizePixel = 0
	f.Parent = parent; return f
end
local function newLabel(parent, text, size, pos, col, fs, bold, halo)
	local l = Instance.new("TextLabel")
	l.Text = text; l.Size = size; l.Position = pos or UDim2.new(0,0,0,0)
	l.BackgroundTransparency = 1; l.TextColor3 = col or T.Text
	l.Font = bold and Enum.Font.GothamBold or Enum.Font.GothamMedium
	l.TextSize = fs or 11; l.TextXAlignment = Enum.TextXAlignment.Left
	l.TextTruncate = Enum.TextTruncate.AtEnd
	l.Parent = parent; if halo then textHalo(l) end; return l
end
local function newButton(parent, text, size, pos, col, tc, fs)
	local b = Instance.new("TextButton")
	b.Text = text; b.Size = size; b.Position = pos or UDim2.new(0,0,0,0)
	b.BackgroundColor3 = col or T.BG; b.BorderSizePixel = 0
	b.AutoButtonColor = false; b.TextColor3 = tc or T.Text
	b.Font = Enum.Font.GothamMedium; b.TextSize = fs or 11
	b.TextXAlignment = Enum.TextXAlignment.Left
	b.Parent = parent; return b
end
local function newTextBox(parent, size, pos, col, fs)
	local tb = Instance.new("TextBox")
	tb.Size = size; tb.Position = pos or UDim2.new(0,0,0,0)
	tb.BackgroundColor3 = col or T.ValBox; tb.BorderSizePixel = 0
	tb.TextColor3 = T.Text; tb.Font = Enum.Font.GothamMedium
	tb.TextSize = fs or 10; tb.TextXAlignment = Enum.TextXAlignment.Center
	tb.ClearTextOnFocus = false; tb.Parent = parent
	corner(tb, 4); stroke(tb, T.Border, 1); return tb
end
local function tw(obj, props, t)
	TweenService:Create(obj, TweenInfo.new(t or 0.16,
		Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
end
local function applyBlend(parent, c1, c2, rot)
	parent.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	local g = parent:FindFirstChildOfClass("UIGradient") or Instance.new("UIGradient")
	g.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0,    c1),
		ColorSequenceKeypoint.new(0.45, c1:Lerp(c2, 0.35)),
		ColorSequenceKeypoint.new(1,    c2),
	})
	g.Rotation = rot or 135
	g.Parent = parent
	return g
end


local ptrOffset = Vector2.new(0, 0)
local function mouse() return UIS:GetMouseLocation() + ptrOffset end
local function inside(gui, p)
	if not gui or not gui.Parent then return false end
	local a, s = gui.AbsolutePosition, gui.AbsoluteSize
	return p.X >= a.X and p.X <= a.X + s.X and p.Y >= a.Y and p.Y <= a.Y + s.Y
end
local function calibrate(gui)
	if not gui or not gui.Parent then return end
	local raw = UIS:GetMouseLocation()
	if inside(gui, raw + ptrOffset) then return end
	local okI, inset = pcall(function() return GuiService:GetGuiInset() end)
	local iy = (okI and inset and inset.Y) or 36
	local cands = {0, iy, -iy, 36, -36, 58, -58}
	for _, dy in ipairs(cands) do
		local off = Vector2.new(0, dy)
		if inside(gui, raw + off) then
			ptrOffset = off
			return
		end
	end
	local a, sz = gui.AbsolutePosition, gui.AbsoluteSize
	ptrOffset = (a + sz/2) - raw
end

-- ─── ROOT GUI ────────────────────────────────────────────
local SG = Instance.new("ScreenGui")
SG.Name = "BumpMain"; SG.ResetOnSpawn = false
SG.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
SG.IgnoreGuiInset = true
SG.DisplayOrder = 100
pcall(function() SG.ScreenInsets = Enum.ScreenInsets.None end)
SG.Parent = LP:WaitForChild("PlayerGui")

-- ─── POPUP MANAGER (dropdown / color picker) ─────────────
local activeDropdown, activeOwner = nil, nil
local function closeActiveDropdown()
	if activeDropdown then activeDropdown.Visible = false end
	activeDropdown, activeOwner = nil, nil
end
local function openPopup(popup, owner)
	closeActiveDropdown()
	popup.Visible = true
	activeDropdown, activeOwner = popup, owner
end

local shown, uiReady = false, false
local setWindowVisible 

-- ─── WINDOW ──────────────────────────────────────────────
local winW, winH = 640, 550
local MIN_W, MIN_H = 520, 340
local MAX_W, MAX_H = 1100, 860
local HEADER_H, FOOTER_H, SIDEBAR_W = 42, 42, 140

local Win = Instance.new("CanvasGroup")
Win.Name = "Window"
Win.Size = UDim2.new(0, winW, 0, winH)
Win.Position = UDim2.new(0.5, -winW/2, 0.5, -winH/2)
Win.BackgroundColor3 = T.BG; Win.BorderSizePixel = 0
Win.ClipsDescendants = true
Win.GroupTransparency = 1
Win.Visible = false
Win.Parent = SG
corner(Win, 12)
local winStroke = stroke(Win, T.Border, 1)
winStroke.Transparency = 1
applyBlend(Win, T.BG, T.BGEnd, 135)

--Modal 
local ModalBtn = Instance.new("TextButton")
ModalBtn.Name = "Modal"; ModalBtn.Modal = true; ModalBtn.Text = ""
ModalBtn.BackgroundTransparency = 1; ModalBtn.Size = UDim2.new(0,1,0,1)
ModalBtn.Position = UDim2.new(0,0,0,0); ModalBtn.Parent = Win

-- Header
local Header = newFrame(Win, UDim2.new(1,0,0,HEADER_H), UDim2.new(0,0,0,0), T.Header, "Header")
applyBlend(Header, T.Header, T.BG, 90)

newLabel(Header, "Bump", UDim2.new(0,120,1,0), UDim2.new(0,14,0,0), T.Text, 15, true, false)

local function getDate()
	local d = os.date("*t")
	local days = {"Sunday","Monday","Tuesday","Wednesday","Thursday","Friday","Saturday"}
	local months = {"January","February","March","April","May","June",
		"July","August","September","October","November","December"}
	return string.format("%s, %d %s, %02d", days[d.wday], d.day, months[d.month], d.year % 100)
end
newLabel(Header, getDate(), UDim2.new(0,240,1,0), UDim2.new(0,145,0,0), T.TextDim, 11, false, false)

local MinBtn = newButton(Header, "−", UDim2.new(0,22,0,22),
	UDim2.new(1,-32,0.5,-11), T.SidebarHov, T.TextDim, 14)
MinBtn.TextXAlignment = Enum.TextXAlignment.Center
corner(MinBtn, 6)
MinBtn.MouseEnter:Connect(function() tw(MinBtn, {BackgroundColor3 = T.Border}, 0.1) end)
MinBtn.MouseLeave:Connect(function() tw(MinBtn, {BackgroundColor3 = T.SidebarHov}, 0.1) end)

local HDivider = newFrame(Win, UDim2.new(1,0,0,1), UDim2.new(0,0,0,HEADER_H), T.Divider, "HDivider")

-- Body 
local BODY_Y = HEADER_H + 1
local Body = newFrame(Win, UDim2.new(1,0,0,winH - BODY_Y - FOOTER_H - 1),
	UDim2.new(0,0,0,BODY_Y), T.BG, "Body")
Body.BackgroundTransparency = 1

-- Sidebar
local Sidebar = newFrame(Body, UDim2.new(0,SIDEBAR_W,1,0), UDim2.new(0,0,0,0), T.Sidebar, "Sidebar")
applyBlend(Sidebar, T.White, T.SidebarHov, 160)
newFrame(Body, UDim2.new(0,1,1,0), UDim2.new(0,SIDEBAR_W,0,0), T.Divider, "SBorder")

local SBScroll = Instance.new("ScrollingFrame")
SBScroll.Name = "SidebarScroll"
SBScroll.Size = UDim2.new(1,0,1,0); SBScroll.BackgroundTransparency = 1
SBScroll.BorderSizePixel = 0; SBScroll.ScrollBarThickness = 2
SBScroll.ScrollBarImageColor3 = T.Border
SBScroll.CanvasSize = UDim2.new(0,0,0,0)
SBScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
SBScroll.ScrollingDirection = Enum.ScrollingDirection.Y
SBScroll.Parent = Sidebar
local SBList = Instance.new("UIListLayout")
SBList.SortOrder = Enum.SortOrder.LayoutOrder; SBList.Padding = UDim.new(0,3); SBList.Parent = SBScroll
local SBPad = Instance.new("UIPadding")
SBPad.PaddingTop = UDim.new(0,8); SBPad.PaddingBottom = UDim.new(0,8)
SBPad.PaddingLeft = UDim.new(0,6); SBPad.PaddingRight = UDim.new(0,6); SBPad.Parent = SBScroll

-- Content area
local ContentArea = newFrame(Body, UDim2.new(1,-(SIDEBAR_W + 1),1,0),
	UDim2.new(0,SIDEBAR_W + 1,0,0), T.BG, "ContentArea")
ContentArea.BackgroundTransparency = 1
ContentArea.ClipsDescendants = true

local BgImage = Instance.new("ImageLabel")
BgImage.Name = "BackgroundImage"; BgImage.Size = UDim2.new(1,0,1,0)
BgImage.BackgroundTransparency = 1; BgImage.Image = T.BgImageId
BgImage.ImageTransparency = T.BgImageTransp; BgImage.ScaleType = T.BgScaleType
BgImage.ZIndex = 1; BgImage.Parent = ContentArea

local ContentScroll = Instance.new("ScrollingFrame")
ContentScroll.Size = UDim2.new(1,0,1,0); ContentScroll.BackgroundTransparency = 1
ContentScroll.BorderSizePixel = 0; ContentScroll.ScrollBarThickness = 3
ContentScroll.ScrollBarImageColor3 = T.SliderBG
ContentScroll.CanvasSize = UDim2.new(0,0,0,0)
ContentScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
ContentScroll.ZIndex = 2; ContentScroll.Parent = ContentArea
ContentScroll:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
	closeActiveDropdown()
end)

-- Footer 
local FDiv = newFrame(Win, UDim2.new(1,0,0,1), UDim2.new(0,0,0,winH - FOOTER_H - 1), T.Divider, "FDiv")
local Footer = newFrame(Win, UDim2.new(1,0,0,FOOTER_H), UDim2.new(0,0,0,winH - FOOTER_H), T.White, "Footer")
applyBlend(Footer, T.Sidebar, T.BGEnd, 90)

local Thumb = Instance.new("ImageLabel")
Thumb.Size = UDim2.new(0,30,0,30); Thumb.Position = UDim2.new(0,8,0.5,-15)
Thumb.BackgroundColor3 = T.SidebarHov; Thumb.BorderSizePixel = 0
Thumb.Image = "rbxthumb://type=AvatarHeadShot&id="..LP.UserId.."&w=48&h=48"
Thumb.Parent = Footer; corner(Thumb, 5)

newLabel(Footer, LP.DisplayName, UDim2.new(0,135,0,16), UDim2.new(0,44,0,5), T.Text, 11, true, false)
newLabel(Footer, "ID: "..LP.UserId, UDim2.new(0,135,0,14), UDim2.new(0,44,0,21), T.TextDim, 10, false, false)

local KillBtn = newButton(Footer, "KILL SWITCH", UDim2.new(0,86,0,24),
	UDim2.new(0,190,0.5,-12), T.Kill, T.White, 10)
KillBtn.TextXAlignment = Enum.TextXAlignment.Center
KillBtn.Font = Enum.Font.GothamBold; corner(KillBtn, 5)
KillBtn.MouseEnter:Connect(function() tw(KillBtn,{BackgroundColor3=Color3.fromRGB(160,40,40)},0.1) end)
KillBtn.MouseLeave:Connect(function() tw(KillBtn,{BackgroundColor3=T.Kill},0.1) end)

-- Knob 
local ResizeGrip = newButton(Footer, "", UDim2.new(0,22,0,22),
	UDim2.new(1,-28,0.5,-11), T.SidebarHov, T.Text, 13)
corner(ResizeGrip, 5)
stroke(ResizeGrip, T.Border, 1)
for idx = 0, 2 do
	local dot = Instance.new("Frame")
	dot.Size = UDim2.new(0, 2.5, 0, 2.5)
	dot.Position = UDim2.new(1, -6 - idx * 4, 1, -6 - idx * 4)
	dot.AnchorPoint = Vector2.new(0.5, 0.5)
	dot.BackgroundColor3 = T.TextDim
	dot.BorderSizePixel = 0
	dot.ZIndex = ResizeGrip.ZIndex + 1
	dot.Parent = ResizeGrip
	corner(dot, 2)
end

-- ─── WINDOW BEHAVIOUR ────────────────────────────────────
local function applyWindowLayout(w, h)
	winW = math.clamp(math.floor(w), MIN_W, MAX_W)
	winH = math.clamp(math.floor(h), MIN_H, MAX_H)
	Win.Size = UDim2.new(0, winW, 0, winH)
	-- Body/Footer dung toa do tuyet doi nen khi thu nho chi bi Win cat, khong truot len header
	Body.Size = UDim2.new(1, 0, 0, winH - BODY_Y - FOOTER_H - 1)
	FDiv.Position = UDim2.new(0, 0, 0, winH - FOOTER_H - 1)
	Footer.Position = UDim2.new(0, 0, 0, winH - FOOTER_H)
end

local contentVisible = true
MinBtn.MouseButton1Click:Connect(function()
	closeActiveDropdown()
	contentVisible = not contentVisible
	MinBtn.Text = contentVisible and "−" or "+"
	if contentVisible then
		Body.Visible = true; Footer.Visible = true; FDiv.Visible = true
		tw(Win, {Size = UDim2.new(0, winW, 0, winH)}, 0.2)
	else
		tw(Win, {Size = UDim2.new(0, winW, 0, HEADER_H + 1)}, 0.2)
		task.delay(0.2, function()
			if alive and not contentVisible then
				Body.Visible = false; Footer.Visible = false; FDiv.Visible = false
			end
		end)
	end
end)

-- Window dragging
local dragging, dragStartMouse, startPos = false, nil, nil
local function clampOffset(offX, offY)
	local vp = SG.AbsoluteSize
	if vp.X < 200 or vp.Y < 200 then return offX, offY end
	offX = math.clamp(offX, -winW + 90 - vp.X/2, vp.X/2 - 90)
	offY = math.clamp(offY, -vp.Y/2, vp.Y/2 - HEADER_H - 10)
	return offX, offY
end

Header.InputBegan:Connect(function(inp)
	if inp.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
	local m = mouse()
	if inside(MinBtn, m) then return end
	closeActiveDropdown()
	dragging = true; dragStartMouse = m; startPos = Win.Position
end)

-- Resize
local resizing = false
local resizeStartMouse, resizeStartW, resizeStartH
ResizeGrip.InputBegan:Connect(function(inp)
	if inp.UserInputType == Enum.UserInputType.MouseButton1 and contentVisible then
		closeActiveDropdown()
		resizing = true
		calibrate(ResizeGrip)
		resizeStartMouse = mouse()
		resizeStartW, resizeStartH = winW, winH
		tw(ResizeGrip, {BackgroundColor3 = T.Border}, 0.1)
	end
end)
ResizeGrip.MouseEnter:Connect(function() tw(ResizeGrip, {BackgroundColor3 = T.Divider}, 0.1) end)
ResizeGrip.MouseLeave:Connect(function()
	if not resizing then tw(ResizeGrip, {BackgroundColor3 = T.SidebarHov}, 0.1) end
end)

onChanged(function(inp)
	if inp.UserInputType ~= Enum.UserInputType.MouseMovement then return end
	if dragging and startPos then
		local d = mouse() - dragStartMouse
		local ox, oy = clampOffset(startPos.X.Offset + d.X, startPos.Y.Offset + d.Y)
		Win.Position = UDim2.new(startPos.X.Scale, ox, startPos.Y.Scale, oy)
	elseif resizing then
		local d = mouse() - resizeStartMouse
		applyWindowLayout(resizeStartW + d.X, resizeStartH + d.Y)
	end
end)
onEnded(function(inp)
	if inp.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = false
		if resizing then
			resizing = false
			if not inside(ResizeGrip, mouse()) then
				tw(ResizeGrip, {BackgroundColor3 = T.SidebarHov}, 0.1)
			end
		end
	end
end)

-- ─── COMPONENTS ──────────────────────────────────────────
-- ─── KEYBIND SYSTEM ──────────────────────────────────────


local KB_PILL_W = 70
local binds = {}
local listening = nil

local KEY_SHORT = {
	LeftShift = "LShift", RightShift = "RShift", LeftControl = "LCtrl", RightControl = "RCtrl",
	LeftAlt = "LAlt", RightAlt = "RAlt", Return = "Enter", Backquote = "`", Minus = "-", Equals = "=",
	LeftBracket = "[", RightBracket = "]", Semicolon = ";", Quote = "'", Comma = ",", Period = ".",
	Slash = "/", BackSlash = "\\", CapsLock = "Caps", PageUp = "PgUp", PageDown = "PgDn",
	Insert = "Ins", Delete = "Del",
}
do
	local digits = {"Zero","One","Two","Three","Four","Five","Six","Seven","Eight","Nine"}
	for i, n in ipairs(digits) do
		KEY_SHORT[n] = tostring(i - 1)
		KEY_SHORT["Keypad"..n] = "Num"..(i - 1)
	end
end
local function keyName(k)
	if not k then return "None" end
	return KEY_SHORT[k.Name] or k.Name
end

local function stopListening()
	local old = listening
	listening = nil
	if old then old.Refresh() end
end
local function startListening(b)
	local old = listening
	listening = b
	if old and old ~= b then old.Refresh() end
	b.Refresh()
end

local function triggerBind(b, down)
	local o = b.Opts
	if b.Mode == "Hold" then
		b.Held = down
		if o.OnTrigger then o.OnTrigger(down, "Hold") end
	elseif down then
		b.Held = true
		if o.OnTrigger then o.OnTrigger(true, "Toggle") end
	else
		b.Held = false
	end
end

local function makeKeybind(parent, pos, defaultKey, opts)
	opts = opts or {}
	local b = {Key = defaultKey, Default = defaultKey, Mode = opts.Mode or "Toggle",
		Held = false, Opts = opts}

	local btn = newButton(parent, "", UDim2.new(0,KB_PILL_W,0,18), pos, T.White, T.Text, 10)
	btn.TextXAlignment = Enum.TextXAlignment.Center
	btn.TextTruncate = Enum.TextTruncate.AtEnd
	corner(btn, 4)
	local st = stroke(btn, T.Border, 1)
	b.Btn = btn

	function b.Refresh()
		local on = (listening == b)
		local txt
		if on then
			txt = "..."
		else
			txt = keyName(b.Key)
			if b.Key and b.Mode == "Hold" then txt = txt.." (Hold)" end
		end
		btn.Text = txt
		tw(st,  {Color = on and T.SliderFill or T.Border}, 0.1)
		tw(btn, {TextColor3 = on and T.SliderFill or (b.Key and T.Text or T.TextDim)}, 0.1)
	end
	function b.SetKey(k)
		b.Key = k; b.Held = false
		b.Refresh()
		if opts.OnChange then pcall(opts.OnChange, b.Key, b.Mode) end
	end
	function b.Flash() -- bao trung phim
		st.Color = T.Kill
		task.delay(0.25, function() if alive then b.Refresh() end end)
	end

	btn.MouseEnter:Connect(function() tw(btn, {BackgroundColor3 = T.Sidebar}, 0.1) end)
	btn.MouseLeave:Connect(function() tw(btn, {BackgroundColor3 = T.White}, 0.1) end)
	btn.MouseButton1Click:Connect(function()
		closeActiveDropdown()
		if listening == b then stopListening() else startListening(b) end
	end)
	btn.MouseButton2Click:Connect(function()
		if not opts.Modes then return end
		b.Mode = (b.Mode == "Toggle") and "Hold" or "Toggle"
		b.Held = false
		b.Refresh()
		if opts.OnChange then pcall(opts.OnChange, b.Key, b.Mode) end
	end)
	onAccent(function() b.Refresh() end)

	table.insert(binds, b)
	b.Refresh()
	return b
end

local function addKeybind(parent, labelText, defaultKey, opts)
	local row = newFrame(parent, UDim2.new(1,0,0,30), nil, T.White)
	row.BackgroundTransparency = 1
	newLabel(row, labelText, UDim2.new(1,-(KB_PILL_W + 24),1,0), UDim2.new(0,10,0,0), T.Text, 11, false, true)
	local b = makeKeybind(row, UDim2.new(1,-(KB_PILL_W + 10),0.5,-9), defaultKey, opts)
	return row, b
end
track(UIS.InputBegan:Connect(function(inp, gpe)
	if not alive then return end
	if listening then
		local b = listening
		if inp.UserInputType == Enum.UserInputType.MouseButton1 then
			if not inside(b.Btn, mouse()) then stopListening() end
			return
		end
		if inp.UserInputType ~= Enum.UserInputType.Keyboard then return end
		local k = inp.KeyCode
		if k == Enum.KeyCode.Unknown then return end
		if k == Enum.KeyCode.Escape then stopListening(); return end
		if k == Enum.KeyCode.Backspace or k == Enum.KeyCode.Delete then
			listening = nil
			b.SetKey(b.Opts.Required and b.Default or nil) -- bind bat buoc: dat lai mac dinh
			return
		end
		for _, o in ipairs(binds) do
			if o ~= b and o.Key == k then b.Flash(); return end
		end
		listening = nil
		b.SetKey(k)
		return
	end
	if gpe or UIS:GetFocusedTextBox() then return end
	if inp.UserInputType ~= Enum.UserInputType.Keyboard then return end
	for _, b in ipairs(binds) do
		if b.Key and b.Key == inp.KeyCode then triggerBind(b, true) end
	end
end))
track(UIS.InputEnded:Connect(function(inp)
	if not alive then return end
	if inp.UserInputType ~= Enum.UserInputType.Keyboard then return end
	for _, b in ipairs(binds) do
		if b.Held and b.Key == inp.KeyCode then triggerBind(b, false) end
	end
end))

local function addSection(parent, title)
	local sec = newFrame(parent, UDim2.new(1,0,0,26), nil, T.White)
	sec.BackgroundTransparency = 1
	newLabel(sec, title, UDim2.new(1,-16,1,0), UDim2.new(0,10,0,6), T.SectionHdr, 10, true, true)
	local ul = newFrame(sec, UDim2.new(1,-20,0,1), UDim2.new(0,10,1,-1), T.Divider)
	ul.BackgroundTransparency = 0.4
	return sec
end

local function addNote(parent, text)
	local row = newFrame(parent, UDim2.new(1,0,0,0), nil, T.White)
	row.BackgroundTransparency = 1; row.AutomaticSize = Enum.AutomaticSize.Y
	local pad = Instance.new("UIPadding"); pad.PaddingBottom = UDim.new(0,8); pad.Parent = row
	local l = newLabel(row, text, UDim2.new(1,-20,0,0), UDim2.new(0,10,0,2), T.TextDim, 10, false, false)
	l.TextWrapped = true; l.TextTruncate = Enum.TextTruncate.None
	l.AutomaticSize = Enum.AutomaticSize.Y
	l.TextYAlignment = Enum.TextYAlignment.Top
	return row
end

local function addToggle(parent, labelText, default, onChange, bind)
	local state = default == true
	local row = newFrame(parent, UDim2.new(1,0,0,30), nil, T.SidebarHov)
	row.BackgroundTransparency = 1
	local lblW = bind and -(54 + KB_PILL_W + 6) or -54
	newLabel(row, labelText, UDim2.new(1,lblW,1,0), UDim2.new(0,10,0,0), T.Text, 11, false, true)

	local pill = newFrame(row, UDim2.new(0,32,0,16),
		UDim2.new(1,-42,0.5,-8), state and T.SwitchOnBG or T.SwitchOffBG, "Track")
	corner(pill, 8)
	local ps = stroke(pill, state and T.SwitchOnBG or T.Border, 1)
	local knob = newFrame(pill, UDim2.new(0,12,0,12),
		state and UDim2.new(1,-14,0.5,-6) or UDim2.new(0,2,0.5,-6),
		state and T.KnobOn or T.KnobOff, "Knob")
	corner(knob, 6)

	local function refresh()
		tw(pill, {BackgroundColor3 = state and T.SwitchOnBG or T.SwitchOffBG})
		tw(ps,   {Color = state and T.SwitchOnBG or T.Border})
		tw(knob, {Position = state and UDim2.new(1,-14,0.5,-6) or UDim2.new(0,2,0.5,-6),
			BackgroundColor3 = state and T.KnobOn or T.KnobOff})
	end
	onAccent(function()
		if state then pill.BackgroundColor3 = T.SwitchOnBG; ps.Color = T.SwitchOnBG end
	end)

	local api = {}
	function api.Get() return state end
	function api.Set(v)
		v = (v == true)
		if v == state then return end
		state = v; refresh()
		if onChange then onChange(state) end
	end

	local hit = Instance.new("TextButton")
	hit.Size = UDim2.new(1,0,1,0); hit.BackgroundTransparency = 1
	hit.Text = ""; hit.Parent = row
	hit.MouseEnter:Connect(function() tw(row, {BackgroundTransparency = 0.75}, 0.1) end)
	hit.MouseLeave:Connect(function() tw(row, {BackgroundTransparency = 1}, 0.1) end)
	hit.MouseButton1Click:Connect(function()
		closeActiveDropdown(); api.Set(not state)
	end)

	-- Keybind (tuy chon) - tao SAU nut hit de nam tren cung va nhan duoc click
	if bind then
		local o = (type(bind) == "table") and bind or {}
		api.Bind = makeKeybind(row, UDim2.new(1,-(42 + 6 + KB_PILL_W),0.5,-9), o.Key, {
			Mode = o.Mode or "Toggle",
			Modes = (o.Modes ~= false),
			OnChange = o.OnChange,
			OnTrigger = function(active, mode)
				if mode == "Hold" then api.Set(active) else api.Set(not state) end
			end,
		})
	end
	return row, api
end

-- Slider (co o nhap so)
local function addSlider(parent, labelText, minV, maxV, default, decimals, onChange)
	decimals = decimals or 0
	local mult  = 10^decimals
	local value = math.clamp(default, minV, maxV)
	local function fmt(n)
		return decimals == 0 and tostring(math.floor(n + 0.5))
			or string.format("%."..decimals.."f", n)
	end

	local row = newFrame(parent, UDim2.new(1,0,0,46), nil, T.White)
	row.BackgroundTransparency = 1
	newLabel(row, labelText, UDim2.new(1,-64,0,18), UDim2.new(0,10,0,3), T.Text, 11, false, true)

	local valBox = newFrame(row, UDim2.new(0,44,0,18), UDim2.new(1,-54,0,3), T.ValBox)
	corner(valBox, 4); stroke(valBox, T.Border, 1)
	local valTB = Instance.new("TextBox")
	valTB.Size = UDim2.new(1,0,1,0); valTB.BackgroundTransparency = 1
	valTB.TextColor3 = T.Text; valTB.Font = Enum.Font.GothamMedium
	valTB.TextSize = 10; valTB.TextXAlignment = Enum.TextXAlignment.Center
	valTB.ClearTextOnFocus = false; valTB.Text = fmt(value)
	valTB.Parent = valBox

	local initR = (maxV > minV) and ((value - minV)/(maxV - minV)) or 0
	local bar = newFrame(row, UDim2.new(1,-20,0,4), UDim2.new(0,10,0,33), T.SliderBG)
	corner(bar, 2)
	local fill  = newFrame(bar, UDim2.new(initR,0,1,0), UDim2.new(0,0,0,0), T.SliderFill)
	corner(fill, 2)
	local thumb = newFrame(bar, UDim2.new(0,8,0,14), UDim2.new(initR,-4,0.5,-7), T.SliderFill)
	corner(thumb, 3)
	onAccent(function()
		fill.BackgroundColor3 = T.SliderFill; thumb.BackgroundColor3 = T.SliderFill
	end)

	local function applyVal(raw)
		value = math.clamp(math.floor(raw*mult + 0.5)/mult, minV, maxV)
		local r = (maxV > minV) and ((value - minV)/(maxV - minV)) or 0
		fill.Size = UDim2.new(r,0,1,0); thumb.Position = UDim2.new(r,-4,0.5,-7)
		valTB.Text = fmt(value)
		if onChange then onChange(value) end
	end

	valTB.FocusLost:Connect(function()
		local n = tonumber(valTB.Text)
		if n then applyVal(n) else valTB.Text = fmt(value) end
	end)

	local hit = Instance.new("TextButton")
	hit.Size = UDim2.new(1,8,0,20); hit.Position = UDim2.new(0,-4,0.5,-10)
	hit.BackgroundTransparency = 1; hit.Text = ""; hit.Parent = bar

	local sliding = false
	local function setFromMouse()
		local ratio = math.clamp((mouse().X - bar.AbsolutePosition.X)/bar.AbsoluteSize.X, 0, 1)
		applyVal(minV + ratio*(maxV - minV))
	end
	hit.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 then
			closeActiveDropdown(); calibrate(hit); sliding = true; setFromMouse()
		end
	end)
	onChanged(function(inp)
		if sliding and inp.UserInputType == Enum.UserInputType.MouseMovement then setFromMouse() end
	end)
	onEnded(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 then sliding = false end
	end)
	return row
end

-- Dropdown
local function addDropdown(parent, labelText, options, default, onChange)
	local row = newFrame(parent, UDim2.new(1,0,0,30), nil, T.White)
	row.BackgroundTransparency = 1
	newLabel(row, labelText, UDim2.new(0.45,0,1,0), UDim2.new(0,10,0,0), T.Text, 11, false, true)

	local ddBtn = newButton(row, default, UDim2.new(0.55,-20,0,20),
		UDim2.new(0.45,10,0.5,-10), T.White, T.Text, 10)
	ddBtn.TextXAlignment = Enum.TextXAlignment.Center
	ddBtn.TextTruncate = Enum.TextTruncate.AtEnd
	corner(ddBtn, 4); stroke(ddBtn, T.Border, 1)
	ddBtn.MouseEnter:Connect(function() tw(ddBtn, {BackgroundColor3 = T.Sidebar}, 0.1) end)
	ddBtn.MouseLeave:Connect(function() tw(ddBtn, {BackgroundColor3 = T.White}, 0.1) end)

	local fullH = #options*22 + 4
	local dd = newFrame(SG, UDim2.new(0,115,0,fullH), UDim2.new(0,0,0,0), T.White, "DD")
	corner(dd, 5); stroke(dd, T.Border, 1)
	dd.Visible = false; dd.ZIndex = 50; dd.ClipsDescendants = true

	local ddl = Instance.new("UIListLayout"); ddl.Parent = dd
	local ddp = Instance.new("UIPadding")
	ddp.PaddingTop = UDim.new(0,2); ddp.PaddingLeft = UDim.new(0,3)
	ddp.PaddingRight = UDim.new(0,3); ddp.Parent = dd

	for _, opt in ipairs(options) do
		local ob = newButton(dd, opt, UDim2.new(1,0,0,22), nil, T.White, T.Text, 10)
		ob.TextXAlignment = Enum.TextXAlignment.Center; ob.ZIndex = 51; corner(ob, 4)
		ob.MouseEnter:Connect(function() tw(ob, {BackgroundColor3 = T.SidebarHov}, 0.08) end)
		ob.MouseLeave:Connect(function() tw(ob, {BackgroundColor3 = T.White}, 0.08) end)
		ob.MouseButton1Click:Connect(function()
			ddBtn.Text = opt; closeActiveDropdown()
			if onChange then onChange(opt) end
		end)
	end

	ddBtn.MouseButton1Click:Connect(function()
		local was = (activeDropdown == dd)
		closeActiveDropdown()
		if not was then
			local ab, sz = ddBtn.AbsolutePosition, ddBtn.AbsoluteSize
			dd.Size = UDim2.new(0, sz.X, 0, 0)
			dd.Position = UDim2.new(0, ab.X, 0, ab.Y + sz.Y + 2)
			openPopup(dd, ddBtn)
			tw(dd, {Size = UDim2.new(0, sz.X, 0, fullH)}, 0.14)
		end
	end)
	return row
end

-- Color picker 
local function addColorPicker(parent, labelText, default, onChange)
	local h, s, v = Color3.toHSV(default or Color3.fromRGB(180,100,80))
	h = math.clamp(h, 0, 1); s = math.clamp(s, 0, 1); v = math.clamp(v, 0, 1)

	local row = newFrame(parent, UDim2.new(1,0,0,30), nil, T.White)
	row.BackgroundTransparency = 1
	newLabel(row, labelText, UDim2.new(1,-54,1,0), UDim2.new(0,10,0,0), T.Text, 11, false, true)

	local swatchBtn = newButton(row, "", UDim2.new(0,32,0,16),
		UDim2.new(1,-42,0.5,-8), Color3.fromHSV(h,s,v), T.Text, 10)
	corner(swatchBtn, 5)
	stroke(swatchBtn, T.Border, 1)

	local POP_W, POP_H = 196, 198
	local popup = newFrame(SG, UDim2.new(0,POP_W,0,POP_H), UDim2.new(0,0,0,0), T.White, "ColorPopup")
	corner(popup, 8)
	stroke(popup, T.Border, 1)
	applyBlend(popup, T.Header, T.BGEnd, 135)
	popup.Visible = false
	popup.ZIndex = 60

	local SQ_Y, SQ_H = 8, 106
	local sqBase = newFrame(popup, UDim2.new(1,-16,0,SQ_H),
		UDim2.new(0,8,0,SQ_Y), Color3.fromHSV(h,1,1), "SVBase")
	corner(sqBase, 5)
	stroke(sqBase, T.Border, 1)
	sqBase.ClipsDescendants = true
	sqBase.ZIndex = 61

	local wOvr = newFrame(sqBase, UDim2.new(1,0,1,0), UDim2.new(0,0,0,0), Color3.fromRGB(255,255,255))
	wOvr.ZIndex = 62
	local wGrad = Instance.new("UIGradient")
	wGrad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(1, 1)
	})
	wGrad.Color = ColorSequence.new(Color3.fromRGB(255,255,255), Color3.fromRGB(255,255,255))
	wGrad.Parent = wOvr

	local bOvr = newFrame(sqBase, UDim2.new(1,0,1,0), UDim2.new(0,0,0,0), Color3.fromRGB(0,0,0))
	bOvr.ZIndex = 63
	local bGrad = Instance.new("UIGradient")
	bGrad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(1, 0)
	})
	bGrad.Rotation = 90
	bGrad.Color = ColorSequence.new(Color3.fromRGB(0,0,0), Color3.fromRGB(0,0,0))
	bGrad.Parent = bOvr

	local svThumb = newFrame(sqBase, UDim2.new(0,12,0,12), UDim2.new(s,-6,1-v,-6),
		Color3.fromRGB(255,255,255), "SVThumb")
	corner(svThumb, 6)
	stroke(svThumb, Color3.fromRGB(90,80,70), 1.5)
	svThumb.ZIndex = 65

	local svHit = Instance.new("TextButton")
	svHit.Size = UDim2.new(1,0,1,0)
	svHit.BackgroundTransparency = 1
	svHit.Text = ""
	svHit.ZIndex = 66
	svHit.Parent = sqBase

	local HUE_Y = SQ_Y + SQ_H + 8
	local hueTrack = newFrame(popup, UDim2.new(1,-16,0,12),
		UDim2.new(0,8,0,HUE_Y), T.SliderBG, "HueTrack")
	corner(hueTrack, 6)
	hueTrack.ZIndex = 61
	local hueGrad = Instance.new("UIGradient")
	hueGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0,    Color3.fromRGB(255,0,0)),
		ColorSequenceKeypoint.new(1/6,  Color3.fromRGB(255,255,0)),
		ColorSequenceKeypoint.new(2/6,  Color3.fromRGB(0,255,0)),
		ColorSequenceKeypoint.new(3/6,  Color3.fromRGB(0,255,255)),
		ColorSequenceKeypoint.new(4/6,  Color3.fromRGB(0,0,255)),
		ColorSequenceKeypoint.new(5/6,  Color3.fromRGB(255,0,255)),
		ColorSequenceKeypoint.new(1,    Color3.fromRGB(255,0,0)),
	})
	hueGrad.Parent = hueTrack

	local hueThumb = newFrame(hueTrack, UDim2.new(0,14,0,14),
		UDim2.new(h,-7,0.5,-7), Color3.fromRGB(255,255,255), "HueThumb")
	corner(hueThumb, 7)
	stroke(hueThumb, T.Border, 1.5)
	hueThumb.ZIndex = 63

	local hueHit = Instance.new("TextButton")
	hueHit.Size = UDim2.new(1,8,0,20)
	hueHit.Position = UDim2.new(0,-4,0.5,-10)
	hueHit.BackgroundTransparency = 1
	hueHit.Text = ""
	hueHit.ZIndex = 64
	hueHit.Parent = hueTrack

	local ROW1_Y = HUE_Y + 12 + 8
	local preview = newFrame(popup, UDim2.new(0,22,0,20),
		UDim2.new(0,8,0,ROW1_Y), Color3.fromHSV(h,s,v), "Preview")
	corner(preview, 4)
	stroke(preview, T.Border, 1)
	preview.ZIndex = 61

	local hexTB = newTextBox(popup, UDim2.new(0,78,0,20), UDim2.new(0,34,0,ROW1_Y))
	hexTB.PlaceholderText = "#000000"
	hexTB.ZIndex = 61

	local closeBtn = newButton(popup, "", UDim2.new(0,20,0,20),
		UDim2.new(1,-28,0,ROW1_Y), T.SidebarHov, T.TextDim, 10)
	closeBtn.ZIndex = 61
	corner(closeBtn, 4)

	local function makeCrossBar(rot)
		local bar = Instance.new("Frame")
		bar.Size = UDim2.new(0, 10, 0, 1.8)
		bar.Position = UDim2.new(0.5, 0, 0.5, 0)
		bar.AnchorPoint = Vector2.new(0.5, 0.5)
		bar.Rotation = rot
		bar.BackgroundColor3 = T.TextDim
		bar.BorderSizePixel = 0
		bar.ZIndex = 62
		bar.Parent = closeBtn
		corner(bar, 1)
		return bar
	end
	local bar1 = makeCrossBar(45)
	local bar2 = makeCrossBar(-45)

	closeBtn.MouseEnter:Connect(function()
		tw(closeBtn, { BackgroundColor3 = T.Sidebar }, 0.1)
		tw(bar1, { BackgroundColor3 = T.Text }, 0.1)
		tw(bar2, { BackgroundColor3 = T.Text }, 0.1)
	end)
	closeBtn.MouseLeave:Connect(function()
		tw(closeBtn, { BackgroundColor3 = T.SidebarHov }, 0.1)
		tw(bar1, { BackgroundColor3 = T.TextDim }, 0.1)
		tw(bar2, { BackgroundColor3 = T.TextDim }, 0.1)
	end)
	closeBtn.MouseButton1Click:Connect(closeActiveDropdown)

	local ROW2_Y = ROW1_Y + 25
	local function makeField(lbl, xOff)
		local l = newLabel(popup, lbl, UDim2.new(0,12,0,18),
			UDim2.new(0,xOff,0,ROW2_Y+1), T.TextDim, 9, true, false)
		l.TextXAlignment = Enum.TextXAlignment.Center
		l.ZIndex = 61
		local tb = newTextBox(popup, UDim2.new(0,40,0,20), UDim2.new(0,xOff+13,0,ROW2_Y))
		tb.ZIndex = 61
		return tb
	end
	local rTB = makeField("R", 8)
	local gTB = makeField("G", 68)
	local bTB = makeField("B", 128)

	local function toHex(c)
		return string.format("#%02X%02X%02X",
			math.floor(c.R*255+0.5), math.floor(c.G*255+0.5), math.floor(c.B*255+0.5))
	end

	local function updateAll(fireCallback)
		local c = Color3.fromHSV(h,s,v)
		swatchBtn.BackgroundColor3 = c
		sqBase.BackgroundColor3    = Color3.fromHSV(h,1,1)
		preview.BackgroundColor3   = c
		hexTB.Text = toHex(c)
		rTB.Text   = tostring(math.floor(c.R*255+0.5))
		gTB.Text   = tostring(math.floor(c.G*255+0.5))
		bTB.Text   = tostring(math.floor(c.B*255+0.5))
		svThumb.Position  = UDim2.new(s,-6,1-v,-6)
		hueThumb.Position = UDim2.new(h,-7,0.5,-7)
		if fireCallback and onChange then onChange(c) end
	end

	swatchBtn.MouseButton1Down:Connect(function() calibrate(swatchBtn) end)
	swatchBtn.MouseButton1Click:Connect(function()
		local wasOpen = (activeDropdown == popup)
		closeActiveDropdown()
		if not wasOpen then
			local ab, sz = swatchBtn.AbsolutePosition, swatchBtn.AbsoluteSize
			local vp = SG.AbsoluteSize
			if vp.X < 200 then vp = Vector2.new(1280, 720) end
			local px = math.clamp(ab.X + sz.X - POP_W, 8, math.max(8, vp.X - POP_W - 8))
			local py = ab.Y + sz.Y + 4
			if py + POP_H > vp.Y - 8 then
				py = math.max(8, ab.Y - POP_H - 4)
			end
			popup.Position = UDim2.new(0, px, 0, py)
			openPopup(popup, swatchBtn)
		end
	end)

	local svDrag = false
	local function doDragSV()
		local m = mouse()
		s = math.clamp((m.X - sqBase.AbsolutePosition.X) / sqBase.AbsoluteSize.X, 0, 1)
		v = 1 - math.clamp((m.Y - sqBase.AbsolutePosition.Y) / sqBase.AbsoluteSize.Y, 0, 1)
		updateAll(true)
	end
	svHit.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 then
			svDrag = true; doDragSV()
		end
	end)

	local hueDrag = false
	local function doDragHue()
		h = math.clamp((mouse().X - hueTrack.AbsolutePosition.X) / hueTrack.AbsoluteSize.X, 0, 1)
		updateAll(true)
	end
	hueHit.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 then
			calibrate(hueHit); hueDrag = true; doDragHue()
		end
	end)

	onChanged(function(inp)
		if inp.UserInputType ~= Enum.UserInputType.MouseMovement then return end
		if svDrag  then doDragSV() end
		if hueDrag then doDragHue() end
	end)
	onEnded(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 then
			svDrag = false; hueDrag = false
		end
	end)

	hexTB.FocusLost:Connect(function()
		local hex = hexTB.Text:gsub("[#%s]", "")
		if #hex == 6 then
			local r = tonumber(hex:sub(1,2), 16)
			local g = tonumber(hex:sub(3,4), 16)
			local b = tonumber(hex:sub(5,6), 16)
			if r and g and b then
				h, s, v = Color3.toHSV(Color3.fromRGB(r,g,b))
			end
		end
		updateAll(true)
	end)

	local function bindRGB(tb, ch)
		tb.FocusLost:Connect(function()
			local n = tonumber(tb.Text)
			if n then
				n = math.clamp(math.floor(n+0.5), 0, 255)
				local c = Color3.fromHSV(h,s,v)
				local r = math.floor(c.R*255+0.5)
				local g = math.floor(c.G*255+0.5)
				local b = math.floor(c.B*255+0.5)
				if ch == "R" then r = n elseif ch == "G" then g = n else b = n end
				h, s, v = Color3.toHSV(Color3.fromRGB(r,g,b))
			end
			updateAll(true)
		end)
	end
	bindRGB(rTB, "R"); bindRGB(gTB, "G"); bindRGB(bTB, "B")

	updateAll(false)
	return row
end


local unloadScript

-- ─── PUBLIC LIBRARY API ───────────────────────────────────
local pages = {}
local currentPage = nil
local tabOrder = {}

local function setRowActive(row, active)
    row.Active = active
    tw(row.Btn, {
        BackgroundTransparency = active and 0.15 or 1,
        TextColor3 = active and T.Text or T.TextDim
    }, 0.12)
    tw(row.Bar, {BackgroundTransparency = active and 0 or 1}, 0.12)
end

local function selectPage(name)
    local page = pages[name]
    if not page then return end
    closeActiveDropdown()
    currentPage = name

    for pageName, data in pairs(pages) do
        data.Holder.Visible = (pageName == name)
        setRowActive(data.Nav, pageName == name)
    end

    ContentScroll.CanvasPosition = Vector2.new(0, 0)
end

local function createPage(name)
    assert(type(name) == "string" and name ~= "", "Tab name must be a non-empty string")
    assert(not pages[name], "A tab named '" .. name .. "' already exists")

    local holder = newFrame(ContentScroll, UDim2.new(1, 0, 0, 1),
        UDim2.new(0, 0, 0, 0), T.White, name .. "_Page")
    holder.BackgroundTransparency = 1
    holder.AutomaticSize = Enum.AutomaticSize.Y
    holder.Visible = false

    local left = newFrame(holder, UDim2.new(0.5, -1, 0, 1),
        UDim2.new(0, 0, 0, 0), T.White, "ColLeft")
    left.BackgroundTransparency = 1
    left.AutomaticSize = Enum.AutomaticSize.Y

    local right = newFrame(holder, UDim2.new(0.5, 0, 0, 1),
        UDim2.new(0.5, 0, 0, 0), T.White, "ColRight")
    right.BackgroundTransparency = 1
    right.AutomaticSize = Enum.AutomaticSize.Y

    local divider = newFrame(holder, UDim2.new(0, 1, 1, 0),
        UDim2.new(0.5, -1, 0, 0), T.Divider, "ColDiv")
    divider.BackgroundTransparency = 0.35

    local leftLayout = Instance.new("UIListLayout")
    leftLayout.SortOrder = Enum.SortOrder.LayoutOrder
    leftLayout.Parent = left

    local rightLayout = Instance.new("UIListLayout")
    rightLayout.SortOrder = Enum.SortOrder.LayoutOrder
    rightLayout.Parent = right

    local nav = newButton(SBScroll, name, UDim2.new(1, 0, 0, 30),
        nil, T.SidebarHov, T.TextDim, 11)
    nav.BackgroundTransparency = 1
    nav.LayoutOrder = #tabOrder + 1
    nav.Font = Enum.Font.GothamMedium
    nav.TextTruncate = Enum.TextTruncate.AtEnd
    nav.TextXAlignment = Enum.TextXAlignment.Left
    corner(nav, 5)

    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 12)
    pad.Parent = nav

    local bar = newFrame(nav, UDim2.new(0, 3, 0, 12),
        UDim2.new(0, 3, 0.5, -6), T.SliderFill, "Bar")
    bar.BackgroundTransparency = 1
    corner(bar, 2)

    local navData = {Btn = nav, Bar = bar, Active = false}
    nav.MouseEnter:Connect(function()
        if not navData.Active then
            tw(nav, {BackgroundTransparency = 0.4, TextColor3 = T.Text}, 0.1)
        end
    end)
    nav.MouseLeave:Connect(function()
        if not navData.Active then
            tw(nav, {BackgroundTransparency = 1, TextColor3 = T.TextDim}, 0.1)
        end
    end)
    nav.MouseButton1Click:Connect(function() selectPage(name) end)

    pages[name] = {
        Holder = holder,
        Left = left,
        Right = right,
        Nav = navData
    }
    table.insert(tabOrder, name)

    local tab = {}
    tab.Name = name

    local function parentFor(column)
        if column == "Right" then return right end
        return left
    end

    function tab:AddSection(title, column)
        return addSection(parentFor(column), title)
    end

    function tab:AddNote(message, column)
        return addNote(parentFor(column), message)
    end

    function tab:AddToggle(label, default, callback, bind, column)
        return addToggle(parentFor(column), label, default, callback, bind)
    end

    function tab:AddSlider(label, minValue, maxValue, defaultValue, decimals, callback, column)
        return addSlider(parentFor(column), label, minValue, maxValue,
            defaultValue, decimals, callback)
    end

    function tab:AddDropdown(label, options, defaultValue, callback, column)
        return addDropdown(parentFor(column), label, options, defaultValue, callback)
    end

    function tab:AddColorPicker(label, defaultColor, callback, column)
        return addColorPicker(parentFor(column), label, defaultColor, callback)
    end

    function tab:AddKeybind(label, defaultKey, options, column)
        return addKeybind(parentFor(column), label, defaultKey, options)
    end

    function tab:Select()
        selectPage(name)
    end

    return tab
end

local Library = {}

function Library:CreateTab(name)
    return createPage(name)
end

function Library:Notify(message)
    warn("[Bump UI] " .. tostring(message))
end

function Library:Destroy()
    if type(unloadScript) == "function" then
        unloadScript()
    end
end

-- Default tab keeps the window useful even before the example adds content.
local defaultTab = createPage("Home")
defaultTab:AddSection("WELCOME")
defaultTab:AddNote("Create tabs and add controls from your LocalScript.")
defaultTab:AddSection("QUICK START")


-- ─── SHOW / HIDE WINDOW ──────────────────────────────────
function setWindowVisible(v)
	shown = v
	if v then
		Win.Visible = true
		winStroke.Enabled = true
		tw(Win, {GroupTransparency = 0}, 0.18)
		tw(winStroke, {Transparency = 0}, 0.18)
	else
		closeActiveDropdown()
		stopListening()
		tw(Win, {GroupTransparency = 1}, 0.15)
		tw(winStroke, {Transparency = 1}, 0.15)
		task.delay(0.17, function()
			if alive and not shown then
				winStroke.Enabled = false -- vien (UIStroke) cua CanvasGroup khong mo theo GroupTransparency
				Win.Visible = false
			end
		end)
	end
end
if CONFIG.ForceUnlockMouse then
	pcall(function()
		RunService:BindToRenderStep("BumpMouseUnlock", Enum.RenderPriority.Camera.Value + 1, function()
			if not alive or not shown then return end
			if UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then return end
			if UIS.MouseBehavior ~= Enum.MouseBehavior.Default then
				UIS.MouseBehavior = Enum.MouseBehavior.Default
			end
			UIS.MouseIconEnabled = true
		end)
	end)
	onUnload(function()
		pcall(function() RunService:UnbindFromRenderStep("BumpMouseUnlock") end)
	end)
end

-- ─── KILL-SWITCH UNLOAD ──────────────────────────────────
unloadScript = function()
	if not alive then return end
	alive = false
	resizing = false
	dragging = false

	for _, fn in ipairs(cleanupCallbacks) do pcall(fn) end
	table.clear(cleanupCallbacks)

	for _, conn in ipairs(connections) do
		if typeof(conn) == "RBXScriptConnection" and conn.Connected then
			conn:Disconnect()
		end
	end
	table.clear(connections)
	table.clear(_changed)
	table.clear(_ended)
	table.clear(binds)
	listening = nil

	closeActiveDropdown()
	if genv.BumpUnload == unloadScript then genv.BumpUnload = nil end
	if SG and SG.Parent then SG:Destroy() end
end
genv.BumpUnload = unloadScript
KillBtn.MouseButton1Click:Connect(unloadScript)

-- ─── INPUT
track(UIS.InputBegan:Connect(function(inp, gpe)
	if not alive then return end
	if inp.UserInputType == Enum.UserInputType.MouseButton1 and activeDropdown then
		local m = mouse()
		if not inside(activeDropdown, m) and not inside(activeOwner, m) then
			closeActiveDropdown()
		end
	end
end))


-- Toggle UI with the configured key.
track(UIS.InputBegan:Connect(function(input, gameProcessed)
    if not alive or gameProcessed or UIS:GetFocusedTextBox() then return end
    if input.UserInputType == Enum.UserInputType.Keyboard
        and input.KeyCode == CONFIG.ToggleKey then
        setWindowVisible(not shown)
    end
end))

-- ─── LOADER 
task.spawn(function()
	local loader
	if CONFIG.ShowLoader then
		loader = Instance.new("CanvasGroup")
		loader.Name = "Loader"
		loader.Size = UDim2.new(0,290,0,128)
		loader.Position = UDim2.new(0.5,-145,0.5,-64)
		loader.BackgroundColor3 = T.BG; loader.BorderSizePixel = 0
		loader.GroupTransparency = 1
		loader.Parent = SG
		corner(loader, 12)
		local lStroke = stroke(loader, T.Border, 1)
		applyBlend(loader, T.BG, T.BGEnd, 135)

		local img = Instance.new("ImageLabel")
		img.Size = UDim2.new(0,54,0,54); img.Position = UDim2.new(0,16,0,16)
		img.BackgroundColor3 = T.SidebarHov; img.BorderSizePixel = 0
		img.Image = CONFIG.LoaderImageId; img.ScaleType = Enum.ScaleType.Fit
		img.Parent = loader; corner(img, 8)

		newLabel(loader, "Bump", UDim2.new(1,-96,0,22), UDim2.new(0,84,0,20), T.Text, 16, true, false)
		local status = newLabel(loader, "Initializing...", UDim2.new(1,-96,0,16),
			UDim2.new(0,84,0,44), T.TextDim, 11, false, false)

		local track_ = newFrame(loader, UDim2.new(1,-32,0,6), UDim2.new(0,16,1,-32), T.SliderBG)
		corner(track_, 3)
		local fill = newFrame(track_, UDim2.new(0,0,1,0), UDim2.new(0,0,0,0), T.SliderFill)
		corner(fill, 3)
		local pct = newLabel(loader, "0%", UDim2.new(0,40,0,14), UDim2.new(1,-56,1,-52),
			T.TextDim, 10, false, false)
		pct.TextXAlignment = Enum.TextXAlignment.Right

		tw(loader, {GroupTransparency = 0}, 0.2)

		local assetsDone = false
		task.spawn(function()
			pcall(function() ContentProvider:PreloadAsync({BgImage, img}) end)
			assetsDone = true
		end)

		local MIN_TIME = CONFIG.LoaderTime
		local t0 = os.clock()
		while alive do
			local e = os.clock() - t0
			local p = math.clamp(e / MIN_TIME, 0, 1)
			fill.Size = UDim2.new(p, 0, 1, 0)
			pct.Text = math.floor(p*100) .. "%"
			status.Text = p < 0.4 and "Initializing..." or (p < 0.85 and "Loading assets..." or "Almost ready...")
			if p >= 1 then break end
			task.wait()
		end
		local waited = 0
		while alive and not assetsDone and waited < 0.5 do
			waited = waited + task.wait()
		end
		if not alive then return end
		tw(loader, {GroupTransparency = 1}, 0.2)
		tw(lStroke, {Transparency = 1}, 0.2)
		task.wait(0.22)
		if loader then loader:Destroy() end
	end

	if not alive then return end
	uiReady = true
	setWindowVisible(true)
end)

return Library
