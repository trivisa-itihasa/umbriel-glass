#!/bin/sh
printf '\033[?25l'
i=0
while [ "$i" -lt 40 ]; do
  j=0
  while [ "$j" -lt 14 ]; do
    printf '\033[48;5;%dm            ' "$(((i / 3 + j) % 2 ? 24 + (i / 3 + j) % 6 * 36 : 17))"
    j=$((j + 1))
  done
  printf '\033[0m\r\n'
  i=$((i + 1))
done
exec sleep infinity
