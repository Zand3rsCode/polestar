-- Lozoria (folder Polestar_Skin_Lozoria; the skin and scheme id stays
-- "lozchat" so the saved choice stays): Polestar in LozChat's colours,
-- through its Skin API. Media paths follow the folder name (ADDON).
--
-- The palette is LozChat's (LozChat/Core.lua, ns.C): deep navy grounds,
-- cool grey text, one blue accent, the selection a blue tint, hairline
-- borders. Fira Sans, as LozChat and LozGuide use (Polestar ships it).
--
-- Two variants:
--   * Rounded (default): Polestar's square fills and border lines are swapped
--     for LozChat's rounded 9-slice textures (Media/, copied from LozChat),
--     in the same colours Polestar chose for them.
--   * Square: the colours only, on Polestar's own square frames.
--
-- How the rounding stays safe: Polestar's fill and border are only hidden
-- (fill() and Theme.Border show them again for the next skin), the hover
-- wash only made clear (hoverWash sets its colour again), and the rounded
-- pieces live in the frame's skin store, which Polestar hides when another
-- skin paints the frame. Nothing here touches Polestar's own files.

local ADDON = ...

local Theme = Polestar and Polestar.Theme
if not (Theme and Theme.RegisterSkin and Theme.RegisterScheme and (Theme.API_VERSION or 0) >= 2) then return end

local MEDIA = "Interface\\AddOns\\" .. ADDON .. "\\Media\\"

local function check(what, ok, message)
	if not ok then
		print(("|cffff8040%s|r: %s refused: %s"):format(ADDON, what, tostring(message)))
	elseif message then
		print(("%s: %s: %s"):format(ADDON, what, message))
	end
end

---------------------------------------------------------------------------
-- LozChat's palette
---------------------------------------------------------------------------
local ACCENT = "#3d87f2"     -- C.accent   0.24 0.53 0.95
local ACCENT_HI = "#66a8ff"  -- C.accentHi 0.40 0.66 1.00

-- The scheme: grounds and the text ladder (also for players who keep
-- Polestar's own skin and only want the colours).
check("scheme lozchat", Theme.RegisterScheme("lozchat", {
	api = 2, name = "Lozoria", addon = ADDON, author = "Lozoria",
	desc = "Deep navy, cool grey text, one blue accent.",
	tokens = {
		bg = "#0e121bf5",       -- C.win
		panel = "#141924fa",    -- C.panel
		panelAlt = "#1c2333",   -- C.hover
		sidebar = "#141924",    -- C.rail
		footer = "#10141e",     -- C.input
		sky = "#18243a",        -- between C.sel and C.panel
		text = "#e6ebf2",       -- C.text
		textDim = "#bfc7d4",
		textMuted = "#99a3b5",  -- C.muted
		ink = "#f2f5fa",        -- C.strong
		-- Polestar's night-sky stars (the header band, and the band it keeps
		-- where zone art is missing even with the band off): none in LozChat.
		star = "#ffffff00",
		shade = "#000000",
		scrim = "#05070b",
		onAccent = "#ffffff",
		shadow = "#00000099",
	},
	accent = ACCENT,
	washes = { border = 0.1, divider = 0.1, selected = 0.12, hover = 0.07 },
}))

-- The skin's own tokens: LozChat's hairlines, its blue selection, its
-- controls and fields.
local TOKENS = {
	accent = ACCENT,
	glow = ACCENT_HI,
	border = "#303b4f",          -- C.edge
	windowBorder = "#303b4f",
	divider = "#333d52a6",       -- C.line
	separator = "#333d52a6",
	rowLine = "#333d5259",
	hover = "#ffffff0f",
	selected = "#3d87f22e",      -- the accent as a tint, like LozChat's selected rows
	control = "#1c2333",
	inputBg = "#10141e",         -- C.input
	haze = "#00000000",
}

---------------------------------------------------------------------------
-- Rounded corners
---------------------------------------------------------------------------
local SLICE = { round = 12, round_line = 12, round_s = 8, round_s_line = 8 }

local function rounded()
	return (Theme.SkinVariant and Theme.SkinVariant("lozchat") or "rounded") == "rounded"
end

