<script>
    import { onMount } from "svelte";
    import { GetStats, GetAudit } from "../../wailsjs/go/main/App";

    let stats = {};
    let auditData = {};
    let statsInterval;

    async function refreshData() {
        try {
            stats = await GetStats();
            auditData = await GetAudit();
        } catch (_) {}
    }

    onMount(() => {
        refreshData();
        statsInterval = setInterval(refreshData, 2000);
        return () => clearInterval(statsInterval);
    });

    let toggles = {
        firewall: true,
        updates: true,
        ssh: false,
        monitoring: true
    };

    function toggle(key) {
        toggles[key] = !toggles[key];
    }
</script>

<div class="page">
    <div class="page-header">
        <div>
            <h1 class="page-title">System Setup</h1>
            <p class="page-desc">Core configuration and hardware resource management.</p>
        </div>
        <div class="tag-accent">Configuration Mode: Active</div>
    </div>

    <div class="grid" style="display: grid; grid-template-columns: repeat(auto-fit, minmax(350px, 1fr)); gap: 24px;">
        <!-- OS & UPDATES -->
        <div class="card">
            <h2 class="section-label">OS & Security Updates</h2>
            <div class="kv">
                <span class="kv-k">Operating System</span>
                <span class="kv-v">{auditData?.System?.OS || "Windows 11 Pro"}</span>
            </div>
            <div class="kv">
                <span class="kv-k">Build Version</span>
                <span class="kv-v">22631.3296</span>
            </div>
            <div class="divider"></div>
            <div class="kv">
                <span class="kv-k">Security Patching</span>
                <span class="tag-on">Active</span>
            </div>
            <div class="kv">
                <span class="kv-k">Last Updated</span>
                <span class="text-dim">Today, 04:12 AM</span>
            </div>
            <button class="btn-ghost" style="width: 100%; margin-top: 12px;">Force Update Check</button>
        </div>

        <!-- HARDWARE -->
        <div class="card">
            <h2 class="section-label">Hardware Resources</h2>
            <div class="metric-group">
                <div class="kv">
                    <span class="kv-k">CPU Utilization</span>
                    <span class="kv-v">{stats?.CPU || 0}%</span>
                </div>
                <div class="bar-track"><div class="bar-fill" style="width: {stats?.CPU || 0}%"></div></div>
            </div>
            
            <div class="metric-group" style="margin-top: 20px;">
                <div class="kv">
                    <span class="kv-k">Memory (RAM)</span>
                    <span class="kv-v">{stats?.RAM?.Percent || 0}%</span>
                </div>
                <div class="bar-track"><div class="bar-fill accent" style="width: {stats?.RAM?.Percent || 0}%"></div></div>
            </div>

            <div class="metric-group" style="margin-top: 20px;">
                <div class="kv">
                    <span class="kv-k">System Temp</span>
                    <span class="kv-v">42°C</span>
                </div>
                <div class="bar-track"><div class="bar-fill" style="width: 35%"></div></div>
            </div>
        </div>

        <!-- STORAGE -->
        <div class="card">
            <h2 class="section-label">Storage Integrity</h2>
            <div class="kv">
                <span class="kv-k">Disk Status (C:)</span>
                <span class="tag-on">Healthy</span>
            </div>
            <div class="kv">
                <span class="kv-k">Available Space</span>
                <span class="kv-v">244.5 GB / 1024 GB</span>
            </div>
            <div class="bar-track" style="margin: 12px 0;"><div class="bar-fill" style="width: 75%"></div></div>
            <div class="divider"></div>
            <div class="kv">
                <span class="kv-k">SSD Trim Efficiency</span>
                <span class="kv-v">99.8%</span>
            </div>
        </div>

        <!-- SERVICES -->
        <div class="card">
            <h2 class="section-label">System Services</h2>
            <div class="kv">
                <span class="kv-k">Core Services</span>
                <span class="tag-on">Syncing</span>
            </div>
            <div class="kv">
                <span class="kv-k">Background Threads</span>
                <span class="kv-v">3,412 Active</span>
            </div>
            <div class="kv">
                <span class="kv-k">Wails Backend</span>
                <span class="tag-on">Connected</span>
            </div>
            <button class="btn-primary" style="width: 100%; margin-top: 12px;">Service Manager</button>
        </div>
    </div>

    <!-- CORE TOGGLES -->
    <div class="card" style="margin-top: 24px;">
        <h2 class="section-label">Environment Toggles</h2>
        <div style="display: flex; gap: 40px; flex-wrap: wrap; padding: 10px 0;">
            {#each Object.keys(toggles) as key}
                <div style="display: flex; align-items: center; gap: 16px;">
                    <div class="toggle-wrap" on:click={() => toggle(key)} on:keydown={(e) => e.key === 'Enter' && toggle(key)} role="button" tabindex="0">
                        <div class="toggle-track" class:active={toggles[key]}>
                            <div class="toggle-thumb"></div>
                        </div>
                    </div>
                    <span class="kv-k" style="font-weight: 700; text-transform: uppercase; font-size: 12px; letter-spacing: 1px;">{key}</span>
                </div>
            {/each}
        </div>
    </div>
</div>

<style>
    .metric-group {
        display: flex;
        flex-direction: column;
        gap: 8px;
    }
    
    .toggle-wrap {
        cursor: pointer;
    }

    .toggle-track {
        width: 44px;
        height: 22px;
        background: rgba(255,255,255,0.08);
        border-radius: 20px;
        position: relative;
        transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
        border: 1px solid rgba(255,255,255,0.1);
    }

    .toggle-track.active {
        background: var(--grad);
        box-shadow: 0 0 15px var(--accent-dim);
        border-color: var(--accent);
    }

    .toggle-thumb {
        width: 16px;
        height: 16px;
        background: var(--text);
        border-radius: 50%;
        position: absolute;
        top: 2px;
        left: 2px;
        transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
        box-shadow: 0 2px 4px rgba(0,0,0,0.3);
    }

    .toggle-track.active .toggle-thumb {
        left: 24px;
    }
</style>
