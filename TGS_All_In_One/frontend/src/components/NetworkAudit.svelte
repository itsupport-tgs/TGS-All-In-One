<script>
    import { onMount } from "svelte";
    import { GetStats } from "../../wailsjs/go/main/App";

    let stats = {};
    let statsInterval;

    async function refreshData() {
        try {
            stats = await GetStats();
        } catch (_) {}
    }

    onMount(() => {
        refreshData();
        statsInterval = setInterval(refreshData, 1000);
        return () => clearInterval(statsInterval);
    });
</script>

<div class="page">
    <div class="page-header">
        <div>
            <h1 class="page-title">Network Audit</h1>
            <p class="page-desc">Advanced traffic telemetry and gateway monitoring.</p>
        </div>
        <div style="display: flex; gap: 12px;">
            <div class="tag-on">SSL Active</div>
            <div class="tag-accent">HSTS Enabled</div>
        </div>
    </div>

    <div class="grid" style="display: grid; grid-template-columns: 2fr 1fr; gap: 24px;">
        <!-- TRAFFIC CHART -->
        <div class="card">
            <h2 class="section-label">Real-time Traffic (MB/s)</h2>
            <div style="height: 220px; position: relative;">
                 <svg viewBox="0 0 400 150" style="width: 100%; height: 100%; overflow: visible;">
                    <defs>
                        <linearGradient id="areaGrad" x1="0%" y1="0%" x2="0%" y2="100%">
                            <stop offset="0%" style="stop-color:var(--accent2); stop-opacity:0.2" />
                            <stop offset="100%" style="stop-color:var(--accent2); stop-opacity:0" />
                        </linearGradient>
                    </defs>
                    <!-- Background Area -->
                    <path d="M0,150 L0,110 L40,100 L80,120 L120,80 L160,90 L200,50 L240,70 L280,30 L320,60 L360,20 L400,40 L400,150 Z" fill="url(#areaGrad)" />
                    
                    <!-- Line -->
                    <path 
                        d="M0,110 L40,100 L80,120 L120,80 L160,90 L200,50 L240,70 L280,30 L320,60 L360,20 L400,40" 
                        fill="none" 
                        stroke="var(--accent2)" 
                        stroke-width="3" 
                        style="filter: drop-shadow(0 0 8px var(--accent2-dim));"
                    />
                 </svg>
            </div>
            <div style="display: flex; justify-content: space-between; margin-top: 12px;">
                <div class="kv">
                    <span class="kv-k">Download Packets</span>
                    <span class="kv-v" style="color: var(--accent2);">{stats?.Network?.In || 0} MB</span>
                </div>
                <div class="kv">
                    <span class="kv-k">Upload Packets</span>
                    <span class="kv-v" style="color: var(--accent);">{stats?.Network?.Out || 0} MB</span>
                </div>
            </div>
        </div>

        <!-- HEALTH GAUGE -->
        <div class="card" style="display: flex; flex-direction: column; align-items: center; justify-content: center; text-align: center;">
            <h2 class="section-label">Network Integrity</h2>
            <div style="width: 140px; height: 140px; position: relative; display: flex; align-items: center; justify-content: center; margin: 20px 0;">
                <svg viewBox="0 0 100 100" style="width: 100%; height: 100%; transform: rotate(-90deg);">
                    <circle cx="50" cy="50" r="45" fill="none" stroke="rgba(255,255,255,0.05)" stroke-width="8" />
                    <circle cx="50" cy="50" r="45" fill="none" stroke="var(--accent2)" stroke-width="8" stroke-dasharray="283" stroke-dashoffset="30" style="filter: drop-shadow(0 0 5px var(--accent2));" />
                </svg>
                <div style="position: absolute; display: flex; flex-direction: column; align-items: center;">
                    <span style="font-size: 28px; font-weight: 800; color: var(--text);">94</span>
                    <span style="font-size: 10px; opacity: 0.5; letter-spacing: 1px;">PERCENT</span>
                </div>
            </div>
            <p class="text-dim" style="font-size: 12px;">Optimization: Optimal</p>
        </div>
    </div>

    <!-- DEVICES LIST -->
    <div class="card" style="margin-top: 24px;">
        <h2 class="section-label">Inventory & Device Mapping</h2>
        <div class="modern-table">
            <div class="table-header">
                <span>IDENTITY</span>
                <span>IP ADDRESS</span>
                <span>SIGNAL</span>
                <span>STATUS</span>
            </div>
            <div class="table-row">
                <span>Main Gateway</span>
                <span class="text-dim">192.168.1.1</span>
                <span style="color: var(--success);">Strong</span>
                <span class="tag-on">Secure</span>
            </div>
            <div class="table-row">
                <span>Workstation-X1</span>
                <span class="text-dim">192.168.1.42</span>
                <span style="color: var(--success);">Strong</span>
                <span class="tag-on">Verified</span>
            </div>
            <div class="table-row">
                <span>Unknown Android</span>
                <span class="text-dim">192.168.1.107</span>
                <span style="color: var(--warning);">Intermittent</span>
                <span class="tag-neutral">Guest</span>
            </div>
        </div>
    </div>
</div>
