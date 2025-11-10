local ls = require("luasnip")
local t = ls.text_node

return {
  require("luasnip").snippet({ trig = "hi" }, { t("Hello, world!") }),
  require("luasnip").snippet({ trig = "foo" }, { t("Another snippet.") }),
}
