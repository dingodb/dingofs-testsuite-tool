#!/usr/bin/env bash

TESTDIR=/mnt/v5.1-openclaw/benchmark_elbencho2
ELBENCHO=/usr/local/bin/elbencho
RESFILE=fs-multi-single.log
TOTAL=4096

HOSTS=$(echo xb01-cpu-0044 |tr ' ' ,)
#HOSTS=$(echo xb01-cpu-000{1..2} |tr ' ' ,)
#HOSTS=$(echo xb01-cpu-000{1..4} |tr ' ' ,)


mkdir -p $TESTDIR
echo $HOSTS |tr , '\n' |xargs -I{} ssh {} /usr/local/bin/elbencho --service
sleep 3

for THREADS in {1,4,16,64}; do
#for THREADS in 64; do

        # FILES=$(($TOTAL/$THREADS))
        FILES=1

        # Test $THREADS threads, each creating or reading 1 directories with $FILES 4M files inside
        $ELBENCHO --hosts $HOSTS --direct -w -d -t $THREADS -n 1 -N $FILES -s 8G -b 4m --lat --resfile $RESFILE $TESTDIR
        $ELBENCHO --hosts $HOSTS --direct -r    -t $THREADS -n 1 -N $FILES -s 8G -b 4m --lat --resfile $RESFILE $TESTDIR
        $ELBENCHO --hosts $HOSTS -F -D -t $THREADS -n 1 -N $FILES $TESTDIR

        # Test $THREADS threads, each creating or reading 4 directories with $FILES 4K files inside
        $ELBENCHO --hosts $HOSTS --direct -w -d -t $THREADS -n 4 -N $FILES -s 8G -b 4k --lat --resfile $RESFILE $TESTDIR
        $ELBENCHO --hosts $HOSTS --direct -r    -t $THREADS -n 4 -N $FILES -s 8G -b 4k --lat --resfile $RESFILE $TESTDIR
        $ELBENCHO --hosts $HOSTS -F -D -t $THREADS -n 4 -N $FILES $TESTDIR

done

$ELBENCHO --hosts $HOSTS --quit
