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

        local function zoom(factor)
          swayimg.viewer.scale = swayimg.viewer.scale + swayimg.viewer.scale * factor
        end

        local function remove_current(mode)
          local img = mode.get_image()
          if img then
            swayimg.imagelist.remove(img.path)
          end
        end

        local function step_frame(delta)
          local img = swayimg.viewer.get_image()
          if img and img.frames > 1 then
            swayimg.viewer.frame = (swayimg.viewer.frame + delta) % img.frames
          end
        end

        local function toggle_animation()
          swayimg.viewer.animation = not swayimg.viewer.animation
        end

        local function toggle_text()
          swayimg.text.visible = not swayimg.text.visible
        end

        local function grow_thumbs()
          local size = swayimg.gallery.thumb_size
          swayimg.gallery.thumb_size = size + math.floor(size * 0.1)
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
          plus = grow_thumbs,
          KP_Add = grow_thumbs,
          c = function() remove_current(swayimg.gallery) end,
          r = function() swayimg.gallery.reload() end,
          i = toggle_text,
          q = function() swayimg.exit() end,
        })

        bind(swayimg.viewer, {
          h = function() swayimg.viewer.open("prev") end,
          j = function() swayimg.viewer.open("next") end,
          k = function() swayimg.viewer.open("prev") end,
          l = function() swayimg.viewer.open("next") end,
          g = function() swayimg.viewer.open("first") end,
          ["Shift+g"] = function() swayimg.viewer.open("last") end,
          Home = function() swayimg.viewer.open("first") end,
          End = function() swayimg.viewer.open("last") end,
          d = function() swayimg.viewer.open("next_dir") end,
          ["Shift+d"] = function() swayimg.viewer.open("prev_dir") end,
          ["Shift+r"] = function() swayimg.viewer.open("random") end,
          p = toggle_animation,
          space = toggle_animation,
          o = function() step_frame(1) end,
          ["Shift+o"] = function() step_frame(-1) end,
          plus = function() zoom(0.1) end,
          KP_Add = function() zoom(0.1) end,
          w = function() swayimg.viewer.set_fix_scale("width") end,
          ["Shift+w"] = function() swayimg.viewer.set_fix_scale("height") end,
          z = function() swayimg.viewer.set_fix_scale("fit") end,
          ["Shift+z"] = function() swayimg.viewer.set_fix_scale("fill") end,
          ["0"] = function() swayimg.viewer.set_fix_scale("real") end,
          c = function() remove_current(swayimg.viewer) end,
          r = function() swayimg.viewer.reload() end,
          i = toggle_text,
          Escape = function() swayimg.mode = "gallery" end,
          q = function() swayimg.exit() end,
        })

        swayimg.viewer.on_mouse("MouseSide", function() swayimg.viewer.open("prev") end)
        swayimg.viewer.on_mouse("MouseExtra", function() swayimg.viewer.open("next") end)

        bind(swayimg.slideshow, {
          Home = function() swayimg.slideshow.open("first") end,
          End = function() swayimg.slideshow.open("last") end,
          i = toggle_text,
          q = function() swayimg.exit() end,
        })
      '';
    };
  };
}
