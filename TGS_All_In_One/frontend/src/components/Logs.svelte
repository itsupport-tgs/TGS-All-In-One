<script>
    import { logStore, clearLogs, exportLogs } from "../stores/log.js";
    let logs = [];
    logStore.subscribe(v => logs = v);

    let filter = "";

    $: filteredLogs = logs.filter(l => 
        l.msg.toLowerCase().includes(filter.toLowerCase()) || 
        l.time.toLowerCase().includes(filter.toLowerCase())
    );
</script>

<div class="page">
    <div class="page-header">
        <div>
            <h1 class="page-title">System Logs</h1>
            <p class="page-desc">Chronological record of system operations and security events.</p>
        </div>
        <div style="display: flex; gap: 8px;">
            <button class="btn-ghost" on:click={clearLogs}>Clear All</button>
            <button class="btn-primary" on:click={() => exportLogs(logs)}>Export Raw</button>
        </div>
    </div>

    <div class="card" style="padding: 0; display: flex; flex-direction: column; height: calc(100vh - 250px);">
        <div class="log-toolbar" style="padding: 16px; border-bottom: 1px solid var(--border); display: flex; gap: 16px; align-items: center;">
            <div class="header-search" style="flex: 1; max-width: 400px; padding: 6px 12px; height: auto;">
                <svg class="hs-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" style="width: 14px; height: 14px;"><circle cx="11" cy="11" r="8"/><path d="m21 21-4.3-4.3"/></svg>
                <input 
                    type="text" 
                    placeholder="Search logs..." 
                    bind:value={filter}
                    style="background: transparent; border: none; outline: none; margin-left:8px; color: var(--text); font-size: 13px;"
                />
            </div>
            <div class="tag-accent" style="font-size: 10px; opacity: 0.6;">Total Entries: {logs.length}</div>
        </div>

        <div class="log-viewport" style="flex: 1; overflow-y: auto; padding: 12px; font-family: 'SF Pro Mono', 'Cascadia Code', monospace;">
            {#if filteredLogs.length === 0}
                <div style="height: 100%; display: flex; flex-direction: column; align-items: center; justify-content: center; opacity: 0.4;">
                    <span style="font-size: 40px; margin-bottom: 10px;">📋</span>
                    <p>No log records matching your search query.</p>
                </div>
            {:else}
                {#each filteredLogs as entry}
                    <div class="log-entry" style="display: flex; gap: 16px; padding: 8px 12px; border-radius: 6px; transition: background 0.2s;">
                        <span class="log-time" style="color: var(--text-lo); width: 80px; font-size: 12px;">[{entry.time}]</span>
                        <div class="log-dot" style="width: 6px; height: 6px; border-radius: 50%; background: {entry.ok ? 'var(--success)' : 'var(--danger)'}; margin-top: 6px; box-shadow: 0 0 5px {entry.ok ? 'var(--success)' : 'var(--danger)'}80;"></div>
                        <span class="log-msg" style="flex: 1; font-size: 13px; color: {entry.ok ? 'var(--text-dim)' : 'var(--danger)'};">{entry.msg}</span>
                        <span style="font-size: 11px; opacity: 0.4; text-transform: uppercase;">{entry.ok ? 'INFO' : 'ALERT'}</span>
                    </div>
                {/each}
            {/if}
        </div>
    </div>
</div>

<style>
    .log-viewport::-webkit-scrollbar {
        width: 8px;
    }
    .log-viewport::-webkit-scrollbar-thumb {
        background: rgba(255,255,255,0.05);
        border-radius: 4px;
    }
    .log-entry:hover {
        background: rgba(255,255,255,0.03);
    }
</style>
