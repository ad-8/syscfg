{
  flake.modules.homeManager.swayimg = {
    programs.swayimg = {
      enable = true;
      initLua = ''
        swayimg.imagelist.adjacent = true
        swayimg.gallery.pstore = true

        local function bind(mode, keys)
          for key, fn in pairs(keys) do
            mode.on_key(key, fn)
          end
        end

        bind(swayimg.gallery, {
          h = function() swayimg.gallery.select("left") end,
          j = function() swayimg.gallery.select("down") end,
          k = function() swayimg.gallery.select("up") end,
          l = function() swayimg.gallery.select("right") end,
          g = function() swayimg.gallery.select("first") end,
          ["Shift+g"] = function() swayimg.gallery.select("last") end,
          ["Ctrl+d"] = function() swayimg.gallery.select("pgdown") end,
          ["Ctrl+u"] = function() swayimg.gallery.select("pgup") end,
          q = function() swayimg.exit() end,
        })

        bind(swayimg.viewer, {
          h = function() swayimg.viewer.open("prev") end,
          l = function() swayimg.viewer.open("next") end,
          g = function() swayimg.viewer.open("first") end,
          ["Shift+g"] = function() swayimg.viewer.open("last") end,
          Escape = function() swayimg.mode = "gallery" end,
          q = function() swayimg.exit() end,
        })
      '';
    };
  };
}
