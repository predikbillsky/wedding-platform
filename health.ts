// Cloudflare Pages Function — otomatis aktif di alamat /api/health setelah deploy.
// Membuktikan lapisan "edge" Cloudflare berjalan. Tidak membuka data apa pun.
export const onRequestGet = async (context: { env: Record<string, string | undefined> }) =>
  Response.json(
    {
      ok: true,
      service: "wedding-edge",
      env: context.env.APP_ENV ?? "production",
      time: new Date().toISOString(),
    },
    { headers: { "cache-control": "no-store", "x-content-type-options": "nosniff" } },
  );
