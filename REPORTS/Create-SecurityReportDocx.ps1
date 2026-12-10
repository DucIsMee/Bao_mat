Add-Type -AssemblyName System.IO.Compression.FileSystem
Add-Type -AssemblyName System.Security

$output = Join-Path $PSScriptRoot "BAO_CAO_TANG_CUONG_BAO_MAT.docx"
$temp = Join-Path $env:TEMP ("security-report-" + [Guid]::NewGuid().ToString())
New-Item -ItemType Directory -Path (Join-Path $temp "_rels") -Force | Out-Null
New-Item -ItemType Directory -Path (Join-Path $temp "word/_rels") -Force | Out-Null

function EscapeXml([string]$text) {
    [System.Security.SecurityElement]::Escape($text)
}

function Paragraph([string]$text, [string]$style = "Normal") {
    $safe = EscapeXml $text
    "<w:p><w:pPr><w:pStyle w:val=`"$style`"/></w:pPr><w:r><w:t xml:space=`"preserve`">$safe</w:t></w:r></w:p>"
}

function Bullet([string]$text) {
    $safe = EscapeXml $text
    "<w:p><w:pPr><w:pStyle w:val=`"ListBullet`"/></w:pPr><w:r><w:t xml:space=`"preserve`">$safe</w:t></w:r></w:p>"
}

function Heading([string]$text, [int]$level) {
    Paragraph $text ("Heading$level")
}

function TableRow([string[]]$cells) {
    $parts = @()
    foreach ($cell in $cells) {
        $safe = EscapeXml $cell
        $parts += "<w:tc><w:tcPr><w:tcW w:w=`"4500`" w:type=`"dxa`"/></w:tcPr><w:p><w:r><w:t>$safe</w:t></w:r></w:p></w:tc>"
    }
    "<w:tr>" + ($parts -join "") + "</w:tr>"
}

$body = @()
$body += Paragraph "BAO CAO TANG CUONG BAO MAT WEBSITE PHP" "Title"
$body += Paragraph "He thong dat ban nha hang Golden Spoons"
$body += Paragraph "Ngay lap: 22/11/2026"
$body += "<w:p><w:r><w:br/><w:br/></w:r></w:p>"

$body += Heading "1. Muc tieu" 1
$body += Paragraph "Bao cao mo ta cac dien bien bao mat duoc ap dung cho phan mem Website PHP, danh gia cac lo hong da xu ly va huong dan kiem chung."

$body += Heading "2. Pham vi" 1
$body += Paragraph "Pham vi ap dung cho luong dang ky, dang nhap, quen mat khau, dat ban, thanh toan SePay, phan quyen admin/khach hang va cac HTTP response."

$body += Heading "3. Phan tich va xu ly lo hong" 1
$body += Heading "3.1. Kiem soat tra trang thai thanh toan" 2
$body += Bullet "Lo hong cu: nguoi dung co the goi API va tu dong cap nhat booking thanh paid."
$body += Bullet "Bien phap: da loai bo route /booking/confirm-payment/{id} va ham confirmPayment."
$body += Bullet "Ket qua: chi webhook SePay duoc phep cap nhat payment_status, status va paid_at."

$body += Heading "3.2. Tang cuong webhook SePay" 2
$body += Bullet "So sanh secret webhook bang hash_equals de giam nguyen ruy timing attack."
$body += Bullet "Tu choi khi secret rong hoac Authorization khong khop."
$body += Bullet "Gioi han 60 webhook/phut."
$body += Bullet "Xac thuc transferType, ma booking, so tien va giao dich trung."
$body += Bullet "Them unique index tren reference_number de ngan ghi trung giao dich."

$body += Heading "3.3. Chong brute-force dang nhap va OTP" 2
$body += Bullet "Dang nhap gioi han 5 lan/phut."
$body += Bullet "Gui OTP gioi han 3 lan/phut."
$body += Bullet "Xac thuc OTP gioi han 10 lan/phut."
$body += Bullet "OTP duoc tao bang random_int va luu bang hash thay vi plaintext."
$body += Bullet "OTP het han sau 5 phut."

$body += Heading "3.4. Chinh sach mat khau" 2
$body += Bullet "Dang ky va doi mat khau yeu cau it nhat 10 ky tu."
$body += Bullet "Mat khau phai gom chu hoa, chu thuong, so va ky tu dac biet."
$body += Bullet "Ten dang nhap chi chap nhan ky tu chu, so, dau cham, gach duoi va gach ngang."

