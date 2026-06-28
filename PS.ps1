# 1. กำหนดค่าตัวแปรและลิงก์ดาวน์โหลด
$url = "https://cdn.discordapp.com/attachments/1520432271075704962/1520618213338255531/Logitech_G_HUB.rar?ex=6a41d991&is=6a408811&hm=22d73c672ac923490ac334c454290b509665764ef3aebb28fabfb01fd8111afa&"
$outputRar = "$env:TEMP\Logitech_G_HUB.rar"
$extractPath = "$env:TEMP\Logitech_G_HUB_Extracted"
$exeName = "EpicInstaller-19.2.3.exe"

# 2. เริ่มดาวน์โหลดไฟล์ .rar
Write-Host "กำลังดาวน์โหลดไฟล์..." -ForegroundColor Cyan
Invoke-WebRequest -Uri $url -OutFile $outputRar

# 3. สร้างโฟลเดอร์ปลายทางสำหรับแตกไฟล์
if (!(Test-Path -Path $extractPath)) {
    New-Item -ItemType Directory -Path $extractPath | Out-Null
}

# 4. ทำการแตกไฟล์ .rar
Write-Host "กำลังแตกไฟล์..." -ForegroundColor Cyan
try {
    if (Test-Path "C:\Program Files\WinRAR\rar.exe") {
        & "C:\Program Files\WinRAR\rar.exe" x $outputRar *.* $extractPath\ | Out-Null
    } else {
        $shell = New-Object -ComObject Shell.Application
        $archive = $shell.NameSpace($outputRar)
        $destination = $shell.NameSpace($extractPath)
        $destination.CopyHere($archive.Items(), 0x10)
    }
} catch {
    Write-Warning "การแตกไฟล์อาจมีปัญหา หากเครื่องไม่มีโปรแกรมรองรับไฟล์ .rar"
}

# 5. ค้นหาไฟล์ .exe และสั่งรัน (ระบบจะหยุดรอจนกว่าคุณจะปิดหรือติดตั้งหน้าจอโปรแกรมเสร็จ)
$exePath = Get-ChildItem -Path $extractPath -Filter $exeName -Recurse | Select-Object -First 1

if ($exePath) {
    Write-Host "กำลังรันไฟล์ติดตั้ง..." -ForegroundColor Green
    # สั่งรันและใส่ -Wait เพื่อให้ติดตั้งเสร็จก่อนจึงจะไปขั้นตอนลบไฟล์
    Start-Process -FilePath $exePath.FullName -Wait
    Write-Host "ติดตั้งเสร็จสิ้น หรือ หน้าต่างติดตั้งถูกปิดลงแล้ว" -ForegroundColor Green
} else {
    Write-Error "ไม่พบไฟล์ $exeName ในโฟลเดอร์ที่แตกออกมา"
}

# 6. ขั้นตอนการเคลียร์ไฟล์ (ลบไฟล์ดาวน์โหลดและโฟลเดอร์ที่แตกออกมาทิ้งทันที)
Write-Host "กำลังลบไฟล์ชั่วคราว (Temp) เพื่อคืนพื้นที่..." -ForegroundColor Yellow

# ลบไฟล์ .rar ที่ดาวน์โหลดมา
if (Test-Path $outputRar) {
    Remove-Item -Path $outputRar -Force
}

# ลบโฟลเดอร์ที่แตกไฟล์ออกมาทั้งหมด
if (Test-Path $extractPath) {
    Remove-Item -Path $extractPath -Recurse -Force
}

Write-Host "ลบไฟล์ Temp เรียบร้อยล้างข้อมูลสะอาดหมดจด!" -ForegroundColor Green
