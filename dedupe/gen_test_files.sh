#!/usr/bin/env bash
# Generate test files for dedupe.sh
mkdir -p test_files
echo "Testfile1" > test_files/testfile1
echo "Testfile1" > test_files/testfile2
echo "Testfile1" > test_files/testfile3
echo "Testfile1" > test_files/testfile4
echo "Testfile extra" > test_files/testfile5
echo "Testfile extra" > test_files/testfile6
echo "Testfile extra food" > test_files/testfile7

echo "Done"


