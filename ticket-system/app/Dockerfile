FROM python:3.11-slim

WORKDIR /app

# ติดตั้ง dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# คัดลอกโค้ดทั้งหมดในโฟลเดอร์ app/ เข้า container
COPY . .

# Cloud Run จะส่ง PORT มาทาง env (ค่าเริ่มต้นคือ 8080)
ENV PORT=8080
EXPOSE 8080

# รัน FastAPI ด้วย Uvicorn
CMD ["sh", "-c", "uvicorn main:app --host 0.0.0.0 --port ${PORT}"]