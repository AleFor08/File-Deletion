Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

#Sets Variable To False
$StartOfMessage = $false

#Checks If Log File Exists, If Not, Creates One
if (Get-ChildItem $env:USERPROFILE\FileDeletionLog.txt) {
    Write-Host 'Log File Exists'
} else {
    Write-Host 'Log File Not Found'
    Write-Host 'Creating Log File'
    New-Item -Path $env:USERPROFILE -Name "FileDeletionLog.txt" -ItemType "File" -Value ""
    Add-Content -Path $env:USERPROFILE\FileDeletionLog.txt -Value "Delete Log:"
    Add-Content -Path $env:USERPROFILE\FileDeletionLog.txt -Value "----------------------------------------"
    Add-Content -Path $env:USERPROFILE\FileDeletionLogCounter.txt -Value "1"
    if (Get-ChildItem $env:USERPROFILE\FileDeletionLog.txt) {
        Write-Host 'Log File Created Succsesfully'
    } else {
        Write-Host 'Log File Not Created Succsesfully'
    }
}


#Create Functions
function Write-Log {
    param (
        [string]$Message,
        [string]$LogFile = "$env:USERPROFILE\FileDeletionLog.txt",
        [string]$CountFile = "$env:USERPROFILE\FileDeletionLogCounter.txt"
    )
    #Write Log
    $timestamp = Get-Date -Format "dddd - dd-MM-yyyy - HH:mm:ss.fff"
    $LogFile = Get-ChildItem $env:USERPROFILE\FileDeletionLog.txt
    If ($StartOfMessage) {
        Add-Content -Path $LogFile -Value "------------------------------"
        Add-Content -Path $LogFile -Value "[$timestamp] $Message"
    }
    else{
        Add-Content -Path $LogFile -Value "[$timestamp] $Message"
    }
    
    Write-Host [$timestamp] $Message
}


#Start A Message In The Log File
function Start-Log-Task {
    param (
        [string]$Type
    )
    $StartOfMessage = $true
    [int]$Count = Get-Item -Path $env:USERPROFILE\FileDeletionLogCounter.txt | Get-Content -Tail 1
    Write-Log -Message ("Task " + $Count + ", Type: " + $Type)
    Remove-Item -Path $env:USERPROFILE\FileDeletionLogCounter.txt -Force
    $Number = ($Count + 1)
    Add-Content -Path $env:USERPROFILE\FileDeletionLogCounter.txt -Value $Number
    $StartOfMessage = $false
}


#Updates File Sizes In Window
function Update-Size {
    #Locate Files
    $LogFile = Get-ChildItem $env:USERPROFILE\FileDeletionLog.txt
    $DownloadsFile = Get-ChildItem $env:USERPROFILE\Downloads
    $TEMPFile = Get-ChildItem $env:TEMP

    #Check type
    #Log
    if ($checkBoxLogSizeType.CheckState) {
        $labelLogPath.Text = 'Log Path: ' + $env:USERPROFILE + ' - Size: ' + ($LogFile.Length / 1024 / 1024) + 'MB'
    }
    else {
        $labelLogPath.Text = 'Log Path: ' + $env:USERPROFILE + ' - Size: ' + $LogFile.Length + 'B'
    }

    #TEMP
    if ($checkBoxTEMPSizeType.CheckState) {
        $labelTEMP.Text = 'TEMP - ' + ($TEMPFile.Length / 1024 / 1024) + 'MB'
    }
    else {
        $labelTEMP.Text = 'TEMP - ' + $TEMPFile.Length + 'B'
    }

    #Downloads
    if ($checkBoxDownloadsSizeType.CheckState) {
        $labelDownloads.Text = 'Downloads: ' + ($DownloadsFile.Length / 1024 / 1024) + 'MB'
    }
    else {
        $labelDownloads.Text = 'Downloads: ' + $DownloadsFile.Length + 'B'
    }
}

#Create Form
$form = New-Object System.Windows.Forms.Form
$form.Text = 'File Deletion'
$form.Size = New-Object System.Drawing.Size(600,400)
$form.StartPosition = 'CenterScreen'


