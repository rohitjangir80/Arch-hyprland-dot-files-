local config = vim.fn.stdpath("config"):match("^(.*)/[^/]+$") .. "/illogical-impulse/config.json"
local palette, previous
local generation = 0

local function wallpaper()
  local ok, path = pcall(function()
    return vim.json.decode(table.concat(vim.fn.readfile(config), "\n")).background.wallpaperPath
  end)
  if ok and type(path) == "string" and vim.fn.filereadable(path) == 1 then
    return path
  end
end

local function refresh(force)
  local path = wallpaper()
  if not path or (not force and path == previous) then
    return
  end
  generation = generation + 1
  local request = generation
  if vim.fn.executable("matugen") == 0 then
    if force then
      vim.notify("WallpaperTheme requires matugen", vim.log.levels.WARN)
    end
    return
  end
  previous = path
  local cmd = { "matugen", "image", path, "--dry-run", "--prefer", "saturation", "-j", "hex", "-m", "dark" }
  vim.system(cmd, { text = true, timeout = 10000 }, vim.schedule_wrap(function(result)
    if generation ~= request then
      return
    end
    local ok, colors = pcall(function()
      local source = vim.json.decode(result.stdout).colors
      local out = {}
      for _, key in ipairs({
        "background", "on_background", "surface_container_lowest", "surface_container",
        "surface_container_highest", "primary", "secondary", "tertiary", "outline", "on_surface_variant",
      }) do
        out[key] = assert(source[key].dark.color:match("^#%x%x%x%x%x%x$"))
      end
      return out
    end)
    if result.code ~= 0 or not ok then
      previous = nil
      if force then
        vim.notify("Could not generate wallpaper colors for " .. path, vim.log.levels.WARN)
      end
      return
    end
    palette = colors
    if force or vim.g.colors_name == "tokyonight-night" then
      vim.cmd.colorscheme("tokyonight-night")
    end
  end))
end

return {
  { "LazyVim/LazyVim", opts = { colorscheme = "tokyonight-night" } },
  {
    "folke/tokyonight.nvim",
    opts = {
      cache = false,
      on_colors = function(c)
        local p = palette
        if not p then
          return
        end
        c.bg, c.fg = p.background, p.on_background
        c.bg_dark, c.bg_sidebar = p.surface_container_lowest, p.surface_container_lowest
        c.bg_float, c.bg_highlight = p.surface_container, p.surface_container
        c.bg_visual, c.border = p.surface_container_highest, p.outline
        c.fg_float, c.fg_sidebar = c.fg, p.on_surface_variant
        c.comment, c.fg_dark = p.outline, p.on_surface_variant
        c.blue, c.magenta, c.purple = p.primary, p.secondary, p.tertiary
        c.border_highlight, c.yellow = p.primary, p.tertiary
      end,
    },
    init = function()
      vim.api.nvim_create_user_command("WallpaperTheme", function()
        if wallpaper() then
          refresh(true)
        else
          vim.notify("No readable Quickshell wallpaper in " .. config, vim.log.levels.WARN)
        end
      end, {})
      vim.api.nvim_create_autocmd({ "VimEnter", "FocusGained", "VimResume" }, {
        group = vim.api.nvim_create_augroup("WallpaperTheme", { clear = true }),
        callback = function()
          refresh(false)
        end,
      })
    end,
  },
}
