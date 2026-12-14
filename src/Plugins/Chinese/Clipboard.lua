local windows = require("Plugins.Chinese.WindowsInput")

return function()
	return (windows.paste and windows.paste()) or Paste()
end