local function sliced(frame, file, layer, sub)
	local t = frame:CreateTexture(nil, layer, nil, sub)
	t:SetTexture(MEDIA .. file)
	local m = SLICE[file] or 8
	if t.SetTextureSliceMargins then
		t:SetTextureSliceMargins(m, m, m, m)
		if t.SetTextureSliceMode and Enum and Enum.UITextureSliceMode then
			t:SetTextureSliceMode(Enum.UITextureSliceMode.Stretched)
		end
	end
	t:SetAllPoints(frame)
	return t
end

local function hideOwn(own)
	for _, k in ipairs({ "fill", "line", "hover" }) do
		if own[k] then own[k]:Hide() end
	end
end

-- Polestar paints the frame first (base); then its square fill and border
-- become rounded pieces in the colours it gave them.
local function roundPaint(small)
	local kind = small and "round_s" or "round"
	return function(frame, base, kit)
		base(frame)
		local own = kit.store(frame)
		if frame.psBare then hideOwn(own); return kit.bare(frame) end
		if not rounded() then hideOwn(own); return end
		local d = frame.psSkin

		local bg = d and d.bg
		if bg and bg:IsShown() then
			local r, g, b, a = bg:GetVertexColor()
			bg:Hide()
			own.fill = own.fill or sliced(frame, kind, "BACKGROUND", -7)
			own.fill:SetVertexColor(r, g, b, a)
			own.fill:Show()
		elseif own.fill then
			own.fill:Hide()
		end

		local e = frame.psBorder
		if e and e[1] and e[1]:IsShown() then
			local r, g, b, a = e[1]:GetVertexColor()
			kit.hideBorder(frame)
			own.line = own.line or sliced(frame, kind .. "_line", "BORDER", 7)
			own.line:SetVertexColor(r, g, b, a)
			own.line:Show()
		elseif own.line then
			own.line:Hide()
		end

		-- a button's hover wash, rounded too
		local hv = d and d.hover
		if hv then
			local r, g, b, a = hv:GetVertexColor()
			if a and a > 0 then
				hv:SetVertexColor(r, g, b, 0)
				own.hover = own.hover or sliced(frame, kind, "HIGHLIGHT", 0)
				own.hover:SetVertexColor(r, g, b, a)
				own.hover:Show()
			end
		elseif own.hover then
			own.hover:Hide()
		end
	end
end

local PAINT = {
	window = roundPaint(false), guide = roundPaint(false), toast = roundPaint(false), panel = roundPaint(false),
	button = roundPaint(true), dropdown = roundPaint(true), editbox = roundPaint(true), tile = roundPaint(true),
}

---------------------------------------------------------------------------
-- The quest tree (guide window, both variants): a line in the quest colour
-- from the header person's icon down through that person's own goal rows,
-- a dot and a short tick on each.
--
-- Only the header person's rows join. Polestar's fillCard (UI/GuideFrame.lua)
-- reads with the person: the focus group, the same person's groups on the
-- same visit, and "✓ N done" (their finished goals). Everything else stays
-- off the tree: the persons done before, the "Then:" people (opened or not),
-- field work, grind and dungeon lines. A run broken by any of those stops
-- there; only a run that starts right under the header joins its icon.
-- The one exception: the "✓ <names>" line of the persons done before (and
-- its rows, opened) right under the header. The line passes it by, no tick,
-- stopping short of its glyphs, and the first run joins the icon still.
-- A field-work header (a place: "The Twilight camps") gets the tree too, over
-- its own group's goals only; field work never merges with other groups.
--
-- A quest goal of the "complete" kind is one row with a line per objective
-- (Polestar's UI.GoalLine): the line runs on down to its last objective, a
-- tick on each (before, the line stopped at the first objective).
--
-- Drawn after every fill: guideRender (a new step) and guideLayout (every
-- layout, which follows each refill: a goal ticked or folded, a line
-- opened). All pieces live in Polestar's skin stores, which it hides when
-- another skin takes over; onLeave gives the row glyphs back.
---------------------------------------------------------------------------
-- line: UI units, snapped to whole screen pixels; dot: a filled square.
local TREE = { line = 1.5, dot = 6, gap = 5, alpha = 0.9 }
local kit = Theme.SkinKit
local hidIcons = setmetatable({}, { __mode = "k" }) -- row -> its glyph is hidden under a dot
local renderView = setmetatable({}, { __mode = "k" }) -- parts -> the view guideRender gave
local live = {} -- the live window's step, guide and view (groups don't change within a step)

