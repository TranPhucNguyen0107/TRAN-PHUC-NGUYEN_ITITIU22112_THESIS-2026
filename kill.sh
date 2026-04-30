#!/bin/bash
#SBATCH --job-name=diet_ma
#SBATCH --output=kill_log.out
#SBATCH --partition=defq
#SBATCH --nodes=1
#SBATCH --gres=gpu:0
#SBATCH --nodelist=AsusL40
#SBATCH --mem=10G
#SBATCH --time=00:05:00

echo "--- TRƯỚC KHI DIỆT ---"
nvidia-smi

echo ">>> ĐANG TIẾN HÀNH DIỆT ZOMBIE..."
# 1. Giết process đích danh đang chiếm 33GB
kill -9 166069

# 2. Giết luôn các process phụ đang treo (theo log bạn gửi)
kill -9 371682
kill -9 1179770
kill -9 1333323
kill -9 1334050

# 3. Giết sạch mọi process python của user tmha cho chắc ăn
killall -u tmha python
pkill -u tmha python

sleep 5

echo "--- SAU KHI DIỆT ---"
nvidia-smi
EOF
