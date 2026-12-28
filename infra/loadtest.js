import http from 'k6/http';
import { check, sleep } from 'k6';

// ตั้งค่าจำนวนผู้ใช้จำลอง (VUs) เพื่อกระตุ้นให้ Cloud Run ขยาย Instance
export const options = {
  stages: [
    { duration: '30s', target: 10 },  // ค่อยๆ เพิ่มเป็น 10 คนพร้อมกัน
    { duration: '1m', target: 50 },   // อัดโหลด 50 คนพร้อมกัน (เกิน concurrency=40 เพื่อให้ Scale)
    { duration: '30s', target: 100 }, // พีคสุด 100 คนพร้อมกัน
    { duration: '30s', target: 0 },   // ค่อยๆ ลดลงเหลือ 0
  ],
  thresholds: {
    http_req_failed: ['rate<0.05'],   // ยอมให้ Error ได้ไม่เกิน 5%
    http_req_duration: ['p(95)<2000'], // 95% ของ Request ควรตอบกลับใน 2 วินาที
  },
};

const BASE_URL = __ENV.TARGET_URL || 'https://ticket-app-214511192687.asia-southeast1.run.app';

export default function () {
  const res = http.get(BASE_URL);

  check(res, {
    'status is 200': (r) => r.status === 200,
    'response time < 2s': (r) => r.timings.duration < 2000,
  });

  sleep(0.5); // หน่วงเวลา 0.5 วินาทีต่อผู้ใช้ก่อนยิงรอบต่อไป
}