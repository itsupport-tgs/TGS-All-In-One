package main

import (
	"bytes"
	"context"
	"embed"
	"encoding/json"
	"fmt"
	"net/http"
	"os"
	"path/filepath"
	"sync"
	"time"

	"github.com/wailsapp/wails/v2/pkg/runtime"
)

//go:embed scripts
var scripts embed.FS

// App struct
type App struct {
	ctx         context.Context
	cachedAudit string
	auditMutex  sync.Mutex
}

// NewApp creates a new App application struct
func NewApp() *App {
	return &App{}
}

// startup is called when the app starts. The context is saved
// so we can call the runtime methods
func (a *App) startup(ctx context.Context) {
	a.ctx = ctx
	// Pre-cache audit data in background
	go a.RefreshAudit()
}

// RefreshAudit runs the native audit and caches the result
func (a *App) RefreshAudit() {
	data, err := a.GetNativeAudit()
	if err == nil {
		res, _ := json.Marshal(data)
		a.auditMutex.Lock()
		a.cachedAudit = string(res)
		a.auditMutex.Unlock()
	}
}

// GetAudit returns the hardware audit data
func (a *App) GetAudit() (AuditData, error) {
	return a.GetNativeAudit()
}

// GetStats returns real-time system stats
func (a *App) GetStats() (StatsData, error) {
	return a.GetNativeStats()
}

// RunNativeAction handles setup actions natively
func (a *App) RunNativeAction(action string, args []string) (string, error) {
	return a.ApplyNativeAction(action, args)
}

// GetSetupStatus returns the native setup status
func (a *App) GetSetupStatus() (map[string]string, error) {
	return a.GetNativeSetupStatus()
}

// GetInstallerCatalog returns the built-in software list
func (a *App) GetInstallerCatalog() []SoftwareItem {
	return a.GetNativeInstallerCatalog()
}

// InstallSoftware installs the specified software by ID
func (a *App) InstallSoftware(id string) (string, error) {
	return a.InstallSoftwareNative(id)
}

// GetInstalledSoftwareStatus returns a map of installed software IDs
func (a *App) GetInstalledSoftwareStatus() (map[string]bool, error) {
	return a.GetInstalledSoftwareStatusNative()
}

// UninstallSoftware uninstalls the specified software by ID
func (a *App) UninstallSoftware(id string) (string, error) {
	return a.UninstallSoftwareNative(id)
}

// ApplySecurity updates system security policies
func (a *App) ApplySecurity(action string, value string) (string, error) {
	return a.ApplyNativeSecurity(action, value)
}

// RunCleanup performs system cleanup tasks
func (a *App) RunCleanup(mode string) (string, error) {
	return a.RunNativeCleanup(mode)
}

// ApplyNetworkConfig applies static IP and DNS settings
func (a *App) ApplyNetworkConfig(adapter, ip, mask, gateway, dns string) (string, error) {
	return a.ApplyNativeNetworkConfig(adapter, ip, mask, gateway, dns)
}

// Ping checks connectivity to a host
func (a *App) Ping(host string) (string, error) {
	return a.PingHost(host)
}

// GetCachedAudit returns the last cached audit data
func (a *App) GetCachedAudit() string {
	a.auditMutex.Lock()
	defer a.auditMutex.Unlock()
	return a.cachedAudit
}

// SelectWallpaperFile opens a file dialog to pick an image
func (a *App) SelectWallpaperFile() (string, error) {
	return runtime.OpenFileDialog(a.ctx, runtime.OpenDialogOptions{
		Title: "Select Wallpaper Image",
		Filters: []runtime.FileFilter{
			{DisplayName: "Images (*.png;*.jpg;*.jpeg;*.bmp)", Pattern: "*.png;*.jpg;*.jpeg;*.bmp"},
		},
	})
}

// SetWallpaper sets the selected image as desktop background
func (a *App) SetWallpaper(path string) (string, error) {
	return a.SetDesktopWallpaper(path)
}

// SetDefaultWallpaper sets the bundled tgswall.png as desktop background
func (a *App) SetDefaultWallpaper() (string, error) {
	// Find tgswall.png relative to the executable
	exePath, err := os.Executable()
	if err != nil {
		return "", fmt.Errorf("cannot find exe path: %w", err)
	}
	exeDir := filepath.Dir(exePath)

	// Search common locations for tgswall.png
	candidates := []string{
		filepath.Join(exeDir, "tgswall.png"),
		filepath.Join(exeDir, "..", "frontend", "src", "assets", "images", "tgswall.png"),
		filepath.Join(exeDir, "assets", "tgswall.png"),
	}

	var wallPath string
	for _, c := range candidates {
		if _, err := os.Stat(c); err == nil {
			wallPath = c
			break
		}
	}
	if wallPath == "" {
		return "", fmt.Errorf("tgswall.png not found near executable")
	}

	return a.SetDesktopWallpaper(wallPath)
}

