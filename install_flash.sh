#!/bin/bash
#SBATCH --job-name=Install_Flash_Final
#SBATCH --output=result_install.out
#SBATCH --error=error_install.err
#SBATCH --partition=defq
#SBATCH --nodelist=DGX-A100
#SBATCH --gres=gpu:0
#SBATCH --cpus-per-task=16
#SBATCH --mem=32G
#SBATCH --time=00:30:00

# 1. Load môi trường
source /datastore/tmha/miniconda/bin/activate
conda activate nguyenhacker_env
cd /datastore/tmha/tranphucnguyen

# 2. Setup CUDA
module load cuda12.8/toolkit/12.8.1
export CUDA_HOME=/cm/shared/apps/cuda12.8/toolkit/12.8.1
export PATH=\$CUDA_HOME/bin:\$PATH
export LD_LIBRARY_PATH=\$CUDA_HOME/lib64:\$LD_LIBRARY_PATH

# 3. 🔥 MỒI LỬA (Cài Ninja trước để không bị treo Metadata) 🔥
echo "🔧 Đang cài Ninja..."
pip install ninja packaging

# 4. Cấu hình
export TORCH_CUDA_ARCH_LIST="8.0" 
export MAX_JOBS=16

echo "🚀 Bắt đầu cài Flash Attention..."
# --no-build-isolation: Bảo nó dùng Ninja vừa cài, đừng tự tạo cái mới
pip install flash-attn --no-build-isolation --upgrade

echo "✅ CÀI ĐẶT THÀNH CÔNG!"
