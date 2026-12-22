-- Keep the wallpaper palette as the base for the editor and its floating windows.
local function mix(a, b, amount)
  local function channel(i)
    local x, y = tonumber(a:sub(i, i + 1), 16), tonumber(b:sub(i, i + 1), 16)
    return math.floor(x + (y - x) * amount + 0.5)
  end
  return string.format("#%02x%02x%02x", channel(2), channel(4), channel(6))
end

local function highlights(hl, c)
  local ice = mix(c.blue, "#78dcff", 0.64)
  local iris = mix(c.purple, "#bd9aff", 0.73)
  local mint = mix(c.green, "#72e5c2", 0.65)
  local rose = mix(c.magenta, "#ff99bc", 0.72)
  local line = mix(c.bg, iris, 0.095)
  local soft = mix(c.bg, c.fg, 0.57)
  local edge = mix(c.bg, iris, 0.29)
  hl.CursorLine = { bg = line }
  hl.CursorLineNr = { fg = ice, bold = true, bg = line }
  hl.LineNr = { fg = mix(c.bg, c.fg, 0.39) }
  hl.Visual = { bg = mix(c.bg, iris, 0.30) }
  hl.WinSeparator = { fg = edge }
  hl.FloatBorder = { fg = iris, bg = c.bg_float }
  hl.FloatTitle = { fg = c.bg, bg = iris, bold = true }
  hl.PmenuSel = { bg = mix(c.bg, ice, 0.24), bold = true }
  hl.Comment = { fg = soft, italic = true }
  hl.Function = { fg = ice }
  hl.Keyword = { fg = iris, italic = true }
  hl.String = { fg = mint }
  hl.Number = { fg = rose }
  hl.Type = { fg = "#ffcd91" }
  hl.MatchParen = { fg = mint, bold = true, underline = true }
  hl.SnacksIndent = { fg = mix(c.bg, c.fg, 0.11) }
  hl.SnacksIndentScope = { fg = mix(c.bg, iris, 0.72) }
  hl.SnacksDashboardIcon = { fg = ice }
  hl.SnacksDashboardKey = { fg = mint, bold = true }
  hl.SnacksDashboardDesc = { fg = c.fg }
  hl.SnacksDashboardFooter = { fg = soft }
  hl.MoonSky = { fg = "#ffdaaa" }
  hl.MoonPeak = { fg = rose }
  hl.MoonRidge = { fg = iris }
  hl.MoonLake = { fg = ice }
  hl.MoonTitle = { fg = c.fg, bold = true }
  hl.MoonDate = { fg = soft }
end

local function centered(text, group, padding)
  return { text = { { text, hl = group, width = 46, align = "center" } }, padding = padding or 0 }
end

return {
  {
    "folke/tokyonight.nvim",
    opts = {
      styles = { comments = { italic = true }, keywords = { italic = true }, sidebars = "dark", floats = "dark" },
      on_highlights = highlights,
    },
  },
  {
    "folke/snacks.nvim",
    opts = function(_, opts)
      opts.dashboard.width = 46
      opts.dashboard.sections = {
        centered(" ✦        ☾     ╱╲       ·      ✧ ", "MoonSky"),
        centered("    ·  ╱╲      ╱  ╲   ✧  ╱╲       ", "MoonPeak"),
        centered("  ╱╲  ╱  ╲    ╱    ╲    ╱  ╲  ╱╲  ", "MoonRidge"),
        centered(" ╱  ╲╱    ╲  ╱      ╲  ╱    ╲╱  ╲ ", "MoonRidge"),
        centered("━━━━━━━  ━━━━━  ━━━━━━━━━  ━━━━━━━", "MoonLake", 1),
        centered("N E O V I M", "MoonTitle"),
        centered(os.date("%A  ·  %d %B %Y"), "MoonDate", 1),
        { section = "keys", gap = vim.o.lines >= 34 and 1 or 0, padding = 1 },
        { section = "startup" },
      }
      opts.scroll = vim.tbl_deep_extend("force", opts.scroll or {}, {
        animate = { duration = { step = 8, total = 155 }, easing = "outCubic" },
      })
      opts.indent = vim.tbl_deep_extend("force", opts.indent or {}, {
        indent = { char = "│" }, scope = { char = "┃" },
      })
    end,
  },
  {
    "akinsho/bufferline.nvim",
    opts = {
      options = {
        separator_style = "slant",
        indicator = { style = "underline" },
        modified_icon = "●",
        show_buffer_close_icons = false,
        show_close_icon = false,
      },
    },
  },
  {
    "nvim-lualine/lualine.nvim",
    opts = function(_, opts)
      local function mode(accent)
        return {
          a = { fg = "#151522", bg = accent, gui = "bold" },
          b = { fg = accent, bg = "#29293d" },
          c = { fg = "#c8c9e1", bg = "#1c1c2b" },
        }
      end
      opts.options.theme = {
        normal = mode("#96caff"), insert = mode("#79e4c2"), visual = mode("#c5a5ff"),
        replace = mode("#ffa0ba"), command = mode("#ffd193"), inactive = mode("#999cb5"),
      }
      opts.options.section_separators = { left = "", right = "" }
      opts.options.component_separators = { left = "·", right = "·" }
      opts.sections.lualine_a = { { "mode", icon = "" } }
      opts.sections.lualine_b = { { "branch", icon = "" } }
    end,
  },
}
