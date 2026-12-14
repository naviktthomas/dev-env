# If you come from bash you might have to change your $PATH.
export PATH=$HOME/.local/bin:/usr/local/bin:$PATH

# Path to your Oh My Zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# Set name of the theme to load --- if set to "random", it will
# load a random theme each time Oh My Zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
ZSH_THEME="onlyteo"

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
plugins=(
   git
   zsh-autosuggestions
   zsh-syntax-highlighting
   gradle
   docker
   docker-compose
   kubectl
   kubectx
)

# The theme calls kubectx_prompt_info indirectly through onlyteo_context.
zstyle ':omz:alpha:plugins:kubectx' async-prompt force

source $ZSH/oh-my-zsh.sh

# User configuration

# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='nvim'
# fi

# Compilation flags
# export ARCHFLAGS="-arch $(uname -m)"

# Set personal aliases, overriding those provided by Oh My Zsh libs,
# plugins, and themes. Aliases can be placed here, though Oh My Zsh
# users are encouraged to define aliases within a top-level file in
# the $ZSH_CUSTOM folder, with .zsh extension. Examples:
# - $ZSH_CUSTOM/aliases.zsh
# - $ZSH_CUSTOM/macos.zsh
# For a full list of active aliases, run `alias`.
#
# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"
#

### KUBECTX PLUGIN ###
kubectx_mapping[dev-gcp]="%F{yellow}nais:dev-gcp%f"
kubectx_mapping[prod-gcp]="%F{red}nais:prod-gcp%f"

### ONLYTEO THEME ###
ONLYTEO_ARROW_ICON=" \uf061 "
ONLYTEO_DISPLAY_CONTEXT=1
ONLYTEO_DISPLAY_FULL_CWD=1
ONLYTEO_DISPLAY_TIME=1
ONLYTEO_TIME_FORMAT="%T"

### ALIASES ###
unalias gr
alias vi="vim"
alias gr="gradle-or-gradlew"
alias grw="gradle-or-gradlew"
alias minikube="kubectx minikube"
alias dev="kubectx dev-gcp"
alias prod="kubectx prod-gcp"

### ZED EDITOR ###
export ZED_ALLOW_EMULATED_GPU=1
export ZED_DEVICE_ID="0x0405 zed"

### GRAM EDITOR ###
export GRAM_ALLOW_EMULATED_GPU=1

### SDK MAN ###
export SDKMAN_DIR="$HOME/.sdkman"
[[ -s "$HOME/.sdkman/bin/sdkman-init.sh" ]] && source "$HOME/.sdkman/bin/sdkman-init.sh"

### NVM ###
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

# OpenCode
export PATH=/home/onlyteo/.opencode/bin:$PATH

# Kafka
export PATH=/opt/kafka/bin:$PATH
