import { supabase } from './supabase.js';
const form = document.getElementById('adminLoginForm');
const message = document.getElementById('adminMessage');
const submitButton = form.querySelector('button[type="submit"]');
const showMessage = (text) => { message.textContent = text || ''; };

async function checkAdmin(user) {
  const { data: profile, error } = await supabase
    .from('profiles').select('role').eq('id', user.id).maybeSingle();
  if (error) throw error;
  if (profile?.role !== 'admin') {
    await supabase.auth.signOut();
    throw new Error('บัญชีนี้ไม่มีสิทธิ์ผู้ดูแลระบบ กรุณาใช้บัญชีแอดมิน');
  }
  location.href = 'admin.html';
}

// If an authenticated admin opens this page, send them to the admin dashboard.
const { data: { user } } = await supabase.auth.getUser();
if (user) {
  try { await checkAdmin(user); }
  catch (error) { showMessage(error.message); }
}

form.addEventListener('submit', async (event) => {
  event.preventDefault();
  submitButton.disabled = true;
  showMessage('กำลังตรวจสอบบัญชีผู้ดูแล...');
  const email = document.getElementById('adminEmail').value.trim();
  const password = document.getElementById('adminPassword').value;
  const { data, error } = await supabase.auth.signInWithPassword({ email, password });
  if (error) {
    showMessage('เข้าสู่ระบบไม่สำเร็จ: อีเมลหรือรหัสผ่านไม่ถูกต้อง');
    submitButton.disabled = false;
    return;
  }
  try {
    await checkAdmin(data.user);
  } catch (error) {
    showMessage(error.message || 'ไม่สามารถตรวจสอบสิทธิ์ผู้ดูแลได้');
    submitButton.disabled = false;
  }
});
