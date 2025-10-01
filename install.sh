#!/usr/bin/env bash

ROOT_DIR=$(dirname "$0")

COLOR_RED="\033[0;31m"
COLOR_BACK="\033[0m"

COMMANDS=
LINK=false

error(){
  echo -e "${COLOR_RED}$1${COLOR_BACK}" >&2
}

__git(){
  ! [ -x "$(command -v git)" ] && error "Can not configure Git. Git not found" && return;
  echo "Configuring Git"

  if ! [ -n "${GIT_USER_NAME}" ]; then
    echo -e -n "Enter name for Git commits: "
    read -e GIT_USER_NAME
    ! [ -n "${GIT_USER_NAME}" ] && error "It is mandatory to provide a name" && return;
  fi

  if ! [ -n "${GIT_USER_EMAIL}" ]; then
    echo -e -n "Enter email for Git commits: "
    read -e GIT_USER_EMAIL
    ! [ -n "${GIT_USER_EMAIL}" ] && error "It is mandatory to provide an email" && return;
  fi

  gitconfig_file=$( realpath ${ROOT_DIR}/git/gitconfig)
  git config --global --unset "user.name"
  git config --global --unset "user.email"
  git config --global "user.name" "${GIT_USER_NAME}"
  git config --global "user.email" "${GIT_USER_EMAIL}"

  git config --global "include.path" "${gitconfig_file}"

  if [ -x "$(command -v lazygit)" ]; then
    config_file=$(realpath ${HOME}/.config/lazygit/config.yml)
    lgconfig_file=$(realpath ${ROOT_DIR}/git/lazygit.yml)
    if ! [ -f "${config_file}" ]; then
      mkdir -p $(dirname "${config_file}")
      touch "${config_file}"
    fi

    if $LINK; then
      rm "${config_file}"
      ln -s "${lgconfig_file}" "${config_file}"
    else
      cat ${lgconfig_file} >> ${config_file}
    fi
  fi
}

__docker(){
  if [ -x "$(command -v lazydocker)" ]; then
    config_file=$(realpath ${HOME}/.config/lazydocker/config.yml)
    lgconfig_file=$(realpath ${ROOT_DIR}/docker/lazydocker.yml)
    if ! [ -f "${config_file}" ]; then
      mkdir -p $(dirname "${config_file}")
      touch "${config_file}"
    fi

    if $LINK; then
      rm "${config_file}"
      ln -s "${lgconfig_file}" "${config_file}"
    else
      cat ${lgconfig_file} >> ${config_file}
    fi
  fi
}

__kitty(){
  ! [ -x "$(command -v kitty)" ] && error "Can not configure Kitty. Kitty not found" && return;
  echo "Configuring kitty"
  config_file=$(realpath ${ROOT_DIR}/kitty/kitty.conf)

  echo "include ${config_file}" >> ${HOME}/.config/kitty/kitty.conf
}

__zsh(){
  default_config_file=$(realpath ${HOME}/.zshrc)
  if ! [ -f "${default_config_file}" ]; then
    error "Can not configure zsh. zshrc not found"
    return
  fi
  if ! [ -n "${EDITOR}" ]; then
    echo -e -n "Enter editor application name: "
    read -e EDITOR
    ! [ -n "${EDITOR}" ] && error "It is mandatory to provide an editor";
    ! [ -x "$(command -v ${EDITOR})" ] && error "Could not find editor: ${EDITOR}";
  fi
  sed -r "s/export VISUAL=.*/export VISUAL=${EDITOR}/g" $default_config_file
  sed -r 's/ZSH_THEME=".*"/ZSH_THEME="half-life"/g' $default_config_file
  config_file=$(realpath ${ROOT_DIR}/zsh/.zshrc)
  echo "DOTFILE_ROOT_DIR=${ROOT_DIR}"
  echo "source ${config_file}" >> $default_config_file
}

__nvim(){
  nvim_folder=$(realpath ${HOME}/.config/nvim/lua)
  if ! [ -d "${nvim_folder}" ]; then
	error "Can not configure nvim. nvim folder not found"
	return
  fi
  default_config_folder=${nvim_folder}/config
  default_plugins_folder=${nvim_folder}/plugins
  config_folder=$(realpath ${ROOT_DIR}/vim/lua-config)
  plugins_folder=$(realpath ${ROOT_DIR}/vim/lua-plugins)
  if $LINK; then
    rm -rf "${default_config_folder}"
    rm -rf "${default_plugins_folder}"
    ln -s "${config_folder}" "${default_config_folder}"
    ln -s "${plugins_folder}" "${default_plugins_folder}"
  else
    cp -r ${config_folder} ${default_config_folder}
    cp -r ${plugins_folder} ${default_plugins_folder}
  fi
}

__flush_env(){
  echo GIT_USER_NAME=\"${GIT_USER_NAME}\" > .env
  echo GIT_USER_EMAIL=\"${GIT_USER_EMAIL}\" >> .env
  echo EDITOR=\"${EDITOR}\" >> .env
}

while [ $# -ge 1 ]; do
  case $1 in
    -d) set -x;;
    -ln) LINK=true;;
    --git) COMMANDS+='--git';;
    --docker) COMMANDS+='--docker';;
    --zsh) COMMANDS+='--zsh';;
    --nvim) COMMANDS+='--nvim';;
  esac
  shift
done

if [ -z "$COMMANDS" ]; then
  echo "Nothing will be done"
fi

# import env file
if [ -f ".env" ]; then
  echo "Found .env file"
  set -a
  source ".env"
  set +a
fi

for command in ${COMMANDS}; do
  case $command in
    *git*) __git;;
    *docker*) __docker;;
    *zsh*) __zsh;;
    *nvim*) __nvim;;
  esac
done

__flush_env
