local ls = require("luasnip")
local s = ls.snippet
local t = ls.text_node
local i = ls.insert_node
local f = ls.function_node
local d = ls.dynamic_node
local sn = ls.snippet_node
local fmt = require("luasnip.extras.fmt").fmt
local rep = require("luasnip.extras").rep

local function in_mathzone()
  return vim.fn["vimtex#syntax#in_mathzone"]() == 1
end

-- mat<rows>x<cols>
local function generate_matrix(_, snip)
  local rows = tonumber(snip.captures[1])
  local cols = tonumber(snip.captures[2])
  local nodes = {}
  local idx = 1

  table.insert(nodes, t("\\begin{pmatrix}"))
  for _ = 1, rows do
    table.insert(nodes, t({ "", "  " }))
    for c = 1, cols do
      table.insert(nodes, i(idx))
      idx = idx + 1

      if c < cols then
        table.insert(nodes, t(" & "))
      end
    end

    table.insert(nodes, t(" \\\\"))
  end

  table.insert(nodes, t({ "", "\\end{pmatrix}" }))

  return sn(nil, nodes)
end

local function generate_cases(_, snip)
  local n = tonumber(snip.captures[1])
  local nodes = {}
  local idx = 1

  table.insert(nodes, t("\\begin{cases}"))

  for c = 1, n do
    table.insert(nodes, t({ "", "  " }))
    table.insert(nodes, i(idx))
    idx = idx + 1

    if c < n then
      table.insert(nodes, t(", &\\text{ if } "))
      table.insert(nodes, i(idx)) -- condition
      idx = idx + 1
      table.insert(nodes, t(" \\\\"))
    else
      table.insert(nodes, t(", &\\text{ "))
      table.insert(nodes, i(idx, "otherwise"))
      table.insert(nodes, t(" }"))
    end
  end

  table.insert(nodes, t({ "", "\\end{cases}" }))

  return sn(nil, nodes)
end

local function generate_tabular(_, snip)
  local rows = tonumber(snip.captures[1])
  local cols = tonumber(snip.captures[2])

  local nodes = {}
  local count = 1

  -- column alignment
  local align = "|"
  for _ = 1, cols do
    align = align .. "c|"
  end
  table.insert(nodes, t("\\begin{tabular}{ " .. align .. " }"))
  table.insert(nodes, t({ "", "  \\hline" }))

  -- rows
  for _ = 1, rows do
    table.insert(nodes, t({ "", "  " }))
    for c = 1, cols do
      table.insert(nodes, i(count))
      count = count + 1
      if c < cols then
        table.insert(nodes, t(" & "))
      end
    end
    table.insert(nodes, t(" \\\\")) -- row end
  end

  table.insert(nodes, t({ "", "" }))
  table.insert(nodes, t({ "  \\hline", "\\end{tabular}" }))

  return sn(nil, nodes)
end

local env_snippets = {
  s("beg", fmt("\\begin{{{}}}\n  {}\n\\end{{{}}}", { i(1), i(2), rep(1) })),

  s("eq", {
    t({ "\\begin{equation}", "  " }),
    i(1),
    t({ "", "\\end{equation}" }),
  }),

  s("enum", {
    t({ "\\begin{enumerate}[(a)]", "  \\item " }),
    i(1),
    t({ "", "\\end{enumerate}" }),
  }),

  s("item", {
    t({ "\\begin{itemize}", "  \\item " }),
    i(1),
    t({ "", "\\end{itemize}" }),
  }),

  s("ali", {
    t({ "\\begin{align*}", "\t" }),
    i(1),
    t({ "", "\\end{align*}" }),
  }),

  s("eqn", {
    t({ "\\begin{eqnarray*}", "\t" }),
    i(1),
    t({ "", "\\end{eqnarray*}" }),
  }),

  s("prob", {
    t("\\begin{problem}{"),
    i(1, "Problem's name"),
    t({ "}", "  " }),
    i(2),
    t({ "", "\\end{problem}" }),
  }),

  s("pf", {
    t({ "\\begin{proof}", "  " }),
    i(1),
    t({ "", "\\end{proof}" }),
  }),

  s(
    "case",
    fmt(
      [[
        \begin{{cases}}
          {}, &\text{{ if }}{}\\
        \end{{cases}}
  ]],
      { i(1), i(2) }
    )
  ),

  s({ trig = "case(%d+)", regTrig = true, wordTrig = false }, d(1, generate_cases)),
  s({ trig = "mat(%d+)x(%d+)", regTrig = true, wordTrig = false }, d(1, generate_matrix)),
  s({ trig = "tab(%d+)x(%d+)", regTrig = true, wordTrig = false }, d(1, generate_tabular)),
}

