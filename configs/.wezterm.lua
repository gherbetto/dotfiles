-- =============================================================================
-- WezTerm Configuration
-- Cross-platform: Windows (PowerShell) + Linux (bash/zsh)
-- =============================================================================
--
-- LEADER KEY: ALT + q  (timeout: 2s)
-- Press leader first, then the key listed below.
--
-- ── TABS ─────────────────────────────────────────────────────────────────────
--   LEADER + c          New tab
--   LEADER + x          Close current pane (with confirmation)
--   LEADER + b / n      Previous / next tab
--   LEADER + 0–9        Jump to tab by index
--
-- ── PANES ────────────────────────────────────────────────────────────────────
--   LEADER + |          Split horizontally (left/right)
--   LEADER + -          Split vertically (top/bottom)
--   LEADER + h/j/k/l    Navigate panes (vim-style: left/down/up/right)
--   LEADER + H/J/K/L    Resize pane by 5 units (shift + hjkl)
--
-- ── MULTIPLEXER (workspaces) ─────────────────────────────────────────────────
--   Think of workspaces like virtual desktops: each has its own tabs and panes.
--   They persist as long as WezTerm is running, so you can switch between
--   a "work" workspace and a "personal" one without losing anything.
--
--   LEADER + s          Show workspace switcher (fuzzy picker)
--   LEADER + w          Rename current workspace
--   LEADER + N          Create a new named workspace
--
-- ── MISC ─────────────────────────────────────────────────────────────────────
--   LEADER + z          Toggle pane zoom (fullscreen current pane)
--   LEADER + p          Command palette (all WezTerm actions)
--   CTRL + SHIFT + C    Copy selection
--   CTRL + SHIFT + V    Paste
-- =============================================================================

local wezterm = require("wezterm")
local config = wezterm.config_builder()
local act = wezterm.action

-- =============================================================================
-- Platform Detection
-- =============================================================================

local is_windows = wezterm.target_triple:find("windows") ~= nil
local is_linux   = wezterm.target_triple:find("linux") ~= nil

-- =============================================================================
-- Shell
-- =============================================================================

if is_windows then
    config.default_prog = { "pwsh.exe", "-NoLogo" }
elseif is_linux then
    -- Uses your $SHELL env var; falls back to bash
    config.default_prog = { os.getenv("SHELL") or "/bin/bash" }
end

-- =============================================================================
-- Font & Size
-- =============================================================================

config.font = wezterm.font("Lilex Nerd Font")
config.font_size = is_windows and 12 or 13   -- Linux often needs a touch larger

-- =============================================================================
-- Colors
-- =============================================================================

-- Named palette so tab/status formatting below can reference real values.
-- Swap color_scheme to anything from https://wezfurlong.org/wezterm/colorschemes/
config.color_scheme = "OneDark (base16)"

-- Colors used in the custom tab bar and leader indicator.
-- These are pulled from OneDark; update them if you change color_scheme.
local colors = {
    bg          = "#282c34",   -- editor background
    fg          = "#abb2bf",   -- default text
    active_bg   = "#61afef",   -- active tab background (blue)
    active_fg   = "#282c34",   -- active tab text (dark)
    inactive_bg = "#3e4451",   -- inactive tab background
    inactive_fg = "#5c6370",   -- inactive tab text
    leader_bg   = "#e5c07b",   -- leader indicator background (yellow)
    leader_fg   = "#282c34",   -- leader indicator text
}

-- =============================================================================
-- Tab Bar
-- =============================================================================

config.use_fancy_tab_bar              = false
config.tab_bar_at_bottom              = true
config.hide_tab_bar_if_only_one_tab   = false
config.tab_and_split_indices_are_zero_based = true

-- Override the tab bar background to match the editor bg
config.colors = {
    tab_bar = {
        background = colors.bg,
        new_tab          = { bg_color = colors.inactive_bg, fg_color = colors.inactive_fg },
        new_tab_hover    = { bg_color = colors.active_bg,   fg_color = colors.active_fg },
    },
}

-- Custom tab title: shows workspace name + tab index + process name
wezterm.on("format-tab-title", function(tab, _, _, _, _, max_width)
    local title = tab.tab_index .. ": " .. (tab.tab_title ~= "" and tab.tab_title or tab.active_pane.title)
    title = " " .. wezterm.truncate_right(title, max_width - 2) .. " "

    if tab.is_active then
        return {
            { Background = { Color = colors.active_bg } },
            { Foreground = { Color = colors.active_fg } },
            { Text = title },
        }
    else
        return {
            { Background = { Color = colors.inactive_bg } },
            { Foreground = { Color = colors.inactive_fg } },
            { Text = title },
        }
    end
end)

