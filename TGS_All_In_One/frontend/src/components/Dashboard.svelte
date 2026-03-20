<script>
  import { onMount } from "svelte";
  import {
    GetStats,
    GetAudit,
    GetDashboardStatus,
  } from "../../wailsjs/go/main/App";
  import { logStore } from "../stores/log.js";

  let stats = null;
  let data = {};
  let st = {};
  let statsInt;
  let isApplyingTweaks = false;
  let tweakDone = false;

  async function loadData() {
    try {
      [data, st] = await Promise.all([GetAudit(), GetDashboardStatus()]);
    } catch (_) {}
  }

  async function updateStats() {
    try {
      stats = await GetStats();
    } catch (_) {}
  }

  onMount(() => {
    loadData();
    updateStats();
    statsInt = setInterval(updateStats, 1000);
    return () => clearInterval(statsInt);
  });

  $: cpuPct = stats?.CPU || 0;
  $: ramPct = stats?.RAM?.Percent || 0;
  $: diskPct = stats?.Disk || 0;
  $: netIn = stats?.Network?.In || 0;
  $: netOut = stats?.Network?.Out || 0;

  function pctColor(p) {
    if (p >= 85) return "var(--danger)";
    if (p >= 60) return "var(--warn)";
    return "var(--success)";
  }
</script>

<!-- ───── DASHBOARD ──────────────────────────────────────────── -->
<div class="dash">
  <!-- ── ROW 1: stat cards ── -->
  <div class="stat-row">
    {#each [
      { label: "CPU", value: cpuPct, suffix: "%", icon: "🖥️" },
      { label: "RAM", value: ramPct, suffix: "%", icon: "🧠" },
      { label: "DISK", value: diskPct, suffix: "%", icon: "💾" },
      { label: "NET ↓", value: netIn, suffix: " MB", icon: "🌐" },
    ] as s}
      <div class="stat-card">
        <div class="stat-icon">{s.icon}</div>
        <div class="stat-body">
          <span class="stat-label">{s.label}</span>
          <span class="stat-value" style="color:{pctColor(s.value)}"
            >{s.value}{s.suffix}</span
          >
        </div>
        <div class="stat-bar">
          <div
            class="stat-bar-fill"
            style="width:{Math.min(s.value, 100)}%; background:{pctColor(s.value)}"
          ></div>
        </div>
      </div>
    {/each}
  </div>

  <!-- ── ROW 2: info + action ── -->
  <div class="info-row">
    <!-- System Info -->
    <div class="card info-card">
      <div class="card-title">System Profile</div>
      <table class="info-table">
        <tbody>
          <tr><td class="ik">PC Name</td><td class="iv">{data?.System?.PC || "—"}</td></tr>
          <tr><td class="ik">User</td><td class="iv">{data?.System?.UserName || "—"}</td></tr>
          <tr><td class="ik">OS</td><td class="iv">{data?.System?.OS || "—"}</td></tr>
          <tr><td class="ik">IP Address</td><td class="iv">{data?.Network?.IP || "—"}</td></tr>
          <tr><td class="ik">CPU Model</td><td class="iv" title={data?.Hardware?.CPU || ""}>{(data?.Hardware?.CPU || "—").slice(0, 32)}{(data?.Hardware?.CPU || "").length > 32 ? "…" : ""}</td></tr>
          <tr><td class="ik">RAM Total</td><td class="iv">{data?.Hardware?.RAMTotal || "—"}</td></tr>
        </tbody>
      </table>
    </div>

    <!-- Network -->
    <div class="card info-card">
      <div class="card-title">Network</div>
      <table class="info-table">
        <tbody>
          <tr><td class="ik">Adapter</td><td class="iv">{data?.Network?.Adapter || "—"}</td></tr>
          <tr><td class="ik">Gateway</td><td class="iv">{data?.Network?.Gateway || "—"}</td></tr>
          <tr><td class="ik">DNS</td><td class="iv">{data?.Network?.DNS || "—"}</td></tr>
          <tr>
            <td class="ik">Connectivity</td>
            <td class="iv">
              <span class="badge" class:badge-on={st?.Internet} class:badge-off={!st?.Internet}>
                {st?.Internet ? "Online" : "Offline"}
              </span>
            </td>
          </tr>
          <tr><td class="ik">Download</td><td class="iv">{netIn} MB/s</td></tr>
          <tr><td class="ik">Upload</td><td class="iv">{netOut} MB/s</td></tr>
        </tbody>
      </table>
    </div>

    <!-- Quick Action -->
    <div class="card action-card">
      <div class="card-title">System Status</div>
      <div class="status-list">
        <div class="status-item">
          <span class="ik">Firewall</span>
          <span class="badge badge-on">Active</span>
        </div>
        <div class="status-item">
          <span class="ik">Windows Defender</span>
          <span class="badge badge-on">Running</span>
        </div>
        <div class="status-item">
          <span class="ik">Internet</span>
          <span class="badge" class:badge-on={st?.Internet} class:badge-off={!st?.Internet}>{st?.Internet ? "Online" : "Offline"}</span>
        </div>
        <div class="status-item">
          <span class="ik">Services</span>
          <span class="badge badge-on">OK</span>
        </div>
      </div>
    </div>
  </div>
