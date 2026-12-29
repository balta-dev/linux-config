mp.register_event("file-loaded", function()
    local w = mp.get_property_number("video-params/w")
    local h = mp.get_property_number("video-params/h")
    local path = mp.get_property("path")

    -- leer rotación con ffprobe
    local f = io.popen('ffprobe -v quiet -select_streams v:0 -show_entries stream_side_data=rotation -of default=noprint_wrappers=1 "' .. path .. '" 2>/dev/null')
    local result = f:read("*a")
    f:close()

    local rotate = tonumber(result:match("rotation=([%-?%d]+)")) or 0
    mp.msg.info("w=" .. tostring(w) .. " h=" .. tostring(h) .. " rotate=" .. tostring(rotate))

    if rotate == 90 or rotate == 270 or rotate == -90 then
        w, h = h, w
    end

    if w and h then
        if h > w then
            mp.msg.info("vertical, aplicando x75%")
            mp.set_property("autofit", "x75%")
        else
            mp.msg.info("horizontal, aplicando 75%")
            mp.set_property("autofit", "75%")
        end
    end
end)