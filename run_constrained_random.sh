#!/bin/bash

echo ""
echo "================================================="
echo "     CONSTRAINED RANDOM FIFO REGRESSION"
echo "================================================="

SEEDS=(12345 54321 11111 22222 33333 44444 55555 66666 77777 99999)

PASS=0
FAIL=0

for SEED in "${SEEDS[@]}"
do
    echo ""
    echo "-----------------------------------------"
    echo "Running SEED = $SEED"
    echo "-----------------------------------------"

    # Replace the fixed seed in the testbench
    sed -i "s/random_seed = [0-9]*/random_seed = $SEED/" \
        tb/constrained_random_tb.sv

    # Compile
    iverilog -g2012 \
        -o sim/constrained_random_tb \
        rtl/async_fifo.sv \
        tb/constrained_random_tb.sv

    # Run and save log
    vvp sim/constrained_random_tb > "sim/random_seed_${SEED}.log" 2>&1

    # Check result
    if grep -q "CONSTRAINED RANDOM TEST PASSED" \
        "sim/random_seed_${SEED}.log"
    then
        echo "SEED $SEED : PASS"
        PASS=$((PASS + 1))
    else
        echo "SEED $SEED : FAIL"
        FAIL=$((FAIL + 1))
    fi
done

echo ""
echo "================================================="
echo "       CONSTRAINED RANDOM REGRESSION"
echo "================================================="
echo "Total tests : ${#SEEDS[@]}"
echo "Passed      : $PASS"
echo "Failed      : $FAIL"
echo "================================================="

if [ "$FAIL" -eq 0 ]
then
    echo ""
    echo "***********************************************"
    echo "   CONSTRAINED RANDOM REGRESSION PASSED"
    echo "***********************************************"
else
    echo ""
    echo "***********************************************"
    echo "   CONSTRAINED RANDOM REGRESSION FAILED"
    echo "***********************************************"
fi
