const API_BASE = window.API_BASE || "";
async function api(path, opts = {}) {
  const isForm = opts.body instanceof FormData;
  const res = await fetch(API_BASE + path, {
    credentials: "include",
    ...opts,
    headers: { ...(opts.body && !isForm ? { "Content-Type": "application/json" } : {}), ...opts.headers },
    body: opts.body && !isForm ? JSON.stringify(opts.body) : opts.body,
  }).catch(() => { throw new Error("network"); });
  if (!res.ok) { const e = new Error("http"); e.status = res.status; throw e; }
  const ct = res.headers.get("content-type") || "";
  if (res.status === 204) return null;
  if (!ct.includes("json")) { const e = new Error("not-json"); e.status = 0; throw e; }
  return res.json();
}
const API = {
  departments: () => api("/api/departments"),
  announcements: () => api("/api/announcements"),
  login: (username, password) => api("/api/auth/login", { method: "POST", body: { username, password } }),
  logout: () => api("/api/auth/logout", { method: "POST" }),
  me: () => api("/api/auth/me"),
  create: fd => api("/api/announcements", { method: "POST", body: fd }),
  update: (id, fd) => api(`/api/announcements/${id}`, { method: "PUT", body: fd }),
  remove: id => api(`/api/announcements/${id}`, { method: "DELETE" }),
};
