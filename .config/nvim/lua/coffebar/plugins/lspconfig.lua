-- load snippets
require("luasnip.loaders.from_vscode").lazy_load()

-- json
-- Enable (broadcasting) snippet capability for completion
local capabilities = vim.lsp.protocol.make_client_capabilities()
capabilities.textDocument.completion.completionItem.snippetSupport = true

vim.lsp.config["jsonls"] = {
  capabilities = capabilities,
  provideFormatter = true,
}

-- php
vim.lsp.config["intelephense"] = {
  settings = {
    intelephense = {
      -- see https://github.com/bmewburn/intelephense-docs/blob/master/installation.md#initialisation-options
      environment = {
        phpVersion = "8.3.0",
      },
      files = {
        maxSize = 5000000, -- 5MB for stubs
      },
      telemetry = {
        enabled = false,
      },
      clearCache = true,
      stubs = {
        "amqp",
        "apache",
        "bcmath",
        "bz2",
        "calendar",
        "com_dotnet",
        "Core",
        "ctype",
        "curl",
        "date",
        "dba",
        "dom",
        "enchant",
        "exif",
        "FFI",
        "fileinfo",
        "filter",
        "fpm",
        "ftp",
        "gd",
        "gettext",
        "gmp",
        "hash",
        "iconv",
        "imap",
        "intl",
        "json",
        "ldap",
        "libxml",
        "mbstring",
        "meta",
        "mysqli",
        "oci8",
        "odbc",
        "openssl",
        "pcntl",
        "pcre",
        "PDO",
        "pdo_ibm",
        "pdo_mysql",
        "pdo_pgsql",
        "pdo_sqlite",
        "pgsql",
        "Phar",
        "posix",
        "pspell",
        "readline",
        "Reflection",
        "session",
        "shmop",
        "SimpleXML",
        "snmp",
        "soap",
        "sockets",
        "sodium",
        "SPL",
        "sqlite3",
        "standard",
        "superglobals",
        "sysvmsg",
        "sysvsem",
        "sysvshm",
        "tidy",
        "tokenizer",
        "xml",
        "xmlreader",
        "xmlrpc",
        "xmlwriter",
        "xsl",
        "Zend OPcache",
        "zip",
        "zlib",
      },
    },
  },
}

-- enable all servers
vim.lsp.enable({
  -- bash, requires bash-language-server
  "bashls",
  -- lua, requires lua-language-server
  "lua_ls",
  "jsonls",
  -- go
  "gopls",
  -- php, requires intelephense
  "intelephense",
  -- pyright lsp for python
  "pyright",
})
