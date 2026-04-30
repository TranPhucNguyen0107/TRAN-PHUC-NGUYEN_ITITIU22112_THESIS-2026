#!/bin/bash
#SBATCH --job-name=kill_zombie
#SBATCH --output=clean_log.txt
#SBATCH --partition=defq
#SBATCH --nodelist=AsusL40
#SBATCH --gres=gpu:0
#SBATCH --mem=4G
#SBATCH --time=00:05:00

echo "--- TRƯỚC KHI DỌN ---"
nvidia-smi

echo ">>> ĐANG GIẾT PROCESS 166069..."
kill -9 166069

echo ">>> GIẾT CÁC PROCESS KHÁC..."
kill -9 1179770
kill -9 1333323
killall -u tmha python

sleep 3

echo "--- SAU KHI DỌN (Phải về 0 MiB) ---"
nvidia-smi
