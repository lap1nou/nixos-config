local hex=${1//:/}
local num=$(( 16#$hex + ${2:-1} ))
num=$(( num & 0xFFFFFFFFFFFF ))
printf '%012x' "$num" | sed 's/../&:/g; s/:$//'
