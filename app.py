from fastapi import FastAPI, HTTPException
from fastapi.responses import FileResponse
from fastapi.staticfiles import StaticFiles
from pydantic import BaseModel
import subprocess
import os
import re
import glob
app = FastAPI()

# Phục vụ các file HTML, CSS, JS trong thư mục 'static'
app.mount("/static", StaticFiles(directory="static"), name="static")

class ProcessRequest(BaseModel):
    url: str

@app.get("/")
def read_root():
    return FileResponse("static/index.html")

@app.post("/process")
def process_url(request: ProcessRequest):
    # Dùng regex bóc tách ID của thư mục Drive từ URL
    match = re.search(r'folders/([a-zA-Z0-9_-]+)', request.url)
    if not match:
        match = re.search(r'id=([a-zA-Z0-9_-]+)', request.url)
    
    folder_id = match.group(1) if match else request.url
    
    # Chuẩn bị biến môi trường để Slurm truyền cho main.py
    env = os.environ.copy()
    env["DRIVE_FOLDER_ID"] = folder_id
    
    # Xóa log cũ (nếu có) để chuẩn bị cho phiên chạy mới
    if os.path.exists("result.out"):
        os.remove("result.out")

    # Gọi hệ thống Slurm
    try:
        subprocess.Popen(["sbatch", "run_job.sh"], env=env)
        return {"status": "started", "message": "Slurm job submitted."}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@app.get("/logs")
def get_logs():
    if not os.path.exists("result.out"):
        return {"logs": ["> Đang chờ hệ thống Slurm khởi tạo file log..."], "finished": False}
    
    with open("result.out", "r", encoding="utf-8") as f:
        lines = f.readlines()
    
    # SỬA LỖI 2: Xóa cái [-100:], trả về toàn bộ log để web có thể cuộn lên xem lịch sử
    logs = [line.strip() for line in lines]
    
    finished = any("HOÀN TẤT!" in line for line in lines[-20:])
             
    return {"logs": logs, "finished": finished}

@app.get("/download")
def download_file():
    try:
        if not os.path.exists("result.out"):
            return {"error": "Chưa có log record."}

        with open("result.out", "r", encoding="utf-8") as f:
            content = f.read()
            
            # Dùng regex này: Nó sẽ lấy mọi thứ sau chữ 'vào' cho đến hết đuôi '.json'
            # [^\s]+ nghĩa là lấy các ký tự không phải khoảng trắng (hỗ trợ tiếng Việt)
            matches = re.findall(r'vào\s+([^\s]+\.json)', content)
            
            if matches:
                # Lấy cái tên file cuối cùng xuất hiện trong log
                exact_filename = matches[-1].strip()
                
                # Loại bỏ các ký tự điều khiển tàng hình nếu có
                exact_filename = re.sub(r'\x1b\[[0-9;]*m', '', exact_filename)

                if os.path.exists(exact_filename):
                    # Quan trọng: filename=exact_filename giúp trình duyệt đặt đúng tên khi tải về
                    return FileResponse(exact_filename, media_type='application/json', filename=exact_filename)
                else:
                    return {"error": f"Tìm thấy tên '{exact_filename}' trong log nhưng file thực tế không tồn tại."}
    except Exception as e:
        return {"error": str(e)}
    
    return {"error": "Không tìm thấy dòng xác nhận lưu file trong log."}