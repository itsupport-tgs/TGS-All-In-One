<script>
    import { onMount } from "svelte";
    import {
        GetAudit,
        UploadAuditData,
        RunNativeAction,
    } from "../../wailsjs/go/main/App";
    import { pushLog } from "../stores/log.js";

    let activeTab = "hardware";
    let auditData = null;
    let loading = true;
    let uploading = false;
    let scheduleUploading = false;
    let busy = {};
    let msg = "";
    let msgOk = true;

    // ── Hardware form fields ────────────────────────────────────────────────
    let assignedUser = "";
    let pcName = "";
    let network = "";
    let mac = "";
    let cpu = "";
    let mboard = "";
    let ramTotal = "";
    let slotsUsed = "";
    let slot1 = "";
    let slot2 = "";
    let st1 = "";
    let st2 = "";
    let st3 = "";
    let st4 = "";
    let ttCode = "TT0"; // default "TT0" — user can also type
    let d1Brand = "";
    let d1Model = "";
    let d1Size = "";
    let d1Code = "TGS-D-";
    let d2Brand = "";
    let d2Model = "";
    let d2Size = "";
    let d2Code = "TGS-D-";
    let mouseBrand = "";
    let mouseModel = "";
    let kbBrand = "";
    let kbModel = "";
    let headBrand = "";
    let headModel = "";
    let webcam = "";

    // ── Security state ──────────────────────────────────────────────────────
    let usbStatus = "ALLOWED";
    let rdpStatus = "ALLOWED";
    let schedStatus = "INACTIVE";
    let browserStatus = "ALLOWED";
    let domainInput = "*@outlook.com";
    let domainList = [
        "*@triveni-tech.in",
        "*@triveniglobalsoft.com",
        "*@supervedic.com",
    ];
    let selectedDomain = "";

    // ── All dropdown options ─────────────────────────────────────────────────
    const ttSuggestions = Array.from(
        { length: 200 },
        (_, i) => `TT-${String(i + 1).padStart(3, "0")}`,
    );
    const dispBrands = [
        "Acer",
        "AOC",
        "BenQ",
        "Dell",
        "Lenovo",
        "LG",
        "Samsung",
        "Other",
    ];
    const dispSizes = [
        "18.5 inch",
        "19.5 inch",
        "20 inch",
        "21.5 inch",
        "22 inch",
        "24 inch",
        "27 inch",
    ];
    const mouseBrands = [
        "Logitech",
        "Dell",
        "HP",
        "Lenovo",
        "Fingers",
        "Other",
    ];
    const mouseByBrand = {
        Logitech: ["M90", "B100", "M171"],
        Dell: ["MS116", "B100"],
        HP: ["300"],
        Lenovo: ["SM8823"],
        Fingers: ["SH", "MOJUUO", "OOPH133"],
        Other: ["Standard"],
    };
    const kbBrands = ["Logitech", "Dell", "HP", "Lenovo", "Fingers", "Other"];
    const kbByBrand = {
        Logitech: ["K120", "K200", "MK200"],
        Dell: ["KB212", "KB216"],
        HP: ["PR1001U"],
        Lenovo: ["SK-8823"],
        Fingers: ["Standard"],
        Other: ["Standard"],
    };
    const headBrands = ["Logitech", "Lenovo", "JBL", "HP", "Sony", "Other"];
    const headModels = ["H110", "H111", "H390", "H340", "110", "Standard"];
    const webcamList = ["Logitech", "Lenovo", "HP", "Dell", "Inbuilt", "Other"];

    $: mouseSuggestions =
        mouseBrand && mouseByBrand[mouseBrand] ? mouseByBrand[mouseBrand] : [];
    $: kbSuggestions = kbBrand && kbByBrand[kbBrand] ? kbByBrand[kbBrand] : [];

    // ── Init ────────────────────────────────────────────────────────────────
    onMount(async () => {
        try {
            auditData = await GetAudit();
            pcName = auditData.System?.Name || "";
            mac = auditData.Network?.MAC || "";
            cpu = auditData.Hardware?.CPU || "";
            mboard = auditData.Hardware?.MB || "";
            const ip = auditData.Network?.IP || "";
            const ad = auditData.Network?.Adapter || "";
            network = ad ? `${ad} (${ip})` : ip;
            ramTotal = auditData.Hardware?.RAMTotal || "";
            slotsUsed = auditData.Hardware?.RAMSlots || "";
            const ram = auditData.Hardware?.RAMDetails || [];
            slot1 = ram[0] || "";
            slot2 = ram[1] || "";
            const stg = auditData.Hardware?.Storage || [];
            st1 = stg[0]?.Label || "";
            st2 = stg[1]?.Label || "";
            st3 = stg[2]?.Label || "";
            st4 = stg[3]?.Label || "";

            usbStatus = auditData.Security?.USBStatus || "ALLOWED";
            rdpStatus = auditData.Security?.RDPStatus || "ALLOWED";
            browserStatus = auditData.Security?.BrowserPolicy || "ALLOWED";
            schedStatus = auditData.Security?.ScheduleStatus || "INACTIVE";

            pushLog("✓ Audit scan complete", true);
        } catch (e) {
            pushLog("✗ " + e, false);
        } finally {
            loading = false;
        }
    });

    async function rescan() {
        loading = true;
        auditData = null;
        try {
            auditData = await GetAudit();
            pushLog("✓ Re-scan done", true);
        } catch (e) {
            pushLog("✗ " + e, false);
        } finally {
            loading = false;
        }
    }

    // ── Security actions ────────────────────────────────────────────────────
    async function secRun(key, label, stateKey, successVal, arg = "") {
        busy = { ...busy, [key]: true };
        try {
            await RunNativeAction(key, arg ? [arg] : []);
            if (stateKey === "usb") usbStatus = successVal;
            if (stateKey === "rdp") rdpStatus = successVal;
            if (stateKey === "brw") browserStatus = successVal;
            msg = `✓ ${label} applied`;
            msgOk = true;
            pushLog("✓ " + label, true);
        } catch (e) {
            msg = "✗ " + e;
            msgOk = false;
            pushLog("✗ " + e, false);
        }
        busy = { ...busy, [key]: false };
    }

    async function enableSchedule() {
        busy = { ...busy, sched: true };
        try {
            const r = await RunNativeAction("create-audit-schedule", []);
            schedStatus = "ACTIVE";
            msg = "✓ " + r;
            msgOk = true;
            pushLog("✓ Schedule enabled: " + r, true);
        } catch (e) {
            msg = "✗ " + e;
            msgOk = false;
            pushLog("✗ " + e, false);
        }
        busy = { ...busy, sched: false };
    }
    async function disableSchedule() {
        busy = { ...busy, sched: true };
        try {
            const r = await RunNativeAction("delete-audit-schedule", []);
            schedStatus = "INACTIVE";
            msg = "✓ " + r;
            msgOk = true;
            pushLog("✓ Schedule disabled", true);
        } catch (e) {
            msg = "✗ " + e;
            msgOk = false;
            pushLog("✗ " + e, false);
        }
        busy = { ...busy, sched: false };
    }

    function addDomain() {
        const d = domainInput.trim();
        if (d && !domainList.includes(d)) {
            domainList = [...domainList, d];
            domainInput = "";
        }
    }
    function removeSelectedDomain() {
        if (selectedDomain) {
            domainList = domainList.filter((d) => d !== selectedDomain);
            selectedDomain = "";
        } else if (domainList.length > 0) {
            domainList = domainList.slice(0, -1);
        }
    }

    // ── Upload ───────────────────────────────────────────────────────────────
    async function handleUpload() {
        if (!assignedUser.trim()) {
            msg = "⚠ Please enter Assigned To name.";
            msgOk = false;
            return;
        }
        uploading = true;
        msg = "";
        msgOk = true;
        const now = new Date();
        const p = (n) => String(n).padStart(2, "0");
        const dt = `${now.getFullYear()}-${p(now.getMonth() + 1)}-${p(now.getDate())} ${p(now.getHours())}:${p(now.getMinutes())}:${p(now.getSeconds())}`;
        const mbBrand = auditData?.Hardware?.MBBrand || "";
        const mbModel = auditData?.Hardware?.MBModel || "";
        const stg = auditData?.Hardware?.Storage || [];
        const sType = (i) => stg[i]?.Label?.split(" ")[0] || "";
        const sSize = (i) => {
            const l = stg[i]?.Label || "";
            const s = l.indexOf(" ");
            return s >= 0 ? l.substring(s + 1) : "";
        };
        const payload = {
            Targets: ["HardwareAudit", "SecurityCheck"],
            AssignedUser: assignedUser.trim(),
            PCName: pcName,
            IP: auditData?.Network?.IP || "N/A",
            MAC: mac,
            CPU: cpu,
            MBBrand: mbBrand,
            MBModel: mbModel,
            RAMType: "DDR4",
            RAM1: (auditData?.Hardware?.RAMDetails || [])[0] || "",
            RAM2: (auditData?.Hardware?.RAMDetails || [])[1] || "",
            RAMTotal: ramTotal,
            St1Type: sType(0),
            St1Size: sSize(0),
            St2Type: sType(1),
            St2Size: sSize(1),
            St3Type: sType(2),
            St3Size: sSize(2),
            St4Type: sType(3),
            St4Size: sSize(3),
            TTCode: ttCode,
            MouseBrand: mouseBrand,
            MouseModel: mouseModel,
            KeyBrand: kbBrand,
            KeyModel: kbModel,
            HeadBrand: headBrand,
            HeadModel: headModel,
            Webcam: webcam,
            Disp1Brand: d1Brand,
            Disp1Model: d1Model,
            Disp1Size: d1Size,
            Disp1Code: d1Code,
            Disp2Brand: d2Brand,
            Disp2Model: d2Model,
            Disp2Size: d2Size,
            Disp2Code: d2Code,
            USBStatus: usbStatus,
            RDPStatus: rdpStatus,
            BrowserDomain: browserStatus,
            ScheduleStatus: schedStatus,
        };
        try {
            await UploadAuditData(payload);
            msg = "✓ Audit data saved to Google Sheet!";
            msgOk = true;
            pushLog("✓ Audit uploaded", true);
        } catch (e) {
            msg = "✗ Upload failed: " + e;
            msgOk = false;
        } finally {
            uploading = false;
        }
    }

    async function handleTestSchedule() {
        if (!assignedUser.trim()) {
            msg = "⚠ Please enter Assigned To name.";
            msgOk = false;
            return;
        }
        scheduleUploading = true;
        msg = "";
        msgOk = true;

        const payload = {
            Targets: ["SCHEDULE Audit"],
            AssignedUser: assignedUser.trim(),
            PCName: pcName,
            IP: auditData?.Network?.IP || "N/A",
            USBStatus: usbStatus,
            RDPStatus: rdpStatus,
            BrowserDomain: browserStatus,
            ScheduleStatus: schedStatus,
            TTCode: "Scheduled Success",
        };

        try {
            await UploadAuditData(payload);
            msg = "✓ Test Schedule Audit saved to Google Sheet!";
            msgOk = true;
            pushLog("✓ Test Schedule Audit uploaded", true);
        } catch (e) {
            msg = "✗ Upload failed: " + e;
            msgOk = false;
        } finally {
            scheduleUploading = false;
        }
    }
