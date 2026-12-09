local Core = require("LibreFrame2D.core.kernel")

Core.i18n    = Core:register("i18n",    require("LibreFrame2D.modules.i18n"))
Core.themes  = Core:register("themes",  require("LibreFrame2D.modules.themes")) 
Core.ui      = Core:register("ui",      require("LibreFrame2D.modules.ui"))
Core.assets  = Core:register("assets",  require("LibreFrame2D.modules.assets"))
Core.scenes  = Core:register("scenes",  require("LibreFrame2D.modules.scenes"))
Core.storage = Core:register("storage", require("LibreFrame2D.modules.storage"))
Core.input   = Core:register("input",   require("LibreFrame2D.modules.input"))
Core.camera  = Core:register("camera",  require("LibreFrame2D.modules.camera"))

return Core
