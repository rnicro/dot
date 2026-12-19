[[ $- != *i* ]] && return

alias ls='ls --color=auto'
PS1='[\u@\h \W]\$ '

alias reboot='loginctl reboot'
alias poweroff='loginctl poweroff'

alias blueon='sudo ln -s /etc/sv/bluetoothd/ /var/service'
alias blueoff='sudo rm /var/service/bluetoothd'

#alias play='mpv "" & disown && exit'
