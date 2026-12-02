// Cloudflare Worker: melayani /api/* dan menyerahkan sisanya ke file statis (hasil build Vite).
interface Env {
  ASSETS: { fetch(request: Request): Promise<Response> };
  APP_ENV?: string;
}

const JSON_HEADERS = { "cache-control": "no-store", "x-content-type-options": "nosniff" };

export default {
  async fetch(request: Request, env: Env): Promise<Response> {
    const { pathname } = new URL(request.url);

    if (pathname === "/api/health" && request.method === "GET") {
      return Response.json(
        { ok: true, service: "wedding-edge", env: env.APP_ENV ?? "production", time: new Date().toISOString() },
        { headers: JSON_HEADERS },
      );
    }
    if (pathname.startsWith("/api/")) {
      return Response.json({ ok: false, error: { code: "NOT_FOUND", message: "Endpoint tidak ditemukan." } }, { status: 404, headers: JSON_HEADERS });
    }
    return env.ASSETS.fetch(request);
  },
};
