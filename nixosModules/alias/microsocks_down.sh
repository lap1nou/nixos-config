for i in $(seq 1 5)
do
    sudo ip link set "mac${i}" down
done