-- =============================================================================
-- Leader & Status Bar
-- =============================================================================

config.leader = { key = "q", mods = "ALT", timeout_milliseconds = 2000 }

-- Left status: shows current workspace name; turns yellow when leader is active
wezterm.on("update-status", function(window, _)
    local workspace = window:active_workspace()
    local is_active = window:leader_is_active()

    local bg = is_active and colors.leader_bg or colors.inactive_bg
    local fg = is_active and colors.leader_fg or colors.fg
    local icon = is_active and " 🌊 " or "  "
    local label = icon .. workspace .. " "

    window:set_left_status(wezterm.format({
        { Background = { Color = bg } },
        { Foreground = { Color = fg } },
        { Attribute = { Intensity = "Bold" } },
        { Text = label },
    }))
end)

-- =============================================================================
-- Keybindings
-- =============================================================================

config.keys = {

    -- ── Tabs ─────────────────────────────────────────────────────────────────
    { mods = "LEADER", key = "c", action = act.SpawnTab("CurrentPaneDomain") },
    { mods = "LEADER", key = "x", action = act.CloseCurrentPane({ confirm = true }) },
    { mods = "LEADER", key = "b", action = act.ActivateTabRelative(-1) },
    { mods = "LEADER", key = "n", action = act.ActivateTabRelative(1) },

    -- ── Pane splitting ───────────────────────────────────────────────────────
    { mods = "LEADER", key = "|", action = act.SplitHorizontal({ domain = "CurrentPaneDomain" }) },
    { mods = "LEADER", key = "-", action = act.SplitVertical({ domain = "CurrentPaneDomain" }) },

    -- ── Pane navigation (vim-style) ──────────────────────────────────────────
    { mods = "LEADER", key = "h", action = act.ActivatePaneDirection("Left") },
    { mods = "LEADER", key = "j", action = act.ActivatePaneDirection("Down") },
    { mods = "LEADER", key = "k", action = act.ActivatePaneDirection("Up") },
    { mods = "LEADER", key = "l", action = act.ActivatePaneDirection("Right") },

    -- ── Pane resizing (SHIFT + hjkl) ─────────────────────────────────────────
    { mods = "LEADER|SHIFT", key = "H", action = act.AdjustPaneSize({ "Left",  5 }) },
    { mods = "LEADER|SHIFT", key = "J", action = act.AdjustPaneSize({ "Down",  5 }) },
    { mods = "LEADER|SHIFT", key = "K", action = act.AdjustPaneSize({ "Up",    5 }) },
    { mods = "LEADER|SHIFT", key = "L", action = act.AdjustPaneSize({ "Right", 5 }) },

    -- ── Pane zoom ────────────────────────────────────────────────────────────
    -- Zooms the current pane to fill the window; press again to restore.
    { mods = "LEADER", key = "z", action = act.TogglePaneZoomState },

    -- ── Multiplexer: workspaces ───────────────────────────────────────────────
    -- Workspaces are independent groups of tabs. Think of them as projects:
    -- one for "work", one for "personal", etc. They stay alive in the background.

    -- Fuzzy picker to switch between existing workspaces
    { mods = "LEADER", key = "s", action = act.ShowLauncherArgs({ flags = "WORKSPACES" }) },

    -- Rename the current workspace
    {
        mods = "LEADER",
        key = "w",
        action = act.PromptInputLine({
            description = "Rename workspace:",
            action = wezterm.action_callback(function(window, _, line)
                if line then window:active_workspace():set_name(line) end
            end),
        }),
    },

    -- Create a new named workspace (opens a prompt, then spawns it)
    {
        mods = "LEADER",
        key = "N",
        action = act.PromptInputLine({
            description = "New workspace name:",
            action = wezterm.action_callback(function(window, pane, line)
                if line and #line > 0 then
                    -- SwitchToWorkspace creates the workspace if it doesn't exist
                    window:perform_action(
                        act.SwitchToWorkspace({ name = line }),
                        pane
                    )
                end
            end),
        }),
    },

    -- ── Misc ─────────────────────────────────────────────────────────────────
    { mods = "LEADER", key = "p", action = act.ActivateCommandPalette },
}

-- LEADER + 0–9: jump to tab by index
for i = 0, 9 do
    table.insert(config.keys, {
        mods = "LEADER",
        key = tostring(i),
        action = act.ActivateTab(i),
    })
end

-- =============================================================================
-- Misc
-- =============================================================================

config.window_padding = { left = 8, right = 8, top = 6, bottom = 0 }
config.scrollback_lines = 10000
config.audible_bell = "Disabled"

-- Dim inactive panes slightly so focus is obvious
config.inactive_pane_hsb = { saturation = 0.8, brightness = 0.7 }

return config
