# Windows toast notification for Claude Code hooks (Stop / Notification).
# Usage: notify.ps1 -Event Stop|Notification
# Reads the hook JSON from stdin (message, cwd). Falls back to a system sound if toasts fail.
param([string]$Event = 'Stop')
$msg = 'Task finished'
$dir = $null
try {
    $in = [Console]::In.ReadToEnd() | ConvertFrom-Json
    if ($in.message) { $msg = $in.message }
    $dir = Split-Path ($in.cwd) -Leaf
} catch {}
$title = if ($Event -eq 'Notification') { 'Claude Code - needs attention' } else { 'Claude Code - finished' }
if ($dir) { $title = "$title ($dir)" }
try {
    [Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime] | Out-Null
    $xml = [Windows.UI.Notifications.ToastNotificationManager]::GetTemplateContent([Windows.UI.Notifications.ToastTemplateType]::ToastText02)
    $t = $xml.GetElementsByTagName('text')
    $t.Item(0).AppendChild($xml.CreateTextNode($title)) | Out-Null
    $t.Item(1).AppendChild($xml.CreateTextNode($msg)) | Out-Null
    # Well-known AppUserModelID of Windows PowerShell, so the toast is allowed to show.
    $appId = '{1AC14E77-02E7-4E5D-B744-2EB1AE5198B7}\WindowsPowerShell\v1.0\powershell.exe'
    [Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier($appId).Show([Windows.UI.Notifications.ToastNotification]::new($xml))
} catch {
    [System.Media.SystemSounds]::Asterisk.Play()
}
