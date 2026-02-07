vim.filetype.add({
  extension = {
    http = "rest",
    twig = "html",
  },
  filename = {
    ["tsconfig.json"] = "jsonc",
    ["go.mod"] = "gomod",
    ["ignore.rg"] = "gitignore",
  },
  pattern = {
    ["^%.env%."] = "sh",
    ["%.webmanifest$"] = "json",
  },
})
