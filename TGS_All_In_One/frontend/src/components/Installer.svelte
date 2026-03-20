<script>
    import { onMount } from "svelte";
    import {
        InstallSoftware,
        GetInstalledSoftwareStatus,
        UninstallSoftware,
    } from "../../wailsjs/go/main/App";
    import { pushLog } from "../stores/log.js";

    let activeTab = "basic"; // "basic" | "manual" | "extra"
    let status = "";
    let installing = false;
    let loadingStatus = true;

    // ── 1) BASIC SOFTWARE ──
    let basicApps = [
        {
            id: "chrome",
            name: "Google Chrome",
            icon: "🌐",
            selected: true,
            default: true,
        },
        {
            id: "vlc",
            name: "VLC Media Player",
            icon: "▶️",
            selected: true,
            default: true,
        },
        {
            id: "lightshot",
            name: "Lightshot",
            icon: "📸",
            selected: true,
            default: true,
        },
        {
            id: "office2019",
            name: "MS Office 2019",
            icon: "🏢",
            selected: true,
            default: true,
        },
        {
            id: "activation",
            name: "Win/Office Activation",
            icon: "🔑",
            selected: true,
            default: true,
        },
        { id: "zoom", name: "Zoom", icon: "📹", selected: true, default: true },
        {
            id: "7zip",
            name: "7-Zip",
            icon: "📦",
            selected: true,
            default: true,
        },
        {
            id: "npp",
            name: "Notepad++",
            icon: "📝",
            selected: true,
            default: true,
        },
        {
            id: "vscode",
            name: "VS Code",
            icon: "💻",
            selected: true,
            default: true,
        },
        {
            id: "winrar",
            name: "WinRAR",
            icon: "📚",
            selected: true,
            default: true,
        },
        { id: "git", name: "Git", icon: "🌿", selected: true, default: true },
    ];

    // ── 2) MANUALLY SOFTWARE ──
    let manualApps = [
        {
            id: "vs2022",
            name: "Microsoft Visual Studio 2022",
            type: "Exe",
            selected: false,
            default: false,
        },
        {
            id: "iis10",
            name: "IIS10 Express",
            type: "Choco",
            selected: false,
            default: false,
        },
        {
            id: "postman",
            name: "Postman",
            type: "Choco",
            selected: false,
            default: false,
        },
        {
            id: "mysql",
            name: "MySQL",
            type: "Choco",
            selected: false,
            default: false,
        },
        {
            id: "mongodb",
            name: "MongoDB",
            type: "Msi",
            selected: false,
            default: false,
        },
        {
            id: "nodejs",
            name: "NodeJS",
            type: "Choco",
            selected: false,
            default: false,
        },
        {
            id: "nvm",
            name: "NVM",
            type: "Choco",
            selected: false,
            default: false,
        },
        {
            id: "elasticsearch",
            name: "Elasticsearch",
            type: "Choco",
            selected: false,
            default: false,
        },
        {
            id: "erlang",
            name: "Erlang OTP 25.1.2",
            type: "Choco",
            selected: false,
            default: false,
        },
        {
            id: "rabbitmq",
            name: "RabbitMQ Server",
            type: "Choco",
            selected: false,
            default: false,
        },
        {
            id: "sql2019",
            name: "SQL Server 2019",
            type: "Exe",
            selected: false,
            default: false,
        },
        {
            id: "sql2022",
            name: "SQL Server 2022",
            type: "Exe",
            selected: false,
            default: false,
        },
        {
            id: "ssms",
            name: "SSMS 20.0",
            type: "Exe",
            selected: false,
            default: false,
        },
        {
            id: "python2",
            name: "Python 2.7.14(64 bit)",
            type: "Choco",
            selected: false,
            default: false,
        },
        {
            id: "sqlyog",
            name: "SQL Yog",
            type: "Choco",
            selected: false,
            default: false,
        },
        {
            id: "gzip",
            name: "Gzip",
            type: "Choco",
            selected: false,
            default: false,
        },
        {
            id: "redis",
            name: "Redis",
            type: "Choco",
            selected: false,
            default: false,
        },
    ];

    // Initialize installed status
    async function refreshStatus() {
        loadingStatus = true;
        try {
            const installedMap = await GetInstalledSoftwareStatus();
            basicApps = basicApps.map((a) => ({
                ...a,
                isInstalled: installedMap[a.id] === true,
            }));
            manualApps = manualApps.map((a) => ({
                ...a,
                isInstalled: installedMap[a.id] === true,
            }));
        } catch (e) {
            console.error("Failed to check installed software:", e);
        } finally {
            loadingStatus = false;
        }
    }

    onMount(() => {
        refreshStatus();
    });

    // Array modifiers
    function setAll(list, state) {
        list.forEach((app) => (app.selected = state));
        return [...list];
    }
    function setDefault(list) {
        list.forEach((app) => (app.selected = app.default));
        return [...list];
    }

    // Install processors
    async function installSingle(app, listStr) {
        if (installing) return;
        installing = true;
        app.status = "Installing…";
        if (listStr === "basic") basicApps = [...basicApps];
        else manualApps = [...manualApps];

        try {
            await InstallSoftware(app.id);
            app.status = "Done ✓";
            app.isInstalled = true;
            pushLog(`Installed: ${app.name}`, true);
        } catch (e) {
            app.status = "Failed ✗";
            pushLog(`Failed: ${app.name} — ${e}`, false);
        }

        if (listStr === "basic") basicApps = [...basicApps];
        else manualApps = [...manualApps];
        installing = false;
    }

    async function uninstallSingle(app, listStr) {
        if (installing) return;
        installing = true;
        app.status = "Removing…";
        if (listStr === "basic") basicApps = [...basicApps];
        else manualApps = [...manualApps];

        try {
            await UninstallSoftware(app.id);
            app.status = "";
            app.isInstalled = false;
            app.selected = false;
            pushLog(`Uninstalled: ${app.name}`, true);
        } catch (e) {
            app.status = "Remove Failed ✗";
            pushLog(`Remove Failed: ${app.name} — ${e}`, false);
        }

        if (listStr === "basic") basicApps = [...basicApps];
        else manualApps = [...manualApps];
        installing = false;
    }

    async function processInstall(listStr, listObj) {
        let selectedApps = listObj.filter((a) => a.selected && !a.isInstalled);
        if (selectedApps.length === 0) return;

        installing = true;
        status = "Installing…";

        for (let app of selectedApps) {
            app.status = "Installing…";
            if (listStr === "basic") basicApps = [...basicApps];
            else manualApps = [...manualApps];

            try {
                await InstallSoftware(app.id);
                app.status = "Done ✓";
                app.isInstalled = true;
                pushLog(`Installed: ${app.name}`, true);
            } catch (e) {
                app.status = "Failed ✗";
                pushLog(`Failed: ${app.name} — ${e}`, false);
            }

            if (listStr === "basic") basicApps = [...basicApps];
            else manualApps = [...manualApps];
        }

        installing = false;
        status = "Installation Complete.";
    }

    $: basicSelectedCount = basicApps.filter(
        (s) => s.selected && !s.isInstalled,
    ).length;
    $: manualSelectedCount = manualApps.filter(
        (s) => s.selected && !s.isInstalled,
    ).length;