// GetAppVersion returns the current version
func (a *App) GetAppVersion() (string, error) {
	return a.GetAppVersionNative(), nil
}

// RunScript executes the specified script or executable (Legacy/Fallback)
func (a *App) RunScript(scriptName string, args []string) (string, error) {
	// ... (Existing RunScript logic for backward compatibility or non-core modules)
	return "", fmt.Errorf("RunScript is deprecated. Use native methods.")
}

// ToggleAnimations enables or disables Windows visual animations
func (a *App) ToggleAnimations(enabled bool) (string, error) {
	return a.SetAnimations(enabled)
}

// ToggleBackgroundApps enables or disables background apps globally
func (a *App) ToggleBackgroundApps(enabled bool) (string, error) {
	return a.SetBackgroundApps(enabled)
}

// ConfigurePageFile sets the page file size in MB (0 = system managed)
func (a *App) ConfigurePageFile(initialMB int, maxMB int) (string, error) {
	return a.SetPageFile(initialMB, maxMB)
}

// ToggleStartupApp enables or disables a specific startup app
func (a *App) ToggleStartupApp(name, source string, enabled bool) (string, error) {
	return a.SetStartupApp(name, source, enabled)
}

// RunAdvancedClean performs advanced cleanup operations
func (a *App) RunAdvancedClean(mode string) (string, error) {
	return a.RunAdvancedCleanup(mode)
}

// UploadAuditData uploads the provided audit payload to the configured Google endpoint
func (a *App) UploadAuditData(payload map[string]interface{}) (string, error) {
	url := "https://script.google.com/macros/s/AKfycbz6Q-tcoC7hag43zyW0UzyCKbJ_m_EkB5c1IBo5kDC082kOKburY0DabWD92g_vd3JP/exec"

	bodyBytes, err := json.Marshal(payload)
	if err != nil {
		return "", fmt.Errorf("failed to marshal payload: %v", err)
	}

	req, err := http.NewRequest("POST", url, bytes.NewBuffer(bodyBytes))
	if err != nil {
		return "", fmt.Errorf("failed to create request: %v", err)
	}

	req.Header.Set("Content-Type", "application/json")

	client := &http.Client{}
	resp, err := client.Do(req)
	if err != nil {
		return "", fmt.Errorf("failed to send request: %v", err)
	}
	defer resp.Body.Close()

	if resp.StatusCode != http.StatusOK {
		return "", fmt.Errorf("bad status: %s", resp.Status)
	}

	return "Success! Data has been uploaded to Google Sheets.", nil
}

// PerformSilentAudit gathers data and uploads it to Google Sheets without UI
func (a *App) PerformSilentAudit() error {
	data, err := a.GetNativeAudit()
	if err != nil {
		return fmt.Errorf("audit failed: %v", err)
	}

	appData := os.Getenv("APPDATA")
	userPath := filepath.Join(appData, "TGS_AssignedUser.txt")
	assignedUser := "Unassigned"
	if b, err := os.ReadFile(userPath); err == nil {
		assignedUser = string(bytes.TrimSpace(b))
	}

	// Flatten data for the Google Script (matching PowerShell format + Audit.svelte)
	payload := map[string]interface{}{
		"Targets":        []string{"SCHEDULE Audit"},
		"Timestamp":      dtString(),
		"PCName":         data.System.Name,
		"AssignedUser":   assignedUser,
		"Processor":      data.Hardware.CPU,
		"RAM":            data.Hardware.RAMTotal,
		"IP":             data.Network.IP,
		"USBStatus":      data.Security.USBStatus,
		"RDPStatus":      data.Security.RDPStatus,
		"BrowserDomain":  data.Security.BrowserPolicy,
		"ScheduleStatus": "ACTIVE",
		"TTCode":         "Scheduled Success",
	}

	// Add storage info (first two drives)
	if len(data.Hardware.Storage) > 0 {
		payload["Storage1"] = data.Hardware.Storage[0].Label
	}
	if len(data.Hardware.Storage) > 1 {
		payload["Storage2"] = data.Hardware.Storage[1].Label
	}

	_, err = a.UploadAuditData(payload)
	return err
}

func dtString() string {
	// returns yyyy-MM-dd HH:mm:ss
	return time.Now().Format("2006-01-02 15:04:05")
}
