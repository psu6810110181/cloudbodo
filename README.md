Simple Ticket & Alert System (Cloud-Native Architecture)

ระบบแจ้งซ่อม / บันทึกเหตุการณ์ออนไลน์ ที่ออกแบบตามหลัก Cloud-Native, DevOps และ SRE บน Google Cloud Platform (GCP) รองรับผู้ใช้งานหลายคน (Multiusers), การแจ้งเตือนแบบ Real-time ผ่าน Pub/Sub & Cloud Function รวมถึงมีระบบสำรองข้อมูล เฝ้าระวัง และทดสอบโหลดครบวงจร

(โปรเจกต์นี้พัฒนาแบบ Collaborative โดยสมาชิกทั้ง 3 คนร่วมกันออกแบบ พัฒนา และ Deploy ไปพร้อมกันในทุกส่วน)

🖥 หน้าตาและฟีเจอร์หลักของเว็บ (UI / Working Prototype)

โปรเจกต์นี้ออกแบบให้เรียบง่ายและทำงานได้จริงใน 2 หน้าจบ ด้วย HTML/JS + Tailwind CSS เพื่อเน้นโฟกัสที่การเชื่อมต่อระบบ Cloud และ DevOps:

1. หน้าเข้าสู่ระบบและสมัครสมาชิก (Login / Register)

กล่องฟอร์มตรงกลางหน้าจอสำหรับกรอก Username, Password, และเลือก Role (User / Admin)

รองรับระบบ Multiusers และการยืนยันตัวตนด้วย JWT Authentication

2. หน้าหลัก (Dashboard & Create Ticket)

แบ่งพื้นที่หน้าจอเป็น 2 ฝั่งชัดเจน พร้อมแถบด้านบนที่แสดงชื่อระบบ, สิทธิ์ผู้ใช้งาน (Role: User หรือ Role: Admin), และปุ่ม Sign Out:

ฝั่งซ้าย (Create New Ticket): ฟอร์มสำหรับกรอกหัวข้อ (Title), รายละเอียด (Description), และแนบรูปภาพ (Attach Image -> อัปโหลดลง Cloud Storage) เมื่อกดปุ่ม Submit Ticket ระบบจะส่ง Event ผ่าน Pub/Sub → Cloud Function → แจ้งเตือนเข้า Discord Webhook ทันที

ฝั่งขวา (ตารางรายการ Ticket): มีแท็บกรองสถานะ All | Open | Closed โดยแยกมุมมองตามสิทธิ์:

มุมมอง User (My Submitted Tickets): แสดงเฉพาะรายการที่ตนเองแจ้ง พร้อมรูปภาพแนบ, สถานะ, และเวลาที่แจ้ง (ไม่มีปุ่มเปลี่ยนสถานะ)

มุมมอง Admin (Ticket History & Status): แสดงรายการ Ticket ทั้งหมดในระบบ พร้อมปุ่ม Close Ticket เพื่อเปลี่ยนสถานะจาก OPEN เป็น CLOSED

🏗 สถาปัตยกรรมระบบ (Tech Stack)

Frontend: HTML/JS + Tailwind CSS (รันบน Cloud Run)

Backend: Python (FastAPI) + JWT Auth + ThreadPoolExecutor (Concurrency)

Database: PostgreSQL 16 (รันผ่าน Docker Compose บน GCP Compute Engine VM)

Messaging & Serverless: Google Cloud Pub/Sub, Cloud Functions, Cloud Storage

DevOps & IaC: Docker, Cloud Build, Terraform, Makefile, Kubernetes (YAML/HPA)

SRE & Security: Secret Manager, Cloud IAM, Cloud Monitoring, Discord Webhook, k6

📂 โครงสร้างโปรเจกต์

├── app/                # โค้ด Frontend, Backend (FastAPI), Dockerfile
├── functions/          # โค้ด Cloud Function (รับ Pub/Sub -> แจ้งเตือน Discord)
├── iot-simulator/      # สคริปต์ Python จำลองเซนเซอร์ยิงเข้า Pub/Sub
├── infra/              # docker-compose.yml (DB), backup_db.sh, loadtest.js (k6)
├── k8s/                # ไฟล์ YAML (Deployment, Service, HPA)
├── terraform/          # ไฟล์ IaC (main.tf, variables.tf)
├── cloudbuild.yaml     # CI/CD Pipeline
├── Makefile            # คำสั่งลัด (build, run, deploy, tf-apply)
└── .env.example        # ตัวอย่างตัวแปร Environment (ห้าม Push ไฟล์ .env จริง)


🗄 โครงสร้างฐานข้อมูล (PostgreSQL)

Database Name: ticketdb | Port: 5432

users: id, username, password_hash, role

tickets: id, user_id, title, description, image_url, status, created_at
