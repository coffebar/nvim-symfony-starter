return {
  -- Parent directories for projects
  projects = {
    "~/projects/*",
    "~/work/*",
    "~/.config/*",
  },
  -- Path to store history and sessions
  datapath = vim.fn.stdpath("data"),
  follow_symlinks = "partial",
  per_branch_sessions = true,
}
