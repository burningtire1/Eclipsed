# Eclipsed Architecture

This guide is for anyone (human or AI) changing the library itself. If you only want to use it, read [API.md](API.md).

## The golden rule

**Edit `src/`, then run the build.** `dist/Eclipsed.lua` is generated, so changes made directly to it get overwritten.

```powershell
node tools/build.js
```

The build wraps every file in `src/` as a module and writes one file, `dist/Eclipsed.lua`. It fails if any `require("...")` points to a module that doesn't exist. Commit `src/` and `dist/` together.

## How the bundle works

Each `src/<path>.lua` becomes a module named `<path>`, for example `src/Elements/Toggle.lua` becomes `"Elements/Toggle"`. Inside the bundle, a local `require(name)` loads a module once and caches it. The bundle ends with `return require("Main")`.

Every source file is a chunk that ends with `return <something>`. Modules that only add methods to shared tables `return true`.

## Module map

| Module | Responsibility | Requires |
|---|---|---|
| `Library` | The public table and shared state (Flags, Options, Windows, keybind list, unload hooks). Requires nothing | none |
| `Services` | Roblox services (via `cloneref` when available), the `FS` file helpers, `ProtectGui`, `GetEnv`, `SetClipboard` | none |
| `Style` | Every size, radius, spacing, animation, icon name and string. `Style.Apply`, `Style.Duration` | Library |
| `Theme` | Colour presets, the active palette, and the registry that recolours bound instances | Library, Services, Style |
| `Util` | `Create`, `Text`, `Corner`, `Stroke`, `Padding`, `List`, `Tween`, `Hover`, drag and input handling, key names, `Image`/`WebImage`, misc helpers | Library, Services, Theme, Style |
| `Icons` | Molto loading, `Icons.Get` / `Apply` / `Create` / `Button` | Util, Theme |
| `Logo` | The Eclipsed logo drawn with rotated frames | Util |
| `Config` | Saving and loading (one instance per window) | Library, Services |
| `Classes` | Empty class tables: Window, Category, Tab, Section, Panel, Element | none |
| `Elements/Base` | The Element class, `Mixin` (all element constructors live here), `Base.New`, `Base.Row`, `Base.Title`, `Base.Desc` | Library, Theme, Util, Icons, Classes |
| `Elements/*` | One file per element type. Each adds `Mixin:AddX` | Base and the core modules |
| `Notifications` | `Library:Notify` | Library, Services, Theme, Style, Util, Icons |
| `Window/Window` | `Library:CreateWindow`, the window shell, profile, logo, scale, visibility, search, destroy | most core modules |
| `Window/Tab` | Categories, tabs, sections, the two-column layout | Theme, Style, Util, Icons, Classes |
| `Window/Extras` | Tooltip, watermark, keybind list, mobile button, panels, dialogs | core modules |
| `Settings` | `Window:AddSettingsTab` | Library, Services, Theme, Config, Classes |
| `Main` | Requires everything, sets up global input (keybinds, menu key), public helpers, `Unload` | everything |

Requires only point downward, so `Library` and `Services` never require anything. This keeps the dependency graph free of cycles. Classes shared between files (`Window`, `Section`...) live in `Classes`, so for example `Tab.lua` can add `Window:AddTab` without requiring `Window.lua`.

## Key mechanisms

### Creating instances

`Util.Create(className, props, children)` applies sensible defaults (no border, Builder Sans font, an empty `Text` on buttons), sets the props, binds the `Theme` prop, scales text by `Style.TextScale`, adds the children, and parents the instance last.

```lua
Create("Frame", {
	Size = UDim2.new(1, 0, 0, 30),
	Theme = { BackgroundColor3 = "Element" },  -- theme key, recoloured on theme change
	Parent = parent,
}, { Util.Corner("Element"), Util.Stroke("Border") })
```

Never assign theme colours directly. Use the `Theme` prop, or `Theme.Set(obj, prop, key, tweenTime)` for state changes such as checked versus unchecked. That way, changing the theme later recolours everything correctly.

`Util.Corner` takes a number or a style key: `"Window"`, `"Section"`, `"Element"` or `"Small"`.

### Elements

Every constructor follows the same shape:

