import { useCallback, useEffect, useState } from "react";
import { supabase } from "./lib/supabase";
import { Button } from "./components/Button";
import { StatusRow, type CheckState } from "./components/StatusRow";

type States = { edge: CheckState; db: CheckState; storage: CheckState };
const LOADING: States = { edge: { kind: "loading" }, db: { kind: "loading" }, storage: { kind: "loading" } };

interface HealthResult {
  ok: boolean;
  missing_tables: string[];
  media_bucket: boolean;
}

async function checkEdge(): Promise<CheckState> {
  try {
    const res = await fetch("/api/health", { cache: "no-store" });
    if (!res.ok) throw new Error(String(res.status));
    const j = (await res.json()) as { env: string };
    return { kind: "ok", detail: `Lingkungan: ${j.env}` };
  } catch {
    return {
      kind: "error",
      message: import.meta.env.DEV
        ? "Normal saat development lokal: fungsi ini hanya aktif setelah deploy ke Cloudflare."
        : "Fungsi /api/health tidak merespons. Pastikan folder functions/ ikut ter-upload ke GitHub.",
    };
  }
}

async function checkSupabase(): Promise<{ db: CheckState; storage: CheckState }> {
  if (!supabase) {
    const e: CheckState = {
      kind: "error",
      message: "VITE_SUPABASE_URL / VITE_SUPABASE_ANON_KEY belum diisi, atau belum di-deploy ulang setelah diisi.",
    };
    return { db: e, storage: e };
  }
  const { data, error } = await supabase.rpc("health_check");
  if (error) {
    const e: CheckState = {
      kind: "error",
      message: `Supabase menolak: ${error.message}. Pastikan SQL migrasi sudah dijalankan.`,
    };
    return { db: e, storage: e };
  }
  const r = data as HealthResult;
  return {
    db:
      r.missing_tables.length === 0
        ? { kind: "ok", detail: "Semua 21 tabel inti ditemukan" }
        : { kind: "error", message: `Tabel belum ada: ${r.missing_tables.join(", ")}` },
    storage: r.media_bucket
      ? { kind: "ok", detail: "Bucket privat “media” tersedia" }
      : { kind: "error", message: "Bucket “media” belum dibuat. Jalankan ulang SQL migrasi." },
  };
}

export function App() {
  const [s, setS] = useState<States>(LOADING);

  const check = useCallback(async () => {
    setS(LOADING);
    const [edge, sb] = await Promise.all([checkEdge(), checkSupabase()]);
    setS({ edge, db: sb.db, storage: sb.storage });
  }, []);

  useEffect(() => { void check(); }, [check]);

  const states = [s.edge, s.db, s.storage];
  const loading = states.some((x) => x.kind === "loading");
  const allOk = states.every((x) => x.kind === "ok");
  // Saat development lokal, fungsi edge memang tidak ada; DB+Storage cukup.
  const dataOk = s.db.kind === "ok" && s.storage.kind === "ok";

  return (
    <main className="page">
      <section className="hero">
        <div className="eyebrow">Wedding Platform · Tahap 1</div>
        <h1>Fondasi Siap Diuji</h1>
        <p className="muted">Pemeriksaan Cloudflare, database Supabase, dan penyimpanan Supabase Storage.</p>
      </section>

      <div className="card">
        <StatusRow title="Cloudflare (Pages Function)" hint="Memeriksa /api/health" state={s.edge} />
        <StatusRow title="Database (Supabase Postgres)" hint="Memeriksa skema lewat health_check()" state={s.db} />
        <StatusRow title="Penyimpanan (Supabase Storage)" hint="Memeriksa bucket “media”" state={s.storage} />
      </div>

      <div className="stack" style={{ marginTop: 24 }}>
        {allOk && <div className="alert" style={{ background: "#e3f1e8", color: "#2f7d4f", borderColor: "#bfdcca" }}>Semua komponen fondasi berfungsi. Tahap 1 selesai — siap lanjut ke Tahap 2 (Auth &amp; multi-tenant).</div>}
        {!allOk && !loading && <div className="alert">{dataOk ? "Database & storage OK; periksa baris Cloudflare." : "Ada komponen bermasalah."} Lihat bagian “Pemecahan masalah” di docs/02-TUTORIAL-PEMASANGAN.md.</div>}
        <Button variant="ghost" onClick={() => void check()} disabled={loading}>Periksa ulang</Button>
      </div>
    </main>
  );
}