local function questColor()
	local r, g, b = Theme.Color("quest")
	if type(r) ~= "number" then return 1, 0.88, 0.48 end
	return r, g, b
end

-- As fillCard's personOf: who a group is done with; nil for field work.
local function personOf(grp)
	if type(grp) ~= "table" then return nil end
	if grp.kind == "npc" and grp.npc then return "npc:" .. grp.npc end
	if grp.kind == "object" and grp.object then return "object:" .. grp.object end
	return nil
end

-- Group tables are rebuilt with every step view: the same group by content.
local function sameGroup(a, b)
	if a == b then return true end
	if type(a) ~= "table" or type(b) ~= "table" then return false end
	if a.kind ~= b.kind or a.npc ~= b.npc or a.object ~= b.object or a.name ~= b.name then return false end
	local ga, gb = a.goals, b.goals
	if type(ga) ~= "table" or type(gb) ~= "table" or #ga ~= #gb then return false end
	for i = 1, #ga do
		if ga[i] ~= gb[i] then return false end
	end
	return true
end

-- The step's groups that read with the header -> { [group index] = true },
-- or nil (the group isn't found: e.g. a step with no focus, whose header
-- Polestar makes up from every goal).
local function mineGroups(view, shown)
	local groups = type(view) == "table" and view.groups
	if type(groups) ~= "table" or type(shown) ~= "table" then return nil end
	local fi
	for i, grp in ipairs(groups) do
		if sameGroup(grp, shown) then
			fi = i
			break
		end
	end
	if not fi then return nil end
	local mine = { [fi] = true }
	local me = personOf(groups[fi])
	if me then
		for gi = fi + 1, #groups do
			local who = personOf(groups[gi])
			if not who then break end
			if who == me then mine[gi] = true end
		end
		for gi = fi - 1, 1, -1 do
			local who = personOf(groups[gi])
			if not who then break end
			if who == me then mine[gi] = true end
		end
	end
	return mine
end

local function isLive(parts)
	return Theme.GuideParts and Theme.GuideParts() == parts
end

-- The live window's step view, fetched again only when its step changes (or
-- `fresh`); a copy's (the settings preview) is the one its guideRender gave.
local function viewFor(parts, fresh)
	if not isLive(parts) then return renderView[parts] end
	local E = Polestar.Engine
	local GF = Polestar.UI and Polestar.UI.GuideFrame
	local step = GF and GF.ShownStep and GF.ShownStep()
	if not (step and E and E.GetStepView) then return nil end
	local guide = E.GetGuide and E.GetGuide()
	if fresh or not live.view or live.step ~= step or live.guide ~= guide then
		live.step, live.guide, live.view = step, guide, E.GetStepView(step, true)
	end
	return live.view
end

local PIECES = { "up", "down", "dot", "tick", "stub", "ext" }

local function clear(f)
	local own = kit.store(f)
	for _, k in ipairs(PIECES) do
		if own[k] then own[k]:Hide() end
	end
	for _, t in ipairs(own.xt or {}) do t:Hide() end
	if hidIcons[f] then
		hidIcons[f] = nil
		if f.Icon then f.Icon:SetAlpha(1) end
	end
end

local function piece(own, key, parent, layer, sub, file)
	local t = own[key]
	if not t then
		t = parent:CreateTexture(nil, layer, nil, sub)
		t:SetTexture(file or Theme.Media("white"))
		own[key] = t
	end
	t:ClearAllPoints()
	return t
end

