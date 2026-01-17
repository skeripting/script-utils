--[[
	SearchBar.lua

	A tiny OOP wrapper around a `TextBox` that turns it into a reusable “search bar”.

	What it does:
	- Listens for text changes and calls an optional `onChanged(text)` callback.
	- Detects Enter/Return submission (when focus is lost due to Enter) and calls an
	  optional `onSubmitted(text)` callback.
	- Optionally clears the TextBox after submission.

	Basic setup:
	1) Create a TextBox in a ScreenGui (or any UI).
	2) Require this module.
	3) Call `SearchBar.new(textBox, options)`.

	Example:
	local SearchBar = require(path.To.SearchBar)

	local search = SearchBar.new(myTextBox, {
		onChanged = function(text)
			print("Typing:", text)
		end,
		onSubmitted = function(text)
			print("Submitted:", text)
		end,
		clearOnSubmit = true,
	})

	API:
	- SearchBar.new(textBox: TextBox, options: SearchBarOptions?) -> SearchBar
	- SearchBar:GetText() -> string
	- SearchBar:SetChangedFn(fn: (text: string) -> ()) -> ()
	- SearchBar:SetSubmittedFn(fn: (text: string) -> ()) -> ()
]]

local Maid = require(game.ReplicatedStorage.Maid)

local SearchBar = {}
SearchBar.__index = SearchBar

export type SearchBarOptions = {
	-- Fired whenever the TextBox.Text changes
	onChanged: ((text: string) -> ())?,

	-- Fired when the user submits (presses Enter)
	onSubmitted: ((text: string) -> ())?,

	-- If true, clear the TextBox after submitting
	clearOnSubmit: boolean?,
}

export type SearchBar = {
	obj: TextBox,
	_maid: any,

	_onSubmitted: ((text: string) -> ())?,
	_onChanged: ((text: string) -> ())?,

	GetText: (self: SearchBar) -> string,
	SetChangedFn: (self: SearchBar, fn: (text: string) -> ()) -> (),
	SetSubmittedFn: (self: SearchBar, fn: (text: string) -> ()) -> (),
}

function SearchBar.new(obj: TextBox, options: SearchBarOptions?): SearchBar
	local self = setmetatable({}, SearchBar) :: any

	self.obj = obj
	self._maid = Maid.new()

	self._onSubmitted = options and options.onSubmitted or nil
	self._onChanged = options and options.onChanged or nil

	self._maid:GiveTask(self.obj:GetPropertyChangedSignal("Text"):Connect(function()
		local cb = self._onChanged
		if cb then
			cb(self.obj.Text)
		end
	end))

	self._maid:GiveTask(self.obj.FocusLost:Connect(function(enterPressed: boolean)
		if not enterPressed then
			return
		end

		local submittedText = self.obj.Text
		local onSubmitted = self._onSubmitted
		if onSubmitted then
			onSubmitted(submittedText)
		end

		if options and options.clearOnSubmit then
			self.obj.Text = ""
		end
	end))

	return self :: SearchBar
end

function SearchBar:GetText(): string
	return self.obj.Text
end

function SearchBar:SetChangedFn(newChangedFn: (text: string) -> ())
	self._onChanged = newChangedFn
end

function SearchBar:SetSubmittedFn(newSubmittedFn: (text: string) -> ())
	self._onSubmitted = newSubmittedFn
end

return SearchBar
