local Core = require("LibreFrame.core.kernel")

Core.i18n    = Core:register("i18n",    require("LibreFrame.modules.i18n"))
Core.themes  = Core:register("themes",  require("LibreFrame.modules.themes")) -- ставим ДО ui!
Core.ui      = Core:register("ui",      require("LibreFrame.modules.ui"))
Core.assets  = Core:register("assets",  require("LibreFrame.modules.assets"))
Core.scenes  = Core:register("scenes",  require("LibreFrame.modules.scenes"))
Core.storage = Core:register("storage", require("LibreFrame.modules.storage"))
Core.input   = Core:register("input",   require("LibreFrame.modules.input"))
Core.camera  = Core:register("camera",  require("LibreFrame.modules.camera"))

return Core