</script>

<!-- ════════════════════════════════════════════════════════════════ -->
<div class="page">
    <!-- Header -->
    <div class="page-header">
        <div>
            <h1 class="page-title">📋 Audit &amp; Security</h1>
            <p class="page-desc">
                Auto-scan PC specs · Tag assets · Apply security policies ·
                Upload to sheet
            </p>
        </div>
        <button class="btn btn-ghost" on:click={rescan} disabled={loading}>
            {loading ? "⟳ Scanning…" : "🔄 Re-Scan"}
        </button>
    </div>

    {#if msg}
        <div class="banner" class:ok={msgOk} class:err={!msgOk}>
            <span>{msg}</span>
            <button class="xb" on:click={() => (msg = "")}>✕</button>
        </div>
    {/if}

    <!-- Tabs -->
    <div class="tabbar">
        <button
            class="tabbt"
            class:on={activeTab === "hardware"}
            on:click={() => (activeTab = "hardware")}
        >
            🔧 Hardware Audit
        </button>
        <button
            class="tabbt"
            class:on={activeTab === "security"}
            on:click={() => (activeTab = "security")}
        >
            🔒 Security Check
        </button>
    </div>

    <!-- ════════ HARDWARE AUDIT ════════════════════════════════════════ -->
    {#if activeTab === "hardware"}
        {#if loading}
            <div class="scan-loading card">
                <div class="pulse-ring"></div>
                <p>Scanning system hardware &amp; peripherals…</p>
            </div>
        {:else}
            <div class="tabcontent">
                <!-- ROW 1: System Info + Memory/Storage -->
                <div class="hw-grid">
                    <div class="card hw-card">
                        <div class="g-label">🖥️ System Information</div>
                        <div class="field-row">
                            <label class="flbl"
                                >Assigned To <span class="req">*</span></label
                            >
                            <input
                                class="input"
                                bind:value={assignedUser}
                                placeholder="Employee name…"
                            />
                        </div>
                        <div class="field-row">
                            <label class="flbl">PC Name</label>
                            <input class="input ro" value={pcName} readonly />
                        </div>
                        <div class="field-row">
                            <label class="flbl">Network</label>
                            <input class="input ro" value={network} readonly />
                        </div>
                        <div class="field-row">
                            <label class="flbl">MAC Address</label>
                            <input class="input ro" value={mac} readonly />
                        </div>
                        <div class="field-row">
                            <label class="flbl">CPU</label>
                            <input class="input ro" value={cpu} readonly />
                        </div>
                        <div class="field-row">
                            <label class="flbl">Motherboard</label>
                            <input class="input ro" value={mboard} readonly />
                        </div>
                        <div class="divider"></div>
                        <div class="g-label" style="margin-top:2px">
                            🏷️ Asset Tagging
                        </div>
                        <!-- TT Code: type freely or pick from list -->
                        <div class="field-row">
                            <label class="flbl">TT Code</label>
                            <input
                                class="input"
                                list="tt-list"
                                bind:value={ttCode}
                                placeholder="TT0"
                            />
                            <datalist id="tt-list">
                                {#each ttSuggestions as t}<option value={t}
                                        >{t}</option
                                    >{/each}
                            </datalist>
                        </div>
                    </div>

                    <div class="card hw-card">
                        <div class="g-label">🧠 Memory &amp; Storage</div>
                        <div class="field-row">
                            <label class="flbl">Total RAM</label><input
                                class="input ro"
                                value={ramTotal}
                                readonly
                            />
                        </div>
                        <div class="field-row">
                            <label class="flbl">Slots Used</label><input
                                class="input ro"
                                value={slotsUsed}
                                readonly
                            />
                        </div>
                        <div class="field-row">
                            <label class="flbl">Slot 1</label><input
                                class="input ro"
                                value={slot1}
                                readonly
                            />
                        </div>
                        <div class="field-row">
                            <label class="flbl">Slot 2</label><input
                                class="input ro"
                                value={slot2}
                                readonly
                            />
                        </div>
                        <div class="divider"></div>
                        <div class="field-row">
                            <label class="flbl">Storage 1</label><input
                                class="input ro"
                                value={st1}
                                readonly
                            />
                        </div>
                        <div class="field-row">
                            <label class="flbl">Storage 2</label><input
                                class="input ro"
                                value={st2}
                                readonly
                            />
                        </div>
                        <div class="field-row">
                            <label class="flbl">Storage 3</label><input
                                class="input ro"
                                value={st3}
                                readonly
                            />
                        </div>
                        <div class="field-row">
                            <label class="flbl">Storage 4</label><input
                                class="input ro"
                                value={st4}
                                readonly
                            />
                        </div>
                    </div>
                </div>

                <!-- ROW 2: Peripherals + Display 1 + Display 2 -->
                <div class="hw-grid hw-grid-3">
                    <!-- Peripherals — auto-detected + editable -->
                    <div class="card hw-card">
                        <div class="g-label">🖱️ Peripherals</div>

                        <!-- Mouse Brand — editable combobox -->
                        <div class="field-row">
                            <label class="flbl">Mouse Brand</label>
                            <input
                                class="input"
                                list="mouse-brands"
                                bind:value={mouseBrand}
                                placeholder="Type or select…"
                            />
                            <datalist id="mouse-brands">
                                {#each mouseBrands as b}<option value={b}
                                        >{b}</option
                                    >{/each}
                            </datalist>
                        </div>
                        <div class="field-row">
                            <label class="flbl">Mouse Model</label>
                            <input
                                class="input"
                                list="mouse-models"
                                bind:value={mouseModel}
                                placeholder="Type or select…"
                            />
                            <datalist id="mouse-models">
                                {#each mouseSuggestions as m}<option value={m}
                                        >{m}</option
                                    >{/each}
                            </datalist>
                        </div>
                        <div class="divider"></div>
                        <div class="field-row">
                            <label class="flbl">KB Brand</label>
                            <input
                                class="input"
                                list="kb-brands"
                                bind:value={kbBrand}
                                placeholder="Type or select…"
                            />
                            <datalist id="kb-brands">
                                {#each kbBrands as b}<option value={b}
                                        >{b}</option
                                    >{/each}
                            </datalist>
                        </div>
                        <div class="field-row">
                            <label class="flbl">KB Model</label>
                            <input
                                class="input"
                                list="kb-models"
                                bind:value={kbModel}
                                placeholder="Type or select…"
                            />
                            <datalist id="kb-models">
                                {#each kbSuggestions as m}<option value={m}
                                        >{m}</option
                                    >{/each}
                            </datalist>
                        </div>
                        <div class="divider"></div>
                        <div class="field-row">
                            <label class="flbl">Headset Brand</label>
                            <input
                                class="input"
                                list="head-brands"
                                bind:value={headBrand}
                                placeholder="Type or select…"
                            />
                            <datalist id="head-brands">
                                {#each headBrands as b}<option value={b}
                                        >{b}</option
                                    >{/each}
                            </datalist>
                        </div>
                        <div class="field-row">
                            <label class="flbl">Headset Model</label>
                            <input
                                class="input"
                                list="head-models"
                                bind:value={headModel}
                                placeholder="Type or select…"
                            />
                            <datalist id="head-models">
                                {#each headModels as m}<option value={m}
                                        >{m}</option
                                    >{/each}
                            </datalist>
                        </div>
                        <div class="field-row">
                            <label class="flbl">Webcam</label>
                            <input
                                class="input"
                                list="webcam-list"
                                bind:value={webcam}
                                placeholder="Type or select…"
                            />
                            <datalist id="webcam-list">
                                {#each webcamList as w}<option value={w}
                                        >{w}</option
                                    >{/each}
                            </datalist>
                        </div>
                    </div>

                    <!-- Display 1 — auto-detected, fully editable -->
                    <div class="card hw-card">
                        <div class="g-label">🖥️ Display 1</div>
                        <div class="field-row">
                            <label class="flbl">Brand</label>
                            <input
                                class="input"
                                list="d1-brands"
                                bind:value={d1Brand}
                                placeholder="Type or select…"
                            />
                            <datalist id="d1-brands">
                                {#each dispBrands as b}<option value={b}
                                        >{b}</option
                                    >{/each}
                            </datalist>
                        </div>
                        <div class="field-row">
                            <label class="flbl">Model</label>
                            <input
                                class="input"
                                bind:value={d1Model}
                                placeholder="e.g. E1912"
                            />
                        </div>
                        <div class="field-row">
                            <label class="flbl">Size</label>
                            <input
                                class="input"
                                list="d1-sizes"
                                bind:value={d1Size}
                                placeholder="e.g. 21.5 inch"
                            />
                            <datalist id="d1-sizes">
                                {#each dispSizes as s}<option value={s}
                                        >{s}</option
                                    >{/each}
                            </datalist>
                        </div>
                        <div class="field-row">
                            <label class="flbl">Unique Code</label>
                            <input
                                class="input"
                                bind:value={d1Code}
                                placeholder="TGS-D-"
                            />
                        </div>
                    </div>

                    <!-- Display 2 -->
                    <div class="card hw-card">
                        <div class="g-label">
                            🖥️ Display 2 <span class="opt-tag">Optional</span>
                        </div>
                        <div class="field-row">
                            <label class="flbl">Brand</label>
                            <input
                                class="input"
                                list="d2-brands"
                                bind:value={d2Brand}
                                placeholder="Type or select…"
                            />
                            <datalist id="d2-brands">
                                {#each dispBrands as b}<option value={b}
                                        >{b}</option
                                    >{/each}
                            </datalist>
                        </div>
                        <div class="field-row">
                            <label class="flbl">Model</label>
                            <input
                                class="input"
                                bind:value={d2Model}
                                placeholder="e.g. E1912"
                            />
                        </div>
                        <div class="field-row">
                            <label class="flbl">Size</label>
                            <input
                                class="input"
                                list="d2-sizes"
                                bind:value={d2Size}
                                placeholder="e.g. 21.5 inch"
                            />
                            <datalist id="d2-sizes">
                                {#each dispSizes as s}<option value={s}
                                        >{s}</option
                                    >{/each}
                            </datalist>
                        </div>
                        <div class="field-row">
                            <label class="flbl">Unique Code</label>
                            <input
                                class="input"
                                bind:value={d2Code}
                                placeholder="TGS-D-"
                            />
                        </div>
                    </div>
                </div>

                <!-- Upload -->
                <div style="display: flex; gap: 12px; margin-top: 10px;">
                    <button
                        class="upload-btn btn btn-primary"
                        style="flex: 1;"
                        on:click={handleUpload}
                        disabled={uploading || scheduleUploading}
                    >
                        {uploading
                            ? "⟳ Saving to Sheet…"
                            : "💾 Upload Audit Data"}
                    </button>
                    <button
                        class="upload-btn btn btn-ghost"
                        style="flex: 1;"
                        on:click={handleTestSchedule}
                        disabled={uploading || scheduleUploading}
                    >
                        {scheduleUploading
                            ? "⟳ Testing Schedule…"
                            : "⏰ Test Schedule Upload"}
                    </button>
                </div>
            </div>
        {/if}

        <!-- ════════ SECURITY CHECK ════════════════════════════════════════ -->
    {:else}
        <div class="tabcontent">
            <!-- USB -->
            <div class="card sec-card">
                <div class="sec-row-header">
                    <div>
                        <div class="g-label">🔌 USB Storage Access</div>
                        <div
                            class="sec-status"
                            class:s-ok={usbStatus === "BLOCKED"}
                            class:s-warn={usbStatus !== "BLOCKED"}
                        >
                            Status: {usbStatus}
                        </div>
                    </div>
                    <div class="btn-cluster">
                        <button
                            class="btn btn-danger"
                            on:click={() =>
                                secRun(
                                    "block-usb",
                                    "USB Blocked",
                                    "usb",
                                    "BLOCKED",
                                )}
                            disabled={busy["block-usb"]}>BLOCK USB</button
                        >
                        <button
                            class="btn-allow"
                            on:click={() =>
                                secRun(
                                    "allow-usb",
                                    "USB Allowed",
                                    "usb",
                                    "ALLOWED",
                                )}
                            disabled={busy["allow-usb"]}>ALLOW USB</button
                        >
                    </div>
                </div>
            </div>

            <!-- RDP -->
            <div class="card sec-card">
                <div class="sec-row-header">
                    <div>
                        <div class="g-label">🖥️ RDP Clipboard Share</div>
                        <div
                            class="sec-status"
                            class:s-ok={rdpStatus === "BLOCKED"}
                            class:s-warn={rdpStatus !== "BLOCKED"}
                        >
                            Status: {rdpStatus}
                        </div>
                    </div>
                    <div class="btn-cluster">
                        <button
                            class="btn btn-danger"
                            on:click={() =>
                                secRun(
                                    "block-rdp-clip",
                                    "RDP Blocked",
                                    "rdp",
                                    "BLOCKED",
                                )}
                            disabled={busy["block-rdp-clip"]}>BLOCK RDP</button
                        >
                        <button
                            class="btn-allow"
                            on:click={() =>
                                secRun(
                                    "allow-rdp-clip",
                                    "RDP Allowed",
                                    "rdp",
                                    "ALLOWED",
                                )}
                            disabled={busy["allow-rdp-clip"]}>ALLOW RDP</button
                        >
                    </div>
                </div>
            </div>

            <!-- Schedule -->
            <div class="card sec-card">
                <div class="sec-row-header">
                    <div>
                        <div class="g-label">⏰ Auto-Security Schedule</div>
                        <div
                            class="sec-status"
                            class:s-ok={schedStatus === "ACTIVE"}
                            class:s-warn={schedStatus !== "ACTIVE"}
                        >
                            Status: {schedStatus}
                        </div>
                        <div class="sched-info">
                            Runs every <strong
                                >Monday &amp; Friday at 12:00 PM</strong
                            > automatically
                        </div>
                    </div>
                    <div class="btn-cluster">
                        <button
                            class="btn-enable"
                            on:click={enableSchedule}
                            disabled={busy.sched}>ENABLE SCHEDULE</button
                        >
                        <button
                            class="btn btn-danger"
                            on:click={disableSchedule}
                            disabled={busy.sched}>DISABLE SCHEDULE</button
                        >
                    </div>
                </div>
                {#if schedStatus === "ACTIVE"}
                    <div class="sched-hint">
                        ✅ Task is registered in Windows Task Scheduler. It will
                        run silently on Mon/Fri 12 PM even if the app is closed.
                        If some PCs miss reports, check that they are <strong
                            >powered on and connected to the network</strong
                        > at 12 PM.
                    </div>
                {:else}
                    <div class="sched-hint warn">
                        ⚠ Schedule is inactive. Click ENABLE SCHEDULE to
                        register the task on this PC.
                    </div>
                {/if}
            </div>

            <!-- Browser Policy -->
            <div class="card sec-card">
                <div class="g-label">🌐 Browser Policy</div>
                <div
                    class="sec-status"
                    class:s-ok={browserStatus === "BLOCKED"}
                    class:s-warn={browserStatus !== "BLOCKED"}
                >
                    Status: {browserStatus}
                </div>
                <div class="divider"></div>
                <div class="domain-controls">
                    <div class="domain-input-row">
                        <input
                            class="input domain-in"
                            bind:value={domainInput}
                            placeholder="*@domain.com"
                            on:keydown={(e) => e.key === "Enter" && addDomain()}
                        />
                        <button class="btn-enable" on:click={addDomain}
                            >+ ADD</button
                        >
                        <button
                            class="btn btn-danger"
                            on:click={removeSelectedDomain}>− REMOVE</button
                        >
                    </div>
                    <div class="domain-split">
                        <!-- Clickable list so user can select and remove a specific domain -->
                        <div class="domain-listbox">
                            {#each domainList as d}
                                <div
                                    class="domain-item"
                                    class:selected={selectedDomain === d}
                                    on:click={() =>
                                        (selectedDomain =
                                            selectedDomain === d ? "" : d)}
                                    on:keydown={() => {}}
                                >
                                    {d}
                                </div>
                            {/each}
                            {#if domainList.length === 0}
                                <div class="domain-empty">
                                    No domains added yet
                                </div>
                            {/if}
                        </div>
                        <button
                            class="btn-neutral save-list-btn"
                            on:click={() => {
                                msg = "✓ Domain list saved";
                                msgOk = true;
                                pushLog("Domain list saved", true);
                            }}
                        >
                            SAVE LIST
                        </button>
                    </div>
                </div>
                <div class="browser-btns">
                    <button
                        class="btn btn-primary apply-btn"
                        on:click={() =>
                            secRun(
                                "apply-browser-policy",
                                "Browser policy applied",
                                "brw",
                                "BLOCKED",
                                domainList.join(","),
                            )}
                    >
                        ✅ APPLY FIX
                    </button>
                    <button
                        class="btn btn-danger reset-btn"
                        on:click={() => {
                            secRun(
                                "reset-browser-policy",
                                "Browser rules reset",
                                "brw",
                                "ALLOWED",
                            );
                        }}
                    >
                        ↩ RESET RULES
                    </button>
                </div>
            </div>
        </div>
    {/if}
</div>

<!-- ════════════════════════════════════════════════════════════════ -->
<style>
    /* ── Tab bar ───────────────────────────────────────────────────────── */
    .tabbar {
        display: flex;
        gap: 4px;
        margin-bottom: 20px;
        background: rgba(0, 0, 0, 0.25);
        border: 1px solid var(--border);
        border-radius: var(--radius);
        padding: 4px;
    }
    .tabbt {
        flex: 1;
        padding: 10px 20px;
        background: transparent;
        border: none;
        border-radius: calc(var(--radius) - 2px);
        color: var(--text-dim);
        font-family: var(--font);
        font-size: 0.85rem;
        font-weight: 600;
        cursor: pointer;
        transition: all 0.2s;
    }
    .tabbt:hover {
        background: var(--bg-hover);
        color: var(--text);
    }
    .tabbt.on {
        background: var(--bg-active);
        color: var(--text);
        box-shadow: 0 2px 8px rgba(0, 0, 0, 0.3);
        border: 1px solid var(--border-md);
    }

    .tabcontent {
        display: flex;
        flex-direction: column;
        flex: 1;
        gap: 1.5vh;
        min-height: 0;
    }

    /* ── Grids ─────────────────────────────────────────────────────────── */
    .hw-grid {
        display: grid;
        grid-template-columns: 1fr 1fr;
        gap: 1.5vw;
        flex: 1;
        min-height: 0;
    }
    .hw-grid-3 {
        display: grid;
        grid-template-columns: 1fr 1fr 1fr;
        gap: 1.5vw;
        flex: 1;
        min-height: 0;
    }
    .hw-card {
        display: flex;
        flex-direction: column;
        justify-content: space-evenly;
        height: 100%;
        padding: 1.5vh 1.5vw;
    }

    /* ── Field row ─────────────────────────────────────────────────────── */
    .field-row {
        display: flex;
        align-items: center;
        gap: 0.8vw;
    }
    .flbl {
        flex: 0 0 90px;
        font-size: clamp(0.65rem, 0.8vw, 0.78rem);
        color: var(--text-dim);
        white-space: nowrap;
    }
    .field-row input {
        flex: 1;
        min-width: 0;
        font-size: clamp(0.75rem, 1vw, 0.85rem);
        padding: clamp(6px, 1vh, 10px) 12px;
    }

    .req {
        color: var(--warn);
    }

    /* input with datalist still looks native but matches theme */
    .input.ro {
        color: var(--text-dim);
        cursor: default;
    }

    /* ── Labels, divider ───────────────────────────────────────────────── */
    .g-label {
        font-size: 0.72rem;
        font-weight: 700;
        color: var(--text-dim);
        text-transform: uppercase;
        letter-spacing: 0.8px;
        margin-bottom: 4px;
    }
    .divider {
        height: 1px;
        background: var(--border);
        margin: 6px 0;
    }

    /* ── Auto badge ────────────────────────────────────────────────────── */
    .auto-badge {
        display: inline-block;
        font-size: 0.62rem;
        padding: 2px 7px;
        border-radius: 10px;
        background: rgba(76, 175, 114, 0.12);
        color: var(--success);
        border: 1px solid rgba(76, 175, 114, 0.25);
        margin-left: 6px;
        font-weight: 600;
        text-transform: none;
        letter-spacing: 0;
        vertical-align: middle;
    }
    .opt-tag {
        display: inline-block;
        font-size: 0.62rem;
        padding: 2px 7px;
        border-radius: 10px;
        background: var(--bg-hover);
        color: var(--text-lo);
        border: 1px solid var(--border);
        margin-left: 6px;
        font-weight: 400;
        text-transform: none;
        letter-spacing: 0;
        vertical-align: middle;
    }

    /* ── Scan loading ──────────────────────────────────────────────────── */
    .scan-loading {
        display: flex;
        flex-direction: column;
        align-items: center;
        gap: 20px;
        padding: 60px;
        color: var(--text-dim);
        font-size: 0.9rem;
    }
    .pulse-ring {
        width: 40px;
        height: 40px;
        border-radius: 50%;
        border: 3px solid rgba(74, 143, 219, 0.25);
        border-top-color: var(--accent);
        animation: spin 1s linear infinite;
    }
    @keyframes spin {
        to {
            transform: rotate(360deg);
        }
    }

    /* ── Banner ────────────────────────────────────────────────────────── */
    .banner {
        display: flex;
        justify-content: space-between;
        align-items: center;
        padding: 10px 16px;
        border-radius: var(--radius);
        font-size: 0.84rem;
        margin-bottom: 4px;
    }
    .banner.ok {
        background: var(--success-dim);
        border: 1px solid rgba(76, 175, 114, 0.3);
        color: var(--success);
    }
    .banner.err {
        background: var(--danger-dim);
        border: 1px solid rgba(224, 85, 85, 0.3);
        color: var(--danger);
    }
    .xb {
        background: none;
        border: none;
        color: inherit;
        cursor: pointer;
        opacity: 0.7;
    }
    .xb:hover {
        opacity: 1;
    }

    /* ── Upload button ─────────────────────────────────────────────────── */
    .upload-btn {
        width: 100%;
        padding: 15px;
        font-size: 0.95rem;
        letter-spacing: 0.5px;
        display: flex;
        align-items: center;
        justify-content: center;
        gap: 10px;
        box-shadow: 0 4px 20px rgba(74, 143, 219, 0.25);
        margin-bottom: 8px;
    }
    .upload-btn:disabled {
        opacity: 0.5;
        cursor: not-allowed;
    }

    /* ── Security cards ────────────────────────────────────────────────── */
    .sec-card {
        padding: 18px 22px;
    }
    .sec-row-header {
        display: flex;
        align-items: center;
        justify-content: space-between;
        gap: 20px;
        flex-wrap: wrap;
    }
    .sec-status {
        font-size: 0.85rem;
        font-weight: 700;
        margin-top: 4px;
    }
    .s-ok {
        color: var(--success);
    }
    .s-warn {
        color: var(--danger);
    }

    .btn-cluster {
        display: flex;
        gap: 10px;
        flex-wrap: wrap;
        align-items: center;
    }

    .btn-allow {
        background: rgba(76, 175, 114, 0.12);
        border: 1px solid rgba(76, 175, 114, 0.4);
        color: var(--success);
        font-size: 0.8rem;
        font-family: var(--font);
        font-weight: 700;
        padding: 8px 18px;
        border-radius: var(--radius);
        cursor: pointer;
        transition: all 0.2s;
    }
    .btn-allow:hover {
        background: rgba(76, 175, 114, 0.25);
    }
    .btn-allow:disabled {
        opacity: 0.4;
        cursor: not-allowed;
    }
    .btn-enable {
        background: rgba(46, 139, 87, 0.18);
        border: 1px solid rgba(46, 139, 87, 0.5);
        color: #5dbb8a;
        font-size: 0.8rem;
        font-family: var(--font);
        font-weight: 700;
        padding: 8px 18px;
        border-radius: var(--radius);
        cursor: pointer;
        transition: all 0.2s;
    }
    .btn-enable:hover {
        background: rgba(46, 139, 87, 0.3);
    }
    .btn-enable:disabled {
        opacity: 0.4;
        cursor: not-allowed;
    }
    .btn-neutral {
        background: rgba(255, 255, 255, 0.06);
        border: 1px solid var(--border-md);
        color: var(--text-dim);
        font-size: 0.8rem;
        font-family: var(--font);
        font-weight: 600;
        padding: 8px 18px;
        border-radius: var(--radius);
        cursor: pointer;
        transition: all 0.2s;
    }
    .btn-neutral:hover {
        background: var(--bg-hover);
        color: var(--text);
    }

    /* ── Schedule info ─────────────────────────────────────────────────── */
    .sched-info {
        font-size: 0.78rem;
        color: var(--text-dim);
        margin-top: 4px;
    }
    .sched-hint {
        margin-top: 12px;
        padding: 10px 14px;
        background: rgba(76, 175, 114, 0.07);
        border: 1px solid rgba(76, 175, 114, 0.2);
        border-radius: var(--radius);
        font-size: 0.8rem;
        color: var(--text-dim);
        line-height: 1.5;
    }
    .sched-hint.warn {
        background: rgba(212, 145, 58, 0.08);
        border-color: rgba(212, 145, 58, 0.25);
        color: var(--warn);
    }

    /* ── Browser Policy ────────────────────────────────────────────────── */
    .domain-controls {
        display: flex;
        flex-direction: column;
        gap: 10px;
        margin-top: 8px;
    }
    .domain-input-row {
        display: flex;
        gap: 8px;
        align-items: center;
        flex-wrap: wrap;
    }
    .domain-in {
        flex: 1;
        max-width: 380px;
    }

    .domain-split {
        display: flex;
        gap: 14px;
        align-items: flex-start;
    }
    .domain-listbox {
        flex: 1;
        max-width: 420px;
        min-height: 110px;
        max-height: 150px;
        background: rgba(0, 0, 0, 0.3);
        border: 1px solid var(--border-md);
        border-radius: var(--radius);
        overflow-y: auto;
        padding: 4px;
    }
    .domain-item {
        padding: 6px 10px;
        cursor: pointer;
        border-radius: 4px;
        font-size: 0.82rem;
        font-family: "Consolas", monospace;
        color: var(--text-dim);
        transition: background 0.15s;
    }
    .domain-item:hover {
        background: var(--bg-hover);
        color: var(--text);
    }
    .domain-item.selected {
        background: var(--accent-dim);
        color: var(--accent-text);
    }
    .domain-empty {
        padding: 10px;
        color: var(--text-lo);
        font-size: 0.8rem;
        text-align: center;
    }

    .save-list-btn {
        white-space: nowrap;
        margin-top: 4px;
        align-self: flex-start;
    }

    .browser-btns {
        display: flex;
        gap: 12px;
        margin-top: 14px;
    }
    .apply-btn {
        flex: 1;
        padding: 13px;
        font-size: 0.9rem;
        justify-content: center;
        font-weight: 700;
    }
    .reset-btn {
        flex: 1;
        padding: 12px;
        font-size: 0.9rem;
        justify-content: center;
        font-weight: 700;
    }
</style>
