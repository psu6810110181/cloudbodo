#!/bin/bash
set -e

# --- ตั้งค่า ---
CONTAINER_NAME="postgres" # เปลี่ยนให้ตรงกับชื่อ Container ใน docker-compose.yml ของคนที่ 2
DB_NAME="ticketdb"
DB_USER="postgres"
BACKUP_DIR="/home/$USER/db_backups"
DATE=$(date +"%Y%m%d_%H%M%S")
BACKUP_FILE="${BACKUP_DIR}/${DB_NAME}_${DATE}.sql.gz"
GCS_BUCKET="gs://ticket-images-project-cc2117db-f53e-4a19-a44/db-backups"

# สร้างโฟลเดอร์เก็บไฟล์ Backup ถ้ายังไม่มี
mkdir -p "$BACKUP_DIR"

echo "[$(date)] Starting backup for database: $DB_NAME..."

# 1. Dump ข้อมูลจาก PostgreSQL Container และบีบอัดเป็น .gz
docker exec "$CONTAINER_NAME" pg_dump -U "$DB_USER" "$DB_NAME" | gzip > "$BACKUP_FILE"

echo "[$(date)] Backup saved locally to $BACKUP_FILE"

# 2. (ทางเลือก) อัปโหลดขึ้น Cloud Storage Bucket (ถ้า VM มีสิทธิ์ Storage Object Creator)
if command -v gsutil &> /dev/null; then
  gsutil cp "$BACKUP_FILE" "$GCS_BUCKET/" && echo "[$(date)] Uploaded to $GCS_BUCKET/"
fi

# 3. ลบไฟล์ Backup เก่าใน VM ที่เกิน 7 วัน เพื่อไม่ให้ Disk เต็ม
find "$BACKUP_DIR" -type f -name "*.sql.gz" -mtime +7 -delete

echo "[$(date)] Backup process completed."