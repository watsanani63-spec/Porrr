import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return Response.json({ error: "Method not allowed" }, { status: 405, headers: cors });

  try {
    const { username, password } = await req.json();
    const expectedUsername = Deno.env.get("ADMIN_LOGIN_USERNAME");
    const adminEmail = Deno.env.get("ADMIN_LOGIN_EMAIL");
    const url = Deno.env.get("SUPABASE_URL");
    const anonKey = Deno.env.get("SUPABASE_ANON_KEY");
    if (!expectedUsername || !adminEmail || !url || !anonKey) {
      return Response.json({ error: "ระบบยังตั้งค่าไม่ครบ" }, { status: 500, headers: cors });
    }
    if (typeof username !== "string" || username.trim() !== expectedUsername ||
        typeof password !== "string" || password.length < 1) {
      return Response.json({ error: "ชื่อผู้ใช้หรือรหัสผ่านไม่ถูกต้อง" }, { status: 401, headers: cors });
    }

    const authClient = createClient(url, anonKey, { auth: { persistSession: false } });
    const { data: authData, error: authError } = await authClient.auth.signInWithPassword({
      email: adminEmail, password
    });
    if (authError || !authData.user || !authData.session) {
      return Response.json({ error: "ชื่อผู้ใช้หรือรหัสผ่านไม่ถูกต้อง" }, { status: 401, headers: cors });
    }

    const { data: profile, error: profileError } = await authClient
      .from("profiles").select("role").eq("id", authData.user.id).maybeSingle();
    if (profileError || profile?.role !== "admin") {
      await authClient.auth.signOut();
      return Response.json({ error: "บัญชีนี้ไม่มีสิทธิ์ผู้ดูแลระบบ" }, { status: 403, headers: cors });
    }
    return Response.json({
      access_token: authData.session.access_token,
      refresh_token: authData.session.refresh_token
    }, { headers: cors });
  } catch {
    return Response.json({ error: "ข้อมูลเข้าสู่ระบบไม่ถูกต้อง" }, { status: 400, headers: cors });
  }
});
