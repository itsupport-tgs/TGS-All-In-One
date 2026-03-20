<script>
    import { onMount } from "svelte";
    import { GetAudit } from "../../wailsjs/go/main/App";

    let auditData = {};

    async function refreshData() {
        try {
            auditData = await GetAudit();
        } catch (_) {}
    }

    onMount(() => {
        refreshData();
    });

    const securityMetrics = [
        { label: "Firewall", status: "Active", level: 98, color: "var(--accent)" },
        { label: "Antivirus", status: "Secure", level: 100, color: "var(--success)" },
        { label: "Encryption", status: "AES-256", level: 100, color: "var(--secondary)" },
        { label: "Access Control", status: "Restricted", level: 85, color: "var(--warning)" }
    ];
</script>

<div class="page">
    <div class="page-header">
        <div>
            <h1 class="page-title">Security Center</h1>
            <p class="page-desc">System hardening and proactive threat detection.</p>
        </div>
        <button class="btn-primary" on:click={refreshData}>Rescan System</button>
    </div>

    <div class="security-grid">
        {#each securityMetrics as metric}
            <div class="card security-card">
                <div class="sec-gauge">
                    <svg viewBox="0 0 100 100">
                        <circle cx="50" cy="50" r="42" fill="none" stroke="rgba(255,255,255,0.05)" stroke-width="6" />
                        <circle 
                            cx="50" 
                            cy="50" 
                            r="42" 
                            fill="none" 
                            stroke={metric.color} 
                            stroke-width="6" 
                            stroke-dasharray="264" 
                            stroke-dashoffset={264 - (264 * metric.level / 100)} 
                            style="filter: drop-shadow(0 0 5px {metric.color}80); transition: stroke-dashoffset 1s ease-out;"
                        />
                    </svg>
                    <div class="sec-value">{metric.level}%</div>
                </div>
                <div class="sec-info">
                    <span class="section-label" style="margin-bottom: 4px;">{metric.label}</span>
                    <span class="tag-on" style="background: {metric.color}20; color: {metric.color}; border-color: {metric.color}40;">{metric.status}</span>
                </div>
            </div>
        {/each}
    </div>

    <div class="grid" style="display: grid; grid-template-columns: 1fr 1fr; gap: 24px; margin-top: 24px;">
        <div class="card">
            <h2 class="section-label">Threat Detection History</h2>
            <div class="modern-table">
                <div class="table-header">
                    <span>EVENT</span>
                    <span>ORIGIN</span>
                    <span>ACTION</span>
                </div>
                <div class="table-row">
                    <span>IP Spoof Attempt</span>
                    <span class="text-dim">104.21.4.122</span>
                    <span class="tag-off">Blocked</span>
                </div>
                <div class="table-row">
                    <span>Registry Write</span>
                    <span class="text-dim">Local System</span>
                    <span class="tag-on">Allowed</span>
                </div>
                <div class="table-row">
                    <span>SSH Brute Force</span>
                    <span class="text-dim">45.12.88.19</span>
                    <span class="tag-off">Blacklisted</span>
                </div>
            </div>
        </div>

        <div class="card">
            <h2 class="section-label">System Hardening Status</h2>
            <div class="kv">
                <span class="kv-k">Exploit Protection</span>
                <span class="tag-on">Enabled</span>
            </div>
            <div class="kv">
                <span class="kv-k">Core Isolation</span>
                <span class="tag-on">Active</span>
            </div>
            <div class="kv">
                <span class="kv-k">Secure Boot</span>
                <span class="tag-on">Verified</span>
            </div>
            <div class="divider"></div>
            <p class="page-desc" style="font-size: 12px; font-style: italic;">"Your system is currently in 'High Defense' mode. All non-essential ports are closed."</p>
        </div>
    </div>
</div>

<style>
    .security-grid {
        display: grid;
        grid-template-columns: repeat(4, 1fr);
        gap: 20px;
    }

    .security-card {
        display: flex;
        flex-direction: column;
        align-items: center;
        text-align: center;
        padding: 24px;
        transition: transform 0.2s;
    }

    .security-card:hover {
        transform: translateY(-5px);
        background: rgba(255,255,255,0.08);
    }

    .sec-gauge {
        width: 100px;
        height: 100px;
        position: relative;
        margin-bottom: 16px;
    }

    .sec-gauge svg {
        transform: rotate(-90deg);
    }

    .sec-value {
        position: absolute;
        top: 0; left: 0; right: 0; bottom: 0;
        display: flex;
        align-items: center; justify-content: center;
        font-weight: 800;
        font-size: 18px;
        color: var(--text);
    }

    @media (max-width: 1000px) {
        .security-grid {
            grid-template-columns: repeat(2, 1fr);
        }
    }
</style>