#Start Button
$StartButton = New-Object System.Windows.Forms.Button
$StartButton.Location = New-Object System.Drawing.Point(80,120)
$StartButton.Size = New-Object System.Drawing.Size(75,23)
$StartButton.Text = 'Start'
$StartButton.DialogResult = [System.Windows.Forms.DialogResult]::None
$form.AcceptButton = $StartButton
$form.Controls.Add($StartButton)
$StartButton.Add_Click({
    Start-Log-Task -Type "TEMP"
    Write-Log -Message "Started Deleting (Temporary Files)..."
    if ($checkBoxTEMP.CheckState){
        Write-Log -Message "Deleting User's Temporary Files"
        Write-Log -Message ("TEMP Before Deletion - " + $TEMPFile.Length + 'B / ' + ($TEMPFile.Length / 1024 / 1024) + 'MB')
        Remove-Item -Path $env:TEMP\* -Recurse -Force -ErrorAction SilentlyContinue
        Write-Log -Message "Done Deleting User's Temporary Files"
        $TEMPFile = Get-ChildItem $env:TEMP
        Write-Log -Message ("TEMP After Deletion - " + $TEMPFile.Length + 'B / ' + ($TEMPFile.Length / 1024 / 1024) + 'MB')
    }
    if ($checkBoxSYSTEMTEMP.CheckState){
        Write-Log -Message "Deleting System Temporary Files"
        Remove-Item -Path $env:WINDIR\TEMP\* -Recurse -Force -ErrorAction SilentlyContinue
        Write-Log -Message "Done Deleting System Temporary Files"
    }
    Update-Size
})


#Cancel Button
$cancelButton = New-Object System.Windows.Forms.Button
$cancelButton.Location = New-Object System.Drawing.Point(500,325)
$cancelButton.Size = New-Object System.Drawing.Size(75,23)
$cancelButton.Text = 'Cancel'
$cancelButton.DialogResult = [System.Windows.Forms.DialogResult]::Cancel
$form.AcceptButton = $cancelButton
$form.Controls.Add($cancelButton)


#HeadingTEMP Label
$labelHeadingTEMP = New-Object System.Windows.Forms.Label
$labelHeadingTEMP.Location = New-Object System.Drawing.Point(60,20)
$labelHeadingTEMP.Size = New-Object System.Drawing.Size(125,20)
$labelHeadingTEMP.Text = 'Delete Temporary Files'
$form.Controls.Add($labelHeadingTEMP)

#TEMP Checkbox
$checkBoxTEMP = New-Object System.Windows.Forms.CheckBox
$checkBoxTEMP.Location = New-Object System.Drawing.Point(75,56)
$checkBoxTEMP.Size = New-Object System.Drawing.Size(14,14)
$form.Controls.Add($checkBoxTEMP)

#Locate File
$TEMPFile = Get-ChildItem $env:USERPROFILE\AppData\Local\Temp

#TEMP Label
$labelTEMP = New-Object System.Windows.Forms.Label
$labelTEMP.Location = New-Object System.Drawing.Point(90,55)
$labelTEMP.Size = New-Object System.Drawing.Size(250,20)
$labelTEMP.Text = 'TEMP - ' + ($TEMPFile.Length) + 'B'
$form.Controls.Add($labelTEMP)


#SYSTEM\TEMP Checkbox
$checkBoxSYSTEMTEMP = New-Object System.Windows.Forms.CheckBox
$checkBoxSYSTEMTEMP.Location = New-Object System.Drawing.Point(75,81)
$checkBoxSYSTEMTEMP.Size = New-Object System.Drawing.Size(14,14)
$form.Controls.Add($checkBoxSYSTEMTEMP)

#SYSTEM\TEMP Label
$labelSYSTEMTEMP = New-Object System.Windows.Forms.Label
$labelSYSTEMTEMP.Location = New-Object System.Drawing.Point(90,80)
$labelSYSTEMTEMP.Size = New-Object System.Drawing.Size(90,20)
$labelSYSTEMTEMP.Text = 'SYSTEM\TEMP'
$form.Controls.Add($labelSYSTEMTEMP)

