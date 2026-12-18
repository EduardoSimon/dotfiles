return {
  "shumphrey/fugitive-gitlab.vim", dependencies = { "tpope/vim-fugitive"  },
  config = function()
    -- The work GitLab host comes from the private dotfiles: WORK_GIT_SSH_HOST and WORK_GIT_DOMAIN.
    local host, domain = os.getenv("WORK_GIT_SSH_HOST"), os.getenv("WORK_GIT_DOMAIN")
    vim.g.fugitive_gitlab_domains = (host and domain) and { [host] = domain } or {}
  end
}
