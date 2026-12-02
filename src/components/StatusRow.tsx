export type CheckState =
  | { kind: "loading" }
  | { kind: "ok"; detail?: string }
  | { kind: "error"; message: string };

export function StatusRow({ title, hint, state }: { title: string; hint: string; state: CheckState }) {
  return (
    <div className="row" role="status" aria-live="polite">
      <div>
        <div className="row__title">{title}</div>
        <div className="muted" style={{ fontSize: ".88rem" }}>
          {state.kind === "error" ? state.message : state.kind === "ok" && state.detail ? state.detail : hint}
        </div>
      </div>
      {state.kind === "loading" && <span className="badge badge--loading">Memeriksa…</span>}
      {state.kind === "ok" && <span className="badge badge--ok">Terhubung</span>}
      {state.kind === "error" && <span className="badge badge--error">Bermasalah</span>}
    </div>
  );
}
