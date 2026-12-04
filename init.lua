local Core = require("LibreCore.core.kernel")

Core.i18n    = Core:register("i18n",    require("LibreCore.modules.i18n"))
Core.ui      = Core:register("ui",      require("LibreCore.modules.ui"))
Core.assets  = Core:register("assets",  require("LibreCore.modules.assets"))
Core.scenes  = Core:register("scenes",  require("LibreCore.modules.scenes"))
Core.storage = Core:register("storage", require("LibreCore.modules.storage"))
Core.input   = Core:register("input",   require("LibreCore.modules.input"))
Core.camera  = Core:register("camera",  require("LibreCore.modules.camera"))

return Core
