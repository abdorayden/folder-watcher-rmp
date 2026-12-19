local api = raymp.api
local BoxDrawing = api.BoxDrawing

return function (w , h)
    local width = w / 2 
    local height = h / 2 
    return {
        title = nil,
        x = (w - width - width/2),
        y = (h - height - height/2),
        width = width,
        height = height,
        border = BoxDrawing.ThickBorder,
    }
end

