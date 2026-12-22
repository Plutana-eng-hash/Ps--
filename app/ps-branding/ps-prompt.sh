# Ps-◇ interactive Bash prompt: dark terminal, restrained purple accent.
if [[ $- == *i* ]]; then
  if [[ $EUID -eq 0 ]]; then
    PS1='\[\e[1;35m\]Ps-◇\[\e[0m\]# '
  else
    PS1='\[\e[1;35m\]Ps-◇\[\e[0m\]$ '
  fi
fi
