param([string]$Origen, [string]$Proyecto)
# Genera los íconos de la app (Android y web) a partir del logo:
#   .\branding\generar_iconos.ps1 -Origen .\branding\logo_recuerda_mas.png -Proyecto (Get-Location)
Add-Type -AssemblyName System.Drawing

$img = [System.Drawing.Bitmap]::FromFile($Origen)
"Tamaño original: $($img.Width)x$($img.Height)"

# Buscar el emblema (cabeza): pixeles no blancos en la parte de arriba,
# antes del texto. El texto empieza donde aparece una fila "vacía" larga
# después del emblema.
function EsFondo($c) { return ($c.R -gt 235 -and $c.G -gt 235 -and $c.B -gt 235) }

$filas = @()
for ($y = 0; $y -lt $img.Height; $y++) {
  $n = 0
  for ($x = 0; $x -lt $img.Width; $x += 2) { if (-not (EsFondo $img.GetPixel($x, $y))) { $n++ } }
  $filas += $n
}
# Primera fila con contenido = inicio del emblema; fin = primera racha de
# >= 6 filas vacías después de eso.
$ini = 0; while ($filas[$ini] -eq 0) { $ini++ }
$fin = $ini; $vacias = 0
for ($y = $ini; $y -lt $img.Height; $y++) {
  if ($filas[$y] -eq 0) { $vacias++; if ($vacias -ge 6) { $fin = $y - $vacias; break } } else { $vacias = 0 }
}
$minX = $img.Width; $maxX = 0
for ($y = $ini; $y -le $fin; $y++) {
  for ($x = 0; $x -lt $img.Width; $x++) {
    if (-not (EsFondo $img.GetPixel($x, $y))) { if ($x -lt $minX) { $minX = $x }; if ($x -gt $maxX) { $maxX = $x } }
  }
}
"Emblema: x $minX-$maxX, y $ini-$fin"

# Cuadrado blanco con margen alrededor del emblema.
$ancho = $maxX - $minX + 1; $alto = $fin - $ini + 1
$lado = [int]([Math]::Max($ancho, $alto) * 1.18)
$cuadro = New-Object System.Drawing.Bitmap $lado, $lado
$g = [System.Drawing.Graphics]::FromImage($cuadro)
$fondo = $img.GetPixel(3, 3)
"Color de fondo: $fondo"
$g.Clear($fondo)
$g.InterpolationMode = 'HighQualityBicubic'
# Recortar un cuadrado del original centrado en el emblema (con su propio
# fondo), sin salirse de la imagen ni tocar el texto de abajo.
$cx = ($minX + $maxX) / 2; $cy = ($ini + $fin) / 2
$sx = [int]($cx - $lado / 2); $sy = [int]($cy - $lado / 2)
$sx = [Math]::Max(0, [Math]::Min($sx, $img.Width - $lado))
$sy = [Math]::Max(0, $sy)
"Recorte: x $sx, y $sy, lado $lado (texto empieza después de y $fin)"
$g.DrawImage($img, (New-Object System.Drawing.Rectangle 0, 0, $lado, $lado), (New-Object System.Drawing.Rectangle $sx, $sy, $lado, $lado), 'Pixel')
$g.Dispose()

# El logo original tiene dos tonos de blanco casi iguales que se notan como
# un recuadro: todo lo casi blanco pasa a blanco puro. Los bordes suaves
# (antialias) se aclaran en proporción para no dejar halos.
for ($y = 0; $y -lt $lado; $y++) {
  for ($x = 0; $x -lt $lado; $x++) {
    $c = $cuadro.GetPixel($x, $y)
    $m = [Math]::Min($c.R, [Math]::Min($c.G, $c.B))
    # Debajo del emblema solo puede haber texto del logo (acento de "MÁS"): fuera.
    if ($m -ge 232 -or ($sy + $y) -gt ($fin + 3)) { $cuadro.SetPixel($x, $y, [System.Drawing.Color]::White) }
  }
}

function Guardar($bmp, $tam, $ruta) {
  $sal = New-Object System.Drawing.Bitmap $tam, $tam
  $gg = [System.Drawing.Graphics]::FromImage($sal)
  $gg.InterpolationMode = 'HighQualityBicubic'; $gg.SmoothingMode = 'HighQuality'; $gg.PixelOffsetMode = 'HighQuality'
  $gg.DrawImage($bmp, 0, 0, $tam, $tam); $gg.Dispose()
  $sal.Save($ruta, [System.Drawing.Imaging.ImageFormat]::Png); $sal.Dispose()
  "  $ruta ($tam px)"
}

$res = "$Proyecto\android\app\src\main\res"
Guardar $cuadro 48  "$res\mipmap-mdpi\ic_launcher.png"
Guardar $cuadro 72  "$res\mipmap-hdpi\ic_launcher.png"
Guardar $cuadro 96  "$res\mipmap-xhdpi\ic_launcher.png"
Guardar $cuadro 144 "$res\mipmap-xxhdpi\ic_launcher.png"
Guardar $cuadro 192 "$res\mipmap-xxxhdpi\ic_launcher.png"
Guardar $cuadro 192 "$Proyecto\web\icons\Icon-192.png"
Guardar $cuadro 512 "$Proyecto\web\icons\Icon-512.png"
Guardar $cuadro 192 "$Proyecto\web\icons\Icon-maskable-192.png"
Guardar $cuadro 512 "$Proyecto\web\icons\Icon-maskable-512.png"
Guardar $cuadro 32  "$Proyecto\web\favicon.png"
Guardar $cuadro 512 "$Proyecto\branding\icono_app_512.png"
$cuadro.Dispose(); $img.Dispose()