-- x of an item's glyph centre, and of its text's left edge (both anchored to
-- the item's top left by Polestar; the house numbers if that ever changes).
local function nodeX(f)
	local p, rel, _, x = f.Icon:GetPoint(1)
	if p == "CENTER" and rel == f and type(x) == "number" then return x end
	return 21.5
end

local function textX(f)
	local _, rel, _, x = f.Text:GetPoint(1)
	if rel == f and type(x) == "number" then return x end
	return 39
end

-- A row whose goal has a line per objective -> the y offsets (from the row's
-- top) of the centres of its 2nd..last text lines, and whether each of those
-- lines is an objective of its own (true unless a long one wrapped: then the
-- line still runs down, without ticks). nil for a one-line goal, or one whose
-- single text only wraps.
local function moreLines(f)
	local fs = f.Text
	if not (fs and fs.GetNumLines and fs.GetStringHeight and fs.GetTop and f.GetTop) then return nil end
	local n = fs:GetNumLines()
	if type(n) ~= "number" or n < 2 then return nil end
	local text = fs.psCounted or (fs.GetText and fs:GetText())
	if type(text) ~= "string" then return nil end
	local _, breaks = text:gsub("\n", "")
	if breaks < 1 then return nil end
	local top, ftop, h = fs:GetTop(), f:GetTop(), fs:GetStringHeight()
	if type(top) ~= "number" or type(ftop) ~= "number" or type(h) ~= "number" or h <= 0 then return nil end
	local lh = h / n
	local ys = {}
	for j = 2, n do ys[#ys + 1] = (top - ftop) - (j - 0.5) * lh end
	return ys, n == breaks + 1
end

-- A goal row stays in the tree; a summary line only as the person's own "✓ N done".
local function inTree(f, mine)
	if f.psLine then return f.psKey == "done" end
	local g = f.psGoal
	return type(g) == "table" and mine[g.group] == true
end

-- The "✓ <names>" line of the persons done before (and its rows, opened) sits
-- between the header and the person's goals: the line passes it by, no tick.
local function passable(f)
	if f.psLine then return f.psKey == "before" end
	return type(f.psGoal) == "table"
end

local function passBy(f, x, W, r, g, b, A)
	local own = kit.store(f)
	local gap = f.Icon:GetHeight() / 2 + 2
	local t = piece(own, "up", f, "BORDER", 1)
	t:SetPoint("TOP", f, "TOPLEFT", x, 0)
	t:SetPoint("BOTTOM", f.Icon, "CENTER", 0, gap)
	t:SetWidth(W)
	t:SetVertexColor(r, g, b, A)
	t:Show()
	t = piece(own, "down", f, "BORDER", 1)
	t:SetPoint("TOP", f.Icon, "CENTER", 0, -gap)
	t:SetPoint("BOTTOM", f, "BOTTOMLEFT", x, 0)
	t:SetWidth(W)
	t:SetVertexColor(r, g, b, A)
	t:Show()
end

-- The header's stub shows while the tree's run is in the goals area's sight.
local stubState = setmetatable({}, { __mode = "k" }) -- scroll frame -> { stub, last }
local function syncStub(sf)
	local s = stubState[sf]
	if not (s and s.stub and s.on) then return end
	local scrolled = sf.GetVerticalScroll and (sf:GetVerticalScroll() or 0) > 0.5
	local bottom, top = s.last:GetBottom(), sf:GetTop()
	s.stub:SetShown(not scrolled or not (bottom and top) or bottom < top - 1)
end

local function draw(parts, view)
	local sf = parts and parts.goals
	local child = sf and sf.Child
	local person = parts and parts.person
	if not (child and person and person.Icon) then return end
	local items = {}
	for _, f in ipairs({ child:GetChildren() }) do
		if (f.psGoal ~= nil or f.psLine) and f.Icon then
			clear(f)
			if f:IsShown() and type(f.psAt) == "number" then items[#items + 1] = f end
		end
	end
	clear(person)
	local s = stubState[sf]
	if s then s.on = false end
	if not (view and person:IsShown()) then return end
	local mine = mineGroups(view, person.psGroup)
	if not mine and isLive(parts) then
		view = viewFor(parts, true)
		mine = mineGroups(view, person.psGroup)
	end
	if not mine then return end
	table.sort(items, function(a, b) return a.psAt < b.psAt end)

	local r, g, b = questColor()
	-- Whole screen pixels, so every segment snaps alike and the line stays straight.
	local ppu = Theme.PixelsPerUnit and Theme.PixelsPerUnit(child) or nil
	local W = TREE.line
	if type(ppu) == "number" and ppu > 0 then W = math.max(1, math.floor(TREE.line * ppu + 0.5)) / ppu end
	local A = TREE.alpha
	local i, firstRun = 1, true
	while i <= #items do
		if not inTree(items[i], mine) then
			i = i + 1
		else
			local first, last = i, i
			while last < #items and inTree(items[last + 1], mine) do last = last + 1 end
			local joined = first == 1
			-- Only the before line (and its rows) above the first run: pass it by.
			if not joined and firstRun and items[1].psLine and items[1].psKey == "before" then
				joined = true
				for k = 1, first - 1 do
					if not passable(items[k]) then joined = false break end
				end
				if joined then
					local x = nodeX(items[first])
					for k = 1, first - 1 do passBy(items[k], x, W, r, g, b, A) end
				end
			end
			for k = first, last do
				local f = items[k]
				local own = kit.store(f)
				local x = nodeX(f)
				local goal = not f.psLine and f.psGoal or nil
				local dotted = goal ~= nil and goal.status ~= "done" and goal.status ~= "skipped" and not goal.dismissed
				-- The line stops short of a glyph that stays (a check, a skip, the done line's).
				local gap = dotted and 0 or (f.Icon:GetHeight() / 2 + 2)
				if k > first or joined then
					local t = piece(own, "up", f, "BORDER", 1)
					t:SetPoint("TOP", f, "TOPLEFT", x, 0)
					t:SetPoint("BOTTOM", f.Icon, "CENTER", 0, gap)
					t:SetWidth(W)
					t:SetVertexColor(r, g, b, A)
					t:Show()
				end
				if k < last then
					local t = piece(own, "down", f, "BORDER", 1)
					t:SetPoint("TOP", f.Icon, "CENTER", 0, -gap)
					t:SetPoint("BOTTOM", f, "BOTTOMLEFT", x, 0)
					t:SetWidth(W)
					t:SetVertexColor(r, g, b, A)
					t:Show()
				end
				if goal then
					local t = piece(own, "tick", f, "BORDER", 1)
					t:SetPoint("LEFT", f.Icon, "CENTER", gap, 0)
					t:SetSize(math.max(2, textX(f) - TREE.gap - x - gap), W)
					t:SetVertexColor(r, g, b, A)
					t:Show()
					-- the objectives under the first: the line runs on, a tick on each
					local ys, each = moreLines(f)
					if ys then
						if k == last then
							local e = piece(own, "ext", f, "BORDER", 1)
							e:SetPoint("TOP", f.Icon, "CENTER", 0, -gap)
							e:SetPoint("BOTTOM", f, "TOPLEFT", x, ys[#ys])
							e:SetWidth(W)
							e:SetVertexColor(r, g, b, A)
							e:Show()
						end
						if each then
							own.xt = own.xt or {}
							for j, y in ipairs(ys) do
								local xt = own.xt[j]
								if not xt then
									xt = f:CreateTexture(nil, "BORDER", nil, 1)
									xt:SetTexture(Theme.Media("white"))
									own.xt[j] = xt
								end
								xt:ClearAllPoints()
								xt:SetPoint("LEFT", f, "TOPLEFT", x, y)
								xt:SetSize(math.max(2, textX(f) - TREE.gap - x), W)
								xt:SetVertexColor(r, g, b, A)
								xt:Show()
							end
						end
					end
				end
				if dotted then
					local d = piece(own, "dot", f, "ARTWORK", 7)
					d:SetSize(TREE.dot, TREE.dot)
					d:SetPoint("CENTER", f.Icon, "CENTER", 0, 0)
					d:SetVertexColor(r, g, b, 1)
					d:Show()
					f.Icon:SetAlpha(0)
					hidIcons[f] = true
				end
			end
			if joined then
				-- On the rows' x, not the header icon's centre: Polestar sets that
				-- icon half a unit left of the row glyphs, which bent the line.
				local icon = person.Icon
				local x = nodeX(items[first])
				local _, _, _, _, iy = icon:GetPoint(1)
				local top = (type(iy) == "number" and iy or -11) - icon:GetHeight() - 3
				local t = piece(kit.store(person), "stub", person, "BORDER", 1)
				t:SetPoint("TOP", person, "TOPLEFT", x, top)
				t:SetPoint("BOTTOM", person, "BOTTOMLEFT", x, 0)
				t:SetWidth(W)
				t:SetVertexColor(r, g, b, A)
				t:Show()
				if not s then
					s = {}
					stubState[sf] = s
					if sf.HasScript and sf:HasScript("OnVerticalScroll") then
						sf:HookScript("OnVerticalScroll", function(self) syncStub(self) end)
					end
				end
				s.stub, s.last, s.on = t, items[last], true
				syncStub(sf)
			end
			firstRun = false
			i = last + 1
		end
	end
end

-- An error in a Polestar hook turns the whole skin off for the session: the
-- tree's own errors only drop the tree, said once in chat.
local treeBroken = false
local function safeDraw(parts, view)
	if treeBroken then return end
	local ok, err = pcall(draw, parts, view)
	if not ok then
		treeBroken = true
		print(("|cffff8040%s|r: quest tree off for this session: %s"):format(ADDON, tostring(err)))
	end
end

-- On a cold client start (not after /reload) Forever can draw a string blank
-- the first time its font is used, and keeps it blank until its text changes
-- (Polestar, Theme.RetextLater). Polestar sets its hub windows' strings again
-- a frame after they show, but not the guide window's: here that is done
-- after every render (the window's OnShow renders too), and in the first
-- seconds of the session once more a little later, while the font loads.
local START = GetTime and GetTime() or 0
local function retext(window)
	if not (window and Theme.RetextLater) then return end
	Theme.RetextLater(window)
	if GetTime and C_Timer and C_Timer.After and GetTime() - START < 20 then
		C_Timer.After(0.5, function() Theme.RetextLater(window) end)
		C_Timer.After(2, function() Theme.RetextLater(window) end)
	end
end

local HOOKS = {
	-- A new step (or the settings preview's copy of the window).
	guideRender = function(view, parts)
		if not parts then return end
		pcall(retext, parts.window)
		renderView[parts] = view
		if view and isLive(parts) then
			local E = Polestar.Engine
			local GF = Polestar.UI and Polestar.UI.GuideFrame
			live.step = GF and GF.ShownStep and GF.ShownStep()
			live.guide = E and E.GetGuide and E.GetGuide()
			live.view = view
		end
		safeDraw(parts, view)
	end,
	-- Every layout, after every refill. Takes no room.
	guideLayout = function(parts)
		if not parts then return end
		local ok, view = pcall(viewFor, parts)
		safeDraw(parts, ok and view or nil)
	end,
}

-- Another skin chosen: Polestar hides the pieces; the glyphs come back here.
local function onLeave()
	for f in pairs(hidIcons) do
		if f.Icon then f.Icon:SetAlpha(1) end
	end
	wipe(hidIcons)
end

---------------------------------------------------------------------------
-- The skin
---------------------------------------------------------------------------
check("skin lozchat", Theme.RegisterSkin("lozchat", {
	api = 2,
	name = "Lozoria",
	addon = ADDON,
	author = "Lozoria",
	desc = "Deep navy, rounded panels with hairline borders, one blue accent, Fira Sans, and a quest tree under each quest giver.",
	base = "polestar",
	scheme = "lozchat",
	tokens = TOKENS,
	font = "fira",
	textShadow = false,
	arrow = "3d",
	mapIcons = "polestar",
	paint = PAINT,
	hooks = HOOKS,
	onLeave = onLeave,
	shadow ={ size = 28, drop = 6, alpha = 0.55 },
	variants = {
		{ id = "rounded", name = "Rounded", desc = "Rounded panels and buttons with hairline borders." },
		{ id = "square", name = "Square", desc = "Lozoria's colours on Polestar's own square frames." },
	},
	defaultVariant = "rounded",
	preset = {
		["ui.style"] = "standard", ["ui.band"] = false, ["ui.haze"] = false, ["ui.rim"] = false, ["ui.starAlpha"] = 0,
		["ui.shadow"] = true, ["ui.border"] = true, ["ui.borderSize"] = 1, ["ui.borderAccent"] = false,
	},
}))
