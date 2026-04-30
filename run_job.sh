#!/bin/bash
#SBATCH --job-name=qwen3_8b_run
#SBATCH --output=result.out
#SBATCH --error=error.err
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=8

# --- CHỌN TÀI NGUYÊN (Theo hướng dẫn) ---
# Dùng L40 cho dễ được cấp phát (A100 hay full slot)
#SBATCH --gres=mps:a100:1
#SBATCH --mem=48G
#SBATCH --time=24:00:00

# --- KHAI BÁO VRAM CẦN DÙNG (Để script tự tìm chỗ trống) ---
# Qwen 8B cần khoảng 16GB, khai báo 20GB (20480MB) cho chắc
REQUIRED_VRAM=20480 

# =========================================================
# 1. CHUẨN BỊ MÔI TRƯỜNG (Theo hướng dẫn)
# =========================================================
module clear -f
# Load python mặc định hoặc để conda lo (ở đây mình dùng conda của bạn)
source /datastore/tmha/miniconda/bin/activate
conda activate nguyenhacker_env
export PYTORCH_CUDA_ALLOC_CONF=expandable_segments:True

# Vào thư mục làm việc (Theo quy định phải dùng /datastore, không dùng /home)
cd /datastore/tmha/tranphucnguyen

# =========================================================
# 2. GỌI HELPER CHECK GPU (BẮT BUỘC THEO TÀI LIỆU)
# =========================================================
# Xóa biến môi trường Slurm để tự chọn GPU
unset CUDA_VISIBLE_DEVICES

# Gọi script kiểm tra GPU của trường
CHECK_OUT=$(/usr/local/bin/gpu_check.sh $REQUIRED_VRAM $SLURM_JOB_ID)
EXIT_CODE=$?

if [ $EXIT_CODE -eq 10 ]; then
    echo "⚠️ Chưa tìm thấy GPU đủ $REQUIRED_VRAM MB. Requeue..."
    echo "$CHECK_OUT"
    exit 0 # Thoát để Slurm đưa vào queue lại
elif [ $EXIT_CODE -eq 11 ]; then
    echo "❌ Lỗi: Không tìm thấy GPU phù hợp sau nhiều lần thử."
    echo "$CHECK_OUT"
    exit 1 # Lỗi thật sự, dừng Job
fi

BEST_GPU=$CHECK_OUT
echo "✅ Job $SLURM_JOB_ID bắt đầu trên GPU: $BEST_GPU"

# =========================================================
# 3. KHỞI TẠO PRIVATE MPS SERVER (BẮT BUỘC)
# =========================================================
export CUDA_MPS_PIPE_DIRECTORY=/tmp/nvidia-mps-job$SLURM_JOB_ID
export CUDA_MPS_LOG_DIRECTORY=/tmp/nvidia-mps-log-job$SLURM_JOB_ID

# Xóa sạch dấu vết cũ và tạo mới pipe
rm -rf $CUDA_MPS_PIPE_DIRECTORY $CUDA_MPS_LOG_DIRECTORY
mkdir -p $CUDA_MPS_PIPE_DIRECTORY $CUDA_MPS_LOG_DIRECTORY

# Gán GPU đã tìm được cho Job
export CUDA_VISIBLE_DEVICES=$BEST_GPU

# =========================================================
# 4. CHẠY CODE CỦA BẠN
# =========================================================
echo "🚀 Đang chạy main.py..."
python -u main.py
