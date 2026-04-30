import os
from huggingface_hub import snapshot_download

# Tên model (Chính xác như trên Hugging Face)
MODEL_ID = "Qwen/Qwen3-VL-8B-Instruct" 

# Nơi lưu (Lưu vào thư mục models cho gọn)
LOCAL_DIR = "./models/Qwen3-VL-8B-Instruct"

print(f"⏳ Đang kết nối để tải {MODEL_ID}...")
print(f"📂 Lưu tại: {LOCAL_DIR}")
print("⚠️ Lưu ý: Nếu model này chưa public hoặc sai tên, nó sẽ báo lỗi 404/401.")

try:
    path = snapshot_download(
        repo_id=MODEL_ID,
        local_dir=LOCAL_DIR,
        local_dir_use_symlinks=False, # Tải file thật
        resume_download=True,         # Mất mạng tải lại được
        max_workers=8                 # Tải nhanh hơn
    )
    print(f"✅ TẢI THÀNH CÔNG! Model nằm ở: {path}")
except Exception as e:
    print("\n❌ LỖI RỒI:")
    print(e)
    print("\n💡 GỢI Ý KHẮC PHỤC:")
    print("1. Kiểm tra lại tên Model có đúng 100% không?")
    print("2. Model này có private không? (Nếu có phải login bằng token)")
