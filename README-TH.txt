KijHub: เข้าสู่ระบบแอดมินด้วย Username + Password

ข้อสำคัญ:
- Supabase Auth ยังคงยืนยันตัวตนด้วยอีเมลและรหัสผ่านอยู่เบื้องหลัง
- หน้าเว็บให้กรอก username; Edge Function จะตรวจ username ที่กำหนดไว้ แล้วส่งการยืนยันไปยัง Supabase Auth
- ไม่ได้สร้างบัญชี Auth ใหม่ และไม่เปลี่ยนรหัสผ่านเดิม
- ผู้ใช้ต้องมี public.profiles.role = 'admin' ก่อน

ติดตั้ง:
1) นำ admin-login.html, style.css และ supabase-config.js ไปไว้ในโฟลเดอร์เว็บ KijHub
2) หากมี style.css หรือ supabase-config.js เดิม ให้รวมการเปลี่ยนแปลงแทนการเขียนทับไฟล์ที่มีสไตล์/ค่าอื่น
3) ติดตั้ง Supabase CLI และล็อกอิน แล้ว deploy function:
   supabase functions deploy admin-login --project-ref qqicimdamjkyqydifyzr
4) ตั้งค่า secrets (แทนค่าตัวอย่างด้วยข้อมูลจริง):
   supabase secrets set ADMIN_LOGIN_USERNAME='por_rr' ADMIN_LOGIN_EMAIL='อีเมลแอดมินที่สมัครจริง' --project-ref qqicimdamjkyqydifyzr
   SUPABASE_URL และ SUPABASE_ANON_KEY เป็นค่าที่ Supabase จัดให้ใน Function environment; หากไม่มี ให้ตั้งค่าจาก Project Settings > API โดยใช้ publishable/anon key เท่านั้น
5) ใน Supabase SQL Editor ตั้งสิทธิ์ให้บัญชีที่สมัครไว้:
   UPDATE public.profiles SET role='admin' WHERE lower(email)=lower('อีเมลแอดมินที่สมัครจริง');
6) เพิ่มลิงก์ไป admin-login.html จากหน้าแรก และให้ admin.html ตรวจ session/role ซ้ำก่อนแสดงข้อมูล

ห้ามนำ service_role/secret key ไปใส่ในไฟล์หน้าเว็บหรือส่งให้ผู้อื่น
ห้าม hardcode password ไว้ใน source code หรือ GitHub
