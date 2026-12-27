require("git"):setup({
	-- Order of status signs showing in the linemode
	order = 1500,
})

-- Flat bars: every colour comes from the flavour
local icons = { logo = "󰇥", directory = "", line = "" }

-- Tab labels as number│icon name
function Tabs:redraw()
	if self.height() < 1 then
		return {}
	end

	local style = self:style()
	local lines, pos = {}, 0
	local max = math.floor(self:inner_width() / #cx.tabs)
	for i = 1, #cx.tabs do
		local text = i == cx.tabs.idx and style.active or style.inactive
		local number = string.format(" %d│", i)
		local icon = icons.directory .. " "
		local room = math.max(max - ui.width(number) - ui.width(icon) - 1, 1)
		lines[i] = ui.Line({
			ui.Span(number):style(text),
			ui.Span(icon):style(th.mgr.cwd),
			ui.Span(ui.truncate(cx.tabs[i].name, { max = room }) .. " "):style(text),
		})
		self._offsets[i], pos = pos, pos + lines[i]:width()
	end

	return {
		ui.Text(""):area(self._area):style(style.inactive),
		ui.Line(lines):area(self._area),
	}
end

-- Logo and full mode name
function Status:mode()
	local mode = tostring(self._tab.mode):upper()
	return ui.Line(ui.Span(" " .. icons.logo .. " " .. mode .. " "):style(self:style().main))
end

function Status:position()
	local length = #self._current.files
	local position = math.min(self._current.cursor + 1, length)
	return ui.Line(ui.Span(string.format(" %s %d/%d ", icons.line, position, length)):style(th.mgr.cwd))
end

-- Give the top row the background of the other bars
local header_redraw = Header.redraw
function Header:redraw()
	local elements = header_redraw(self)
	local background = ui.Style():bg(th.status.overall:bg())
	table.insert(elements, 1, ui.Text(""):area(self._area):style(background))
	return elements
end
