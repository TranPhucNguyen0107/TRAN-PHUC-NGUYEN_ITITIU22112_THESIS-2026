import os
from google.oauth2 import service_account
from googleapiclient.discovery import build

CREDENTIALS_FILE = 'credentials.json'

def main():
    print("🧹 ĐANG KIỂM TRA DRIVE CỦA SERVICE ACCOUNT...")
    if not os.path.exists(CREDENTIALS_FILE):
        print("❌ Không tìm thấy file credentials.json")
        return

    # Xác thực với quyền được phép xóa file
    SCOPES = ['https://www.googleapis.com/auth/drive']
    creds = service_account.Credentials.from_service_account_file(CREDENTIALS_FILE, scopes=SCOPES)
    service = build('drive', 'v3', credentials=creds)

    try:
        # Tìm tất cả các file mà con bot này làm chủ sở hữu (bao gồm cả file rác)
        query = "'me' in owners"
        
        # Lấy danh sách file (lặp qua các trang nếu có nhiều file)
        page_token = None
        files_deleted = 0
        
        while True:
            results = service.files().list(
                q=query, 
                fields="nextPageToken, files(id, name)",
                pageToken=page_token
            ).execute()
            
            items = results.get('files', [])
            
            if not items and files_deleted == 0:
                print("✨ Drive của Bot đang trống rỗng, không có rác!")
                break
                
            for item in items:
                print(f"🗑️ Đang xóa file rác: {item['name']} (ID: {item['id']})")
                try:
                    service.files().delete(fileId=item['id']).execute()
                    files_deleted += 1
                except Exception as e:
                    print(f"   ⚠️ Lỗi khi xóa {item['name']}: {e}")

            page_token = results.get('nextPageToken')
            if not page_token:
                break
                
        if files_deleted > 0:
            print(f"✅ ĐÃ DỌN SẠCH THÀNH CÔNG {files_deleted} FILE RÁC!")
            
    except Exception as e:
        print(f"❌ Lỗi: {e}")

if __name__ == '__main__':
    main()
