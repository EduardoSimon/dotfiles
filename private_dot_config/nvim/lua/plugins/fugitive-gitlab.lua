return {
  "shumphrey/fugitive-gitlab.vim", dependencies = { "tpope/vim-fugitive"  },
  config = function()
    vim.g.fugitive_gitlab_domains = {
      ["work-git-host"] = os.getenv("WORK_GIT_DOMAIN")
    }
  end
}
