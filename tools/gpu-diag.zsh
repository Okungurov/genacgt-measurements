#!/bin/zsh
# GPU or memory? 1M pairs, GRCh38, port with GPU stats + George's chunked C fork (2fb00e0). usage: diag.zsh WORKDIR INDEX THREADS READS1M CHUNKED
set -u
W=$1; IDX=$2; TH=$3; RD=$4; C=$5; mkdir -p $W
P=/Applications/GenACGT.app/Contents/Resources/BundledResources/samtools-rs/bin/minibwa
po(){ vm_stat | awk '/^Pageouts/{gsub("\\.","",$NF);print $NF}'; }
cmpr(){ vm_stat | awk '/occupied by compressor/{gsub("\\.","",$NF);printf "%d",$NF*16384/1048576}'; }
run(){ # kit label rep binary env... -- extra args
  local k=$1 l=$2 r=$3 b=$4; shift 4; local e=() ; while [[ ${1:-} != -- ]]; do e+=($1); shift; done; shift
  local o=$W/$k.$l.$r p0=$(po)
  /usr/bin/time -l env $e $b map -t $TH -Y -K 50m "$@" $IDX $RD/$k/R1.fq.gz $RD/$k/R2.fq.gz > $o.sam 2> $o.err; local rc=$?
  local w=$(awk '/ real /{print $1}' $o.err) c=$(awk '/ real /{print $3+$5}' $o.err) m=$(awk '/maximum resident/{printf "%.2f",$1/1073741824}' $o.err) f=$(awk '/page faults|page reclaims/{printf "%s ",$1}' $o.err)
  echo "$k $l $r rc=$rc wall=$w cpu=$c rssGB=$m md5=$(grep -v '^@PG' $o.sam | md5 | cut -c1-8) reclaims/faults=$f pageouts=$(( $(po)-p0 )) compressorMB=$(cmpr) swap=$(sysctl -n vm.swapusage | awk '{print $6}')" | tee -a $W/diag.txt
  grep -iE "gpu" $o.err | sed 's/^/    /' | cut -c1-300 | tee -a $W/diag.txt; rm -f $o.sam
}
S=SAMTOOLS_RS_GPU_STATS=1
run sequencing warm 0 $P SAMTOOLS_RS_ACCEL=none --
for r in 1 2; do for k in sequencing nebula; do
  run $k rs-cpu $r $P SAMTOOLS_RS_ACCEL=none --
  run $k rs-cpu-mem0 $r $P SAMTOOLS_RS_ACCEL=none -- --mem=0
  run $k rs-rescue $r $P SAMTOOLS_RS_ACCEL=gpu-rescue $S --
  run $k rs-rescue-inflight2 $r $P SAMTOOLS_RS_ACCEL=gpu-rescue $S -- --inflight 2
  run $k rs-extd2 $r $P SAMTOOLS_RS_ACCEL=gpu-extd2 $S --
  run $k c-cpu $r $C MB_GPU=0 --
  run $k c-extd2-chunk $r $C MB_GPU_EXTD2=1 --
  run $k c-both-chunk $r $C MB_GPU=1 MB_GPU_EXTD2=1 --
done; done; echo DIAG DONE | tee -a $W/diag.txt
