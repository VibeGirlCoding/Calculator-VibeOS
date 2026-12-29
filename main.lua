local displayValue = "0"
local storedValue = nil
local pendingOperator = nil
local replaceDisplay = false

local colors = {
  background = 0x0000,
  number = 0x2945,
  functionKey = 0x4208,
  operator = 0x7BEF,
  equals = 0x05A9,
  text = 0xFFFF,
  muted = 0xBDF7
}

local buttons = {
  {label = "AC",  x = 0,   y = 48,  w = 50,  h = 27, kind = "functionKey"},
  {label = "+/-", x = 54,  y = 48,  w = 50,  h = 27, kind = "functionKey"},
  {label = "%",   x = 108, y = 48,  w = 50,  h = 27, kind = "functionKey"},
  {label = "/",   x = 162, y = 48,  w = 50,  h = 27, kind = "operator"},
  {label = "7",   x = 0,   y = 78,  w = 50,  h = 27, kind = "number"},
  {label = "8",   x = 54,  y = 78,  w = 50,  h = 27, kind = "number"},
  {label = "9",   x = 108, y = 78,  w = 50,  h = 27, kind = "number"},
  {label = "*",   x = 162, y = 78,  w = 50,  h = 27, kind = "operator"},
  {label = "4",   x = 0,   y = 108, w = 50,  h = 27, kind = "number"},
  {label = "5",   x = 54,  y = 108, w = 50,  h = 27, kind = "number"},
  {label = "6",   x = 108, y = 108, w = 50,  h = 27, kind = "number"},
  {label = "-",   x = 162, y = 108, w = 50,  h = 27, kind = "operator"},
  {label = "1",   x = 0,   y = 138, w = 50,  h = 27, kind = "number"},
  {label = "2",   x = 54,  y = 138, w = 50,  h = 27, kind = "number"},
  {label = "3",   x = 108, y = 138, w = 50,  h = 27, kind = "number"},
  {label = "+",   x = 162, y = 138, w = 50,  h = 27, kind = "operator"},
  {label = "0",   x = 0,   y = 168, w = 104, h = 27, kind = "number"},
  {label = ".",   x = 108, y = 168, w = 50,  h = 27, kind = "number"},
  {label = "=",   x = 162, y = 168, w = 50,  h = 27, kind = "equals"}
}

local function formatNumber(value)
  if value == 0 then
    return "0"
  end
  return string.format("%.8g", value)
end

local function calculate(left, right, operator)
  if operator == "+" then
    return left + right
  elseif operator == "-" then
    return left - right
  elseif operator == "*" then
    return left * right
  elseif operator == "/" then
    if right == 0 then
      return nil
    end
    return left / right
  end
  return right
end

local function reset()
  displayValue = "0"
  storedValue = nil
  pendingOperator = nil
  replaceDisplay = false
end

local function enterDigit(digit)
  if displayValue == "Error" or replaceDisplay then
    displayValue = digit
    replaceDisplay = false
  elseif displayValue == "0" then
    displayValue = digit
  elseif #displayValue < 12 then
    displayValue = displayValue .. digit
  end
end

local function enterDecimal()
  if displayValue == "Error" or replaceDisplay then
    displayValue = "0."
    replaceDisplay = false
  elseif not string.find(displayValue, ".", 1, true) then
    displayValue = displayValue .. "."
  end
end

local function chooseOperator(operator)
  local currentValue = tonumber(displayValue)
  if currentValue == nil then
    reset()
    return
  end

  if pendingOperator ~= nil and not replaceDisplay then
    local result = calculate(storedValue, currentValue, pendingOperator)
    if result == nil then
      displayValue = "Error"
      storedValue = nil
      pendingOperator = nil
      replaceDisplay = true
      return
    end
    displayValue = formatNumber(result)
    currentValue = result
  end

  storedValue = currentValue
  pendingOperator = operator
  replaceDisplay = true
end

local function showResult()
  if pendingOperator == nil or storedValue == nil then
    return
  end
  local result = calculate(storedValue, tonumber(displayValue), pendingOperator)
  if result == nil then
    displayValue = "Error"
  else
    displayValue = formatNumber(result)
  end
  storedValue = nil
  pendingOperator = nil
  replaceDisplay = true
end

local function toggleSign()
  local value = tonumber(displayValue)
  if value ~= nil and value ~= 0 then
    displayValue = formatNumber(-value)
  end
end

local function convertPercent()
  local value = tonumber(displayValue)
  if value ~= nil then
    displayValue = formatNumber(value / 100)
  end
end

local actions = {
  ["AC"] = reset,
  ["+/-"] = toggleSign,
  ["%"] = convertPercent,
  ["="] = showResult,
  ["."] = enterDecimal
}

local operators = {
  ["+"] = true,
  ["-"] = true,
  ["*"] = true,
  ["/"] = true
}

local function press(label)
  local action = actions[label]
  if action ~= nil then
    action()
    return
  end
  if operators[label] then
    chooseOperator(label)
    return
  end
  enterDigit(label)
end

function onStart()
  reset()
end

function onDraw()
  vibe.clear(colors.background)
  if pendingOperator ~= nil and storedValue ~= nil then
    vibe.text(formatNumber(storedValue) .. " " .. pendingOperator, 0, 15,
      colors.muted, 1)
  end
  vibe.text(displayValue, 0, 25, colors.text, 1)

  for _, button in ipairs(buttons) do
    local color = colors[button.kind]
    vibe.fillRect(button.x, button.y, button.w, button.h, color)
    local textWidth = #button.label * 6
    local textX = button.x + (button.w - textWidth) / 2
    vibe.text(button.label, textX, button.y + 8, colors.text, 1)
  end
end

function onTouch(x, y)
  for _, button in ipairs(buttons) do
    if x >= button.x and x < button.x + button.w and
        y >= button.y and y < button.y + button.h then
      press(button.label)
      return
    end
  end
end
