<script>
    import { RunCleanup, RunAdvancedClean } from "../../wailsjs/go/main/App";

    const targets = [
        {
            key: "cleanTemp",
            label: "Temporary Caches",
            meta: "Prefetch, Shader Cache, WER",
            code: "Temp",
            adv: false,
        },
        {
            key: "cleanBin",
            label: "Recycle Bin",
            meta: "System Bin & DNS Cache",
            code: "Bin",
            adv: false,
        },
        {
            key: "cleanUpdates",
            label: "Windows Update",
            meta: "Download Cache & Stale Files",
            code: "Updates",
            adv: false,
        },
        {
            key: "cleanSxS",
            label: "WinSxS Store",
            meta: "Component Store Optimization",
            code: "SxS",
            adv: false,
        },
        {
            key: "cleanVSS",
            label: "Shadow Copies",
            meta: "VSS Storage Allocation",
            code: "VSS",
            adv: false,
        },
        {
            key: "removeBloat",
            label: "System Bloat",
            meta: "Remove native bloatware",
            code: "Bloat",
            adv: false,
        },
        {
            key: "cleanJunk",
            label: "Junk Files",
            meta: "Crash dumps, thumbnails, WER logs",
            code: "Junk",
            adv: true,
        },
        {
            key: "cleanBrowser",
            label: "Browser Cache",
            meta: "Chrome, Edge, Firefox cache",
            code: "Browser",
            adv: true,
        },
        {
            key: "cleanWinLogs",
            label: "Windows Logs",
            meta: "CBS, DISM, IIS, WU logs",
            code: "WinLogs",
            adv: true,
        },
    ];

    let selected = {
        cleanTemp: true,
        cleanBin: true,
        cleanUpdates: false,
        cleanSxS: false,
        cleanVSS: false,
        removeBloat: false,
        cleanJunk: false,
        cleanBrowser: false,
        cleanWinLogs: false,
    };

    let status = "";
    let loading = false;

    async function runCleanup() {
        loading = true;
        status = "Running cleanup…";
        try {
            const results = [];
            for (const t of targets) {
                if (selected[t.key]) {
                    const fn = t.adv ? RunAdvancedClean : RunCleanup;
                    results.push(await fn(t.code));
                }
            }
            status =
                results.filter(Boolean).join("\n") || "No targets selected.";
        } catch (e) {
            status = "Error: " + e;
        } finally {
            loading = false;
        }
    }

    $: selectCount = targets.filter((t) => selected[t.key]).length;
</script>

<div class="page">
    <header class="page-header">
        <div>
            <h1 class="page-title">Cleaner</h1>
            <p class="page-desc">
                Remove temporary files and free up system storage
            </p>
        </div>
        <button
            class="btn btn-danger"
            on:click={runCleanup}
            disabled={loading || selectCount === 0}
        >
            {loading ? "Running…" : "Run Cleanup"}
        </button>
    </header>

    <div class="cleaner-layout">
        <div class="targets-col">
            <p class="section-label">Select Targets ({selectCount})</p>
            <div class="target-list card">
                {#each targets as t}
                    <label class="target-row" class:active={selected[t.key]}>
                        <input type="checkbox" bind:checked={selected[t.key]} />
                        <div class="t-info">
                            <span class="t-name">{t.label}</span>
                            <span class="t-meta">{t.meta}</span>
                        </div>
                        {#if t.adv}<span class="tag-neutral adv-tag"
                                >Advanced</span
                            >{/if}
                    </label>
                {/each}
            </div>
        </div>

        <div class="log-col">
            <p class="section-label">Output Log</p>
            <div class="log-card card">
                {#if loading}
                    <div class="log-loading">
                        <div class="spinner"></div>
                        <span>Processing…</span>
                    </div>
                {:else if status}
                    <pre class="log-pre">{status}</pre>
                {:else}
                    <span class="log-empty"
                        >Cleanup output will appear here.</span
                    >
                {/if}
            </div>
        </div>
    </div>
</div>

<style>
    .cleaner-layout {
        display: grid;
        grid-template-columns: 1fr 1fr;
        gap: 16px;
        flex: 1;
        overflow: hidden;
    }
    .targets-col {
        display: flex;
        flex-direction: column;
        overflow: hidden;
    }
    .log-col {
        display: flex;
        flex-direction: column;
        overflow: hidden;
    }

    .target-list {
        padding: 8px;
        display: flex;
        flex-direction: column;
        gap: 4px;
        overflow-y: auto;
        flex: 1;
    }
    .target-row {
        display: flex;
        align-items: center;
        gap: 12px;
        padding: 10px 12px;
        border-radius: var(--radius);
        cursor: pointer;
        transition: background 0.12s;
    }
    .target-row:hover {
        background: var(--bg-hover);
    }
    .target-row.active {
        background: var(--accent-dim);
    }
    .target-row input {
        accent-color: var(--accent);
        width: 15px;
        height: 15px;
        flex-shrink: 0;
        cursor: pointer;
    }
    .t-info {
        display: flex;
        flex-direction: column;
        gap: 2px;
        flex: 1;
    }
    .t-name {
        font-size: 0.84rem;
        font-weight: 600;
        color: var(--text);
    }
    .t-meta {
        font-size: 0.7rem;
        color: var(--text-dim);
    }
    .adv-tag {
        font-size: 0.62rem;
        flex-shrink: 0;
    }

    .log-card {
        flex: 1;
        display: flex;
        flex-direction: column;
        overflow: hidden;
        padding: 16px;
    }
    .log-pre {
        margin: 0;
        white-space: pre-wrap;
        font-family: "Consolas", monospace;
        font-size: 0.8rem;
        color: var(--success);
        line-height: 1.6;
        overflow-y: auto;
    }
    .log-empty {
        font-size: 0.82rem;
        color: var(--text-lo);
    }
    .log-loading {
        display: flex;
        align-items: center;
        gap: 10px;
        color: var(--text-dim);
        font-size: 0.82rem;
    }
    .spinner {
        width: 18px;
        height: 18px;
        border: 2px solid var(--border-md);
        border-top-color: var(--accent);
        border-radius: 50%;
        animation: spin 0.8s linear infinite;
    }
    @keyframes spin {
        to {
            transform: rotate(360deg);
        }
    }
</style>
