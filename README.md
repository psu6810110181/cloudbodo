# Simple Ticket & Alert System (cloudbodo)

เว็บแอปพลิเคชันระบบแจ้งซ่อม/แจ้งปัญหาและส่งการแจ้งเตือนอัตโนมัติแบบ **Hybrid Cloud Architecture** บน Google Cloud Platform (GCP) ผสานการทำงานระหว่าง Serverless (Cloud Run, Pub/Sub, Cloud Functions), ฐานข้อมูลบน Compute Engine VM (PostgreSQL 16), Infrastructure as Code (Terraform), CI/CD (Cloud Build), Kubernetes Manifests, โหลดเทสต์ (k6) และแนวทาง FinOps

---

## สถาปัตยกรรมระบบ (Hybrid Cloud — 5 Layers)
1. **Client & Simulation Layer:** Web Browser (HTTPS), Python IoT Simulator (`iot-simulator/`), k6 Load Testing (`infra/loadtest.js`)
2. **Routing & Ingress Layer:** Google Cloud Run (`ticket-app`) รัน FastAPI + Frontend พร้อม JWT Auth (User/Admin), `ThreadPoolExecutor` Concurrency และ Autoscaling (`min=0, max=5, concurrency=40`)
3. **Serverless Messaging & Alert Layer:** Pub/Sub (`ticket-events`) → Cloud Function (`functions/`) → Discord Webhook (`#system-alerts`), Cloud Storage เก็บรูปภาพ, Secret Manager และ Cloud Monitoring
4. **Database & Infrastructure Layer:** Compute Engine VM (Ubuntu) รัน PostgreSQL 16 (`ticketdb`, Port 5432) ผ่าน Docker Compose พร้อม Daily Snapshot และ Backup Cronjob (`infra/backup_db.sh`)
5. **Automation & IaC Pipeline:** GitHub → Cloud Build (`cloudbuild.yaml`) → Artifact Registry (`ticket-repo`) → Cloud Run; จัดการโครงสร้างพื้นฐานด้วย Terraform (`terraform/`)

---

## โครงสร้างโปรเจกต์

    cloudbodo/
    ├── app/              # FastAPI Backend, worker.py, Frontend (login/dashboard), Dockerfile
    ├── functions/        # Cloud Function (Pub/Sub -> Discord Webhook)
    ├── iot-simulator/    # Python IoT Sensor Simulator -> Pub/Sub
    ├── infra/            # Database backup script (backup_db.sh) และ k6 load test (loadtest.js)
    ├── k8s/              # Kubernetes Manifests (deployment.yaml, service.yaml, hpa.yaml)
    ├── terraform/        # Terraform IaC (APIs, Artifact Registry, Pub/Sub, GCS Bucket)
    ├── cloudbuild.yaml   # CI/CD Pipeline (Build -> Push -> Deploy Cloud Run)
    ├── Makefile          # คำสั่ง Automation (build, run, deploy, tf-apply)
    └── .env.example      # ตัวอย่างตัวแปร Environment

---

## สภาพแวดล้อม GCP หลัก
| รายการ | ค่าที่ใช้งาน |
| :--- | :--- |
| **Project ID** | `project-cc2117db-f53e-4a19-a44` |
| **Region** | `asia-southeast1` |
| **Artifact Registry** | `asia-southeast1-docker.pkg.dev/project-cc2117db-f53e-4a19-a44/ticket-repo` |
| **Cloud Run Service** | `ticket-app` (`https://ticket-app-214511192687.asia-southeast1.run.app`) |
| **Pub/Sub Topic** | `ticket-events` (Test Sub: `ticket-events-test-sub`) |
| **Cloud Storage** | `ticket-images-project-cc2117db-f53e-4a19-a44` (Lifecycle ลบไฟล์เกิน 30 วัน) |

---

## คำสั่งใช้งาน (Makefile)
คัดลอก `.env.example` เป็น `.env` และกรอกค่าสำหรับรันบนเครื่อง (ห้าม Commit `.env` ขึ้น Git) จากนั้นใช้งานผ่านคำสั่ง:

    make build      # Build Docker image จาก ./app
    make run        # รัน Container บนเครื่องที่พอร์ต 8080 โดยใช้ .env
    make deploy     # สั่ง Cloud Build สร้าง Image และ Deploy ขึ้น Cloud Run
    make tf-apply   # รัน terraform init และ terraform apply ในโฟลเดอร์ terraform/

---

## มาตรการ Security & FinOps
* **Security:** จัดการค่าลับผ่าน Google Secret Manager, กันไฟล์ `.env` และ `*.tfstate` ใน `.gitignore`, ใช้ Health Check `GET /health` และกำหนดสิทธิ์แบบ Least Privilege IAM
* **FinOps:** ตั้ง Billing Budget Alerts (50% / 80% / 100%), ปรับขนาด Cloud Run แบบ Scale-to-Zero (`min=0, max=5, concurrency=40`), ตั้ง GCS Lifecycle Rule ลบไฟล์เก่าเกิน 30 วัน และเปิดใช้ External Load Balancer เฉพาะช่วงสาธิต/พรีเซนต์

---

## การแบ่งหน้าที่ในทีม (3 คน)
* **App Dev:** FastAPI Backend, Frontend, `iot-simulator/`, Cloud Function (`functions/`)
* **Cloud & DevOps:** Git Workflow, `Makefile`, `terraform/`, CI/CD (`cloudbuild.yaml`), Cloud Run, Pub/Sub, Load Balancer, FinOps
* **Infra, SRE & Security:** Compute Engine VM (PostgreSQL 16), Snapshot/Backup, Secret Manager, IAM, Cloud Monitoring, k6 Load Test