```lua
function Mixin:AddThing(a, b)
	local flag, options = Base.ParseArgs(a, b)        -- supports ("Flag", {...}) and ({ Flag = ... })
	local element = Base.New(self, "Thing", flag, options)  -- creates Root + Inner (vertical list)
	-- build the UI inside element.Inner (Base.Row / Base.Title / Base.Desc help)
	element.Value = options.Default

	function element:Get() return self.Value end
	function element:Set(value, silent)
		self.Value = value
		-- update visuals
		self:_Emit(self.Value, silent)               -- flag, callback, listeners, dependents, autosave
		return self
	end
	function element:Serialize() return self.Value end       -- what gets saved (JSON-safe)
	function element:Deserialize(value) self:Set(value) end  -- how saved data is applied

	return element:_Finish()                          -- registers the flag and applies the saved value
end
```

* `_Finish` registers the element in `Library.Options` when it has a flag and a `Get` method, then asks the window's `Config` to apply any saved value. Elements without a flag (buttons, labels) are never saved.
* `_Emit` writes `Library.Flags[flag]`, runs `Callback` and the `OnChanged` listeners through `Library:_SafeCall` (in a new thread, with errors caught), updates any `DependsOn` watchers, and schedules an autosave.
* Apply defaults without calling `_Emit`, so creating an element doesn't trigger a save or fire its callback.
* Don't put a layout inside `element.Root` directly. Use `element.Inner`, because the lock overlay is a sibling of `Inner`.
* Elements nested inside another element's row (toggle keybinds and colour pickers) use `Base.Detached`, which has no Root or container. Their chip or swatch becomes the Root.

### Input

There is one set of global connections, made in `Library:_Init`:

* `Util.InitInput` dispatches mouse and touch dragging to the active drag handlers. `Util.BindDrag(obj, onMove, onEnd)` and `Util.MakeDraggable(handle, target)` register through it.
* `Main.lua` handles keybind listening (when a chip waits for a key), the menu toggle key, and keybind presses and releases. It ignores input while a text box is focused.

Use `Util.Pointer(input)` for screen positions. Every ScreenGui uses `IgnoreGuiInset = true`, so the pointer lines up with `AbsolutePosition`.

### Scaling

Each window holds a list of `UIScale`s (the window and any panels) in `window._scales`. `_ApplyScale` multiplies the user scale by an auto-fit factor. Anything that converts `AbsoluteSize` back into offsets must divide by `window._scale`.

### Saving

`Config.new` reads `settings.json` and the autoload config into `Pending`. `_Apply` (called from `_Finish`) pulls each element's value out of `Pending` or `Meta.Interface`. `_Changed` (called from `_Emit`) debounces saves. `Collect` merges registered elements with any pending values that haven't been claimed yet, so data for elements created later is never lost.

### Theming

`Theme._registry[instance] = { property = key }`. `Theme.Refresh` reapplies every binding and drops destroyed instances (`Parent == nil`). The registry uses strong keys on purpose: weak tables keyed by Instances can lose entries while the instance still exists.

### Cleanup

Connections on long-lived services belong in `window:_Track(connection)` (per window) or `Library:_Connect(signal, fn)` (global). `Window:Destroy` and `Library:Unload` disconnect them. Connections on the library's own instances die with those instances.

## Conventions

* Write plain Lua 5.1 syntax inside Luau: no `+=`, `continue`, type annotations or backtick strings. The syntax check uses a Lua parser, and the bundle has to run on every executor.
* Use tabs for indentation, PascalCase for public methods and options, and camelCase for locals. Internal methods start with `_`.
* Every new size, string or icon used by the UI belongs in `Style`, so users can customise it.
* Every new colour use should go through a theme key.
* Guard executor-only functions (`writefile`, `getcustomasset`, `gethui`...) with `typeof(fn) == "function"` and degrade gracefully.
* Document new options in the header comment of the source file and in `docs/API.md` and `llms.txt`.

## Adding a new element (checklist)

1. Create `src/Elements/MyThing.lua` following the constructor shape above.
2. Add `require("Elements/MyThing")` to `src/Main.lua`.
3. Use theme keys and `Style` values, not hard-coded colours or sizes.
4. Add the element to `docs/API.md`, `llms.txt` and (if useful) `Example.lua`.
5. Run `node tools/build.js`, test in an executor, then commit `src/` and `dist/` together.

## Releasing

1. Update `Version` in `src/Library.lua` if the change is notable.
2. Run `node tools/build.js`.
3. Commit and push. Users on the `main` URL get the update within about 5 minutes (GitHub's cache).