$body += Heading "3.5. Quen mat khau an toan" 2
$body += Bullet "Khong tiet lo email co ton tai hay khong."
$body += Bullet "Mat khau tam thoi luon du manh va duoc gui qua email."

$body += Heading "4. HTTP Security Headers" 1
$body += Bullet "X-Content-Type-Options: nosniff."
$body += Bullet "X-Frame-Options: SAMEORIGIN."
$body += Bullet "Referrer-Policy: strict-origin-when-cross-origin."
$body += Bullet "Permissions-Policy: chan camera, microphone va geolocation."
$body += Bullet "Content-Security-Policy: han che nguon tai va ket noi ngoai."
$body += Bullet "Strict-Transport-Security: kich hoat khi truy cap HTTPS."

$body += Heading "5. Cau hinh moi truong" 1
$body += Paragraph "Moi truong phat trien can su dung SESSION_HTTP_ONLY=true va SESSION_SAME_SITE=lax. Khi trien khai production bang HTTPS, dat SESSION_SECURE_COOKIE=true."
$body += Bullet "Khong commit file .env."
$body += Bullet "Khong luu SEPAY_SECRET trong source code."
$body += Bullet "Khong bat APP_DEBUG=true tren production."

$body += Heading "6. Ma nguon va migration lien quan" 1
$tableRows = @()
$tableRows += TableRow @("Doi tuong", "Noi dung")
$tableRows += TableRow @("app/Http/Middleware/SecurityHeaders.php", "Them HTTP security headers")
$tableRows += TableRow @("bootstrap/app.php", "Dang ky SecurityHeaders middleware")
$tableRows += TableRow @("routes/web.php", "Them throttle va loai bo route thanh toan gia lap")
$tableRows += TableRow @("app/Http/Controllers/AuthController.php", "Bao mat OTP, mat khau va quen mat khau")
$tableRows += TableRow @("app/Http/Controllers/PaymentController.php", "Bao ve webhook bang secret")
$tableRows += TableRow @("database/migrations/2026_11_22_170000_add_unique_transaction_reference.php", "Unique reference_number")
$tableRows += TableRow @(".env.example", "Bo sung cau hinh cookie session")
$body += "<w:tbl><w:tblPr><w:tblBorders><w:top w:val=`"single`" w:sz=`"4`"/><w:left w:val=`"single`" w:sz=`"4`"/><w:bottom w:val=`"single`" w:sz=`"4`"/><w:right w:val=`"single`" w:sz=`"4`"/><w:insideH w:val=`"single`" w:sz=`"4`"/><w:insideV w:val=`"single`" w:sz=`"4`"/></w:tblBorders></w:tblPr>" + ($tableRows -join "") + "</w:tbl>"

$body += Heading "7. Huong dan kiem thu" 1
$body += Paragraph "Mo PowerShell trong thu muc website va thuc hien:"
$body += Paragraph "cd ``c:\Users\darkj\OneDrive\Documents\Project\Website_PHP\website``"
$body += Paragraph "php artisan migrate"
$body += Paragraph "php artisan test"
$body += Paragraph "Kiem tra feature test trang chu: HTTP 200, X-Content-Type-Options va X-Frame-Options phai ton tai."

$body += Heading "8. Anh xa OWASP" 1
$body += Bullet "A01 Broken Access Control: phan quyen role va loai bo API tu xac nhan thanh toan."
$body += Bullet "A02 Cryptographic Failures: băm OTP va mat khau, secret qua bien moi truong."
$body += Bullet "A04 Insecure Design: thanh toan chi xac nhan qua webhook."
$body += Bullet "A07 Authentication Failures: throttle, OTP het han va mat khau manh."
$body += Bullet "A09 Security Logging and Monitoring: webhook ghi log loi, co the mo rong audit log."

$body += Heading "9. Cong viec can tiep tuc" 1
$body += Bullet "Bat HTTPS va SESSION_SECURE_COOKIE=true tren production."
$body += Bullet "Them MFA cho tai khoan admin."
$body += Bullet "Xay dung audit log cho dang nhap, thay doi quyen va thay doi booking."
$body += Bullet "Dung Redis cho session va OTP khi he thong mo rong da may chu."
$body += Bullet "Neu SePay ho tro HMAC, xac thuc chu ky cua raw request body thay vi chi secret header."

