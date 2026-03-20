<div class="page">
    <div class="page-header">
        <div>
            <h1 class="page-title">Application Settings</h1>
            <p class="page-desc">Personalize your system environment and tool behavior.</p>
        </div>
    </div>

    <div class="grid" style="display: grid; grid-template-columns: repeat(auto-fit, minmax(380px, 1fr)); gap: 24px;">
        <!-- GENERAL -->
        <div class="card">
            <h2 class="section-label">General Preferences</h2>
            <div class="kv">
                <span class="kv-k">Auto-Start with Windows</span>
                <div class="tag-on">Enabled</div>
            </div>
            <div class="kv">
                <span class="kv-k">Launch Minimized in Tray</span>
                <div class="tag-on">Enabled</div>
            </div>
            <div class="kv">
                <span class="kv-k">Update Check Frequency</span>
                <span class="kv-v">Daily</span>
            </div>
            <button class="btn-ghost" style="width: 100%; margin-top: 12px;">Apply Changes</button>
        </div>

        <!-- THEME -->
        <div class="card">
            <h2 class="section-label">Visual Environment</h2>
            <div class="kv">
                <span class="kv-k">Active Global Theme</span>
                <span class="kv-v">Deep Space (Purple)</span>
            </div>
            <div class="kv">
                <span class="kv-k">Glassmorphism Intensity</span>
                <div style="flex: 1; max-width: 150px; margin-left: 10px;">
                    <div class="bar-track"><div class="bar-fill" style="width: 85%"></div></div>
                </div>
            </div>
            <div class="kv">
                <span class="kv-k">Neon Glow Effects</span>
                <div class="tag-on">High Frequency</div>
            </div>
            <button class="btn-primary" style="width: 100%; margin-top: 12px;">Customize Palette</button>
        </div>

        <!-- NETWORK -->
        <div class="card">
            <h2 class="section-label">Networking & Privacy</h2>
            <div class="kv">
                <span class="kv-k">Remote Access (SSH)</span>
                <div class="tag-off">Restricted</div>
            </div>
            <div class="kv">
                <span class="kv-k">Automatic Threat Scans</span>
                <div class="tag-on">Enabled</div>
            </div>
            <div class="kv">
                <span class="kv-k">Telemetry Reporting</span>
                <div class="tag-neutral">Standard</div>
            </div>
        </div>

        <!-- ABOUT -->
        <div class="card" style="display: flex; flex-direction: column; justify-content: space-between;">
            <div>
                <h2 class="section-label">About TGS World</h2>
                <div class="kv">
                    <span class="kv-k">Build Version</span>
                    <span class="kv-v">v14.1.2024</span>
                </div>
                <div class="kv">
                    <span class="kv-k">Engine</span>
                    <span class="kv-v">Wails / Svelte</span>
                </div>
            </div>
            <div style="margin-top: 20px;">
                <p style="font-size: 11px; color: var(--text-lo); line-height: 1.5;">Designed by <b>Yadav Guru Prasad</b>. <br>All system operations are monitored for integrity.</p>
            </div>
        </div>
    </div>
</div>
