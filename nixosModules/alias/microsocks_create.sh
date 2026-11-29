local interface=$1
local mac=$(ip -j addr show dev "$interface" | jq -r '.[].address')

for i in $(seq 1 5)
do
    local new_mac=$(inc_mac "$mac" "$i")
    sudo ip link add "mac${i}" link "$interface" address "$new_mac" type macvlan mode bridge
    sudo dhcpcd -4 -G "mac${i}"
    sudo ip link set "mac${i}" up
done

for i in $(seq 1 5)
do
    local subnet=$(ip -j -4 route show dev "mac${i}" scope link | jq -r '.[0].dst // empty')
    local gateway=$(ip -j -4 route show default | jq -r '.[0].gateway')
    local mac_ip=$(ip -j addr show dev "mac${i}" | jq -r '.[].addr_info[] | select(.family=="inet") | .local')

    sudo ip route replace "$subnet" dev "mac${i}" src "$mac_ip" table "10${i}"
    sudo ip route replace default via "$gateway" dev "mac${i}" table "10${i}"
    sudo ip rule add from "$mac_ip" table "10${i}"
done