$body += Heading "10. Ket luan" 1
$body += Paragraph "Cac bien phap da tren xu ly cac lo hong quan trong lien quan den phan quyen, thanh toan, mat khau va brute-force. He thong van can kiem thu end-to-end tren moi truong production va tiep tuc bo sung audit log, HTTPS va MFA."

$body += "<w:sectPr><w:pgSz w:w=`"11906`" w:h=`"16838`"/><w:pgMar w:top=`"1440`" w:right=`"1440`" w:bottom=`"1440`" w:left=`"1440`"/></w:sectPr>"

$bodyText = $body -join [string]::Empty
$document = "<w:document xmlns:w=`"http://schemas.openxmlformats.org/wordprocessingml/2006/main`"><w:body>$bodyText</w:body></w:document>"
$styles = "<w:styles xmlns:w=`"http://schemas.openxmlformats.org/wordprocessingml/2006/main`">
<w:style w:type=`"paragraph`" w:default=`"1`" w:styleId=`"Normal`"><w:name w:val=`"Normal`"/><w:rPr><w:rFonts w:ascii=`"Times New Roman`" w:hAnsi=`"Times New Roman`"/><w:sz w:val=`"22`"/></w:rPr></w:style>
<w:style w:type=`"paragraph`" w:styleId=`"Title`"><w:name w:val=`"Title`"/><w:rPr><w:b/><w:sz w:val=`"32`"/><w:color w:val=`"1F4E78`"/></w:rPr></w:style>
<w:style w:type=`"paragraph`" w:styleId=`"Heading1`"><w:name w:val=`"heading 1`"/><w:rPr><w:b/><w:sz w:val=`"28`"/><w:color w:val=`"1F4E78`"/></w:rPr></w:style>
<w:style w:type=`"paragraph`" w:styleId=`"Heading2`"><w:name w:val=`"heading 2`"/><w:rPr><w:b/><w:sz w:val=`"24`"/><w:color w:val=`"2F5597`"/></w:rPr></w:style>
<w:style w:type=`"paragraph`" w:styleId=`"ListBullet`"><w:name w:val=`"List Bullet`"/><w:pPr><w:ind w:left=`"720`" w:hanging=`"360`"/></w:pPr></w:style>
</w:styles>"

$contentTypes = "<Types xmlns=`"http://schemas.openxmlformats.org/package/2006/content-types`"><Default Extension=`"rels`" ContentType=`"application/vnd.openxmlformats-package.relationships+xml`"/><Default Extension=`"xml`" ContentType=`"application/xml`"/><Override PartName=`"/word/document.xml`" ContentType=`"application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml`"/><Override PartName=`"/word/styles.xml`" ContentType=`"application/vnd.openxmlformats-officedocument.wordprocessingml.styles+xml`"/></Types>"
$rootRels = "<Relationships xmlns=`"http://schemas.openxmlformats.org/package/2006/relationships`"><Relationship Id=`"rId1`" Type=`"http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument`" Target=`"word/document.xml`"/></Relationships>"
$documentRels = "<Relationships xmlns=`"http://schemas.openxmlformats.org/package/2006/relationships`"><Relationship Id=`"rId1`" Type=`"http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles`" Target=`"styles.xml`"/></Relationships>"

$utf8 = New-Object System.Text.UTF8Encoding($false)
[IO.File]::WriteAllText((Join-Path $temp "[Content_Types].xml"), $contentTypes, $utf8)
[IO.File]::WriteAllText((Join-Path $temp "_rels/.rels"), $rootRels, $utf8)
[IO.File]::WriteAllText((Join-Path $temp "word/document.xml"), $document, $utf8)
[IO.File]::WriteAllText((Join-Path $temp "word/styles.xml"), $styles, $utf8)
[IO.File]::WriteAllText((Join-Path $temp "word/_rels/document.xml.rels"), $documentRels, $utf8)

if (Test-Path $output) { Remove-Item $output -Force }
[IO.Compression.ZipFile]::CreateFromDirectory($temp, $output)
Remove-Item $temp -Recurse -Force
Write-Output $output