</div>

<style>
  .dash {
    display: flex;
    flex-direction: column;
    gap: 20px;
    padding: 24px;
    height: 100%;
    overflow-y: auto;
  }

  /* Stat row */
  .stat-row {
    display: grid;
    grid-template-columns: repeat(4, 1fr);
    gap: 16px;
  }
  .stat-card {
    background: var(--bg-card);
    border: 1px solid var(--glass-border);
    border-radius: var(--radius);
    padding: 16px 18px 12px;
    backdrop-filter: blur(10px);
    display: flex;
    flex-direction: column;
    gap: 8px;
  }
  .stat-icon { font-size: 1.4rem; }
  .stat-body {
    display: flex;
    justify-content: space-between;
    align-items: baseline;
  }
  .stat-label { font-size: 0.75rem; color: var(--text-dim); font-weight: 600; letter-spacing: 1px; text-transform: uppercase; }
  .stat-value { font-size: 1.35rem; font-weight: 800; font-family: var(--font-mono); }
  .stat-bar { height: 3px; background: rgba(255,255,255,0.07); border-radius: 2px; overflow: hidden; }
  .stat-bar-fill { height: 100%; border-radius: 2px; transition: width 0.5s ease, background 0.3s; }

  /* Info row */
  .info-row { display: grid; grid-template-columns: 1fr 1fr 0.6fr; gap: 16px; }
  .card {
    background: var(--bg-card);
    border: 1px solid var(--glass-border);
    border-radius: var(--radius);
    padding: 18px 20px;
    backdrop-filter: blur(10px);
  }
  .card-title {
    font-size: 0.8rem;
    font-weight: 700;
    text-transform: uppercase;
    letter-spacing: 1.2px;
    color: var(--accent-text);
    margin-bottom: 14px;
  }
  .info-table { width: 100%; border-collapse: collapse; }
  .ik { color: var(--text-dim); font-size: 0.78rem; padding: 5px 12px 5px 0; width: 38%; vertical-align: top; }
  .iv { color: var(--text); font-size: 0.82rem; font-weight: 500; vertical-align: top; word-break: break-all; }

  /* Badge */
  .badge { font-size: 0.7rem; font-weight: 700; padding: 2px 8px; border-radius: 99px; }
  .badge-on { background: var(--success-dim); color: var(--success); }
  .badge-off { background: var(--danger-dim); color: var(--danger); }

  /* Action card */
  .action-card { display: flex; flex-direction: column; }
  .status-list { display: flex; flex-direction: column; gap: 10px; margin-top: 8px; }
  .status-item { display: flex; justify-content: space-between; align-items: center; }
</style>