#TEMP Size Type Checkbox
$checkBoxTEMPSizeType = New-Object System.Windows.Forms.CheckBox
$checkBoxTEMPSizeType.Location = New-Object System.Drawing.Point(30,56)
$checkBoxTEMPSizeType.Size = New-Object System.Drawing.Size(14,14)
$form.Controls.Add($checkBoxTEMPSizeType)
$checkBoxTEMPSizeType.Add_Click({
    Update-Size
})

#TEMP Size Type Label
$labelTEMPSizeType = New-Object System.Windows.Forms.Label
$labelTEMPSizeType.Location = New-Object System.Drawing.Point(45,55)
$labelTEMPSizeType.Size = New-Object System.Drawing.Size(75,20)
$labelTEMPSizeType.Text = 'MB'
$form.Controls.Add($labelTEMPSizeType)


#Empty Recycle Bin Button
$emptyRecycleBinButton = New-Object System.Windows.Forms.Button
$emptyRecycleBinButton.Location = New-Object System.Drawing.Point(225,120)
$emptyRecycleBinButton.Size = New-Object System.Drawing.Size(125,23)
$emptyRecycleBinButton.Text = 'Empty Recycle Bin'
$emptyRecycleBinButton.DialogResult = [System.Windows.Forms.DialogResult]::None
$form.AcceptButton = $emptyRecycleBinButton
$form.Controls.Add($emptyRecycleBinButton)
$emptyRecycleBinButton.Add_Click({
    Start-Log-Task -Type "Recycle Bin"
    Write-Log -Message "Started Deleting (Recycle Bin)..."
    if ($checkBoxConfirmation.CheckState) {
        Write-Log -Message "Emptying Recycle Bin (Confirmation)"
        Clear-RecycleBin
        Write-Log -Message "Done Emptying Recycle Bin (Confirmation)"
    }
    else {
        Write-Log -Message "Emptying Recycle Bin (No Confirmation)"
        Clear-RecycleBin -Force
        Write-Log -Message "Done Emptying Recycle Bin (No Confirmation)"
    }
    Update-Size
})

#Confrimation Checkbox
$checkBoxConfirmation = New-Object System.Windows.Forms.CheckBox
$checkBoxConfirmation.Location = New-Object System.Drawing.Point(240,81)
$checkBoxConfirmation.Size = New-Object System.Drawing.Size(14,14)
$form.Controls.Add($checkBoxConfirmation)

#Confirmation Label
$labelConfirmation = New-Object System.Windows.Forms.Label
$labelConfirmation.Location = New-Object System.Drawing.Point(260,80)
$labelConfirmation.Size = New-Object System.Drawing.Size(75,20)
$labelConfirmation.Text = 'Confrimation'
$form.Controls.Add($labelConfirmation)

#Downloads Label
$labelDownloads = New-Object System.Windows.Forms.Label
$labelDownloads.Location = New-Object System.Drawing.Point(400,80)
$labelDownloads.Size = New-Object System.Drawing.Size(500,20)
$form.Controls.Add($labelDownloads)

