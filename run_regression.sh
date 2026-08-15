#!/bin/bash

# ============================================================
# ASYNC FIFO REGRESSION SCRIPT
# ============================================================

SEEDS=(
    12345
    54321
    99999
    11111
    22222
    33333
    44444
    55555
    66666
    77777
)

TOTAL=${#SEEDS[@]}

PASS=0
FAIL=0

mkdir -p sim

echo ""
echo "================================================="
echo "           ASYNC FIFO REGRESSION"
echo "================================================="
echo "Total Seeds = $TOTAL"
echo ""

for SEED in "${SEEDS[@]}"
do

    echo "-------------------------------------------------"
    echo "Running SEED = $SEED"
    echo "-------------------------------------------------"

    LOG_FILE="sim/seed_${SEED}.log"

    vvp sim/constrained_random_tb +SEED=$SEED > "$LOG_FILE" 2>&1

    if grep -q "CONSTRAINED RANDOM TEST PASSED" "$LOG_FILE"
    then

        echo "SEED $SEED : PASS"

        PASS=$((PASS + 1))

    else

        echo "SEED $SEED : FAIL"

        FAIL=$((FAIL + 1))

        echo ""
        echo "Failure information:"
        grep -E \
        "ERROR COUNT|FAILED SEED|CONSTRAINED RANDOM TEST FAILED" \
        "$LOG_FILE"

        echo ""

    fi

done

echo ""
echo "================================================="
echo "             REGRESSION SUMMARY"
echo "================================================="

echo "Total tests : $TOTAL"
echo "Passed      : $PASS"
echo "Failed      : $FAIL"

echo "================================================="

if [ $FAIL -eq 0 ]
then

    echo ""
    echo "***********************************************"
    echo "           REGRESSION PASSED"
    echo "***********************************************"
    echo ""

    exit 0

else

    echo ""
    echo "***********************************************"
    echo "           REGRESSION FAILED"
    echo "***********************************************"
    echo ""

    exit 1

fi