local inline_snippets = {
  s("im", fmt("$ {} $", { i(1) })),
  s("dm", fmt("\\[\n  {}\n\\]", { i(1) })),
  s("sum", fmt("\\sum_{{{}={}}}^{{{}}} {}", { i(1), i(2), i(3), i(4) })),
  s("prod", fmt("\\prod_{{{}={}}}^{{{}}} {}", { i(1), i(2), i(3), i(4) })),
  s("int", fmt("\\int_{{{}}}^{{{}}} {} d{}", { i(1), i(2), i(3), i(4) })),
  s("intev", fmt("\\Big|_{{{}}}^{{{}}}", { i(1), i(2) })),
  s("lim", fmt("\\lim_{{{} \\rightarrow {}}} {}", { i(1), i(2), i(3) })),
  s("cup", fmt("\\bigcup_{{{}}}^{{{}}} {}", { i(1), i(2), i(3) })),
  s("cap", fmt("\\bigcap_{{{}}}^{{{}}} {}", { i(1), i(2), i(3) })),
  s("fr", fmt("\\frac{{{}}}{{{}}}", { i(1), i(2) })),
  s("set", fmt("\\{{ {} \\}}", { i(1) })),
  s("sq", fmt("\\sqrt{{{}}}", { i(1) })),
  s("root", fmt("\\sqrt[{}]{{{}}}", { i(1), i(2) })),
  s("ang", fmt("\\langle {} \\rangle", { i(1) })),
  s("angle", fmt("\\langle {} \\rangle", { i(1) })),
  s("abs", fmt("\\left| {} \\right|", { i(1) })),
  s("pd", fmt("\\frac{{\\partial {}}}{{\\partial {}}}", { i(1), i(2) })),
  s("bf", fmt("\\textbf{{{}}}", { i(1) })),
  s("mb", fmt("\\mathbb{{{}}}", { i(1) })),
  s("mc", fmt("\\mathcal{{{}}}", { i(1) })),
  s("tx", fmt("\\text{{{}}}", { i(1) })),
  s("op", fmt("\\operatorname{{{}}}", { i(1) })),
  s("->^", fmt("\\xrightarrow{{{}}}", { i(1) })),
  s("msep", t("\\quad \\text{{{}}}\\quad "), { i(1) }),
  s("idef", fmt("\\textdef{{{}}}", { i(1) })),
  s("cal", fmt("\\mathcal{{{}}}", { i(1) })),
  s("frak", fmt("\\mathfrak{{{}}}", { i(1) })),
}

local constant_snippets = {
  s("st", t("such that")),
  s("cts", t("continuous")),
  s("th3", t("there exists")),
  s("fa", t("for all")),
  s("ep", t("\\epsilon")),
  s("eps", t("\\epsilon")),
  s("ld", t("\\lambda")),
  s("\\\\", t("\\setminus ")),
  s("->", t("\\rightarrow ")),
  s({ trig = "\\=>", wordTrig = false }, t({ "\\\\", "\\Rightarrow\\quad & " })),
  s("=>&", t("\\Rightarrow\\quad & ")),
  s("=>", t("\\Rightarrow ")),
  s("mand", t("\\quad \\text{and}\\quad ")),
}

local symbol_snippets = {
  s({ trig = "%_", regTrig = true, wordTrig = false }, { t("_{"), i(1), t("}") }),
  s({ trig = "%^", regTrig = true, wordTrig = false }, { t("^{"), i(1), t("}") }),
  s({ trig = "%;", regTrig = true, wordTrig = false }, { t("^{"), i(1), t("}") }),
  s({ trig = "%-1", regTrig = true, wordTrig = false }, { t("^{-1}") }),
  s({ trig = "%(", regTrig = true, wordTrig = false }, { t("("), i(1), t(")") }),
  s({ trig = "%{", regTrig = true, wordTrig = false }, { t("{"), i(1), t("}") }),
  s({ trig = "%||", regTrig = true, wordTrig = false }, { t("\\Vert "), i(1), t(" \\Vert") }),
  s({ trig = "%|", regTrig = true, wordTrig = false }, { t("\\left| "), i(1), t(" \\right|") }),
  -- exp~ -> /tilde{exp}
  s(
    { trig = "([^%s%$%[%,]+)~", regTrig = true, wordTrig = false },
    fmt("\\tilde{{{}}}", {
      f(function(_, snip)
        return snip.captures[1]
      end),
    })
  ),
  -- exp/ -> \frac{exp}{}
  s(
    -- { trig = "([%w%\\%+%-%=%^%_{}]+)/", regTrig = true, wordTrig = false, condition = in_mathzone },
    { trig = "([^%s%$%[%,]+)/", regTrig = true, wordTrig = false, condition = in_mathzone },
    fmt("\\frac{{{}}}{{{}}}", {
      f(function(_, snip)
        return snip.captures[1]
      end),
      i(1),
    })
  ),
  s(
    { trig = "([^%s%$%[%,]+)=", regTrig = true, wordTrig = false },
    fmt("\\overline{{{}}}", {
      f(function(_, snip)
        return snip.captures[1]
      end),
    })
  ),
}

local function merge_lists(...)
  local result = {}
  for _, list in ipairs({ ... }) do
    vim.list_extend(result, list)
  end
  return result
end

return merge_lists(constant_snippets, env_snippets, inline_snippets, symbol_snippets)