</script>

<div class="page">
    <div class="pg-header">
        <div>
            <h2 class="pg-title">📦 Software Installer</h2>
            <p class="pg-desc">
                Install software silently — Basic, Manually, or Extra packages.
            </p>
        </div>
        {#if status}<div class="pg-status">{status}</div>{/if}
    </div>

    <!-- Tab bar -->
    <div class="tab-bar">
        <button
            class="tab-btn"
            class:active={activeTab === "basic"}
            on:click={() => (activeTab = "basic")}
        >
            ✅ Basic
        </button>
        <button
            class="tab-btn"
            class:active={activeTab === "manual"}
            on:click={() => (activeTab = "manual")}
        >
            🛠️ Manually
        </button>
        <button
            class="tab-btn"
            class:active={activeTab === "extra"}
            on:click={() => (activeTab = "extra")}
        >
            ➕ Extra
        </button>
    </div>

    <!-- ═══ BASIC TAB ═══════════════════════════════════════ -->
    <div class="credit-watermark">Developed by Yadav Guru Prasad</div>
    
    {#if activeTab === "basic"}
        <div class="action-bar">
            <button
                class="list-btn"
                on:click={() => (basicApps = setAll(basicApps, true))}
                >Select All</button
            >
            <button
                class="list-btn"
                on:click={() => (basicApps = setAll(basicApps, false))}
                >Select None</button
            >
            <button
                class="list-btn"
                on:click={() => (basicApps = setDefault(basicApps))}
                >Default Select</button
            >
        </div>

        {#if loadingStatus}
            <div class="loading-overlay">
                <div class="spinner"></div>
                <span>Scanning system for installed software...</span>
            </div>
        {:else}
            <div class="sw-list">
                {#each basicApps as app}
                    <div class="sw-row" class:selected={app.selected}>
                        <div class="sw-left">
                            <div class="chk-container">
                                <label class="custom-checkbox">
                                    <input
                                        type="checkbox"
                                        bind:checked={app.selected}
                                    />
                                    <span class="checkmark"></span>
                                </label>
                            </div>

                            <div class="sw-status-icon">
                                {#if app.isInstalled}
                                    <span class="si-installed">✅</span>
                                {:else}
                                    <span class="si-pending">⏳</span>
                                {/if}
                            </div>
                            <span class="sw-name">{app.name}</span>
                            {#if app.status && !app.status.includes("Installing")}
                                <span
                                    class="sw-mini-st"
                                    class:failed={app.status.includes("Failed")}
                                    >{app.status}</span
                                >
                            {/if}
                        </div>
                        <div class="sw-right">
                            {#if app.isInstalled}
                                <button class="sw-btn done" disabled
                                    >Already Installed</button
                                >
                                <button
                                    class="sw-btn remove"
                                    on:click={() =>
                                        uninstallSingle(app, "basic")}
                                    disabled={installing}>REMOVE</button
                                >
                            {:else}
                                <button
                                    class="sw-btn install"
                                    class:installing-anim={app.status ===
                                        "Installing…"}
                                    on:click={() => installSingle(app, "basic")}
                                    disabled={installing}
                                >
                                    {app.status === "Installing…"
                                        ? "Installing..."
                                        : "Software install"}
                                </button>
                            {/if}
                        </div>
                    </div>
                {/each}
            </div>

            <button
                class="install-btn"
                on:click={() => processInstall("basic", basicApps)}
                disabled={installing || basicSelectedCount === 0}
            >
                {installing
                    ? "Installing…"
                    : `⚡ Install ${basicSelectedCount} Selected`}
            </button>
        {/if}
    {/if}

    <!-- ═══ MANUAL TAB  ═══════════════════════════════════════ -->
    {#if activeTab === "manual"}
        <div class="action-bar">
            <button
                class="list-btn"
                on:click={() => (manualApps = setAll(manualApps, true))}
                >Select All</button
            >
            <button
                class="list-btn"
                on:click={() => (manualApps = setAll(manualApps, false))}
                >Select None</button
            >
            <button
                class="list-btn"
                on:click={() => (manualApps = setDefault(manualApps))}
                >Default Select</button
            >
        </div>

        {#if loadingStatus}
            <div class="loading-overlay">
                <div class="spinner"></div>
                <span>Scanning system for installed software...</span>
            </div>
        {:else}
            <div class="sw-list">
                {#each manualApps as app}
                    <div class="sw-row" class:selected={app.selected}>
                        <div class="sw-left">
                            <div class="chk-container">
                                <label class="custom-checkbox">
                                    <input
                                        type="checkbox"
                                        bind:checked={app.selected}
                                    />
                                    <span class="checkmark"></span>
                                </label>
                            </div>

                            <div class="sw-status-icon">
                                {#if app.isInstalled}
                                    <span class="si-installed">✅</span>
                                {:else}
                                    <span class="si-pending">⏳</span>
                                {/if}
                            </div>
                            <span class="sw-name">{app.name}</span>
                            {#if app.status && !app.status.includes("Installing")}
                                <span
                                    class="sw-mini-st"
                                    class:failed={app.status.includes("Failed")}
                                    >{app.status}</span
                                >
                            {/if}
                        </div>
                        <div class="sw-right">
                            {#if app.isInstalled}
                                <button class="sw-btn done" disabled
                                    >Already Installed</button
                                >
                                <button
                                    class="sw-btn remove"
                                    on:click={() =>
                                        uninstallSingle(app, "manual")}
                                    disabled={installing}>REMOVE</button
                                >
                            {:else}
                                <button
                                    class="sw-btn install"
                                    class:installing-anim={app.status ===
                                        "Installing…"}
                                    on:click={() =>
                                        installSingle(app, "manual")}
                                    disabled={installing}
                                >
                                    {app.status === "Installing…"
                                        ? "Installing..."
                                        : "Software install"}
                                </button>
                            {/if}
                        </div>
                    </div>
                {/each}
            </div>

            <button
                class="install-btn"
                on:click={() => processInstall("manual", manualApps)}
                disabled={installing || manualSelectedCount === 0}
            >
                {installing
                    ? "Installing…"
                    : `⚡ Install ${manualSelectedCount} Selected`}
            </button>
        {/if}
    {/if}

    <!-- ═══ EXTRA TAB  ════════════════════════════════════════ -->
    {#if activeTab === "extra"}
        <div class="extra-placeholder">
            <div class="extra-icon">✨</div>
            <h2 style="color: var(--accent); letter-spacing: 2px;">
                COMING SOON!
            </h2>
            <p>TGS Custom Installer Packages</p>
            <p class="extra-sub">
                This section will be added in a future update.
            </p>
        </div>
    {/if}
</div>

<style>
    /* Header */
    .pg-header {
        display: flex;
        justify-content: space-between;
        align-items: flex-start;
        margin-bottom: 16px;
        flex-wrap: wrap;
        gap: 12px;
    }
    .pg-title {
        margin: 0 0 3px;
        font-size: 1.1rem;
        font-weight: 700;
        color: var(--text);
    }
    .pg-desc {
        margin: 0;
        font-size: 0.8rem;
        color: var(--text-dim);
    }
    .pg-status {
        font-size: 0.8rem;
        color: var(--accent-text);
        padding: 6px 12px;
        background: var(--accent-dim);
        border: 1px solid var(--accent);
        border-radius: var(--radius-sm);
    }

    /* Tabs */
    .tab-bar {
        display: flex;
        gap: 4px;
        margin-bottom: 18px;
        border-bottom: 1px solid var(--border);
    }
    .tab-btn {
        font-family: var(--font);
        font-size: 0.82rem;
        font-weight: 600;
        padding: 8px 18px;
        background: transparent;
        border: none;
        border-bottom: 2px solid transparent;
        color: var(--text-dim);
        cursor: pointer;
        margin-bottom: -1px;
        transition:
            color 0.15s,
            border-color 0.15s;
    }
    .tab-btn:hover {
        color: var(--text);
    }
    .tab-btn.active {
        color: var(--accent-text);
        border-bottom-color: var(--accent);
    }

    /* NEW SW LIST STYLES */
    .credit-watermark {
        position: absolute;
        bottom: 10px;
        right: 20px;
        font-size: 4.5rem;
        font-weight: 900;
        color: rgba(255, 255, 255, 0.03);
        z-index: 0;
        pointer-events: none;
        white-space: nowrap;
        text-transform: uppercase;
        letter-spacing: -2px;
    }
    
    .loading-overlay {
        display: flex;
        flex-direction: column;
        align-items: center;
        justify-content: center;
        gap: 16px;
        padding: 60px 20px;
        background: var(--bg-card);
        border: 1px solid var(--border);
        border-radius: var(--radius);
        margin-bottom: 20px;
        color: var(--text-dim);
        font-weight: 600;
    }
    .spinner {
        width: 32px;
        height: 32px;
        border: 4px solid rgba(106, 90, 249, 0.2);
        border-top-color: var(--accent);
        border-radius: 50%;
        animation: spin 1s linear infinite;
    }
    @keyframes spin {
        to {
            transform: rotate(360deg);
        }
    }

    .sw-list {
        display: flex;
        flex-direction: column;
        gap: 8px;
        margin-bottom: 20px;
    }
    .sw-row {
        display: flex;
        align-items: center;
        justify-content: space-between;
        background: #100f1c; /* Darker row card to match ref */
        border: 1px solid rgba(106, 90, 249, 0.2);
        border-radius: 8px;
        padding: 10px 16px;
        transition:
            border-color 0.2s,
            background 0.2s;
        flex-wrap: wrap;
        gap: 12px;
    }
    .sw-row.selected {
        border-color: #00e5ff;
        background: #141326;
        box-shadow: 0 0 8px rgba(0, 229, 255, 0.15);
    }
    .sw-left {
        display: flex;
        align-items: center;
        flex: 1;
        min-width: 250px;
    }
    
    .chk-container {
        display: flex;
        align-items: center;
        justify-content: center;
        width: 64px; /* Fixed width to force perfectly straight alignment */
    }

    /* CUSTOM CHECKBOX */
    .custom-checkbox {
        position: relative;
        display: inline-block;
        width: 18px;
        height: 18px;
        cursor: pointer;
        padding: 0;
        margin: 0;
    }
    .custom-checkbox input {
        position: absolute;
        opacity: 0;
        cursor: pointer;
        height: 0;
        width: 0;
    }
    .checkmark {
        position: absolute;
        top: 0;
        left: 0;
        height: 18px;
        width: 18px;
        background-color: white;
        border-radius: 3px;
        transition: 0.2s;
    }
    .custom-checkbox input:checked ~ .checkmark {
        background-color: #2ecc71;
    }
    .checkmark:after {
        content: "";
        position: absolute;
        display: none;
    }
    .custom-checkbox input:checked ~ .checkmark:after {
        display: block;
    }
    .custom-checkbox .checkmark:after {
        left: 6px;
        top: 2px;
        width: 5px;
        height: 10px;
        border: solid white;
        border-width: 0 2px 2px 0;
        transform: rotate(45deg);
    }

    .sw-status-icon {
        font-size: 1.15rem;
        display: flex;
        align-items: center;
        justify-content: center;
        width: 24px;
        height: 24px;
    }
    .si-installed {
        filter: drop-shadow(0 0 2px rgba(46, 204, 113, 0.5));
    }
    .si-pending {
        filter: brightness(0.9);
    }
    .sw-name {
        font-weight: 800;
        font-size: 0.95rem;
        color: #ffffff;
        min-width: 140px;
        letter-spacing: 0.2px;
        margin-left: 10px; /* Slight extra gap from the icon */
    }
    .sw-mini-st {
        font-size: 0.75rem;
        color: var(--accent-text);
        margin-left: 10px;
    }
    .sw-mini-st.failed {
        color: var(--danger);
    }

    .sw-right {
        display: flex;
        align-items: center;
        gap: 12px;
    }
    .sw-btn {
        font-family: var(--font);
        font-weight: 700;
        font-size: 0.8rem;
        border-radius: 6px;
        padding: 9px 18px;
        cursor: pointer;
        transition:
            transform 0.15s,
            opacity 0.15s;
        border: none;
        min-width: 150px;
        text-align: center;
    }
    .sw-btn:active:not(:disabled) {
        transform: scale(0.97);
    }
    .sw-btn:disabled {
        cursor: not-allowed;
    }
    .sw-btn.install {
        background: linear-gradient(90deg, #9b51e0, #a95aff);
        color: white;
        box-shadow: 0 4px 12px rgba(155, 81, 224, 0.3);
    }
    .sw-btn.install:hover:not(:disabled) {
        opacity: 0.9;
        box-shadow: 0 6px 16px rgba(155, 81, 224, 0.5);
    }
    .sw-btn.done {
        background: #5a538e; /* Muted flat purple */
        color: #b0a7dd; /* Lighter purple text */
        opacity: 1 !important;
    }
    .sw-btn.remove {
        background: #1e1b2e; /* Dark purple/black back */
        border: 1px solid #363057;
        color: #ffa500; /* Yellow/Orange text */
        min-width: 110px;
    }
    .sw-btn.remove:hover:not(:disabled) {
        background: #2a2542;
        border-color: #534b82;
    }

    /* FAKE PROGRESS BAR ANIMATION */
    @keyframes fakeFill {
        0% {
            width: 0%;
        }
        20% {
            width: 35%;
        }
        60% {
            width: 65%;
        }
        90% {
            width: 85%;
        }
        100% {
            width: 95%;
        }
    }
    .sw-btn.install {
        position: relative;
        overflow: hidden;
    }
    .sw-btn.installing-anim {
        cursor: wait !important;
        opacity: 0.9 !important;
        box-shadow: 0 0 10px rgba(106, 90, 249, 0.5);
    }
    .sw-btn.installing-anim::before {
        content: "";
        position: absolute;
        top: 0;
        left: 0;
        bottom: 0;
        background: rgba(255, 255, 255, 0.25);
        animation: fakeFill 15s ease-out forwards;
        z-index: 1;
        border-radius: 6px 0 0 6px;
    }

    /* ACTION BAR */
    .action-bar {
        display: flex;
        gap: 8px;
        margin-bottom: 14px;
    }
    .list-btn {
        background: #080b18; /* Dark navy */
        border: 1px solid rgba(255, 255, 255, 0.1);
        color: #e0e0e0;
        padding: 8px 16px;
        font-weight: 600;
        font-size: 0.75rem;
        border-radius: 4px;
        cursor: pointer;
        transition: all 0.2s;
    }
    .list-btn:hover {
        background: #111b3d;
        border-color: rgba(255, 255, 255, 0.25);
        color: white;
    }

    /* Install button */
    .install-btn {
        font-family: var(--font);
        font-size: 0.85rem;
        font-weight: 700;
        padding: 10px 24px;
        border-radius: var(--radius);
        background: var(--accent-dim);
        border: 1px solid var(--accent);
        color: var(--accent-text);
        cursor: pointer;
        transition: opacity 0.15s;
    }
    .install-btn:hover:not(:disabled) {
        opacity: 0.85;
    }
    .install-btn:disabled {
        opacity: 0.35;
        cursor: not-allowed;
    }

    /* Extra placeholder */
    .extra-placeholder {
        display: flex;
        flex-direction: column;
        align-items: center;
        justify-content: center;
        text-align: center;
        padding: 60px 20px;
        color: var(--text-dim);
        gap: 10px;
    }
    .extra-icon {
        font-size: 3rem;
    }
    .extra-placeholder h3 {
        margin: 0;
        font-size: 1rem;
        color: var(--text);
    }
    .extra-placeholder p {
        margin: 0;
        font-size: 0.83rem;
    }
    .extra-sub {
        font-size: 0.73rem !important;
        color: var(--text-lo) !important;
    }

    .loading-msg {
        color: var(--text-dim);
        font-size: 0.85rem;
        padding: 20px 0;
    }
</style>
