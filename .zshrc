# -------------------------------
# ~/.zshrc  (symlink a ~/linux-config/.zshrc)
# -------------------------------

# Oh My Zsh
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="trapd00r" # set by `omz`

plugins=(git zsh-autosuggestions zsh-syntax-highlighting)
source $ZSH/oh-my-zsh.sh

# Configuraciones separadas: env, paths, aliases, functions
for file in ~/linux-config/zsh/*.zsh; do
  source "$file"
done