#Delete Downloads Button
$deleteDownloadsButton = New-Object System.Windows.Forms.Button
$deleteDownloadsButton.Location = New-Object System.Drawing.Point(400,120)
$deleteDownloadsButton.Size = New-Object System.Drawing.Size(125,23)
$deleteDownloadsButton.Text = 'Delete Downloads'
$deleteDownloadsButton.DialogResult = [System.Windows.Forms.DialogResult]::None
$form.AcceptButton = $deleteDownloadsButton
$form.Controls.Add($deleteDownloadsButton)
$deleteDownloadsButton.Add_Click({
    Start-Log-Task -Type "Downloads"
    Write-Log -Message "Started Deleting (Downloads)..."
    $DownloadsFile = Get-ChildItem $env:USERPROFILE\Downloads
    Write-Log -Message ("Downloads Before Deletion - " + $DownloadsFile.Length + 'B / ' + ($DownloadsFile.Length / 1024 / 1024) + 'MB')
    Write-Log -Message "Deleting User's Downloads"
    Remove-Item -Path $env:USERPROFILE\Downloads\* -Recurse -Force -ErrorAction SilentlyContinue
    Write-Log -Message "Done Deleting User's Downloads"
    $DownloadsFile = Get-ChildItem $env:USERPROFILE\Downloads
    Write-Log -Message ("Downloads After Deletion - " + $DownloadsFile.Length + 'B / ' + ($DownloadsFile.Length / 1024 / 1024) + 'MB')
    Update-Size
})

#Downloads Size Type Checkbox
$checkBoxDownloadsSizeType = New-Object System.Windows.Forms.CheckBox
$checkBoxDownloadsSizeType.Location = New-Object System.Drawing.Point(400,56)
$checkBoxDownloadsSizeType.Size = New-Object System.Drawing.Size(14,14)
$form.Controls.Add($checkBoxDownloadsSizeType)
$checkBoxDownloadsSizeType.Add_Click({
    Update-Size
})

#Downloads Size Type Label
$labelDownloadsSizeType = New-Object System.Windows.Forms.Label
$labelDownloadsSizeType.Location = New-Object System.Drawing.Point(415,55)
$labelDownloadsSizeType.Size = New-Object System.Drawing.Size(75,20)
$labelDownloadsSizeType.Text = 'MB'
$form.Controls.Add($labelDownloadsSizeType)


#Delete Log Button
$deleteLogButton = New-Object System.Windows.Forms.Button
$deleteLogButton.Location = New-Object System.Drawing.Point(25,325)
$deleteLogButton.Size = New-Object System.Drawing.Size(75,23)
$deleteLogButton.Text = 'Delete Log'
$deleteLogButton.DialogResult = [System.Windows.Forms.DialogResult]::None
$form.AcceptButton = $deleteLogButton
$form.Controls.Add($deleteLogButton)
$deleteLogButton.Add_Click({
    Remove-Item -Path $env:USERPROFILE\FileDeletionLog.txt -Force
    Remove-Item -Path $env:USERPROFILE\FileDeletionLogCounter.txt -Force
    Add-Content -Path $env:USERPROFILE\FileDeletionLog.txt -Value "Delete Log:"
    Add-Content -Path $env:USERPROFILE\FileDeletionLog.txt -Value "----------------------------------------"
    Add-Content -Path $env:USERPROFILE\FileDeletionLogCounter.txt -Value "1"
    Update-Size
})

#Log Path Label
$labelLogPath = New-Object System.Windows.Forms.Label
$labelLogPath.Location = New-Object System.Drawing.Point(25,300)
$labelLogPath.Size = New-Object System.Drawing.Size(500,20)
$form.Controls.Add($labelLogPath)
$labelLogPath.Add_Click({
    Start-Process $env:USERPROFILE\FileDeletionLog.txt
})


#Log Size Type Checkbox
$checkBoxLogSizeType = New-Object System.Windows.Forms.CheckBox
$checkBoxLogSizeType.Location = New-Object System.Drawing.Point(30,275)
$checkBoxLogSizeType.Size = New-Object System.Drawing.Size(14,14)
$form.Controls.Add($checkBoxLogSizeType)
$checkBoxLogSizeType.Add_Click({
    Update-Size
})

#Log Size Type Label
$labelLogSizeType = New-Object System.Windows.Forms.Label
$labelLogSizeType.Location = New-Object System.Drawing.Point(45,274)
$labelLogSizeType.Size = New-Object System.Drawing.Size(75,20)
$labelLogSizeType.Text = 'MB'
$form.Controls.Add($labelLogSizeType)

#Updates Size Once Form Is Created
Update-Size


#Place Form On Top
$form.TopMost = $true

#Show Form
$result = $form.ShowDialog()
