# KijHub — ระบบปฏิทินกิจกรรมวิทยาลัยเทคนิคนางรอง

## ฐานข้อมูลที่สร้างไว้แล้ว
- Supabase Project: `KijHub`
- Region: Singapore (`ap-southeast-1`)
- Project ref: `qqicimdamjkyqydifyzr`
- ค่าโปรเจกต์ที่ตรวจสอบก่อนสร้าง: **$0/เดือน** (แผน Free; การใช้งานเกินโควตาหรืออัปเกรดอาจมีค่าใช้จ่าย)
- ตาราง: `profiles`, `activities`, `activity_registrations`
- เปิด RLS และกำหนดนโยบายสิทธิ์พื้นฐานแล้ว

## เริ่มใช้งาน
1. แตกไฟล์ ZIP
2. เปิดโฟลเดอร์ใน VS Code
3. ติดตั้งส่วนขยาย Live Server หรือใช้ `npx serve .`
4. เปิด `index.html` ผ่าน local server (ไม่ควรเปิดด้วย file://)
5. ค่า URL และ Publishable key ใส่ไว้ใน `supabase-config.js` แล้ว

## สร้างบัญชีผู้ดูแลระบบ
1. สมัครสมาชิกผ่านหน้าเว็บตามปกติ และยืนยันอีเมลถ้า Supabase ขอให้ยืนยัน
2. เปิด Supabase Dashboard > SQL Editor
3. รันคำสั่งนี้ โดยแทนอีเมลด้วยอีเมลบัญชีที่จะเป็นแอดมิน:
```sql
update public.profiles
set role = 'admin'
where email = 'ใส่อีเมลแอดมินของคุณ';
```
4. ออกจากระบบแล้วเข้าสู่ระบบใหม่ จากนั้นจะเห็นเมนู “จัดการระบบ”

**สำคัญ:** ห้ามนำ `service_role` หรือ Secret key ไปใส่ในไฟล์หน้าเว็บเด็ดขาด ไฟล์นี้ใช้เฉพาะ Publishable key ซึ่งออกแบบมาสำหรับ client และจำกัดสิทธิ์ด้วย RLS

## หมายเหตุ
- เปิด Email provider ใน Supabase Authentication หากยังไม่ได้เปิด
- หากทดสอบสมัครสมาชิกแล้วไม่เข้าสู่ระบบทันที ให้ตรวจอีเมลยืนยันก่อน
- โค้ดเป็นเว็บแอปแบบ static HTML/JavaScript สามารถอัปโหลดไปยัง static hosting ได้


## หน้าเข้าสู่ระบบผู้ดูแลระบบ
- เปิด `admin-login.html` หรือคลิกลิงก์ “เข้าสู่ระบบผู้ดูแลระบบ” ที่หน้าแรก
- ใช้อีเมลและรหัสผ่านของบัญชีที่สมัครไว้ใน Supabase Auth
- ระบบจะตรวจสอบ `profiles.role` ต้องเป็น `admin` จึงจะเข้าสู่ `admin.html` ได้
- หากยังไม่มีบัญชีแอดมิน ให้สมัครบัญชีจากหน้าแรกก่อน แล้วกำหนดสิทธิ์ใน Supabase SQL Editor:

```sql
UPDATE public.profiles
SET role = 'admin'
WHERE email = 'อีเมลที่สมัครสมาชิก';
```

จากนั้นออกจากระบบและเข้าสู่ระบบใหม่ด้วยหน้า Admin Login ทั้งนี้ระบบใช้ **อีเมล** สำหรับ Supabase Auth ไม่ใช่ชื่อผู้ใช้ เช่น `por_rr` เพียงอย่างเดียว
