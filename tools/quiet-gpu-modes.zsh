# usage: m.zsh PORT IDX R1 R2 THREADS ROUNDS
for r in {1..$6}; do for m in all gpu-rescue gpu-extd2; do
/usr/bin/time -p env SAMTOOLS_RS_ACCEL=$m SAMTOOLS_RS_GPU_STATS=1 $1 map -t $5 -Y $2 $3 $4 2>/tmp/b7.$$ >/dev/null
echo "$r $m $(awk '/^real/{w=$2}/^user/{u=$2}/^sys/{s=$2}END{print "wall",w,"cpu",u+s}' /tmp/b7.$$) $(grep -i gpu /tmp/b7.$$ | cut -c1-260 | tr '\n' '|')"; rm /tmp/b7.$$
done; done
